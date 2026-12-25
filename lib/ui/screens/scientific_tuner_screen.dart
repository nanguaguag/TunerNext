import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../../audio/audio_source_interface.dart';
import '../../core/theme/tuner_colors.dart';
import '../../data/preferences/app_preferences.dart';
import '../../domain/instruments/instrument.dart';
import '../../domain/models/dsp_enums.dart';
import '../../domain/models/musical_note.dart';
import '../../domain/models/note_print_options.dart';
import '../../domain/models/tuning_state.dart';
import '../../domain/stretch_tuning/stretch_tuning.dart';
import '../../domain/temperaments/predefined_temperament.dart';
import '../../domain/temperaments/temperament.dart';
import '../../domain/tuning/frequency_to_note_converter.dart';
import '../../dsp/pipeline/tuner_dsp_pipeline.dart';
import '../../l10n/app_localizations.dart';
import '../common/audio_error_banner.dart';
import '../plot/autocorrelation_plot.dart';
import '../plot/gesture_based_viewport.dart';
import '../plot/line_coordinates.dart';
import '../plot/oscilloscope_plot.dart';
import '../plot/plot_window_outline.dart';
import '../plot/spectrum_plot.dart';
import '../staff/note_staff.dart';
import '../staff/staff_models.dart';
import '../tuning/pitch_history.dart';
import '../tuning/pitch_history_state.dart';

/// Scientific analysis screen displaying synchronized FFT spectrum, autocorrelation,
/// log-frequency pitch history with interactive zooming, classical note staff, and WAV snapshot export.
class ScientificTunerScreen extends StatefulWidget {
  const ScientificTunerScreen({
    super.key,
    this.targetNote = const MusicalNote(base: BaseNote.a, octave: 4),
    this.currentNote,
    this.centsDeviation = 0.0,
    this.isChromatic = false,
    this.showStaffTargetNote = true,
    this.showStaffCurrentNote = true,
    this.targetFrequency = 440.0,
    this.referenceFrequency = 440.0,
    this.referenceNote = const MusicalNote(base: BaseNote.a, octave: 4),
    this.temperamentName = 'EDO 12',
    this.temperament,
    this.stretchTuningName,
    this.stretchTuning,
    this.pitchConverter,
    this.currentFrequency,
    this.tuningState = TuningState.inTune,
    this.toleranceInCents = 10,
    this.preferFlat = false,
    this.spectrumAmplitudes,
    this.correlationValues,
    this.waveformSnapshot,
    this.frequencyPlotData,
    this.harmonicFrequencies,
    this.estimatedInharmonicity = 0.0,
    this.pitchAlgorithm,
    this.estimateSource = PitchEstimateSource.selected,
    this.phaseRefined = false,
    this.correlationPlotData,
    this.correlationPlotDataYZeroPosition = 0.5,
    this.pitchHistoryState,
    this.waveWriterDuration = 1,
    this.canNavigateUp = false,
    this.currentInstrument,
    this.waveformStrokeWidth = 2.0,
    this.pitchHistoryNoteSpacing = 0.6,
    this.pitchHistoryExponentialScale = false,
    this.initialStaffClef = StaffClef.grand,
    this.initialKeySignature = 0,
    this.onStaffClefChanged,
    this.onKeySignatureChanged,
    this.notePrintOptions,
    this.frameSeq,
    this.sampleRate = 44100,
    this.pitchHistoryDuration,
    this.windowSize = 2048,
    this.overlap = 0.75,
    this.audioError,
    this.isHardwareMuted = false,
    this.sectionOrder = ScientificSection.values,
    this.enabledSections = const {
      ScientificSection.spectrum,
      ScientificSection.autocorrelation,
      ScientificSection.pitchHistory,
      ScientificSection.noteStaff,
    },
    this.onRetryAudio,
    this.onOpenAudioSettings,
    this.onNavigateUp,
    this.onOpenPreferences,
    this.onOpenInstrumentTunerMode,
    this.onOpenInstrumentList,
    this.onTogglePreferFlat,
    this.onOpenReferenceNote,
    this.onOpenTemperament,
    this.onOpenStretchTuning,
    this.onOpenAudioAnalysis,
    this.onExportWav,
    this.onShareWav,
  });

  final MusicalNote targetNote;
  final MusicalNote? currentNote;
  final double centsDeviation;
  final bool isChromatic;
  final bool showStaffTargetNote;
  final bool showStaffCurrentNote;
  final double targetFrequency;
  final double referenceFrequency;
  final MusicalNote referenceNote;
  final String temperamentName;
  final Temperament? temperament;
  final String? stretchTuningName;
  final StretchTuning? stretchTuning;
  final FrequencyToNoteConverter? pitchConverter;
  final double? currentFrequency;
  final TuningState tuningState;
  final int toleranceInCents;
  final bool preferFlat;
  final Instrument? currentInstrument;
  final double waveformStrokeWidth;
  final double pitchHistoryNoteSpacing;
  final bool pitchHistoryExponentialScale;

  final Float32List? spectrumAmplitudes;
  final Float32List? correlationValues;
  final Float32List? waveformSnapshot;
  final LineCoordinates? frequencyPlotData;
  final List<double>? harmonicFrequencies;
  final double estimatedInharmonicity;
  final PitchAlgorithm? pitchAlgorithm;
  final PitchEstimateSource estimateSource;
  final bool phaseRefined;

  String get pitchSourceLabel {
    final selected = switch (pitchAlgorithm) {
      PitchAlgorithm.mpm => 'MPM',
      PitchAlgorithm.twm => 'TWM',
      PitchAlgorithm.classic => 'Classic',
      PitchAlgorithm.hybridJacobsen => 'Hybrid',
      PitchAlgorithm.pyin => 'pYIN',
      null => '',
    };
    final source = switch (estimateSource) {
      PitchEstimateSource.selected => selected,
      PitchEstimateSource.mpmBassFallback => '$selected → MPM',
      PitchEstimateSource.twmOverride => '$selected → TWM',
      PitchEstimateSource.twmBlend => '$selected + TWM',
    };
    return phaseRefined ? '$source · phase' : source;
  }

  final LineCoordinates? correlationPlotData;
  final double correlationPlotDataYZeroPosition;
  final PitchHistoryState? pitchHistoryState;
  final int waveWriterDuration;

  final bool canNavigateUp;
  final StaffClef initialStaffClef;
  final int initialKeySignature;
  final ValueChanged<StaffClef>? onStaffClefChanged;
  final ValueChanged<int>? onKeySignatureChanged;
  final NotePrintOptions? notePrintOptions;
  final int? frameSeq;
  final int sampleRate;
  final double? pitchHistoryDuration;
  final int windowSize;
  final double overlap;
  final AudioSourceError? audioError;
  final bool isHardwareMuted;
  final List<ScientificSection> sectionOrder;
  final Set<ScientificSection> enabledSections;
  final VoidCallback? onRetryAudio;
  final VoidCallback? onOpenAudioSettings;
  final VoidCallback? onNavigateUp;
  final VoidCallback? onOpenPreferences;
  final VoidCallback? onOpenInstrumentTunerMode;
  final VoidCallback? onOpenInstrumentList;
  final VoidCallback? onTogglePreferFlat;
  final VoidCallback? onOpenReferenceNote;
  final VoidCallback? onOpenTemperament;
  final VoidCallback? onOpenStretchTuning;
  final VoidCallback? onOpenAudioAnalysis;
  final VoidCallback? onExportWav;
  final VoidCallback? onShareWav;

  @override
  State<ScientificTunerScreen> createState() => _ScientificTunerScreenState();
}

class _ScientificTunerScreenState extends State<ScientificTunerScreen> {
  late final GestureBasedViewPort _freqViewPort;
  late final GestureBasedViewPort _corrViewPort;
  late final GestureBasedViewPort _oscViewPort;
  bool _showOscilloscope = false;
  late final PitchHistoryState _historyState;
  late FrequencyToNoteConverter _cachedConverter;
  late StaffClef _staffClef;
  late int _keySignature;

  FrequencyToNoteConverter _buildConverter() {
    return widget.pitchConverter ??
        FrequencyToNoteConverter(
          referenceFrequency: widget.referenceFrequency,
          referenceNote: widget.referenceNote,
          referenceMidi: widget.referenceNote.midiNumber,
          temperament:
              widget.temperament ??
              PredefinedTemperaments.findByName(
                widget.temperamentName,
                rootNote: widget.referenceNote,
              ),
          stretchTuning: widget.stretchTuning,
          toleranceInCents: widget.toleranceInCents.toDouble(),
        );
  }

  int _resolveHistoryCapacity() {
    if (widget.pitchHistoryDuration == null) return 120;
    return PitchHistoryState.computePitchHistorySize(
      durationSeconds: widget.pitchHistoryDuration!,
      sampleRate: widget.sampleRate,
      windowSize: widget.windowSize,
      overlap: widget.overlap,
    ).clamp(2, 1000);
  }

  @override
  void initState() {
    super.initState();
    _freqViewPort = GestureBasedViewPort();
    _corrViewPort = GestureBasedViewPort();
    _oscViewPort = GestureBasedViewPort();
    _cachedConverter = _buildConverter();
    _historyState =
        widget.pitchHistoryState ??
        PitchHistoryState(capacity: _resolveHistoryCapacity());
    _staffClef = widget.initialStaffClef;
    _keySignature = widget.initialKeySignature;
    final initFreq = widget.currentFrequency;
    if (widget.pitchHistoryState == null &&
        initFreq != null &&
        initFreq > 0.0 &&
        initFreq.isFinite) {
      _historyState.addFrequency(initFreq);
    }
  }

  @override
  void didUpdateWidget(ScientificTunerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pitchConverter != oldWidget.pitchConverter ||
        widget.referenceFrequency != oldWidget.referenceFrequency ||
        widget.referenceNote != oldWidget.referenceNote ||
        widget.temperament != oldWidget.temperament ||
        widget.temperamentName != oldWidget.temperamentName ||
        widget.stretchTuning != oldWidget.stretchTuning ||
        widget.toleranceInCents != oldWidget.toleranceInCents) {
      _cachedConverter = _buildConverter();
    }
    if (widget.initialStaffClef != oldWidget.initialStaffClef) {
      _staffClef = widget.initialStaffClef;
    }
    if (widget.initialKeySignature != oldWidget.initialKeySignature) {
      _keySignature = widget.initialKeySignature;
    }

    if (widget.pitchHistoryState == null &&
        (oldWidget.pitchHistoryDuration != widget.pitchHistoryDuration ||
            oldWidget.sampleRate != widget.sampleRate ||
            oldWidget.windowSize != widget.windowSize ||
            oldWidget.overlap != widget.overlap)) {
      final newCap = _resolveHistoryCapacity();
      if (_historyState.capacity != newCap) {
        _historyState.resize(newCap);
      }
    }

    if (widget.pitchHistoryState == null) {
      final hasNewAudioFrame = widget.frameSeq != null
          ? widget.frameSeq != oldWidget.frameSeq
          : widget.currentFrequency != oldWidget.currentFrequency;
      final freq = widget.currentFrequency;
      if (hasNewAudioFrame && freq != null && freq > 0.0 && freq.isFinite) {
        _historyState.addFrequency(freq);
      }
    }
  }

  @override
  void dispose() {
    _freqViewPort.dispose();
    _corrViewPort.dispose();
    _oscViewPort.dispose();
    if (widget.pitchHistoryState == null) {
      _historyState.dispose();
    }
    super.dispose();
  }

  Widget _buildSectionCard({
    required String title,
    String? subtitle,
    required Widget child,
    required PlotWindowOutline outline,
  }) {
    final theme = Theme.of(context);
    final tunerColors = TunerColors.of(context);
    final compactHeight = MediaQuery.sizeOf(context).height < 400;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(outline.cornerRadius),
        border: Border.all(
          color: outline.color ?? theme.colorScheme.outlineVariant,
          width: outline.lineWidth,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 10.0,
              vertical: 4.0,
            ),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: compactHeight ? 1.4 : 10.0,
              child: Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        title,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(width: 4),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          subtitle,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: tunerColors.positive,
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
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _buildPitchSourceBadge(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final active =
        widget.currentFrequency != null && widget.currentFrequency! > 0;
    final refined =
        active && widget.estimateSource != PitchEstimateSource.selected;
    final containerColor = !active
        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.85)
        : refined
        ? colorScheme.tertiaryContainer
        : colorScheme.secondaryContainer;
    final foregroundColor = !active
        ? colorScheme.onSurfaceVariant
        : refined
        ? colorScheme.onTertiaryContainer
        : colorScheme.onSecondaryContainer;
    final dotColor = !active
        ? colorScheme.outline
        : refined
        ? colorScheme.tertiary
        : colorScheme.primary;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: ShapeDecoration(
        color: containerColor,
        shape: StadiumBorder(
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(
              alpha: active ? 0.35 : 0.5,
            ),
            width: 0.75,
          ),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 5),
          Text(
            widget.pitchSourceLabel,
            key: const ValueKey('pitch_estimate_source'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final orientation = MediaQuery.of(context).orientation;

    final outline = PlotWindowOutline(
      lineWidth: 1.0,
      cornerRadius: 8.0,
      color: theme.colorScheme.outlineVariant,
    );

    final l10n = AppLocalizations.of(context);
    final hasOverflowActions =
        widget.onOpenAudioAnalysis != null ||
        (widget.waveWriterDuration > 0 && widget.onExportWav != null) ||
        (widget.waveWriterDuration > 0 && widget.onShareWav != null);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n?.scientificTuner ?? 'Scientific Tuner',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            if (widget.pitchAlgorithm != null) ...[
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: _buildPitchSourceBadge(theme),
              ),
            ],
          ],
        ),
        leading: widget.canNavigateUp
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: widget.onNavigateUp,
              )
            : null,
        actions: [
          if (widget.audioError != null)
            AudioErrorActionButton(
              error: widget.audioError!,
              onRetry: widget.onRetryAudio,
              onOpenSettings: widget.onOpenAudioSettings,
            )
          else if (widget.isHardwareMuted)
            HardwareMutedActionButton(onRetry: widget.onRetryAudio),
          if (widget.onOpenInstrumentList != null)
            IconButton(
              icon: const Icon(Icons.queue_music),
              tooltip: l10n?.instruments ?? 'Instruments',
              onPressed: widget.onOpenInstrumentList,
            ),
          if (widget.onOpenInstrumentTunerMode != null)
            IconButton(
              icon: const Icon(Icons.tune),
              tooltip: l10n?.instrumentTuner ?? 'Instrument Tuner',
              onPressed: widget.onOpenInstrumentTunerMode,
            ),
          if (widget.onOpenPreferences != null)
            IconButton(
              icon: const Icon(Icons.settings),
              tooltip: l10n?.settings ?? 'Settings',
              onPressed: widget.onOpenPreferences,
            ),
          if (hasOverflowActions)
            PopupMenuButton<String>(
              key: const ValueKey('scientific_more_actions_button'),
              icon: const Icon(Icons.more_vert),
              onSelected: (value) {
                switch (value) {
                  case 'import':
                    widget.onOpenAudioAnalysis?.call();
                  case 'export':
                    widget.onExportWav?.call();
                  case 'share':
                    widget.onShareWav?.call();
                }
              },
              itemBuilder: (ctx) => [
                if (widget.onOpenAudioAnalysis != null)
                  PopupMenuItem<String>(
                    value: 'import',
                    child: ListTile(
                      leading: const Icon(Icons.audio_file_outlined),
                      title: Text(
                        l10n?.importAndAnalyzeAudio ?? 'Import & Analyze Audio',
                      ),
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                    ),
                  ),
                if (widget.waveWriterDuration > 0 && widget.onExportWav != null)
                  PopupMenuItem<String>(
                    value: 'export',
                    child: ListTile(
                      leading: const Icon(Icons.file_download_outlined),
                      title: Text(l10n?.exportWav ?? 'Export WAV snapshot'),
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                    ),
                  ),
                if (widget.waveWriterDuration > 0 && widget.onShareWav != null)
                  PopupMenuItem<String>(
                    key: const ValueKey('scientific_share_wav_button'),
                    value: 'share',
                    child: ListTile(
                      leading: const Icon(Icons.share_outlined),
                      title: Text(l10n?.shareFile ?? 'Share'),
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                    ),
                  ),
              ],
            ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
          child: orientation == Orientation.landscape
              ? _buildLandscapeLayout(outline)
              : _buildPortraitLayout(outline),
        ),
      ),
    );
  }

  Widget _buildSpectrumWidget({
    required AppLocalizations? l10n,
    required bool hasFreq,
    required double? currentFreq,
  }) {
    return SpectrumPlot(
      spectrum: widget.spectrumAmplitudes,
      sampleRate: widget.sampleRate,
      maxFrequency: 4000.0,
      currentFrequency: hasFreq ? currentFreq : null,
      targetFrequency: widget.targetFrequency,
      harmonicFrequencies: widget.harmonicFrequencies,
      lineWidth: widget.waveformStrokeWidth,
      gestureBasedViewPort: _freqViewPort,
      title: widget.estimatedInharmonicity > 1e-6
          ? '${l10n?.spectrum ?? 'Frequency Spectrum (FFT)'} · FS² · B=${widget.estimatedInharmonicity.toStringAsExponential(1)}'
          : '${l10n?.spectrum ?? 'Frequency Spectrum (FFT)'} · FS²',
    );
  }

  Widget _buildAutocorrelationWidget({required AppLocalizations? l10n}) {
    final theme = Theme.of(context);
    final plot = _showOscilloscope
        ? OscilloscopePlot(
            waveform: widget.waveformSnapshot,
            sampleRate: widget.sampleRate,
            maxDurationMs: 25.0,
            currentFrequency: widget.currentFrequency,
            lineWidth: widget.waveformStrokeWidth,
            gestureBasedViewPort: _oscViewPort,
            title: l10n?.oscilloscope ?? 'Oscilloscope',
          )
        : AutocorrelationPlot(
            correlation: widget.correlationValues,
            zeroPositionNormalized: widget.correlationPlotDataYZeroPosition,
            sampleRate: widget.sampleRate,
            maxLagMs: 40.0,
            currentFrequency: widget.currentFrequency,
            targetFrequency: widget.targetFrequency,
            lineWidth: widget.waveformStrokeWidth,
            gestureBasedViewPort: _corrViewPort,
            title: l10n?.autocorrelation ?? 'Autocorrelation R_xx(τ)',
          );

    return Stack(
      fit: StackFit.expand,
      children: [
        plot,
        Positioned(
          right: 6,
          bottom: 22,
          child: Tooltip(
            message: _showOscilloscope
                ? (l10n?.autocorrelation ?? 'Autocorrelation R_xx(τ)')
                : (l10n?.oscilloscope ?? 'Oscilloscope'),
            child: Material(
              color: theme.colorScheme.secondaryContainer.withValues(
                alpha: 0.85,
              ),
              borderRadius: BorderRadius.circular(14),
              child: InkWell(
                key: const ValueKey('scientific_oscilloscope_toggle'),
                borderRadius: BorderRadius.circular(14),
                onTap: () => setState(() {
                  _showOscilloscope = !_showOscilloscope;
                }),
                child: Padding(
                  padding: const EdgeInsets.all(5),
                  child: Icon(
                    _showOscilloscope ? Icons.graphic_eq : Icons.waves,
                    size: 15,
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<ScientificSection> get _orderedEnabledSections {
    final result = <ScientificSection>[];
    for (final section in widget.sectionOrder) {
      if (widget.enabledSections.contains(section) &&
          !result.contains(section)) {
        result.add(section);
      }
    }
    return result;
  }

  Widget _buildSectionPanel(
    ScientificSection section, {
    required PlotWindowOutline outline,
    required AppLocalizations? l10n,
    required ThemeData theme,
    required bool hasFreq,
    required double? currentFreq,
  }) {
    return switch (section) {
      ScientificSection.spectrum => _buildSpectrumWidget(
        l10n: l10n,
        hasFreq: hasFreq,
        currentFreq: currentFreq,
      ),
      ScientificSection.autocorrelation => _buildAutocorrelationWidget(
        l10n: l10n,
      ),
      ScientificSection.pitchHistory => _buildSectionCard(
        title: l10n?.pitchHistory ?? 'Pitch History',
        outline: outline,
        child: PitchHistory(
          state: _historyState,
          targetNote: widget.targetNote,
          targetFrequency: widget.targetFrequency,
          tuningState: widget.tuningState,
          toleranceInCents: widget.toleranceInCents,
          lineWidth: widget.waveformStrokeWidth,
          noteSpacing: widget.pitchHistoryNoteSpacing,
          exponentialScale: widget.pitchHistoryExponentialScale,
          preferSharp: !widget.preferFlat,
          notePrintOptions: widget.notePrintOptions,
          converter: _cachedConverter,
        ),
      ),
      ScientificSection.noteStaff => Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(outline.cornerRadius),
          border: Border.all(
            color: outline.color ?? theme.colorScheme.outlineVariant,
            width: outline.lineWidth,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: NoteStaff(
          targetNote: widget.targetNote,
          currentNote: widget.currentNote,
          centsDeviation: widget.centsDeviation,
          currentNoteDeviation:
              widget.currentFrequency != null && widget.currentNote != null
              ? _cachedConverter.centsDeviation(
                  widget.currentFrequency!,
                  _cachedConverter.noteToFrequency(widget.currentNote!),
                )
              : null,
          tuningState: widget.tuningState,
          showTargetNote: widget.showStaffTargetNote,
          showCurrentNote: widget.showStaffCurrentNote,
          isChromatic: widget.isChromatic,
          preferFlat: widget.preferFlat,
          notePrintOptions: widget.notePrintOptions,
          temperamentSize: _cachedConverter.temperament.size,
          staffClef: _staffClef,
          onStaffClefChanged: (clef) {
            setState(() {
              _staffClef = clef;
            });
            widget.onStaffClefChanged?.call(clef);
          },
          keySignature: _keySignature,
          onKeySignatureChanged: (sig) {
            setState(() {
              _keySignature = sig;
            });
            widget.onKeySignatureChanged?.call(sig);
          },
        ),
      ),
    };
  }

  Widget _buildEmptySectionsPlaceholder(
    ThemeData theme,
    AppLocalizations? l10n,
  ) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.visibility_off_outlined,
            size: 40,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            l10n?.scientificSectionsDesc ??
                'Enable or reorder panels in Scientific Tuner',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColumnOfSections(
    List<ScientificSection> sections, {
    required PlotWindowOutline outline,
    required AppLocalizations? l10n,
    required ThemeData theme,
    required bool hasFreq,
    required double? currentFreq,
    double? fixedStaffHeight,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < sections.length; i++) ...[
          if (i > 0) const SizedBox(height: 6.0),
          if (sections[i] == ScientificSection.noteStaff &&
              sections.length > 1 &&
              fixedStaffHeight != null)
            SizedBox(
              height: fixedStaffHeight,
              child: _buildSectionPanel(
                sections[i],
                outline: outline,
                l10n: l10n,
                theme: theme,
                hasFreq: hasFreq,
                currentFreq: currentFreq,
              ),
            )
          else
            Expanded(
              child: _buildSectionPanel(
                sections[i],
                outline: outline,
                l10n: l10n,
                theme: theme,
                hasFreq: hasFreq,
                currentFreq: currentFreq,
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildPortraitLayout(PlotWindowOutline outline) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currentFreq = widget.currentFrequency;
    final hasFreq = currentFreq != null && currentFreq > 0;
    final sections = _orderedEnabledSections;

    if (sections.isEmpty) {
      return _buildEmptySectionsPlaceholder(theme, l10n);
    }

    return LayoutBuilder(
      builder: (context, constraints) => _buildColumnOfSections(
        sections,
        outline: outline,
        l10n: l10n,
        theme: theme,
        hasFreq: hasFreq,
        currentFreq: currentFreq,
        fixedStaffHeight: (constraints.maxHeight * 0.25).clamp(110.0, 180.0),
      ),
    );
  }

  Widget _buildLandscapeLayout(PlotWindowOutline outline) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final currentFreq = widget.currentFrequency;
    final hasFreq = currentFreq != null && currentFreq > 0;
    final sections = _orderedEnabledSections;

    if (sections.isEmpty) {
      return _buildEmptySectionsPlaceholder(theme, l10n);
    }

    if (sections.length == 1) {
      return _buildSectionPanel(
        sections.first,
        outline: outline,
        l10n: l10n,
        theme: theme,
        hasFreq: hasFreq,
        currentFreq: currentFreq,
      );
    }

    final splitIndex = (sections.length / 2).ceil();
    final leftSections = sections.sublist(0, splitIndex);
    final rightSections = sections.sublist(splitIndex);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _buildColumnOfSections(
            leftSections,
            outline: outline,
            l10n: l10n,
            theme: theme,
            hasFreq: hasFreq,
            currentFreq: currentFreq,
          ),
        ),
        const SizedBox(width: 8.0),
        Expanded(
          child: _buildColumnOfSections(
            rightSections,
            outline: outline,
            l10n: l10n,
            theme: theme,
            hasFreq: hasFreq,
            currentFreq: currentFreq,
          ),
        ),
      ],
    );
  }
}
