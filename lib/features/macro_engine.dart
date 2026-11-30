part of '../main.dart';

extension _MacroEngineExt on _DashboardPanelState {
  Future<void> _updateDeviceResolution() async {
    if (Platform.environment['FLUTTER_TEST'] == 'true') return;
    try {
      final res = await Process.run(adbExePath, _withSerial(['shell', 'wm', 'size']));
      final out = res.stdout.toString();
      final overrideMatch = RegExp(r'Override size:\s*(\d+)x(\d+)').firstMatch(out);
      final physicalMatch = RegExp(r'Physical size:\s*(\d+)x(\d+)').firstMatch(out);
      final match = overrideMatch ?? physicalMatch;
      if (match != null) {
        final w = int.tryParse(match.group(1) ?? '');
        final h = int.tryParse(match.group(2) ?? '');
        if (w != null && h != null && w > 0 && h > 0) {
          if (_selectedDeviceSerial.isNotEmpty) {
            _deviceResolutions[_selectedDeviceSerial] = Size(w.toDouble(), h.toDouble());
          }
          if (mounted) {
            _updateState(() {
              _deviceScreenWidth = w;
              _deviceScreenHeight = h;
            });
          }
        }
      }
    } catch (_) {}
  }

  Map<String, dynamic>? _mapScreenToPhone(int screenX, int screenY, int scrcpyHwnd, {bool clampToBounds = false}) {
    if (scrcpyHwnd == 0 || IsWindow(scrcpyHwnd) == 0) return null;

    final clientRect = calloc<RECT>();
    final clientPt = calloc<POINT>();

    try {
      if (GetClientRect(scrcpyHwnd, clientRect) == 0) return null;

      clientPt.ref.x = 0;
      clientPt.ref.y = 0;
      if (ClientToScreen(scrcpyHwnd, clientPt) == 0) return null;

      final clientScreenLeft = clientPt.ref.x;
      final clientScreenTop = clientPt.ref.y;
      final clientW = clientRect.ref.right - clientRect.ref.left;
      final clientH = clientRect.ref.bottom - clientRect.ref.top;

      if (clientW <= 40 || clientH <= 40) return null;

      // Deteksi orientasi otomatis berdasarkan rasio aspek Scrcpy
      int activeDevW = _deviceScreenWidth;
      int activeDevH = _deviceScreenHeight;
      if (clientW > clientH && _deviceScreenWidth < _deviceScreenHeight) {
        // Scrcpy mendatar (landscape), resolusi fisik dasar tegak
        activeDevW = _deviceScreenHeight;
        activeDevH = _deviceScreenWidth;
      } else if (clientW <= clientH && _deviceScreenWidth > _deviceScreenHeight) {
        // Scrcpy tegak (portrait), resolusi fisik dasar mendatar
        activeDevW = _deviceScreenHeight;
        activeDevH = _deviceScreenWidth;
      }

      final devAspect = activeDevW / activeDevH;
      final clientAspect = clientW / clientH;

      double videoW = clientW.toDouble();
      double videoH = clientH.toDouble();
      double videoOffsetX = 0.0;
      double videoOffsetY = 0.0;

      if (clientAspect > devAspect) {
        // Pillarbox: bar hitam di sisi kiri dan kanan
        videoH = clientH.toDouble();
        videoW = videoH * devAspect;
        videoOffsetX = (clientW - videoW) / 2.0;
        videoOffsetY = 0.0;
      } else if (clientAspect < devAspect) {
        // Letterbox: bar hitam di sisi atas dan bawah
        videoW = clientW.toDouble();
        videoH = videoW / devAspect;
        videoOffsetX = 0.0;
        videoOffsetY = (clientH - videoH) / 2.0;
      }

      final videoLeft = clientScreenLeft + videoOffsetX;
      final videoTop = clientScreenTop + videoOffsetY;
      final videoRight = videoLeft + videoW;
      final videoBottom = videoTop + videoH;

      if (!clampToBounds) {
        if (screenX < videoLeft || screenX > videoRight || screenY < videoTop || screenY > videoBottom) {
          return null;
        }
      }

      final normX = ((screenX - videoLeft) / videoW).clamp(0.0, 1.0);
      final normY = ((screenY - videoTop) / videoH).clamp(0.0, 1.0);

      final phoneX = (normX * activeDevW).round().clamp(0, activeDevW);
      final phoneY = (normY * activeDevH).round().clamp(0, activeDevH);

      return {
        'x': phoneX,
        'y': phoneY,
        'activeDevW': activeDevW,
        'activeDevH': activeDevH,
      };
    } finally {
      free(clientRect);
      free(clientPt);
    }
  }

  Future<void> _executeStepForSerial({
    required String serial,
    required MacroStep step,
    required int screenWidth,
    required int screenHeight,
  }) async {
    if (Platform.environment['FLUTTER_TEST'] == 'true') return;
    final prefix = serial.isNotEmpty ? ['-s', serial] : <String>[];

    try {
      if (step.action == 'tap') {
        await Process.run(adbExePath, [...prefix, 'shell', 'input', 'tap', step.x.toString(), step.y.toString()]);
      } else if (step.action == 'double_tap') {
        await Process.run(adbExePath, [...prefix, 'shell', 'input', 'tap', step.x.toString(), step.y.toString()]);
        await Future.delayed(const Duration(milliseconds: 90));
        await Process.run(adbExePath, [...prefix, 'shell', 'input', 'tap', step.x.toString(), step.y.toString()]);
      } else if (step.action == 'long_press') {
        await Process.run(adbExePath, [...prefix, 'shell', 'input', 'swipe', step.x.toString(), step.y.toString(), step.x.toString(), step.y.toString(), step.durationMs.toString()]);
      } else if (step.action == 'rapid_tap') {
        final count = step.repeatCount.clamp(2, 50);
        for (int r = 0; r < count; r++) {
          await Process.run(adbExePath, [...prefix, 'shell', 'input', 'tap', step.x.toString(), step.y.toString()]);
          await Future.delayed(const Duration(milliseconds: 80));
        }
      } else if (step.action == 'swipe') {
        await Process.run(adbExePath, [...prefix, 'shell', 'input', 'swipe', step.x.toString(), step.y.toString(), step.endX.toString(), step.endY.toString(), step.durationMs.toString()]);
      } else if (step.action == 'swipe_up') {
        final midX = (screenWidth / 2).round();
        final startY = (screenHeight * 0.65).round();
        final endY = (screenHeight * 0.25).round();
        await Process.run(adbExePath, [...prefix, 'shell', 'input', 'swipe', midX.toString(), startY.toString(), midX.toString(), endY.toString(), '260']);
      } else if (step.action == 'swipe_down') {
        final midX = (screenWidth / 2).round();
        final startY = (screenHeight * 0.25).round();
        final endY = (screenHeight * 0.65).round();
        await Process.run(adbExePath, [...prefix, 'shell', 'input', 'swipe', midX.toString(), startY.toString(), midX.toString(), endY.toString(), '260']);
      } else if (step.action == 'swipe_left') {
        final startX = (screenWidth * 0.85).round();
        final endX = (screenWidth * 0.15).round();
        final midY = (screenHeight / 2).round();
        await Process.run(adbExePath, [...prefix, 'shell', 'input', 'swipe', startX.toString(), midY.toString(), endX.toString(), midY.toString(), '240']);
      } else if (step.action == 'swipe_right') {
        final startX = (screenWidth * 0.15).round();
        final endX = (screenWidth * 0.85).round();
        final midY = (screenHeight / 2).round();
        await Process.run(adbExePath, [...prefix, 'shell', 'input', 'swipe', startX.toString(), midY.toString(), endX.toString(), midY.toString(), '240']);
      } else if (step.action == 'edge_back') {
        final midY = (screenHeight / 2).round();
        final endX = (screenWidth * 0.4).round();
        await Process.run(adbExePath, [...prefix, 'shell', 'input', 'swipe', '15', midY.toString(), endX.toString(), midY.toString(), '180']);
      } else if (step.action == 'key_back') {
        await Process.run(adbExePath, [...prefix, 'shell', 'input', 'keyevent', '4']);
      } else if (step.action == 'key_home') {
        await Process.run(adbExePath, [...prefix, 'shell', 'input', 'keyevent', '3']);
      } else if (step.action == 'key_recent') {
        await Process.run(adbExePath, [...prefix, 'shell', 'input', 'keyevent', '187']);
      } else if (step.action == 'key_notif') {
        await Process.run(adbExePath, [...prefix, 'shell', 'cmd', 'statusbar', 'expand-notifications']);
      }
    } catch (_) {}
  }

  Future<void> _playMacro() async {
    if (_macroSteps.isEmpty) {
      _showToast(tr("Add or record macro actions first.", "Tambahkan atau rekam aksi makro terlebih dahulu."));
      return;
    }
    if (_isMacroRunning) return;
    if (_isMacroRecording) _stopMacroRecording();

    _updateState(() {
      _isMacroRunning = true;
      _macroCurrentLoop = 1;
      _macroCurrentStep = 0;
    });

    _showToast(tr("MacroDock started (Loop: ${_macroLoopCount == -1 ? 'Loop Forever' : '$_macroLoopCount times'})...", "MacroDock dimulai (Loop: ${_macroLoopCount == -1 ? 'Loop Terus' : '$_macroLoopCount kali'})..."));

    int loop = 0;
    while (_isMacroRunning && (_macroLoopCount == -1 || loop < _macroLoopCount)) {
      loop++;
      if (mounted) _updateState(() => _macroCurrentLoop = loop);

      for (int i = 0; i < _macroSteps.length; i++) {
        if (!_isMacroRunning) break;
        if (mounted) _updateState(() => _macroCurrentStep = i);

        final step = _macroSteps[i];
        await _executeStepForSerial(
          serial: _selectedDeviceSerial,
          step: step,
          screenWidth: _deviceScreenWidth,
          screenHeight: _deviceScreenHeight,
        );

        final waitDuration = (step.delayMs / _macroSpeed).round();
        if (Platform.environment['FLUTTER_TEST'] != 'true') {
          await Future.delayed(Duration(milliseconds: waitDuration.clamp(40, 10000)));
        }
      }
    }

    if (mounted) {
      _updateState(() {
        _isMacroRunning = false;
        _macroCurrentStep = -1;
      });
      _showToast(tr("Macro execution finished.", "Makro selesai dijalankan."));
    }
  }

  void _stopMacro() {
    _updateState(() {
      _isMacroRunning = false;
      _macroCurrentStep = -1;
    });
    _showToast(tr("Macro stopped.", "Makro dihentikan."));
  }

  Future<void> _startMultiRunner(String serial) async {
    final runner = _multiDeviceRunners.putIfAbsent(serial, () => DeviceRunnerStatus(serial: serial));
    if (runner.assignedMacro == null || runner.isRunning) return;

    _updateState(() {
      runner.isRunning = true;
      runner.shouldStop = false;
      runner.currentLoop = 1;
      runner.currentStep = 0;
    });

    _showToast(tr("Playing macro '${runner.assignedMacroName}' on $serial...", "Memutar makro '${runner.assignedMacroName}' di $serial..."));

    final macro = runner.assignedMacro!;
    final steps = macro.steps;
    final loopCount = runner.loopCount;
    final speed = runner.speed;
    final screenW = macro.screenWidth;
    final screenH = macro.screenHeight;

    int loop = 0;
    while (runner.isRunning && !runner.shouldStop && (loopCount == -1 || loop < loopCount)) {
      loop++;
      if (mounted) _updateState(() => runner.currentLoop = loop);

      for (int i = 0; i < steps.length; i++) {
        if (!runner.isRunning || runner.shouldStop) break;
        if (mounted) _updateState(() => runner.currentStep = i);

        final step = steps[i];
        await _executeStepForSerial(
          serial: serial,
          step: step,
          screenWidth: screenW,
          screenHeight: screenH,
        );

        final waitDuration = (step.delayMs / speed).round();
        if (Platform.environment['FLUTTER_TEST'] != 'true') {
          await Future.delayed(Duration(milliseconds: waitDuration.clamp(40, 10000)));
        }
      }
    }

    if (mounted) {
      _updateState(() {
        runner.isRunning = false;
        runner.shouldStop = false;
      });
      _showToast(tr("Macro on $serial completed.", "Makro di $serial selesai."));
    }
  }

  void _stopMultiRunner(String serial) {
    final runner = _multiDeviceRunners[serial];
    if (runner != null) {
      _updateState(() {
        runner.shouldStop = true;
        runner.isRunning = false;
      });
      _showToast(tr("Macro on $serial stopped.", "Makro di $serial dihentikan."));
    }
  }

  void _startAllMultiRunners() {
    int started = 0;
    for (final dev in _connectedDevices) {
      final runner = _multiDeviceRunners[dev];
      if (runner != null && runner.assignedMacro != null && !runner.isRunning) {
        _startMultiRunner(dev);
        started++;
      }
    }
    if (started == 0) {
      _showToast(tr("Assign a macro to devices first.", "Pilih makro untuk perangkat terlebih dahulu."));
    } else {
      _showToast(tr("Starting $started macros simultaneously...", "Memulai $started makro secara bersamaan..."));
    }
  }

  void _stopAllMultiRunners() {
    for (final runner in _multiDeviceRunners.values) {
      runner.shouldStop = true;
      runner.isRunning = false;
    }
    _updateState(() {});
    _showToast(tr("All multi-device macros stopped.", "Semua makro multi-device dihentikan."));
  }

  void _startMacroRecording() async {
    if (_isMacroRecording) return;
    if (_isMacroRunning) _stopMacro();

    await _updateDeviceResolution();

    _updateState(() {
      _isMacroRecording = true;
      _wasMouseDown = false;
      _isDownInsideScrcpy = false;
      _mouseDownTime = null;
      _lastActionUpTime = null;
    });

    _showToast(tr("Recording active! Resolution: ${_deviceScreenWidth}x$_deviceScreenHeight", "Perekaman aktif! Resolusi: ${_deviceScreenWidth}x$_deviceScreenHeight"));

    if (Platform.environment['FLUTTER_TEST'] == 'true') return;

    final pt = calloc<POINT>();
    _recordTimer?.cancel();
    _recordTimer = Timer.periodic(const Duration(milliseconds: 15), (timer) {
      if (!_isMacroRecording) {
        timer.cancel();
        free(pt);
        return;
      }

      try {
        final isDown = (GetAsyncKeyState(0x01) & 0x8000) != 0; // VK_LBUTTON
        GetCursorPos(pt);
        final curX = pt.ref.x;
        final curY = pt.ref.y;
        final scrcpyHwnd = _getScrcpyHwnd();

        if (isDown && !_wasMouseDown) {
          _wasMouseDown = true;
          _mouseDownTime = DateTime.now();
          _mouseDownX = curX;
          _mouseDownY = curY;

          // Cek apakah klik awal ini berada di dalam jendela cermin Scrcpy
          final mappedDown = _mapScreenToPhone(curX, curY, scrcpyHwnd);
          if (mappedDown != null) {
            _isDownInsideScrcpy = true;

            // Perbarui jeda waktu (delayMs) langkah sebelumnya secara presisi
            if (_macroSteps.isNotEmpty && _lastActionUpTime != null) {
              final idlePause = _mouseDownTime!.difference(_lastActionUpTime!).inMilliseconds.clamp(60, 8000);
              final prev = _macroSteps.last;
              _macroSteps[_macroSteps.length - 1] = prev.copyWith(delayMs: idlePause);
              if (mounted) _updateState(() {});
            }
          } else {
            _isDownInsideScrcpy = false;
          }
        } else if (!isDown && _wasMouseDown) {
          _wasMouseDown = false;
          final upTime = DateTime.now();
          final downTime = _mouseDownTime ?? upTime;
          final pressDuration = upTime.difference(downTime).inMilliseconds;

          if (_isDownInsideScrcpy) {
            _isDownInsideScrcpy = false;
            _lastActionUpTime = upTime;

            final mappedDown = _mapScreenToPhone(_mouseDownX, _mouseDownY, scrcpyHwnd, clampToBounds: true);
            final mappedUp = _mapScreenToPhone(curX, curY, scrcpyHwnd, clampToBounds: true);

            if (mappedDown != null && mappedUp != null) {
              final phoneX = mappedDown['x'] as int;
              final phoneY = mappedDown['y'] as int;
              final phoneEndX = mappedUp['x'] as int;
              final phoneEndY = mappedUp['y'] as int;

              final dx = curX - _mouseDownX;
              final dy = curY - _mouseDownY;
              final distSq = (dx * dx + dy * dy);

              if (distSq < 225) {
                // Sentuhan di tempat (Tap, Double Tap, atau Long Press) - toleransi pergeseran 15 pixel
                if (pressDuration >= 450) {
                  // Tekan & Tahan (Long Press)
                  final dur = pressDuration.clamp(500, 3000);
                  if (mounted) {
                    _updateState(() {
                      _macroSteps.add(MacroStep(
                        action: 'long_press',
                        x: phoneX,
                        y: phoneY,
                        endX: phoneX,
                        endY: phoneY,
                        durationMs: dur,
                        delayMs: 600,
                        description: 'Tahan ($phoneX, $phoneY) ${dur}ms',
                      ));
                    });
                  }
                } else {
                  // Cek apakah klik sebelumnya adalah tap di titik yang sama dalam waktu < 320ms -> Double Tap
                  final lastDelay = _macroSteps.isNotEmpty ? _macroSteps.last.delayMs : 9999;
                  if (_macroSteps.isNotEmpty &&
                      _macroSteps.last.action == 'tap' &&
                      lastDelay < 320 &&
                      (_macroSteps.last.x - phoneX).abs() < 40 &&
                      (_macroSteps.last.y - phoneY).abs() < 40) {
                    final lastTap = _macroSteps.removeLast();
                    if (mounted) {
                      _updateState(() {
                        _macroSteps.add(MacroStep(
                          action: 'double_tap',
                          x: phoneX,
                          y: phoneY,
                          delayMs: lastTap.delayMs,
                          description: 'Double Tap / Like ($phoneX, $phoneY)',
                        ));
                      });
                    }
                  } else {
                    if (mounted) {
                      _updateState(() {
                        _macroSteps.add(MacroStep(
                          action: 'tap',
                          x: phoneX,
                          y: phoneY,
                          delayMs: 600,
                          description: 'Tap ($phoneX, $phoneY)',
                        ));
                      });
                    }
                  }
                }
              } else {
                // Geser / Usap Layar (Swipe / Scroll) dengan koordinat dan durasi nyata
                final dur = pressDuration.clamp(140, 600);
                String swipeLabel = 'Geser';
                if (dy.abs() > dx.abs()) {
                  swipeLabel = dy < 0 ? 'Scroll Naik' : 'Scroll Turun';
                } else {
                  swipeLabel = dx < 0 ? 'Geser Kiri' : 'Geser Kanan';
                }

                if (mounted) {
                  _updateState(() {
                    _macroSteps.add(MacroStep(
                      action: 'swipe',
                      x: phoneX,
                      y: phoneY,
                      endX: phoneEndX,
                      endY: phoneEndY,
                      durationMs: dur,
                      delayMs: 600,
                      description: '$swipeLabel ($phoneX,$phoneY -> $phoneEndX,$phoneEndY)',
                    ));
                  });
                }
              }
            }
          }
        }
      } catch (_) {}
    });
  }

  void _stopMacroRecording() {
    _recordTimer?.cancel();
    _recordTimer = null;
    if (_macroSteps.isNotEmpty && _lastActionUpTime != null) {
      final finalIdle = DateTime.now().difference(_lastActionUpTime!).inMilliseconds.clamp(200, 3000);
      _macroSteps[_macroSteps.length - 1] = _macroSteps.last.copyWith(delayMs: finalIdle);
    }
    _updateState(() {
      _isMacroRecording = false;
    });
    _showToast(tr("Recording finished! Total ${_macroSteps.length} precise actions recorded.", "Perekaman selesai! Total ${_macroSteps.length} aksi terekam presisi."));
  }


}
