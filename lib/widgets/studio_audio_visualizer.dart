import 'dart:math' as math;
import 'package:flutter/material.dart';

class StudioAudioVisualizer extends StatefulWidget {
  final bool isStreaming;
  final bool isMuted;

  const StudioAudioVisualizer({
    super.key,
    required this.isStreaming,
    required this.isMuted,
  });

  @override
  State<StudioAudioVisualizer> createState() => _StudioAudioVisualizerState();
}

class _StudioAudioVisualizerState extends State<StudioAudioVisualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isStreaming || widget.isMuted) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: List.generate(11, (index) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 2.5),
            width: 3.5,
            height: widget.isMuted ? 5.0 : 4.0,
            decoration: BoxDecoration(
              color: widget.isMuted ? const Color(0xFFF85149) : const Color(0xFF30363D),
              borderRadius: BorderRadius.circular(2),
            ),
          );
        }),
      );
    }

    return AnimatedBuilder(
      animation: _animController,
      builder: (context, child) {
        final t = _animController.value * 2 * math.pi;
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: List.generate(11, (i) {
            final offset = i * 0.58;
            final dynamicH = (math.sin(t + offset).abs() * 22 + math.cos(t * 1.5 + offset).abs() * 10).clamp(5.0, 32.0);
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 2.5),
              width: 3.5,
              height: dynamicH,
              decoration: BoxDecoration(
                color: const Color(0xFF58A6FF),
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }),
        );
      },
    );
  }
}
