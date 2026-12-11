import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../audio/audio_source_interface.dart';
import '../../domain/instruments/instrument.dart';
import '../../domain/instruments/predefined_instruments.dart';
import '../../domain/instruments/target_note_auto_detection.dart';
import '../../domain/models/musical_note.dart';
import '../../domain/models/note_print_options.dart';
import '../../domain/models/tuning_state.dart';
import '../../domain/stretch_tuning/stretch_tuning.dart';
import '../../domain/temperaments/custom_temperament.dart';
import '../../domain/temperaments/predefined_temperament.dart';
import '../../domain/temperaments/temperament.dart';
import '../../domain/tuning/frequency_to_note_converter.dart';
import '../../l10n/app_localizations.dart';
import '../common/audio_error_banner.dart';
import '../common/quick_settings_bar.dart';
import '../dialogs/reference_note_dialog.dart';
import '../dialogs/temperament_dialog.dart';
import '../instruments/string_with_info.dart';
import '../instruments/strings.dart';
import '../plot/plot_window_outline.dart';
import '../preferences/sub_setting_navigation.dart';
import '../staff/note_staff.dart';
import '../staff/staff_models.dart';
import '../tuning/pitch_history.dart';
import '../tuning/pitch_history_state.dart';
import '../widgets/tuning_indicator_banner.dart';

/// Main interactive Instrument Tuner screen.
///
/// 1:1 parity with Kotlin `de.moekadu.tuner.ui.screens.InstrumentTuner`.
/// Orchestrates:
/// - Active instrument selection and string configuration.
/// - Acoustic pitch tracking with automatic target note detection and hysteresis stabilization.
/// - Interactive fretboard strings view with manual string selection lock.
/// - High-precision PitchHistory graph with logarithmic scale, tolerance bounds, and silence break prevention.
/// - QuickSettingsBar with real-time modal sheets for 19 temperaments and reference frequency adjustments.
class InstrumentTunerScreen extends StatefulWidget {
  const InstrumentTunerScreen({
    super.key,
    this.initialInstrument = PredefinedInstruments.guitarStandard,
    this.initialTemperament,
    this.customTemperaments = const [],
    this.initialRootNote,
    this.initialReferenceNote = const MusicalNote(base: BaseNote.a, octave: 4),
    this.initialReferenceFrequency = 440.0,
    this.initialStretchTuningName,
    this.initialStretchTuning,
    this.initialPreferFlat = false,
    this.chromaticAsStaff = false,
    this.showStaffTargetNote = true,
    this.showStaffCurrentNote = true,
    this.initialStaffClef = StaffClef.grand,
    this.initialKeySignature = 0,
    this.onStaffClefChanged,
    this.onKeySignatureChanged,
    this.toleranceInCents = 5,
    this.waveformStrokeWidth = 2.0,
    this.pitchHistoryNoteSpacing = 0.6,
    this.pitchHistoryExponentialScale = false,
    this.currentFrequency,
    this.notePrintOptions,
    this.frameSeq,
    this.sampleRate = 44100,
    this.pitchHistoryDuration,
    this.windowSize = 2048,
    this.overlap = 0.75,
    this.audioError,
    this.isHardwareMuted = false,
    this.showQuickSettingsBar = true,
    this.onRetryAudio,
    this.onOpenAudioSettings,
    this.onOpenPreferences,
    this.onOpenInstrumentList,
    this.onOpenScientificMode,
    this.onOpenAudioAnalysis,
    this.onOpenStretchTuning,
    this.onTogglePreferFlat,
    this.onTemperamentChanged,
    this.onRootNoteChanged,
    this.onAddCustomTemperament,
    this.onUpdateCustomTemperament,
    this.onDeleteCustomTemperament,
    this.onReferenceNoteChanged,
  });

  final Instrument initialInstrument;
  final Temperament? initialTemperament;
  final List<Temperament> customTemperaments;
  final MusicalNote? initialRootNote;
  final MusicalNote initialReferenceNote;
  final double initialReferenceFrequency;
  final String? initialStretchTuningName;
  final StretchTuning? initialStretchTuning;
  final bool initialPreferFlat;
  final bool chromaticAsStaff;
  final bool showStaffTargetNote;
  final bool showStaffCurrentNote;
  final StaffClef initialStaffClef;
  final int initialKeySignature;
  final ValueChanged<StaffClef>? onStaffClefChanged;
  final ValueChanged<int>? onKeySignatureChanged;
  final int toleranceInCents;
  final double waveformStrokeWidth;
  final double pitchHistoryNoteSpacing;
  final bool pitchHistoryExponentialScale;
  final double? currentFrequency;
  final NotePrintOptions? notePrintOptions;
  final int? frameSeq;
  final int sampleRate;
  final double? pitchHistoryDuration;
  final int windowSize;
  final double overlap;
  final AudioSourceError? audioError;
  final bool isHardwareMuted;
  final bool showQuickSettingsBar;
  final VoidCallback? onRetryAudio;
  final VoidCallback? onOpenAudioSettings;

  final VoidCallback? onOpenPreferences;
  final VoidCallback? onOpenInstrumentList;
  final VoidCallback? onOpenScientificMode;
  final VoidCallback? onOpenAudioAnalysis;
  final VoidCallback? onOpenStretchTuning;
  final VoidCallback? onTogglePreferFlat;
  final ValueChanged<Temperament>? onTemperamentChanged;
  final ValueChanged<MusicalNote>? onRootNoteChanged;
  final ValueChanged<CustomTemperament>? onAddCustomTemperament;
  final ValueChanged<CustomTemperament>? onUpdateCustomTemperament;
  final ValueChanged<Temperament>? onDeleteCustomTemperament;
  final void Function(MusicalNote note, double frequency)?
  onReferenceNoteChanged;

  @override
  State<InstrumentTunerScreen> createState() => _InstrumentTunerScreenState();
}

class _InstrumentTunerScreenState extends State<InstrumentTunerScreen> {
  late Instrument _currentInstrument;
  late Temperament _currentTemperament;
  late MusicalNote _referenceNote;
  late double _referenceFrequency;
  late bool _preferFlat;
  String? _stretchTuningName;

  late final PitchHistoryState _pitchHistoryState;
  late FrequencyToNoteConverter _pitchConverter;
  late TargetNoteAutoDetection _targetDetector;
  final ValueNotifier<double?> _liveFrequencyNotifier = ValueNotifier<double?>(
    null,
  );

  // Selected or detected target note
  bool _isLocked = false;
  int? _lockedStringKey;
  MusicalNote? _targetNote;
  MusicalNote? _detectedNote;
  double _targetFrequency = 440.0;
  double _deviationCents = 0.0;
  TuningState _tuningState = TuningState.unknown;
  late StaffClef _staffClef;
  late int _keySignature;

  int _resolveHistoryCapacity() {
    if (widget.pitchHistoryDuration == null) return 80;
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
    _currentInstrument = widget.initialInstrument;
    _currentTemperament =
        widget.initialTemperament ?? PredefinedTemperaments.edo12();
    _referenceNote = widget.initialReferenceNote;
    _referenceFrequency = widget.initialReferenceFrequency;
    _stretchTuningName = widget.initialStretchTuningName;
    _preferFlat = widget.initialPreferFlat;
    _staffClef = widget.initialStaffClef;
    _keySignature = widget.initialKeySignature;

    _pitchHistoryState = PitchHistoryState(capacity: _resolveHistoryCapacity());
    _rebuildPitchConverter();
    _initTargetNote();
    if (widget.currentFrequency != null) {
      _applyPitchSample(widget.currentFrequency);
    }
  }

  @override
  void didUpdateWidget(InstrumentTunerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    var needsConverterRebuild = false;

    if (oldWidget.initialInstrument != widget.initialInstrument) {
      _currentInstrument = widget.initialInstrument;
      _isLocked = false;
      _lockedStringKey = null;
      needsConverterRebuild = true;
    }
    if (oldWidget.initialTemperament != widget.initialTemperament &&
        widget.initialTemperament != null) {
      _currentTemperament = widget.initialTemperament!;
      needsConverterRebuild = true;
    }
    if (oldWidget.initialReferenceFrequency !=
            widget.initialReferenceFrequency ||
        oldWidget.initialReferenceNote != widget.initialReferenceNote) {
      _referenceFrequency = widget.initialReferenceFrequency;
      _referenceNote = widget.initialReferenceNote;
      needsConverterRebuild = true;
    }
    if (oldWidget.initialStretchTuning != widget.initialStretchTuning) {
      needsConverterRebuild = true;
    }
    if (oldWidget.toleranceInCents != widget.toleranceInCents) {
      needsConverterRebuild = true;
    }
    if (oldWidget.initialStretchTuningName != widget.initialStretchTuningName) {
      _stretchTuningName = widget.initialStretchTuningName;
    }
    if (oldWidget.initialPreferFlat != widget.initialPreferFlat) {
      _preferFlat = widget.initialPreferFlat;
      needsConverterRebuild = true;
    }
    if (oldWidget.initialStaffClef != widget.initialStaffClef) {
      _staffClef = widget.initialStaffClef;
    }
    if (oldWidget.initialKeySignature != widget.initialKeySignature) {
      _keySignature = widget.initialKeySignature;
    }

    if (oldWidget.pitchHistoryDuration != widget.pitchHistoryDuration ||
        oldWidget.sampleRate != widget.sampleRate ||
        oldWidget.windowSize != widget.windowSize ||
        oldWidget.overlap != widget.overlap) {
      final newCap = _resolveHistoryCapacity();
      if (_pitchHistoryState.capacity != newCap) {
        _pitchHistoryState.resize(newCap);
      }
    }

    if (needsConverterRebuild) {
      _rebuildPitchConverter();
      if (oldWidget.initialInstrument != widget.initialInstrument) {
        _initTargetNote();
      } else if (_targetNote != null) {
        _targetFrequency = _pitchConverter.noteToFrequency(_targetNote!);
      }
    }

    final hasNewAudioFrame = widget.frameSeq != null
        ? widget.frameSeq != oldWidget.frameSeq
        : widget.currentFrequency != oldWidget.currentFrequency;
    if (hasNewAudioFrame) {
      _liveFrequencyNotifier.value = widget.currentFrequency;
      _applyPitchSample(widget.currentFrequency);
    }
  }

  @override
  void dispose() {
    _liveFrequencyNotifier.dispose();
    super.dispose();
  }

  void _rebuildPitchConverter() {
    _pitchConverter = FrequencyToNoteConverter(
      referenceFrequency: _referenceFrequency,
      referenceMidi: _referenceNote.midiNumber,
      referenceNote: _referenceNote,
      temperament: _currentTemperament,
      stretchTuning: widget.initialStretchTuning,
      toleranceInCents: widget.toleranceInCents.toDouble(),
    );
    final detectorInstrument =
        (_currentInstrument.isChromatic || _currentInstrument.strings.isEmpty)
        ? null
        : _currentInstrument;
    _targetDetector = TargetNoteAutoDetection(
      scaleFrequencies: _pitchConverter.scaleFrequencies,
      instrument: detectorInstrument,
      toleranceInCents: widget.toleranceInCents.toDouble(),
      referenceMidi: _referenceNote.midiNumber,
      noteResolver: (idx) =>
          _pitchConverter.getNoteOfIndex(idx, preferSharp: !_preferFlat),
      indexResolver: (n) => _pitchConverter.getNoteIndex(n),
    );
  }

  void _initTargetNote() {
    if (_currentInstrument.strings.isNotEmpty) {
      _targetNote = _currentInstrument.strings.first;
      _targetFrequency = _pitchConverter.noteToFrequency(_targetNote!);
    } else {
      _targetNote = _referenceNote;
      _targetFrequency = _referenceFrequency;
    }
  }

  List<StringWithInfo> get _currentStringInfos {
    final list = <StringWithInfo>[];
    for (int i = 0; i < _currentInstrument.strings.length; i++) {
      list.add(StringWithInfo(key: i, note: _currentInstrument.strings[i]));
    }
    return list;
  }

  void _applyPitchSample(double? frequency) {
    if (frequency != null && frequency > 0.0 && frequency.isFinite) {
      _pitchHistoryState.addFrequency(frequency);
      final liveAssessment = _pitchConverter.evaluatePitch(
        frequency,
        previousTarget: _targetNote,
        preferSharp: !_preferFlat,
      );
      _detectedNote = liveAssessment.target.note;

      if (_isLocked) {
        final cents = _pitchConverter.centsDeviation(
          frequency,
          _targetFrequency,
        );
        _deviationCents = cents;
        _tuningState = _pitchConverter.determineTuningState(cents);
      } else {
        final detected = _targetDetector.detect(frequency, _targetNote);
        if (detected != null) {
          _targetNote = detected;
          _targetFrequency = _pitchConverter.noteToFrequency(detected);
          _deviationCents = _pitchConverter.centsDeviation(
            frequency,
            _targetFrequency,
          );
          _tuningState = _pitchConverter.determineTuningState(_deviationCents);
        } else {
          _targetNote = liveAssessment.target.note;
          _targetFrequency = liveAssessment.target.frequency;
          _deviationCents = liveAssessment.centsDeviation;
          _tuningState = liveAssessment.tuningState;
        }
      }
    } else {
      // No sound detected: do not advance pitch history timeline; keep last point and turn inactive (gray).
      _detectedNote = null;
      _tuningState = TuningState.unknown;
      _deviationCents = 0.0;
    }
  }

  /// Feeds a new acoustic frequency sample into the tuner engine.
  void feedPitch(double? frequency) {
    if (!mounted) return;
    setState(() {
      _applyPitchSample(frequency);
    });
  }

  void _onStringClicked(int key, MusicalNote note) {
    setState(() {
      if (_isLocked && _lockedStringKey == key) {
        // Unlock
        _isLocked = false;
        _lockedStringKey = null;
      } else {
        // Lock to clicked string
        _isLocked = true;
        _lockedStringKey = key;
        _targetNote = note;
        _targetFrequency = _pitchConverter.noteToFrequency(note);
        final latest = _pitchHistoryState.latestFrequency;
        if (latest != null && latest > 0) {
          _deviationCents = _pitchConverter.centsDeviation(
            latest,
            _targetFrequency,
          );
          _tuningState = _pitchConverter.determineTuningState(_deviationCents);
        }
      }
    });
  }

  void _toggleLock() {
    setState(() {
      if (_isLocked) {
        _isLocked = false;
        _lockedStringKey = null;
      } else {
        _isLocked = true;
        if (_currentInstrument.strings.isNotEmpty) {
          final idx = _targetNote != null
              ? _currentInstrument.strings.indexOf(_targetNote!)
              : -1;
          if (idx != -1) {
            _lockedStringKey = idx;
          } else {
            _lockedStringKey = 0;
            _targetNote = _currentInstrument.strings.first;
            _targetFrequency = _pitchConverter.noteToFrequency(_targetNote!);
          }
        } else {
          _lockedStringKey = null;
          _targetNote ??= _referenceNote;
          _targetFrequency = _pitchConverter.noteToFrequency(_targetNote!);
        }
      }
    });
  }

  void _showReferenceNoteDialog() {
    openSubSetting(
      context,
      builder: (asPage) => ReferenceNoteDialog(
        asPage: asPage,
        initialNote: _referenceNote,
        initialFrequency: _referenceFrequency,
        detectedFrequency:
            widget.currentFrequency ?? _pitchHistoryState.latestFrequency,
        detectedFrequencyListenable: _liveFrequencyNotifier,
        preferFlat: _preferFlat,
        notePrintOptions: widget.notePrintOptions ?? const NotePrintOptions(),
        temperament: _currentTemperament,
        onConfirm: (note, frequency) {
          setState(() {
            _referenceNote = note;
            _referenceFrequency = frequency;
            _rebuildPitchConverter();
            if (!_isLocked) {
              _initTargetNote();
            } else {
              _targetFrequency = _pitchConverter.noteToFrequency(_targetNote!);
            }
          });
          widget.onReferenceNoteChanged?.call(note, frequency);
        },
      ),
    );
  }

  void _showTemperamentDialog() {
    showDialog<void>(
      context: context,
      builder: (_) => TemperamentDialog(
        selectedTemperament: _currentTemperament,
        customTemperaments: widget.customTemperaments,
        rootNote: widget.initialRootNote ?? _currentTemperament.rootNote,
        notePrintOptions: widget.notePrintOptions ?? const NotePrintOptions(),
        preferFlat: _preferFlat,
        onSelectTemperament: (temp) {
          setState(() {
            _currentTemperament = temp;
            _rebuildPitchConverter();
            if (_targetNote != null) {
              _targetFrequency = _pitchConverter.noteToFrequency(_targetNote!);
            }
          });
          widget.onTemperamentChanged?.call(temp);
        },
        onRootNoteChanged: (root) {
          setState(() {
            _currentTemperament = _currentTemperament.withRootNote(root);
            _rebuildPitchConverter();
            if (_targetNote != null) {
              _targetFrequency = _pitchConverter.noteToFrequency(_targetNote!);
            }
          });
          widget.onRootNoteChanged?.call(root);
        },
        onAddCustomTemperament: widget.onAddCustomTemperament,
        onUpdateCustomTemperament: widget.onUpdateCustomTemperament,
        onDeleteCustomTemperament: widget.onDeleteCustomTemperament,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = _currentStringInfos;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.appName ?? 'Tuner'),
        actions: [
          if (widget.audioError != null)
            AudioErrorActionButton(
              error: widget.audioError!,
              onRetry: widget.onRetryAudio,
              onOpenSettings: widget.onOpenAudioSettings,
            )
          else if (widget.isHardwareMuted)
            HardwareMutedActionButton(onRetry: widget.onRetryAudio),
          if (widget.onOpenAudioAnalysis != null)
            IconButton(
              icon: const Icon(Icons.audio_file_outlined),
              tooltip: l10n?.importAndAnalyzeAudio ?? 'Import & Analyze Audio',
              onPressed: widget.onOpenAudioAnalysis,
            ),
          if (widget.onOpenScientificMode != null)
            IconButton(
              icon: const Icon(Icons.analytics_outlined),
              tooltip: l10n?.scientificTuner ?? 'Scientific Mode',
              onPressed: widget.onOpenScientificMode,
            ),
          if (widget.onOpenPreferences != null)
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              tooltip: l10n?.settings ?? 'Settings',
              onPressed: widget.onOpenPreferences,
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final orientation = MediaQuery.orientationOf(context);
                  final useSplitLandscape =
                      orientation == Orientation.landscape &&
                      constraints.maxWidth >= 600 &&
                      constraints.maxHeight >= 420;

                  final bannerWidget = TuningIndicatorBanner(
                    targetNote: _targetNote ?? _referenceNote,
                    targetFrequency: _targetFrequency,
                    measuredFrequency: _pitchHistoryState.latestFrequency,
                    tuningState: _tuningState,
                    deviationCents: _deviationCents,
                    toleranceInCents: widget.toleranceInCents,
                    isLocked: _isLocked,
                    onToggleLock: _toggleLock,
                    onSelectInstrument: widget.onOpenInstrumentList,
                    currentInstrumentName: _currentInstrument.name,
                    currentInstrumentIcon: _currentInstrument.icon,
                    notePrintOptions: widget.notePrintOptions,
                    preferFlat: _preferFlat,
                  );

                  final uniqueNoteCount = strings
                      .map((s) => s.note)
                      .toSet()
                      .length;
                  final showSidebarIcons =
                      strings.length > 6 || uniqueNoteCount < strings.length;

                  final stringsPanel = SizedBox(
                    width: showSidebarIcons ? 98.0 : 76.0,
                    child: Strings(
                      strings: strings,
                      highlightedNoteKey: _lockedStringKey,
                      highlightedNote: _targetNote,
                      tuningState: _tuningState,
                      onStringClicked: _onStringClicked,
                      sidebarPosition: showSidebarIcons
                          ? StringsSidebarPosition.end
                          : StringsSidebarPosition.none,
                      sidebarWidth: 26.0,
                      notePrintOptions: widget.notePrintOptions,
                      preferFlat: _preferFlat,
                      outline: PlotWindowOutline(
                        color: theme.colorScheme.outlineVariant,
                        cornerRadius: 12.0,
                      ),
                    ),
                  );

                  final pitchHistoryPanel = PitchHistory(
                    state: _pitchHistoryState,
                    targetNote: _targetNote ?? _referenceNote,
                    targetFrequency: _targetFrequency,
                    tuningState: _tuningState,
                    toleranceInCents: widget.toleranceInCents,
                    preferSharp: !_preferFlat,
                    notePrintOptions: widget.notePrintOptions,
                    converter: _pitchConverter,
                    lineWidth: widget.waveformStrokeWidth,
                    noteSpacing: widget.pitchHistoryNoteSpacing,
                    exponentialScale: widget.pitchHistoryExponentialScale,
                    plotWindowOutline: PlotWindowOutline(
                      color: theme.colorScheme.outlineVariant,
                      cornerRadius: 12.0,
                    ),
                  );

                  final isChromaticMode =
                      _currentInstrument.isChromatic ||
                      _currentInstrument.strings.isEmpty;
                  final showChromaticStaff =
                      widget.chromaticAsStaff && isChromaticMode;
                  final staffPanel = showChromaticStaff
                      ? NoteStaff(
                          targetNote: _targetNote ?? _referenceNote,
                          currentNote: _detectedNote,
                          centsDeviation: _deviationCents,
                          tuningState: _tuningState,
                          showTargetNote: widget.showStaffTargetNote,
                          showCurrentNote: widget.showStaffCurrentNote,
                          isChromatic: !_isLocked,
                          preferFlat: _preferFlat,
                          notePrintOptions: widget.notePrintOptions,
                          temperamentSize: _currentTemperament.size,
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
                        )
                      : null;

                  if (useSplitLandscape) {
                    final leftWidth = math.min(
                      constraints.maxWidth * 0.44,
                      380.0,
                    );
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 8.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(
                            width: leftWidth,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                bannerWidget,
                                if (strings.isNotEmpty) ...[
                                  const SizedBox(height: 8.0),
                                  Expanded(child: stringsPanel),
                                ] else if (staffPanel != null) ...[
                                  const SizedBox(height: 8.0),
                                  Expanded(child: staffPanel),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 12.0),
                          Expanded(child: pitchHistoryPanel),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: [
                      bannerWidget,
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            16.0,
                            8.0,
                            16.0,
                            8.0,
                          ),
                          child: staffPanel != null
                              ? Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(flex: 5, child: staffPanel),
                                    const SizedBox(height: 8.0),
                                    Expanded(flex: 5, child: pitchHistoryPanel),
                                  ],
                                )
                              : Row(
                                  children: [
                                    if (strings.isNotEmpty) ...[
                                      stringsPanel,
                                      const SizedBox(width: 8.0),
                                    ],
                                    Expanded(child: pitchHistoryPanel),
                                  ],
                                ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),

      // 4. Bottom Acoustic QuickSettingsBar
      bottomNavigationBar: widget.showQuickSettingsBar
          ? QuickSettingsBar(
              referenceNote: _referenceNote,
              referenceFrequency: _referenceFrequency,
              temperamentName: _currentTemperament.abbreviation.isNotEmpty
                  ? _currentTemperament.abbreviation
                  : _currentTemperament.name,
              preferFlat: _preferFlat,
              stretchTuningName: _stretchTuningName,
              notePrintOptions: widget.notePrintOptions,
              onReferenceNoteClicked: _showReferenceNoteDialog,
              onTemperamentClicked: _showTemperamentDialog,
              onStretchTuningClicked: widget.onOpenStretchTuning,
              onSharpFlatClicked: () {
                if (widget.onTogglePreferFlat != null) {
                  widget.onTogglePreferFlat!();
                } else {
                  setState(() {
                    _preferFlat = !_preferFlat;
                  });
                }
              },
            )
          : null,
    );
  }
}
