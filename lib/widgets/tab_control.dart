part of '../main.dart';

extension _TabControlExt on _DashboardPanelState {
  // TAB 1: KONTROL & AKSI CEPAT
  Widget _buildTabKontrol() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Layar HP & Rotasi
        Text(
          tr('SCREEN CONTROL & ROTATION', 'KONTROL LAYAR & ROTASI'),
          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: t.textSecondary, letterSpacing: 0.6),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: _buildActionChipButton(
                icon: Icons.visibility_off_outlined,
                label: tr('Turn Screen Off', 'Tutup Layar HP'),
                isActive: _isDisplayOff,
                onTap: () => _sendScrcpyScreenPower(turnOff: true),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildActionChipButton(
                icon: Icons.visibility_outlined,
                label: tr('Turn Screen On', 'Buka Layar HP'),
                isActive: !_isDisplayOff,
                onTap: () => _sendScrcpyScreenPower(turnOff: false),
              ),
            ),
            const SizedBox(width: 6),
            _buildMiniIconButton(
              icon: Icons.screen_rotation_outlined,
              tooltip: _androidOrientationMode == 0
                  ? tr('Phone Rotation: Auto Sensor', 'Rotasi HP: Auto-Rotate Sensor')
                  : (_androidOrientationMode == 2
                      ? tr('Phone Rotation: Landscape (90°)', 'Rotasi HP: Mendatar (90°)')
                      : tr('Phone Rotation: Portrait (0°)', 'Rotasi HP: Tegak (0°)')),
              onTap: _cycleAndroidOrientation,
            ),
          ],
        ),
        const SizedBox(height: 6),

        // Pilihan Orientasi Layar (Dual Normal Function)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          decoration: BoxDecoration(
            color: t.bgModeBox,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: t.borderPrimary),
          ),
          child: Row(
            children: [
              _buildOrientationChip(0, Icons.screen_rotation_outlined, 'Auto-Rotate'),
              const SizedBox(width: 4),
              _buildOrientationChip(1, Icons.stay_current_portrait_outlined, tr('Portrait (0°)', 'Tegak (0°)')),
              const SizedBox(width: 4),
              _buildOrientationChip(2, Icons.stay_current_landscape_outlined, tr('Landscape (90°)', 'Mendatar (90°)')),
            ],
          ),
        ),
        const SizedBox(height: 6),

        // Kontrol Ukuran Layar Proporsional (- / Fit / +)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
          decoration: BoxDecoration(
            color: t.bgModeBox,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: t.borderPrimary),
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _scaleActiveScrcpyWindow(0.88),
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.zoom_out_rounded, size: 13, color: t.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          tr('Smaller', 'Perkecil'),
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: t.textPrimary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Container(width: 1, height: 14, color: t.divider),
              Expanded(
                child: InkWell(
                  onTap: _resetActiveScrcpyWindowSize,
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.fit_screen_rounded, size: 13, color: t.brandPrimary),
                        const SizedBox(width: 4),
                        Text(
                          tr('Fit Panel', 'Pas Panel'),
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: t.brandPrimary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Container(width: 1, height: 14, color: t.divider),
              Expanded(
                child: InkWell(
                  onTap: () => _scaleActiveScrcpyWindow(1.12),
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.zoom_in_rounded, size: 13, color: t.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          tr('Larger', 'Perbesar'),
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: t.textPrimary),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Perekam Layar Dinamis (On-Demand saat Mirror Berjalan)
        Row(
          children: [
            Expanded(
              child: _buildActionChipButton(
                icon: _isLiveScreenRecording ? Icons.stop_circle_rounded : Icons.videocam_outlined,
                label: _isLiveScreenRecording
                    ? tr('Stop Recording (${_formatDuration(_liveScreenRecordSeconds)})', 'Stop Rekam (${_formatDuration(_liveScreenRecordSeconds)})')
                    : tr('Screen Record', 'Rekam Layar'),
                isActive: _isLiveScreenRecording,
                iconColor: _isLiveScreenRecording ? const Color(0xFFF85149) : null,
                onTap: _isLiveScreenRecording ? _stopLiveScreenRecord : _startLiveScreenRecord,
              ),
            ),
            const SizedBox(width: 6),
            _buildMiniIconButton(
              icon: Icons.video_library_outlined,
              tooltip: tr('Open Video Recordings Folder', 'Buka Folder Rekaman Video'),
              onTap: _openRecordingsFolder,
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Mode Operasi (1-Klik): Layar, Webcam, Mic, OTG
        _buildModeOperasiSection(),
        const SizedBox(height: 10),

        // 2. Navigasi HP + Broadcast Toggle
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              tr('SYSTEM NAVIGATION', 'NAVIGASI SISTEM'),
              style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: t.textSecondary, letterSpacing: 0.6),
            ),
            InkWell(
              onTap: () {
                _updateState(() => _broadcastControl = !_broadcastControl);
                _saveUserSettings();
                _showToast(_broadcastControl
                    ? tr('Broadcast ON — Controls sent to ALL online devices', 'Broadcast AKTIF — Kontrol dikirim ke SEMUA perangkat online')
                    : tr('Broadcast OFF — Controls sent to selected device only', 'Broadcast MATI — Kontrol hanya ke perangkat terpilih'));
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: _broadcastControl ? const Color(0x262F81F7) : t.bgModeBox,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _broadcastControl ? t.brandPrimary : t.borderPrimary,
                    width: 0.8,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _broadcastControl ? Icons.podcasts_rounded : Icons.smartphone_rounded,
                      size: 10,
                      color: _broadcastControl ? t.brandPrimary : t.textSecondary,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      _broadcastControl ? tr('All Devices', 'Semua HP') : tr('1 Device', '1 HP'),
                      style: TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                        color: _broadcastControl ? t.brandPrimary : t.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: _buildActionChipButton(
                icon: Icons.home_outlined,
                label: 'Home',
                onTap: () => _kirimPerintah("HOME"),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildActionChipButton(
                icon: Icons.arrow_back_outlined,
                label: 'Back',
                onTap: () => _kirimPerintah("BACK"),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildActionChipButton(
                icon: Icons.grid_view_outlined,
                label: 'Apps',
                onTap: () => _kirimPerintah("RECENTS"),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _buildActionChipButton(
                icon: Icons.lock_outline_rounded,
                label: tr('Lock Screen', 'Kunci Layar'),
                onTap: () => _kirimPerintah("POWER"),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildActionChipButton(
                icon: Icons.notifications_none_outlined,
                label: tr('Notification', 'Notifikasi'),
                onTap: () => _kirimPerintah("NOTIF"),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildActionChipButton(
                icon: Icons.power_settings_new_outlined,
                label: tr('Power Menu', 'Menu Daya'),
                onTap: () => _kirimPerintah("POWER_MENU"),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // 3. Audio & Alat Ekstra
        Text(
          tr('AUDIO & PC SHORTCUTS', 'AUDIO & SHORTCUT PC'),
          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: t.textSecondary, letterSpacing: 0.6),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: _buildActionChipButton(
                icon: Icons.volume_up_outlined,
                label: 'Vol Up',
                onTap: () => _kirimPerintah("VOL_UP"),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildActionChipButton(
                icon: Icons.volume_down_outlined,
                label: 'Vol Down',
                onTap: () => _kirimPerintah("VOL_DOWN"),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildActionChipButton(
                icon: Icons.volume_off_outlined,
                label: 'Mute',
                onTap: () => _kirimPerintah("MUTE"),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _buildActionChipButton(
                icon: Icons.camera_alt_outlined,
                label: 'Screenshot',
                onTap: _takeScreenshot,
              ),
            ),
            const SizedBox(width: 6),
            _buildMiniIconButton(
              icon: Icons.folder_open_outlined,
              tooltip: tr('Open Screenshots Folder', 'Buka Folder Screenshot'),
              onTap: _openScreenshotFolder,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildActionChipButton(
                icon: Icons.content_paste_outlined,
                label: tr('Paste to Phone', 'Paste ke HP'),
                onTap: _pasteClipboardToPhone,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // 4. Berkas & Pasang APK (File Manager)
        Text(
          tr('FILES & APPS (FILE MANAGER)', 'BERKAS & APLIKASI (FILE MANAGER)'),
          style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: Color(0xFF8B949E), letterSpacing: 0.6),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: _buildActionChipButton(
                icon: Icons.android_outlined,
                label: tr('Install APK', 'Pasang APK'),
                onTap: _installApk,
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _buildActionChipButton(
                icon: Icons.upload_file_outlined,
                label: tr('Send File', 'Kirim File'),
                onTap: _pushFileToDevice,
              ),
            ),
            const SizedBox(width: 6),
            _buildMiniIconButton(
              icon: Icons.folder_shared_outlined,
              tooltip: tr('Open File Manager on Phone', 'Buka File Manager di HP'),
              onTap: _openPhoneFileManager,
            ),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: _buildActionChipButton(
                icon: Icons.apps_rounded,
                label: tr('Quick App Launcher', 'Buka Aplikasi Cepat'),
                onTap: _showAppLauncherDialog,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // 5. Kirim Teks / Buka Link Cepat ke HP
        Text(
          tr('QUICK LINK & TEXT TO PHONE', 'BUKA LINK & KIRIM TEKS KE HP'),
          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: t.textSecondary, letterSpacing: 0.6),
        ),
        const SizedBox(height: 5),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _quickSendController,
                style: TextStyle(fontSize: 10.5, color: t.textPrimary),
                onSubmitted: (v) => _openUrlOrSendText(asUrl: v.contains('.') && !v.contains(' ')),
                decoration: InputDecoration(
                  hintText: tr('https://... or text', 'https://... atau teks'),
                  hintStyle: TextStyle(fontSize: 9.5, color: t.textMuted),
                  isDense: true,
                  filled: true,
                  fillColor: t.inputFill,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(color: t.borderPrimary),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(color: t.borderPrimary),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 5),
            _buildMiniIconButton(
              icon: Icons.open_in_browser_rounded,
              tooltip: tr('Open URL on Phone', 'Buka Link di HP'),
              onTap: () => _openUrlOrSendText(asUrl: true),
            ),
            const SizedBox(width: 4),
            _buildMiniIconButton(
              icon: Icons.send_rounded,
              tooltip: tr('Type Text on Phone', 'Ketik Teks ke HP'),
              onTap: () => _openUrlOrSendText(asUrl: false),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOrientationChip(int mode, IconData icon, String label) {
    final isSel = _androidOrientationMode == mode;
    return Expanded(
      child: InkWell(
        onTap: () => _setAndroidOrientation(mode),
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSel ? const Color(0xFF2F81F7) : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 11, color: isSel ? Colors.white : t.textSecondary),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 8.5,
                    fontWeight: isSel ? FontWeight.w600 : FontWeight.w400,
                    color: isSel ? Colors.white : t.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeOperasiSection() {
    final bool isRunning = _scrcpyProcess != null || _activeScrcpyProcesses.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              tr('OPERATION MODE (1-CLICK)', 'MODE OPERASI (1-KLIK)'),
              style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: t.textSecondary, letterSpacing: 0.6),
            ),
            if (isRunning)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                decoration: BoxDecoration(
                  color: const Color(0x1F3FB950),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0x663FB950)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: Color(0xFF3FB950),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 3.5),
                    Text(
                      _getModeLabel(_scrcpyMode),
                      style: const TextStyle(fontSize: 8.5, color: Color(0xFF3FB950), fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: t.bgModeBox,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: t.borderPrimary),
          ),
          child: Row(
            children: [
              _buildModeChip('screen', Icons.phone_android_outlined, tr('Screen', 'Layar')),
              const SizedBox(width: 3),
              _buildModeChip('virtual', Icons.desktop_windows_outlined, 'Virtual'),
              const SizedBox(width: 3),
              _buildModeChip('camera', Icons.videocam_outlined, 'Webcam'),
              const SizedBox(width: 3),
              _buildModeChip('audio', Icons.mic_none_outlined, 'Mic'),
              const SizedBox(width: 3),
              _buildModeChip('otg', Icons.sports_esports_outlined, 'OTG'),
            ],
          ),
        ),

        // Sub-Pengaturan Mode Aktif
        if (_scrcpyMode == 'virtual') ...[
          const SizedBox(height: 7),
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: t.bgCard,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: t.borderPrimary),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.desktop_windows_outlined, size: 14, color: Color(0xFF58A6FF)),
                        const SizedBox(width: 5),
                        Text(
                          tr('Virtual Display (PC)', 'Layar Virtual (PC)'),
                          style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: t.textPrimary),
                        ),
                      ],
                    ),
                    InkWell(
                      onTap: () => _switchScrcpyMode('screen'),
                      borderRadius: BorderRadius.circular(4),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        child: Text(
                          tr('To Screen', 'Ke Layar'),
                          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: t.brandPrimary),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    for (final preset in const [
                      ('1920x1080/240', '1080p HD'),
                      ('1280x720/200', '720p'),
                      ('1080x1920/320', 'Portrait'),
                    ]) ...[
                      Expanded(
                        child: InkWell(
                          onTap: () {
                            _updateState(() => _virtualDisplaySize = preset.$1);
                            _saveUserSettings();
                          },
                          borderRadius: BorderRadius.circular(5),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _virtualDisplaySize == preset.$1 ? t.brandPrimary : t.bgSegmentInactive,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: _virtualDisplaySize == preset.$1 ? t.brandPrimary : t.borderPrimary,
                              ),
                            ),
                            child: Text(
                              preset.$2,
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w600,
                                color: _virtualDisplaySize == preset.$1 ? Colors.white : t.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => _showAppLauncherDialog(pickForVirtualDisplay: true),
                        borderRadius: BorderRadius.circular(5),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: t.bgButton,
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: _virtualDisplayAppPackage.isNotEmpty ? t.brandPrimary : t.borderPrimary,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.apps_rounded,
                                size: 13,
                                color: _virtualDisplayAppPackage.isNotEmpty ? t.brandPrimary : t.textSecondary,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _virtualDisplayAppPackage.isNotEmpty
                                      ? _virtualDisplayAppPackage
                                      : tr('Pick App to Launch (Recommended)', 'Pilih Aplikasi untuk Dibuka (Disarankan)'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w600,
                                    color: _virtualDisplayAppPackage.isNotEmpty ? t.textPrimary : t.textSecondary,
                                  ),
                                ),
                              ),
                              Icon(Icons.chevron_right_rounded, size: 14, color: t.textMuted),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (_virtualDisplayAppPackage.isNotEmpty) ...[
                      const SizedBox(width: 4),
                      _buildMiniIconButton(
                        icon: Icons.close_rounded,
                        tooltip: tr('Clear selected app', 'Hapus pilihan aplikasi'),
                        size: 27,
                        iconSize: 13,
                        onTap: () {
                          _updateState(() => _virtualDisplayAppPackage = '');
                          _saveUserSettings();
                        },
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
        if (_scrcpyMode == 'camera') ...[
          const SizedBox(height: 7),
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: t.bgCard,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: t.borderPrimary),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.videocam_outlined, size: 14, color: Color(0xFF58A6FF)),
                        const SizedBox(width: 5),
                        Text(
                          tr('Phone Webcam', 'Webcam HP'),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: t.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: isRunning ? const Color(0x1F3FB950) : const Color(0x1F8B949E),
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(color: isRunning ? const Color(0x663FB950) : const Color(0x338B949E)),
                      ),
                      child: Text(
                        isRunning ? 'LIVE ${_formatDuration(_webcamStreamingSeconds)}' : tr('READY', 'SIAP'),
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w600,
                          color: isRunning ? const Color(0xFF3FB950) : const Color(0xFF8B949E),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Status Lensa & Orientasi
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: BoxDecoration(
                    color: t.bgSubCard,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: t.borderSecondary),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _cameraFacing == 'front' ? Icons.camera_front_outlined : Icons.camera_rear_outlined,
                            size: 13,
                            color: t.textSecondary,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            _cameraFacing == 'front' ? tr('Front Camera', 'Kamera Depan') : tr('Rear Camera', 'Kamera Belakang'),
                            style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w500, color: t.textPrimary),
                          ),
                        ],
                      ),
                      Text(
                        _cameraOrientation == 'portrait' ? tr('Portrait Format', 'Format Tegak') : tr('Landscape Format', 'Format Mendatar'),
                        style: TextStyle(fontSize: 9, color: t.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 7),

                // Tombol Aksi Kontrol
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final nextFacing = _cameraFacing == 'front' ? 'back' : 'front';
                          _updateState(() => _cameraFacing = nextFacing);
                          if (_scrcpyMode == 'camera' && (_scrcpyProcess != null || _activeScrcpyProcesses.isNotEmpty)) {
                            _showToast(tr("Switching to ${nextFacing == 'front' ? 'Front' : 'Back'} Camera...", "Beralih ke Kamera ${nextFacing == 'front' ? 'Depan' : 'Belakang'}..."));
                            await _stopAllMirroring();
                            await Future.delayed(const Duration(milliseconds: 300));
                            _startMirroring();
                          }
                        },
                        borderRadius: BorderRadius.circular(4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: t.bgButton,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: t.borderSubtle),
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.flip_camera_android_outlined, size: 12, color: t.textSecondary),
                              const SizedBox(width: 4),
                              Text(
                                _cameraFacing == 'front' ? tr('Switch Rear', 'Ganti Belakang') : tr('Switch Front', 'Ganti Depan'),
                                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w500, color: t.textPrimary),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final nextOrientation = _cameraOrientation == 'portrait' ? 'landscape' : 'portrait';
                          _updateState(() => _cameraOrientation = nextOrientation);
                          if (_scrcpyMode == 'camera' && (_scrcpyProcess != null || _activeScrcpyProcesses.isNotEmpty)) {
                            _showToast(_isIndonesian ? 'Beralih format ${nextOrientation == 'portrait' ? 'Tegak' : 'Mendatar'}...' : 'Switching to ${nextOrientation == 'portrait' ? 'Portrait' : 'Landscape'}...');
                            await _stopAllMirroring();
                            await Future.delayed(const Duration(milliseconds: 300));
                            _startMirroring();
                          }
                        },
                        borderRadius: BorderRadius.circular(4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: t.bgButton,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: t.borderSubtle),
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.screen_rotation_outlined, size: 12, color: t.textSecondary),
                              const SizedBox(width: 4),
                              Text(
                                _cameraOrientation == 'portrait' ? tr('Landscape', 'Mendatar') : tr('Portrait', 'Tegak'),
                                style: TextStyle(fontSize: 9, fontWeight: FontWeight.w500, color: t.textPrimary),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    InkWell(
                      onTap: () => _switchScrcpyMode('screen'),
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1F6FEB),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.phone_android_outlined, size: 12, color: Colors.white),
                            const SizedBox(width: 3),
                            Text(
                              tr('To Screen', 'Ke Layar'),
                              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ] else if (_scrcpyMode == 'otg') ...[
          const SizedBox(height: 7),
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: t.bgCard,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: t.borderPrimary),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.sports_esports_outlined, size: 14, color: Color(0xFF58A6FF)),
                        const SizedBox(width: 5),
                        Text(
                          tr('OTG Hardware Control', 'Kontrol Hardware OTG'),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: t.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: isRunning ? const Color(0x1F3FB950) : const Color(0x1F8B949E),
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(color: isRunning ? const Color(0x663FB950) : const Color(0x338B949E)),
                      ),
                      child: Text(
                        isRunning ? 'ACTIVE ${_formatDuration(_otgActiveSeconds)}' : tr('READY', 'SIAP'),
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w600,
                          color: isRunning ? const Color(0xFF3FB950) : const Color(0xFF8B949E),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Mode Mouse Selector: Bebas vs Kunci
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          if (_otgMouseMode != 'sdk') {
                            _updateState(() => _otgMouseMode = 'sdk');
                            if (_scrcpyMode == 'otg' && (_scrcpyProcess != null || _activeScrcpyProcesses.isNotEmpty)) {
                              _showToast(_isIndonesian ? 'Beralih ke Mouse Bebas...' : 'Switching to Free Mouse...');
                              await _stopAllMirroring();
                              await Future.delayed(const Duration(milliseconds: 300));
                              _startMirroring();
                            }
                          }
                        },
                        borderRadius: BorderRadius.circular(4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: _otgMouseMode == 'sdk' ? const Color(0xFF1F6FEB) : t.bgSubCard,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: _otgMouseMode == 'sdk' ? const Color(0xFF388BFD) : t.borderSecondary,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            tr('Free Mouse (PC & Device)', 'Mouse Bebas (PC & HP)'),
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: _otgMouseMode == 'sdk' ? FontWeight.w600 : FontWeight.w400,
                              color: _otgMouseMode == 'sdk' ? Colors.white : t.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          if (_otgMouseMode != 'uhid') {
                            _updateState(() => _otgMouseMode = 'uhid');
                            if (_scrcpyMode == 'otg' && (_scrcpyProcess != null || _activeScrcpyProcesses.isNotEmpty)) {
                              _showToast(_isIndonesian ? 'Beralih ke Mouse Kunci (Mode Game)...' : 'Switching to Locked Mouse (FPS Mode)...');
                              await _stopAllMirroring();
                              await Future.delayed(const Duration(milliseconds: 300));
                              _startMirroring();
                            }
                          }
                        },
                        borderRadius: BorderRadius.circular(4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: _otgMouseMode == 'uhid' ? const Color(0xFF1F6FEB) : t.bgSubCard,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: _otgMouseMode == 'uhid' ? const Color(0xFF388BFD) : t.borderSecondary,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            tr('Locked Mouse (FPS Game)', 'Mouse Kunci (Game FPS)'),
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: _otgMouseMode == 'uhid' ? FontWeight.w600 : FontWeight.w400,
                              color: _otgMouseMode == 'uhid' ? Colors.white : t.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),

                // Catatan ringkas & Tombol Ke Layar
                Row(
                  children: [
                    if (_otgMouseMode == 'uhid')
                      Expanded(
                        child: Text(
                          tr('Press Left Alt to release cursor', 'Tekan tombol Left Alt untuk melepas kursor'),
                          style: TextStyle(fontSize: 8.5, color: t.textSecondary),
                        ),
                      )
                    else
                      const Spacer(),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () => _switchScrcpyMode('screen'),
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(
                          color: t.bgButton,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: t.borderSubtle),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.phone_android_outlined, size: 12, color: t.textSecondary),
                            const SizedBox(width: 3),
                            Text(
                              tr('To Screen', 'Ke Layar'),
                              style: TextStyle(fontSize: 9, fontWeight: FontWeight.w500, color: t.textPrimary),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ] else if (_scrcpyMode == 'audio') ...[
          const SizedBox(height: 7),
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: t.bgCard,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: t.borderPrimary),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _isMicMuted ? Icons.mic_off_outlined : Icons.mic_outlined,
                          size: 14,
                          color: _isMicMuted ? const Color(0xFFF85149) : const Color(0xFF58A6FF),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          tr('Phone Microphone', 'Mikrofon HP'),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: t.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: _isMicMuted
                            ? const Color(0x1FF85149)
                            : (isRunning ? const Color(0x1F3FB950) : const Color(0x1F8B949E)),
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(
                          color: _isMicMuted
                              ? const Color(0x66F85149)
                              : (isRunning ? const Color(0x663FB950) : const Color(0x338B949E)),
                        ),
                      ),
                      child: Text(
                        _isMicMuted
                            ? 'MUTED'
                            : (isRunning ? 'LIVE ${_formatDuration(_micStreamingSeconds)}' : tr('READY', 'SIAP')),
                        style: TextStyle(
                          fontSize: 8.5,
                          fontWeight: FontWeight.w600,
                          color: _isMicMuted
                              ? const Color(0xFFF85149)
                              : (isRunning ? const Color(0xFF3FB950) : const Color(0xFF8B949E)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Equalizer Visualizer Waveform
                Container(
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: t.bgSubCard,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: t.borderSecondary),
                  ),
                  child: StudioAudioVisualizer(
                    isStreaming: isRunning,
                    isMuted: _isMicMuted,
                  ),
                ),
                const SizedBox(height: 7),

                // Action Buttons: Mute/Unmute & Kembali ke Layar
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _toggleMicMute,
                        borderRadius: BorderRadius.circular(4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            color: _isMicMuted ? const Color(0xFFDA3633) : t.bgButton,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: _isMicMuted ? const Color(0xFFF85149) : t.borderSubtle),
                          ),
                          alignment: Alignment.center,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _isMicMuted ? Icons.mic_outlined : Icons.mic_off_outlined,
                                size: 12,
                                color: _isMicMuted ? Colors.white : t.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _isMicMuted
                                    ? tr('Unmute Mic', 'Buka Mic')
                                    : tr('Mute Mic', 'Bisukan Mic'),
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w500,
                                  color: _isMicMuted ? Colors.white : t.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () => _switchScrcpyMode('screen'),
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1F6FEB),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.phone_android_outlined, size: 12, color: Colors.white),
                            const SizedBox(width: 3),
                            Text(
                              tr('To Screen', 'Ke Layar'),
                              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildModeChip(String mode, IconData icon, String label) {
    final bool isSelected = _scrcpyMode == mode;
    return Expanded(
      child: InkWell(
        onTap: () => _switchScrcpyMode(mode),
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF1F6FEB) : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: isSelected ? const Color(0xFF58A6FF) : Colors.transparent,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 13,
                color: isSelected ? Colors.white : t.textSecondary,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? Colors.white : t.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


}
