part of '../main.dart';

extension _TabQualityExt on _DashboardPanelState {
  void _applyQualityPreset({
    required String resolution,
    required int fps,
    required int bitrate,
    required String codec,
    required String label,
  }) {
    _updateState(() {
      _selectedResolution = resolution;
      _selectedFps = fps;
      _selectedBitrate = bitrate;
      _selectedCodec = codec;
    });
    _saveUserSettings();
    _showToast(tr('Preset applied: $label', 'Preset diterapkan: $label'));
  }

  Widget _buildQualityPresetChip({
    required IconData icon,
    required String label,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(7),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? t.activeCardBg : t.bgCard,
            borderRadius: BorderRadius.circular(7),
            border: Border.all(
              color: isSelected ? t.brandPrimary : t.borderPrimary,
              width: isSelected ? 1.2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: isSelected ? t.brandPrimary : t.textSecondary),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? t.brandPrimary : t.textPrimary,
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 8.5, color: t.textMuted),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // TAB 2: PENGATURAN KUALITAS & TOGGLE
  Widget _buildTabKualitas() {
    final isGaming = _selectedResolution == '1080p' && _selectedFps == 120 && _selectedBitrate == 24 && _selectedCodec == 'h265';
    final isBalanced = _selectedResolution == '1080p' && _selectedFps == 60 && _selectedBitrate == 16 && _selectedCodec == 'h264';
    final isWifiLite = _selectedResolution == '720p' && _selectedFps == 30 && _selectedBitrate == 4 && _selectedCodec == 'h265';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Quick Presets (1-Klik)
        Text(
          tr('QUICK PRESETS (1-CLICK)', 'PRESET CEPAT (1-KLIK)'),
          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: t.textSecondary, letterSpacing: 0.6),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            _buildQualityPresetChip(
              icon: Icons.sports_esports_rounded,
              label: 'Gaming',
              subtitle: '120fps • 24M',
              isSelected: isGaming,
              onTap: () => _applyQualityPreset(
                resolution: '1080p',
                fps: 120,
                bitrate: 24,
                codec: 'h265',
                label: 'Gaming (1080p 120fps)',
              ),
            ),
            const SizedBox(width: 5),
            _buildQualityPresetChip(
              icon: Icons.balance_rounded,
              label: tr('Balanced', 'Seimbang'),
              subtitle: '60fps • 16M',
              isSelected: isBalanced,
              onTap: () => _applyQualityPreset(
                resolution: '1080p',
                fps: 60,
                bitrate: 16,
                codec: 'h264',
                label: tr('Balanced (1080p 60fps)', 'Seimbang (1080p 60fps)'),
              ),
            ),
            const SizedBox(width: 5),
            _buildQualityPresetChip(
              icon: Icons.wifi_rounded,
              label: tr('Wi-Fi Lite', 'Hemat Wi-Fi'),
              subtitle: '720p • 4M',
              isSelected: isWifiLite,
              onTap: () => _applyQualityPreset(
                resolution: '720p',
                fps: 30,
                bitrate: 4,
                codec: 'h265',
                label: tr('Wi-Fi Lite (720p 30fps)', 'Hemat Wi-Fi (720p 30fps)'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Resolusi
        _buildSegmentSelector<String>(
          title: tr('DISPLAY RESOLUTION', 'RESOLUSI TAMPILAN'),
          options: const ['Original', '1080p', '720p', '480p'],
          selectedValue: _selectedResolution,
          onSelected: (val) {
            _updateState(() => _selectedResolution = val);
            _saveUserSettings();
          },
          labelBuilder: (val) => val,
        ),
        const SizedBox(height: 9),

        // FPS
        _buildSegmentSelector<int>(
          title: 'FRAME RATE (MAX FPS)',
          options: const [30, 60, 90, 120],
          selectedValue: _selectedFps,
          onSelected: (val) {
            _updateState(() => _selectedFps = val);
            _saveUserSettings();
          },
          labelBuilder: (val) => '${val}fps',
        ),
        const SizedBox(height: 9),

        // Bitrate Video
        _buildSegmentSelector<int>(
          title: tr('STREAMING BITRATE', 'BITRATE STREAMING'),
          options: const [4, 8, 16, 24],
          selectedValue: _selectedBitrate,
          onSelected: (val) {
            _updateState(() => _selectedBitrate = val);
            _saveUserSettings();
          },
          labelBuilder: (val) => '${val}Mbps',
        ),
        const SizedBox(height: 9),

        // Video Codec
        _buildSegmentSelector<String>(
          title: tr('VIDEO CODEC', 'CODEC VIDEO'),
          options: const ['h264', 'h265'],
          selectedValue: _selectedCodec,
          onSelected: (val) {
            _updateState(() => _selectedCodec = val);
            _saveUserSettings();
          },
          labelBuilder: (val) => val == 'h264' ? tr('H.264 (Standard)', 'H.264 (Standar)') : tr('H.265 (Fast HEVC)', 'H.265 (HEVC Cepat)'),
        ),
        const SizedBox(height: 11),

        // Toggles List
        Text(
          tr('AUTOMATIC BEHAVIOR OPTIONS', 'OPSI PERILAKU OTOMATIS'),
          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: t.textSecondary, letterSpacing: 0.6),
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
          decoration: BoxDecoration(
            color: t.bgCard,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: t.borderPrimary),
          ),
          child: Column(
            children: [
              _buildCheckboxItem('Turn screen off', '', _chkScreenOff, (val) {
                _updateState(() => _chkScreenOff = val!);
                _saveUserSettings();
              }),
              Divider(height: 1, color: t.divider),
              _buildCheckboxItem('Always on top', '', _chkAlwaysTop, (val) async {
                final isChecked = val ?? false;
                _updateState(() => _chkAlwaysTop = isChecked);
                _saveUserSettings();
                if (Platform.environment['FLUTTER_TEST'] != 'true') {
                  await windowManager.setAlwaysOnTop(isChecked);
                  _applyAlwaysOnTopToActiveScrcpyWindows(isChecked);
                  if (_scrcpyHwnd != 0) _syncScrcpyToPanel();
                }
              }),
              Divider(height: 1, color: t.divider),
              _buildCheckboxItem('Audio to PC', '', _chkAudioToPC, (val) {
                _updateState(() => _chkAudioToPC = val!);
                _saveUserSettings();
              }),
              Divider(height: 1, color: t.divider),
              _buildCheckboxItem('Stay awake', '', _chkStayAwake, (val) {
                _updateState(() => _chkStayAwake = val!);
                _saveUserSettings();
              }),
              Divider(height: 1, color: t.divider),
              _buildCheckboxItem('Show touches', '', _chkShowTouches, (val) {
                _updateState(() => _chkShowTouches = val!);
                _saveUserSettings();
              }),
              Divider(height: 1, color: t.divider),
              _buildCheckboxItem('Power off on close', '', _chkPowerOffOnClose, (val) {
                _updateState(() => _chkPowerOffOnClose = val!);
                _saveUserSettings();
              }),
              Divider(height: 1, color: t.divider),
              _buildCheckboxItem(
                tr('Auto Screen Recording', 'Rekam Layar Otomatis'),
                '',
                _chkRecordScreen,
                (val) {
                  _updateState(() => _chkRecordScreen = val!);
                  _saveUserSettings();
                },
              ),
              Divider(height: 1, color: t.divider),
              _buildCheckboxItem(
                tr('Lock Aspect Ratio', 'Kunci Rasio Layar (Aspect Ratio)'),
                '',
                _chkAutoFitAspectRatio,
                (val) {
                  _updateState(() => _chkAutoFitAspectRatio = val ?? true);
                  _saveUserSettings();
                  if (val == true) {
                    _snapAllActiveWindowsToAspectRatio(force: true);
                  }
                },
              ),
              Divider(height: 1, color: t.divider),
              _buildCheckboxItem(
                tr('Auto-Mirror on Connect', 'Auto-Mirror saat HP Terhubung'),
                '',
                _chkAutoMirrorOnConnect,
                (val) {
                  _updateState(() => _chkAutoMirrorOnConnect = val ?? false);
                  _saveUserSettings();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
