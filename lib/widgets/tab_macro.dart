part of '../main.dart';

extension _TabMacroExt on _DashboardPanelState {
  // TAB 3: MACRODOCK OTOMASI & LIVE RECORDING
  Widget _buildTabMacro() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Mode Selector: Studio (Device Aktif) vs Multi-Runner
        Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(2.5),
          decoration: BoxDecoration(
            color: t.bgModeBox,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: t.borderPrimary),
          ),
          child: Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => _updateState(() => _macroViewMode = 0),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _macroViewMode == 0 ? const Color(0xFF2F81F7) : Colors.transparent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.touch_app_rounded, size: 12, color: _macroViewMode == 0 ? Colors.white : t.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          tr('Active Device', 'Device Aktif'),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: _macroViewMode == 0 ? FontWeight.w600 : FontWeight.w500,
                            color: _macroViewMode == 0 ? Colors.white : t.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 3),
              Expanded(
                child: GestureDetector(
                  onTap: () => _updateState(() => _macroViewMode = 1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _macroViewMode == 1 ? const Color(0xFF2F81F7) : Colors.transparent,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.devices_rounded, size: 12, color: _macroViewMode == 1 ? Colors.white : t.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          'Multi-Runner (${_connectedDevices.length})',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: _macroViewMode == 1 ? FontWeight.w600 : FontWeight.w500,
                            color: _macroViewMode == 1 ? Colors.white : t.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        if (_macroViewMode == 1)
          _buildMultiDeviceRunnerView()
        else ...[
          // 1. Control & Live Status Card
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: t.bgCard,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: _isMacroRecording
                  ? const Color(0xFFF85149)
                  : (_isMacroRunning ? const Color(0xFF3FB950) : t.borderPrimary),
              width: (_isMacroRecording || _isMacroRunning) ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 7.5,
                        height: 7.5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _isMacroRecording
                              ? const Color(0xFFF85149)
                              : (_isMacroRunning ? const Color(0xFF3FB950) : const Color(0xFF8B949E)),
                        ),
                      ),
                      const SizedBox(width: 7),
                      Text(
                        _isMacroRecording
                            ? tr('Recording... (${_macroSteps.length} actions)', 'Merekam... (${_macroSteps.length} aksi)')
                            : (_isMacroRunning
                                ? tr('Playing - Loop $_macroCurrentLoop / ${_macroLoopCount == -1 ? "Infinite" : _macroLoopCount}', 'Memutar - Loop $_macroCurrentLoop / ${_macroLoopCount == -1 ? "Terus" : _macroLoopCount}')
                                : tr('Macro Studio Ready (${_macroSteps.length} Steps)', 'Studio Rekam Makro Siap (${_macroSteps.length} Langkah)')),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: _isMacroRecording
                              ? const Color(0xFFF85149)
                              : (_isMacroRunning ? (t.isDark ? const Color(0xFF3FB950) : const Color(0xFF1A7F37)) : t.textPrimary),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      if (_isMacroRunning) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0x263FB950),
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: const Color(0x663FB950)),
                          ),
                          child: Text(
                            'Step ${_macroCurrentStep + 1}/${_macroSteps.length}',
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w600,
                              color: t.isDark ? const Color(0xFF3FB950) : const Color(0xFF1A7F37),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                      ],
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: t.bgSubCard,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: t.borderSecondary),
                        ),
                        child: Text(
                          '${_deviceScreenWidth}x$_deviceScreenHeight',
                          style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w600, color: t.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Tombol REC & PLAY
              Row(
                children: [
                  // Tombol Rekam (REC)
                  Expanded(
                    child: _isMacroRecording
                        ? ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFDA3633),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                              elevation: 0,
                            ),
                            onPressed: _stopMacroRecording,
                            icon: const Icon(Icons.stop_rounded, size: 16),
                            label: Text(tr('Stop Recording', 'Stop Rekam'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                          )
                        : OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFF85149),
                              side: const BorderSide(color: Color(0x66F85149)),
                              backgroundColor: const Color(0x1AF85149),
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                            ),
                            onPressed: _startMacroRecording,
                            icon: const Icon(Icons.fiber_manual_record_rounded, size: 14),
                            label: Text(tr('Record (REC)', 'Rekam (REC)'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                          ),
                  ),
                  const SizedBox(width: 8),
                  // Tombol Putar (PLAY)
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isMacroRunning ? const Color(0xFFDA3633) : const Color(0xFF238636),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        elevation: 0,
                      ),
                      onPressed: _isMacroRunning ? _stopMacro : _playMacro,
                      icon: Icon(
                        _isMacroRunning ? Icons.stop_circle_outlined : Icons.play_arrow_outlined,
                        size: 16,
                      ),
                      label: Text(
                        _isMacroRunning ? tr('Stop Playback', 'Stop Putar') : tr('Play (PLAY)', 'Putar (PLAY)'),
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),

        // 2. Loop & Speed Configuration
        Row(
          children: [
            Expanded(
              child: _buildSegmentSelector<int>(
                title: tr('LOOP COUNT', 'JUMLAH LOOP'),
                options: const [1, 5, 10, -1],
                selectedValue: _macroLoopCount,
                onSelected: (val) => _updateState(() => _macroLoopCount = val),
                labelBuilder: (val) => val == -1 ? '∞' : '${val}x',
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildSegmentSelector<double>(
                title: tr('SPEED', 'KECEPATAN'),
                options: const [1.0, 1.5, 2.0],
                selectedValue: _macroSpeed,
                onSelected: (val) => _updateState(() => _macroSpeed = val),
                labelBuilder: (val) => '${val}x',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // 3. Urutan Langkah (Action Queue Studio)
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${tr("STEP SEQUENCE", "URUTAN LANGKAH")} (${_macroSteps.length})',
                    style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: t.textSecondary, letterSpacing: 0.6),
                  ),
                  if (_macroSteps.isNotEmpty) ...[
                    const SizedBox(width: 5),
                    Text(
                      '• ${(_macroSteps.fold<int>(0, (acc, s) => acc + s.delayMs) / 1000).toStringAsFixed(1)}s',
                      style: TextStyle(fontSize: 9.0, color: t.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_macroSteps.isNotEmpty) ...[
                  InkWell(
                    onTap: _showSaveMacroDialog,
                    borderRadius: BorderRadius.circular(4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFF238636).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: const Color(0xFF238636).withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.save_rounded, size: 10, color: Color(0xFF3FB950)),
                          const SizedBox(width: 2.5),
                          Text(tr('Save', 'Simpan'), style: const TextStyle(fontSize: 9, color: Color(0xFF3FB950), fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                InkWell(
                  onTap: _showSavedMacrosDialog,
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                    decoration: BoxDecoration(
                      color: t.activeCardBg,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: t.borderPrimary),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.folder_open_rounded, size: 10, color: t.textPrimary),
                        const SizedBox(width: 2.5),
                        Text(tr('Collection', 'Koleksi'), style: TextStyle(fontSize: 9, color: t.textPrimary, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
                if (_macroSteps.isNotEmpty) ...[
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: () {
                      _updateState(() {
                        _macroSteps.clear();
                        _currentLoadedMacroName = null;
                      });
                      _showToast(_isIndonesian ? 'Daftar langkah dikosongkan' : 'Step list cleared');
                    },
                    borderRadius: BorderRadius.circular(4),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 3, vertical: 2),
                      child: Text('Reset', style: TextStyle(fontSize: 9, color: Color(0xFFF85149), fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),

        // Active loaded macro banner
        if (_currentLoadedMacroName != null) ...[
          const SizedBox(height: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
            decoration: BoxDecoration(
              color: const Color(0xFF58A6FF).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: const Color(0xFF58A6FF).withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                const Icon(Icons.bookmark_rounded, size: 12, color: Color(0xFF58A6FF)),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    _currentLoadedMacroName!,
                    style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: Color(0xFF58A6FF)),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                InkWell(
                  onTap: () => _updateState(() => _currentLoadedMacroName = null),
                  borderRadius: BorderRadius.circular(3),
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(Icons.close_rounded, size: 11, color: Color(0xFF58A6FF)),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 6),

        if (_macroSteps.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
            decoration: BoxDecoration(
              color: t.bgCard,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: t.borderPrimary),
            ),
            child: Column(
              children: [
                const Icon(Icons.fiber_manual_record_rounded, size: 26, color: Color(0xFFF85149)),
                const SizedBox(height: 8),
                Text(tr('Macro Recording Studio Ready', 'Studio Rekam Makro Siap'), style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: t.textPrimary)),
                const SizedBox(height: 4),
                Text(
                  tr('Click "Record (REC)" then tap or swipe directly on the mirror window.\nEvery tap, hold, and swipe will be recorded with precision and speed can be adjusted.', 'Klik "Rekam (REC)" lalu sentuh atau geser langsung di jendela cermin HP.\nSetiap ketukan, tahanan, dan usapan akan tercatat presisi otomatis dan dapat diedit kecepatannya.'),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 10, color: t.textSecondary, height: 1.4),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _showSavedMacrosDialog,
                  icon: const Icon(Icons.folder_open_rounded, size: 14),
                  label: Text(tr('Open Saved Macro Collection', 'Buka Koleksi Makro Tersimpan'), style: const TextStyle(fontSize: 11)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: t.textPrimary,
                    side: BorderSide(color: t.borderPrimary),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),
              ],
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: t.bgCard,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: t.borderPrimary),
            ),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _macroSteps.length,
              separatorBuilder: (_, _) => Divider(height: 1, color: t.divider),
              itemBuilder: (context, index) {
                final step = _macroSteps[index];
                final isCurrent = _macroCurrentStep == index;

                IconData stepIcon;
                if (step.action == 'tap') {
                  stepIcon = Icons.touch_app_outlined;
                } else if (step.action == 'double_tap') {
                  stepIcon = Icons.favorite_border_rounded;
                } else if (step.action == 'long_press') {
                  stepIcon = Icons.hourglass_empty_outlined;
                } else if (step.action == 'rapid_tap') {
                  stepIcon = Icons.bolt_outlined;
                } else if (step.action == 'swipe') {
                  stepIcon = Icons.swipe_outlined;
                } else {
                  stepIcon = Icons.timer_outlined;
                }

                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  color: isCurrent ? t.activeCardBg : Colors.transparent,
                  child: Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isCurrent ? const Color(0xFF2F81F7) : t.bgSubCard,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: isCurrent ? (t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA)) : t.borderSecondary),
                        ),
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            color: isCurrent ? Colors.white : t.textSecondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(stepIcon, size: 14, color: isCurrent ? (t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA)) : t.textSecondary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: InkWell(
                          onTap: () => _showEditStepDialog(index),
                          borderRadius: BorderRadius.circular(4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                step.description,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: isCurrent ? (t.isDark ? Colors.white : t.textPrimary) : t.textPrimary,
                                  fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                    decoration: BoxDecoration(
                                      color: t.bgModeBox,
                                      borderRadius: BorderRadius.circular(3),
                                      border: Border.all(color: t.borderPrimary),
                                    ),
                                    child: Text(
                                      '${tr("Delay", "Jeda")}: ${step.delayMs}ms',
                                      style: TextStyle(
                                        fontSize: 8.5,
                                        color: t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  if (step.action == 'swipe' || step.action == 'long_press') ...[
                                    const SizedBox(width: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                      decoration: BoxDecoration(
                                        color: t.bgModeBox,
                                        borderRadius: BorderRadius.circular(3),
                                        border: Border.all(color: t.borderPrimary),
                                      ),
                                      child: Text(
                                        '${tr("Duration", "Durasi")}: ${step.durationMs}ms',
                                        style: TextStyle(
                                          fontSize: 8.5,
                                          color: t.isDark ? const Color(0xFF3FB950) : const Color(0xFF1A7F37),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (index > 0)
                        InkWell(
                          onTap: () {
                            _updateState(() {
                              final item = _macroSteps.removeAt(index);
                              _macroSteps.insert(index - 1, item);
                            });
                          },
                          borderRadius: BorderRadius.circular(3),
                          child: const Padding(
                            padding: EdgeInsets.all(3.0),
                            child: Icon(Icons.arrow_upward_rounded, size: 13, color: Color(0xFF8B949E)),
                          ),
                        ),
                      if (index < _macroSteps.length - 1)
                        InkWell(
                          onTap: () {
                            _updateState(() {
                              final item = _macroSteps.removeAt(index);
                              _macroSteps.insert(index + 1, item);
                            });
                          },
                          borderRadius: BorderRadius.circular(3),
                          child: const Padding(
                            padding: EdgeInsets.all(3.0),
                            child: Icon(Icons.arrow_downward_rounded, size: 13, color: Color(0xFF8B949E)),
                          ),
                        ),
                      InkWell(
                        onTap: () => _showEditStepDialog(index),
                        borderRadius: BorderRadius.circular(3),
                        child: const Padding(
                          padding: EdgeInsets.all(3.0),
                          child: Icon(Icons.edit_outlined, size: 13, color: Color(0xFF58A6FF)),
                        ),
                      ),
                      InkWell(
                        onTap: () {
                          _updateState(() => _macroSteps.removeAt(index));
                        },
                        borderRadius: BorderRadius.circular(3),
                        child: const Padding(
                          padding: EdgeInsets.all(3.0),
                          child: Icon(Icons.close_rounded, size: 13, color: Color(0xFFF85149)),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  void _testSingleStep(MacroStep step) async {
    if (Platform.environment['FLUTTER_TEST'] == 'true') return;
    try {
      if (step.action == 'tap') {
        await Process.run(adbExePath, _withSerial(['shell', 'input', 'tap', step.x.toString(), step.y.toString()]));
      } else if (step.action == 'double_tap') {
        await Process.run(adbExePath, _withSerial(['shell', 'input', 'tap', step.x.toString(), step.y.toString()]));
        await Future.delayed(const Duration(milliseconds: 90));
        await Process.run(adbExePath, _withSerial(['shell', 'input', 'tap', step.x.toString(), step.y.toString()]));
      } else if (step.action == 'long_press') {
        await Process.run(adbExePath, _withSerial(['shell', 'input', 'swipe', step.x.toString(), step.y.toString(), step.x.toString(), step.y.toString(), step.durationMs.toString()]));
      } else if (step.action == 'swipe') {
        await Process.run(adbExePath, _withSerial(['shell', 'input', 'swipe', step.x.toString(), step.y.toString(), step.endX.toString(), step.endY.toString(), step.durationMs.toString()]));
      }
      _showToast(tr('Step test on phone completed.', 'Tes langkah di HP selesai.'));
    } catch (e) {
      _showToast(tr('Step test failed: $e', 'Gagal tes langkah: $e'));
    }
  }

  Widget _buildDialogStepBtn(String label, VoidCallback onTap, [PanelTheme? theme]) {
    final t = theme ?? PanelTheme(appThemeModeNotifier.value);
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 4),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: t.bgModeBox,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: t.borderPrimary),
          ),
          child: Text(
            label,
            style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: t.textPrimary),
          ),
        ),
      ),
    );
  }

  void _showEditStepDialog(int index) {
    if (index < 0 || index >= _macroSteps.length) return;
    final step = _macroSteps[index];

    int editedDelay = step.delayMs;
    int editedDuration = step.durationMs;
    int editedX = step.x;
    int editedY = step.y;
    int editedEndX = step.endX;
    int editedEndY = step.endY;

    final isSwipe = step.action == 'swipe' || step.action.startsWith('swipe_');
    final isLongPress = step.action == 'long_press';

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final t = PanelTheme(appThemeModeNotifier.value);
            return AlertDialog(
              backgroundColor: t.bgCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: t.borderPrimary),
              ),
              titlePadding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
              contentPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2F81F7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '#${index + 1}',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Edit ${step.action.toUpperCase()} (${step.x}, ${step.y})',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: t.textPrimary),
                    ),
                  ),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 6),
                    // 1. JEDA WAKTU (DELAY SEBELUM LANGKAH BERIKUTNYA)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          tr('STEP DELAY (WAIT TIME)', 'JEDA WAKTU (DELAY)'),
                          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: t.textSecondary, letterSpacing: 0.5),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: t.bgModeBox,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: t.borderPrimary),
                          ),
                          child: Text(
                            '$editedDelay ms (${(editedDelay / 1000).toStringAsFixed(2)}s)',
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Stepper row for Delay
                    Row(
                      children: [
                        _buildDialogStepBtn('-500ms', () {
                          setDialogState(() => editedDelay = (editedDelay - 500).clamp(50, 10000));
                        }),
                        const SizedBox(width: 4),
                        _buildDialogStepBtn('-100ms', () {
                          setDialogState(() => editedDelay = (editedDelay - 100).clamp(50, 10000));
                        }),
                        const SizedBox(width: 4),
                        _buildDialogStepBtn('+100ms', () {
                          setDialogState(() => editedDelay = (editedDelay + 100).clamp(50, 10000));
                        }),
                        const SizedBox(width: 4),
                        _buildDialogStepBtn('+500ms', () {
                          setDialogState(() => editedDelay = (editedDelay + 500).clamp(50, 10000));
                        }),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Quick presets chips for delay
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [100, 300, 500, 800, 1200, 2000, 3500].map((d) {
                        final isSel = editedDelay == d;
                        return InkWell(
                          onTap: () => setDialogState(() => editedDelay = d),
                          borderRadius: BorderRadius.circular(4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: isSel ? const Color(0xFF2F81F7) : t.bgSubCard,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: isSel ? const Color(0xFF58A6FF) : t.borderSecondary),
                            ),
                            child: Text(
                              '${d}ms',
                              style: TextStyle(
                                fontSize: 9.5,
                                color: isSel ? Colors.white : t.textPrimary,
                                fontWeight: isSel ? FontWeight.w600 : FontWeight.w400,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                    if (isSwipe || isLongPress) ...[
                      const SizedBox(height: 12),
                      Divider(height: 1, color: t.divider),
                      const SizedBox(height: 10),

                      // 2. DURASI GERAKAN / TAHAN (SWIPE & LONG PRESS)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isSwipe ? tr('SWIPE SPEED / DURATION', 'KECEPATAN USAPAN (SWIPE)') : tr('LONG PRESS DURATION', 'DURASI TAHAN SENTUHAN'),
                            style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: t.textSecondary, letterSpacing: 0.5),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: t.bgModeBox,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: t.borderPrimary),
                            ),
                            child: Text(
                              '$editedDuration ms',
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: t.isDark ? const Color(0xFF3FB950) : const Color(0xFF1A7F37)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Stepper for duration
                      Row(
                        children: [
                          _buildDialogStepBtn('-100ms', () {
                            setDialogState(() => editedDuration = (editedDuration - 100).clamp(80, 5000));
                          }),
                          const SizedBox(width: 4),
                          _buildDialogStepBtn('-50ms', () {
                            setDialogState(() => editedDuration = (editedDuration - 50).clamp(80, 5000));
                          }),
                          const SizedBox(width: 4),
                          _buildDialogStepBtn('+50ms', () {
                            setDialogState(() => editedDuration = (editedDuration + 50).clamp(80, 5000));
                          }),
                          const SizedBox(width: 4),
                          _buildDialogStepBtn('+100ms', () {
                            setDialogState(() => editedDuration = (editedDuration + 100).clamp(80, 5000));
                          }),
                        ],
                      ),
                      const SizedBox(height: 6),
                      // Quick chips for duration
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: (isSwipe ? [120, 180, 250, 350, 500] : [500, 1000, 1500, 2000, 3000]).map((dur) {
                          final isSel = editedDuration == dur;
                          final label = isSwipe
                              ? (dur <= 180 ? '${dur}ms (${tr("Fast", "Cepat")})' : (dur <= 300 ? '${dur}ms (${tr("Standard", "Standar")})' : '${dur}ms (${tr("Smooth", "Halus")})'))
                              : '${dur}ms';
                          return InkWell(
                            onTap: () => setDialogState(() => editedDuration = dur),
                            borderRadius: BorderRadius.circular(4),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                              decoration: BoxDecoration(
                                color: isSel ? const Color(0xFF238636) : t.bgSubCard,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: isSel ? const Color(0xFF3FB950) : t.borderSecondary),
                              ),
                              child: Text(
                                label,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  color: isSel ? Colors.white : t.textPrimary,
                                  fontWeight: isSel ? FontWeight.w600 : FontWeight.w400,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],

                    const SizedBox(height: 12),
                    Divider(height: 1, color: t.divider),
                    const SizedBox(height: 8),

                    // Test single step button directly on phone!
                    OutlinedButton.icon(
                      onPressed: () async {
                        final testStep = step.copyWith(
                          delayMs: editedDelay,
                          durationMs: editedDuration,
                          x: editedX,
                          y: editedY,
                          endX: editedEndX,
                          endY: editedEndY,
                        );
                        _testSingleStep(testStep);
                      },
                      icon: const Icon(Icons.play_circle_outline_rounded, size: 14, color: Color(0xFF58A6FF)),
                      label: Text(tr('Test This Step on Phone', 'Tes Langkah Ini Langsung di HP'), style: const TextStyle(fontSize: 10.5, color: Color(0xFF58A6FF), fontWeight: FontWeight.w600)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0x6658A6FF)),
                        padding: const EdgeInsets.symmetric(vertical: 7),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(tr('Cancel', 'Batal'), style: TextStyle(fontSize: 11, color: t.textSecondary)),
                ),
                ElevatedButton(
                  onPressed: () {
                    _updateState(() {
                      String updatedDesc = step.description;
                      if (step.action == 'long_press') {
                        updatedDesc = '${tr("Hold", "Tahan")} ($editedX, $editedY) ${editedDuration}ms';
                      }
                      _macroSteps[index] = step.copyWith(
                        delayMs: editedDelay,
                        durationMs: editedDuration,
                        x: editedX,
                        y: editedY,
                        endX: editedEndX,
                        endY: editedEndY,
                        description: updatedDesc,
                      );
                    });
                    Navigator.pop(ctx);
                    _showToast(tr('Step #${index + 1} updated (Delay: ${editedDelay}ms).', 'Langkah #${index + 1} diperbarui (Jeda: ${editedDelay}ms).'));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF238636),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    elevation: 0,
                  ),
                  child: Text(tr('Save', 'Simpan'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ==========================================
  // MACRO STORAGE & PRESET COLLECTION
  // ==========================================

  Directory get _macroDirectory {
    final dir = Directory('$_userHomeDir/Documents/Scrcpy_Macros');
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    return dir;
  }

  List<SavedMacro> _loadAllSavedMacros() {
    final List<SavedMacro> list = [];
    try {
      final dir = _macroDirectory;
      final files = dir.listSync().whereType<File>().where((f) => f.path.toLowerCase().endsWith('.json')).toList();
      files.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
      for (final f in files) {
        try {
          final content = f.readAsStringSync();
          final data = jsonDecode(content) as Map<String, dynamic>;
          list.add(SavedMacro.fromJson(data, f.path));
        } catch (_) {}
      }
    } catch (_) {}
    return list;
  }

  void _loadMacro(SavedMacro macro) {
    _updateState(() {
      _macroSteps.clear();
      _macroSteps.addAll(macro.steps);
      _macroLoopCount = macro.loopCount;
      _macroSpeed = macro.speed;
      _currentLoadedMacroName = macro.name;
    });
    _showToast(tr("Macro '${macro.name}' loaded (${macro.steps.length} steps)", "Makro '${macro.name}' dimuat (${macro.steps.length} langkah)"));
  }

  void _showSaveMacroDialog() {
    if (_macroSteps.isEmpty) {
      _showToast(tr('No recorded steps to save', 'Belum ada langkah yang direkam untuk disimpan'));
      return;
    }

    final initialName = _currentLoadedMacroName ?? '${tr('Macro', 'Makro')}_${DateTime.now().day}_${DateTime.now().month}_${DateTime.now().hour}${DateTime.now().minute}';
    final nameCtrl = TextEditingController(text: initialName);

    showDialog(
      context: context,
      builder: (ctx) {
        final t = PanelTheme(appThemeModeNotifier.value);
        return AlertDialog(
          backgroundColor: t.bgCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: t.borderPrimary),
          ),
          titlePadding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          contentPadding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: t.activeCardBg,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Icon(Icons.bookmark_add_rounded, size: 15, color: t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA)),
              ),
              const SizedBox(width: 7),
              Text(
                tr('Save Macro', 'Simpan Makro'),
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: t.textPrimary),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                tr('Name this macro so it is saved and can be reused anytime:', 'Beri nama makro ini agar tersimpan dan dapat digunakan kembali kapan saja:'),
                style: TextStyle(fontSize: 9.5, color: t.textSecondary, height: 1.3),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: t.inputFill,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: t.borderPrimary),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: TextField(
                  controller: nameCtrl,
                  autofocus: true,
                  style: TextStyle(fontSize: 11, color: t.textPrimary, fontWeight: FontWeight.w500),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    hintText: tr('Macro Name...', 'Nama Makro...'),
                    hintStyle: TextStyle(fontSize: 11, color: t.textSecondary),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              // Ringkasan info makro
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: t.bgModeBox,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: t.borderPrimary),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Text(tr('Steps', 'Langkah'), style: TextStyle(fontSize: 8.5, color: t.textSecondary)),
                        const SizedBox(height: 1),
                        Text('${_macroSteps.length}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: t.textPrimary)),
                      ],
                    ),
                    Container(width: 1, height: 18, color: t.divider),
                    Column(
                      children: [
                        Text(tr('Estimated', 'Estimasi'), style: TextStyle(fontSize: 8.5, color: t.textSecondary)),
                        const SizedBox(height: 1),
                        Text('${(_macroSteps.fold<int>(0, (acc, s) => acc + s.delayMs) / 1000).toStringAsFixed(1)}s/loop', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: t.textPrimary)),
                      ],
                    ),
                    Container(width: 1, height: 18, color: t.divider),
                    Column(
                      children: [
                        Text(tr('Target Resolution', 'Resolusi Target'), style: TextStyle(fontSize: 8.5, color: t.textSecondary)),
                        const SizedBox(height: 1),
                        Text('${_deviceScreenWidth}x$_deviceScreenHeight', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: t.textPrimary)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(tr('Cancel', 'Batal'), style: TextStyle(fontSize: 11, color: t.textSecondary)),
            ),
            ElevatedButton.icon(
              onPressed: () {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;
                final safeName = name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
                final saved = SavedMacro(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: name,
                  createdAt: DateTime.now().toIso8601String(),
                  loopCount: _macroLoopCount,
                  speed: _macroSpeed,
                  screenWidth: _deviceScreenWidth,
                  screenHeight: _deviceScreenHeight,
                  steps: List.from(_macroSteps),
                );

                try {
                  final file = File('${_macroDirectory.path}\\$safeName.json');
                  file.writeAsStringSync(const JsonEncoder.withIndent('  ').convert(saved.toJson()));
                  _updateState(() => _currentLoadedMacroName = name);
                  Navigator.pop(ctx);
                  _showToast(tr("Macro '$name' saved successfully!", "Makro '$name' berhasil disimpan!"));
                } catch (e) {
                  _showToast(tr('Failed to save macro: $e', 'Gagal menyimpan makro: $e'));
                }
              },
              icon: const Icon(Icons.check_rounded, size: 14),
              label: Text(tr('Save', 'Simpan'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF238636),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                elevation: 0,
              ),
            ),
          ],
        );
      },
    );
  }

  void _showSavedMacrosDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final t = PanelTheme(appThemeModeNotifier.value);
            final macros = _loadAllSavedMacros();

            return AlertDialog(
              backgroundColor: t.bgCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: t.borderPrimary),
              ),
              titlePadding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              contentPadding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              title: Row(
                children: [
                  Icon(Icons.folder_special_rounded, size: 16, color: t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA)),
                  const SizedBox(width: 6),
                  Text(
                    tr('Macro Collection', 'Koleksi Makro'),
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: t.textPrimary),
                  ),
                  const SizedBox(width: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: t.bgSubCard,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(color: t.borderSecondary),
                    ),
                    child: Text(
                      '${macros.length}',
                      style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.w600, color: t.textSecondary),
                    ),
                  ),
                  const Spacer(),
                  Tooltip(
                    message: tr('Open Folder in File Explorer', 'Buka Folder di File Explorer'),
                    child: InkWell(
                      onTap: () {
                        _openFolderInFileManager(_macroDirectory.path);
                        _showToast(tr('Opening Scrcpy_Macros folder...', 'Membuka folder Scrcpy_Macros'));
                      },
                      borderRadius: BorderRadius.circular(4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: t.bgModeBox,
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: t.borderPrimary),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.folder_open_rounded, size: 11, color: t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA)),
                            const SizedBox(width: 3),
                            Text(
                              tr('Folder', 'Folder'),
                              style: TextStyle(fontSize: 8.5, color: t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA), fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: macros.isEmpty
                    ? Container(
                        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
                        alignment: Alignment.center,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.inventory_2_outlined, size: 32, color: t.textSecondary),
                            const SizedBox(height: 8),
                            Text(
                              tr('No Saved Macros Yet', 'Belum Ada Makro Tersimpan'),
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textPrimary),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              tr('Record taps and swipes on the mirrored phone,\nthen click "Save" to save it here.', 'Rekam ketukan dan usapan di cermin HP,\nlalu klik "Simpan" untuk menyimpannya di sini.'),
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 9.5, color: t.textSecondary, height: 1.3),
                            ),
                          ],
                        ),
                      )
                    : ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 320),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: macros.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 5),
                          itemBuilder: (context, i) {
                            final m = macros[i];
                            final isLoaded = _currentLoadedMacroName == m.name;

                            return Container(
                              padding: const EdgeInsets.fromLTRB(8, 6, 6, 6),
                              decoration: BoxDecoration(
                                color: isLoaded ? t.activeCardBg : t.bgSubCard,
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: isLoaded
                                      ? (t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA))
                                      : t.borderSecondary,
                                  width: isLoaded ? 1.2 : 0.8,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 22,
                                    height: 22,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: isLoaded
                                          ? const Color(0xFF2F81F7)
                                          : t.headerIconBg,
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Icon(
                                      Icons.smart_toy_outlined,
                                      size: 12,
                                      color: isLoaded ? Colors.white : t.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Flexible(
                                              child: Text(
                                                m.name,
                                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: t.textPrimary),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            if (isLoaded) ...[
                                              const SizedBox(width: 4),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 0.5),
                                                decoration: BoxDecoration(
                                                  color: const Color(0x263FB950),
                                                  borderRadius: BorderRadius.circular(3),
                                                  border: Border.all(color: const Color(0x593FB950), width: 0.7),
                                                ),
                                                child: Text(
                                                  tr('Active', 'Aktif'),
                                                  style: const TextStyle(fontSize: 7, fontWeight: FontWeight.w700, color: Color(0xFF3FB950)),
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        const SizedBox(height: 1),
                                        Text(
                                          '${m.steps.length} ${tr("Steps", "Langkah")} • ${m.loopCount == -1 ? "∞" : "${m.loopCount}x"} • ${m.speed}x',
                                          style: TextStyle(fontSize: 8, color: t.textSecondary),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  // Tombol Muat
                                  ElevatedButton(
                                    onPressed: () {
                                      _loadMacro(m);
                                      Navigator.pop(ctx);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF2F81F7),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                                      minimumSize: Size.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                      elevation: 0,
                                    ),
                                    child: Text(tr('Use', 'Pakai'), style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600)),
                                  ),
                                  const SizedBox(width: 3),
                                  // Tombol Hapus
                                  InkWell(
                                    onTap: () async {
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (c) => AlertDialog(
                                          backgroundColor: t.bgCard,
                                          title: Text(tr('Delete Macro?', 'Hapus Makro?'), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: t.textPrimary)),
                                          content: Text(tr('Are you sure you want to delete "${m.name}"?', 'Apakah Anda yakin ingin menghapus "${m.name}"?'), style: TextStyle(fontSize: 10.5, color: t.textSecondary)),
                                          actions: [
                                            TextButton(onPressed: () => Navigator.pop(c, false), child: Text(tr('Cancel', 'Batal'), style: TextStyle(fontSize: 11, color: t.textSecondary))),
                                            ElevatedButton(
                                              onPressed: () => Navigator.pop(c, true),
                                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDA3633), foregroundColor: Colors.white),
                                              child: Text(tr('Delete', 'Hapus'), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
                                            ),
                                          ],
                                        ),
                                      );

                                      if (confirm == true) {
                                        try {
                                          final f = File(m.filePath);
                                          if (f.existsSync()) f.deleteSync();
                                          if (_currentLoadedMacroName == m.name) {
                                            _updateState(() => _currentLoadedMacroName = null);
                                          }
                                          setDialogState(() {});
                                          _showToast(tr("Macro '${m.name}' has been deleted", "Makro '${m.name}' telah dihapus"));
                                        } catch (e) {
                                          _showToast(tr('Failed to delete: $e', 'Gagal menghapus: $e'));
                                        }
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(3),
                                    child: const Padding(
                                      padding: EdgeInsets.all(3.0),
                                      child: Icon(Icons.delete_outline_rounded, size: 14, color: Color(0xFFF85149)),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(tr('Close', 'Tutup'), style: TextStyle(fontSize: 11, color: t.textSecondary)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _pickMacroForDevice(String serial) {
    final macros = _loadAllSavedMacros();
    if (macros.isEmpty) {
      _showToast(tr('No saved macros found. Record and save a macro first.', 'Belum ada makro tersimpan. Rekam dan simpan makro terlebih dahulu.'));
      return;
    }

    final runner = _multiDeviceRunners.putIfAbsent(serial, () => DeviceRunnerStatus(serial: serial));

    showDialog(
      context: context,
      builder: (ctx) {
        final t = PanelTheme(appThemeModeNotifier.value);
        return AlertDialog(
          backgroundColor: t.bgCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: t.borderPrimary),
          ),
          titlePadding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          contentPadding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
          title: Row(
            children: [
              Icon(Icons.bookmark_outline, size: 16, color: t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  tr('Select Macro for $serial', 'Pilih Makro untuk $serial'),
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: t.textPrimary),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 280),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: macros.length,
                separatorBuilder: (_, _) => const SizedBox(height: 5),
                itemBuilder: (context, i) {
                  final m = macros[i];
                  final isAssigned = runner.assignedMacroName == m.name;

                  return InkWell(
                    onTap: () {
                      _updateState(() {
                        runner.assignedMacroName = m.name;
                        runner.assignedMacro = m;
                        runner.loopCount = m.loopCount;
                        runner.speed = m.speed;
                      });
                      Navigator.pop(ctx);
                      _showToast(tr("Macro '${m.name}' selected for $serial", "Makro '${m.name}' dipilih untuk $serial"));
                    },
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: isAssigned ? t.activeCardBg : t.bgSubCard,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isAssigned
                              ? (t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA))
                              : t.borderSecondary,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.smart_toy_outlined, size: 14, color: isAssigned ? const Color(0xFF58A6FF) : t.textSecondary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.name,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: isAssigned ? (t.isDark ? Colors.white : const Color(0xFF0969DA)) : t.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${m.steps.length} ${tr("Steps", "Langkah")} • ${m.loopCount == -1 ? "∞" : "${m.loopCount}x"} • ${m.speed}x',
                                  style: TextStyle(fontSize: 8, color: t.textSecondary),
                                ),
                              ],
                            ),
                          ),
                          if (isAssigned)
                            const Icon(Icons.check_circle_rounded, size: 14, color: Color(0xFF3FB950)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(tr('Close', 'Tutup'), style: TextStyle(fontSize: 11, color: t.textSecondary)),
            ),
          ],
        );
      },
    );
  }

  void _showBatchSyncDialog(List<DeviceInfo> devices) {
    final macros = _loadAllSavedMacros();

    int syncLoop = 1;
    double syncSpeed = 1.0;
    SavedMacro? syncMacro;

    showDialog(
      context: context,
      builder: (ctx) {
        final t = PanelTheme(appThemeModeNotifier.value);
        return StatefulBuilder(
          builder: (context, setDlgState) {
            return AlertDialog(
              backgroundColor: t.bgCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: t.borderPrimary),
              ),
              titlePadding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
              contentPadding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
              title: Row(
                children: [
                  Icon(Icons.tune_rounded, size: 16, color: t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      tr('Sync Settings to All Devices', 'Samakan Setting ke Semua HP'),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: t.textPrimary),
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 340,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      tr('Apply loop, speed, or macro config to ${devices.length} devices at once.', 'Terapkan konfigurasi loop, kecepatan, atau makro ke ${devices.length} perangkat sekaligus.'),
                      style: TextStyle(fontSize: 9.5, color: t.textSecondary),
                    ),
                    const SizedBox(height: 10),

                    // Loop Selector
                    Text(tr('LOOP OPTIONS', 'PILIHAN LOOP'), style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: t.textSecondary)),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [1, 2, 5, 10, -1].map((val) {
                        final isSelected = syncLoop == val;
                        return InkWell(
                          onTap: () => setDlgState(() => syncLoop = val),
                          borderRadius: BorderRadius.circular(4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isSelected ? t.activeCardBg : t.bgSubCard,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: isSelected
                                    ? (t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA))
                                    : t.borderSecondary,
                              ),
                            ),
                            child: Text(
                              val == -1 ? tr('Loop Forever (∞)', 'Loop Terus (∞)') : '${val}x',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected ? (t.isDark ? Colors.white : const Color(0xFF0969DA)) : t.textPrimary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),

                    // Speed Selector
                    Text(tr('PLAYBACK SPEED', 'KECEPATAN PUTAR'), style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: t.textSecondary)),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: [0.5, 1.0, 1.5, 2.0].map((val) {
                        final isSelected = (syncSpeed - val).abs() < 0.05;
                        return InkWell(
                          onTap: () => setDlgState(() => syncSpeed = val),
                          borderRadius: BorderRadius.circular(4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isSelected ? t.activeCardBg : t.bgSubCard,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFFD29922)
                                    : t.borderSecondary,
                              ),
                            ),
                            child: Text(
                              '${val}x',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                color: isSelected
                                    ? (t.isDark ? const Color(0xFFF2CC60) : const Color(0xFF9E6A03))
                                    : t.textPrimary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),

                    // Optional Macro Assignment
                    if (macros.isNotEmpty) ...[
                      Text(tr('SYNC MACRO (OPTIONAL)', 'SAMAKAN MAKRO (OPSIONAL)'), style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: t.textSecondary)),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: t.bgSubCard,
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: t.borderSecondary),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<SavedMacro?>(
                            isExpanded: true,
                            value: syncMacro,
                            dropdownColor: t.bgCard,
                            hint: Text(tr('Keep Individual Macros', 'Biarkan Makro Masing-Masing'), style: TextStyle(fontSize: 9.5, color: t.textSecondary)),
                            items: [
                              DropdownMenuItem<SavedMacro?>(
                                value: null,
                                child: Text(tr('Keep Individual Macros', 'Biarkan Makro Masing-Masing'), style: TextStyle(fontSize: 9.5, color: t.textSecondary)),
                              ),
                              ...macros.map(
                                (m) => DropdownMenuItem<SavedMacro?>(
                                  value: m,
                                  child: Text(
                                    '${m.name} (${m.steps.length} ${tr("steps", "lkg")})',
                                    style: TextStyle(fontSize: 9.5, color: t.textPrimary),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ],
                            onChanged: (val) => setDlgState(() => syncMacro = val),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actionsPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(tr('Cancel', 'Batal'), style: TextStyle(fontSize: 10, color: t.textSecondary)),
                ),
                ElevatedButton(
                  onPressed: () {
                    _updateState(() {
                      for (final dev in devices) {
                        final runner = _multiDeviceRunners.putIfAbsent(dev.serial, () => DeviceRunnerStatus(serial: dev.serial));
                        runner.loopCount = syncLoop;
                        runner.speed = syncSpeed;
                        if (syncMacro != null) {
                          runner.assignedMacro = syncMacro;
                          runner.assignedMacroName = syncMacro!.name;
                        }
                      }
                    });
                    Navigator.pop(ctx);
                    _showToast(tr("Settings synced to ${devices.length} devices.", "Pengaturan disinkronkan ke ${devices.length} HP."));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF238636),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                  ),
                  child: Text(tr('Apply to All', 'Terapkan ke Semua'), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildMultiDeviceRunnerView() {
    final t = PanelTheme(appThemeModeNotifier.value);
    final devices = _connectedDevicesList.isNotEmpty
        ? _connectedDevicesList
        : _connectedDevices.map((s) => DeviceInfo(serial: s, model: '', state: 'device', isWifi: s.contains(':'))).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Master Control Bar
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(
            color: t.bgCard,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: t.borderPrimary),
          ),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: devices.any((d) => _multiDeviceRunners[d.serial]?.assignedMacro != null)
                      ? _startAllMultiRunners
                      : null,
                  icon: const Icon(Icons.play_arrow_rounded, size: 14),
                  label: Text(tr('Play All', 'Putar Semua'), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF238636),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: t.bgSubCard,
                    disabledForegroundColor: t.textSecondary,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: devices.any((d) => _multiDeviceRunners[d.serial]?.isRunning == true)
                      ? _stopAllMultiRunners
                      : null,
                  icon: const Icon(Icons.stop_rounded, size: 14),
                  label: Text(tr('Stop All', 'Stop Semua'), style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFF85149),
                    side: const BorderSide(color: Color(0x66F85149)),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Tooltip(
                message: tr('Open Macro Collection', 'Buka Koleksi Makro'),
                child: InkWell(
                  onTap: _showSavedMacrosDialog,
                  borderRadius: BorderRadius.circular(5),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: t.bgModeBox,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: t.borderPrimary),
                    ),
                    child: Icon(Icons.folder_open_rounded, size: 14, color: t.textPrimary),
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Tooltip(
                message: tr('Sync Settings to All Devices', 'Samakan Setting ke Semua HP'),
                child: InkWell(
                  onTap: devices.isEmpty ? null : () => _showBatchSyncDialog(devices),
                  borderRadius: BorderRadius.circular(5),
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: t.bgModeBox,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: t.borderPrimary),
                    ),
                    child: Icon(Icons.tune_rounded, size: 14, color: devices.isEmpty ? t.textSecondary : t.textPrimary),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Device List
        if (devices.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
            decoration: BoxDecoration(
              color: t.bgCard,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: t.borderPrimary),
            ),
            child: Column(
              children: [
                Icon(Icons.devices_other_rounded, size: 28, color: t.textSecondary),
                const SizedBox(height: 8),
                Text(tr('No Devices Connected', 'Belum Ada Perangkat Terhubung'), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.textPrimary)),
                const SizedBox(height: 4),
                Text(
                  tr('Connect 2 or more devices via USB cable or enable Wireless ADB in Device Tab.', 'Sambungkan 2 atau lebih HP via kabel USB atau aktifkan Wireless ADB di Tab Device.'),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 9.5, color: t.textSecondary, height: 1.3),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _checkAdbConnection,
                  icon: const Icon(Icons.refresh_rounded, size: 13),
                  label: Text(tr('Scan Devices', 'Pindai Perangkat'), style: const TextStyle(fontSize: 10)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: t.textPrimary,
                    side: BorderSide(color: t.borderPrimary),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: devices.length,
            separatorBuilder: (_, _) => const SizedBox(height: 7),
            itemBuilder: (context, idx) {
              final dev = devices[idx];
              final runner = _multiDeviceRunners.putIfAbsent(dev.serial, () => DeviceRunnerStatus(serial: dev.serial));
              final isMirroring = _activeScrcpyProcesses.containsKey(dev.serial) || (dev.serial == _selectedDeviceSerial && _scrcpyProcess != null);
              final isRunning = runner.isRunning;
              final hasMacro = runner.assignedMacro != null;

              return Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: t.bgCard,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isRunning
                        ? const Color(0xFF3FB950)
                        : (dev.serial == _selectedDeviceSerial ? const Color(0xFF58A6FF) : t.borderPrimary),
                    width: isRunning ? 1.4 : 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header Row: Icon, Device Name, Mirror Status Badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                dev.isWifi ? Icons.wifi_rounded : Icons.usb_rounded,
                                size: 13,
                                color: isRunning
                                    ? const Color(0xFF3FB950)
                                    : (t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA)),
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  dev.displayName,
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: t.textPrimary),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                          decoration: BoxDecoration(
                            color: isMirroring ? const Color(0x263FB950) : t.bgSubCard,
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(color: isMirroring ? const Color(0x663FB950) : t.borderSecondary),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 4.5,
                                height: 4.5,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isMirroring ? const Color(0xFF3FB950) : const Color(0xFF8B949E),
                                ),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                isMirroring ? tr('Mirror Active', 'Mirror Aktif') : 'Background',
                                style: TextStyle(
                                  fontSize: 7.5,
                                  fontWeight: FontWeight.w600,
                                  color: isMirroring ? const Color(0xFF3FB950) : t.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Macro Selector Card
                    InkWell(
                      onTap: isRunning ? null : () => _pickMacroForDevice(dev.serial),
                      borderRadius: BorderRadius.circular(5),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                        decoration: BoxDecoration(
                          color: t.bgModeBox,
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: t.borderPrimary),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              hasMacro ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                              size: 12,
                              color: hasMacro ? const Color(0xFF58A6FF) : t.textSecondary,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                hasMacro
                                    ? '${runner.assignedMacroName!} (${runner.assignedMacro!.steps.length} ${tr("steps", "lkg")})'
                                    : tr('Select macro for this device...', 'Pilih Makro untuk HP ini...'),
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: hasMacro ? FontWeight.w600 : FontWeight.w400,
                                  color: hasMacro ? t.textPrimary : t.textSecondary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (!isRunning)
                              Icon(Icons.arrow_drop_down_rounded, size: 15, color: t.textSecondary),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),

                    // Quick-Tune Row (Loop & Speed per device)
                    if (hasMacro) ...[
                      Row(
                        children: [
                          // Loop Cycle Chip
                          Expanded(
                            child: Tooltip(
                              message: tr('Click to change loop cycle (1x, 2x, 5x, 10x, ∞)', 'Klik untuk ganti putaran (1x, 2x, 5x, 10x, ∞)'),
                              child: InkWell(
                                onTap: isRunning
                                    ? null
                                    : () {
                                        _updateState(() {
                                          const loopCycle = [1, 2, 5, 10, -1];
                                          int currIdx = loopCycle.indexOf(runner.loopCount);
                                          runner.loopCount = loopCycle[(currIdx + 1) % loopCycle.length];
                                        });
                                      },
                                borderRadius: BorderRadius.circular(4),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3.5),
                                  decoration: BoxDecoration(
                                    color: t.bgSubCard,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: runner.loopCount == -1
                                          ? const Color(0xFF58A6FF).withValues(alpha: 0.5)
                                          : t.borderSecondary,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.repeat_rounded,
                                        size: 11,
                                        color: runner.loopCount == -1
                                            ? (t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA))
                                            : t.textSecondary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        runner.loopCount == -1 ? 'Loop: ∞' : 'Loop: ${runner.loopCount}x',
                                        style: TextStyle(
                                          fontSize: 8.5,
                                          fontWeight: FontWeight.w600,
                                          color: runner.loopCount == -1
                                              ? (t.isDark ? const Color(0xFF58A6FF) : const Color(0xFF0969DA))
                                              : t.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),

                          // Speed Cycle Chip
                          Expanded(
                            child: Tooltip(
                              message: tr('Click to change speed (0.5x, 1.0x, 1.5x, 2.0x)', 'Klik untuk ganti kecepatan (0.5x, 1.0x, 1.5x, 2.0x)'),
                              child: InkWell(
                                onTap: isRunning
                                    ? null
                                    : () {
                                        _updateState(() {
                                          const speedCycle = [1.0, 1.5, 2.0, 0.5];
                                          int currIdx = speedCycle.indexOf(runner.speed);
                                          runner.speed = speedCycle[(currIdx + 1) % speedCycle.length];
                                        });
                                      },
                                borderRadius: BorderRadius.circular(4),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3.5),
                                  decoration: BoxDecoration(
                                    color: t.bgSubCard,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: runner.speed > 1.0
                                          ? const Color(0xFFD29922).withValues(alpha: 0.5)
                                          : t.borderSecondary,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.bolt_rounded,
                                        size: 11,
                                        color: runner.speed > 1.0
                                            ? const Color(0xFFD29922)
                                            : t.textSecondary,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Speed: ${runner.speed}x',
                                        style: TextStyle(
                                          fontSize: 8.5,
                                          fontWeight: FontWeight.w600,
                                          color: runner.speed > 1.0
                                              ? (t.isDark ? const Color(0xFFF2CC60) : const Color(0xFF9E6A03))
                                              : t.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Revert to macro defaults button (if modified)
                          if (!isRunning &&
                              (runner.loopCount != runner.assignedMacro!.loopCount ||
                                  (runner.speed - runner.assignedMacro!.speed).abs() > 0.01)) ...[
                            const SizedBox(width: 4),
                            Tooltip(
                              message: tr('Reset to macro default (${runner.assignedMacro!.loopCount == -1 ? "∞" : "${runner.assignedMacro!.loopCount}x"}, ${runner.assignedMacro!.speed}x)', 'Kembalikan ke setting asli makro (${runner.assignedMacro!.loopCount == -1 ? "∞" : "${runner.assignedMacro!.loopCount}x"}, ${runner.assignedMacro!.speed}x)'),
                              child: InkWell(
                                onTap: () {
                                  _updateState(() {
                                    runner.loopCount = runner.assignedMacro!.loopCount;
                                    runner.speed = runner.assignedMacro!.speed;
                                  });
                                },
                                borderRadius: BorderRadius.circular(4),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: t.bgSubCard,
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: t.borderSecondary),
                                  ),
                                  child: Icon(Icons.restore_rounded, size: 12, color: t.textSecondary),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 5),
                    ],

                    // Running Status & Individual Action Button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            isRunning
                                ? tr('Playing • Loop ${runner.currentLoop}/${runner.loopCount == -1 ? "∞" : runner.loopCount} • Step ${runner.currentStep + 1}/${runner.assignedMacro?.steps.length}', 'Memutar • Loop ${runner.currentLoop}/${runner.loopCount == -1 ? "∞" : runner.loopCount} • Step ${runner.currentStep + 1}/${runner.assignedMacro?.steps.length}')
                                : (hasMacro ? tr('Ready to play', 'Siap diputar') : tr('Select a macro to start', 'Pilih makro untuk memulai')),
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: isRunning ? FontWeight.w600 : FontWeight.w400,
                              color: isRunning
                                  ? (t.isDark ? const Color(0xFF3FB950) : const Color(0xFF1A7F37))
                                  : t.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        ElevatedButton.icon(
                          onPressed: isRunning
                              ? () => _stopMultiRunner(dev.serial)
                              : (hasMacro ? () => _startMultiRunner(dev.serial) : null),
                          icon: Icon(isRunning ? Icons.stop_rounded : Icons.play_arrow_rounded, size: 12),
                          label: Text(isRunning ? 'Stop' : tr('Play', 'Putar'), style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isRunning ? const Color(0xFFDA3633) : const Color(0xFF238636),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: t.bgSubCard,
                            disabledForegroundColor: t.textSecondary,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                            elevation: 0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }


}
