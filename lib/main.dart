import 'dart:async';
import 'dart:convert';
import 'dart:ffi' hide Size;
import 'dart:io';
import 'dart:math' as math;
import 'package:ffi/ffi.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:window_manager/window_manager.dart';
import 'package:win32/win32.dart';
import 'models/device_info.dart';
import 'models/macro_models.dart';
import 'theme/panel_theme.dart';
import 'widgets/studio_audio_visualizer.dart';

export 'models/device_info.dart';
export 'models/macro_models.dart';
export 'theme/panel_theme.dart';
export 'widgets/studio_audio_visualizer.dart';

part 'features/device_actions.dart';
part 'features/macro_engine.dart';
part 'features/mirroring_controller.dart';
part 'features/settings_store.dart';
part 'features/window_dock_controller.dart';
part 'features/wireless_adb.dart';
part 'widgets/dialogs.dart';
part 'widgets/tab_about.dart';
part 'widgets/tab_control.dart';
part 'widgets/tab_device.dart';
part 'widgets/tab_macro.dart';
part 'widgets/tab_quality.dart';

const double _gapBetweenWindows = 10.0;
const int _keyeventfKeyup = 0x0002;

typedef _KeybdEventC = Void Function(Uint8 bVk, Uint8 bScan, Uint32 dwFlags, IntPtr dwExtraInfo);
typedef _KeybdEventDart = void Function(int bVk, int bScan, int dwFlags, int dwExtraInfo);

void _callKeybdEvent(int bVk, int bScan, int dwFlags, int dwExtraInfo) {
  if (Platform.environment['FLUTTER_TEST'] == 'true') return;
  try {
    final user32 = DynamicLibrary.open('user32.dll');
    final keybdEvent = user32.lookupFunction<_KeybdEventC, _KeybdEventDart>('keybd_event');
    keybdEvent(bVk, bScan, dwFlags, dwExtraInfo);
  } catch (_) {}
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  final bool isSystemDark =
      WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark;
  appThemeModeNotifier.value = isSystemDark;

  WindowOptions windowOptions = WindowOptions(
    size: const Size(320, 520),
    minimumSize: const Size(48, 520),
    maximumSize: const Size(320, 520),
    center: false,
    backgroundColor: isSystemDark ? const Color(0xFF131518) : const Color(0xFFF6F8FA),
    titleBarStyle: TitleBarStyle.hidden,
    title: 'ScrcpyDock',
  );

  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
    await windowManager.setPosition(const Offset(20, 40));
  });

  runApp(const ScrcpyPremiumApp());
}

class ScrcpyPremiumApp extends StatelessWidget {
  const ScrcpyPremiumApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: appThemeModeNotifier,
      builder: (context, isDark, child) {
        return MaterialApp(
          title: 'ScrcpyDock',
          debugShowCheckedModeBanner: false,
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData.light().copyWith(
            scaffoldBackgroundColor: const Color(0xFFF6F8FA),
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0969DA),
              surface: Colors.white,
            ),
            tooltipTheme: TooltipThemeData(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFD0D7DE), width: 1),
                boxShadow: const [
                  BoxShadow(color: Color(0x1F000000), blurRadius: 8, offset: Offset(0, 2)),
                ],
              ),
              textStyle: const TextStyle(
                color: Color(0xFF1F2328),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              waitDuration: const Duration(milliseconds: 250),
            ),
          ),
          darkTheme: ThemeData.dark().copyWith(
            scaffoldBackgroundColor: const Color(0xFF121417),
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFF2F81F7),
              surface: Color(0xFF181B20),
            ),
            tooltipTheme: TooltipThemeData(
              decoration: BoxDecoration(
                color: const Color(0xFF1E2228),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFF38404D), width: 1),
                boxShadow: const [
                  BoxShadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 2)),
                ],
              ),
              textStyle: const TextStyle(
                color: Color(0xFFE6EDF3),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
              waitDuration: const Duration(milliseconds: 250),
            ),
          ),
          home: const DashboardPanel(),
        );
      },
    );
  }
}

class DashboardPanel extends StatefulWidget {
  const DashboardPanel({super.key});

  @override
  State<DashboardPanel> createState() => _DashboardPanelState();
}

class _DashboardPanelState extends State<DashboardPanel> with WindowListener {
  bool get _isDarkMode => appThemeModeNotifier.value;
  PanelTheme get t => PanelTheme(_isDarkMode);

  late bool _isIndonesian = (Platform.localeName.toLowerCase().startsWith('id'));
  String tr(String en, String id) => _isIndonesian ? id : en;

  void _toggleLanguage() {
    setState(() {
      _isIndonesian = !_isIndonesian;
    });
    _saveUserSettings();
    _showToast(_isIndonesian ? "Bahasa Indonesia aktif" : "English language active");
  }

  void _toggleThemeMode() {
    setState(() {
      appThemeModeNotifier.value = !appThemeModeNotifier.value;
    });
    _saveUserSettings();
  }

  String get _userHomeDir {
    return Platform.environment['USERPROFILE'] ??
        Platform.environment['HOME'] ??
        Directory.current.path;
  }

  void _openFolderInFileManager(String folderPath) {
    try {
      final dir = Directory(folderPath);
      if (!dir.existsSync()) {
        dir.createSync(recursive: true);
      }
      if (Platform.isWindows) {
        // Windows explorer.exe menganggap '/' sebagai flag parameter CLI.
        // Wajib diubah menjadi backslash '\' agar Explorer langsung membuka folder tujuan spesifik.
        final winPath = dir.path.replaceAll('/', r'\');
        Process.run('explorer.exe', [winPath]);
      } else if (Platform.isMacOS) {
        Process.run('open', [dir.path]);
      } else {
        Process.run('xdg-open', [dir.path]);
      }
    } catch (_) {}
  }

  Future<void> _openUrlInBrowser(String url) async {
    try {
      if (Platform.isWindows) {
        await Process.run('cmd', ['/c', 'start', '', url]);
      } else if (Platform.isMacOS) {
        await Process.run('open', [url]);
      } else {
        await Process.run('xdg-open', [url]);
      }
    } catch (_) {}
  }

  final String _donationSaweriaUrl = 'https://saweria.co/Mufe3';
  final String _donationKofiUrl = 'https://ko-fi.com/mufe3';
  final String _donationPaypalUrl = 'https://www.paypal.me/Mykulo';


  String get scrcpyIconPath {
    final currentDir = Directory.current.path;
    final devPath = File('$currentDir/assets/icon.png').absolute.path;
    if (File(devPath).existsSync()) return devPath;
    final exeDir = File(Platform.resolvedExecutable).parent.path;
    final installedPath = File('$exeDir/data/flutter_assets/assets/icon.png').absolute.path;
    if (File(installedPath).existsSync()) return installedPath;
    return devPath;
  }

  String get scrcpyExePath {
    final currentDir = Directory.current.path;
    final exeName = Platform.isWindows ? 'scrcpy.exe' : 'scrcpy';
    final devPath = '$currentDir/assets/$exeName';
    if (File(devPath).existsSync()) return devPath;
    final exeDir = File(Platform.resolvedExecutable).parent.path;
    final installedPath = '$exeDir/data/flutter_assets/assets/$exeName';
    if (File(installedPath).existsSync()) return installedPath;
    return 'scrcpy';
  }

  String get adbExePath {
    final currentDir = Directory.current.path;
    final exeName = Platform.isWindows ? 'adb.exe' : 'adb';
    final devPath = '$currentDir/assets/$exeName';
    if (File(devPath).existsSync()) return devPath;
    final exeDir = File(Platform.resolvedExecutable).parent.path;
    final installedPath = '$exeDir/data/flutter_assets/assets/$exeName';
    if (File(installedPath).existsSync()) return installedPath;
    return 'adb';
  }

  // State Navigation & Layout
  bool _isFolded = false;
  bool _isDockLocked = true;
  bool _isAutoDetachedForFullscreen = false;
  int _selectedTab = 0; // 0: Kontrol, 1: Kualitas, 2: Macro, 3: Perangkat, 4: About
  final ScrollController _mainScrollController = ScrollController();

  // MacroDock Engine & Live Recording State
  bool _isMacroRunning = false;
  bool _isMacroRecording = false;
  int _macroLoopCount = 1; // 1, 5, 10, -1 (Infinite)
  int _macroCurrentLoop = 0;
  int _macroCurrentStep = -1;
  double _macroSpeed = 1.0; // 1.0, 1.5, 2.0
  final List<MacroStep> _macroSteps = [];
  String? _currentLoadedMacroName;
  int _macroViewMode = 0; // 0: Studio (Device Aktif), 1: Multi-Runner (Semua HP)
  final Map<String, DeviceRunnerStatus> _multiDeviceRunners = {};
  Timer? _recordTimer;
  DateTime? _lastActionUpTime;
  DateTime? _mouseDownTime;
  int _mouseDownX = 0;
  int _mouseDownY = 0;
  bool _wasMouseDown = false;
  bool _isDownInsideScrcpy = false;
  int _deviceScreenWidth = 720;
  int _deviceScreenHeight = 1640;

  // Konfigurasi & Toggles
  bool _chkScreenOff = true;
  bool _chkAlwaysTop = true;
  bool _chkAudioToPC = true;
  bool _chkStayAwake = true;
  bool _chkShowTouches = false;
  bool _chkPowerOffOnClose = false;
  bool _chkRecordScreen = false;
  bool _chkAutoFitAspectRatio = true;
  bool _chkAutoMirrorOnConnect = false;
  bool _broadcastControl = false;
  String _virtualDisplaySize = '1920x1080/240';
  String _virtualDisplayAppPackage = '';
  final Map<String, String> _deviceAliases = {};
  final Map<String, ({int level, double tempC, bool isCharging})> _deviceBatteryInfo = {};
  final Set<String> _knownOnlineSerials = {};
  final TextEditingController _quickSendController = TextEditingController();

  String _getDeviceDisplayName(DeviceInfo? dev, String serial) {
    final alias = _deviceAliases[serial]?.trim();
    if (alias != null && alias.isNotEmpty) return alias;
    if (dev != null && dev.model.isNotEmpty) return dev.model;
    return serial.isNotEmpty ? serial : 'Device';
  }
  final Map<int, Size> _lastObservedWindowSizes = {};
  final Map<int, DateTime> _lastResizeTimes = {};
  final Map<int, bool> _lastResizeAxis = {};
  String _liveScreenRecordLocalFile = '';

  // Mode Operasi Scrcpy
  String _scrcpyMode = 'screen'; // 'screen', 'camera', 'audio', 'otg'
  String _cameraFacing = 'front'; // 'front', 'back'
  String _cameraOrientation = 'portrait'; // 'portrait' (Bentuk HP Tegak), 'landscape' (Mendatar)
  String _otgMouseMode = 'sdk'; // 'sdk' (Bebas Keluar Masuk PC), 'uhid' (Kunci Kursor / Mode Game HID)
  final String _recordFormat = 'mp4'; // 'mp4', 'mkv'

  // Parameter Kualitas Streaming
  String _selectedResolution = '1080p'; // 'Original', '1080p', '720p', '480p'
  int _selectedFps = 60; // 30, 60, 90, 120
  int _selectedBitrate = 16; // 4, 8, 16, 24 (Mbps)
  String _selectedCodec = 'h264'; // 'h264', 'h265'

  // Wi-Fi Wireless State & Network Diagnostics
  String _deviceIp = '';
  String _deviceSsid = '';
  String _pcLocalIp = '';
  bool _isConnectingWifi = false;
  String _wifiStatusMsgEn = 'Select a connection method below.';
  String _wifiStatusMsgId = 'Pilih metode sambungan di bawah.';
  String get _wifiStatusMsg => _isIndonesian ? _wifiStatusMsgId : _wifiStatusMsgEn;
  void _setWifiStatus(String en, String id) {
    _wifiStatusMsgEn = en;
    _wifiStatusMsgId = id;
  }
  bool _isWifiConnected = false;
  int _wirelessMethodTab = 0; // 0: Kode QR, 1: Otomatis USB, 2: Android 11+ Pairing, 3: Manual IP, 4: Scan Jaringan

  // Input Controllers for Wi-Fi
  final TextEditingController _manualIpController = TextEditingController();
  final TextEditingController _manualPortController = TextEditingController(text: '5555');
  final TextEditingController _pairingHostController = TextEditingController();
  final TextEditingController _pairingCodeController = TextEditingController();
  final TextEditingController _pairingConnectPortController = TextEditingController();

  // Network Scan State
  bool _isScanningWifi = false;
  final List<Map<String, String>> _discoveredDevices = [];

  // QR Code Wireless Pairing State
  String _qrPairingName = '';
  String _qrPairingPassword = '';
  String _qrPairingPayload = '';
  bool _isQrPairingActive = false;
  Timer? _qrMdnsPollTimer;
  String _qrPairingStatusEn = 'Waiting for phone camera scan...';
  String _qrPairingStatusId = 'Menunggu pemindaian kamera HP...';
  String get _qrPairingStatus => _isIndonesian ? _qrPairingStatusId : _qrPairingStatusEn;
  void _setQrPairingStatus(String en, String id) {
    _qrPairingStatusEn = en;
    _qrPairingStatusId = id;
  }

  // Status & Multi-Device Runtime
  bool _isDisplayOff = false;
  // Orientasi Android Asli (0: Auto-Rotate Sensor, 1: Tegak 0°, 2: Mendatar 90°)
  int _androidOrientationMode = 0;
  // Tata Letak Multi-Device ('grid': Kisi adaptif 2-10+ device, 'horizontal': Berdampingan)
  String _multiWindowLayout = 'grid';

  // Live Screen Recording (On-Demand saat Mirror Aktif)
  Process? _liveScreenRecordProcess;
  bool _isLiveScreenRecording = false;
  int _liveScreenRecordSeconds = 0;
  Timer? _liveScreenRecordTimer;

  // Studio Mic Hub State
  bool _isMicMuted = false;
  int _micStreamingSeconds = 0;
  Timer? _micStreamingTimer;

  // Studio Webcam Hub State
  int _webcamStreamingSeconds = 0;
  Timer? _webcamStreamingTimer;

  // Hardware OTG Deck State
  int _otgActiveSeconds = 0;
  Timer? _otgActiveTimer;

  void _toggleMicMute() async {
    final nextState = !_isMicMuted;
    setState(() {
      _isMicMuted = nextState;
    });
    final serial = _selectedDeviceSerial.isNotEmpty
        ? _selectedDeviceSerial
        : (_connectedDevices.isNotEmpty ? _connectedDevices.first : '');
    if (serial.isNotEmpty) {
      try {
        await Process.run(adbExePath, ['-s', serial, 'shell', 'input', 'keyevent', '91']);
      } catch (_) {}
    }
    _showToast(nextState ? tr('Phone Mic Muted', 'Mikrofon HP Dibisukan (Muted)') : tr('Phone Mic Unmuted (Active)', 'Mikrofon HP Aktif (Unmuted)'));
  }

  bool _lastScrcpyMinimized = false;
  bool _lastPanelMinimized = false;
  bool _isRestoring = false;
  String _connectionStatus = 'Memeriksa ADB...';
  String _connectedDeviceName = '';
  List<String> _connectedDevices = [];
  List<DeviceInfo> _connectedDevicesList = [];
  String _selectedDeviceSerial = '';
  Process? _scrcpyProcess;
  final Map<String, Process> _activeScrcpyProcesses = {};
  int _scrcpyHwnd = 0;
  final Map<String, int> _deviceHwnds = {};
  final Map<String, Size> _deviceResolutions = {};
  final Map<int, DateTime> _windowSpawnTimes = {};
  final List<String> _mirroredSerialOrder = [];
  bool _isSyncing = false;
  Timer? _timer;
  Timer? _syncTimer;
  Timer? _saveSettingsDebounceTimer;

  List<String> _withSerial(List<String> args) {
    if (_selectedDeviceSerial.isNotEmpty) {
      return ['-s', _selectedDeviceSerial, ...args];
    }
    return args;
  }

  // Floating Toast Notification
  String? _toastMessage;
  Timer? _toastTimer;

  void _showToast(String message) {
    _toastTimer?.cancel();
    if (mounted) {
      setState(() {
        _toastMessage = message;
      });
      _toastTimer = Timer(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _toastMessage = null;
          });
        }
      });
    }
  }

  void _updateState(VoidCallback fn) {
    if (mounted) setState(fn);
  }

  void _closeApp() async {
    await _stopAllMirroring();
    final scrcpyHwnd = _getScrcpyHwnd();
    if (scrcpyHwnd != 0 && IsWindow(scrcpyHwnd) != 0) {
      PostMessage(scrcpyHwnd, 0x0010, 0, 0); // WM_CLOSE
      _scrcpyHwnd = 0;
    }
    await windowManager.close();
  }

  void _toggleScreenDisplay() {
    _sendScrcpyScreenPower(turnOff: !_isDisplayOff);
  }

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    _generateQrPairingData();
    if (Platform.environment['FLUTTER_TEST'] != 'true') {
      windowManager.setAsFrameless();
      _applyDarkDwmTheme();
      _loadUserSettings();
      _checkAdbConnection();
      _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
        _checkAdbConnection();
      });
      if (_wirelessMethodTab == 0) {
        _startQrPairingListener();
      }
    }
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    _timer?.cancel();
    _syncTimer?.cancel();
    _saveSettingsDebounceTimer?.cancel();
    _toastTimer?.cancel();
    _recordTimer?.cancel();
    _qrMdnsPollTimer?.cancel();
    _liveScreenRecordTimer?.cancel();
    _liveScreenRecordProcess?.kill();
    _isMacroRunning = false;
    _isMacroRecording = false;
    for (var runner in _multiDeviceRunners.values) {
      runner.shouldStop = true;
      runner.isRunning = false;
    }
    for (var proc in _activeScrcpyProcesses.values) {
      proc.kill();
    }
    _activeScrcpyProcesses.clear();
    _scrcpyProcess?.kill();
    _mainScrollController.dispose();
    _manualIpController.dispose();
    _manualPortController.dispose();
    _pairingHostController.dispose();
    _pairingCodeController.dispose();
    _pairingConnectPortController.dispose();
    _quickSendController.dispose();
    super.dispose();
  }

  @override
  void onWindowClose() async {
    await _stopAllMirroring();
    if (Platform.isWindows) {
      final scrcpyHwnd = _getScrcpyHwnd();
      if (scrcpyHwnd != 0 && IsWindow(scrcpyHwnd) != 0) {
        PostMessage(scrcpyHwnd, 0x0010, 0, 0); // WM_CLOSE
      }
    }
  }

  @override
  void onWindowRestore() async {
    _isRestoring = true;
    _lastPanelMinimized = false;
    _lastScrcpyMinimized = false;
    if (Platform.isWindows && _isDockLocked) {
      for (var hwnd in _deviceHwnds.values) {
        if (hwnd != 0 && IsWindow(hwnd) != 0) {
          ShowWindow(hwnd, SW_RESTORE);
        }
      }
      final scrcpyHwnd = _getScrcpyHwnd();
      if (scrcpyHwnd != 0 && IsWindow(scrcpyHwnd) != 0 && !_deviceHwnds.containsValue(scrcpyHwnd)) {
        ShowWindow(scrcpyHwnd, SW_RESTORE);
      }
      _syncScrcpyToPanel();
    }
    Future.delayed(const Duration(milliseconds: 300), () {
      _isRestoring = false;
    });
  }

  @override
  void onWindowMinimize() async {
    _lastPanelMinimized = true;
    _lastScrcpyMinimized = true;
    if (Platform.isWindows && _isDockLocked) {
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
  }

  @override
  void onWindowMove() async {
    _syncScrcpyToPanel();
    _scheduleSavePanelPosition();
  }


  Widget _buildMiniIconButton({
    required IconData icon,
    String? tooltip,
    required VoidCallback onTap,
    Color? iconColor,
    Color? bgColor,
    Color? hoverColor,
    bool isActive = false,
    double size = 30,
    double iconSize = 16,
    BorderRadius? borderRadius,
  }) {
    final radius = borderRadius ?? BorderRadius.circular(6);
    final button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        hoverColor: hoverColor ?? (_isDarkMode ? const Color(0x1AFFFFFF) : const Color(0x0D000000)),
        child: Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bgColor ?? (isActive ? const Color(0x26388BFD) : t.bgButton),
            borderRadius: radius,
            border: Border.all(
              color: isActive ? const Color(0x66388BFD) : t.borderSecondary,
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            size: iconSize,
            color: iconColor ?? (isActive ? const Color(0xFF388BFD) : t.textSecondary),
          ),
        ),
      ),
    );

    if (tooltip != null && !_isFolded) {
      return Tooltip(
        message: tooltip,
        waitDuration: const Duration(milliseconds: 250),
        child: button,
      );
    }
    return button;
  }

  Widget _buildActionChipButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    String? tooltip,
    Color? iconColor,
    Color? bgColor,
    Color? borderColor,
    bool isActive = false,
  }) {
    final button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        hoverColor: _isDarkMode ? const Color(0x1AFFFFFF) : const Color(0x0D000000),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7.5, horizontal: 6),
          decoration: BoxDecoration(
            color: bgColor ?? (isActive ? (_isDarkMode ? const Color(0x26388BFD) : const Color(0xFFEFF6FF)) : t.bgButton),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: borderColor ?? (isActive ? const Color(0xFF2F81F7) : t.borderSecondary),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 13.5, color: iconColor ?? (isActive ? const Color(0xFF0969DA) : t.textSecondary)),
              const SizedBox(width: 4),
              Flexible(
                fit: FlexFit.loose,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: label.length > 9 ? 9.5 : 10.0,
                    fontWeight: FontWeight.w500,
                    color: isActive ? (_isDarkMode ? Colors.white : const Color(0xFF0969DA)) : t.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (tooltip != null && tooltip.isNotEmpty) {
      return Tooltip(
        message: tooltip,
        waitDuration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: const Color(0xFF21262D),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFF30363D)),
        ),
        textStyle: const TextStyle(fontSize: 10, color: Color(0xFFE6EDF3)),
        child: button,
      );
    }
    return button;
  }

  Widget _buildCheckboxItem(String label, String subtitle, bool value, Function(bool?) onChanged) {
    return InkWell(
      onTap: () => onChanged(!value),
      borderRadius: BorderRadius.circular(6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 6.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: 18,
              width: 18,
              child: Checkbox(
                value: value,
                onChanged: onChanged,
                activeColor: const Color(0xFF2F81F7),
                checkColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                side: BorderSide(color: t.borderSubtle, width: 1.5),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: t.textPrimary)),
                  if (subtitle.isNotEmpty)
                    Text(subtitle, style: TextStyle(fontSize: 9.5, color: t.textSecondary)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentSelector<T>({
    required String title,
    required List<T> options,
    required T selectedValue,
    required Function(T) onSelected,
    required String Function(T) labelBuilder,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: t.textSecondary, letterSpacing: 0.5),
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: t.bgSegmentInactive,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: t.borderPrimary),
          ),
          child: Row(
            children: options.map((opt) {
              final isSelected = opt == selectedValue;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onSelected(opt),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF2F81F7) : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      labelBuilder(opt),
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: isSelected ? Colors.white : t.textSecondary,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isConnected = _connectionStatus == 'Connected';

    // ==========================================
    // 1. TAMPILAN MODE LIPAT (DOCK VERTIKAL 48px)
    // ==========================================
    if (_isFolded) {
      final isScrcpyActive = _scrcpyProcess != null || _activeScrcpyProcesses.isNotEmpty;
      return Scaffold(
        backgroundColor: t.bgDock,
        body: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: t.bgDock,
              border: Border.all(color: t.borderPrimary, width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 4),
                // 1. Expand Button
                DragToMoveArea(
                  child: Container(
                    height: 28,
                    alignment: Alignment.center,
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _toggleFoldPanel,
                        borderRadius: BorderRadius.circular(6),
                        hoverColor: const Color(0x1AFFFFFF),
                        child: Container(
                          width: 28,
                          height: 26,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFF181A1F),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFF282C35), width: 1),
                          ),
                          child: const Icon(Icons.chevron_right_outlined, size: 16, color: Color(0xFF9CA3AF)),
                        ),
                      ),
                    ),
                  ),
                ),

                // 2. Drag Handle
                DragToMoveArea(
                  child: MouseRegion(
                    cursor: SystemMouseCursors.move,
                    child: Container(
                      height: 8,
                      alignment: Alignment.center,
                      child: Container(
                        width: 14,
                        height: 2,
                        decoration: BoxDecoration(
                          color: const Color(0xFF333842),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ),

                Center(
                  child: Container(width: 20, height: 1, color: const Color(0xFF262932)),
                ),

                // 3. Mini Toolstrip (Semua 11 icon muat tanpa scroll)
                Expanded(
                  child: Center(
                    child: ScrollConfiguration(
                      behavior: const ScrollBehavior().copyWith(scrollbars: false),
                      child: SingleChildScrollView(
                        physics: const ClampingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _buildMiniIconButton(
                              icon: isScrcpyActive ? Icons.screen_share_outlined : Icons.screen_share_outlined,
                              tooltip: isScrcpyActive
                                  ? tr('Scrcpy Active (Click to Stop/Restart)', 'Scrcpy Aktif (Klik untuk Stop/Mulai Ulang)')
                                  : tr('Start Mirroring', 'Mulai Mirroring'),
                              isActive: isScrcpyActive,
                              size: 27,
                              iconSize: 15.5,
                              iconColor: isScrcpyActive ? const Color(0xFF3FB950) : null,
                              onTap: _toggleMirroring,
                            ),
                            const SizedBox(height: 3.5),
                            _buildMiniIconButton(
                              icon: _isDockLocked ? Icons.link_rounded : Icons.link_off_rounded,
                              tooltip: _isDockLocked
                                  ? tr('Dock Attached (Click to Detach / Free Fullscreen)', 'Dock Menempel (Klik untuk Lepas / Bebas Fullscreen)')
                                  : tr('Dock Detached (Click to Re-attach to Panel)', 'Dock Terlepas (Klik untuk Tempel Kembali)'),
                              isActive: !_isDockLocked,
                              size: 27,
                              iconSize: 15.5,
                              iconColor: _isDockLocked ? t.brandPrimary : const Color(0xFFD29922),
                              onTap: _toggleDockLock,
                            ),
                            const SizedBox(height: 3.5),
                            _buildMiniIconButton(
                              icon: _isDisplayOff ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              tooltip: _isDisplayOff
                                  ? tr('Phone Screen Off (Click to turn on)', 'Layar HP Mati (Buka Mata)')
                                  : tr('Phone Screen On (Click to turn off)', 'Layar HP Nyala (Tutup Mata)'),
                              isActive: _isDisplayOff,
                              size: 27,
                              iconSize: 15.5,
                              onTap: _toggleScreenDisplay,
                            ),
                            const SizedBox(height: 3.5),
                            _buildMiniIconButton(
                              icon: Icons.screen_rotation_outlined,
                              tooltip: _androidOrientationMode == 0
                                  ? tr('Phone Orientation: Auto-Rotate Sensor', 'Rotasi HP: Auto-Rotate Sensor')
                                  : (_androidOrientationMode == 2
                                      ? tr('Phone Orientation: Landscape (90°)', 'Rotasi HP: Mendatar (90°)')
                                      : tr('Phone Orientation: Portrait (0°)', 'Rotasi HP: Tegak (0°)')),
                              size: 27,
                              iconSize: 15.5,
                              isActive: _androidOrientationMode != 0,
                              onTap: _cycleAndroidOrientation,
                            ),
                            const SizedBox(height: 3.5),
                            _buildMiniIconButton(
                              icon: _isLiveScreenRecording ? Icons.stop_circle_rounded : Icons.videocam_outlined,
                              tooltip: _isLiveScreenRecording
                                  ? tr('Stop Recording (${_formatDuration(_liveScreenRecordSeconds)})', 'Stop Rekam Video (${_formatDuration(_liveScreenRecordSeconds)})')
                                  : tr('Start Video Screen Recording (MP4)', 'Mulai Rekam Layar Video (MP4)'),
                              size: 27,
                              iconSize: 15.5,
                              isActive: _isLiveScreenRecording,
                              iconColor: _isLiveScreenRecording ? const Color(0xFFF85149) : null,
                              onTap: _isLiveScreenRecording ? _stopLiveScreenRecord : _startLiveScreenRecord,
                            ),
                            const SizedBox(height: 3.5),
                            _buildMiniIconButton(
                              icon: Icons.camera_alt_outlined,
                              tooltip: tr('Take Screenshot to Pictures folder', 'Ambil Screenshot ke Pictures'),
                              size: 27,
                              iconSize: 15.5,
                              onTap: _takeScreenshot,
                            ),
                            const SizedBox(height: 3.5),
                            _buildMiniIconButton(
                              icon: Icons.volume_up_outlined,
                              tooltip: tr('Volume Up', 'Volume Naik'),
                              size: 27,
                              iconSize: 15.5,
                              onTap: () => _kirimPerintah("VOL_UP"),
                            ),
                            const SizedBox(height: 3.5),
                            _buildMiniIconButton(
                              icon: Icons.volume_down_outlined,
                              tooltip: tr('Volume Down', 'Volume Turun'),
                              size: 27,
                              iconSize: 15.5,
                              onTap: () => _kirimPerintah("VOL_DOWN"),
                            ),
                            const SizedBox(height: 3.5),
                            _buildMiniIconButton(
                              icon: Icons.home_outlined,
                              tooltip: tr('Home', 'Beranda (Home)'),
                              size: 27,
                              iconSize: 15.5,
                              onTap: () => _kirimPerintah("HOME"),
                            ),
                            const SizedBox(height: 3.5),
                            _buildMiniIconButton(
                              icon: Icons.arrow_back_outlined,
                              tooltip: tr('Back', 'Kembali (Back)'),
                              size: 27,
                              iconSize: 15.5,
                              onTap: () => _kirimPerintah("BACK"),
                            ),
                            const SizedBox(height: 3.5),
                            _buildMiniIconButton(
                              icon: Icons.grid_view_outlined,
                              tooltip: tr('Recent Apps', 'Aplikasi Terakhir (Recents)'),
                              size: 27,
                              iconSize: 15.5,
                              onTap: () => _kirimPerintah("RECENTS"),
                            ),
                            const SizedBox(height: 3.5),
                            _buildMiniIconButton(
                              icon: Icons.notifications_none_outlined,
                              tooltip: tr('Pull Notifications', 'Tarik Notifikasi'),
                              size: 27,
                              iconSize: 15.5,
                              onTap: () => _kirimPerintah("NOTIF"),
                            ),
                            const SizedBox(height: 3.5),
                            _buildMiniIconButton(
                              icon: Icons.lock_outline_rounded,
                              tooltip: tr('Lock Screen / Power', 'Kunci Layar / Daya'),
                              size: 27,
                              iconSize: 15.5,
                              onTap: () => _kirimPerintah("POWER"),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                Center(
                  child: Container(width: 20, height: 1, color: const Color(0x4D30363D)),
                ),
                const SizedBox(height: 3.5),

                // 4. Status LED (Active Mirror = Green, Connected/Standby = Cyan/Blue, Disconnected = Amber)
                Builder(
                  builder: (context) {
                    final Color ledColor;
                    final Color ledBg;
                    final Color ledBorder;

                    if (isScrcpyActive) {
                      ledColor = const Color(0xFF3FB950);
                      ledBg = const Color(0x26238636);
                      ledBorder = const Color(0x663FB950);
                    } else if (isConnected) {
                      ledColor = const Color(0xFF58A6FF);
                      ledBg = const Color(0x26388BFD);
                      ledBorder = const Color(0x6658A6FF);
                    } else {
                      ledColor = const Color(0xFFD29922);
                      ledBg = const Color(0x26D29922);
                      ledBorder = const Color(0x66D29922);
                    }

                    return InkWell(
                      onTap: _checkAdbConnection,
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 24,
                        height: 13,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: ledBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: ledBorder, width: 1),
                        ),
                        child: Container(
                          width: 5.5,
                          height: 5.5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: ledColor,
                            boxShadow: [
                              BoxShadow(
                                color: ledColor.withValues(alpha: 0.8),
                                blurRadius: 4,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 3),

                // 5. Window Controls
                _buildMiniIconButton(
                  icon: Icons.remove_rounded,
                  tooltip: tr('Minimize', 'Minimalkan'),
                  size: 22,
                  iconSize: 12,
                  iconColor: const Color(0xFF8B949E),
                  bgColor: Colors.transparent,
                  onTap: _minimizeBothWindows,
                ),
                const SizedBox(height: 2),
                _buildMiniIconButton(
                  icon: Icons.close_rounded,
                  tooltip: tr('Close', 'Tutup'),
                  size: 22,
                  iconSize: 12,
                  iconColor: const Color(0xFF8B949E),
                  bgColor: Colors.transparent,
                  hoverColor: const Color(0x4DF85149),
                  onTap: _closeApp,
                ),
                const SizedBox(height: 4),
              ],
            ),
          ),
        ),
      );
    }

    // ==========================================
    // 2. TAMPILAN PANEL LENGKAP (320px)
    // ==========================================
    final isScrcpyActive = _scrcpyProcess != null || _activeScrcpyProcesses.isNotEmpty;

    return Scaffold(
      backgroundColor: t.bgMain,
      body: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: t.bgMain,
            border: Border.all(color: t.borderPrimary, width: 1),
          ),
          child: Column(
            children: [
              // 1. Frameless Custom Header Bar
              Container(
                height: 34,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                color: t.bgHeader,
                child: Row(
                  children: [
                    DragToMoveArea(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            'assets/icon.png',
                            height: 18,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => Icon(Icons.stay_current_portrait_outlined, size: 14, color: t.textSecondary),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'ScrcpyDock',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: t.textPrimary, letterSpacing: 0.3),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Language Switcher Chip (EN / ID)
                    Tooltip(
                      message: _isIndonesian ? 'Switch to English' : 'Ganti ke Bahasa Indonesia',
                      waitDuration: const Duration(milliseconds: 200),
                      child: InkWell(
                        onTap: _toggleLanguage,
                        borderRadius: BorderRadius.circular(4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                          decoration: BoxDecoration(
                            color: t.bgButton,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: t.borderSubtle, width: 0.8),
                          ),
                          child: Text(
                            _isIndonesian ? 'ID' : 'EN',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: t.brandPrimary,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    // Conditional Icon Theme Switcher (Sejajar dengan nama brand)
                    Tooltip(
                      message: _isDarkMode ? tr('Switch to Light Mode', 'Beralih ke Tema Terang') : tr('Switch to Dark Mode', 'Beralih ke Tema Gelap'),
                      waitDuration: const Duration(milliseconds: 200),
                      child: InkWell(
                        onTap: _toggleThemeMode,
                        borderRadius: BorderRadius.circular(4),
                        child: Padding(
                          padding: const EdgeInsets.all(3.0),
                          child: Icon(
                            _isDarkMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                            size: 13.5,
                            color: _isDarkMode ? const Color(0xFFD29922) : const Color(0xFF0969DA),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: DragToMoveArea(
                        child: Container(
                          height: 34,
                          color: Colors.transparent,
                        ),
                      ),
                    ),
                    Tooltip(
                      message: _isDockLocked
                          ? tr('Detach Dock (Free Move / Fullscreen)', 'Lepas Dock (Bebas Geser / Fullscreen)')
                          : tr('Re-attach Dock to Panel', 'Tempelkan Kembali Dock ke Panel'),
                      waitDuration: const Duration(milliseconds: 200),
                      child: InkWell(
                        onTap: _toggleDockLock,
                        borderRadius: BorderRadius.circular(4),
                        child: Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: Icon(
                            _isDockLocked ? Icons.link_rounded : Icons.link_off_rounded,
                            size: 15,
                            color: _isDockLocked ? t.brandPrimary : const Color(0xFFD29922),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 2),
                    Tooltip(
                      message: tr('Fold Panel', 'Lipat Panel'),
                      waitDuration: const Duration(milliseconds: 200),
                      child: InkWell(
                        onTap: _toggleFoldPanel,
                        borderRadius: BorderRadius.circular(4),
                        child: Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: Icon(Icons.chevron_left_outlined, size: 18, color: t.textSecondary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Tooltip(
                      message: tr('Minimize', 'Minimalkan'),
                      waitDuration: const Duration(milliseconds: 200),
                      child: InkWell(
                        onTap: _minimizeBothWindows,
                        borderRadius: BorderRadius.circular(4),
                        child: Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: Icon(Icons.remove_outlined, size: 14, color: t.textSecondary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Tooltip(
                      message: tr('Close', 'Tutup'),
                      waitDuration: const Duration(milliseconds: 200),
                      child: InkWell(
                        onTap: _closeApp,
                        borderRadius: BorderRadius.circular(4),
                        child: Padding(
                          padding: const EdgeInsets.all(4.0),
                          child: Icon(Icons.close_outlined, size: 14, color: t.textSecondary),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // 2. Modern Segmented Tab Switcher (Kontrol / Kualitas / TinyTask / Device / About)
              Container(
                margin: const EdgeInsets.fromLTRB(6, 8, 6, 4),
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  color: t.bgTabContainer,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: t.borderPrimary),
                ),
                child: Row(
                  children: [
                    _buildTabItem(index: 0, icon: Icons.gamepad_outlined, label: tr('Control', 'Kontrol')),
                    _buildTabItem(index: 1, icon: Icons.tune_outlined, label: tr('Quality', 'Kualitas')),
                    _buildTabItem(index: 2, icon: Icons.smart_toy_outlined, label: tr('Macro', 'Makro')),
                    _buildTabItem(index: 3, icon: Icons.devices_outlined, label: tr('Device', 'Perangkat')),
                    _buildTabItem(index: 4, icon: Icons.info_outline_rounded, label: tr('About', 'Tentang')),
                  ],
                ),
              ),

              // 3. Tab Body Content
              Expanded(
                child: SingleChildScrollView(
                  controller: _mainScrollController,
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (_selectedTab == 0) _buildTabKontrol(),
                      if (_selectedTab == 1) _buildTabKualitas(),
                      if (_selectedTab == 2) _buildTabMacro(),
                      if (_selectedTab == 3) _buildTabPerangkat(isConnected),
                      if (_selectedTab == 4) _buildTabAbout(),
                    ],
                  ),
                ),
              ),

              // Floating Toast Info (jika ada notifikasi)
              if (_toastMessage != null)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: t.isDark ? const Color(0xFF262C36) : const Color(0xFFDDF4FF),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: t.isDark ? const Color(0xFF38BDF8) : const Color(0xFF54A0FF), width: 1),
                    boxShadow: [
                      BoxShadow(color: t.isDark ? const Color(0x33000000) : const Color(0x14000000), blurRadius: 8, offset: const Offset(0, 2)),
                    ],
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded, size: 14, color: t.isDark ? const Color(0xFF38BDF8) : const Color(0xFF0969DA)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _toastMessage!,
                          style: TextStyle(fontSize: 10.5, color: t.textPrimary, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),

              // 4. Pinned Bottom Bar (Status Device + Tombol Utama Mirroring)
              Container(
                padding: const EdgeInsets.fromLTRB(10, 6, 10, 10),
                decoration: BoxDecoration(
                  color: t.bgCard,
                  border: Border(top: BorderSide(color: t.divider, width: 1)),
                ),
                child: Builder(
                  builder: (context) {
                    final devList = (_connectedDevicesList.isNotEmpty
                        ? _connectedDevicesList
                        : _connectedDevices.map((s) => DeviceInfo(serial: s, model: '', state: 'device', isWifi: s.contains(':'))).toList());

                    final int totalMirrorsOpen = devList.where((d) =>
                        _activeScrcpyProcesses.containsKey(d.serial) ||
                        (d.serial == _selectedDeviceSerial && _scrcpyProcess != null) ||
                        (_deviceHwnds.containsKey(d.serial) && _deviceHwnds[d.serial] != 0)).length;

                    final String bottomButtonLabel;
                    if (_activeScrcpyProcesses.length > 1) {
                      bottomButtonLabel = tr('Stop All Mirrors (${_activeScrcpyProcesses.length})', 'Stop Semua Mirroring (${_activeScrcpyProcesses.length})');
                    } else if (isScrcpyActive) {
                      bottomButtonLabel = tr('Stop / Restart Mirroring', 'Stop / Mulai Ulang Mirroring');
                    } else {
                      bottomButtonLabel = tr('Start Mirroring', 'Mulai Mirroring');
                    }

                    return Column(
                      children: [
                        // Status Badge mini
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: _connectedDevices.length > 1
                                  ? DropdownButtonHideUnderline(
                                      child: DropdownButton<String>(
                                        value: _connectedDevices.contains(_selectedDeviceSerial)
                                            ? _selectedDeviceSerial
                                            : (_connectedDevices.isNotEmpty ? _connectedDevices.first : null),
                                        isDense: true,
                                        isExpanded: true,
                                        dropdownColor: t.bgCard,
                                        icon: Icon(Icons.arrow_drop_down, size: 16, color: t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA)),
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA),
                                        ),
                                        selectedItemBuilder: (context) {
                                          return devList.map((d) {
                                            final isMirrorOpen = _activeScrcpyProcesses.containsKey(d.serial) ||
                                                (d.serial == _selectedDeviceSerial && _scrcpyProcess != null) ||
                                                (_deviceHwnds.containsKey(d.serial) && _deviceHwnds[d.serial] != 0);
                                            final displayName = _getDeviceDisplayName(d, d.serial);
                                            final label = '$displayName (${d.isWifi ? "Wi-Fi" : "USB"})';

                                            return Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Container(
                                                  width: 6.5,
                                                  height: 6.5,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: isMirrorOpen ? const Color(0xFF3FB950) : const Color(0xFF8B949E),
                                                    boxShadow: isMirrorOpen
                                                        ? const [
                                                            BoxShadow(color: Color(0x663FB950), blurRadius: 4, spreadRadius: 1),
                                                          ]
                                                        : null,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Flexible(
                                                  child: Text(
                                                    label,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 10.5,
                                                      fontWeight: isMirrorOpen ? FontWeight.w600 : FontWeight.w500,
                                                      color: isMirrorOpen ? t.textPrimary : (t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA)),
                                                    ),
                                                  ),
                                                ),
                                                if (isMirrorOpen) ...[
                                                  const SizedBox(width: 5),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                                    decoration: BoxDecoration(
                                                      color: const Color(0x263FB950),
                                                      borderRadius: BorderRadius.circular(3),
                                                      border: Border.all(color: const Color(0x593FB950), width: 0.7),
                                                    ),
                                                    child: Text(
                                                      tr('Mirror Active', 'Mirror Aktif'),
                                                      style: const TextStyle(
                                                        fontSize: 7.5,
                                                        fontWeight: FontWeight.w700,
                                                        color: Color(0xFF3FB950),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ],
                                            );
                                          }).toList();
                                        },
                                        items: devList.map((d) {
                                          final isMirrorOpen = _activeScrcpyProcesses.containsKey(d.serial) ||
                                              (d.serial == _selectedDeviceSerial && _scrcpyProcess != null) ||
                                              (_deviceHwnds.containsKey(d.serial) && _deviceHwnds[d.serial] != 0);
                                          final isSelected = d.serial == _selectedDeviceSerial;
                                          final displayName = _getDeviceDisplayName(d, d.serial);
                                          final label = '$displayName (${d.isWifi ? "Wi-Fi" : "USB"})';

                                          return DropdownMenuItem<String>(
                                            value: d.serial,
                                            child: Row(
                                              children: [
                                                Container(
                                                  width: 7,
                                                  height: 7,
                                                  decoration: BoxDecoration(
                                                    shape: BoxShape.circle,
                                                    color: isMirrorOpen ? const Color(0xFF3FB950) : const Color(0xFF6E7681),
                                                    boxShadow: isMirrorOpen
                                                        ? const [
                                                            BoxShadow(color: Color(0x663FB950), blurRadius: 4, spreadRadius: 1),
                                                          ]
                                                        : null,
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Expanded(
                                                  child: Text(
                                                    label,
                                                    overflow: TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 10.5,
                                                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                                                      color: isSelected
                                                          ? (t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA))
                                                          : (isMirrorOpen ? t.textPrimary : t.textSecondary),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Container(
                                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                                  decoration: BoxDecoration(
                                                    color: isMirrorOpen ? const Color(0x263FB950) : const Color(0x1F8B949E),
                                                    borderRadius: BorderRadius.circular(4),
                                                    border: Border.all(
                                                      color: isMirrorOpen ? const Color(0x593FB950) : const Color(0x338B949E),
                                                      width: 0.8,
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                        isMirrorOpen ? Icons.screen_share_rounded : Icons.pause_circle_outline_rounded,
                                                        size: 9.5,
                                                        color: isMirrorOpen ? const Color(0xFF3FB950) : const Color(0xFF8B949E),
                                                      ),
                                                      const SizedBox(width: 3),
                                                      Text(
                                                        isMirrorOpen ? tr('Mirror Active', 'Mirror Aktif') : tr('Standby', 'Standby'),
                                                        style: TextStyle(
                                                          fontSize: 8.5,
                                                          fontWeight: isMirrorOpen ? FontWeight.w600 : FontWeight.normal,
                                                          color: isMirrorOpen ? const Color(0xFF3FB950) : const Color(0xFF8B949E),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                        onChanged: (val) {
                                          if (val != null) {
                                            setState(() {
                                              _selectedDeviceSerial = val;
                                              final dev = _connectedDevicesList.where((d) => d.serial == val).firstOrNull;
                                              _connectedDeviceName = _getDeviceDisplayName(dev, val);
                                            });
                                            _fetchBatteryInfoForSerial(val);
                                          }
                                        },
                                      ),
                                    )
                                  : Row(
                                      children: [
                                        Container(
                                          width: 6.5,
                                          height: 6.5,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: isScrcpyActive
                                                ? const Color(0xFF3FB950)
                                                : (isConnected ? const Color(0xFF8B949E) : const Color(0xFFD29922)),
                                            boxShadow: isScrcpyActive
                                                ? const [
                                                    BoxShadow(color: Color(0x663FB950), blurRadius: 4, spreadRadius: 1),
                                                  ]
                                                : null,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            isConnected
                                                ? (_connectedDeviceName.isNotEmpty ? _connectedDeviceName : tr('Device Ready', 'HP Siap'))
                                                : tr('Device Disconnected', 'HP Terputus'),
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 10.5,
                                              fontWeight: isScrcpyActive ? FontWeight.w600 : FontWeight.w500,
                                              color: isScrcpyActive
                                                  ? t.textPrimary
                                                  : (isConnected
                                                      ? (t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA))
                                                      : const Color(0xFFD29922)),
                                            ),
                                          ),
                                        ),
                                        if (isScrcpyActive)
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                            decoration: BoxDecoration(
                                              color: const Color(0x263FB950),
                                              borderRadius: BorderRadius.circular(3),
                                              border: Border.all(color: const Color(0x593FB950), width: 0.7),
                                            ),
                                            child: Text(
                                              tr('Mirror Active', 'Mirror Aktif'),
                                              style: const TextStyle(fontSize: 7.5, fontWeight: FontWeight.w700, color: Color(0xFF3FB950)),
                                            ),
                                          ),
                                      ],
                                    ),
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (totalMirrorsOpen > 1) ...[
                                  InkWell(
                                    onTap: () {
                                      setState(() {
                                        _multiWindowLayout = _multiWindowLayout == 'grid' ? 'horizontal' : 'grid';
                                      });
                                      _syncScrcpyToPanel();
                                      _showToast(tr(_multiWindowLayout == 'grid' ? 'Adaptive Grid Mode' : 'Side-by-side Mode', _multiWindowLayout == 'grid' ? 'Mode Grid Adaptif' : 'Mode Berdampingan'));
                                    },
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: t.bgModeBox,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: t.borderPrimary, width: 0.8),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            _multiWindowLayout == 'grid' ? Icons.grid_view_rounded : Icons.view_column_rounded,
                                            size: 9.5,
                                            color: t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA),
                                          ),
                                          const SizedBox(width: 3),
                                          Text(
                                            _multiWindowLayout == 'grid' ? 'Grid' : tr('Row', 'Baris'),
                                            style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w700, color: t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA)),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0x263FB950),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(color: const Color(0x593FB950), width: 0.8),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.screen_share_rounded, size: 9.5, color: Color(0xFF3FB950)),
                                        const SizedBox(width: 3),
                                        Text(
                                          '$totalMirrorsOpen ${tr('Active', 'Aktif')}',
                                          style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w700, color: Color(0xFF3FB950)),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                ],
                                if (totalMirrorsOpen <= 1 && _deviceBatteryInfo.containsKey(_selectedDeviceSerial)) ...[
                                  Builder(
                                    builder: (_) {
                                      final bat = _deviceBatteryInfo[_selectedDeviceSerial]!;
                                      final isHot = bat.tempC >= 42.0;
                                      final isLow = bat.level <= 20;
                                      final Color pillColor = (isHot || bat.level <= 15)
                                          ? const Color(0xFFF85149)
                                          : ((bat.tempC >= 39.0 || isLow)
                                              ? const Color(0xFFD29922)
                                              : const Color(0xFF3FB950));
                                      return Container(
                                        margin: const EdgeInsets.only(right: 4),
                                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                        decoration: BoxDecoration(
                                          color: pillColor.withValues(alpha: 0.14),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: pillColor.withValues(alpha: 0.35), width: 0.7),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              bat.isCharging ? Icons.battery_charging_full_rounded : Icons.battery_std_rounded,
                                              size: 9.5,
                                              color: pillColor,
                                            ),
                                            const SizedBox(width: 2),
                                            Text(
                                              bat.tempC > 0 ? '${bat.level}% · ${bat.tempC.toStringAsFixed(0)}°C' : '${bat.level}%',
                                              style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w700, color: pillColor),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                                InkWell(
                                  onTap: _checkAdbConnection,
                                  borderRadius: BorderRadius.circular(4),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                    child: Row(
                                      children: [
                                        Icon(Icons.refresh_rounded, size: 11, color: t.textSecondary),
                                        const SizedBox(width: 3),
                                        Text(tr('Refresh', 'Segarkan'), style: TextStyle(fontSize: 10, color: t.textSecondary)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (_connectedDevicesList.any((d) => d.state == 'unauthorized')) ...[
                          const SizedBox(height: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0x1FD29922),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: const Color(0x66D29922), width: 0.8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.warning_amber_rounded, size: 13, color: Color(0xFFD29922)),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    tr(
                                      'Phone unauthorized — tap "Allow USB Debugging" on your phone screen.',
                                      'HP belum diizinkan — ketuk "Izinkan USB Debugging" di layar HP kamu.',
                                    ),
                                    style: TextStyle(fontSize: 9, color: t.textPrimary, fontWeight: FontWeight.w500),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 6),

                        // Primary Mirroring Action Button
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isScrcpyActive ? const Color(0xFF238636) : const Color(0xFF2F81F7),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              elevation: 0,
                            ),
                            onPressed: _toggleMirroring,
                            icon: Icon(
                              isScrcpyActive ? Icons.stop_circle_rounded : Icons.play_arrow_rounded,
                              size: 17,
                            ),
                            label: Text(
                              bottomButtonLabel,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // WIDGETS TABS
  // ==========================================

  Widget _buildTabItem({required int index, required IconData icon, required String label}) {
    final isSelected = _selectedTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => _selectedTab = index);
          if (_mainScrollController.hasClients) {
            _mainScrollController.jumpTo(0);
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 1),
          decoration: BoxDecoration(
            color: isSelected ? t.bgTabActive : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            border: isSelected ? Border.all(color: t.borderPrimary, width: 1) : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 11, color: isSelected ? const Color(0xFF2F81F7) : t.textSecondary),
                  const SizedBox(width: 2.5),
                  Text(
                    label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: isSelected ? t.textPrimary : t.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

}
