import 'dart:math' as math;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/tuner_colors.dart';
import '../../domain/models/musical_note.dart';
import '../../domain/models/note_print_options.dart';
import '../../domain/models/tuning_state.dart';
import '../../domain/temperaments/predefined_temperament.dart';
import '../../domain/tuning/frequency_to_note_converter.dart';
import '../../domain/tuning/tuning_math.dart';
import '../plot/plot_window_outline.dart';
import '../plot/point_shape.dart';
import 'pitch_history_state.dart';

/// Interactive acoustic pitch history graph.
///
/// 1:1 parity with Kotlin `de.moekadu.tuner.ui.tuning.PitchHistory`.
/// Renders:
/// - Equal temperament / musical scale semitone horizontal grid lines and note labels.
/// - Active target note horizontal indicator with pill badge.
/// - In-tune tolerance bounds (e.g. ±5 cents) with boundary lines and cent labels.
/// - Historical pitch polyline, breaking cleanly on silence/null frames without flying lines.
/// - Tri-state current pitch indicator point (green glowing circle, upward triangle, downward triangle).
/// - Dynamic cent deviation text badge when out of tune.
/// - Stylized plot window outline border.
class PitchHistory extends StatefulWidget {
  const PitchHistory({
    super.key,
    required this.state,
    required this.targetNote,
    this.targetFrequency,
    this.tuningState = TuningState.unknown,
    this.toleranceInCents = 5,
    this.plotWindowPadding = const EdgeInsets.only(
      left: 4,
      top: 0,
      right: 40,
      bottom: 0,
    ),
    this.plotWindowOutline = const PlotWindowOutline(),
    this.lineWidth = 2.0,
    this.lineWidthInactive,
    this.lineColor,
    this.lineColorInactive,
    this.pointSize = 10.0,
    this.pointSizeInactive = 7.0,
    this.colorInTune,
    this.colorOutOfTune,
    this.colorInactive,
    this.colorOnInTune,
    this.colorOnOutOfTune,
    this.colorOnInactive,
    this.targetNoteLineWidth = 2.0,
    this.toleranceLineColor,
    this.toleranceLabelStyle,
    this.toleranceLabelColor,
    this.tickLineWidth = 1.0,
    this.tickLineColor,
    this.tickLabelStyle,
    this.tickLabelColor,
    this.centDeviationStyle,
    this.centDeviationColor,
    this.preferSharp = true,
    this.notePrintOptions,
    this.converter,
    this.noteSpacing = 1.0,
    this.exponentialScale = false,
  });

  final PitchHistoryState state;
  final MusicalNote targetNote;
  final double? targetFrequency;
  final TuningState tuningState;
  final int toleranceInCents;
  final EdgeInsets plotWindowPadding;
  final PlotWindowOutline plotWindowOutline;
  final FrequencyToNoteConverter? converter;

  final double lineWidth;
  final double? lineWidthInactive;
  final Color? lineColor;
  final Color? lineColorInactive;

  final double pointSize;
  final double pointSizeInactive;
  final Color? colorInTune;
  final Color? colorOutOfTune;
  final Color? colorInactive;
  final Color? colorOnInTune;
  final Color? colorOnOutOfTune;
  final Color? colorOnInactive;

  final double targetNoteLineWidth;
  final Color? toleranceLineColor;
  final TextStyle? toleranceLabelStyle;
  final Color? toleranceLabelColor;

  final double tickLineWidth;
  final Color? tickLineColor;
  final TextStyle? tickLabelStyle;
  final Color? tickLabelColor;

  final TextStyle? centDeviationStyle;
  final Color? centDeviationColor;
  final bool preferSharp;
  final NotePrintOptions? notePrintOptions;
  final double noteSpacing;
  final bool exponentialScale;

  @override
  State<PitchHistory> createState() => _PitchHistoryState();
}

class _PitchHistoryState extends State<PitchHistory>
    with SingleTickerProviderStateMixin {
  FrequencyToNoteConverter get _effectiveConverter =>
      widget.converter ??
      FrequencyToNoteConverter(
        referenceFrequency: widget.targetFrequency ?? 440.0,
        referenceMidi: widget.targetNote.midiNumber,
        referenceNote: widget.targetNote,
        temperament: PredefinedTemperaments.edo12(),
        toleranceInCents: widget.toleranceInCents.toDouble(),
      );

  late AnimationController _animController;
  late Animation<double> _indexMinAnimation;
  late Animation<double> _indexMaxAnimation;

  double _currentIndexMin = 0.0;
  double _currentIndexMax = 0.0;
  double _destinationIndexMin = 0.0;
  double _destinationIndexMax = 0.0;
  double? _trackedPitchIndex;
  double? _paintedIndexMin;
  double? _paintedIndexMax;

  // Original scale-step padding, also used as the follow hysteresis band.
  static const _visibleHalfSpan = 1.5;
  static const _followPadding = 0.38;

  double get _stepsScale =>
      (_effectiveConverter.temperament.size / 12.0).clamp(0.5, 8.0);

  double get _effectiveNoteSpacing => widget.noteSpacing.clamp(0.3, 2.0);
  double get _scaledHalfSpan =>
      (_visibleHalfSpan / _effectiveNoteSpacing) * _stepsScale;
  double get _scaledFollowPadding =>
      math.min(_followPadding * _stepsScale, _scaledHalfSpan * 0.4);

  // Gesture state tracking
  double _panDeltaIndex = 0.0;
  double _zoomFactor = 1.0;
  bool _isUserInteracting = false;
  double _prevScale = 1.0;
  double _prevPanZoomScale = 1.0;
  Offset _prevFocal = Offset.zero;

  @override
  void initState() {
    super.initState();
    final (initMin, initMax) = _computeTargetIndexRange(
      widget.targetNote,
      widget.state.latestFrequency,
      _effectiveConverter,
    );
    _currentIndexMin = initMin;
    _currentIndexMax = initMax;
    _destinationIndexMin = initMin;
    _destinationIndexMax = initMax;

    _animController =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 260),
        )..addListener(() {
          setState(() {
            _currentIndexMin = _indexMinAnimation.value;
            _currentIndexMax = _indexMaxAnimation.value;
          });
        });

    _indexMinAnimation = AlwaysStoppedAnimation(_currentIndexMin);
    _indexMaxAnimation = AlwaysStoppedAnimation(_currentIndexMax);

    widget.state.addListener(_onStateUpdated);
  }

  @override
  void didUpdateWidget(PitchHistory oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state != oldWidget.state) {
      oldWidget.state.removeListener(_onStateUpdated);
      widget.state.addListener(_onStateUpdated);
      _trackedPitchIndex = null;
    }
    if (widget.converter != oldWidget.converter ||
        (widget.converter == null &&
            (widget.targetFrequency != oldWidget.targetFrequency ||
                widget.targetNote != oldWidget.targetNote))) {
      _trackedPitchIndex = null;
    }
    _checkAnimateRange();
  }

  @override
  void dispose() {
    widget.state.removeListener(_onStateUpdated);
    _animController.dispose();
    super.dispose();
  }

  void _onStateUpdated() {
    setState(_checkAnimateRange);
  }

  void _checkAnimateRange() {
    if (_isUserInteracting) return;
    final (targetMin, targetMax) = _computeTargetIndexRange(
      widget.targetNote,
      widget.state.latestFrequency,
      _effectiveConverter,
    );

    // Compare endpoints, not intermediate animated coordinates: audio frames
    // arrive much faster than the 260 ms animation and must not restart it.
    if (targetMin != _destinationIndexMin ||
        targetMax != _destinationIndexMax) {
      _animController.stop();
      _destinationIndexMin = targetMin;
      _destinationIndexMax = targetMax;
      // Expand immediately so a newly detected note is visible on its first
      // frame. Only the unused part of the viewport contracts with animation.
      _currentIndexMin = math.min(_currentIndexMin, targetMin);
      _currentIndexMax = math.max(_currentIndexMax, targetMax);
      if (_currentIndexMin == targetMin && _currentIndexMax == targetMax) {
        return;
      }
      _indexMinAnimation =
          Tween<double>(begin: _currentIndexMin, end: targetMin).animate(
            CurvedAnimation(
              parent: _animController,
              curve: Curves.easeOutCubic,
            ),
          );
      _indexMaxAnimation =
          Tween<double>(begin: _currentIndexMax, end: targetMax).animate(
            CurvedAnimation(
              parent: _animController,
              curve: Curves.easeOutCubic,
            ),
          );
      _animController.forward(from: 0.0);
    }
  }

  void _beginManualInteraction() {
    _animController.stop();
    if (!_isUserInteracting) {
      // Start from the padded range actually on screen, without a gesture jump.
      _currentIndexMin = _paintedIndexMin ?? _currentIndexMin;
      _currentIndexMax = _paintedIndexMax ?? _currentIndexMax;
    }
    _destinationIndexMin = _currentIndexMin;
    _destinationIndexMax = _currentIndexMax;
    _isUserInteracting = true;
  }

  double _clampPanDelta(double delta, {required double zoomFactor}) {
    final scale = _effectiveConverter.scaleFrequencies;
    final baseCenter = (_currentIndexMin + _currentIndexMax) / 2.0;
    final halfSpan = ((_currentIndexMax - _currentIndexMin) / 2.0) * zoomFactor;
    final minCenter = scale.indexStart + halfSpan;
    final maxCenter = scale.indexEnd - 1.0 - halfSpan;
    if (minCenter > maxCenter) return 0.0;

    final nextCenter = (baseCenter + delta).clamp(minCenter, maxCenter);
    return nextCenter - baseCenter;
  }

  (double, double) _computeTargetIndexRange(
    MusicalNote targetNote,
    double? latestFreq,
    FrequencyToNoteConverter converter,
  ) {
    final targetIndex = (converter.getNoteIndex(targetNote) ?? 0).toDouble();
    final currentIndex =
        (latestFreq != null && latestFreq > 0.0 && latestFreq.isFinite)
        ? converter.scaleFrequencies.getFrequencyIndex(latestFreq)
        : null;

    final halfSpan = _scaledHalfSpan;
    final followPad = _scaledFollowPadding;

    if (widget.state.size == 0) _trackedPitchIndex = null;
    if (currentIndex != null &&
        (_trackedPitchIndex == null ||
            (currentIndex - _trackedPitchIndex!).abs() >
                halfSpan - followPad)) {
      _trackedPitchIndex = currentIndex.roundToDouble();
    }
    // Keep the last voiced range through silence, while null points continue
    // advancing the history. Clearing the history explicitly resets the range.
    final trackedIndex = _trackedPitchIndex;
    if (trackedIndex == null) {
      return (targetIndex - halfSpan, targetIndex + halfSpan);
    } else {
      final lower = math.min(targetIndex - halfSpan, trackedIndex - halfSpan);
      final upper = math.max(targetIndex + halfSpan, trackedIndex + halfSpan);
      return (lower, upper);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tunerColors = TunerColors.of(context);
    final effectiveConv = _effectiveConverter;

    final resolvedTargetFreq =
        widget.targetFrequency ??
        effectiveConv.noteToFrequency(widget.targetNote);

    final resolvedInTuneColor = widget.colorInTune ?? tunerColors.positive;
    final resolvedOutOfTuneColor =
        widget.colorOutOfTune ?? tunerColors.negative;
    final resolvedInactiveColor =
        widget.colorInactive ?? theme.colorScheme.outline;

    final resolvedOnInTuneColor =
        widget.colorOnInTune ?? tunerColors.onPositive;
    final resolvedOnOutOfTuneColor =
        widget.colorOnOutOfTune ?? tunerColors.onNegative;
    final resolvedOnInactiveColor =
        widget.colorOnInactive ?? theme.colorScheme.onInverseSurface;

    final resolvedLineColor = widget.lineColor ?? theme.colorScheme.onSurface;
    final resolvedLineColorInactive =
        widget.lineColorInactive ?? theme.colorScheme.outline;

    final resolvedTickLineColor =
        widget.tickLineColor ??
        theme.colorScheme.outline.withValues(alpha: 0.4);
    final resolvedTickLabelStyle =
        widget.tickLabelStyle ??
        theme.textTheme.labelMedium ??
        const TextStyle(fontSize: 12);
    final resolvedTickLabelColor =
        widget.tickLabelColor ?? theme.colorScheme.onSurface;

    final resolvedToleranceLineColor =
        widget.toleranceLineColor ?? theme.colorScheme.outline;
    final resolvedToleranceLabelStyle =
        widget.toleranceLabelStyle ??
        theme.textTheme.labelSmall ??
        const TextStyle(fontSize: 10);
    final resolvedToleranceLabelColor =
        widget.toleranceLabelColor ?? theme.colorScheme.inverseSurface;

    final resolvedCentDeviationStyle =
        widget.centDeviationStyle ??
        theme.textTheme.labelSmall ??
        const TextStyle(fontSize: 11, fontWeight: FontWeight.bold);
    final resolvedCentDeviationColor =
        widget.centDeviationColor ?? theme.colorScheme.onSurface;

    final centerIndex =
        (_currentIndexMin + _currentIndexMax) / 2.0 + _panDeltaIndex;
    final halfSpan =
        ((_currentIndexMax - _currentIndexMin) / 2.0) * _zoomFactor;
    final effectiveIndexMin = centerIndex - halfSpan;
    final effectiveIndexMax = centerIndex + halfSpan;

    return LayoutBuilder(
      builder: (context, constraints) {
        var paintIndexMin = effectiveIndexMin;
        var paintIndexMax = effectiveIndexMax;
        if (!_isUserInteracting) {
          final plotHeight =
              constraints.maxHeight - widget.plotWindowPadding.vertical;
          // Reserve the actual circle/triangle extent in pixels, even when a
          // locked low target and high violin note span several octaves.
          final inset =
              1.53 * math.max(widget.pointSize, widget.pointSizeInactive) + 2.0;
          final fraction = plotHeight > 0
              ? (inset / plotHeight).clamp(0.0, 0.4)
              : 0.0;
          final indices = [
            (effectiveConv.getNoteIndex(widget.targetNote) ?? 0).toDouble(),
            if (_trackedPitchIndex != null) ...[
              _trackedPitchIndex! - (_scaledHalfSpan - _scaledFollowPadding),
              _trackedPitchIndex! + (_scaledHalfSpan - _scaledFollowPadding),
            ],
          ];
          // Protect the whole hysteresis band so pixel padding itself does not
          // resize the grid on each vibrato sample. Solve both edges together.
          final low = indices.reduce(math.min);
          final high = indices.reduce(math.max);
          final span = [
            paintIndexMax - paintIndexMin,
            (high - low) / (1 - 2 * fraction),
            (high - paintIndexMin) / (1 - fraction),
            (paintIndexMax - low) / (1 - fraction),
          ].reduce(math.max);
          paintIndexMin = math.min(paintIndexMin, low - fraction * span);
          paintIndexMax = paintIndexMin + span;
        }
        _paintedIndexMin = paintIndexMin;
        _paintedIndexMax = paintIndexMax;
        return Listener(
          onPointerSignal: (pointerSignal) {
            if (pointerSignal is PointerScrollEvent) {
              final renderBox = context.findRenderObject() as RenderBox?;
              if (renderBox == null) return;
              final height = renderBox.size.height;
              if (height <= 0) return;

              final span =
                  math.max(0.1, _currentIndexMax - _currentIndexMin) *
                  _zoomFactor;
              final isCmdOrCtrl =
                  HardwareKeyboard.instance.isMetaPressed ||
                  HardwareKeyboard.instance.isControlPressed;
              if (isCmdOrCtrl) {
                final scaleChange = pointerSignal.scrollDelta.dy > 0
                    ? 1.08
                    : 0.92;
                setState(() {
                  _beginManualInteraction();
                  final nextZoom = (_zoomFactor * scaleChange).clamp(0.2, 5.0);
                  _zoomFactor = nextZoom;
                  _panDeltaIndex = _clampPanDelta(
                    _panDeltaIndex,
                    zoomFactor: nextZoom,
                  );
                });
              } else {
                final deltaIdx = (pointerSignal.scrollDelta.dy / height) * span;
                setState(() {
                  _beginManualInteraction();
                  _panDeltaIndex = _clampPanDelta(
                    _panDeltaIndex - deltaIdx,
                    zoomFactor: _zoomFactor,
                  );
                });
              }
            }
          },
          onPointerPanZoomStart: (event) {
            _prevPanZoomScale = 1.0;
          },
          onPointerPanZoomUpdate: (event) {
            final renderBox = context.findRenderObject() as RenderBox?;
            if (renderBox == null) return;
            final height = renderBox.size.height;
            if (height <= 0) return;

            final span =
                math.max(0.1, _currentIndexMax - _currentIndexMin) *
                _zoomFactor;
            final deltaIdx = (event.panDelta.dy / height) * span;
            final scaleDelta = _prevPanZoomScale > 0
                ? (event.scale / _prevPanZoomScale)
                : 1.0;
            _prevPanZoomScale = event.scale > 0 ? event.scale : 1.0;

            setState(() {
              _beginManualInteraction();
              var nextZoom = _zoomFactor;
              if ((scaleDelta - 1.0).abs() > 0.005) {
                nextZoom = (_zoomFactor / scaleDelta).clamp(0.2, 5.0);
              }
              _zoomFactor = nextZoom;
              _panDeltaIndex = _clampPanDelta(
                _panDeltaIndex + deltaIdx,
                zoomFactor: nextZoom,
              );
            });
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              setState(() {
                _isUserInteracting = false;
                _panDeltaIndex = 0.0;
                _zoomFactor = 1.0;
              });
              _checkAnimateRange();
            },
            onScaleStart: (details) {
              _prevScale = 1.0;
              _prevFocal = details.localFocalPoint;
            },
            onScaleUpdate: (details) {
              final renderBox = context.findRenderObject() as RenderBox?;
              if (renderBox == null) return;
              final height = renderBox.size.height;
              if (height <= 0) return;

              final dy = details.localFocalPoint.dy - _prevFocal.dy;
              final span =
                  math.max(0.1, _currentIndexMax - _currentIndexMin) *
                  _zoomFactor;
              // Drag down reveals higher notes above; drag up reveals lower notes
              final deltaIdx = (dy / height) * span;

              final scaleDelta = details.scale / _prevScale;
              _prevScale = details.scale;
              _prevFocal = details.localFocalPoint;

              setState(() {
                _beginManualInteraction();
                var nextZoom = _zoomFactor;
                if ((scaleDelta - 1.0).abs() > 0.01) {
                  nextZoom = (_zoomFactor / scaleDelta).clamp(0.2, 5.0);
                }
                _zoomFactor = nextZoom;
                _panDeltaIndex = _clampPanDelta(
                  _panDeltaIndex + deltaIdx,
                  zoomFactor: nextZoom,
                );
              });
            },
            child: ListenableBuilder(
              listenable: widget.state,
              builder: (context, _) {
                return CustomPaint(
                  size: Size.infinite,
                  painter: _PitchHistoryPainter(
                    state: widget.state,
                    targetNote: widget.targetNote,
                    targetFrequency: resolvedTargetFreq,
                    tuningState: widget.tuningState,
                    toleranceInCents: widget.toleranceInCents,
                    padding: widget.plotWindowPadding,
                    outline: widget.plotWindowOutline,
                    lineWidth: widget.lineWidth,
                    lineWidthInactive: widget.lineWidthInactive,
                    lineColor: resolvedLineColor,
                    lineColorInactive: resolvedLineColorInactive,
                    pointSize: widget.pointSize,
                    pointSizeInactive: widget.pointSizeInactive,
                    colorInTune: resolvedInTuneColor,
                    colorOutOfTune: resolvedOutOfTuneColor,
                    colorInactive: resolvedInactiveColor,
                    colorOnInTune: resolvedOnInTuneColor,
                    colorOnOutOfTune: resolvedOnOutOfTuneColor,
                    colorOnInactive: resolvedOnInactiveColor,
                    targetNoteLineWidth: widget.targetNoteLineWidth,
                    toleranceLineColor: resolvedToleranceLineColor,
                    toleranceLabelStyle: resolvedToleranceLabelStyle,
                    toleranceLabelColor: resolvedToleranceLabelColor,
                    tickLineWidth: widget.tickLineWidth,
                    tickLineColor: resolvedTickLineColor,
                    tickLabelStyle: resolvedTickLabelStyle,
                    tickLabelColor: resolvedTickLabelColor,
                    centDeviationStyle: resolvedCentDeviationStyle,
                    centDeviationColor: resolvedCentDeviationColor,
                    preferSharp: widget.preferSharp,
                    notePrintOptions: widget.notePrintOptions,
                    converter: effectiveConv,
                    indexMin: paintIndexMin,
                    indexMax: paintIndexMax,
                    historyRevision: widget.state.revision,
                    isUserInteracting: _isUserInteracting,
                    exponentialScale: widget.exponentialScale,
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _PitchHistoryPainter extends CustomPainter {
  const _PitchHistoryPainter({
    required this.state,
    required this.targetNote,
    required this.targetFrequency,
    required this.tuningState,
    required this.toleranceInCents,
    required this.padding,
    required this.outline,
    required this.lineWidth,
    this.lineWidthInactive,
    required this.lineColor,
    required this.lineColorInactive,
    required this.pointSize,
    required this.pointSizeInactive,
    required this.colorInTune,
    required this.colorOutOfTune,
    required this.colorInactive,
    required this.colorOnInTune,
    required this.colorOnOutOfTune,
    required this.colorOnInactive,
    required this.targetNoteLineWidth,
    required this.toleranceLineColor,
    required this.toleranceLabelStyle,
    required this.toleranceLabelColor,
    required this.tickLineWidth,
    required this.tickLineColor,
    required this.tickLabelStyle,
    required this.tickLabelColor,
    required this.centDeviationStyle,
    required this.centDeviationColor,
    required this.preferSharp,
    this.notePrintOptions,
    required this.converter,
    required this.indexMin,
    required this.indexMax,
    required this.isUserInteracting,
    required this.historyRevision,
    this.exponentialScale = false,
  });

  final PitchHistoryState state;
  final MusicalNote targetNote;
  final double targetFrequency;
  final TuningState tuningState;
  final int toleranceInCents;
  final EdgeInsets padding;
  final PlotWindowOutline outline;

  final double lineWidth;
  final double? lineWidthInactive;
  final Color lineColor;
  final Color lineColorInactive;

  final double pointSize;
  final double pointSizeInactive;
  final Color colorInTune;
  final Color colorOutOfTune;
  final Color colorInactive;
  final Color colorOnInTune;
  final Color colorOnOutOfTune;
  final Color colorOnInactive;

  final double targetNoteLineWidth;
  final Color toleranceLineColor;
  final TextStyle toleranceLabelStyle;
  final Color toleranceLabelColor;

  final double tickLineWidth;
  final Color tickLineColor;
  final TextStyle tickLabelStyle;
  final Color tickLabelColor;

  final TextStyle centDeviationStyle;
  final Color centDeviationColor;
  final bool preferSharp;
  final NotePrintOptions? notePrintOptions;

  final FrequencyToNoteConverter converter;
  final double indexMin;
  final double indexMax;
  final bool isUserInteracting;
  final int historyRevision;
  final bool exponentialScale;

  Color get tuningColor {
    switch (tuningState) {
      case TuningState.inTune:
        return colorInTune;
      case TuningState.tooLow:
      case TuningState.tooHigh:
        return colorOutOfTune;
      case TuningState.unknown:
        return colorInactive;
    }
  }

  Color get onTuningColor {
    switch (tuningState) {
      case TuningState.inTune:
        return colorOnInTune;
      case TuningState.tooLow:
      case TuningState.tooHigh:
        return colorOnOutOfTune;
      case TuningState.unknown:
        return colorOnInactive;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final plotLeft = padding.left;
    final plotTop = padding.top;
    final plotRight = math.max(plotLeft + 10.0, size.width - padding.right);
    final plotBottom = math.max(plotTop + 10.0, size.height - padding.bottom);
    final plotRect = Rect.fromLTRB(plotLeft, plotTop, plotRight, plotBottom);

    // 1. Draw outline border if configured
    if (outline.lineWidth > 0) {
      final borderPaint = Paint()
        ..color = isUserInteracting
            ? tuningColor
            : (outline.color ?? lineColorInactive.withValues(alpha: 0.5))
        ..strokeWidth = isUserInteracting
            ? outline.lineWidth * 1.5
            : outline.lineWidth
        ..style = PaintingStyle.stroke;
      if (outline.cornerRadius > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            plotRect,
            Radius.circular(outline.cornerRadius),
          ),
          borderPaint,
        );
      } else {
        canvas.drawRect(plotRect, borderPaint);
      }
    }

    // 2. ViewPort coordinates (animated smoothly or gesture-controlled)
    final targetIndex = (converter.getNoteIndex(targetNote) ?? 0).toDouble();
    final latestFreq = state.latestFrequency;
    final currentIndex = (latestFreq != null && latestFreq > 0.0)
        ? converter.scaleFrequencies.getFrequencyIndex(latestFreq)
        : null;

    final indexDelta = math.max(0.1, indexMax - indexMin);
    final freqMin = exponentialScale
        ? converter.scaleFrequencies.getInterpolated(indexMin)
        : 0.0;
    final freqMax = exponentialScale
        ? converter.scaleFrequencies.getInterpolated(indexMax)
        : 0.0;
    final freqDelta = math.max(1e-6, freqMax - freqMin);

    double indexToY(double idx) {
      if (exponentialScale) {
        final f = converter.scaleFrequencies.getInterpolated(idx);
        final fraction = (f - freqMin) / freqDelta;
        return plotBottom - (fraction * plotRect.height);
      }
      final fraction = (idx - indexMin) / indexDelta;
      return plotBottom - (fraction * plotRect.height);
    }

    double freqToY(double freq) {
      if (exponentialScale) {
        final fraction = (freq - freqMin) / freqDelta;
        return plotBottom - (fraction * plotRect.height);
      }
      return indexToY(converter.scaleFrequencies.getFrequencyIndex(freq));
    }

    // 3. Draw horizontal scale degree tick lines & note labels (YTicks)
    final sampleLabel = TextPainter(
      text: TextSpan(text: 'Ag', style: tickLabelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    // Thin ticks by measured text height when a manual lock spans many octaves.
    // The target badge remains visible independently of this grid spacing.
    final tickStride = math.max(
      1,
      ((sampleLabel.height + 4.0) * indexDelta / plotRect.height).ceil(),
    );
    final firstTick = (indexMin / tickStride).ceil() * tickStride;
    final lastTick = indexMax.floor();

    final tickPaint = Paint()
      ..color = tickLineColor
      ..strokeWidth = tickLineWidth
      ..style = PaintingStyle.stroke;

    double? lastPaintedLabelY;
    for (int m = firstTick; m <= lastTick; m += tickStride) {
      final y = indexToY(m.toDouble());
      if (y >= plotTop && y <= plotBottom) {
        canvas.drawLine(Offset(plotLeft, y), Offset(plotRight, y), tickPaint);

        if (lastPaintedLabelY != null &&
            (y - lastPaintedLabelY).abs() < sampleLabel.height + 2.0) {
          continue;
        }
        lastPaintedLabelY = y;

        // Note label in right margin
        final note = converter.getNoteOfIndex(m, preferSharp: preferSharp);
        final noteText =
            notePrintOptions?.formatNote(note, preferFlat: !preferSharp) ??
            note.name;
        final tp = TextPainter(
          text: TextSpan(
            text: noteText,
            style: tickLabelStyle.copyWith(color: tickLabelColor),
          ),
          textDirection: TextDirection.ltr,
        )..layout();

        final labelX = plotRight + 6.0;
        final labelY = y - (tp.height / 2.0);
        tp.paint(canvas, Offset(labelX, labelY));
      }
    }

    // 4. Draw tolerance lines (±toleranceInCents), labels, and target horizontal line clipped inside plotRect
    final upperFreq =
        targetFrequency * TuningMath.centsToRatio(toleranceInCents.toDouble());
    final lowerFreq =
        targetFrequency / TuningMath.centsToRatio(toleranceInCents.toDouble());
    final upperIdx = converter.scaleFrequencies.getFrequencyIndex(upperFreq);
    final lowerIdx = converter.scaleFrequencies.getFrequencyIndex(lowerFreq);
    final yLowTol = indexToY(lowerIdx);
    final yHighTol = indexToY(upperIdx);
    final yTarget = indexToY(targetIndex);

    canvas.save();
    canvas.clipRect(plotRect);

    final tolPaint = Paint()
      ..color = toleranceLineColor.withValues(alpha: 0.7)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    _drawDashedHorizontalLine(
      canvas,
      Offset(plotLeft, yLowTol),
      plotRight,
      tolPaint,
    );
    _drawDashedHorizontalLine(
      canvas,
      Offset(plotLeft, yHighTol),
      plotRight,
      tolPaint,
    );

    // Tolerance boundary labels on left side
    final tolLowTp = TextPainter(
      text: TextSpan(
        text: '-$toleranceInCents ¢',
        style: toleranceLabelStyle.copyWith(color: toleranceLabelColor),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tolLowTp.paint(canvas, Offset(plotLeft + 4.0, yLowTol + 2.0));

    final tolHighTp = TextPainter(
      text: TextSpan(
        text: '+$toleranceInCents ¢',
        style: toleranceLabelStyle.copyWith(color: toleranceLabelColor),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tolHighTp.paint(
      canvas,
      Offset(plotLeft + 4.0, yHighTol - tolHighTp.height - 2.0),
    );

    // 5. Draw Target Note horizontal line
    final targetLinePaint = Paint()
      ..color = tuningColor
      ..strokeWidth = targetNoteLineWidth
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(plotLeft, yTarget),
      Offset(plotRight, yTarget),
      targetLinePaint,
    );
    canvas.restore();

    // Target note pill badge at right margin (only when inside visible vertical range)
    if (yTarget >= plotTop && yTarget <= plotBottom) {
      final targetNoteText =
          notePrintOptions?.formatNote(targetNote, preferFlat: !preferSharp) ??
          targetNote.name;
      final targetBadgeTp = TextPainter(
        text: TextSpan(
          text: targetNoteText,
          style: tickLabelStyle.copyWith(
            color: onTuningColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      const pillPaddingH = 6.0;
      const pillPaddingV = 2.0;
      final pillWidth = targetBadgeTp.width + (pillPaddingH * 2.0);
      final pillHeight = targetBadgeTp.height + (pillPaddingV * 2.0);
      final pillLeft = plotRight + 4.0;
      final pillTop = yTarget - (pillHeight / 2.0);
      final pillRect = Rect.fromLTWH(pillLeft, pillTop, pillWidth, pillHeight);

      final pillBgPaint = Paint()
        ..color = tuningColor
        ..style = PaintingStyle.fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(pillRect, const Radius.circular(8.0)),
        pillBgPaint,
      );
      targetBadgeTp.paint(
        canvas,
        Offset(pillLeft + pillPaddingH, pillTop + pillPaddingV),
      );
    }

    // 6. Draw pitch history polyline (clipped to plot window via Liang-Barsky)
    final cap = math.max(2, state.capacity);
    final xStep = plotRect.width / ((cap - 1) * 1.1);

    canvas.save();
    canvas.clipRect(plotRect);

    final historyPath = Path();
    Offset? lastPoint;
    final frequencies = state.frequencies;

    final stepsScale = (converter.temperament.size / 12.0).clamp(0.5, 8.0);
    final jumpThresholdSteps = 3.5 * stepsScale;

    for (int i = 0; i < state.size - 1; i++) {
      final f0 = frequencies[i];
      final f1 = frequencies[i + 1];
      if (f0 != null && f0 > 0.0 && f1 != null && f1 > 0.0) {
        final x0 = plotLeft + (i * xStep);
        final x1 = plotLeft + ((i + 1) * xStep);
        final m0 = converter.scaleFrequencies.getFrequencyIndex(f0);
        final m1 = converter.scaleFrequencies.getFrequencyIndex(f1);

        // Break polyline across large pitch jumps (scaled by EDO steps per octave)
        if ((m1 - m0).abs() > jumpThresholdSteps) {
          lastPoint = null;
          continue;
        }

        final y0 = exponentialScale ? freqToY(f0) : indexToY(m0);
        final y1 = exponentialScale ? freqToY(f1) : indexToY(m1);

        // Suppress vertical line artifacts: discard segments traversing completely across the viewport
        if ((y0 < plotTop && y1 > plotBottom) ||
            (y0 > plotBottom && y1 < plotTop)) {
          lastPoint = null;
          continue;
        }

        _clipSegmentLiangBarsky(x0, y0, x1, y1, plotRect, (cx0, cy0, cx1, cy1) {
          if (lastPoint == null ||
              (lastPoint!.dx - cx0).abs() > 0.5 ||
              (lastPoint!.dy - cy0).abs() > 0.5) {
            historyPath.moveTo(cx0, cy0);
          }
          historyPath.lineTo(cx1, cy1);
          lastPoint = Offset(cx1, cy1);
        });
      } else {
        lastPoint = null;
      }
    }

    final isInactive = tuningState == TuningState.unknown;
    final polylinePaint = Paint()
      ..color = isInactive ? lineColorInactive : lineColor
      ..strokeWidth = isInactive ? (lineWidthInactive ?? lineWidth) : lineWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(historyPath, polylinePaint);
    canvas.restore();

    // 7. Draw latest pitch point mark & cent deviation badge
    if (state.size > 0 &&
        latestFreq != null &&
        latestFreq > 0.0 &&
        currentIndex != null) {
      final xLast = plotLeft + ((state.size - 1) * xStep);
      final yLast = indexToY(currentIndex);
      if (yLast >= plotTop && yLast <= plotBottom) {
        final pointOffset = Offset(xLast, yLast);

        final pSize = isInactive ? pointSizeInactive : pointSize;
        PointShapePainter.drawTuningPoint(
          canvas,
          pointOffset,
          tuningState: tuningState,
          size: pSize,
          inTuneColor: colorInTune,
          outOfTuneColor: colorOutOfTune,
          inactiveColor: colorInactive,
        );

        // Cent deviation badge if out of tune
        if (tuningState == TuningState.tooHigh ||
            tuningState == TuningState.tooLow) {
          final cents = TuningMath.centsDeviation(latestFreq, targetFrequency);
          final devCents = cents.round();
          final devSign = devCents > 0 ? '+' : '';
          final devText = '$devSign$devCents ¢';

          final devTp = TextPainter(
            text: TextSpan(
              text: devText,
              style: centDeviationStyle.copyWith(color: centDeviationColor),
            ),
            textDirection: TextDirection.ltr,
          )..layout();

          // Kotlin: if TooHigh, south (above); if TooLow, north (below)
          final double devY;
          if (tuningState == TuningState.tooHigh) {
            devY = yLast - (pSize / 2.0) - devTp.height - 4.0;
          } else {
            devY = yLast + (pSize / 2.0) + 4.0;
          }

          final devX = (xLast - (devTp.width / 2.0)).clamp(
            plotLeft,
            math.max(plotLeft, plotRight - devTp.width),
          );

          final badgeY = devY.clamp(
            plotTop,
            math.max(plotTop, plotBottom - devTp.height),
          );
          devTp.paint(canvas, Offset(devX.toDouble(), badgeY.toDouble()));
        }
      }
    }
  }

  void _drawDashedHorizontalLine(
    Canvas canvas,
    Offset start,
    double endX,
    Paint paint, {
    double dashWidth = 4.0,
    double dashSpace = 4.0,
  }) {
    double currentX = start.dx;
    final y = start.dy;
    while (currentX < endX) {
      final nextX = math.min(currentX + dashWidth, endX);
      canvas.drawLine(Offset(currentX, y), Offset(nextX, y), paint);
      currentX += dashWidth + dashSpace;
    }
  }

  /// Parametric Liang-Barsky line clipping against [bounds] to eliminate flying line spikes.
  static bool _clipSegmentLiangBarsky(
    double x0,
    double y0,
    double x1,
    double y1,
    Rect bounds,
    void Function(double cx0, double cy0, double cx1, double cy1) onSegment,
  ) {
    final dx = x1 - x0;
    final dy = y1 - y0;

    var u1 = 0.0;
    var u2 = 1.0;

    bool clipTest(double p, double q) {
      if (p < 0.0) {
        final r = q / p;
        if (r > u2) return false;
        if (r > u1) u1 = r;
      } else if (p > 0.0) {
        final r = q / p;
        if (r < u1) return false;
        if (r < u2) u2 = r;
      } else if (q < 0.0) {
        return false;
      }
      return true;
    }

    if (clipTest(-dx, x0 - bounds.left) &&
        clipTest(dx, bounds.right - x0) &&
        clipTest(-dy, y0 - bounds.top) &&
        clipTest(dy, bounds.bottom - y0)) {
      final cx0 = x0 + u1 * dx;
      final cy0 = y0 + u1 * dy;
      final cx1 = x0 + u2 * dx;
      final cy1 = y0 + u2 * dy;
      onSegment(cx0, cy0, cx1, cy1);
      return true;
    }
    return false;
  }

  @override
  bool shouldRepaint(covariant _PitchHistoryPainter oldDelegate) {
    return oldDelegate.tuningState != tuningState ||
        oldDelegate.targetFrequency != targetFrequency ||
        oldDelegate.targetNote != targetNote ||
        oldDelegate.toleranceInCents != toleranceInCents ||
        oldDelegate.preferSharp != preferSharp ||
        oldDelegate.notePrintOptions != notePrintOptions ||
        oldDelegate.lineWidth != lineWidth ||
        oldDelegate.lineWidthInactive != lineWidthInactive ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.lineColorInactive != lineColorInactive ||
        oldDelegate.pointSize != pointSize ||
        oldDelegate.pointSizeInactive != pointSizeInactive ||
        oldDelegate.colorInTune != colorInTune ||
        oldDelegate.colorOutOfTune != colorOutOfTune ||
        oldDelegate.colorInactive != colorInactive ||
        oldDelegate.colorOnInTune != colorOnInTune ||
        oldDelegate.colorOnOutOfTune != colorOnOutOfTune ||
        oldDelegate.colorOnInactive != colorOnInactive ||
        oldDelegate.targetNoteLineWidth != targetNoteLineWidth ||
        oldDelegate.toleranceLineColor != toleranceLineColor ||
        oldDelegate.tickLineWidth != tickLineWidth ||
        oldDelegate.tickLineColor != tickLineColor ||
        oldDelegate.outline != outline ||
        oldDelegate.padding != padding ||
        oldDelegate.indexMin != indexMin ||
        oldDelegate.indexMax != indexMax ||
        oldDelegate.converter != converter ||
        oldDelegate.isUserInteracting != isUserInteracting ||
        oldDelegate.state != state ||
        oldDelegate.historyRevision != historyRevision ||
        oldDelegate.exponentialScale != exponentialScale;
  }
}
