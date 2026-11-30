part of '../main.dart';

extension _MirroringControllerExt on _DashboardPanelState {
  Future<bool> _isEngineAvailable(String pathOrCmd) async {
    try {
      if (pathOrCmd.contains('/') || pathOrCmd.contains('\\')) {
        return File(pathOrCmd).existsSync();
      }
      final res = await Process.run(pathOrCmd, ['--version']).timeout(const Duration(seconds: 2));
      return res.exitCode == 0 || res.stdout.toString().isNotEmpty || res.stderr.toString().isNotEmpty;
    } catch (_) {
      return false;
    }
  }


  Future<void> _fetchBatteryInfoForSerial(String serial) async {
    if (serial.isEmpty || Platform.environment['FLUTTER_TEST'] == 'true') return;
    try {
      final res = await Process.run(adbExePath, ['-s', serial, 'shell', 'dumpsys', 'battery'])
          .timeout(const Duration(seconds: 2));
      final out = res.stdout.toString();
      final levelMatch = RegExp(r'level:\s*(\d+)').firstMatch(out);
      final tempMatch = RegExp(r'temperature:\s*(\d+)').firstMatch(out);
      final statusMatch = RegExp(r'status:\s*(\d+)').firstMatch(out);
      if (levelMatch != null) {
        final level = int.tryParse(levelMatch.group(1)!) ?? 0;
        final rawTemp = tempMatch != null ? (int.tryParse(tempMatch.group(1)!) ?? 0) : 0;
        final status = statusMatch != null ? (int.tryParse(statusMatch.group(1)!) ?? 0) : 0;
        final info = (level: level, tempC: rawTemp / 10.0, isCharging: status == 2 || status == 5);
        final prev = _deviceBatteryInfo[serial];
        if (prev == null || prev.level != info.level || (prev.tempC - info.tempC).abs() >= 0.5 || prev.isCharging != info.isCharging) {
          if (mounted) {
            _updateState(() {
              _deviceBatteryInfo[serial] = info;
            });
          }
        }
      }
    } catch (_) {}
  }

  void _checkAdbConnection() async {
    try {
      final result = await Process.run(adbExePath, ['devices', '-l']);
      final output = result.stdout.toString();

      final List<DeviceInfo> devList = [];
      final lines = output.split('\n');
      for (var line in lines) {
        final trimmed = line.trim();
        if (trimmed.isEmpty || trimmed.startsWith('List of devices')) continue;

        final parts = trimmed.split(RegExp(r'\s+'));
        if (parts.length >= 2) {
          final serial = parts[0];
          final state = parts[1];
          if (state == 'device' || state == 'offline' || state == 'unauthorized') {
            String model = '';
            for (var p in parts) {
              if (p.startsWith('model:')) {
                model = p.replaceFirst('model:', '');
              }
            }
            devList.add(DeviceInfo(
              serial: serial,
              model: model,
              state: state,
              isWifi: serial.contains(':'),
            ));
          }
        }
      }

      if (mounted) {
        final currentOnline = devList.where((d) => d.state == 'device').map((d) => d.serial).toSet();
        final newlyConnected = currentOnline.difference(_knownOnlineSerials);
        _knownOnlineSerials
          ..clear()
          ..addAll(currentOnline);

        _updateState(() {
          _connectedDevicesList = devList;
          _connectedDevices = devList.map((d) => d.serial).toList();
          final isConnected = currentOnline.isNotEmpty;
          _connectionStatus = isConnected ? 'Connected' : 'Disconnected';
          _isWifiConnected = devList.any((d) => d.isWifi && d.state == 'device');
          if (!_connectedDevices.contains(_selectedDeviceSerial)) {
            _selectedDeviceSerial = _connectedDevices.isNotEmpty ? _connectedDevices.first : '';
          }
          final currentDev = devList.where((d) => d.serial == _selectedDeviceSerial).firstOrNull;
          _connectedDeviceName = _selectedDeviceSerial.isNotEmpty
              ? _getDeviceDisplayName(currentDev, _selectedDeviceSerial)
              : '';
        });

        if (currentOnline.isNotEmpty) {
          _updateDeviceResolution();
          for (final s in currentOnline) {
            if (!_deviceResolutions.containsKey(s)) {
              _fetchDeviceResolutionForSerial(s);
            }
          }
          _detectNetworkInfo();
          if (_selectedDeviceSerial.isNotEmpty && currentOnline.contains(_selectedDeviceSerial)) {
            _fetchBatteryInfoForSerial(_selectedDeviceSerial);
          }
          // Auto-Mirror saat perangkat baru terhubung
          if (_chkAutoMirrorOnConnect && newlyConnected.isNotEmpty && Platform.environment['FLUTTER_TEST'] != 'true') {
            for (final serial in newlyConnected) {
              if (_activeScrcpyProcesses.containsKey(serial)) continue;
              if (_scrcpyProcess == null && _activeScrcpyProcesses.isEmpty) {
                _selectedDeviceSerial = serial;
                _startMirroring();
              } else {
                _toggleMirrorSingleDevice(serial);
              }
            }
          }
        }
      }
    } catch (e) {
      if (mounted) {
        _updateState(() {
          _connectedDevicesList = [];
          _connectedDevices = [];
          _selectedDeviceSerial = '';
          _connectionStatus = 'Offline';
          _connectedDeviceName = '';
        });
      }
    }
  }

  String _getDeviceWindowTitle(DeviceInfo? dev, String serial) {
    final model = _getDeviceDisplayName(dev, serial);
    final isWifi = (dev != null && dev.isWifi) || serial.contains(':');
    if (isWifi) {
      return 'Scrcpy [$model ($serial)]';
    }
    final usbCount = _connectedDevicesList.where((d) => !d.isWifi).length;
    if (usbCount > 1 && serial.isNotEmpty) {
      final shortSerial = serial.length > 5 ? serial.substring(serial.length - 5) : serial;
      return 'Scrcpy [$model (USB-$shortSerial)]';
    }
    return 'Scrcpy [$model (USB)]';
  }


  void _startMirroring() async {
    final isScrcpyAvailable = await _isEngineAvailable(scrcpyExePath);
    if (!isScrcpyAvailable) {
      if (mounted) _showEngineMissingDialog();
      return;
    }

    if (_connectionStatus != 'Connected' || (_connectedDevicesList.isEmpty && _connectedDevices.isEmpty)) {
      _showToast(tr('No Android device connected. Please connect via USB or Wi-Fi first.', 'Tidak ada HP Android terhubung. Sambungkan via USB atau Wi-Fi terlebih dahulu.'));
      return;
    }

    if (_selectedDeviceSerial.isEmpty && _connectedDevices.isNotEmpty) {
      _selectedDeviceSerial = _connectedDevices.first;
    }

    final panelPos = await windowManager.getPosition();
    final panelSize = await windowManager.getSize();
    final startX = (panelPos.dx + panelSize.width - 7 + _gapBetweenWindows).toInt();
    final startY = panelPos.dy.toInt();

    List<String> args = [];

    if (_scrcpyMode == 'virtual') {
      // 0. MODE VIRTUAL DISPLAY (Layar Desktop Android Terpisah — Scrcpy 3.0+)
      args = [
        "--new-display=$_virtualDisplaySize",
        "--video-bit-rate", "${_selectedBitrate}M",
        "--max-fps", "$_selectedFps",
        "--shortcut-mod", "lalt,lctrl",
        "--window-x", startX.toString(),
        "--window-y", startY.toString(),
      ];
      if (_virtualDisplayAppPackage.isNotEmpty) {
        args.add("--start-app=$_virtualDisplayAppPackage");
      }
      if (_selectedCodec == 'h265') args.addAll(["--video-codec", "h265"]);
      if (_chkAlwaysTop) args.add("--always-on-top");
      if (!_chkAudioToPC) args.add("--no-audio");
      if (_chkStayAwake) args.add("--stay-awake");
    } else if (_scrcpyMode == 'camera') {
      // 1. MODE WEBCAM PC (Format Tegak Bentuk HP)
      final int captureOrientation = _cameraOrientation == 'portrait'
          ? (_cameraFacing == 'front' ? 270 : 90)
          : 0;

      args = [
        "--video-source=camera",
        "--camera-facing=$_cameraFacing",
        "--camera-size=1920x1080",
        "--capture-orientation=$captureOrientation",
        "--max-fps", "$_selectedFps",
        "--shortcut-mod", "lalt,lctrl",
        "--window-x", startX.toString(),
        "--window-y", startY.toString(),
      ];

      if (_cameraOrientation == 'portrait') {
        args.addAll(["--window-height", "520"]);
      } else {
        args.addAll(["--window-width", "640"]);
      }

      if (_chkAlwaysTop) args.add("--always-on-top");
      if (!_chkAudioToPC) args.add("--no-audio");
      _webcamStreamingTimer?.cancel();
      _webcamStreamingSeconds = 0;
      _webcamStreamingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted || _scrcpyProcess == null || _scrcpyMode != 'camera') {
          timer.cancel();
          return;
        }
        _updateState(() {
          _webcamStreamingSeconds++;
        });
      });
      _showToast(tr("Starting PC Webcam (${_cameraFacing == 'front' ? 'Front Camera' : 'Back Camera'}, ${_cameraOrientation == 'portrait' ? 'portrait' : 'landscape'})...", "Memulai Webcam PC (${_cameraFacing == 'front' ? 'Kamera Depan' : 'Kamera Belakang'}, bentuk ${_cameraOrientation == 'portrait' ? 'HP tegak' : 'mendatar'})..."));
    } else if (_scrcpyMode == 'audio') {
      // 2. MODE AUDIO / MIC SAJA (Headless Studio Mic - Tanpa Jendela SDL TV Hijau Kuno)
      args.addAll([
        "--no-video",
        "--no-window",
        "--audio-source=mic",
      ]);
      _micStreamingTimer?.cancel();
      _micStreamingSeconds = 0;
      _micStreamingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted || _scrcpyProcess == null || _scrcpyMode != 'audio') {
          timer.cancel();
          return;
        }
        _updateState(() {
          _micStreamingSeconds++;
        });
      });
      _showToast(tr("Studio Mic Phone to PC active...", "Studio Mic HP ke PC aktif..."));
    } else if (_scrcpyMode == 'otg') {
      // 3. MODE OTG HARDWARE HID (Keyboard Fisik + Mouse Bebas/Game)
      args = [
        "--keyboard=uhid",
        if (_otgMouseMode == 'uhid') "--mouse=uhid" else "--mouse=sdk",
        "--video-bit-rate", "${_selectedBitrate}M",
        "--max-fps", "$_selectedFps",
        "--shortcut-mod", "lalt,lctrl",
        "--window-x", startX.toString(),
        "--window-y", startY.toString(),
      ];
      if (_selectedResolution == '1080p') {
        args.addAll(["--max-size", "1080"]);
      } else if (_selectedResolution == '720p') {
        args.addAll(["--max-size", "720"]);
      }
      if (_chkAlwaysTop) args.add("--always-on-top");
      if (_chkScreenOff) args.add("--turn-screen-off");
      if (!_chkAudioToPC) args.add("--no-audio");
      _otgActiveTimer?.cancel();
      _otgActiveSeconds = 0;
      _otgActiveTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted || _scrcpyProcess == null || _scrcpyMode != 'otg') {
          timer.cancel();
          return;
        }
        _updateState(() {
          _otgActiveSeconds++;
        });
      });
      final mouseDesc = _otgMouseMode == 'uhid'
          ? tr('Cursor Locked (Press LAlt to release)', 'Kursor Terkunci (Tekan LAlt untuk lepas)')
          : tr('Free Cursor In/Out', 'Kursor Bebas Keluar Masuk');
      _showToast(tr("Starting OTG HID Control mode ($mouseDesc)...", "Memulai mode Kontrol OTG HID ($mouseDesc)..."));
    } else {
      // 4. MODE MIRRORING LAYAR NORMAL
      // Jangan paksa lebar & tinggi agar ukuran jendela leluasa, alami, dan bebas diperbesar user dengan mouse
      args = [
        "--video-bit-rate", "${_selectedBitrate}M",
        "--max-fps", "$_selectedFps",
        "--shortcut-mod", "lalt,lctrl",
        "--window-x", startX.toString(),
        "--window-y", startY.toString(),
      ];

      if (_selectedResolution == '1080p') {
        args.addAll(["--max-size", "1080"]);
      } else if (_selectedResolution == '720p') {
        args.addAll(["--max-size", "720"]);
      } else if (_selectedResolution == '480p') {
        args.addAll(["--max-size", "480"]);
      }

      if (_selectedCodec == 'h265') {
        args.addAll(["--video-codec", "h265"]);
      }

      if (_chkScreenOff) args.add("--turn-screen-off");
      if (_chkAlwaysTop) args.add("--always-on-top");
      if (!_chkAudioToPC) args.add("--no-audio");
      if (_chkStayAwake) args.add("--stay-awake");
      if (_chkShowTouches) args.add("--show-touches");
      if (_chkPowerOffOnClose) args.add("--power-off-on-close");
    }

    if (_chkRecordScreen && _scrcpyMode != 'otg') {
      final videoDir = Directory('$_userHomeDir/Videos/Scrcpy_Recordings');
      if (!videoDir.existsSync()) videoDir.createSync(recursive: true);
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final ext = _recordFormat == 'mkv' ? 'mkv' : 'mp4';
      final recordPath = "${videoDir.path}/record_$timestamp.$ext";
      args.addAll(["--record", recordPath, "--record-format", ext]);
      if (_scrcpyMode == 'camera') {
        final int captureOrientation = _cameraOrientation == 'portrait'
            ? (_cameraFacing == 'front' ? 270 : 90)
            : 0;
        args.addAll(["--record-orientation", "$captureOrientation"]);
      }
      _showToast(tr("Recording video ($ext) to Videos folder...", "Merekam video ($ext) ke folder Videos..."));
    }

    final serial = _selectedDeviceSerial;
    final dev = _connectedDevicesList.where((d) => d.serial == serial).firstOrNull;
    final winTitle = _getDeviceWindowTitle(dev, serial);

    args.addAll(["--window-title", winTitle]);
    if (serial.isNotEmpty) {
      args.addAll(["-s", serial]);
    }

    try {
      _scrcpyProcess = await Process.start(
        scrcpyExePath,
        args,
        environment: {
          'SCRCPY_ICON_PATH': scrcpyIconPath,
          'SCRCPY_ICON_DIR': File(scrcpyIconPath).parent.path,
        },
      );
      if (serial.isNotEmpty) {
        _activeScrcpyProcesses[serial] = _scrcpyProcess!;
        if (!_mirroredSerialOrder.contains(serial)) {
          _mirroredSerialOrder.add(serial);
        }
      }
      _dockMirrorWindowNextToPanel(serial, winTitle);
      if (mounted) {
        _updateState(() {
          _isDisplayOff = _chkScreenOff;
        });
      }
      _scrcpyProcess?.exitCode.then((code) {
        if (mounted) {
          _updateState(() {
            _scrcpyProcess = null;
            if (serial.isNotEmpty) {
              _activeScrcpyProcesses.remove(serial);
              _deviceHwnds.remove(serial);
              _mirroredSerialOrder.remove(serial);
            }
            if (_deviceHwnds.isNotEmpty) {
              _scrcpyHwnd = _deviceHwnds.values.first;
            } else {
              _scrcpyHwnd = 0;
            }
            _isDisplayOff = false;
            _androidOrientationMode = 0;
            _micStreamingTimer?.cancel();
            _micStreamingSeconds = 0;
            _webcamStreamingTimer?.cancel();
            _webcamStreamingSeconds = 0;
            _otgActiveTimer?.cancel();
            _otgActiveSeconds = 0;
          });
          _syncScrcpyToPanel();
        }
      });
      if (mounted) _updateState(() {});
    } catch (e) {
      debugPrint("Gagal menjalankan scrcpy: $e");
      if (mounted) {
        _showEngineMissingDialog();
      }
    }
  }

  void _toggleMirroring() {
    if (_scrcpyProcess != null || _activeScrcpyProcesses.isNotEmpty) {
      _stopAllMirroring();
    } else {
      _startMirroring();
    }
  }

  void _toggleMirrorSingleDevice(String serial) async {
    if (_activeScrcpyProcesses.containsKey(serial)) {
      final proc = _activeScrcpyProcesses.remove(serial);
      final hwnd = _deviceHwnds.remove(serial);
      _mirroredSerialOrder.remove(serial);
      if (serial == _selectedDeviceSerial) {
        if (_activeScrcpyProcesses.isNotEmpty) {
          _selectedDeviceSerial = _activeScrcpyProcesses.keys.first;
          _scrcpyProcess = _activeScrcpyProcesses.values.first;
        } else {
          _scrcpyProcess = null;
        }
      }
      if (_scrcpyHwnd == hwnd) {
        _scrcpyHwnd = _deviceHwnds.values.firstOrNull ?? 0;
      }
      if (mounted) _updateState(() {});
      if (proc != null) {
        if (_chkRecordScreen) {
          _showToast(tr("Finalizing recording for $serial...", "Memfinalisasi rekaman $serial..."));
        } else {
          _showToast(tr("Closing mirror for $serial...", "Menutup mirror $serial..."));
        }
        await _gracefullyStopScrcpy(proc, hwnd: hwnd);
        _showToast(tr("Mirroring for $serial stopped.", "Mirroring $serial dihentikan."));
      }
      _syncScrcpyToPanel();
      return;
    }

    final dev = _connectedDevicesList.where((d) => d.serial == serial).firstOrNull;
    final winTitle = _getDeviceWindowTitle(dev, serial);

    final panelPos = await windowManager.getPosition();
    final panelSize = await windowManager.getSize();
    final offsetIndex = _activeScrcpyProcesses.length;
    final int startX;
    final int startY;
    if (_multiWindowLayout == 'grid' && offsetIndex >= 3) {
      final cols = offsetIndex < 4 ? 2 : 3;
      final c = offsetIndex % cols;
      final r = offsetIndex ~/ cols;
      startX = (panelPos.dx + panelSize.width - 7 + _gapBetweenWindows + (c * 275)).toInt();
      startY = (panelPos.dy.toInt() + (r * 320));
    } else {
      // Langsung mulai di tepi kanan aktual jendela sebelumnya agar tidak melompat/berkedip
      startX = _computeNextDockedStartX(panelPos.dx, panelSize.width);
      startY = panelPos.dy.toInt();
    }
    _fetchDeviceResolutionForSerial(serial);

    List<String> args = [
      "-s", serial,
      "--window-title", winTitle,
      "--video-bit-rate", "${_selectedBitrate}M",
      "--max-fps", "$_selectedFps",
      "--shortcut-mod", "lalt,lctrl",
      "--window-x", startX.toString(),
      "--window-y", startY.toString(),
    ];

    if (_selectedResolution == '1080p') {
      args.addAll(["--max-size", "1080"]);
    } else if (_selectedResolution == '720p') {
      args.addAll(["--max-size", "720"]);
    } else if (_selectedResolution == '480p') {
      args.addAll(["--max-size", "480"]);
    }

    if (_selectedCodec == 'h265') args.addAll(["--video-codec", "h265"]);
    if (_chkScreenOff) args.add("--turn-screen-off");
    if (_chkAlwaysTop) args.add("--always-on-top");
    if (!_chkAudioToPC) args.add("--no-audio");
    if (_chkStayAwake) args.add("--stay-awake");

    try {
      final proc = await Process.start(
        scrcpyExePath,
        args,
        environment: {
          'SCRCPY_ICON_PATH': scrcpyIconPath,
          'SCRCPY_ICON_DIR': File(scrcpyIconPath).parent.path,
        },
      );
      _activeScrcpyProcesses[serial] = proc;
      if (!_mirroredSerialOrder.contains(serial)) {
        _mirroredSerialOrder.add(serial);
      }
      if (_selectedDeviceSerial.isEmpty || _scrcpyProcess == null) {
        _selectedDeviceSerial = serial;
        _scrcpyProcess = proc;
      } else if (serial == _selectedDeviceSerial) {
        _scrcpyProcess = proc;
      }
      _dockMirrorWindowNextToPanel(serial, winTitle);
      proc.exitCode.then((_) {
        _activeScrcpyProcesses.remove(serial);
        _deviceHwnds.remove(serial);
        _mirroredSerialOrder.remove(serial);
        if (_scrcpyProcess == proc) _scrcpyProcess = null;
        if (_scrcpyHwnd == (_deviceHwnds[serial] ?? 0)) {
          _scrcpyHwnd = _deviceHwnds.values.firstOrNull ?? 0;
        }
        if (mounted) _updateState(() {});
        _syncScrcpyToPanel();
      });
      if (mounted) _updateState(() {});
      _showToast(tr("Opening mirror for $winTitle...", "Membuka mirror untuk $winTitle..."));
    } catch (e) {
      _showToast(tr("Failed to mirror $serial: $e", "Gagal mirror $serial: $e"));
      if (mounted) {
        _showEngineMissingDialog();
      }
    }
  }

  void _startMultiMirroringAll() async {
    final onlineDevices = _connectedDevicesList.where((d) => d.state == 'device').toList();
    if (onlineDevices.isEmpty) {
      _showToast(tr('No online devices connected.', 'Tidak ada perangkat online.'));
      return;
    }

    final panelPos = await windowManager.getPosition();
    final panelSize = await windowManager.getSize();

    int idx = 0;
    for (var dev in onlineDevices) {
      if (_activeScrcpyProcesses.containsKey(dev.serial)) {
        idx++;
        continue;
      }

      final winTitle = _getDeviceWindowTitle(dev, dev.serial);
      final int startX;
      final int startY;
      if (_multiWindowLayout == 'grid') {
        final cols = onlineDevices.length <= 2 ? 2 : (onlineDevices.length <= 6 ? 3 : 4);
        final c = idx % cols;
        final r = idx ~/ cols;
        startX = (panelPos.dx + panelSize.width - 7 + _gapBetweenWindows + (c * 275)).toInt();
        startY = (onlineDevices.length <= 2 ? panelPos.dy.toInt() : (panelPos.dy.toInt() + (r * 320)));
      } else {
        startX = (panelPos.dx + panelSize.width - 7 + _gapBetweenWindows + (idx * 310)).toInt();
        startY = panelPos.dy.toInt();
      }

      final bool isMultiFarm = onlineDevices.length >= 4;
      final targetH = panelSize.height.toInt().clamp(480, 720);
      final targetW = (targetH * 0.52).round();
      List<String> args = [
        "-s", dev.serial,
        "--window-title", winTitle,
        "--video-bit-rate", "${_selectedBitrate}M",
        "--max-fps", "$_selectedFps",
        "--shortcut-mod", "lalt,lctrl",
        "--window-x", startX.toString(),
        "--window-y", startY.toString(),
      ];
      if (isMultiFarm) {
        args.addAll([
          "--window-width", targetW.toString(),
          "--window-height", targetH.toString(),
        ]);
      }

      if (_selectedResolution == '1080p') {
        args.addAll(["--max-size", "1080"]);
      } else if (_selectedResolution == '720p') {
        args.addAll(["--max-size", "720"]);
      }
      if (_chkAlwaysTop) args.add("--always-on-top");
      if (_chkScreenOff) args.add("--turn-screen-off");

      try {
        final proc = await Process.start(
          scrcpyExePath,
          args,
          environment: {
            'SCRCPY_ICON_PATH': scrcpyIconPath,
            'SCRCPY_ICON_DIR': File(scrcpyIconPath).parent.path,
          },
        );
        _activeScrcpyProcesses[dev.serial] = proc;
        if (!_mirroredSerialOrder.contains(dev.serial)) {
          _mirroredSerialOrder.add(dev.serial);
        }
        if (_scrcpyProcess == null) {
          _selectedDeviceSerial = dev.serial;
          _scrcpyProcess = proc;
        }
        _dockMirrorWindowNextToPanel(dev.serial, winTitle);
        proc.exitCode.then((_) {
          _activeScrcpyProcesses.remove(dev.serial);
          _deviceHwnds.remove(dev.serial);
          _mirroredSerialOrder.remove(dev.serial);
          if (_scrcpyProcess == proc) _scrcpyProcess = null;
          if (_scrcpyHwnd == (_deviceHwnds[dev.serial] ?? 0)) {
            _scrcpyHwnd = _deviceHwnds.values.firstOrNull ?? 0;
          }
          if (mounted) _updateState(() {});
          _syncScrcpyToPanel();
        });
      } catch (_) {}

      idx++;
      await Future.delayed(const Duration(milliseconds: 300));
    }

    if (mounted) _updateState(() {});
    _showToast(tr("Opening ${onlineDevices.length} mirror windows side-by-side...", "Membuka ${onlineDevices.length} jendela mirroring berdampingan..."));
  }

  Future<void> _stopAllMirroring() async {
    final procs = List<Process>.from(_activeScrcpyProcesses.values);
    if (_scrcpyProcess != null && !procs.contains(_scrcpyProcess)) {
      procs.add(_scrcpyProcess!);
    }
    _activeScrcpyProcesses.clear();
    _scrcpyProcess = null;

    final scrcpyHwnd = _getScrcpyHwnd();
    _scrcpyHwnd = 0;
    _deviceHwnds.clear();
    _mirroredSerialOrder.clear();
    _isDisplayOff = false;
    _androidOrientationMode = 0;
    _syncTimer?.cancel();
    _micStreamingTimer?.cancel();
    _micStreamingSeconds = 0;
    _webcamStreamingTimer?.cancel();
    _webcamStreamingSeconds = 0;
    _otgActiveTimer?.cancel();
    _otgActiveSeconds = 0;
    if (mounted) _updateState(() {});

    if (procs.isNotEmpty) {
      if (_chkRecordScreen) {
        _showToast(tr("Saving & finalizing video recording...", "Menyimpan & memfinalisasi rekaman video..."));
      }
      for (var proc in procs) {
        await _gracefullyStopScrcpy(proc, hwnd: scrcpyHwnd);
      }
      if (_chkRecordScreen) {
        _showToast(tr("Video recording saved in Videos folder.", "Rekaman video tersimpan rapi di folder Videos."));
      } else {
        _showToast(tr("All mirroring windows closed.", "Semua jendela mirroring ditutup."));
      }
    }
  }


  void _switchScrcpyMode(String mode) async {
    if (_scrcpyMode == mode && (_scrcpyProcess != null || _activeScrcpyProcesses.isNotEmpty)) {
      _showToast(tr('${_getModeLabel(mode)} mode is currently active', 'Mode ${_getModeLabel(mode)} sedang aktif'));
      return;
    }

    _updateState(() {
      _scrcpyMode = mode;
    });

    final bool isRunning = _scrcpyProcess != null || _activeScrcpyProcesses.isNotEmpty;
    if (isRunning) {
      _showToast(tr('Switching to ${_getModeLabel(mode)} mode...', 'Beralih ke mode ${_getModeLabel(mode)}...'));
      await _stopAllMirroring();
      await Future.delayed(const Duration(milliseconds: 300));
      _startMirroring();
    } else {
      _showToast(tr('${_getModeLabel(mode)} mode selected. Starting...', 'Mode ${_getModeLabel(mode)} dipilih. Memulai...'));
      _startMirroring();
    }
  }

  String _getModeLabel(String mode) {
    switch (mode) {
      case 'virtual':
        return tr('Virtual', 'Virtual');
      case 'camera':
        return 'Webcam';
      case 'audio':
        return 'Mic';
      case 'otg':
        return 'OTG';
      case 'screen':
      default:
        return tr('Screen', 'Layar');
    }
  }


}
