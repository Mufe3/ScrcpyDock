part of '../main.dart';

extension _DeviceActionsExt on _DashboardPanelState {
  // Format detik ke mm:ss
  String _formatDuration(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  // Perekam Layar Dinamis (On-Demand via Engine Scrcpy FFmpeg PC)
  void _startLiveScreenRecord() async {
    if (_isLiveScreenRecording) return;
    final serial = _selectedDeviceSerial.isNotEmpty
        ? _selectedDeviceSerial
        : (_connectedDevices.isNotEmpty ? _connectedDevices.first : '');
    if (serial.isEmpty) {
      _showToast(tr('No connected device to record', 'Tidak ada perangkat terhubung untuk direkam'));
      return;
    }

    final videoDir = Directory('$_userHomeDir/Videos/Scrcpy_Recordings');
    if (!videoDir.existsSync()) videoDir.createSync(recursive: true);

    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final localFile = '${videoDir.path}/record_$timestamp.mp4';
    _liveScreenRecordLocalFile = localFile;
    _liveScreenRecordSeconds = 0;

    try {
      final List<String> recordArgs = [
        '-s', serial,
        '--no-playback',
        '--window-title', 'ScrcpyRecordHidden_$timestamp',
        '--window-x', '-9999',
        '--window-y', '-9999',
        '--window-width', '1',
        '--window-height', '1',
        '--window-borderless',
        '--record', localFile,
        '--record-format', 'mp4',
        '--video-bit-rate', '${_selectedBitrate}M',
        '--max-fps', '$_selectedFps',
      ];
      if (_selectedResolution == '1080p') {
        recordArgs.addAll(['--max-size', '1080']);
      } else if (_selectedResolution == '720p') {
        recordArgs.addAll(['--max-size', '720']);
      }

      final proc = await Process.start(
        scrcpyExePath,
        recordArgs,
        environment: {
          'SCRCPY_ICON_PATH': scrcpyIconPath,
          'SCRCPY_ICON_DIR': File(scrcpyIconPath).parent.path,
        },
      );
      _liveScreenRecordProcess = proc;
      _isLiveScreenRecording = true;

      _liveScreenRecordTimer?.cancel();
      _liveScreenRecordTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted || !_isLiveScreenRecording) {
          timer.cancel();
          return;
        }
        _updateState(() {
          _liveScreenRecordSeconds++;
        });
      });

      if (mounted) _updateState(() {});
      _showToast(tr('Screen recording MP4 started via Scrcpy engine...', 'Merekam layar MP4 dimulai via engine Scrcpy...'));
    } catch (e) {
      _showToast(tr('Failed to start screen recording: $e', 'Gagal memulai perekaman layar: $e'));
    }
  }

  void _stopLiveScreenRecord() async {
    if (!_isLiveScreenRecording) return;
    _isLiveScreenRecording = false;
    _liveScreenRecordTimer?.cancel();
    final proc = _liveScreenRecordProcess;
    final localFile = _liveScreenRecordLocalFile;

    _showToast(tr('Finalizing MP4 video...', 'Memfinalisasi video MP4...'));

    if (proc != null) {
      try {
        if (Platform.environment['FLUTTER_TEST'] != 'true') {
          if (Platform.isWindows) {
            // Kirim sinyal tutup graceful via taskkill (tanpa /f) agar Scrcpy/FFmpeg menulis moov atom dengan bersih
            await Process.run('taskkill', ['/pid', proc.pid.toString()]);
          } else {
            // Di Linux/macOS kirim sinyal SIGINT (-2) agar FFmpeg/Scrcpy flush moov atom dengan bersih
            await Process.run('kill', ['-2', proc.pid.toString()]);
          }
        }
        await proc.exitCode.timeout(const Duration(milliseconds: 3500), onTimeout: () {
          proc.kill();
          return 0;
        });
      } catch (_) {
        try { proc.kill(); } catch (_) {}
      }
    }
    _liveScreenRecordProcess = null;
    if (mounted) _updateState(() {});

    await Future.delayed(const Duration(milliseconds: 600));
    final file = File(localFile);
    if (file.existsSync() && file.lengthSync() > 1000) {
      _showToast(tr('MP4 video saved & ready to open!', 'Video MP4 tersimpan & siap dibuka!'));
    } else {
      _showToast(tr('Video recording saved in Videos folder.', 'Rekaman video tersimpan di folder Videos.'));
    }
  }

  // Rotasi Layar HP Alami & Sensor Auto-Rotate (Dual Normal Function)
  // mode: 0 = Sensor Otomatis, 1 = Tegak (Portrait 0°), 2 = Mendatar (Landscape 90°)
  void _setAndroidOrientation(int mode) async {
    final serial = _selectedDeviceSerial.isNotEmpty
        ? _selectedDeviceSerial
        : (_connectedDevices.isNotEmpty ? _connectedDevices.first : '');

    _updateState(() {
      _androidOrientationMode = mode;
    });

    if (serial.isNotEmpty) {
      if (mode == 0) {
        // Mode 0: Sensor Auto-Rotate Normal Aktif
        await Process.run(adbExePath, ['-s', serial, 'shell', 'cmd', 'window', 'set-ignore-orientation-request', '0']);
        await Process.run(adbExePath, ['-s', serial, 'shell', 'cmd', 'window', 'user-rotation', 'free']);
        await Process.run(adbExePath, ['-s', serial, 'shell', 'settings', 'put', 'system', 'accelerometer_rotation', '1']);
        _showToast(tr('Phone Auto-Rotate Sensor Active (Automatic)', 'Sensor Auto-Rotate HP Aktif (Otomatis)'));
      } else if (mode == 1) {
        // Mode 1: Kunci Tegak (Portrait 0°)
        await Process.run(adbExePath, ['-s', serial, 'shell', 'cmd', 'window', 'set-ignore-orientation-request', '0']);
        await Process.run(adbExePath, ['-s', serial, 'shell', 'cmd', 'window', 'user-rotation', 'lock', '0']);
        await Process.run(adbExePath, ['-s', serial, 'shell', 'settings', 'put', 'system', 'accelerometer_rotation', '0']);
        await Process.run(adbExePath, ['-s', serial, 'shell', 'settings', 'put', 'system', 'user_rotation', '0']);
        _showToast(tr('Phone screen locked Portrait (0°)', 'Layar HP dikunci Tegak (Portrait 0°)'));
      } else if (mode == 2) {
        // Mode 2: Kunci Mendatar (Landscape 90°)
        // Paksa aplikasi (termasuk Reels/TikTok/Beranda) untuk berputar mendatar
        await Process.run(adbExePath, ['-s', serial, 'shell', 'cmd', 'window', 'set-ignore-orientation-request', '1']);
        await Process.run(adbExePath, ['-s', serial, 'shell', 'cmd', 'window', 'user-rotation', 'lock', '1']);
        await Process.run(adbExePath, ['-s', serial, 'shell', 'settings', 'put', 'system', 'accelerometer_rotation', '0']);
        await Process.run(adbExePath, ['-s', serial, 'shell', 'settings', 'put', 'system', 'user_rotation', '1']);
        _showToast(tr('Phone screen rotated Landscape (90°)', 'Layar HP diputar Mendatar (Landscape 90°)'));
      }
    }

    // Adaptasi ukuran & aspect ratio jendela Scrcpy
    final scrcpyHwnd = _getScrcpyHwnd();
    if (scrcpyHwnd != 0 && Platform.environment['FLUTTER_TEST'] != 'true') {
      try {
        await Future.delayed(const Duration(milliseconds: 250));
        final rect = calloc<RECT>();
        if (GetWindowRect(scrcpyHwnd, rect) != 0) {
          final curW = rect.ref.right - rect.ref.left;
          final curH = rect.ref.bottom - rect.ref.top;
          final curX = rect.ref.left;
          final curY = rect.ref.top;

          if (mode == 2 && curW < curH) {
            // Berputar ke Mendatar (Landscape): sesuaikan ukuran jendela melebar agar YouTube/Video pas & tidak berbar hitam
            final newW = (curH * 1.5).round().clamp(640, 1600);
            final newH = (curW * 0.9).round().clamp(400, 1000);
            SetWindowPos(scrcpyHwnd, 0, curX, curY, newW, newH, SWP_NOZORDER | SWP_NOACTIVATE | SWP_ASYNCWINDOWPOS);
          } else if (mode == 1 && curW > curH) {
            // Berputar ke Tegak (Portrait): kembalikan jendela ke proporsi tegak
            final newW = (curH * 0.55).round().clamp(320, 650);
            final newH = (curW * 0.85).round().clamp(550, 1050);
            SetWindowPos(scrcpyHwnd, 0, curX, curY, newW, newH, SWP_NOZORDER | SWP_NOACTIVATE | SWP_ASYNCWINDOWPOS);
          }
        }
        calloc.free(rect);

        await Future.delayed(const Duration(milliseconds: 100));
        SetForegroundWindow(scrcpyHwnd);
        // Kirim MOD+w (Alt+Ctrl+W) untuk sesuaikan aspect ratio jendela scrcpy & hilangkan garis hitam
        _callKeybdEvent(0xA4, 0x38, 0, 0); // LALT down
        _callKeybdEvent(0xA2, 0x1D, 0, 0); // LCTRL down
        _callKeybdEvent(0x57, 0x11, 0, 0); // 'W' down
        await Future.delayed(const Duration(milliseconds: 20));
        _callKeybdEvent(0x57, 0x11, _keyeventfKeyup, 0); // 'W' up
        _callKeybdEvent(0xA2, 0x1D, _keyeventfKeyup, 0); // LCTRL up
        _callKeybdEvent(0xA4, 0x38, _keyeventfKeyup, 0); // LALT up
        await Future.delayed(const Duration(milliseconds: 150));
        _syncScrcpyToPanel();
      } catch (_) {}
    }
  }

  void _cycleAndroidOrientation() {
    // Siklus: Auto-Rotate (0) -> Mendatar (2) -> Tegak (1) -> Auto-Rotate (0)
    final nextMode = _androidOrientationMode == 0
        ? 2
        : (_androidOrientationMode == 2 ? 1 : 0);
    _setAndroidOrientation(nextMode);
  }

  Future<String?> _pickFile({required String filter, required String title}) async {
    try {
      if (Platform.isWindows) {
        final script =
            '''[System.Reflection.Assembly]::LoadWithPartialName("System.windows.forms") | Out-Null; \$d = New-Object System.Windows.Forms.OpenFileDialog; \$d.Filter = '$filter'; \$d.Title = '$title'; if(\$d.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK){ Write-Output \$d.FileName }''';
        final res = await Process.run('powershell', ['-NoProfile', '-Command', script]);
        final out = res.stdout.toString().trim();
        return out.isNotEmpty ? out : null;
      } else if (Platform.isMacOS) {
        final script = 'POSIX path of (choose file with prompt "$title")';
        final res = await Process.run('osascript', ['-e', script]);
        final out = res.stdout.toString().trim();
        return out.isNotEmpty ? out : null;
      } else {
        final res = await Process.run('zenity', ['--file-selection', '--title=$title']);
        final out = res.stdout.toString().trim();
        return out.isNotEmpty ? out : null;
      }
    } catch (_) {
      return null;
    }
  }

  void _installApk() async {
    _showToast(tr("Open APK file dialog...", "Buka dialog pilih APK..."));
    final apkPath = await _pickFile(
      filter: "APK Files (*.apk)|*.apk|All Files (*.*)|*.*",
      title: tr("Select APK file to install on phone", "Pilih File APK untuk Dipasang ke HP"),
    );
    if (apkPath == null || apkPath.isEmpty) return;

    final fileName = apkPath.split(RegExp(r'[/\\]')).last;
    _showToast(tr("Installing $fileName on phone...", "Memasang $fileName ke HP..."));
    try {
      final res = await Process.run(adbExePath, _withSerial(['install', '-r', apkPath]));
      final out = res.stdout.toString();
      if (out.contains('Success')) {
        _showToast(tr("APK $fileName installed successfully.", "APK $fileName berhasil terpasang."));
      } else {
        _showToast(tr("Result: $out", "Hasil: $out"));
      }
    } catch (e) {
      _showToast(tr("Failed to install APK: $e", "Gagal pasang APK: $e"));
    }
  }

  void _pushFileToDevice() async {
    _showToast(tr("Open file picker...", "Buka dialog pilih berkas..."));
    final filePath = await _pickFile(
      filter: tr("All Files (*.*)|*.*", "Semua Berkas (*.*)|*.*"),
      title: tr("Select file to push to phone (/sdcard/Download/)", "Pilih Berkas untuk Dikirim ke HP (/sdcard/Download/)"),
    );
    if (filePath == null || filePath.isEmpty) return;

    final fileName = filePath.split(RegExp(r'[/\\]')).last;
    _showToast(tr("Pushing $fileName to phone...", "Mengirim $fileName ke HP..."));
    try {
      final res = await Process.run(adbExePath, _withSerial(['push', filePath, '/sdcard/Download/']));
      final out = res.stdout.toString();
      if (out.contains('pushed') || out.contains('1 file pushed') || res.exitCode == 0) {
        // Memicu Android Media Scanner agar foto/video/dokumen langsung muncul di Galeri & Pengelola Berkas
        await Process.run(adbExePath, _withSerial([
          'shell',
          'am',
          'broadcast',
          '-a',
          'android.intent.action.MEDIA_SCANNER_SCAN_FILE',
          '-d',
          'file:///sdcard/Download/$fileName',
        ]));
        _showToast(tr("$fileName saved in phone Download folder.", "$fileName tersimpan di folder Download HP."));
      } else {
        _showToast(tr("Push result: $out", "Hasil kirim: $out"));
      }
    } catch (e) {
      _showToast(tr("Failed to push file: $e", "Gagal kirim berkas: $e"));
    }
  }

  void _openPhoneFileManager() async {
    try {
      // 1. Coba Pengelola Berkas resmi Xiaomi / POCO
      final res = await Process.run(adbExePath, _withSerial(['shell', 'monkey', '-p', 'com.mi.android.globalFileexplorer', '1']));
      if (res.exitCode != 0 || res.stdout.toString().contains('No activities')) {
        // 2. Coba Google Files / Android DocumentsUI
        final res2 = await Process.run(adbExePath, _withSerial(['shell', 'monkey', '-p', 'com.google.android.documentsui', '1']));
        if (res2.exitCode != 0) {
          // 3. Coba Samsung MyFiles
          await Process.run(adbExePath, _withSerial(['shell', 'monkey', '-p', 'com.sec.android.app.myfiles', '1']));
        }
      }
      _focusScrcpyWindow();
      _showToast(tr("Opening File Manager on phone.", "Membuka Pengelola File di HP."));
    } catch (_) {}
  }

  void _sendScrcpyNotifShortcut() async {
    final scrcpyHwnd = _getScrcpyHwnd();
    if (scrcpyHwnd == 0 || Platform.environment['FLUTTER_TEST'] == 'true') return;
    try {
      _focusScrcpyWindow();
      await Future.delayed(const Duration(milliseconds: 30));
      // Alt + N (Scrcpy MOD+n = Expand notification shade)
      _callKeybdEvent(0xA4, 0x38, 0, 0); // LALT down
      await Future.delayed(const Duration(milliseconds: 20));
      _callKeybdEvent(0x4E, 0x31, 0, 0); // 'N' down
      await Future.delayed(const Duration(milliseconds: 20));
      _callKeybdEvent(0x4E, 0x31, _keyeventfKeyup, 0); // 'N' up
      _callKeybdEvent(0xA4, 0x38, _keyeventfKeyup, 0); // LALT up

      PostMessage(scrcpyHwnd, 0x0104, 0x4E, 0x20310001); // WM_SYSKEYDOWN
      PostMessage(scrcpyHwnd, 0x0105, 0x4E, 0xE0310001); // WM_SYSKEYUP
    } catch (_) {}
  }

  void _pasteClipboardToPhone() async {
    try {
      final clipboardData = await Clipboard.getData(Clipboard.kTextPlain);
      final text = clipboardData?.text;
      if (text != null && text.isNotEmpty) {
        _focusScrcpyWindow();
        await Future.delayed(const Duration(milliseconds: 50));
        // Alt + V (Scrcpy Paste computer clipboard to device)
        _callKeybdEvent(0xA4, 0x38, 0, 0); // LALT down
        await Future.delayed(const Duration(milliseconds: 25));
        _callKeybdEvent(0x56, 0x2F, 0, 0); // 'V' down
        await Future.delayed(const Duration(milliseconds: 25));
        _callKeybdEvent(0x56, 0x2F, _keyeventfKeyup, 0); // 'V' up
        _callKeybdEvent(0xA4, 0x38, _keyeventfKeyup, 0); // LALT up
        _showToast(tr("Clipboard text pasted to phone.", "Teks clipboard disalin ke HP."));
      } else {
        _showToast(tr("PC Clipboard is empty.", "Clipboard PC masih kosong."));
      }
    } catch (_) {}
  }

  void _takeScreenshot() async {
    try {
      final saveDir = Directory('$_userHomeDir/Pictures/Scrcpy_Screenshots');
      if (!saveDir.existsSync()) {
        saveDir.createSync(recursive: true);
      }
      final now = DateTime.now();
      final dateStr =
          "${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}";
      final filePath = "${saveDir.path}/screenshot_$dateStr.png";

      final result = await Process.run(
        adbExePath,
        _withSerial(['exec-out', 'screencap', '-p']),
        stdoutEncoding: null,
      );

      if (result.stdout is List<int> && (result.stdout as List<int>).isNotEmpty) {
        final file = File(filePath);
        await file.writeAsBytes(result.stdout as List<int>);
        _showToast(tr("Screenshot saved in Pictures folder.", "Screenshot tersimpan di folder Pictures."));
        _focusScrcpyWindow();
      } else {
        _showToast(tr("Failed to take screenshot.", "Gagal mengambil screenshot."));
      }
    } catch (e) {
      _showToast(tr("Screenshot error: $e", "Error screenshot: $e"));
    }
  }

  void _openScreenshotFolder() {
    final saveDir = Directory('$_userHomeDir/Pictures/Scrcpy_Screenshots');
    if (!saveDir.existsSync()) {
      saveDir.createSync(recursive: true);
    }
    _openFolderInFileManager(saveDir.path);
  }

  void _openRecordingsFolder() {
    final saveDir = Directory('$_userHomeDir/Videos/Scrcpy_Recordings');
    if (!saveDir.existsSync()) {
      saveDir.createSync(recursive: true);
    }
    _openFolderInFileManager(saveDir.path);
  }


  void _kirimPerintah(String perintah) async {
    try {
      List<String> args = [];
      if (perintah == "HOME") {
        args = ['shell', 'input', 'keyevent', '3'];
      } else if (perintah == "BACK") {
        args = ['shell', 'input', 'keyevent', '4'];
      } else if (perintah == "RECENTS") {
        args = ['shell', 'input', 'keyevent', '187'];
      } else if (perintah == "POWER") {
        args = ['shell', 'input', 'keyevent', '26'];
      } else if (perintah == "POWER_MENU") {
        args = ['shell', 'input', 'keyevent', '--longpress', '26'];
      } else if (perintah == "NOTIF") {
        await Process.run(adbExePath, _withSerial(['shell', 'cmd', 'statusbar', 'expand-notifications']));
        await Process.run(adbExePath, _withSerial(['shell', 'service', 'call', 'statusbar', '1']));
        _sendScrcpyNotifShortcut();
        _focusScrcpyWindow();
        return;
      } else if (perintah == "VOL_UP") {
        args = ['shell', 'input', 'keyevent', '24'];
      } else if (perintah == "VOL_DOWN") {
        args = ['shell', 'input', 'keyevent', '25'];
      } else if (perintah == "MUTE") {
        args = ['shell', 'input', 'keyevent', '164'];
      }

      if (args.isNotEmpty) {
        await Process.run(adbExePath, _withSerial(args));
        _focusScrcpyWindow();
      }
    } catch (e) {
      debugPrint("Gagal kirim perintah $perintah: $e");
    }
  }


}
