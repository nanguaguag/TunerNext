import 'package:flutter/material.dart';

import '../../audio/audio_source_interface.dart';
import '../../domain/instruments/instrument.dart';
import '../../domain/instruments/predefined_instruments.dart';
import '../../domain/models/musical_note.dart';
import '../../domain/models/note_print_options.dart';
import '../../domain/models/tuning_state.dart';
import '../../domain/stretch_tuning/stretch_tuning.dart';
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
    this.initialReferenceNote = const MusicalNote(base: BaseNote.a, octave: 4),
    this.initialReferenceFrequency = 440.0,
    this.initialStretchTuningName,
    this.initialStretchTuning,
    this.initialPreferFlat = false,
    this.waveformStrokeWidth = 2.0,
    this.currentFrequency,
    this.notePrintOptions,
    this.audioError,
    this.onRetryAudio,
    this.onOpenPreferences,
    this.onOpenInstrumentList,
    this.onOpenScientificMode,
    this.onOpenAudioAnalysis,
    this.onOpenStretchTuning,
    this.onTogglePreferFlat,
    this.onTemperamentChanged,
    this.onReferenceNoteChanged,
  });

  final Instrument initialInstrument;
  final Temperament? initialTemperament;
  final MusicalNote initialReferenceNote;
  final double initialReferenceFrequency;
  final String? initialStretchTuningName;
  final StretchTuning? initialStretchTuning;
  final bool initialPreferFlat;
  final double waveformStrokeWidth;
  final double? currentFrequency;
  final NotePrintOptions? notePrintOptions;
  final AudioSourceError? audioError;
  final VoidCallback? onRetryAudio;

  final VoidCallback? onOpenPreferences;
  final VoidCallback? onOpenInstrumentList;
  final VoidCallback? onOpenScientificMode;
  final VoidCallback? onOpenAudioAnalysis;
  final VoidCallback? onOpenStretchTuning;
  final VoidCallback? onTogglePreferFlat;
  final ValueChanged<Temperament>? onTemperamentChanged;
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

  // Selected or detected target note
  int? _lockedStringKey;
  MusicalNote? _targetNote;
  double _targetFrequency = 440.0;
  double _deviationCents = 0.0;
  TuningState _tuningState = TuningState.unknown;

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

    _pitchHistoryState = PitchHistoryState(capacity: 80);
    _rebuildPitchConverter();
    _initTargetNote();
  }

  @override
  void didUpdateWidget(InstrumentTunerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialInstrument != widget.initialInstrument) {
      _currentInstrument = widget.initialInstrument;
      _initTargetNote();
    }
    if (oldWidget.initialTemperament != widget.initialTemperament &&
        widget.initialTemperament != null) {
      _currentTemperament = widget.initialTemperament!;
      _rebuildPitchConverter();
      if (_targetNote != null) {
        _targetFrequency = _pitchConverter.noteToFrequency(_targetNote!);
      }
    }
    if (oldWidget.initialReferenceFrequency !=
            widget.initialReferenceFrequency ||
        oldWidget.initialReferenceNote != widget.initialReferenceNote) {
      _referenceFrequency = widget.initialReferenceFrequency;
      _referenceNote = widget.initialReferenceNote;
      _rebuildPitchConverter();
      if (_targetNote != null) {
        _targetFrequency = _pitchConverter.noteToFrequency(_targetNote!);
      }
    }
    if (oldWidget.initialStretchTuning != widget.initialStretchTuning) {
      _rebuildPitchConverter();
      if (_targetNote != null) {
        _targetFrequency = _pitchConverter.noteToFrequency(_targetNote!);
      }
    }
    if (oldWidget.initialStretchTuningName != widget.initialStretchTuningName) {
      _stretchTuningName = widget.initialStretchTuningName;
    }
    if (oldWidget.initialPreferFlat != widget.initialPreferFlat) {
      _preferFlat = widget.initialPreferFlat;
    }
    feedPitch(widget.currentFrequency);
  }

  void _rebuildPitchConverter() {
    _pitchConverter = FrequencyToNoteConverter(
      referenceFrequency: _referenceFrequency,
      referenceMidi: _referenceNote.midiNumber,
      referenceNote: _referenceNote,
      temperament: _currentTemperament,
      stretchTuning: widget.initialStretchTuning,
      toleranceInCents: 5.0,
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

  /// Feeds a new acoustic frequency sample into the tuner engine.
  void feedPitch(double? frequency) {
    if (!mounted) return;

    if (frequency != null && frequency > 0.0 && !frequency.isNaN) {
      _pitchHistoryState.addFrequency(frequency);

      if (_lockedStringKey != null) {
        // Manual lock mode
        final cents = _pitchConverter.centsDeviation(
          frequency,
          _targetFrequency,
        );
        final state = _pitchConverter.determineTuningState(cents);
        setState(() {
          _deviationCents = cents;
          _tuningState = state;
        });
      } else {
        // Automatic tracking mode with hysteresis
        final assessment = _pitchConverter.evaluatePitch(
          frequency,
          previousTarget: _targetNote,
          preferSharp: !_preferFlat,
        );
        setState(() {
          _targetNote = assessment.target.note;
          _targetFrequency = assessment.target.frequency;
          _deviationCents = assessment.centsDeviation;
          _tuningState = assessment.tuningState;
        });
      }
    } else {
      // Unvoiced/silent frame: insert mute gap so history timeline advances and lines break cleanly
      _pitchHistoryState.addFrequency(null);
      if (_tuningState != TuningState.unknown) {
        setState(() {
          _tuningState = TuningState.unknown;
          _deviationCents = 0.0;
        });
      }
    }
  }

  void _onStringClicked(int key, MusicalNote note) {
    setState(() {
      if (_lockedStringKey == key) {
        // Unlock
        _lockedStringKey = null;
      } else {
        // Lock to clicked string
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
      if (_lockedStringKey != null) {
        _lockedStringKey = null;
      } else if (_targetNote != null) {
        final idx = _currentInstrument.strings.indexOf(_targetNote!);
        if (idx != -1) {
          _lockedStringKey = idx;
        } else if (_currentInstrument.strings.isNotEmpty) {
          _lockedStringKey = 0;
          _targetNote = _currentInstrument.strings.first;
          _targetFrequency = _pitchConverter.noteToFrequency(_targetNote!);
        }
      }
    });
  }

  void _showReferenceNoteDialog() {
    showDialog(
      context: context,
      builder: (_) => ReferenceNoteDialog(
        initialNote: _referenceNote,
        initialFrequency: _referenceFrequency,
        detectedFrequency: _pitchHistoryState.latestFrequency,
        onConfirm: (note, frequency) {
          setState(() {
            _referenceNote = note;
            _referenceFrequency = frequency;
            _rebuildPitchConverter();
            if (_lockedStringKey == null) {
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
    showDialog(
      context: context,
      builder: (_) => TemperamentDialog(
        selectedTemperament: _currentTemperament,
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
          if (widget.onOpenAudioAnalysis != null)
            IconButton(
              icon: const Icon(Icons.audio_file_outlined),
              tooltip: 'Import & Analyze Audio',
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
            if (widget.audioError != null)
              AudioErrorBanner(
                error: widget.audioError!,
                onRetry: widget.onRetryAudio,
              ),

            // 1. Top Status & Cent Deviation Banner
            TuningIndicatorBanner(
              targetNote: _targetNote ?? _referenceNote,
              targetFrequency: _targetFrequency,
              measuredFrequency: _pitchHistoryState.latestFrequency,
              tuningState: _tuningState,
              deviationCents: _deviationCents,
              isLocked: _lockedStringKey != null,
              onToggleLock: _toggleLock,
              onSelectInstrument: widget.onOpenInstrumentList,
              currentInstrumentName: _currentInstrument.name,
              currentInstrumentIcon: _currentInstrument.icon,
              notePrintOptions: widget.notePrintOptions,
              preferFlat: _preferFlat,
            ),

            // 2. Main Tuner Viewport: Strings Sidebar + Pitch History Canvas
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 8.0),
                child: Row(
                  children: [
                    // Physical Strings Sidebar (if instrument has strings)
                    if (strings.isNotEmpty) ...[
                      SizedBox(
                        width: 76.0,
                        child: Strings(
                          strings: strings,
                          highlightedNoteKey: _lockedStringKey,
                          highlightedNote: _targetNote,
                          tuningState: _tuningState,
                          onStringClicked: _onStringClicked,
                          sidebarPosition: StringsSidebarPosition.none,
                          notePrintOptions: widget.notePrintOptions,
                          preferFlat: _preferFlat,
                          outline: PlotWindowOutline(
                            color: theme.colorScheme.outlineVariant,
                            cornerRadius: 12.0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8.0),
                    ],

                    // Real-time Pitch History Custom Canvas
                    Expanded(
                      child: PitchHistory(
                        state: _pitchHistoryState,
                        targetNote: _targetNote ?? _referenceNote,
                        targetFrequency: _targetFrequency,
                        tuningState: _tuningState,
                        toleranceInCents: 5,
                        preferSharp: !_preferFlat,
                        notePrintOptions: widget.notePrintOptions,
                        converter: _pitchConverter,
                        lineWidth: widget.waveformStrokeWidth,
                        plotWindowOutline: PlotWindowOutline(
                          color: theme.colorScheme.outlineVariant,
                          cornerRadius: 12.0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      // 4. Bottom Acoustic QuickSettingsBar
      bottomNavigationBar: QuickSettingsBar(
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
      ),
    );
  }
}
