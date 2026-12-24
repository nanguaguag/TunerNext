import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../../audio/metronome_mixer.dart';
import '../../state/metronome_controller.dart';

// Driven by playback head reports from the audio writer.
class TickBarPainter extends CustomPainter {
  TickBarPainter(this.position, this.style, this.bpm, this.color)
    : super(repaint: position);
  final ValueNotifier<Playhead?> position;
  final TickStyle style;
  final double bpm;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final head = position.value;
    if (head == null) return;
    final even = head.beat.isEven, half = size.width / 2;
    void bar(double x, double w, [double alpha = 1]) => canvas.drawRect(
      Rect.fromLTWH(x, 0, w, size.height),
      Paint()..color = color.withValues(alpha: alpha),
    );
    switch (style) {
      case TickStyle.off:
        return;
      case TickStyle.alternate:
        bar(even ? 0 : half, half);
      case TickStyle.blink:
        bar(
          0,
          size.width,
          (1 - head.fraction * math.max(1, 400 / bpm)).clamp(0, 1),
        );
      case TickStyle.bounce:
        final amp = math.min(half * .8, 30.0 * math.max(1, 200 / bpm)),
            w = half - amp;
        final shift = amp * math.sin(math.pi * head.fraction);
        bar(half - w - (even ? 0 : shift), w, even ? .45 : 1);
        bar(half + (even ? shift : 0), w, even ? 1 : .45);
    }
  }

  @override
  bool shouldRepaint(TickBarPainter oldDelegate) =>
      oldDelegate.style != style ||
      oldDelegate.bpm != bpm ||
      oldDelegate.color != color;
}
