import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/tuner_colors.dart';
import 'gesture_based_viewport.dart';

/// Real-time FFT power spectrum magnitude oscilloscope plot.
/// Displays a high-density continuous peak spectrum with dynamic grid ticks,
/// harmonic markers, interactive zoom/pan, and semi-transparent area fill.
class SpectrumPlot extends StatefulWidget {
  const SpectrumPlot({
    super.key,
    required this.spectrum,
    this.sampleRate = 44100,
    this.maxFrequency = 4000.0,
    this.currentFrequency,
    this.targetFrequency,
    this.harmonicFrequencies,
    this.title = 'Frequency Spectrum (FFT)',
    this.lineWidth = 1.8,
    this.gestureBasedViewPort,
  });

  final Float32List? spectrum;
  final int sampleRate;
  final double maxFrequency;
  final double? currentFrequency;
  final double? targetFrequency;
  final List<double>? harmonicFrequencies;
  final String title;
  final double lineWidth;
  final GestureBasedViewPort? gestureBasedViewPort;

  @override
  State<SpectrumPlot> createState() => _SpectrumPlotState();
}

class _SpectrumPlotState extends State<SpectrumPlot> {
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
  void didUpdateWidget(covariant SpectrumPlot oldWidget) {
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

  double get _nyquist => math.max(100.0, widget.sampleRate / 2.0);

  Rect get _baseViewPort =>
      Rect.fromLTRB(0.0, 1.0, math.min(widget.maxFrequency, _nyquist), 0.0);

  Rect get _limits => Rect.fromLTRB(0.0, 1.0, _nyquist, 0.0);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tunerColors = TunerColors.of(context);
    final baseVp = _baseViewPort;
    final activeVp = _viewPort.viewPort ?? baseVp;
    final minFreq = math.max(0.0, activeVp.left);
    final maxFreq = math.max(
      minFreq + 50.0,
      math.min(_nyquist, activeVp.right),
    );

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
                  if (widget.currentFrequency != null &&
                      widget.currentFrequency! > 0) ...[
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${widget.currentFrequency!.toStringAsFixed(1)} Hz',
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
                  painter: _SpectrumPainter(
                    spectrum: widget.spectrum,
                    sampleRate: widget.sampleRate,
                    minFrequency: minFreq,
                    maxFrequency: maxFreq,
                    currentFrequency: widget.currentFrequency,
                    targetFrequency: widget.targetFrequency,
                    harmonicFrequencies: widget.harmonicFrequencies,
                    lineWidth: widget.lineWidth,
                    lineColor: theme.colorScheme.primary,
                    gridColor: theme.colorScheme.outlineVariant.withValues(
                      alpha: 0.5,
                    ),
                    textColor: theme.colorScheme.onSurfaceVariant,
                    currentFreqColor: tunerColors.inTune,
                    targetFreqColor: theme.colorScheme.tertiary,
                    harmonicColor: theme.colorScheme.outline.withValues(
                      alpha: 0.6,
                    ),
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

class _SpectrumPainter extends CustomPainter {
  _SpectrumPainter({
    required this.spectrum,
    required this.sampleRate,
    required this.minFrequency,
    required this.maxFrequency,
    required this.currentFrequency,
    required this.targetFrequency,
    required this.harmonicFrequencies,
    required this.lineWidth,
    required this.lineColor,
    required this.gridColor,
    required this.textColor,
    required this.currentFreqColor,
    required this.targetFreqColor,
    required this.harmonicColor,
  });

  final Float32List? spectrum;
  final int sampleRate;
  final double minFrequency;
  final double maxFrequency;
  final double? currentFrequency;
  final double? targetFrequency;
  final List<double>? harmonicFrequencies;
  final double lineWidth;
  final Color lineColor;
  final Color gridColor;
  final Color textColor;
  final Color currentFreqColor;
  final Color targetFreqColor;
  final Color harmonicColor;

  static const double bottomPadding = 20.0;
  static const double leftPadding = 8.0;
  static const double rightPadding = 8.0;
  static const double topPadding = 6.0;

  static double _computeNiceStep(double span) {
    if (span <= 0) return 500.0;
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
    final span = math.max(1.0, maxFrequency - minFrequency);

    double freqToX(double f) =>
        leftPadding + ((f - minFrequency) / span).clamp(0.0, 1.0) * plotWidth;
    double valToY(double val) =>
        topPadding + (1.0 - val.clamp(0.0, 1.0)) * plotHeight;

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    // Draw baseline
    final baselineY = topPadding + plotHeight;
    canvas.drawLine(
      Offset(leftPadding, baselineY),
      Offset(leftPadding + plotWidth, baselineY),
      gridPaint,
    );

    // Draw dynamic frequency grid ticks across [minFrequency, maxFrequency]
    final step = _computeNiceStep(span);
    final firstTick = (minFrequency / step).ceil() * step;
    for (var tick = firstTick; tick <= maxFrequency + 1e-6; tick += step) {
      final x = freqToX(tick);
      canvas.drawLine(Offset(x, topPadding), Offset(x, baselineY), gridPaint);

      final label = tick >= 1000
          ? (tick % 1000 == 0
                ? '${(tick / 1000).toInt()}k'
                : '${(tick / 1000).toStringAsFixed(1)}k')
          : '${tick.round()}';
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

    // Draw explicit harmonic frequencies (when provided) or integer multiples of f0
    final explicitHarmonics = harmonicFrequencies;
    if (explicitHarmonics != null && explicitHarmonics.isNotEmpty) {
      final harmonicPaint = Paint()
        ..color = harmonicColor
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;
      for (final fh in explicitHarmonics) {
        if (!fh.isFinite || fh < minFrequency || fh > maxFrequency) continue;
        final hX = freqToX(fh);
        _drawDashedLine(
          canvas,
          Offset(hX, topPadding),
          Offset(hX, baselineY),
          harmonicPaint,
        );
      }
    } else if (currentFrequency != null && currentFrequency! > 0) {
      final f0 = currentFrequency!;
      final harmonicPaint = Paint()
        ..color = harmonicColor
        ..strokeWidth = 1.0
        ..style = PaintingStyle.stroke;

      for (var h = 2; h <= 16; h++) {
        final fh = f0 * h;
        if (fh > maxFrequency) break;
        if (fh >= minFrequency) {
          final hX = freqToX(fh);
          _drawDashedLine(
            canvas,
            Offset(hX, topPadding),
            Offset(hX, baselineY),
            harmonicPaint,
          );
        }
      }
    }

    if (currentFrequency != null && currentFrequency! > 0) {
      final f0 = currentFrequency!;
      if (f0 >= minFrequency && f0 <= maxFrequency) {
        final f0X = freqToX(f0);
        final f0Paint = Paint()
          ..color = currentFreqColor
          ..strokeWidth = 2.0
          ..style = PaintingStyle.stroke;
        canvas.drawLine(
          Offset(f0X, topPadding),
          Offset(f0X, baselineY),
          f0Paint,
        );
      }
    }

    // Draw target frequency vertical line
    if (targetFrequency != null &&
        targetFrequency! >= minFrequency &&
        targetFrequency! <= maxFrequency) {
      final targetX = freqToX(targetFrequency!);
      final targetPaint = Paint()
        ..color = targetFreqColor
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      _drawDashedLine(
        canvas,
        Offset(targetX, topPadding),
        Offset(targetX, baselineY),
        targetPaint,
      );
    }

    // Draw dense spectrum waveform
    if (spectrum != null && spectrum!.length > 1) {
      final path = Path();
      final n = spectrum!.length;
      final df = (sampleRate / 2.0) / (n - 1);
      final minIndex = math.max(0, (minFrequency / df).floor());
      final maxIndex = math.min(n - 1, (maxFrequency / df).ceil());

      var started = false;
      var firstX = leftPadding;
      var lastX = leftPadding;
      for (var i = minIndex; i <= maxIndex; i++) {
        final f = i * df;
        final x = freqToX(f);
        final y = valToY(spectrum![i].toDouble());

        if (!started) {
          path.moveTo(x, y);
          firstX = x;
          started = true;
        } else {
          path.lineTo(x, y);
        }
        lastX = x;
      }

      if (started) {
        final curvePaint = Paint()
          ..color = lineColor
          ..strokeWidth = lineWidth
          ..style = PaintingStyle.stroke;
        canvas.drawPath(path, curvePaint);

        final fillPath = Path.from(path)
          ..lineTo(lastX, baselineY)
          ..lineTo(firstX, baselineY)
          ..close();

        final fillPaint = Paint()
          ..shader =
              LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  lineColor.withValues(alpha: 0.25),
                  lineColor.withValues(alpha: 0.0),
                ],
              ).createShader(
                Rect.fromLTWH(leftPadding, topPadding, plotWidth, plotHeight),
              )
          ..style = PaintingStyle.fill;

        canvas.drawPath(fillPath, fillPaint);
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
  bool shouldRepaint(covariant _SpectrumPainter oldDelegate) {
    return oldDelegate.spectrum != spectrum ||
        oldDelegate.sampleRate != sampleRate ||
        oldDelegate.minFrequency != minFrequency ||
        oldDelegate.maxFrequency != maxFrequency ||
        oldDelegate.currentFrequency != currentFrequency ||
        oldDelegate.targetFrequency != targetFrequency ||
        !listEquals(oldDelegate.harmonicFrequencies, harmonicFrequencies) ||
        oldDelegate.lineWidth != lineWidth ||
        oldDelegate.lineColor != lineColor;
  }
}
