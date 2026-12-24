// Adapted from Metronome SpeedWheel.kt (GPL-3.0).
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../domain/metronome/rhythm.dart';
import '../../l10n/app_localizations.dart';
import '../../state/metronome_controller.dart';
import 'metro_icon.dart';
import 'tempo_dialogs.dart';

class SpeedControl extends StatelessWidget {
  const SpeedControl({
    super.key,
    required this.controller,
    this.compact = false,
  });
  final MetronomeController controller;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final tempo = controller.tempo;
    final l = AppLocalizations.of(context)!;
    final beat = Tooltip(
      message: l.metroBeatNote,
      excludeFromSemantics: true,
      child: OutlinedButton(
        key: const Key('beat-note'),
        onPressed: () => showBeatNote(context, controller),
        style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
        child: Semantics(
          label: l.metroBeatNote,
          value: tempo.beat.spoken(l, tempo.beatTuplet),
          excludeSemantics: true,
          child: BeatIcon(tempo.beat, tempo.beatTuplet, size: 28),
        ),
      ),
    );
    final bpm = TextButton(
      key: const Key('bpm'),
      onPressed: () => showBpmDialog(context, controller),
      child: FittedBox(
        child: Text(
          '${tempoText(context, tempo.bpm, tempo.step)} bpm',
          maxLines: 1,
          style: compact
              ? null
              : Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                ),
        ),
      ),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (compact)
          beat
        else
          Flexible(child: SizedBox(width: 144, child: beat)),
        const ExcludeSemantics(child: Text(' = ')),
        if (compact)
          Flexible(child: bpm)
        else
          Flexible(
            flex: 2,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 288),
              child: _Wheel(
                key: ValueKey((tempo.min, tempo.max)),
                controller: controller,
                bpm: bpm,
              ),
            ),
          ),
      ],
    );
  }
}

class _Wheel extends StatefulWidget {
  const _Wheel({super.key, required this.controller, required this.bpm});
  final MetronomeController controller;
  final Widget bpm;
  @override
  State<_Wheel> createState() => _WheelState();
}

class _WheelState extends State<_Wheel> with SingleTickerProviderStateMixin {
  final _taps = TapTempo();
  final _clock = Stopwatch()..start();
  int? _downMicros;
  late final _fade = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );
  double _pending = 0, _angle = 0;
  bool _dragging = false;
  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  void _step(int count) {
    final t = widget.controller.tempo;
    widget.controller.setTempo(t.change(bpm: t.bpm + count * t.step));
  }

  void _tap([int? micros]) {
    final tempo = widget.controller.tempo;
    final dt = _taps.add(micros ?? _clock.elapsedMicroseconds, tempo);
    if (dt != null) {
      widget.controller.setTempo(
        tempo.change(bpm: 60000000 / dt),
        syncMicros: dt,
      );
    }
    _fade.reverse(from: 1);
    setState(() {});
  }

  void _end() => setState(() {
    _dragging = false;
    _angle = 0;
    _pending = 0;
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context)!;
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final side = constraints.maxWidth;
          void drag(DragUpdateDetails event) {
            final r = event.localPosition - Offset(side / 2, side / 2);
            if (r.distance < 1) return;
            final distance =
                (r.dx * event.delta.dy - r.dy * event.delta.dx) / r.distance;
            _pending += distance * 2.54 / 160 * widget.controller.sensitivity;
            final steps = _pending.truncate();
            _pending -= steps;
            if (steps != 0) _step(steps);
            setState(() {
              _dragging = true;
              _angle += distance / 200;
            });
          }

          return RawGestureDetector(
            key: const Key('speed-wheel'),
            behavior: HitTestBehavior.opaque,
            gestures: {
              _WheelDrag: GestureRecognizerFactoryWithHandlers<_WheelDrag>(
                _WheelDrag.new,
                (recognizer) => recognizer
                  ..gestureSettings = MediaQuery.gestureSettingsOf(context)
                  ..dragStartBehavior = DragStartBehavior.down
                  ..onUpdate = drag
                  ..onCancel = _end
                  ..onEnd = (_) => _end(),
              ),
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: AnimatedRotation(
                    turns: _angle / (2 * math.pi),
                    duration: Duration(milliseconds: _dragging ? 0 : 150),
                    child: CustomPaint(
                      painter: _WheelPainter(theme.colorScheme.onSurface),
                    ),
                  ),
                ),
                Positioned(
                  top: side * .035,
                  child: Row(
                    children: [
                      for (final dir in [-1, 1])
                        IconButton(
                          key: Key('speed-$dir'),
                          color: theme.colorScheme.primary,
                          tooltip:
                              '${dir > 0 ? '+' : '−'} ${tempoText(context, widget.controller.tempo.step)} bpm',
                          icon: MetroIcon(
                            dir < 0
                                ? 'keyboard_arrow_left_24px'
                                : 'keyboard_arrow_right_24px',
                          ),
                          onPressed: () => _step(dir),
                        ),
                    ],
                  ),
                ),
                SizedBox(width: side * .85, child: widget.bpm),
                Positioned(
                  bottom: side * .035,
                  width: side * .7,
                  child: Listener(
                    onPointerDown: (event) {
                      _downMicros = event.timeStamp.inMicroseconds;
                      _tap(_downMicros);
                    },
                    onPointerCancel: (_) => _downMicros = null,
                    child: Semantics(
                      onTap: _tap,
                      child: TextButton(
                        key: const Key('tap-tempo'),
                        onPressed: () {
                          if (_downMicros == null) _tap();
                          _downMicros = null;
                        },
                        child: Badge(
                          label: FadeTransition(
                            opacity: _fade,
                            child: Text('${_taps.count}'),
                          ),
                          backgroundColor: Colors.transparent,
                          textColor: theme.colorScheme.primary,
                          child: FittedBox(
                            child: Text(l.metroTapIn, maxLines: 1),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _WheelPainter extends CustomPainter {
  const _WheelPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final ring = (Offset.zero & size).deflate(4);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..color = color.withValues(alpha: .1);
    canvas.drawOval(ring, paint);
    paint.color = color;
    for (var i = 0; i < 10; i++) {
      final x = 1 + i / 10;
      final angle = -(x * x - 1) * math.pi / 3;
      canvas.drawArc(ring, angle, -math.pi / 18, false, paint);
      canvas.drawArc(ring, angle + math.pi, -math.pi / 18, false, paint);
    }
  }

  @override
  bool shouldRepaint(_WheelPainter oldDelegate) => color != oldDelegate.color;
}

// A vertical drag at the rim must win over the surrounding scroll view.
// The default pan recognizer waits for twice the scroll touch slop.
class _WheelDrag extends PanGestureRecognizer {
  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind kind,
    double? deviceTouchSlop,
  ) => globalDistanceMoved.abs() > computeHitSlop(kind, gestureSettings);
}
