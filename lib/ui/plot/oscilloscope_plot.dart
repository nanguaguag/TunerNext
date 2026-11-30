import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/tuner_colors.dart';
import 'gesture_based_viewport.dart';

/// Real-time time-domain oscilloscope plot with rising zero-crossing trigger
/// stabilization, adaptive amplitude scaling, and interactive pan/zoom.
class OscilloscopePlot extends StatefulWidget {
  const OscilloscopePlot({
    super.key,
    required this.waveform,
    this.sampleRate = 44100,
    this.maxDurationMs = 25.0,
    this.currentFrequency,
    this.title = 'Oscilloscope',
    this.lineWidth = 1.8,
    this.stabilizeZeroCrossing = true,
    this.gestureBasedViewPort,
  });

  /// Captured real-valued PCM frame samples normalized around `0.0`.
  final Float32List? waveform;

  /// Audio capture sample rate in Hz.
  final int sampleRate;

  /// Default horizontal time span in milliseconds when not zoomed.
  final double maxDurationMs;

  /// Optional detected pitch (Hz) for marking one period $T_0 = 1000 / f_0$ ms.
  final double? currentFrequency;

  /// Localized card header title.
  final String title;

  /// Stroke width of the waveform trace.
  final double lineWidth;

  /// When true, triggers on the first rising zero-crossing to reduce jitter.
  final bool stabilizeZeroCrossing;

  /// Optional shared viewport controller for zoom/pan persistence.
  final GestureBasedViewPort? gestureBasedViewPort;

  @override
  State<OscilloscopePlot> createState() => _OscilloscopePlotState();
}

class _OscilloscopePlotState extends State<OscilloscopePlot> {
  late GestureBasedViewPort _viewPort;
  bool _ownsViewPort = false;
  double _prevScale = 1.0;
  double _prevPanZoomScale = 1.0;
  Offset _prevFocal = Offset.zero;

  @override
  void initState() {
    super.initState();
    _ownsViewPort = widget.gestureBasedViewPort == null;
    _viewPort = widget.gestureBasedViewPort ?? GestureBasedViewPort();
    _viewPort.addListener(_onViewPortChanged);
  }

  @override
  void didUpdateWidget(covariant OscilloscopePlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.gestureBasedViewPort != oldWidget.gestureBasedViewPort) {
      _viewPort.removeListener(_onViewPortChanged);
      if (_ownsViewPort) {
        _viewPort.dispose();
      }
      _ownsViewPort = widget.gestureBasedViewPort == null;
      _viewPort = widget.gestureBasedViewPort ?? GestureBasedViewPort();
      _viewPort.addListener(_onViewPortChanged);
    }
  }

  @override
  void dispose() {
    _viewPort.removeListener(_onViewPortChanged);
    if (_ownsViewPort) {
      _viewPort.dispose();
    }
    super.dispose();
  }

  void _onViewPortChanged() {
    if (mounted) setState(() {});
  }

  int _findTriggerStartIndex(Float32List samples, int requiredSamples) {
    if (!widget.stabilizeZeroCrossing || samples.length < 4) return 0;
    final maxSearch = math.min(
      (samples.length * 0.35).floor(),
      math.max(0, samples.length - requiredSamples),
    );
    for (var i = 0; i < maxSearch - 1; i++) {
      if (samples[i] <= 0.0 && samples[i + 1] > 0.0) {
        return i;
      }
    }
    return 0;
  }

  double _computePeakToPeak(Float32List? samples) {
    if (samples == null || samples.isEmpty) return 0.0;
    var minVal = double.infinity;
    var maxVal = double.negativeInfinity;
    for (final s in samples) {
      if (!s.isFinite) continue;
      if (s < minVal) minVal = s;
      if (s > maxVal) maxVal = s;
    }
    if (!minVal.isFinite || !maxVal.isFinite) return 0.0;
    return math.max(0.0, maxVal - minVal);
  }

  double get _maxLimitMs {
    final len = widget.waveform?.length ?? 0;
    if (len > 1 && widget.sampleRate > 0) {
      return math.max(widget.maxDurationMs, (len * 1000.0) / widget.sampleRate);
    }
    return math.max(widget.maxDurationMs, 50.0);
  }

  Rect get _baseViewPort => Rect.fromLTRB(0.0, 1.0, widget.maxDurationMs, -1.0);

  Rect get _limits => Rect.fromLTRB(0.0, 1.0, _maxLimitMs, -1.0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tunerColors = TunerColors.of(context);
    final baseVp = _baseViewPort;
    final activeVp = _viewPort.viewPort ?? baseVp;
    final minTimeMs = math.max(0.0, activeVp.left);
    final maxTimeMs = math.max(
      minTimeMs + 0.5,
      math.min(_maxLimitMs, activeVp.right),
    );

    final samples = widget.waveform;
    final requiredSamples = widget.sampleRate > 0
        ? ((maxTimeMs * widget.sampleRate) / 1000.0).ceil()
        : 0;
    final triggerIndex = samples != null
        ? _findTriggerStartIndex(samples, requiredSamples)
        : 0;
    final vpp = _computePeakToPeak(samples);
    final compactHeight = MediaQuery.sizeOf(context).height < 400;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: compactHeight ? 1.4 : 10.0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        widget.title,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  if (vpp > 1e-4) ...[
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Vpp ${vpp.toStringAsFixed(2)}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: tunerColors.inTune,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: Listener(
              onPointerSignal: (signal) {
                if (signal is PointerScrollEvent) {
                  final box = context.findRenderObject() as RenderBox?;
                  if (box == null || box.size.width <= 0) return;
                  final current = _viewPort.viewPort ?? baseVp;
                  final isCmdOrCtrl =
                      HardwareKeyboard.instance.isMetaPressed ||
                      HardwareKeyboard.instance.isControlPressed;
                  if (isCmdOrCtrl) {
                    final scaleX = signal.scrollDelta.dy > 0 ? 0.85 : 1.18;
                    final focalX = (signal.localPosition.dx / box.size.width)
                        .clamp(0.0, 1.0);
                    _viewPort.zoom(
                      scaleX,
                      1.0,
                      focalX,
                      0.5,
                      baseVp,
                      limits: _limits,
                    );
                  } else {
                    final dx =
                        (-signal.scrollDelta.dy / box.size.width) *
                        current.width;
                    _viewPort.pan(dx, 0.0, baseVp, limits: _limits);
                  }
                }
              },
              onPointerPanZoomStart: (_) => _prevPanZoomScale = 1.0,
              onPointerPanZoomUpdate: (event) {
                final box = context.findRenderObject() as RenderBox?;
                if (box == null || box.size.width <= 0) return;
                final current = _viewPort.viewPort ?? baseVp;
                final dx = (event.panDelta.dx / box.size.width) * current.width;
                final scaleDelta = _prevPanZoomScale > 0
                    ? event.scale / _prevPanZoomScale
                    : 1.0;
                _prevPanZoomScale = event.scale > 0 ? event.scale : 1.0;
                if ((scaleDelta - 1.0).abs() > 0.005) {
                  final focalX = (event.localPosition.dx / box.size.width)
                      .clamp(0.0, 1.0);
                  _viewPort.zoom(
                    scaleDelta,
                    1.0,
                    focalX,
                    0.5,
                    baseVp,
                    limits: _limits,
                  );
                } else if (event.panDelta.dx.abs() > 0.5) {
                  _viewPort.pan(dx, 0.0, baseVp, limits: _limits);
                }
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _viewPort.finish(),
                onScaleStart: (details) {
                  _prevScale = 1.0;
                  _prevFocal = details.localFocalPoint;
                },
                onScaleUpdate: (details) {
                  final box = context.findRenderObject() as RenderBox?;
                  if (box == null || box.size.width <= 0) return;
                  final current = _viewPort.viewPort ?? baseVp;
                  final dxPixels = details.localFocalPoint.dx - _prevFocal.dx;
                  final scaleDelta = _prevScale > 0
                      ? details.scale / _prevScale
                      : 1.0;
                  _prevScale = details.scale > 0 ? details.scale : 1.0;
                  _prevFocal = details.localFocalPoint;

                  if ((scaleDelta - 1.0).abs() > 0.01) {
                    final focalX = (details.localFocalPoint.dx / box.size.width)
                        .clamp(0.0, 1.0);
                    _viewPort.zoom(
                      scaleDelta,
                      1.0,
                      focalX,
                      0.5,
                      baseVp,
                      limits: _limits,
                    );
                  } else if (dxPixels.abs() > 0.5) {
                    final dx = (dxPixels / box.size.width) * current.width;
                    _viewPort.pan(dx, 0.0, baseVp, limits: _limits);
                  }
                },
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _OscilloscopePainter(
                    waveform: samples,
                    triggerIndex: triggerIndex,
                    sampleRate: widget.sampleRate,
                    minTimeMs: minTimeMs,
                    maxTimeMs: maxTimeMs,
                    currentFrequency: widget.currentFrequency,
                    lineWidth: widget.lineWidth,
                    lineColor: theme.colorScheme.primary,
                    gridColor: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.5,
                    ),
                    zeroLineColor: theme.colorScheme.outlineVariant,
                    textColor: theme.colorScheme.onSurfaceVariant,
                    periodColor: tunerColors.inTune,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OscilloscopePainter extends CustomPainter {
  _OscilloscopePainter({
    required this.waveform,
    required this.triggerIndex,
    required this.sampleRate,
    required this.minTimeMs,
    required this.maxTimeMs,
    required this.currentFrequency,
    required this.lineWidth,
    required this.lineColor,
    required this.gridColor,
    required this.zeroLineColor,
    required this.textColor,
    required this.periodColor,
  });

  final Float32List? waveform;
  final int triggerIndex;
  final int sampleRate;
  final double minTimeMs;
  final double maxTimeMs;
  final double? currentFrequency;
  final double lineWidth;
  final Color lineColor;
  final Color gridColor;
  final Color zeroLineColor;
  final Color textColor;
  final Color periodColor;

  static const double bottomPadding = 20.0;
  static const double leftPadding = 8.0;
  static const double rightPadding = 8.0;
  static const double topPadding = 6.0;

  static double _computeNiceStep(double span) {
    if (span <= 0) return 5.0;
    final raw = span / 5.0;
    final mag = math.pow(10.0, (math.log(raw) / math.ln10).floor()).toDouble();
    final norm = raw / mag;
    if (norm < 1.5) return 1.0 * mag;
    if (norm < 3.5) return 2.0 * mag;
    if (norm < 7.5) return 5.0 * mag;
    return 10.0 * mag;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= leftPadding + rightPadding ||
        size.height <= topPadding + bottomPadding) {
      return;
    }

    final plotWidth = size.width - leftPadding - rightPadding;
    final plotHeight = size.height - topPadding - bottomPadding;
    final spanMs = math.max(0.1, maxTimeMs - minTimeMs);

    double msToX(double ms) =>
        leftPadding + ((ms - minTimeMs) / spanMs).clamp(0.0, 1.0) * plotWidth;
    double normToY(double norm) {
      final clamped = norm.clamp(-1.0, 1.0);
      return topPadding + (0.5 - 0.5 * clamped) * plotHeight;
    }

    final zeroPaint = Paint()
      ..color = zeroLineColor
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final zeroY = normToY(0.0);
    canvas.drawLine(
      Offset(leftPadding, zeroY),
      Offset(leftPadding + plotWidth, zeroY),
      zeroPaint,
    );

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(leftPadding, normToY(0.5)),
      Offset(leftPadding + plotWidth, normToY(0.5)),
      gridPaint,
    );
    canvas.drawLine(
      Offset(leftPadding, normToY(-0.5)),
      Offset(leftPadding + plotWidth, normToY(-0.5)),
      gridPaint,
    );

    final baselineY = topPadding + plotHeight;
    final step = _computeNiceStep(spanMs);
    final firstTick = (minTimeMs / step).ceil() * step;
    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    for (var ms = firstTick; ms <= maxTimeMs + 1e-6; ms += step) {
      final x = msToX(ms);
      canvas.drawLine(Offset(x, topPadding), Offset(x, baselineY), gridPaint);

      final label = ms >= 10 || (ms - ms.roundToDouble()).abs() < 1e-4
          ? '${ms.round()} ms'
          : '${ms.toStringAsFixed(1)} ms';
      textPainter.text = TextSpan(
        text: label,
        style: TextStyle(color: textColor, fontSize: 10),
      );
      textPainter.layout();
      final textX = (x - textPainter.width / 2).clamp(
        0.0,
        size.width - textPainter.width,
      );
      textPainter.paint(canvas, Offset(textX, baselineY + 3));
    }

    final plotClip = Rect.fromLTWH(
      leftPadding,
      topPadding,
      plotWidth,
      plotHeight,
    );
    canvas.save();
    canvas.clipRect(plotClip);

    // Period T0 vertical marker
    if (currentFrequency != null && currentFrequency! > 0) {
      final periodMs = 1000.0 / currentFrequency!;
      if (periodMs >= minTimeMs && periodMs <= maxTimeMs) {
        final px = msToX(periodMs);
        final periodPaint = Paint()
          ..color = periodColor
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;
        const dash = 4.0;
        const gap = 4.0;
        var y = topPadding;
        while (y < baselineY) {
          final endY = math.min(baselineY, y + dash);
          canvas.drawLine(Offset(px, y), Offset(px, endY), periodPaint);
          y += dash + gap;
        }
      }
    }

    // Draw waveform with adaptive peak auto-scaling
    final samples = waveform;
    if (samples != null && samples.length > 1 && sampleRate > 0) {
      final startIdx = math.max(
        0,
        triggerIndex + ((minTimeMs * sampleRate) / 1000.0).floor(),
      );
      final endIdx = math.min(
        samples.length - 1,
        triggerIndex + ((maxTimeMs * sampleRate) / 1000.0).ceil(),
      );

      if (endIdx > startIdx) {
        var maxAbs = 0.0;
        for (var i = startIdx; i <= endIdx; i++) {
          final v = samples[i].abs();
          if (v.isFinite && v > maxAbs) maxAbs = v;
        }
        final scale = maxAbs > 1e-5 ? maxAbs * 1.15 : 1.0;

        final path = Path();
        var started = false;
        for (var i = startIdx; i <= endIdx; i++) {
          final ms = ((i - triggerIndex) * 1000.0) / sampleRate;
          final x = msToX(ms);
          final y = normToY((samples[i] / scale).toDouble());
          if (!started) {
            path.moveTo(x, y);
            started = true;
          } else {
            path.lineTo(x, y);
          }
        }
        if (started) {
          final tracePaint = Paint()
            ..color = lineColor
            ..strokeWidth = lineWidth
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round;
          canvas.drawPath(path, tracePaint);
        }
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _OscilloscopePainter oldDelegate) {
    return oldDelegate.waveform != waveform ||
        oldDelegate.triggerIndex != triggerIndex ||
        oldDelegate.sampleRate != sampleRate ||
        oldDelegate.minTimeMs != minTimeMs ||
        oldDelegate.maxTimeMs != maxTimeMs ||
        oldDelegate.currentFrequency != currentFrequency ||
        oldDelegate.lineWidth != lineWidth ||
        oldDelegate.lineColor != lineColor;
  }
}
