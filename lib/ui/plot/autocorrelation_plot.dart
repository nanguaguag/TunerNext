import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/tuner_colors.dart';
import 'gesture_based_viewport.dart';

/// Real-time normalized autocorrelation oscilloscope plot.
/// Displays continuous autocorrelation curves with zero line, dynamic lag ticks,
/// interactive zoom/pan, and period markers.
class AutocorrelationPlot extends StatefulWidget {
  const AutocorrelationPlot({
    super.key,
    required this.correlation,
    this.zeroPositionNormalized = 0.5,
    this.sampleRate = 44100,
    this.maxLagMs = 25.0,
    this.currentFrequency,
    this.targetFrequency,
    this.title = 'Autocorrelation R_xx(τ)',
    this.lineWidth = 1.8,
    this.gestureBasedViewPort,
  });

  final Float32List? correlation;
  final double zeroPositionNormalized;
  final int sampleRate;
  final double maxLagMs;
  final double? currentFrequency;
  final double? targetFrequency;
  final String title;
  final double lineWidth;
  final GestureBasedViewPort? gestureBasedViewPort;

  @override
  State<AutocorrelationPlot> createState() => _AutocorrelationPlotState();
}

class _AutocorrelationPlotState extends State<AutocorrelationPlot> {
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
  void didUpdateWidget(covariant AutocorrelationPlot oldWidget) {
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

  double get _maxLimitLagMs {
    final len = widget.correlation?.length ?? 0;
    if (len > 1 && widget.sampleRate > 0) {
      return math.max(widget.maxLagMs, (len * 1000.0) / widget.sampleRate);
    }
    return math.max(widget.maxLagMs, 50.0);
  }

  Rect get _baseViewPort => Rect.fromLTRB(0.0, 1.0, widget.maxLagMs, 0.0);

  Rect get _limits => Rect.fromLTRB(0.0, 1.0, _maxLimitLagMs, 0.0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tunerColors = TunerColors.of(context);
    final baseVp = _baseViewPort;
    final activeVp = _viewPort.viewPort ?? baseVp;
    final minLagMs = math.max(0.0, activeVp.left);
    final maxLagMs = math.max(
      minLagMs + 1.0,
      math.min(_maxLimitLagMs, activeVp.right),
    );

    final currentLagMs =
        (widget.currentFrequency != null && widget.currentFrequency! > 0)
        ? 1000.0 / widget.currentFrequency!
        : null;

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
                  if (currentLagMs != null) ...[
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          'τ = ${currentLagMs.toStringAsFixed(2)} ms',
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
                  painter: _AutocorrelationPainter(
                    correlation: widget.correlation,
                    zeroPositionNormalized: widget.zeroPositionNormalized,
                    sampleRate: widget.sampleRate,
                    minLagMs: minLagMs,
                    maxLagMs: maxLagMs,
                    currentFrequency: widget.currentFrequency,
                    targetFrequency: widget.targetFrequency,
                    lineWidth: widget.lineWidth,
                    lineColor: theme.colorScheme.secondary,
                    gridColor: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.5,
                    ),
                    zeroLineColor: theme.colorScheme.outline.withValues(
                      alpha: 0.4,
                    ),
                    textColor: theme.colorScheme.onSurfaceVariant,
                    currentLagColor: tunerColors.inTune,
                    targetLagColor: theme.colorScheme.tertiary,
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

class _AutocorrelationPainter extends CustomPainter {
  _AutocorrelationPainter({
    required this.correlation,
    required this.zeroPositionNormalized,
    required this.sampleRate,
    required this.minLagMs,
    required this.maxLagMs,
    required this.currentFrequency,
    required this.targetFrequency,
    required this.lineWidth,
    required this.lineColor,
    required this.gridColor,
    required this.zeroLineColor,
    required this.textColor,
    required this.currentLagColor,
    required this.targetLagColor,
  });

  final Float32List? correlation;
  final double zeroPositionNormalized;
  final int sampleRate;
  final double minLagMs;
  final double maxLagMs;
  final double? currentFrequency;
  final double? targetFrequency;
  final double lineWidth;
  final Color lineColor;
  final Color gridColor;
  final Color zeroLineColor;
  final Color textColor;
  final Color currentLagColor;
  final Color targetLagColor;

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
    final span = math.max(0.5, maxLagMs - minLagMs);

    double lagToX(double lagMs) =>
        leftPadding + ((lagMs - minLagMs) / span).clamp(0.0, 1.0) * plotWidth;
    double valToY(double val) =>
        topPadding + (1.0 - val.clamp(0.0, 1.0)) * plotHeight;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final baselineY = topPadding + plotHeight;

    // Draw horizontal zero line where R_xx = 0
    final zeroY = valToY(zeroPositionNormalized);
    final zeroPaint = Paint()
      ..color = zeroLineColor
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(leftPadding, zeroY),
      Offset(leftPadding + plotWidth, zeroY),
      zeroPaint,
    );

    // Draw dynamic time lag ticks across [minLagMs, maxLagMs]
    final step = _computeNiceStep(span);
    final firstTick = (minLagMs / step).ceil() * step;
    for (var tick = firstTick; tick <= maxLagMs + 1e-6; tick += step) {
      final x = lagToX(tick);
      canvas.drawLine(Offset(x, topPadding), Offset(x, baselineY), gridPaint);

      final label = tick >= 10 || tick == tick.roundToDouble()
          ? '${tick.round()}ms'
          : '${tick.toStringAsFixed(1)}ms';
      final textPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(color: textColor, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final labelX = (x - textPainter.width * 0.5)
          .clamp(
            leftPadding,
            math.max(leftPadding, leftPadding + plotWidth - textPainter.width),
          )
          .toDouble();
      textPainter.paint(canvas, Offset(labelX, baselineY + 3));
    }

    final plotClip = Rect.fromLTWH(
      leftPadding,
      topPadding,
      plotWidth,
      plotHeight,
    );
    canvas.save();
    canvas.clipRect(plotClip);

    // Draw target period lag line
    if (targetFrequency != null && targetFrequency! > 0) {
      final targetLagMs = 1000.0 / targetFrequency!;
      if (targetLagMs >= minLagMs && targetLagMs <= maxLagMs) {
        final targetX = lagToX(targetLagMs);
        final targetPaint = Paint()
          ..color = targetLagColor
          ..strokeWidth = 1.5
          ..style = PaintingStyle.stroke;
        _drawDashedLine(
          canvas,
          Offset(targetX, topPadding),
          Offset(targetX, baselineY),
          targetPaint,
        );
      }
    }

    // Draw detected pitch period lag line
    if (currentFrequency != null && currentFrequency! > 0) {
      final lagMs = 1000.0 / currentFrequency!;
      if (lagMs >= minLagMs && lagMs <= maxLagMs) {
        final x = lagToX(lagMs);
        final lagPaint = Paint()
          ..color = currentLagColor
          ..strokeWidth = 2.0
          ..style = PaintingStyle.stroke;
        canvas.drawLine(Offset(x, topPadding), Offset(x, baselineY), lagPaint);
      }
    }

    // Draw correlation waveform
    if (correlation != null && correlation!.isNotEmpty) {
      final path = Path();
      final n = correlation!.length;
      final dtMs = 1000.0 / sampleRate;
      final minSample = math.max(0, (minLagMs / dtMs).floor());
      final maxSamples = math.min(n - 1, (maxLagMs / dtMs).ceil());

      var started = false;
      for (var i = minSample; i <= maxSamples; i++) {
        final lag = i * dtMs;
        final x = lagToX(lag);
        final y = valToY(correlation![i].toDouble());

        if (!started) {
          path.moveTo(x, y);
          started = true;
        } else {
          path.lineTo(x, y);
        }
      }

      if (started) {
        final curvePaint = Paint()
          ..color = lineColor
          ..strokeWidth = lineWidth
          ..style = PaintingStyle.stroke;
        canvas.drawPath(path, curvePaint);
      }
    }

    canvas.restore();
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset p1,
    Offset p2,
    Paint paint, {
    double dashLength = 4.0,
    double dashSpace = 4.0,
  }) {
    final dy = p2.dy - p1.dy;
    final count = (dy / (dashLength + dashSpace)).abs().ceil();
    for (var i = 0; i < count; i++) {
      final startY = p1.dy + i * (dashLength + dashSpace);
      final endY = math.min(p2.dy, startY + dashLength);
      canvas.drawLine(Offset(p1.dx, startY), Offset(p1.dx, endY), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AutocorrelationPainter oldDelegate) {
    return oldDelegate.correlation != correlation ||
        oldDelegate.zeroPositionNormalized != zeroPositionNormalized ||
        oldDelegate.sampleRate != sampleRate ||
        oldDelegate.minLagMs != minLagMs ||
        oldDelegate.maxLagMs != maxLagMs ||
        oldDelegate.currentFrequency != currentFrequency ||
        oldDelegate.targetFrequency != targetFrequency ||
        oldDelegate.lineWidth != lineWidth ||
        oldDelegate.lineColor != lineColor;
  }
}
