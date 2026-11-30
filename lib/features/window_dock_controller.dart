part of '../main.dart';

extension _WindowDockControllerExt on _DashboardPanelState {
  void _applyDarkDwmTheme() {
    if (!Platform.isWindows || Platform.environment['FLUTTER_TEST'] == 'true') return;
    try {
      final title0Ptr = TEXT('ScrcpyDock');
      final title1Ptr = TEXT('Scrcpy Control Panel');
      final title2Ptr = TEXT('scrcpy_premium_panel');
      final classPtr = TEXT('FLUTTER_RUNNER_WIN32_WINDOW');
      var hwnd = FindWindow(classPtr, title0Ptr);
      if (hwnd == 0) hwnd = FindWindow(classPtr, title1Ptr);
      if (hwnd == 0) hwnd = FindWindow(classPtr, title2Ptr);
      if (hwnd == 0) hwnd = FindWindow(classPtr, nullptr);
      free(title0Ptr);
      free(title1Ptr);
      free(title2Ptr);
      free(classPtr);
      if (hwnd == 0) return;

      final pvDarkMode = calloc<BOOL>()..value = 1;
      DwmSetWindowAttribute(hwnd, 20, pvDarkMode, sizeOf<BOOL>());
      free(pvDarkMode);

      final pvBorderColor = calloc<COLORREF>()..value = 0xFFFFFFFE;
      DwmSetWindowAttribute(hwnd, 34, pvBorderColor, sizeOf<COLORREF>());
      free(pvBorderColor);

      final pvCorner = calloc<DWORD>()..value = 2; // DWMWCP_ROUND
      DwmSetWindowAttribute(hwnd, 33, pvCorner, sizeOf<DWORD>());
      free(pvCorner);
    } catch (_) {}
  }

  int _getScrcpyHwnd() {
    if (!Platform.isWindows) return 0;
    if (_selectedDeviceSerial.isNotEmpty && _deviceHwnds.containsKey(_selectedDeviceSerial)) {
      final h = _deviceHwnds[_selectedDeviceSerial]!;
      if (h != 0 && IsWindow(h) != 0) return h;
    }
    if (_scrcpyHwnd != 0 && IsWindow(_scrcpyHwnd) != 0) {
      return _scrcpyHwnd;
    }
    for (var h in _deviceHwnds.values) {
      if (h != 0 && IsWindow(h) != 0) return h;
    }
    final classSdl = TEXT('SDL_app');
    var hwnd = FindWindow(classSdl, nullptr);
    free(classSdl);
    if (hwnd == 0) {
      final classScrcpy = TEXT('scrcpy');
      hwnd = FindWindow(classScrcpy, nullptr);
      free(classScrcpy);
    }
    if (hwnd != 0) _scrcpyHwnd = hwnd;
    return hwnd;
  }

  void _focusScrcpyWindow() {
    if (!Platform.isWindows || Platform.environment['FLUTTER_TEST'] == 'true') return;
    final scrcpyHwnd = _getScrcpyHwnd();
    if (scrcpyHwnd == 0) return;
    try {
      final currentThreadId = GetCurrentThreadId();
      final targetThreadId = GetWindowThreadProcessId(scrcpyHwnd, nullptr);
      if (currentThreadId != targetThreadId) {
        AttachThreadInput(currentThreadId, targetThreadId, TRUE);
      }
      SetForegroundWindow(scrcpyHwnd);
      SetFocus(scrcpyHwnd);
      if (currentThreadId != targetThreadId) {
        AttachThreadInput(currentThreadId, targetThreadId, FALSE);
      }
    } catch (_) {}
  }

  void _sendScrcpyScreenPower({required bool turnOff}) async {
    final scrcpyHwnd = _getScrcpyHwnd();
    if (scrcpyHwnd == 0 || Platform.environment['FLUTTER_TEST'] == 'true') {
      if (mounted) {
        _updateState(() {
          _isDisplayOff = turnOff;
        });
      }
      return;
    }

    try {
      final currentThreadId = GetCurrentThreadId();
      final targetThreadId = GetWindowThreadProcessId(scrcpyHwnd, nullptr);

      if (currentThreadId != targetThreadId) {
        AttachThreadInput(currentThreadId, targetThreadId, TRUE);
      }
      SetForegroundWindow(scrcpyHwnd);
      SetFocus(scrcpyHwnd);
      if (currentThreadId != targetThreadId) {
        AttachThreadInput(currentThreadId, targetThreadId, FALSE);
      }

      await Future.delayed(const Duration(milliseconds: 60));

      if (turnOff) {
        // Alt + O
        _callKeybdEvent(0xA4, 0x38, 0, 0); // LALT down
        await Future.delayed(const Duration(milliseconds: 25));
        _callKeybdEvent(0x4F, 0x18, 0, 0); // 'O' down
        await Future.delayed(const Duration(milliseconds: 25));
        _callKeybdEvent(0x4F, 0x18, _keyeventfKeyup, 0); // 'O' up
        _callKeybdEvent(0xA4, 0x38, _keyeventfKeyup, 0); // LALT up

        PostMessage(scrcpyHwnd, 0x0104, 0x4F, 0x20180001); // WM_SYSKEYDOWN
        PostMessage(scrcpyHwnd, 0x0105, 0x4F, 0xE0180001); // WM_SYSKEYUP
      } else {
        // Shift + Alt + O
        _callKeybdEvent(0xA0, 0x2A, 0, 0); // LSHIFT down
        _callKeybdEvent(0xA4, 0x38, 0, 0); // LALT down
        await Future.delayed(const Duration(milliseconds: 25));
        _callKeybdEvent(0x4F, 0x18, 0, 0); // 'O' down
        await Future.delayed(const Duration(milliseconds: 25));
        _callKeybdEvent(0x4F, 0x18, _keyeventfKeyup, 0); // 'O' up
        _callKeybdEvent(0xA4, 0x38, _keyeventfKeyup, 0); // LALT up
        _callKeybdEvent(0xA0, 0x2A, _keyeventfKeyup, 0); // LSHIFT up

        PostMessage(scrcpyHwnd, 0x0104, 0x4F, 0x20180001);
        PostMessage(scrcpyHwnd, 0x0105, 0x4F, 0xE0180001);
      }

      if (mounted) {
        _updateState(() {
          _isDisplayOff = turnOff;
        });
      }
    } catch (e) {
      debugPrint("Gagal kirim shortcut layar: $e");
    }
  }


  Future<void> _gracefullyStopScrcpy(Process proc, {int? hwnd}) async {
    try {
      if (Platform.isWindows && hwnd != null && hwnd != 0 && IsWindow(hwnd) != 0) {
        PostMessage(hwnd, 0x0010, 0, 0); // WM_CLOSE
      }

      if (Platform.environment['FLUTTER_TEST'] != 'true') {
        if (Platform.isWindows) {
          try {
            await Process.run('taskkill', ['/pid', proc.pid.toString()]);
          } catch (_) {}
        } else {
          try {
            await Process.run('kill', ['-15', proc.pid.toString()]); // SIGTERM
          } catch (_) {}
        }
      }

      await proc.exitCode.timeout(const Duration(milliseconds: 1500), onTimeout: () {
        proc.kill();
        return -1;
      });
    } catch (_) {
      try {
        proc.kill();
      } catch (_) {}
    }
  }


  bool _isWindowFullscreen(int hwnd) {
    if (!Platform.isWindows || Platform.environment['FLUTTER_TEST'] == 'true') return false;
    if (hwnd == 0 || IsWindow(hwnd) == 0 || IsIconic(hwnd) != 0) return false;

    final winRect = calloc<RECT>();
    final monitorInfo = calloc<MONITORINFO>();
    try {
      if (GetWindowRect(hwnd, winRect) == 0) return false;
      final hMonitor = MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST);
      if (hMonitor == 0) return false;
      monitorInfo.ref.cbSize = sizeOf<MONITORINFO>();
      if (GetMonitorInfo(hMonitor, monitorInfo) == 0) return false;

      final mon = monitorInfo.ref.rcMonitor;
      return winRect.ref.left <= mon.left + 2 &&
          winRect.ref.top <= mon.top + 2 &&
          winRect.ref.right >= mon.right - 2 &&
          winRect.ref.bottom >= mon.bottom - 2;
    } finally {
      calloc.free(winRect);
      calloc.free(monitorInfo);
    }
  }

  bool _isWindowFullscreenOrMaximized(int hwnd) {
    if (!Platform.isWindows || Platform.environment['FLUTTER_TEST'] == 'true') return false;
    if (hwnd == 0 || IsWindow(hwnd) == 0) return false;
    return IsZoomed(hwnd) != 0 || _isWindowFullscreen(hwnd);
  }

  void _toggleDockLock() {
    final willLock = !_isDockLocked;
    _updateState(() {
      _isDockLocked = willLock;
    });
    _saveUserSettings();
    if (willLock) {
      _showToast(tr(
        'Dock attached — Phone window synced to panel',
        'Dock ditempel — Layar HP kembali menempel ke panel',
      ));
      _syncScrcpyToPanel();
    } else {
      _showToast(tr(
        'Dock detached — Phone window is free to move or fullscreen',
        'Dock dilepas — Layar HP bebas digeser atau fullscreen',
      ));
    }
  }

  Future<void> _fetchDeviceResolutionForSerial(String serial) async {
    if (serial.isEmpty || Platform.environment['FLUTTER_TEST'] == 'true') return;
    try {
      final res = await Process.run(adbExePath, ['-s', serial, 'shell', 'wm', 'size'])
          .timeout(const Duration(seconds: 3));
      final out = res.stdout.toString();
      // Prefer Override size if set, otherwise Physical size
      final overrideMatch = RegExp(r'Override size:\s*(\d+)x(\d+)').firstMatch(out);
      final physicalMatch = RegExp(r'Physical size:\s*(\d+)x(\d+)').firstMatch(out);
      final match = overrideMatch ?? physicalMatch ?? RegExp(r'(\d+)x(\d+)').firstMatch(out);
      if (match != null) {
        final w = int.parse(match.group(1)!);
        final h = int.parse(match.group(2)!);
        if (w > 0 && h > 0) {
          _deviceResolutions[serial] = Size(w.toDouble(), h.toDouble());
          if (serial == _selectedDeviceSerial || _selectedDeviceSerial.isEmpty) {
            _deviceScreenWidth = w;
            _deviceScreenHeight = h;
          }
        }
      }
    } catch (_) {}
  }

  String? _findSerialForHwnd(int hwnd) {
    for (final entry in _deviceHwnds.entries) {
      if (entry.value == hwnd) return entry.key;
    }
    if (hwnd == _scrcpyHwnd && _selectedDeviceSerial.isNotEmpty) {
      return _selectedDeviceSerial;
    }
    return null;
  }

  double? _getTargetAspectRatioForHwnd(int hwnd, int clientW, int clientH) {
    if (_scrcpyMode == 'camera') {
      return _cameraOrientation == 'portrait' ? (9.0 / 16.0) : (16.0 / 9.0);
    }
    final serial = _findSerialForHwnd(hwnd);
    final res = serial != null ? _deviceResolutions[serial] : null;
    if (res == null || res.width <= 0 || res.height <= 0) {
      if (serial != null && serial.isNotEmpty) {
        _fetchDeviceResolutionForSerial(serial);
      }
      // Hanya pakai fallback global jika hanya 1 perangkat terhubung agar HP & Tablet tidak pernah tertukar rasio
      if (_connectedDevicesList.length <= 1 &&
          (serial == null || serial == _selectedDeviceSerial) &&
          _deviceScreenWidth > 0 &&
          _deviceScreenHeight > 0) {
        final maxDim = math.max(_deviceScreenWidth, _deviceScreenHeight).toDouble();
        final minDim = math.min(_deviceScreenWidth, _deviceScreenHeight).toDouble();
        return clientW > clientH ? (maxDim / minDim) : (minDim / maxDim);
      }
      return null;
    }
    final maxDim = math.max(res.width, res.height);
    final minDim = math.min(res.width, res.height);
    if (minDim <= 0) return null;
    return clientW > clientH ? (maxDim / minDim) : (minDim / maxDim);
  }

  int _computeNextDockedStartX(double panelX, double panelWidth) {
    int nextX = (panelX + panelWidth - 7 + _gapBetweenWindows).toInt();
    if (!Platform.isWindows || Platform.environment['FLUTTER_TEST'] == 'true') {
      return nextX + (_activeScrcpyProcesses.length * 310);
    }
    final rect = calloc<RECT>();
    try {
      for (final s in _mirroredSerialOrder) {
        final h = _deviceHwnds[s] ?? 0;
        if (h != 0 && IsWindow(h) != 0 && IsIconic(h) == 0 && !_isWindowFullscreenOrMaximized(h)) {
          if (GetWindowRect(h, rect) != 0) {
            final rightEdge = rect.ref.right + _gapBetweenWindows.toInt();
            if (rightEdge > nextX) nextX = rightEdge;
          }
        }
      }
    } finally {
      calloc.free(rect);
    }
    return nextX;
  }

  bool _snapWindowToAspectRatio(int hwnd, {bool force = false, bool? resizedWidthMostly}) {
    if (!Platform.isWindows) return false;
    if (hwnd == 0 || IsWindow(hwnd) == 0 || IsIconic(hwnd) != 0) return false;
    if (Platform.environment['FLUTTER_TEST'] == 'true') return false;
    if (!force && (!_isDockLocked || _isWindowFullscreenOrMaximized(hwnd))) return false;

    // Masa tenang 700ms setelah jendela baru muncul agar tidak bentrok dengan inisialisasi SDL (anti kedip)
    final spawnTime = _windowSpawnTimes[hwnd];
    if (!force && spawnTime != null && DateTime.now().difference(spawnTime).inMilliseconds < 700) {
      return false;
    }

    final winRect = calloc<RECT>();
    final clientRect = calloc<RECT>();
    try {
      if (GetWindowRect(hwnd, winRect) == 0) return false;
      if (GetClientRect(hwnd, clientRect) == 0) return false;

      final winW = winRect.ref.right - winRect.ref.left;
      final winH = winRect.ref.bottom - winRect.ref.top;
      final clientW = clientRect.ref.right - clientRect.ref.left;
      final clientH = clientRect.ref.bottom - clientRect.ref.top;

      if (clientW <= 40 || clientH <= 40) return false;

      final borderW = winW - clientW;
      final borderH = winH - clientH;

      // Hitung target aspect ratio khusus untuk device pemilik jendela ini (HP vs Tablet berbeda!)
      final targetRatio = _getTargetAspectRatioForHwnd(hwnd, clientW, clientH);
      if (targetRatio == null || targetRatio <= 0.05) return false;

      final currentRatio = clientW / clientH;
      final ratioDiff = (currentRatio - targetRatio).abs();

      // Jika rasio berbeda > 0.015 (ada bar hitam di layar) atau dipaksa tombol Rapikan
      if (force || ratioDiff > 0.015) {
        int newClientW;
        int newClientH;

        if (resizedWidthMostly == true) {
          // User mengubah lebar jendela -> sesuaikan tinggi secara proporsional
          newClientW = clientW;
          newClientH = (newClientW / targetRatio).round();
        } else if (resizedWidthMostly == false) {
          // User mengubah tinggi jendela -> sesuaikan lebar secara proporsional
          newClientH = clientH;
          newClientW = (newClientH * targetRatio).round();
        } else {
          // Penyelarasan proporsional: jaga luas area agar vertikal & horizontal sama-sama pas
          final area = clientW * clientH;
          newClientW = math.sqrt(area * targetRatio).round();
          newClientH = (newClientW / targetRatio).round();
        }

        // Batasi skala secara proporsional bersama (vertikal & horizontal) sesuai batas monitor aktif
        int maxClientW = 2560;
        int maxClientH = 1600;
        final monitorInfo = calloc<MONITORINFO>();
        try {
          final hMonitor = MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST);
          if (hMonitor != 0) {
            monitorInfo.ref.cbSize = sizeOf<MONITORINFO>();
            if (GetMonitorInfo(hMonitor, monitorInfo) != 0) {
              final work = monitorInfo.ref.rcWork;
              maxClientW = ((work.right - work.left) - borderW).clamp(320, 4096);
              maxClientH = ((work.bottom - work.top) - borderH).clamp(320, 2560);
            }
          }
        } finally {
          calloc.free(monitorInfo);
        }
        const int minClientW = 180;
        const int minClientH = 200;

        if (newClientW > maxClientW) {
          newClientW = maxClientW;
          newClientH = (newClientW / targetRatio).round();
        }
        if (newClientH > maxClientH) {
          newClientH = maxClientH;
          newClientW = (newClientH * targetRatio).round();
        }
        if (newClientW < minClientW) {
          newClientW = minClientW;
          newClientH = (newClientW / targetRatio).round();
        }
        if (newClientH < minClientH) {
          newClientH = minClientH;
          newClientW = (newClientH * targetRatio).round();
        }

        final newWinW = newClientW + borderW;
        final newWinH = newClientH + borderH;

        if ((newWinW - winW).abs() > 2 || (newWinH - winH).abs() > 2) {
          SetWindowPos(
            hwnd,
            0,
            winRect.ref.left,
            winRect.ref.top,
            newWinW,
            newWinH,
            SWP_NOZORDER | SWP_NOACTIVATE,
          );
          // Simpan ukuran baru secara langsung agar timer 150ms tidak memicu snap ulang (anti kedip)
          _lastObservedWindowSizes[hwnd] = Size(newWinW.toDouble(), newWinH.toDouble());
          return true;
        }
      }
    } finally {
      calloc.free(winRect);
      calloc.free(clientRect);
    }
    return false;
  }

  void _scaleActiveScrcpyWindow(double factor) {
    if (!Platform.isWindows || Platform.environment['FLUTTER_TEST'] == 'true') return;
    final hwnd = _getScrcpyHwnd();
    if (hwnd == 0 || IsWindow(hwnd) == 0 || IsIconic(hwnd) != 0) {
      _showToast(tr('No active mirror window to resize', 'Belum ada layar mirror aktif'));
      return;
    }
    if (_isWindowFullscreenOrMaximized(hwnd)) {
      _showToast(tr('Exit Fullscreen/Maximize first to resize', 'Keluar dari Fullscreen/Maximize dulu untuk ubah ukuran'));
      return;
    }

    final winRect = calloc<RECT>();
    final clientRect = calloc<RECT>();
    final monitorInfo = calloc<MONITORINFO>();
    try {
      if (GetWindowRect(hwnd, winRect) == 0 || GetClientRect(hwnd, clientRect) == 0) return;

      final winW = winRect.ref.right - winRect.ref.left;
      final winH = winRect.ref.bottom - winRect.ref.top;
      final clientW = clientRect.ref.right - clientRect.ref.left;
      final clientH = clientRect.ref.bottom - clientRect.ref.top;
      if (clientW <= 40 || clientH <= 40) return;

      final borderW = winW - clientW;
      final borderH = winH - clientH;
      final ratio = _getTargetAspectRatioForHwnd(hwnd, clientW, clientH) ?? (clientW / clientH);

      int maxClientW = 2560;
      int maxClientH = 1600;
      final hMonitor = MonitorFromWindow(hwnd, MONITOR_DEFAULTTONEAREST);
      if (hMonitor != 0) {
        monitorInfo.ref.cbSize = sizeOf<MONITORINFO>();
        if (GetMonitorInfo(hMonitor, monitorInfo) != 0) {
          final work = monitorInfo.ref.rcWork;
          maxClientW = ((work.right - work.left) - borderW).clamp(320, 4096);
          maxClientH = ((work.bottom - work.top) - borderH).clamp(320, 2560);
        }
      }

      int newClientH = (clientH * factor).round();
      int newClientW = (newClientH * ratio).round();

      if (newClientW > maxClientW) {
        newClientW = maxClientW;
        newClientH = (newClientW / ratio).round();
      }
      if (newClientH > maxClientH) {
        newClientH = maxClientH;
        newClientW = (newClientH * ratio).round();
      }
      if (newClientW < 180) {
        newClientW = 180;
        newClientH = (newClientW / ratio).round();
      }
      if (newClientH < 220) {
        newClientH = 220;
        newClientW = (newClientH * ratio).round();
      }

      final newWinW = newClientW + borderW;
      final newWinH = newClientH + borderH;

      SetWindowPos(
        hwnd,
        0,
        winRect.ref.left,
        winRect.ref.top,
        newWinW,
        newWinH,
        SWP_NOZORDER | SWP_NOACTIVATE,
      );
      _lastObservedWindowSizes[hwnd] = Size(newWinW.toDouble(), newWinH.toDouble());
      _syncScrcpyToPanel();
    } finally {
      calloc.free(winRect);
      calloc.free(clientRect);
      calloc.free(monitorInfo);
    }
  }

  void _resetActiveScrcpyWindowSize() async {
    if (!Platform.isWindows || Platform.environment['FLUTTER_TEST'] == 'true') return;
    final hwnd = _getScrcpyHwnd();
    if (hwnd == 0 || IsWindow(hwnd) == 0 || IsIconic(hwnd) != 0) {
      _showToast(tr('No active mirror window to fit', 'Belum ada layar mirror aktif'));
      return;
    }
    if (_isWindowFullscreenOrMaximized(hwnd)) {
      ShowWindow(hwnd, SW_RESTORE);
      await Future.delayed(const Duration(milliseconds: 100));
    }

    final serial = _findSerialForHwnd(hwnd);
    if (serial != null && serial.isNotEmpty && !_deviceResolutions.containsKey(serial)) {
      await _fetchDeviceResolutionForSerial(serial);
    }

    final panelSize = await windowManager.getSize();
    final winRect = calloc<RECT>();
    final clientRect = calloc<RECT>();
    try {
      if (GetWindowRect(hwnd, winRect) == 0 || GetClientRect(hwnd, clientRect) == 0) return;
      final winW = winRect.ref.right - winRect.ref.left;
      final winH = winRect.ref.bottom - winRect.ref.top;
      final clientW = clientRect.ref.right - clientRect.ref.left;
      final clientH = clientRect.ref.bottom - clientRect.ref.top;
      if (clientW <= 40 || clientH <= 40) return;

      final borderW = winW - clientW;
      final borderH = winH - clientH;
      final ratio = _getTargetAspectRatioForHwnd(hwnd, clientW, clientH) ?? (clientW / clientH);

      final targetWinH = panelSize.height.round().clamp(400, 900);
      final newClientH = (targetWinH - borderH).clamp(240, 1200);
      final newClientW = (newClientH * ratio).round().clamp(180, 1600);
      final newWinW = newClientW + borderW;
      final newWinH = newClientH + borderH;

      SetWindowPos(
        hwnd,
        0,
        winRect.ref.left,
        winRect.ref.top,
        newWinW,
        newWinH,
        SWP_NOZORDER | SWP_NOACTIVATE,
      );
      _lastObservedWindowSizes[hwnd] = Size(newWinW.toDouble(), newWinH.toDouble());
      _syncScrcpyToPanel();
    } finally {
      calloc.free(winRect);
      calloc.free(clientRect);
    }
  }

  void _snapAllActiveWindowsToAspectRatio({bool force = false}) {
    if (!Platform.isWindows || Platform.environment['FLUTTER_TEST'] == 'true') return;
    final hwnds = <int>{};
    if (_scrcpyHwnd != 0) hwnds.add(_scrcpyHwnd);
    hwnds.addAll(_deviceHwnds.values.where((h) => h != 0));

    bool anyChanged = false;
    for (var h in hwnds) {
      if (_snapWindowToAspectRatio(h, force: force)) {
        anyChanged = true;
      }
    }
    if (anyChanged) {
      _syncScrcpyToPanel();
    }
  }

  void _applyAlwaysOnTopToActiveScrcpyWindows(bool alwaysOnTop) {
    if (!Platform.isWindows || Platform.environment['FLUTTER_TEST'] == 'true') return;
    final hwnds = <int>{};
    if (_scrcpyHwnd != 0 && IsWindow(_scrcpyHwnd) != 0) hwnds.add(_scrcpyHwnd);
    for (final h in _deviceHwnds.values) {
      if (h != 0 && IsWindow(h) != 0) hwnds.add(h);
    }
    final zOrder = alwaysOnTop ? HWND_TOPMOST : HWND_NOTOPMOST;
    for (final h in hwnds) {
      SetWindowPos(h, zOrder, 0, 0, 0, 0, SWP_NOMOVE | SWP_NOSIZE | SWP_NOACTIVATE);
    }
  }

  void _syncScrcpyToPanel() async {
    if (!Platform.isWindows || Platform.environment['FLUTTER_TEST'] == 'true') return;
    if (!_isDockLocked) return;
    if (_isSyncing) return;
    if (_scrcpyHwnd == 0 && _deviceHwnds.isEmpty) return;

    _isSyncing = true;
    try {
      final panelPos = await windowManager.getPosition();
      final panelSize = await windowManager.getSize();
      final zOrder = _chkAlwaysTop ? HWND_TOPMOST : HWND_NOTOPMOST;

      int currentX = (panelPos.dx + panelSize.width - 7 + _gapBetweenWindows).toInt();
      final currentY = panelPos.dy.toInt();

      final rect = calloc<RECT>();

      // Build ordered list of active devices
      final serialsToAlign = <String>[];
      for (var s in _mirroredSerialOrder) {
        if (_activeScrcpyProcesses.containsKey(s) || _deviceHwnds.containsKey(s)) {
          serialsToAlign.add(s);
        }
      }
      for (var s in _activeScrcpyProcesses.keys) {
        if (!serialsToAlign.contains(s)) {
          serialsToAlign.add(s);
        }
      }

      final validEntries = <MapEntry<String, int>>[];
      for (var s in serialsToAlign) {
        final hwnd = _deviceHwnds[s] ?? (_scrcpyHwnd != 0 && s == _selectedDeviceSerial ? _scrcpyHwnd : 0);
        if (hwnd != 0 && IsWindow(hwnd) != 0 && IsIconic(hwnd) == 0 && !_isWindowFullscreenOrMaximized(hwnd)) {
          validEntries.add(MapEntry(s, hwnd));
        }
      }

      // Deteksi otomatis setiap jendela Scrcpy yang aktif di desktop tapi belum terdaftar di validEntries
      int searchHwnd = 0;
      final titleBuf = calloc<Uint16>(512);
      while (true) {
        searchHwnd = FindWindowEx(0, searchHwnd, nullptr, nullptr);
        if (searchHwnd == 0) break;
        if (IsWindow(searchHwnd) == 0 || IsIconic(searchHwnd) != 0 || _isWindowFullscreenOrMaximized(searchHwnd)) continue;

        final len = GetWindowText(searchHwnd, titleBuf.cast(), 512);
        if (len > 0) {
          final t = titleBuf.cast<Utf16>().toDartString();
          if (t.startsWith('Scrcpy [') && !validEntries.any((e) => e.value == searchHwnd)) {
            String matchedSerial = '';
            for (var s in _activeScrcpyProcesses.keys) {
              if (!_deviceHwnds.containsKey(s) || _deviceHwnds[s] == 0) {
                final dev = _connectedDevicesList.where((d) => d.serial == s).firstOrNull;
                final expectedTitle = _getDeviceWindowTitle(dev, s);
                if (t == expectedTitle || t.contains(s)) {
                  matchedSerial = s;
                  break;
                }
              }
            }
            if (matchedSerial.isEmpty) {
              for (var s in _activeScrcpyProcesses.keys) {
                if (!_deviceHwnds.containsKey(s) || _deviceHwnds[s] == 0) {
                  matchedSerial = s;
                  break;
                }
              }
            }
            if (matchedSerial.isNotEmpty) {
              _deviceHwnds[matchedSerial] = searchHwnd;
              validEntries.add(MapEntry(matchedSerial, searchHwnd));
            } else {
              validEntries.add(MapEntry('win_${validEntries.length}', searchHwnd));
            }
          }
        }
      }
      calloc.free(titleBuf);

      if (validEntries.isEmpty) {
        final h = _getScrcpyHwnd();
        if (h != 0 && IsWindow(h) != 0 && IsIconic(h) == 0 && !_isWindowFullscreenOrMaximized(h)) {
          if (GetWindowRect(h, rect) != 0) {
            final curX = rect.ref.left;
            final curY = rect.ref.top;
            if ((curX - currentX).abs() > 2 || (curY - currentY).abs() > 2) {
              SetWindowPos(
                h,
                zOrder,
                currentX,
                currentY,
                0,
                0,
                SWP_NOSIZE | SWP_NOACTIVATE,
              );
            }
          }
        }
      } else if (validEntries.length < 4 || _multiWindowLayout == 'horizontal') {
        // Mode 1 s/d 3 Jendela atau Mode Berdampingan:
        // Ukuran jendela BEBAS diperbesar oleh user (SWP_NOSIZE) untuk pengujian aplikasi & video YouTube.
        // Dock hanya menyelaraskan posisi X & Y tanpa mengecilkan/memaksa lebar & tinggi jendela.
        for (var entry in validEntries) {
          final hwnd = entry.value;
          if (GetWindowRect(hwnd, rect) != 0) {
            final curX = rect.ref.left;
            final curY = rect.ref.top;
            final curW = rect.ref.right - rect.ref.left;

            if ((curX - currentX).abs() > 2 || (curY - currentY).abs() > 2) {
              SetWindowPos(
                hwnd,
                zOrder,
                currentX,
                currentY,
                0,
                0,
                SWP_NOSIZE | SWP_NOACTIVATE,
              );
            }
            currentX += (curW + _gapBetweenWindows).toInt();
          }
        }
      } else {
        // Mode Grid Adaptif (2 hingga 10+ Perangkat Otomatis Pas di Layar)
        final workArea = calloc<RECT>();
        SystemParametersInfo(SPI_GETWORKAREA, 0, workArea, 0);
        final screenLeft = workArea.ref.left;
        final screenTop = workArea.ref.top;
        final screenRight = workArea.ref.right;
        final screenBottom = workArea.ref.bottom;
        final totalWorkWidth = screenRight - screenLeft;
        final totalWorkHeight = screenBottom - screenTop;
        calloc.free(workArea);

        final bool isPanelOnLeft = panelPos.dx < (totalWorkWidth / 2);
        final int gridStartX = isPanelOnLeft
            ? (panelPos.dx + panelSize.width - 7 + _gapBetweenWindows).toInt()
            : (screenLeft + 8);
        final int availableW = isPanelOnLeft
            ? (screenRight - gridStartX - 8).clamp(320, 7680)
            : (panelPos.dx - 8 - _gapBetweenWindows).clamp(320, 7680).toInt();
        final int N = validEntries.length;
        int cols;
        int rows;
        if (N == 2) {
          cols = 2;
          rows = 1;
        } else if (N == 3) {
          cols = availableW >= 850 ? 3 : 2;
          rows = (N / cols).ceil();
        } else if (N == 4) {
          cols = 2;
          rows = 2;
        } else if (N <= 6) {
          cols = 3;
          rows = 2;
        } else if (N <= 8) {
          cols = 4;
          rows = 2;
        } else if (N == 9) {
          cols = 3;
          rows = 3;
        } else if (N <= 12) {
          cols = 4;
          rows = 3;
        } else if (N <= 16) {
          cols = 4;
          rows = 4;
        } else {
          cols = 5;
          rows = (N / cols).ceil();
        }

        final int gap = _gapBetweenWindows.toInt().clamp(2, 6);
        final int gridStartY = (rows == 1) ? panelPos.dy.toInt() : (screenTop + 8);
        final int availableH = (totalWorkHeight - 16).clamp(320, 4320);
        final int effectiveH = (rows == 1)
            ? panelSize.height.toInt().clamp(500, 680)
            : availableH;

        final int cellW = ((availableW - (cols - 1) * gap) / cols).floor();
        final int cellH = ((effectiveH - (rows - 1) * gap) / rows).floor();

        for (int i = 0; i < N; i++) {
          final entry = validEntries[i];
          final hwnd = entry.value;
          final c = i % cols;
          final r = i ~/ cols;

          if (GetWindowRect(hwnd, rect) != 0) {
            final curX = rect.ref.left;
            final curY = rect.ref.top;
            final curW = rect.ref.right - rect.ref.left;
            final curH = rect.ref.bottom - rect.ref.top;

            // Hitung rasio per perangkat (agar tablet tetap proporsional tablet, bukan dipaksa jadi rasio HP)
            double deviceRatio = curH > 0 ? (curW / curH) : 0.52;
            final devRes = _deviceResolutions[entry.key];
            if (devRes != null && devRes.width > 0 && devRes.height > 0) {
              final maxD = math.max(devRes.width, devRes.height);
              final minD = math.min(devRes.width, devRes.height);
              deviceRatio = curW > curH ? (maxD / minD) : (minD / maxD);
            }
            deviceRatio = deviceRatio.clamp(0.35, 2.4);

            int winW;
            int winH;
            if (cellW / cellH > deviceRatio) {
              winH = cellH;
              winW = (cellH * deviceRatio).floor().clamp(120, cellW);
            } else {
              winW = cellW;
              winH = (cellW / deviceRatio).floor().clamp(180, cellH);
            }

            final targetX = gridStartX + c * (cellW + gap);
            final targetY = gridStartY + r * (cellH + gap);

            if ((curX - targetX).abs() > 3 || (curY - targetY).abs() > 3 || (curW - winW).abs() > 3 || (curH - winH).abs() > 3) {
              SetWindowPos(
                hwnd,
                zOrder,
                targetX,
                targetY,
                winW,
                winH,
                SWP_NOACTIVATE,
              );
              _lastObservedWindowSizes[hwnd] = Size(winW.toDouble(), winH.toDouble());
            }
          }
        }
      }

      calloc.free(rect);
    } finally {
      _isSyncing = false;
    }
  }

  void _startBidirectionalSync() {
    _syncTimer?.cancel();
    _syncTimer = Timer.periodic(const Duration(milliseconds: 150), (timer) async {
      if ((_scrcpyHwnd == 0 && _deviceHwnds.isEmpty) || !mounted || Platform.environment['FLUTTER_TEST'] == 'true') return;

      // Clean up dead HWNDs
      _deviceHwnds.removeWhere((k, v) => v == 0 || IsWindow(v) == 0);
      _lastObservedWindowSizes.removeWhere((k, v) => k == 0 || IsWindow(k) == 0);
      _lastResizeTimes.removeWhere((k, v) => k == 0 || IsWindow(k) == 0);
      _lastResizeAxis.removeWhere((k, v) => k == 0 || IsWindow(k) == 0);
      _windowSpawnTimes.removeWhere((k, v) => k == 0 || IsWindow(k) == 0);
      _mirroredSerialOrder.removeWhere((s) => !_activeScrcpyProcesses.containsKey(s) && !_deviceHwnds.containsKey(s));
      if (_scrcpyHwnd != 0 && IsWindow(_scrcpyHwnd) == 0) {
        _scrcpyHwnd = _deviceHwnds.values.firstOrNull ?? 0;
        if (_scrcpyHwnd == 0 && _activeScrcpyProcesses.isEmpty) {
          _scrcpyProcess = null;
          _syncTimer?.cancel();
          if (mounted) _updateState(() {});
          return;
        }
      }

      if (_isRestoring) return;

      // Deteksi otomatis Fullscreen (Alt+F di Scrcpy): lepas Always-On-Top panel sementara
      // agar tidak menutupi layar HP fullscreen, dan tempel balik otomatis saat keluar fullscreen.
      final activeHwnds = <int>{};
      if (_scrcpyHwnd != 0 && IsWindow(_scrcpyHwnd) != 0) activeHwnds.add(_scrcpyHwnd);
      activeHwnds.addAll(_deviceHwnds.values.where((h) => h != 0 && IsWindow(h) != 0));
      final anyFullscreen = activeHwnds.any(_isWindowFullscreen);

      if (anyFullscreen && !_isAutoDetachedForFullscreen) {
        _isAutoDetachedForFullscreen = true;
        if (_chkAlwaysTop) {
          await windowManager.setAlwaysOnTop(false);
        }
      } else if (!anyFullscreen && _isAutoDetachedForFullscreen) {
        _isAutoDetachedForFullscreen = false;
        if (_chkAlwaysTop) {
          await windowManager.setAlwaysOnTop(true);
        }
        if (_isDockLocked) {
          _syncScrcpyToPanel();
        }
      }

      // Jika dock dilepas manual atau sedang fullscreen, bebaskan jendela HP sepenuhnya
      if (!_isDockLocked || anyFullscreen) return;

      final primaryHwnd = _getScrcpyHwnd();
      final isScrcpyMinimized = primaryHwnd != 0 && IsIconic(primaryHwnd) != 0;
      final isPanelMinimized = await windowManager.isMinimized();

      if (isScrcpyMinimized != _lastScrcpyMinimized) {
        _lastScrcpyMinimized = isScrcpyMinimized;
        _lastPanelMinimized = isScrcpyMinimized;
        if (isScrcpyMinimized) {
          if (!isPanelMinimized) await windowManager.minimize();
        } else {
          if (isPanelMinimized) {
            await windowManager.restore();
            _syncScrcpyToPanel();
          }
        }
        return;
      }

      if (isPanelMinimized != _lastPanelMinimized) {
        _lastPanelMinimized = isPanelMinimized;
        _lastScrcpyMinimized = isPanelMinimized;
        if (isPanelMinimized) {
          for (var h in _deviceHwnds.values) {
            if (h != 0 && IsWindow(h) != 0) ShowWindow(h, SW_MINIMIZE);
          }
        } else {
          for (var h in _deviceHwnds.values) {
            if (h != 0 && IsWindow(h) != 0) ShowWindow(h, SW_RESTORE);
          }
          _syncScrcpyToPanel();
        }
        return;
      }

      if (isPanelMinimized || isScrcpyMinimized) return;

      // Auto-Snap Aspect Ratio (Kunci Proporsional Tanpa Area Hitam saat Resize)
      if (_chkAutoFitAspectRatio) {
        final now = DateTime.now();
        final hwnds = <int>{};
        if (_scrcpyHwnd != 0 && IsWindow(_scrcpyHwnd) != 0 && IsIconic(_scrcpyHwnd) == 0) hwnds.add(_scrcpyHwnd);
        for (var h in _deviceHwnds.values) {
          if (h != 0 && IsWindow(h) != 0 && IsIconic(h) == 0) hwnds.add(h);
        }

        final rect = calloc<RECT>();
        for (var h in hwnds) {
          if (GetWindowRect(h, rect) != 0) {
            final curW = rect.ref.right - rect.ref.left;
            final curH = rect.ref.bottom - rect.ref.top;
            final lastSize = _lastObservedWindowSizes[h];

            if (lastSize != null) {
              final diffW = (curW - lastSize.width).abs();
              final diffH = (curH - lastSize.height).abs();
              if (diffW > 4 || diffH > 4) {
                // Sedang di-resize oleh user -> tunggu selesai tarik agar tidak lag
                _lastResizeTimes[h] = now;
                _lastResizeAxis[h] = diffW > diffH;
                _lastObservedWindowSizes[h] = Size(curW.toDouble(), curH.toDouble());
              } else {
                // Ukuran stabil setelah mouse dilepas -> langsung rapikan rasio sekali jalan
                final lastResizeTime = _lastResizeTimes[h];
                if (lastResizeTime != null && now.difference(lastResizeTime).inMilliseconds >= 180) {
                  _lastResizeTimes.remove(h);
                  final resizedWidth = _lastResizeAxis[h];
                  if (_snapWindowToAspectRatio(h, resizedWidthMostly: resizedWidth)) {
                    _syncScrcpyToPanel();
                  }
                }
              }
            } else {
              _lastObservedWindowSizes[h] = Size(curW.toDouble(), curH.toDouble());
            }
          }
        }
        calloc.free(rect);
      }

      _syncScrcpyToPanel();
    });
  }

  void _minimizeBothWindows() async {
    if (_isDockLocked) {
      _lastPanelMinimized = true;
      _lastScrcpyMinimized = true;
      for (var hwnd in _deviceHwnds.values) {
        if (hwnd != 0 && IsWindow(hwnd) != 0) {
          ShowWindow(hwnd, SW_MINIMIZE);
        }
      }
      final scrcpyHwnd = _getScrcpyHwnd();
      if (scrcpyHwnd != 0 && IsWindow(scrcpyHwnd) != 0 && !_deviceHwnds.containsValue(scrcpyHwnd)) {
        ShowWindow(scrcpyHwnd, SW_MINIMIZE);
      }
    }
    await windowManager.minimize();
  }

  void _toggleFoldPanel() async {
    final willFold = !_isFolded;
    if (willFold) {
      _updateState(() {
        _isFolded = true;
      });
      if (Platform.environment['FLUTTER_TEST'] != 'true') {
        await windowManager.setMinimumSize(const Size(48.0, 520.0));
        await windowManager.setMaximumSize(const Size(48.0, 520.0));
        await windowManager.setSize(const Size(48.0, 520.0));
      }
    } else {
      if (Platform.environment['FLUTTER_TEST'] != 'true') {
        await windowManager.setMaximumSize(const Size(320.0, 520.0));
        await windowManager.setSize(const Size(320.0, 520.0));
        await windowManager.setMinimumSize(const Size(320.0, 520.0));
      }
      if (mounted) {
        _updateState(() {
          _isFolded = false;
        });
      }
    }
    _applyDarkDwmTheme();

    if (Platform.environment['FLUTTER_TEST'] != 'true') {
      await Future.delayed(const Duration(milliseconds: 60));
      _syncScrcpyToPanel();
    }
  }


  void _dockMirrorWindowNextToPanel([String? serial, String? windowTitle]) async {
    if (!Platform.isWindows || Platform.environment['FLUTTER_TEST'] == 'true') return;

    final targetProc = (serial != null && serial.isNotEmpty)
        ? _activeScrcpyProcesses[serial]
        : _scrcpyProcess;
    final targetPid = targetProc?.pid ?? 0;

    int foundHwnd = 0;
    Pointer<Utf16>? titlePtr;
    final clsPtr = TEXT('SDL_app');
    final scrcpyClsPtr = TEXT('scrcpy');

    if (windowTitle != null && windowTitle.isNotEmpty) {
      titlePtr = TEXT(windowTitle);
    }

    final pidPtr = calloc<DWORD>();

    // Poll for up to 35 iterations (total ~7 seconds, 200ms interval)
    for (int i = 0; i < 35; i++) {
      await Future.delayed(const Duration(milliseconds: 200));

      // 1. Try finding by exact window title
      if (titlePtr != null) {
        var h = FindWindow(clsPtr, titlePtr);
        if (h == 0) h = FindWindow(scrcpyClsPtr, titlePtr);
        if (h == 0) h = FindWindow(nullptr, titlePtr);

        if (h != 0 && IsWindow(h) != 0) {
          final alreadyUsed = _deviceHwnds.entries.any((e) => e.key != serial && e.value == h);
          if (!alreadyUsed) {
            foundHwnd = h;
            break;
          }
        }
      }

      // 2. If title match hasn't succeeded, find by Process ID (PID)
      if (foundHwnd == 0 && targetPid != 0) {
        int nextHwnd = 0;
        while (true) {
          nextHwnd = FindWindowEx(0, nextHwnd, clsPtr, nullptr);
          if (nextHwnd == 0) break;

          final alreadyUsed = _deviceHwnds.entries.any((e) => e.key != serial && e.value == nextHwnd);
          if (alreadyUsed) continue;

          GetWindowThreadProcessId(nextHwnd, pidPtr);
          if (pidPtr.value == targetPid) {
            foundHwnd = nextHwnd;
            break;
          }
        }

        if (foundHwnd == 0) {
          nextHwnd = 0;
          while (true) {
            nextHwnd = FindWindowEx(0, nextHwnd, scrcpyClsPtr, nullptr);
            if (nextHwnd == 0) break;

            final alreadyUsed = _deviceHwnds.entries.any((e) => e.key != serial && e.value == nextHwnd);
            if (alreadyUsed) continue;

            GetWindowThreadProcessId(nextHwnd, pidPtr);
            if (pidPtr.value == targetPid) {
              foundHwnd = nextHwnd;
              break;
            }
          }
        }

        if (foundHwnd != 0) break;
      }

      // 3. Fallback search by title text if exact match or PID didn't catch it
      if (foundHwnd == 0) {
        int nextHwnd = 0;
        final buf = calloc<Uint16>(512);
        while (true) {
          nextHwnd = FindWindowEx(0, nextHwnd, nullptr, nullptr);
          if (nextHwnd == 0) break;

          final alreadyUsed = _deviceHwnds.entries.any((e) => e.key != serial && e.value == nextHwnd);
          if (alreadyUsed) continue;

          final len = GetWindowText(nextHwnd, buf.cast(), 512);
          if (len > 0) {
            final wTitle = buf.cast<Utf16>().toDartString();
            if (wTitle.startsWith('Scrcpy') && (
                (windowTitle != null && wTitle == windowTitle) ||
                (serial != null && serial.isNotEmpty && wTitle.contains(serial))
            )) {
              foundHwnd = nextHwnd;
              break;
            }
          }
        }
        calloc.free(buf);
        if (foundHwnd != 0) break;
      }

      // 4. Fallback: only if no other device is active and window not already taken
      if (foundHwnd == 0 && _deviceHwnds.isEmpty) {
        var h = FindWindow(clsPtr, nullptr);
        if (h == 0) h = FindWindow(scrcpyClsPtr, nullptr);
        if (h != 0 && IsWindow(h) != 0) {
          foundHwnd = h;
          break;
        }
      }
    }

    free(pidPtr);
    if (titlePtr != null) free(titlePtr);
    free(clsPtr);
    free(scrcpyClsPtr);

    if (foundHwnd != 0) {
      _windowSpawnTimes[foundHwnd] = DateTime.now();
      if (serial != null && serial.isNotEmpty) {
        _deviceHwnds[serial] = foundHwnd;
        if (!_mirroredSerialOrder.contains(serial)) {
          _mirroredSerialOrder.add(serial);
        }
        _fetchDeviceResolutionForSerial(serial);
      }
      if (_scrcpyHwnd == 0 || serial == _selectedDeviceSerial) {
        _scrcpyHwnd = foundHwnd;
      }

      // Catat ukuran awal agar timer 150ms tidak menganggap inisialisasi SDL sebagai resize user
      final initRect = calloc<RECT>();
      if (GetWindowRect(foundHwnd, initRect) != 0) {
        _lastObservedWindowSizes[foundHwnd] = Size(
          (initRect.ref.right - initRect.ref.left).toDouble(),
          (initRect.ref.bottom - initRect.ref.top).toDouble(),
        );
      }
      calloc.free(initRect);

      if (_chkAlwaysTop && !_isAutoDetachedForFullscreen) {
        await windowManager.setAlwaysOnTop(true);
      }

      _setScrcpyWindowIcon(foundHwnd);
      _syncScrcpyToPanel();
      _startBidirectionalSync();
    }
  }

  void _setScrcpyWindowIcon(int hwnd) {
    if (!Platform.isWindows || Platform.environment['FLUTTER_TEST'] == 'true' || hwnd == 0) return;
    try {
      final candidates = [
        '${Directory.current.path}/assets/app_icon.ico',
        '${File(Platform.resolvedExecutable).parent.path}/data/flutter_assets/assets/app_icon.ico',
        'assets/app_icon.ico',
        '${Directory.current.path}/windows/runner/resources/app_icon.ico',
      ];
      String? icoPath;
      for (final p in candidates) {
        if (File(p).existsSync()) {
          icoPath = File(p).absolute.path.replaceAll('/', '\\');
          break;
        }
      }
      if (icoPath != null) {
        final p = TEXT(icoPath);
        final hSmall = LoadImage(0, p, IMAGE_ICON, 16, 16, LR_LOADFROMFILE);
        final hBig = LoadImage(0, p, IMAGE_ICON, 32, 32, LR_LOADFROMFILE);
        free(p);
        if (hSmall != 0) {
          SendMessage(hwnd, WM_SETICON, ICON_SMALL, hSmall);
        }
        if (hBig != 0) {
          SendMessage(hwnd, WM_SETICON, ICON_BIG, hBig);
        }
      }
    } catch (_) {}
  }


}
