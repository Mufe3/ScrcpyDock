part of '../main.dart';

extension _SettingsStoreExt on _DashboardPanelState {
  File get _settingsFile => File('$_userHomeDir/.scrcpydock/settings.json');

  Future<void> _loadUserSettings() async {
    if (Platform.environment['FLUTTER_TEST'] == 'true') return;
    try {
      final file = _settingsFile;
      if (!file.existsSync()) return;
      final raw = await file.readAsString();
      final data = jsonDecode(raw);
      if (data is! Map<String, dynamic>) return;

      final isDark = data['isDarkMode'];
      if (isDark is bool) {
        appThemeModeNotifier.value = isDark;
      }

      _updateState(() {
        if (data['isIndonesian'] is bool) _isIndonesian = data['isIndonesian'] as bool;
        if (data['selectedResolution'] is String) _selectedResolution = data['selectedResolution'] as String;
        if (data['selectedFps'] is int) _selectedFps = data['selectedFps'] as int;
        if (data['selectedBitrate'] is int) _selectedBitrate = data['selectedBitrate'] as int;
        if (data['selectedCodec'] is String) _selectedCodec = data['selectedCodec'] as String;

        if (data['chkScreenOff'] is bool) _chkScreenOff = data['chkScreenOff'] as bool;
        if (data['chkAlwaysTop'] is bool) _chkAlwaysTop = data['chkAlwaysTop'] as bool;
        if (data['chkAudioToPC'] is bool) _chkAudioToPC = data['chkAudioToPC'] as bool;
        if (data['chkStayAwake'] is bool) _chkStayAwake = data['chkStayAwake'] as bool;
        if (data['chkShowTouches'] is bool) _chkShowTouches = data['chkShowTouches'] as bool;
        if (data['chkPowerOffOnClose'] is bool) _chkPowerOffOnClose = data['chkPowerOffOnClose'] as bool;
        if (data['chkRecordScreen'] is bool) _chkRecordScreen = data['chkRecordScreen'] as bool;
        if (data['chkAutoFitAspectRatio'] is bool) _chkAutoFitAspectRatio = data['chkAutoFitAspectRatio'] as bool;
        if (data['chkAutoMirrorOnConnect'] is bool) _chkAutoMirrorOnConnect = data['chkAutoMirrorOnConnect'] as bool;
        if (data['broadcastControl'] is bool) _broadcastControl = data['broadcastControl'] as bool;
        if (data['virtualDisplaySize'] is String) _virtualDisplaySize = data['virtualDisplaySize'] as String;
        if (data['virtualDisplayAppPackage'] is String) _virtualDisplayAppPackage = data['virtualDisplayAppPackage'] as String;
        if (data['deviceAliases'] is Map) {
          _deviceAliases.clear();
          (data['deviceAliases'] as Map).forEach((k, v) {
            if (k is String && v is String && v.trim().isNotEmpty) {
              _deviceAliases[k] = v.trim();
            }
          });
        }

        if (data['isDockLocked'] is bool) _isDockLocked = data['isDockLocked'] as bool;
        if (data['multiWindowLayout'] is String) _multiWindowLayout = data['multiWindowLayout'] as String;
      });

      await windowManager.setAlwaysOnTop(_chkAlwaysTop);

      final px = data['panelX'];
      final py = data['panelY'];
      if (px is num && py is num && px >= -100 && py >= -40 && px <= 7000 && py <= 4000) {
        await windowManager.setPosition(Offset(px.toDouble(), py.toDouble()));
      }
    } catch (_) {}
  }

  Future<void> _saveUserSettings() async {
    if (Platform.environment['FLUTTER_TEST'] == 'true') return;
    try {
      final file = _settingsFile;
      if (!file.parent.existsSync()) {
        file.parent.createSync(recursive: true);
      }
      Offset? pos;
      try {
        pos = await windowManager.getPosition();
      } catch (_) {}

      final payload = <String, dynamic>{
        'isDarkMode': appThemeModeNotifier.value,
        'isIndonesian': _isIndonesian,
        'selectedResolution': _selectedResolution,
        'selectedFps': _selectedFps,
        'selectedBitrate': _selectedBitrate,
        'selectedCodec': _selectedCodec,
        'chkScreenOff': _chkScreenOff,
        'chkAlwaysTop': _chkAlwaysTop,
        'chkAudioToPC': _chkAudioToPC,
        'chkStayAwake': _chkStayAwake,
        'chkShowTouches': _chkShowTouches,
        'chkPowerOffOnClose': _chkPowerOffOnClose,
        'chkRecordScreen': _chkRecordScreen,
        'chkAutoFitAspectRatio': _chkAutoFitAspectRatio,
        'chkAutoMirrorOnConnect': _chkAutoMirrorOnConnect,
        'broadcastControl': _broadcastControl,
        'virtualDisplaySize': _virtualDisplaySize,
        'virtualDisplayAppPackage': _virtualDisplayAppPackage,
        'deviceAliases': _deviceAliases,
        'isDockLocked': _isDockLocked,
        'multiWindowLayout': _multiWindowLayout,
        if (pos != null) 'panelX': pos.dx,
        if (pos != null) 'panelY': pos.dy,
      };
      await file.writeAsString(const JsonEncoder.withIndent('  ').convert(payload));
    } catch (_) {}
  }

  void _scheduleSavePanelPosition() {
    if (Platform.environment['FLUTTER_TEST'] == 'true') return;
    _saveSettingsDebounceTimer?.cancel();
    _saveSettingsDebounceTimer = Timer(const Duration(milliseconds: 450), () {
      _saveUserSettings();
    });
  }
}
