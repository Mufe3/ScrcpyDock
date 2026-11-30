part of '../main.dart';

extension _WirelessAdbExt on _DashboardPanelState {
  bool _isSameSubnet(String ip1, String ip2) {
    if (ip1.isEmpty || ip2.isEmpty) return false;
    final p1 = ip1.split('.');
    final p2 = ip2.split('.');
    if (p1.length == 4 && p2.length == 4) {
      return p1[0] == p2[0] && p1[1] == p2[1] && p1[2] == p2[2];
    }
    return false;
  }

  Future<void> _detectNetworkInfo() async {
    if (Platform.environment['FLUTTER_TEST'] == 'true') return;
    try {
      // 1. Detect PC Local IPv4
      if (_pcLocalIp.isEmpty) {
        final interfaces = await NetworkInterface.list(type: InternetAddressType.IPv4);
        for (var iface in interfaces) {
          for (var addr in iface.addresses) {
            if (!addr.isLoopback && !addr.address.startsWith('169.254.')) {
              _pcLocalIp = addr.address;
              break;
            }
          }
          if (_pcLocalIp.isNotEmpty) break;
        }
      }

      // 2. Detect Phone IP and SSID if device is connected
      if (_selectedDeviceSerial.isNotEmpty) {
        final wifiRes = await Process.run(adbExePath, _withSerial(['shell', 'dumpsys', 'wifi']));
        final wifiOut = wifiRes.stdout.toString();

        final ssidMatch = RegExp(r'mWifiInfo SSID:\s*"([^"]+)"').firstMatch(wifiOut);
        final ipMatch = RegExp(r'IP:\s*/([\d\.]+)').firstMatch(wifiOut);

        String foundSsid = ssidMatch?.group(1) ?? '';
        String foundIp = ipMatch?.group(1) ?? '';

        if (foundIp.isEmpty) {
          final ipRes = await Process.run(adbExePath, _withSerial(['shell', 'ip', 'route']));
          final match = RegExp(r'src\s+([\d\.]+)').firstMatch(ipRes.stdout.toString());
          foundIp = match?.group(1) ?? '';
        }

        if (foundIp.isEmpty) {
          final ipRes2 = await Process.run(adbExePath, _withSerial(['shell', 'ip', '-f', 'inet', 'addr', 'show', 'wlan0']));
          final match2 = RegExp(r'inet\s+([\d\.]+)/').firstMatch(ipRes2.stdout.toString());
          foundIp = match2?.group(1) ?? '';
        }

        if (mounted) {
          _updateState(() {
            if (foundIp.isNotEmpty) {
              _deviceIp = foundIp;
              if (_manualIpController.text.isEmpty) {
                _manualIpController.text = foundIp;
              }
              if (_pairingHostController.text.isEmpty) {
                _pairingHostController.text = foundIp;
              }
            }
            if (foundSsid.isNotEmpty) _deviceSsid = foundSsid;
          });
        }
      }
    } catch (_) {}
  }

  // Jalur 1: Otomatis via USB Helper -> Wi-Fi
  void _connectWifiWireless() async {
    _updateState(() {
      _isConnectingWifi = true;
      _setWifiStatus('Detecting IP & enabling port 5555...', 'Mendeteksi IP & mengaktifkan port 5555...');
    });
    try {
      await _detectNetworkInfo();

      if (_deviceIp.isEmpty) {
        _updateState(() {
          _setWifiStatus('Failed to detect phone Wi-Fi IP. Ensure Wi-Fi on phone is turned on.', 'Gagal mendeteksi IP Wi-Fi HP. Pastikan Wi-Fi di HP sudah menyala.');
        });
        _showToast(tr('Failed: Phone IP not detected.', 'Gagal: IP HP tidak terdeteksi.'));
        return;
      }

      final isDiff = _pcLocalIp.isNotEmpty && !_isSameSubnet(_pcLocalIp, _deviceIp);
      if (isDiff) {
        _setWifiStatus('Warning: Different subnet (PC: $_pcLocalIp vs Phone: $_deviceIp). Attempting to connect...', 'Peringatan: Beda subnet (PC: $_pcLocalIp vs HP: $_deviceIp). Mencoba hubungkan...');
      }

      await Process.run(adbExePath, _withSerial(['tcpip', '5555']));
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        _updateState(() => _setWifiStatus('Connecting to $_deviceIp:5555...', 'Menyambungkan ke $_deviceIp:5555...'));
      }

      final connRes = await Process.run(adbExePath, ['connect', '$_deviceIp:5555'])
          .timeout(const Duration(seconds: 4), onTimeout: () {
        return ProcessResult(0, 1, '', 'Timeout koneksi (Beda subnet / port diblokir router)');
      });

      final fullOut = '${connRes.stdout} ${connRes.stderr}'.trim();
      if (fullOut.contains('connected to') || fullOut.contains('already connected')) {
        _isWifiConnected = true;
        _setWifiStatus('Successfully connected to $_deviceIp:5555! USB cable can now be disconnected.', 'Berhasil tersambung ke $_deviceIp:5555! Kabel USB sekarang bisa dicabut.');
        _showToast(tr('Wi-Fi mode active. USB cable can be disconnected.', 'Mode Wi-Fi aktif. Kabel USB bisa dicabut.'));
      } else {
        if (isDiff) {
          _setWifiStatus(
            'Failed to connect: Different Network Subnet!\nPC: $_pcLocalIp (Ethernet) vs Phone: $_deviceIp ($_deviceSsid).\nSolution: Connect Phone to the same Wi-Fi as PC (192.168.100.x).',
            'Gagal terhubung: Beda Subnet Jaringan!\nPC: $_pcLocalIp (Ethernet) vs HP: $_deviceIp ($_deviceSsid).\nSolusi: Sambungkan HP ke Wi-Fi yang sama dengan PC (192.168.100.x).',
          );
        } else {
          _setWifiStatus('Connection failed: $fullOut', 'Gagal connect: $fullOut');
        }
        _showToast(tr('Failed to connect Wi-Fi.', 'Gagal menyambung Wi-Fi.'));
      }
    } catch (e) {
      _setWifiStatus('Error: $e', 'Error: $e');
    } finally {
      if (mounted) {
        _updateState(() => _isConnectingWifi = false);
        _checkAdbConnection();
      }
    }
  }

  // Jalur 2: Input Manual IP & Port
  void _connectManualWifi() async {
    final ip = _manualIpController.text.trim();
    final port = _manualPortController.text.trim().isEmpty ? '5555' : _manualPortController.text.trim();

    if (ip.isEmpty) {
      _showToast(tr('Enter phone IP address.', 'Masukkan alamat IP HP.'));
      return;
    }

    _updateState(() {
      _isConnectingWifi = true;
      _setWifiStatus('Connecting to $ip:$port...', 'Menghubungkan ke $ip:$port...');
    });

    try {
      final connRes = await Process.run(adbExePath, ['connect', '$ip:$port'])
          .timeout(const Duration(seconds: 4), onTimeout: () {
        return ProcessResult(0, 1, '', 'Timeout menghubungi $ip:$port');
      });

      final out = '${connRes.stdout} ${connRes.stderr}'.trim();
      if (out.contains('connected to') || out.contains('already connected')) {
        _deviceIp = ip;
        _isWifiConnected = true;
        _setWifiStatus('Successfully connected to $ip:$port!', 'Berhasil terhubung ke $ip:$port!');
        _showToast(tr('Connected to $ip:$port', 'Tersambung ke $ip:$port'));
      } else {
        _setWifiStatus('Failed: $out', 'Gagal: $out');
        _showToast(tr('Failed to reach $ip:$port', 'Gagal menghubungi $ip:$port'));
      }
    } catch (e) {
      _setWifiStatus('Error: $e', 'Error: $e');
    } finally {
      if (mounted) {
        _updateState(() => _isConnectingWifi = false);
        _checkAdbConnection();
      }
    }
  }

  // Jalur 3: Android 11+ Wireless Debugging Pairing
  void _pairAndConnectWireless() async {
    final hostPort = _pairingHostController.text.trim();
    final code = _pairingCodeController.text.trim();
    final connectPort = _pairingConnectPortController.text.trim();

    if (hostPort.isEmpty || code.isEmpty) {
      _showToast(tr('Fill in Pairing Host:Port and 6-Digit Code', 'Isi Host:Port Pairing dan Kode 6-Digit'));
      return;
    }

    _updateState(() {
      _isConnectingWifi = true;
      _setWifiStatus('Pairing device ($hostPort)...', 'Memasangkan perangkat ($hostPort)...');
    });

    try {
      final pairRes = await Process.run(adbExePath, ['pair', hostPort, code])
          .timeout(const Duration(seconds: 6), onTimeout: () {
        return ProcessResult(0, 1, '', 'Pairing timeout. Pastikan layar dialog di HP tetap menyala.');
      });

      final pairOut = '${pairRes.stdout} ${pairRes.stderr}'.trim();
      if (pairOut.toLowerCase().contains('successfully paired') || pairOut.contains('paired to')) {
        _setWifiStatus('Pairing successful! Connecting...', 'Pairing sukses! Menyambungkan...');
        if (mounted) _updateState(() {});

        final hostIp = hostPort.contains(':') ? hostPort.split(':').first : hostPort;
        final targetConnect = connectPort.isNotEmpty ? '$hostIp:$connectPort' : hostPort;

        final connRes = await Process.run(adbExePath, ['connect', targetConnect])
            .timeout(const Duration(seconds: 4), onTimeout: () {
          return ProcessResult(0, 1, '', 'Timeout connect ke $targetConnect');
        });

        final connOut = '${connRes.stdout} ${connRes.stderr}'.trim();
        if (connOut.contains('connected to') || connOut.contains('already connected')) {
          _deviceIp = hostIp;
          _isWifiConnected = true;
          _setWifiStatus('Successfully paired & connected to $targetConnect!', 'Berhasil terpasang & terhubung ke $targetConnect!');
          _showToast(tr('Wireless Debugging active!', 'Wireless Debugging aktif!'));
        } else {
          _setWifiStatus(
            'Pairing successful! But connection to $targetConnect failed ($connOut). Enter port shown on main Wireless Debugging screen.',
            'Pairing sukses! Tapi connect ke $targetConnect gagal ($connOut). Masukkan port yang ada di layar utama Wireless Debugging.',
          );
        }
      } else {
        _setWifiStatus('Pairing failed: $pairOut. Make sure code matches and devices are on same Wi-Fi.', 'Gagal pairing: $pairOut. Pastikan kode cocok dan berada dalam 1 Wi-Fi.');
        _showToast(tr('Pairing failed', 'Pairing gagal'));
      }
    } catch (e) {
      _setWifiStatus('Pairing error: $e', 'Error pairing: $e');
    } finally {
      if (mounted) {
        _updateState(() => _isConnectingWifi = false);
        _checkAdbConnection();
      }
    }
  }

  // Jalur 0: Pairing Nirkabel Otomatis via Kode QR
  void _generateQrPairingData() {
    final random = DateTime.now().millisecondsSinceEpoch;
    final randChars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    final nameSuffix = List.generate(6, (i) => randChars[(random + i * 7) % randChars.length]).join();
    final pwd = (100000 + (DateTime.now().microsecondsSinceEpoch % 900000)).toString();

    _qrPairingName = 'ADB_WIFI_$nameSuffix';
    _qrPairingPassword = pwd;
    _qrPairingPayload = 'WIFI:T:ADB;S:$_qrPairingName;P:$_qrPairingPassword;;';
    _setQrPairingStatus('Waiting for phone camera scan...', 'Menunggu pemindaian kamera HP...');
  }

  void _stopQrPairingListener() {
    _qrMdnsPollTimer?.cancel();
    _isQrPairingActive = false;
  }

  void _startQrPairingListener() {
    _stopQrPairingListener();
    if (_qrPairingPayload.isEmpty) {
      _generateQrPairingData();
    }
    _isQrPairingActive = true;
    _setQrPairingStatus('Point phone camera at the QR code above...', 'Arahkan kamera HP ke Kode QR di atas...');
    if (mounted) _updateState(() {});

    _qrMdnsPollTimer = Timer.periodic(const Duration(milliseconds: 1500), (timer) async {
      if (!mounted || !_isQrPairingActive || Platform.environment['FLUTTER_TEST'] == 'true') {
        timer.cancel();
        return;
      }

      try {
        final mdnsRes = await Process.run(adbExePath, ['mdns', 'services']).timeout(const Duration(seconds: 3));
        final out = mdnsRes.stdout.toString();

        final lines = out.split('\n');
        String? pairingHostPort;
        String? connectHostPort;

        for (var line in lines) {
          final trimmed = line.trim();
          if (trimmed.contains('_adb-tls-pairing._tcp')) {
            for (var p in trimmed.split(RegExp(r'\s+'))) {
              if (p.contains(':') && !p.contains('_adb')) {
                pairingHostPort = p;
                break;
              }
            }
          }
          if (trimmed.contains('_adb-tls-connect._tcp')) {
            for (var p in trimmed.split(RegExp(r'\s+'))) {
              if (p.contains(':') && !p.contains('_adb')) {
                connectHostPort = p;
                break;
              }
            }
          }
        }

        if (pairingHostPort != null && pairingHostPort.isNotEmpty) {
          if (mounted) {
            _updateState(() {
              _setQrPairingStatus('Phone detected ($pairingHostPort)! Pairing...', 'HP terdeteksi ($pairingHostPort)! Memasangkan...');
            });
          }

          final pairRes = await Process.run(adbExePath, ['pair', pairingHostPort, _qrPairingPassword])
              .timeout(const Duration(seconds: 5));
          final pairOut = pairRes.stdout.toString();

          if (pairOut.contains('Successfully paired') || pairRes.exitCode == 0) {
            if (mounted) {
              _updateState(() {
                _setQrPairingStatus('Successfully paired! Connecting to phone...', 'Berhasil dipasangkan! Menghubungkan ke HP...');
              });
            }

            await Future.delayed(const Duration(milliseconds: 700));

            final ip = pairingHostPort.split(':').first;
            String targetToConnect = connectHostPort ?? '$ip:5555';

            try {
              final mdnsRes2 = await Process.run(adbExePath, ['mdns', 'services']);
              for (var line in mdnsRes2.stdout.toString().split('\n')) {
                if (line.contains('_adb-tls-connect._tcp') && line.contains(ip)) {
                  for (var p in line.trim().split(RegExp(r'\s+'))) {
                    if (p.contains(':') && !p.contains('_adb')) {
                      targetToConnect = p;
                      break;
                    }
                  }
                }
              }
            } catch (_) {}

            final connRes = await Process.run(adbExePath, ['connect', targetToConnect]);
            final connOut = connRes.stdout.toString();

            timer.cancel();
            _isQrPairingActive = false;

            if (connOut.contains('connected') || connRes.exitCode == 0) {
              _showToast(tr('Phone Successfully Connected via QR Code!', 'HP Berhasil Terhubung via Kode QR!'));
              if (mounted) {
                _updateState(() {
                  _setQrPairingStatus('Successfully connected to $targetToConnect 🎉', 'Sukses terhubung ke $targetToConnect 🎉');
                  _setWifiStatus('Connected via QR to $targetToConnect', 'Terhubung via QR ke $targetToConnect');
                  _isWifiConnected = true;
                });
                _checkAdbConnection();
              }
            } else {
              if (mounted) {
                _updateState(() {
                  _setQrPairingStatus('Paired! Connect to $targetToConnect', 'Dipasangkan! Sambungkan ke $targetToConnect');
                });
                _checkAdbConnection();
              }
            }
          }
        } else if (connectHostPort != null && connectHostPort.isNotEmpty && !_isWifiConnected) {
          final connRes = await Process.run(adbExePath, ['connect', connectHostPort]);
          if (connRes.stdout.toString().contains('connected')) {
            timer.cancel();
            _isQrPairingActive = false;
            _showToast(tr('Phone Connected Wirelessly!', 'HP Terhubung via Nirkabel!'));
            if (mounted) {
              _updateState(() {
                _setQrPairingStatus('Successfully connected to $connectHostPort 🎉', 'Sukses terhubung ke $connectHostPort 🎉');
                _isWifiConnected = true;
              });
              _checkAdbConnection();
            }
          }
        }
      } catch (_) {}
    });
  }

  // Jalur 4: Pindai Jaringan (mDNS & Subnet Scanner)
  void _scanWifiNetwork() async {
    _updateState(() {
      _isScanningWifi = true;
      _discoveredDevices.clear();
      _setWifiStatus('Scanning devices on network (mDNS & Port 5555)...', 'Memindai perangkat di jaringan (mDNS & Port 5555)...');
    });

    try {
      await _detectNetworkInfo();

      // A. mDNS discovery
      final mdnsRes = await Process.run(adbExePath, ['mdns', 'services'])
          .timeout(const Duration(seconds: 3), onTimeout: () => ProcessResult(0, 0, '', ''));
      final mdnsLines = mdnsRes.stdout.toString().split('\n');
      for (var line in mdnsLines) {
        final trimmed = line.trim();
        if (trimmed.isEmpty || trimmed.startsWith('List of')) continue;
        final ipMatch = RegExp(r'([\d\.]+:\d+)').firstMatch(trimmed);
        if (ipMatch != null) {
          final addr = ipMatch.group(1)!;
          if (!_discoveredDevices.any((d) => d['address'] == addr)) {
            _discoveredDevices.add({
              'address': addr,
              'name': trimmed.split(RegExp(r'\s+')).first,
              'type': 'mDNS (Wireless Debug)',
            });
          }
        }
      }

      // B. Subnet port scan on port 5555
      final subnetsToScan = <String>{};
      if (_pcLocalIp.isNotEmpty && _pcLocalIp.contains('.')) {
        final p = _pcLocalIp.split('.');
        subnetsToScan.add('${p[0]}.${p[1]}.${p[2]}.');
      }
      if (_deviceIp.isNotEmpty && _deviceIp.contains('.')) {
        final p = _deviceIp.split('.');
        subnetsToScan.add('${p[0]}.${p[1]}.${p[2]}.');
      }

      for (var baseSubnet in subnetsToScan) {
        final allIps = List.generate(254, (i) => '$baseSubnet${i + 1}');
        for (int i = 0; i < allIps.length; i += 40) {
          final chunk = allIps.sublist(i, (i + 40 > allIps.length) ? allIps.length : i + 40);
          await Future.wait(chunk.map((ip) async {
            try {
              final s = await Socket.connect(ip, 5555, timeout: const Duration(milliseconds: 120));
              s.destroy();
              final addr = '$ip:5555';
              if (!_discoveredDevices.any((d) => d['address'] == addr)) {
                _discoveredDevices.add({
                  'address': addr,
                  'name': tr('Device Port 5555', 'Perangkat Port 5555'),
                  'type': 'ADB TCP/IP',
                });
              }
            } catch (_) {}
          }));
        }
      }

      if (_discoveredDevices.isNotEmpty) {
        _setWifiStatus('Found ${_discoveredDevices.length} targets on network!', 'Ditemukan ${_discoveredDevices.length} target di jaringan!');
        _showToast(tr('Found ${_discoveredDevices.length} Wi-Fi devices', 'Ditemukan ${_discoveredDevices.length} perangkat Wi-Fi'));
      } else {
        _setWifiStatus('No devices found. Ensure Port 5555 or Wireless Debugging is active on phone.', 'Tidak ada perangkat ditemukan. Pastikan Port 5555 atau Wireless Debugging aktif di HP.');
        _showToast(tr('Scan finished: 0 devices', 'Pemindaian selesai: 0 perangkat'));
      }
    } catch (e) {
      _setWifiStatus('Scan error: $e', 'Error pemindaian: $e');
    } finally {
      if (mounted) _updateState(() => _isScanningWifi = false);
    }
  }

  void _disconnectWifi([String? specificTarget]) async {
    final target = specificTarget ?? (_deviceIp.isNotEmpty ? '$_deviceIp:5555' : '');
    if (target.isNotEmpty) {
      await Process.run(adbExePath, ['disconnect', target]);
    } else {
      await Process.run(adbExePath, ['disconnect']);
    }
    if (mounted) {
      _updateState(() {
        _isWifiConnected = false;
        _setWifiStatus('Wi-Fi connection disconnected.', 'Koneksi Wi-Fi diputuskan.');
      });
      _showToast(tr('Wi-Fi disconnected.', 'Wi-Fi diputuskan.'));
      _checkAdbConnection();
    }
  }


}
