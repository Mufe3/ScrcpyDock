part of '../main.dart';

extension _TabDeviceExt on _DashboardPanelState {
  Widget _buildTabPerangkat(bool isConnected) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Header & Tombol Pindai
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              tr('DEVICE LIST (${_connectedDevicesList.length})', 'DAFTAR PERANGKAT (${_connectedDevicesList.length})'),
              style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: t.textSecondary, letterSpacing: 0.5),
            ),
            InkWell(
              onTap: _checkAdbConnection,
              borderRadius: BorderRadius.circular(4),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  children: [
                    const Icon(Icons.refresh_outlined, size: 11, color: Color(0xFF58A6FF)),
                    const SizedBox(width: 3),
                    Text(tr('Rescan', 'Pindai Ulang'), style: const TextStyle(fontSize: 10, color: Color(0xFF58A6FF), fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Tata Letak Multi-Device (Grid Adaptif vs Berdampingan)
        if (_connectedDevicesList.length > 1 || _activeScrcpyProcesses.length > 1) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: t.bgModeBox,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: t.borderPrimary),
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () {
                      _updateState(() => _multiWindowLayout = 'grid');
                      _syncScrcpyToPanel();
                      _showToast(tr('Adaptive Grid active (auto-fit on screen)', 'Mode Grid Adaptif aktif (otomatis pas di layar)'));
                    },
                    borderRadius: BorderRadius.circular(4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: _multiWindowLayout == 'grid' ? const Color(0xFF2F81F7) : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.grid_view_rounded, size: 11, color: _multiWindowLayout == 'grid' ? Colors.white : t.textSecondary),
                          const SizedBox(width: 3),
                          Text(
                            tr('Adaptive Grid', 'Grid Adaptif'),
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: _multiWindowLayout == 'grid' ? FontWeight.bold : FontWeight.w400,
                              color: _multiWindowLayout == 'grid' ? Colors.white : t.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      _updateState(() => _multiWindowLayout = 'horizontal');
                      _syncScrcpyToPanel();
                      _showToast(tr('Side by Side active', 'Mode Berdampingan aktif'));
                    },
                    borderRadius: BorderRadius.circular(4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: _multiWindowLayout == 'horizontal' ? const Color(0xFF2F81F7) : Colors.transparent,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.view_column_rounded, size: 11, color: _multiWindowLayout == 'horizontal' ? Colors.white : t.textSecondary),
                          const SizedBox(width: 3),
                          Text(
                            tr('Side by Side', 'Berdampingan'),
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: _multiWindowLayout == 'horizontal' ? FontWeight.bold : FontWeight.w400,
                              color: _multiWindowLayout == 'horizontal' ? Colors.white : t.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                InkWell(
                  onTap: () async {
                    _snapAllActiveWindowsToAspectRatio(force: true);
                    _syncScrcpyToPanel();
                    _showToast(tr('Windows aligned & snapped cleanly', 'Jendela dirapikan & area hitam dipangkas pas'));
                  },
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    decoration: BoxDecoration(
                      color: t.bgButton,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: t.borderSubtle),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.auto_fix_high_rounded, size: 11, color: Color(0xFF58A6FF)),
                        const SizedBox(width: 2),
                        Text(tr('Auto Align', 'Rapikan'), style: const TextStyle(fontSize: 9, color: Color(0xFF58A6FF), fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],

        if (_connectedDevicesList.isEmpty)
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: t.bgCard,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: t.borderPrimary),
            ),
            child: Column(
              children: [
                const Icon(Icons.phonelink_erase_outlined, size: 28, color: Color(0xFF6E7681)),
                const SizedBox(height: 6),
                Text(tr('No Devices Detected', 'Tidak Ada Perangkat Terdeteksi'), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textPrimary)),
                const SizedBox(height: 3),
                Text(tr('Connect via USB cable or Wi-Fi to list devices.', 'Colokkan kabel USB atau hubungkan via Wi-Fi untuk menampilkan daftar HP.'), textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: t.textSecondary)),
              ],
            ),
          )
        else
          ..._connectedDevicesList.map((dev) {
            final isSelected = dev.serial == _selectedDeviceSerial;
            final isOnline = dev.state == 'device';
            final isMirroringThis = _activeScrcpyProcesses.containsKey(dev.serial) || (isSelected && _scrcpyProcess != null);

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isSelected ? t.activeCardBg : t.bgCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? const Color(0xFF2F81F7) : t.borderPrimary,
                  width: isSelected ? 1.5 : 1,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        dev.isWifi ? Icons.wifi_outlined : Icons.usb_outlined,
                        size: 16,
                        color: isSelected ? const Color(0xFF0969DA) : t.textSecondary,
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    _getDeviceDisplayName(dev, dev.serial),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: isSelected ? (_isDarkMode ? Colors.white : const Color(0xFF0969DA)) : t.textPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Tooltip(
                                  message: tr('Rename device alias', 'Ubah nama alias perangkat'),
                                  child: InkWell(
                                    onTap: () => _showRenameDeviceDialog(dev),
                                    borderRadius: BorderRadius.circular(4),
                                    child: Padding(
                                      padding: const EdgeInsets.all(2),
                                      child: Icon(Icons.edit_outlined, size: 11.5, color: t.textMuted),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 1),
                            Text(
                              '${dev.serial} - ${dev.isWifi ? tr("Wireless (Wi-Fi)", "Nirkabel (Wi-Fi)") : tr("USB Cable", "Kabel USB")}',
                              style: TextStyle(fontSize: 9.5, color: t.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      if (isMirroringThis) ...[
                        Container(
                          margin: const EdgeInsets.only(right: 5),
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0x263FB950),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0x663FB950)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.screen_share_rounded, size: 9.5, color: Color(0xFF3FB950)),
                              const SizedBox(width: 3),
                              Text(
                                tr('Mirror Active', 'Mirror Aktif'),
                                style: const TextStyle(fontSize: 8.5, fontWeight: FontWeight.w700, color: Color(0xFF3FB950)),
                              ),
                            ],
                          ),
                        ),
                      ],
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isOnline ? const Color(0x26238636) : const Color(0x26DA3633),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: isOnline ? const Color(0x663FB950) : const Color(0x66F85149)),
                        ),
                        child: Text(
                          isOnline ? 'Online' : dev.state,
                          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: isOnline ? const Color(0xFF3FB950) : const Color(0xFFF85149)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            _updateState(() {
                              _selectedDeviceSerial = dev.serial;
                              _connectedDeviceName = dev.model.isNotEmpty ? dev.model : dev.serial;
                            });
                            _showToast(tr('Navigation target changed to: ${dev.displayName}', 'Target navigasi diubah ke: ${dev.displayName}'));
                          },
                          icon: Icon(
                            isSelected ? Icons.check_circle_outline_rounded : Icons.radio_button_unchecked_outlined,
                            size: 13,
                            color: isSelected ? const Color(0xFF3FB950) : const Color(0xFF8B949E),
                          ),
                          label: Text(
                            isSelected ? tr('Active Target', 'Target Aktif') : tr('Select Target', 'Pilih Target'),
                            style: TextStyle(
                              fontSize: 10,
                              color: isSelected ? const Color(0xFF3FB950) : const Color(0xFFC9D1D9),
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                            side: BorderSide(color: isSelected ? const Color(0xFF3FB950) : const Color(0xFF30363D)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: isOnline ? () => _toggleMirrorSingleDevice(dev.serial) : null,
                          icon: Icon(
                            isMirroringThis ? Icons.stop_circle_outlined : Icons.screen_share_outlined,
                            size: 13,
                            color: Colors.white,
                          ),
                          label: Text(
                            isMirroringThis ? tr('Stop Mirror', 'Stop Mirror') : tr('Mirror Device', 'Mirror HP Ini'),
                            style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w600),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isMirroringThis ? const Color(0xFFDA3633) : const Color(0xFF238636),
                            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }),

        if (_connectedDevicesList.length > 1) ...[
          const SizedBox(height: 4),
          ElevatedButton.icon(
            onPressed: _startMultiMirroringAll,
            icon: const Icon(Icons.splitscreen_outlined, size: 15, color: Colors.white),
            label: Text(
              tr('Mirror All Devices (Multi-Window)', 'Mirror Semua HP Bersamaan (Multi-Window)'),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1F6FEB),
              padding: const EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(height: 6),
          if (_activeScrcpyProcesses.isNotEmpty)
            OutlinedButton.icon(
              onPressed: _stopAllMirroring,
              icon: const Icon(Icons.close_outlined, size: 14, color: Color(0xFFF85149)),
              label: Text(
                tr('Close All Mirror Windows', 'Tutup Semua Jendela Mirroring'),
                style: const TextStyle(fontSize: 10.5, color: Color(0xFFF85149)),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0x66F85149)),
                padding: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          const SizedBox(height: 8),
        ],

        // 2. Modul Pusat Sambungan Wi-Fi & Nirkabel
        Container(
          margin: const EdgeInsets.only(top: 6),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: t.bgCard,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: t.borderPrimary),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: _isWifiConnected ? const Color(0x2E3FB950) : const Color(0x2E2F81F7),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      _isWifiConnected ? Icons.wifi_outlined : Icons.wifi_tethering_outlined,
                      size: 18,
                      color: _isWifiConnected ? const Color(0xFF3FB950) : const Color(0xFF58A6FF),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isWifiConnected ? tr('Wi-Fi Mode Active', 'Mode Wi-Fi Aktif') : tr('Wi-Fi Connection Hub', 'Pusat Sambungan Wi-Fi'),
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: t.textPrimary),
                        ),
                        Text(
                          _isWifiConnected
                              ? tr('Connected to ${_deviceIp.isNotEmpty ? _deviceIp : "Phone"}:5555', 'Tersambung ke ${_deviceIp.isNotEmpty ? _deviceIp : "HP"}:5555')
                              : tr('4 Connection Methods & Network Diagnostics', '4 Metode Koneksi & Diagnosis Jaringan'),
                          style: TextStyle(
                            fontSize: 10,
                            color: _isWifiConnected ? const Color(0xFF3FB950) : t.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.refresh_outlined, size: 14, color: t.textSecondary),
                    tooltip: tr('Refresh Network Info', 'Segarkan Info Jaringan'),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: () {
                      _detectNetworkInfo();
                      _checkAdbConnection();
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Kartu Diagnostik IP PC vs HP
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: t.bgSubCard,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: t.borderSecondary),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.computer_outlined, size: 12, color: t.textSecondary),
                        const SizedBox(width: 4),
                        Text('PC: ', style: TextStyle(fontSize: 9.5, color: t.textSecondary)),
                        Expanded(
                          child: Text(
                            _pcLocalIp.isNotEmpty ? _pcLocalIp : tr('Checking...', 'Memeriksa...'),
                            style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: t.textPrimary),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(Icons.phone_android_outlined, size: 12, color: t.textSecondary),
                        const SizedBox(width: 4),
                        Text('HP: ', style: TextStyle(fontSize: 9.5, color: t.textSecondary)),
                        Expanded(
                          child: Text(
                            _deviceIp.isNotEmpty
                                ? '$_deviceIp${_deviceSsid.isNotEmpty ? " ($_deviceSsid)" : ""}'
                                : tr('Not detected yet', 'Belum terdeteksi'),
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w600,
                              color: _deviceIp.isNotEmpty ? const Color(0xFF0969DA) : t.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    if (_pcLocalIp.isNotEmpty && _deviceIp.isNotEmpty && !_isSameSubnet(_pcLocalIp, _deviceIp)) ...[
                      const SizedBox(height: 6),
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0x1AD29922),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: const Color(0x66D29922)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.warning_amber_rounded, size: 13, color: Color(0xFFE3B341)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                tr(
                                  'Different Subnet: PC ($_pcLocalIp) & Phone ($_deviceIp). Connect phone to the same Wi-Fi as PC (or use Phone/PC Hotspot) to open ports.',
                                  'Beda Subnet Jaringan: PC ($_pcLocalIp) dan HP ($_deviceIp). Sambungkan HP ke Wi-Fi yang sama dengan PC (atau gunakan Hotspot HP/PC) agar port terbuka.',
                                ),
                                style: const TextStyle(fontSize: 9, color: Color(0xFFE3B341), height: 1.3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Pesan Status
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  color: t.bgSubCard,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: t.borderSecondary),
                ),
                child: Text(
                  _wifiStatusMsg,
                  style: TextStyle(fontSize: 9.5, color: t.textPrimary, height: 1.3),
                ),
              ),
              const SizedBox(height: 10),

              if (_isWifiConnected) ...[
                // Jika sudah terkoneksi
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFFF85149),
                      side: const BorderSide(color: Color(0xFFF85149)),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    ),
                    onPressed: () => _disconnectWifi(),
                    icon: const Icon(Icons.wifi_off_outlined, size: 15),
                    label: Text(tr('Disconnect Wi-Fi', 'Putuskan Wi-Fi'), style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600)),
                  ),
                ),
              ] else ...[
                // Pilihan Jalur Koneksi (5 Tabs)
                Row(
                  children: [
                    _buildWifiTabChip(0, tr('QR Code', 'Kode QR')),
                    const SizedBox(width: 4),
                    _buildWifiTabChip(1, 'Auto USB'),
                    const SizedBox(width: 4),
                    _buildWifiTabChip(2, 'Pair A11+'),
                    const SizedBox(width: 4),
                    _buildWifiTabChip(3, 'Manual IP'),
                    const SizedBox(width: 4),
                    _buildWifiTabChip(4, 'Scan Net'),
                  ],
                ),
                const SizedBox(height: 10),

                // Konten per Tab
                if (_wirelessMethodTab == 0) ...[
                  // TAB 0: Pasangkan Otomatis via Kode QR (Android 11+)
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: t.bgSubCard,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: t.borderSecondary),
                    ),
                    child: Column(
                      children: [
                        Text(
                          tr('On phone: Developer Options > Wireless Debugging > "Pair device with QR code", then scan this code:', 'Buka HP: Opsi Pengembang > Debugging Nirkabel > "Pasangkan perangkat dengan kode QR", lalu scan kode ini:'),
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 9.5, color: t.textSecondary, height: 1.3),
                        ),
                        const SizedBox(height: 10),

                        // QR Code Card
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: const [
                              BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 2)),
                            ],
                          ),
                          child: QrImageView(
                            data: _qrPairingPayload.isNotEmpty
                                ? _qrPairingPayload
                                : 'WIFI:T:ADB;S:ScrcpyDock;P:123456;;',
                            version: QrVersions.auto,
                            size: 130.0,
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.all(2),
                          ),
                        ),
                        const SizedBox(height: 10),

                        // PIN & Acak Ulang Bar
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: t.bgCard,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: t.borderPrimary),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.key_outlined, size: 13, color: Color(0xFF58A6FF)),
                              const SizedBox(width: 5),
                              Text(
                                'PIN: $_qrPairingPassword',
                                style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: t.textPrimary, letterSpacing: 0.5),
                              ),
                              const SizedBox(width: 8),
                              InkWell(
                                onTap: () {
                                  _updateState(() {
                                    _generateQrPairingData();
                                    _startQrPairingListener();
                                  });
                                  _showToast(_isIndonesian ? 'Kode QR & PIN baru dibuat!' : 'New QR Code & PIN generated!');
                                },
                                borderRadius: BorderRadius.circular(4),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.refresh_rounded, size: 12, color: Color(0xFF58A6FF)),
                                      const SizedBox(width: 2),
                                      Text(tr('Randomize PIN', 'Acak PIN'), style: const TextStyle(fontSize: 9.5, color: Color(0xFF58A6FF), fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Status Pemindaian Realtime
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: t.bgCard,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: _isQrPairingActive ? const Color(0x662F81F7) : t.borderPrimary),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (_isQrPairingActive) ...[
                                const SizedBox(
                                  width: 10,
                                  height: 10,
                                  child: CircularProgressIndicator(strokeWidth: 1.8, color: Color(0xFF58A6FF)),
                                ),
                                const SizedBox(width: 7),
                              ],
                              Flexible(
                                child: Text(
                                  _qrPairingStatus,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w500,
                                    color: _qrPairingStatus.contains('Sukses') || _qrPairingStatus.contains('Berhasil') || _qrPairingStatus.contains('Success')
                                        ? const Color(0xFF3FB950)
                                        : t.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (_wirelessMethodTab == 1) ...[
                  // TAB 1: Otomatis USB Helper
                  Text(
                    tr(
                      '1. Connect USB cable to Phone & PC.\n2. Click button below to enable port 5555.\n3. After success status, USB cable can be disconnected!',
                      '1. Colokkan kabel USB ke HP & PC.\n2. Klik tombol di bawah untuk mengaktifkan port 5555.\n3. Setelah status sukses, kabel USB bisa dicabut!',
                    ),
                    style: const TextStyle(fontSize: 9.5, color: Color(0xFF8B949E), height: 1.4),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2F81F7),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        elevation: 0,
                      ),
                      onPressed: _isConnectingWifi ? null : _connectWifiWireless,
                      icon: _isConnectingWifi
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.wifi_find_outlined, size: 15),
                      label: Text(
                        _isConnectingWifi ? tr('Connecting...', 'Menyambungkan...') : tr('Enable Wi-Fi (1-Click)', 'Aktifkan Wi-Fi (1-Klik)'),
                        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ] else if (_wirelessMethodTab == 2) ...[
                  // TAB 2: Android 11+ Pairing Nirkabel (Tanpa Kabel USB)
                  Text(
                    tr(
                      'Official Android 11+ feature: On phone, open Developer Options > Wireless Debugging > "Pair device with pairing code".',
                      'Fitur resmi Android 11+: Di HP, buka Opsi Pengembang > Debugging Nirkabel > "Pasangkan perangkat dengan kode penyambungan".',
                    ),
                    style: TextStyle(fontSize: 9, color: t.textSecondary, height: 1.3),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _pairingHostController,
                          style: TextStyle(fontSize: 10.5, color: t.textPrimary),
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: tr('Pairing IP:Port (e.g. 192.168.0.132:38921)', 'IP:Port Pairing (cth: 192.168.0.132:38921)'),
                            hintStyle: TextStyle(fontSize: 9, color: t.textMuted),
                            filled: true,
                            fillColor: t.inputFill,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: BorderSide(color: t.borderSecondary),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: const BorderSide(color: Color(0xFF58A6FF)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 90,
                        child: TextField(
                          controller: _pairingCodeController,
                          style: TextStyle(fontSize: 10.5, color: t.textPrimary),
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: tr('6-Digit Code', 'Kode 6-Digit'),
                            hintStyle: TextStyle(fontSize: 9, color: t.textMuted),
                            filled: true,
                            fillColor: t.inputFill,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: BorderSide(color: t.borderSecondary),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: const BorderSide(color: Color(0xFF58A6FF)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _pairingConnectPortController,
                    style: TextStyle(fontSize: 10.5, color: t.textPrimary),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: tr('Main Connect Port (optional, e.g. 41235)', 'Port Sambungan Utama (opsional, cth: 41235)'),
                      hintStyle: TextStyle(fontSize: 9, color: t.textMuted),
                      filled: true,
                      fillColor: t.inputFill,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: BorderSide(color: t.borderSecondary),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(6),
                        borderSide: const BorderSide(color: Color(0xFF58A6FF)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1F6FEB),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        elevation: 0,
                      ),
                      onPressed: _isConnectingWifi ? null : _pairAndConnectWireless,
                      icon: _isConnectingWifi
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.qr_code_scanner_outlined, size: 15),
                      label: Text(
                        _isConnectingWifi ? tr('Processing...', 'Memproses...') : tr('Pair & Connect', 'Pasangkan & Sambungkan'),
                        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ] else if (_wirelessMethodTab == 3) ...[
                  // TAB 3: Input Manual IP & Port
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _manualIpController,
                          style: TextStyle(fontSize: 10.5, color: t.textPrimary),
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: tr('Phone IP (e.g. 192.168.0.132)', 'IP HP (cth: 192.168.0.132)'),
                            hintStyle: TextStyle(fontSize: 9.5, color: t.textMuted),
                            filled: true,
                            fillColor: t.inputFill,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: BorderSide(color: t.borderSecondary),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: const BorderSide(color: Color(0xFF58A6FF)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      SizedBox(
                        width: 65,
                        child: TextField(
                          controller: _manualPortController,
                          style: TextStyle(fontSize: 10.5, color: t.textPrimary),
                          decoration: InputDecoration(
                            isDense: true,
                            hintText: '5555',
                            hintStyle: TextStyle(fontSize: 9.5, color: t.textMuted),
                            filled: true,
                            fillColor: t.inputFill,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: BorderSide(color: t.borderSecondary),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(6),
                              borderSide: const BorderSide(color: Color(0xFF58A6FF)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF238636),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        elevation: 0,
                      ),
                      onPressed: _isConnectingWifi ? null : _connectManualWifi,
                      icon: _isConnectingWifi
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.link_outlined, size: 15),
                      label: Text(
                        _isConnectingWifi ? tr('Connecting...', 'Menghubungkan...') : tr('Connect to this IP', 'Sambungkan ke IP Ini'),
                        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ] else if (_wirelessMethodTab == 4) ...[
                  // TAB 4: Pindai Jaringan (Scan mDNS & Port 5555)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isDarkMode ? const Color(0xFF21262D) : t.bgButton,
                        foregroundColor: const Color(0xFF0969DA),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        side: BorderSide(color: t.borderSecondary),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        elevation: 0,
                      ),
                      onPressed: _isScanningWifi ? null : _scanWifiNetwork,
                      icon: _isScanningWifi
                          ? const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF58A6FF)),
                            )
                          : const Icon(Icons.radar_outlined, size: 15),
                      label: Text(
                        _isScanningWifi ? tr('Scanning Network...', 'Memindai Jaringan...') : tr('Scan Devices (mDNS & Port)', 'Pindai Perangkat (mDNS & Port)'),
                        style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  if (_discoveredDevices.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ..._discoveredDevices.map((d) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 5),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                        decoration: BoxDecoration(
                          color: t.bgSubCard,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: t.borderSecondary),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.wifi_outlined, size: 14, color: Color(0xFF3FB950)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    d['address'] ?? '',
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: t.textPrimary),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Builder(
                                    builder: (context) {
                                      final rawName = d['name'] ?? '';
                                      final nameStr = (rawName == 'Perangkat Port 5555' || rawName == 'Device Port 5555')
                                          ? tr('Device Port 5555', 'Perangkat Port 5555')
                                          : rawName;
                                      return Text(
                                        '$nameStr (${d['type']})',
                                        style: TextStyle(fontSize: 8.5, color: t.textSecondary),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                final addr = d['address'] ?? '';
                                if (addr.isNotEmpty) {
                                  final parts = addr.split(':');
                                  _manualIpController.text = parts.first;
                                  if (parts.length > 1) _manualPortController.text = parts[1];
                                  _connectManualWifi();
                                }
                              },
                              borderRadius: BorderRadius.circular(4),
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF238636),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(tr('Connect', 'Hubungkan'), style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: Colors.white)),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ] else ...[
                    const SizedBox(height: 6),
                    Text(
                      tr(
                        'Auto scan detects devices with Wireless Debugging (mDNS) enabled or open port 5555 on local network.',
                        'Pindai otomatis mendeteksi perangkat yang mengaktifkan Wireless Debugging (mDNS) atau membuka port 5555 di jaringan lokal.',
                      ),
                      style: TextStyle(fontSize: 9, color: t.textSecondary, height: 1.3),
                    ),
                  ],
                ],
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),

        // 3. Tips Praktis Jaringan & Hotspot
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: t.bgSubCard,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: t.borderSecondary),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('Quick Wi-Fi Troubleshooting (Different Subnet / Office / Dorm):', 'Solusi Cepat Kendala Wi-Fi (Beda Jaringan / Kos / Kantor):'),
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: t.textPrimary),
              ),
              const SizedBox(height: 4),
              Text(
                tr(
                  '• Use Phone Hotspot: Turn on Personal Hotspot on phone and connect PC to it (100% guaranteed same IP subnet & bypasses router AP isolation).\n• Check Wi-Fi: If PC uses LAN cable to the main router (192.168.100.x), ensure phone connects to that same router Wi-Fi, not a secondary router on a different subnet.',
                  '• Gunakan Hotspot HP: Nyalakan Hotspot di HP, lalu sambungkan PC ke Hotspot tersebut (100% dijamin satu segmen IP & anti-blokir router).\n• Periksa Wi-Fi: Jika PC tercolok kabel LAN ke Modem utama (192.168.100.x), pastikan HP terhubung ke Wi-Fi modem tersebut, bukan router tambahan yang berbeda subnet.',
                ),
                style: TextStyle(fontSize: 9.5, color: t.textSecondary, height: 1.4),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWifiTabChip(int index, String label) {
    final isSel = _wirelessMethodTab == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          _updateState(() {
            _wirelessMethodTab = index;
            if (index == 0) {
              _startQrPairingListener();
            } else {
              _stopQrPairingListener();
            }
          });
        },
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 5),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSel ? const Color(0xFF2F81F7) : t.bgSubCard,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: isSel ? const Color(0xFF2F81F7) : t.borderSecondary),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 8.5,
              fontWeight: isSel ? FontWeight.w600 : FontWeight.w400,
              color: isSel ? Colors.white : t.textSecondary,
            ),
          ),
        ),
      ),
    );
  }


}
