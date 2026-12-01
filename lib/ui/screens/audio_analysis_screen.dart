import 'dart:async';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../../audio/audio_file_loader.dart';
import '../../domain/instruments/instrument.dart';
import '../../domain/instruments/predefined_instruments.dart';
import '../../domain/instruments/target_note_auto_detection.dart';
import '../../domain/models/dsp_enums.dart';
import '../../domain/models/musical_note.dart';
import '../../domain/models/note_print_options.dart';
import '../../domain/models/tuning_state.dart';
import '../../domain/stretch_tuning/stretch_tuning.dart';
import '../../domain/temperaments/predefined_temperament.dart';
import '../../domain/temperaments/temperament.dart';
import '../../domain/tuning/frequency_to_note_converter.dart';
import '../../dsp/analysis/offline_audio_analyzer.dart';
import '../../l10n/app_localizations.dart';
import '../instruments/instruments_screen.dart';
import '../instruments/string_with_info.dart';
import '../instruments/strings.dart';
import '../plot/plot_window_outline.dart';
import '../plot/static_pitch_timeline_plot.dart';
import '../widgets/tuning_indicator_banner.dart';

/// Screen providing offline playback and static inspection of an imported audio track.
/// Matches the main screen layout (Tuning banner on top, strings on sidebar, static pitch plot in center),
/// with an interactive scrubber slider and playback controls at the bottom.
class AudioAnalysisScreen extends StatefulWidget {
  const AudioAnalysisScreen({
    super.key,
    required this.analysisResult,
    required this.fileName,
    this.decodedAudio,
    this.audioPath,
    this.initialInstrument,
    this.customInstruments = const [],
    this.temperament,
    this.referenceFrequency = 440.0,
    this.referenceNote = const MusicalNote(base: BaseNote.a, octave: 4),
    this.stretchTuning,
    this.toleranceInCents = 10,
    this.preferFlat = false,
    this.notePrintOptions,
    this.windowSize = 2048,
    this.stride = 512,
    this.windowingFunction = WindowingFunction.hanning,
    this.sensitivity = 70,
    this.smootherOrder = 3,
    this.numFaultyValues = 3,
    this.onSelectNewFile,
    this.onReanalyzeWithConfig,
    this.mpmCutoffClarity = 0.45,
    this.mpmPeakThresholdRatio = 0.85,
    this.twmMaxHarmonics = 10,
    this.twmInharmonicity = 0.0,
    this.twmMaxMismatchError = 0.40,
    this.useMedianFilter = true,
    this.useOctaveJumpGate = true,
  });

  final OfflineAnalysisResult analysisResult;
  final String fileName;
  final DecodedAudio? decodedAudio;
  final String? audioPath;
  final Instrument? initialInstrument;
  final List<Instrument> customInstruments;
  final Temperament? temperament;
  final double referenceFrequency;
  final MusicalNote referenceNote;
  final StretchTuning? stretchTuning;
  final int toleranceInCents;
  final bool preferFlat;
  final NotePrintOptions? notePrintOptions;
  final int windowSize;
  final int stride;
  final WindowingFunction windowingFunction;
  final int sensitivity;
  final int smootherOrder;
  final int numFaultyValues;
  final VoidCallback? onSelectNewFile;
  final void Function(
    PitchAlgorithm algorithm,
    AcousticWeightingMode weighting,
  )?
  onReanalyzeWithConfig;
  final double mpmCutoffClarity;
  final double mpmPeakThresholdRatio;
  final int twmMaxHarmonics;
  final double twmInharmonicity;
  final double twmMaxMismatchError;
  final bool useMedianFilter;
  final bool useOctaveJumpGate;

  @override
  State<AudioAnalysisScreen> createState() => _AudioAnalysisScreenState();
}

class _AudioAnalysisScreenState extends State<AudioAnalysisScreen> {
  late OfflineAnalysisResult _result;
  late Instrument _currentInstrument;
  late FrequencyToNoteConverter _pitchConverter;
  late TargetNoteAutoDetection _targetDetector;

  double _currentTime = 0.0;
  bool _isPlaying = false;
  bool _isMuted = false;
  bool _isAnalyzing = false;
  OfflineAnalysisCancellation? _analysisCancellation;
  bool _playerSourceReady = false;
  Timer? _playbackTimer;
  AudioPlayer? _audioPlayer;
  StreamSubscription? _posSub;
  StreamSubscription? _playerCompleteSub;
  bool _isSeeking = false;
  double? _pendingSeekTime;

  int? _lockedStringKey;
  MusicalNote _targetNote = const MusicalNote(base: BaseNote.a, octave: 4);
  double _targetFrequency = 440.0;
  double _measuredFrequency = 0.0;
  double _deviationCents = 0.0;
  TuningState _tuningState = TuningState.unknown;

  late PitchAlgorithm _selectedAlgorithm;
  late AcousticWeightingMode _selectedWeighting;

  void _rebuildDetectors() {
    _pitchConverter = FrequencyToNoteConverter(
      referenceFrequency: widget.referenceFrequency,
      referenceMidi: widget.referenceNote.midiNumber,
      referenceNote: widget.referenceNote,
      temperament: widget.temperament ?? PredefinedTemperaments.edo12(),
      stretchTuning: widget.stretchTuning,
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
      referenceMidi: widget.referenceNote.midiNumber,
      noteResolver: (idx) =>
          _pitchConverter.getNoteOfIndex(idx, preferSharp: !widget.preferFlat),
      indexResolver: (n) => _pitchConverter.getNoteIndex(n),
    );
  }

  @override
  void initState() {
    super.initState();
    _result = widget.analysisResult;
    _currentInstrument =
        widget.initialInstrument ?? PredefinedInstruments.guitarStandard;
    _rebuildDetectors();

    _selectedAlgorithm = _result.algorithm;
    _selectedWeighting = _result.weightingMode;

    if (_currentInstrument.strings.isNotEmpty) {
      _targetNote = _currentInstrument.strings.first;
    } else {
      _targetNote = widget.referenceNote;
    }
    _targetFrequency = _pitchConverter.noteToFrequency(_targetNote);

    _updateStateAtTime(0.0);

    try {
      _audioPlayer = AudioPlayer();
      _posSub = _audioPlayer?.onPositionChanged.listen((pos) {
        if (_isPlaying && mounted) {
          setState(() {
            _currentTime = (pos.inMilliseconds / 1000.0).clamp(
              0.0,
              _result.durationSeconds,
            );
            _updateStateAtTime(_currentTime);
          });
        }
      });
      _playerCompleteSub = _audioPlayer?.onPlayerComplete.listen((_) {
        if (mounted) {
          setState(() {
            _isPlaying = false;
            _currentTime = _result.durationSeconds;
            _updateStateAtTime(_currentTime);
          });
        }
      });
      unawaited(_initAudioSource());
    } catch (_) {}
  }

  Future<void> _initAudioSource() async {
    if (widget.audioPath == null || widget.audioPath!.isEmpty) return;
    try {
      final path = widget.audioPath!;
      await _audioPlayer?.setVolume(_isMuted ? 0.0 : 1.0);
      await _audioPlayer?.setSource(DeviceFileSource(path));
      if (mounted) {
        _playerSourceReady = true;
      }
    } catch (_) {
      _playerSourceReady = false;
    }
  }

  @override
  void dispose() {
    _analysisCancellation?.cancel();
    _playbackTimer?.cancel();
    _posSub?.cancel();
    _playerCompleteSub?.cancel();
    _audioPlayer?.stop().catchError((Object _) {});
    _audioPlayer?.dispose().catchError((Object _) {});
    super.dispose();
  }

  void _updateStateAtTime(double t) {
    _currentTime = t.clamp(0.0, _result.durationSeconds);
    final frame = _result.getFrameAt(_currentTime);

    _measuredFrequency = (!frame.isSilence && frame.frequency > 0.0)
        ? frame.frequency
        : 0.0;

    if (_measuredFrequency > 0.0) {
      if (_lockedStringKey != null) {
        _deviationCents = _pitchConverter.centsDeviation(
          _measuredFrequency,
          _targetFrequency,
        );
        _tuningState = _pitchConverter.determineTuningState(_deviationCents);
      } else {
        final detected = _targetDetector.detect(
          _measuredFrequency,
          _targetNote,
        );
        if (detected != null) {
          _targetNote = detected;
          _targetFrequency = _pitchConverter.noteToFrequency(detected);
          _deviationCents = _pitchConverter.centsDeviation(
            _measuredFrequency,
            _targetFrequency,
          );
          _tuningState = _pitchConverter.determineTuningState(_deviationCents);
        } else {
          final assessment = _pitchConverter.evaluatePitch(
            _measuredFrequency,
            previousTarget: _targetNote,
            preferSharp: !widget.preferFlat,
          );
          _targetNote = assessment.target.note;
          _targetFrequency = assessment.target.frequency;
          _deviationCents = assessment.centsDeviation;
          _tuningState = assessment.tuningState;
        }
      }
    } else {
      _tuningState = TuningState.unknown;
      _deviationCents = 0.0;
    }
  }

  void _seekTo(double time) {
    setState(() {
      _updateStateAtTime(time);
    });
    _performAudioSeek(time);
  }

  void _performAudioSeek(double time) {
    if (_audioPlayer == null) return;
    if (_isSeeking) {
      _pendingSeekTime = time;
      return;
    }
    _isSeeking = true;
    _audioPlayer!
        .seek(Duration(milliseconds: (time * 1000).round()))
        .then((_) {
          _isSeeking = false;
          if (_pendingSeekTime != null && mounted) {
            final next = _pendingSeekTime!;
            _pendingSeekTime = null;
            _performAudioSeek(next);
          }
        })
        .catchError((Object _) {
          _isSeeking = false;
          if (_pendingSeekTime != null && mounted) {
            final next = _pendingSeekTime!;
            _pendingSeekTime = null;
            _performAudioSeek(next);
          }
        });
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
    });
    _audioPlayer?.setVolume(_isMuted ? 0.0 : 1.0).catchError((Object _) {});
  }

  void _togglePlayback() {
    if (!_isPlaying &&
        widget.audioPath != null &&
        widget.audioPath!.isNotEmpty &&
        !_playerSourceReady) {
      _reportPlaybackFailure();
      return;
    }
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        if (_currentTime >= _result.durationSeconds - 0.05) {
          _currentTime = 0.0;
        }
        _startPlayback();
      } else {
        _playbackTimer?.cancel();
        _audioPlayer?.pause().catchError((Object _) {});
      }
    });
  }

  void _startPlayback() {
    // 1. Play real audio if player source succeeded; AudioPlayer's onPositionChanged
    // is the sole clock in that case so two timers never fight each other.
    if (_playerSourceReady &&
        _audioPlayer != null &&
        widget.audioPath != null &&
        widget.audioPath!.isNotEmpty) {
      final path = widget.audioPath!;
      _audioPlayer?.setVolume(_isMuted ? 0.0 : 1.0).catchError((Object _) {});
      final seekPos = Duration(milliseconds: (_currentTime * 1000).round());
      final Source source = DeviceFileSource(path);
      _playbackTimer?.cancel();
      _audioPlayer?.play(source, position: seekPos).catchError((Object _) {
        if (mounted && _isPlaying) {
          _reportPlaybackFailure();
        }
      });
      return;
    }

    // 2. Fallback progress ticker when no audio player source is attached (e.g. tests).
    _startFallbackTicker();
  }

  void _reportPlaybackFailure() {
    if (!mounted) return;
    _playbackTimer?.cancel();
    setState(() => _isPlaying = false);
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n?.playbackUnavailable ??
              'Audio playback is unavailable. You can still inspect the analysis.',
        ),
      ),
    );
  }

  void _startFallbackTicker() {
    _playbackTimer?.cancel();
    const intervalMs = 50;
    const stepSec = intervalMs / 1000.0;

    _playbackTimer = Timer.periodic(const Duration(milliseconds: intervalMs), (
      _,
    ) {
      if (!mounted) return;
      if (!_isPlaying) {
        _playbackTimer?.cancel();
        return;
      }
      setState(() {
        final nextTime = _currentTime + stepSec;
        if (nextTime >= _result.durationSeconds) {
          _currentTime = _result.durationSeconds;
          _isPlaying = false;
          _playbackTimer?.cancel();
          _audioPlayer?.pause().catchError((Object _) {});
        } else {
          _currentTime = nextTime;
        }
        _updateStateAtTime(_currentTime);
      });
    });
  }

  void _openInstrumentSelector() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InstrumentsScreen(
          selectedInstrument: _currentInstrument,
          customInstruments: widget.customInstruments,
          onSelectInstrument: (Instrument inst) {
            setState(() {
              _currentInstrument = inst;
              _lockedStringKey = null;
              _rebuildDetectors();
              if (inst.strings.isNotEmpty) {
                _targetNote = inst.strings.first;
              } else {
                _targetNote = widget.referenceNote;
              }
              _targetFrequency = _pitchConverter.noteToFrequency(_targetNote);
              _updateStateAtTime(_currentTime);
            });
          },
        ),
      ),
    );
  }

  Future<void> _reanalyze(
    PitchAlgorithm algo,
    AcousticWeightingMode weight,
  ) async {
    _analysisCancellation?.cancel();
    final cancellation = OfflineAnalysisCancellation();
    _analysisCancellation = cancellation;
    setState(() {
      _selectedAlgorithm = algo;
      _selectedWeighting = weight;
      _isAnalyzing = true;
    });

    if (widget.decodedAudio != null) {
      try {
        final newResult = await OfflineAudioAnalyzer.analyze(
          samples: widget.decodedAudio!.samples,
          sampleRate: widget.decodedAudio!.sampleRate,
          windowSize: widget.windowSize,
          stride: widget.stride,
          algorithm: algo,
          weightingMode: weight,
          windowingFunction: widget.windowingFunction,
          sensitivity: widget.sensitivity,
          smootherOrder: widget.smootherOrder,
          numFaultyValues: widget.numFaultyValues,
          mpmCutoffClarity: widget.mpmCutoffClarity,
          mpmPeakThresholdRatio: widget.mpmPeakThresholdRatio,
          twmMaxHarmonics: widget.twmMaxHarmonics,
          twmInharmonicity: widget.twmInharmonicity,
          twmMaxMismatchError: widget.twmMaxMismatchError,
          useMedianFilter: widget.useMedianFilter,
          useOctaveJumpGate: widget.useOctaveJumpGate,
          includeSpectra: false,
          cancellation: cancellation,
        );
        if (cancellation.isCancelled) return;
        if (mounted) {
          setState(() {
            _result = newResult;
            _isAnalyzing = false;
            _updateStateAtTime(_currentTime);
          });
        }
      } catch (e) {
        if (e is OfflineAnalysisCancelled) return;
        if (mounted) {
          final l10n = AppLocalizations.of(context);
          setState(() => _isAnalyzing = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                l10n?.failedToReanalyzeAudio('$e') ??
                    'Failed to re-analyze audio: $e',
              ),
            ),
          );
        }
      }
      if (identical(_analysisCancellation, cancellation)) {
        _analysisCancellation = null;
      }
    } else {
      if (mounted) {
        setState(() => _isAnalyzing = false);
      }
    }

    if (widget.onReanalyzeWithConfig != null) {
      widget.onReanalyzeWithConfig!(algo, weight);
    }
  }

  List<StringWithInfo> get _currentStringInfos {
    final list = <StringWithInfo>[];
    for (int i = 0; i < _currentInstrument.strings.length; i++) {
      list.add(StringWithInfo(key: i, note: _currentInstrument.strings[i]));
    }
    return list;
  }

  void _onStringClicked(int key, MusicalNote note) {
    setState(() {
      if (_lockedStringKey == key) {
        _lockedStringKey = null;
      } else {
        _lockedStringKey = key;
        _targetNote = note;
        _targetFrequency = _pitchConverter.noteToFrequency(note);
      }
      _updateStateAtTime(_currentTime);
    });
  }

  void _showConfigDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) {
        var tempAlgo = _selectedAlgorithm;
        var tempWeight = _selectedWeighting;

        return StatefulBuilder(
          builder: (context, setDlgState) {
            final l10n = AppLocalizations.of(context);
            return AlertDialog(
              title: Text(l10n?.reanalyzeAudio ?? 'Re-analyze Audio'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l10n?.pitchAlgorithm ?? 'Pitch Algorithm'}:',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  DropdownButton<PitchAlgorithm>(
                    value: tempAlgo,
                    isExpanded: true,
                    items: [
                      DropdownMenuItem(
                        value: PitchAlgorithm.mpm,
                        child: Text(l10n?.pitchAlgoMpm ?? 'MPM (McLeod)'),
                      ),
                      DropdownMenuItem(
                        value: PitchAlgorithm.twm,
                        child: Text(
                          l10n?.pitchAlgoTwm ?? 'TWM (Two-Way Mismatch)',
                        ),
                      ),
                      DropdownMenuItem(
                        value: PitchAlgorithm.classic,
                        child: Text(
                          l10n?.pitchAlgoClassic ?? 'Classic (Autocorrelation)',
                        ),
                      ),
                      DropdownMenuItem(
                        value: PitchAlgorithm.hybridJacobsen,
                        child: Text(l10n?.pitchAlgoHybrid ?? 'Hybrid Jacobsen'),
                      ),
                      DropdownMenuItem(
                        value: PitchAlgorithm.pyin,
                        child: Text(l10n?.pitchAlgoPyin ?? 'pYIN'),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) setDlgState(() => tempAlgo = val);
                    },
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${l10n?.acousticWeighting ?? 'Acoustic Weighting'}:',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  DropdownButton<AcousticWeightingMode>(
                    value: tempWeight,
                    isExpanded: true,
                    items: [
                      DropdownMenuItem(
                        value: AcousticWeightingMode.none,
                        child: Text(l10n?.weightingNone ?? 'None (Flat)'),
                      ),
                      DropdownMenuItem(
                        value: AcousticWeightingMode.cWeighting,
                        child: Text(
                          l10n?.acousticWeightingC ?? 'C-Weighting (Wide)',
                        ),
                      ),
                      DropdownMenuItem(
                        value: AcousticWeightingMode.aWeighting,
                        child: Text(
                          l10n?.acousticWeightingA ??
                              'A-Weighting (Speech/Noise Cut)',
                        ),
                      ),
                    ],
                    onChanged: (val) {
                      if (val != null) setDlgState(() => tempWeight = val);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(l10n?.cancel ?? 'Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    _reanalyze(tempAlgo, tempWeight);
                  },
                  child: Text(l10n?.analyze ?? 'Analyze'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final compactHeight = MediaQuery.sizeOf(context).height < 400;
    final outline = PlotWindowOutline(
      lineWidth: 1.0,
      cornerRadius: 12.0,
      color: theme.colorScheme.outlineVariant,
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n?.audioPitchAnalysis ?? 'Audio Pitch Analysis',
              style: const TextStyle(fontSize: 16),
            ),
            Text(
              widget.fileName,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          if (_isAnalyzing)
            IconButton(
              key: const ValueKey('cancel_reanalysis'),
              icon: const Icon(Icons.close),
              tooltip: l10n?.cancel ?? 'Cancel',
              onPressed: () {
                _analysisCancellation?.cancel();
                setState(() => _isAnalyzing = false);
              },
            ),
          IconButton(
            icon: const Icon(Icons.tune),
            tooltip:
                l10n?.changeAlgorithmWeighting ??
                'Change Algorithm / Weighting',
            onPressed: _showConfigDialog,
          ),
          if (widget.onSelectNewFile != null)
            IconButton(
              icon: const Icon(Icons.file_open_outlined),
              tooltip: l10n?.openAnotherAudioFile ?? 'Open Another Audio File',
              onPressed: widget.onSelectNewFile,
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_isAnalyzing) const LinearProgressIndicator(),
            if (_result.frames.isEmpty ||
                (_result.frames.length == 1 &&
                    _result.frames.first.isPartialWindow &&
                    _result.frames.first.frequency <= 0.0))
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  l10n?.insufficientAudioForPitch ??
                      'Not enough audio samples for pitch analysis.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            // 1. Top Tuning Indicator Banner
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: compactHeight ? 2.0 : 6.0,
              ),
              child: TuningIndicatorBanner(
                targetNote: _targetNote,
                targetFrequency: _targetFrequency,
                measuredFrequency: _measuredFrequency > 0
                    ? _measuredFrequency
                    : null,
                deviationCents: _deviationCents,
                tuningState: _tuningState,
                toleranceInCents: widget.toleranceInCents,
                isLocked: _lockedStringKey != null,
                onSelectInstrument: _openInstrumentSelector,
                onToggleLock: () {
                  setState(() {
                    if (_lockedStringKey != null) {
                      _lockedStringKey = null;
                    } else if (_currentInstrument.strings.isNotEmpty) {
                      _lockedStringKey = 0;
                      _targetNote = _currentInstrument.strings.first;
                      _targetFrequency = _pitchConverter.noteToFrequency(
                        _targetNote,
                      );
                    }
                    _updateStateAtTime(_currentTime);
                  });
                },
                currentInstrumentName: _currentInstrument.name,
                currentInstrumentIcon: _currentInstrument.icon,
                notePrintOptions: widget.notePrintOptions,
                preferFlat: widget.preferFlat,
              ),
            ),

            SizedBox(height: compactHeight ? 3.0 : 6.0),

            // 2. Middle Row: Strings on sidebar + Static Pitch History Timeline
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Compact Strings Sidebar (76dp)
                    if (_currentInstrument.strings.isNotEmpty)
                      SizedBox(
                        width: 76.0,
                        child: Strings(
                          strings: _currentStringInfos,
                          highlightedNoteKey: _lockedStringKey,
                          onStringClicked: _onStringClicked,
                          sidebarPosition: StringsSidebarPosition.none,
                          notePrintOptions: widget.notePrintOptions,
                          preferFlat: widget.preferFlat,
                        ),
                      ),

                    if (_currentInstrument.strings.isNotEmpty)
                      const SizedBox(width: 8.0),

                    // Static Pitch Timeline Plot
                    Expanded(
                      child: StaticPitchTimelinePlot(
                        frames: _result.frames,
                        durationSeconds: _result.durationSeconds,
                        currentTime: _currentTime,
                        onSeekTime: _seekTo,
                        targetNote: _targetNote,
                        targetFrequency: _targetFrequency,
                        tuningState: _tuningState,
                        toleranceInCents: widget.toleranceInCents,
                        converter: _pitchConverter,
                        outline: outline,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: compactHeight ? 4.0 : 8.0),

            // 3. Bottom Playback & Scrubber Controls
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: compactHeight ? 4.0 : 8.0,
              ),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.5,
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16.0),
                ),
              ),
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: compactHeight ? 1.4 : 10.0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Time Slider
                    Row(
                      children: [
                        Text(
                          '${_currentTime.toStringAsFixed(1)}s',
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Expanded(
                          child: Slider(
                            value: _currentTime.clamp(
                              0.0,
                              _result.durationSeconds,
                            ),
                            min: 0.0,
                            max: math.max(0.1, _result.durationSeconds),
                            onChanged: _seekTo,
                          ),
                        ),
                        Text(
                          '${_result.durationSeconds.toStringAsFixed(1)}s',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),

                    // Playback button, mute button & Config status pill
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton.filledTonal(
                              icon: Icon(
                                _isPlaying ? Icons.pause : Icons.play_arrow,
                              ),
                              tooltip: _isPlaying
                                  ? (l10n?.pauseAction ?? 'Pause')
                                  : (l10n?.playAction ?? 'Play'),
                              onPressed: _togglePlayback,
                            ),
                            const SizedBox(width: 8.0),
                            IconButton(
                              icon: Icon(
                                _isMuted ? Icons.volume_off : Icons.volume_up,
                              ),
                              tooltip: _isMuted
                                  ? (l10n?.unmuteAction ?? 'Unmute')
                                  : (l10n?.muteAction ?? 'Mute'),
                              onPressed: _toggleMute,
                            ),
                          ],
                        ),
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerRight,
                            child: Chip(
                              avatar: const Icon(
                                Icons.analytics_outlined,
                                size: 16,
                              ),
                              label: Text(
                                '${_result.algorithm.name.toUpperCase()} • ${_result.weightingMode.name.replaceAll('Weighting', ' Wt')}',
                                style: const TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
