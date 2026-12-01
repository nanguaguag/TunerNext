import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Color;

import '../audio/audio_source_interface.dart';
import '../domain/models/dsp_enums.dart';
import '../dsp/pipeline/tuner_dsp_pipeline.dart';
import '../data/preferences/app_preferences.dart';
import '../domain/instruments/instrument.dart';
import '../domain/instruments/predefined_instruments.dart';
import '../domain/models/musical_note.dart';
import '../domain/models/note_print_options.dart';
import '../domain/models/tuning_state.dart';
import '../domain/stretch_tuning/predefined_stretch_tunings.dart';
import '../domain/stretch_tuning/stretch_tuning.dart';
import '../domain/temperaments/predefined_temperament.dart';
import '../domain/temperaments/temperament.dart';
import '../domain/tuning/frequency_to_note_converter.dart';
import '../ui/plot/line_coordinates.dart';

/// Immutable state bundle representing the entire active state of the Tuner application.
@immutable
class TunerAppState {
  const TunerAppState({
    required this.preferences,
    required this.currentInstrument,
    this.customInstruments = const [],
    required this.currentTemperament,
    this.customTemperaments = const [],
    required this.currentStretchTuning,
    this.customStretchTunings = const [],
    this.preferFlat = false,
    this.referenceFrequency = 440.0,
    this.referenceNote = const MusicalNote(base: BaseNote.a, octave: 4),
    this.rootNote = const MusicalNote(base: BaseNote.c, octave: 4),
    this.currentFrequency,
    this.detectedNote,
    this.targetNote,
    this.targetFrequency,
    this.centsDeviation = 0.0,
    this.tuningState = TuningState.unknown,
    this.spectrumAmplitudes,
    this.correlationValues,
    this.waveformSnapshot,
    this.frequencyPlotData,
    this.correlationPlotData,
    this.correlationPlotDataYZeroPosition = 0.5,
    this.harmonicFrequencies,
    this.estimatedInharmonicity = 0.0,
    this.pitchAlgorithm,
    this.estimateSource = PitchEstimateSource.selected,
    this.phaseRefined = false,
    this.sampleRate = 44100,
    this.frameSeq = 0,
    this.isAudioRunning = false,
    this.audioError,
    this.isHardwareMuted = false,
    this.systemAccentColor,
  });

  factory TunerAppState.initial({AppPreferences? preferences}) {
    final prefs = preferences ?? AppPreferences();
    final initialTemp = PredefinedTemperaments.findByName(
      prefs.temperamentName,
      rootNote: prefs.rootNote,
    );
    final initialStretch = PredefinedStretchTunings.findByName(
      prefs.stretchTuningName,
    );
    const defaultInstrument = PredefinedInstruments.guitarStandard;
    final initialTargetNote = defaultInstrument.strings.isNotEmpty
        ? defaultInstrument.strings.first
        : prefs.referenceNote;
    final initialTargetFrequency = FrequencyToNoteConverter(
      referenceFrequency: prefs.referenceFrequency,
      referenceNote: prefs.referenceNote,
      temperament: initialTemp,
      stretchTuning: initialStretch,
    ).noteToFrequency(initialTargetNote);
    return TunerAppState(
      preferences: prefs,
      currentInstrument: defaultInstrument,
      currentTemperament: initialTemp,
      currentStretchTuning: initialStretch,
      preferFlat: prefs.preferFlat,
      referenceFrequency: prefs.referenceFrequency,
      referenceNote: prefs.referenceNote,
      rootNote: prefs.rootNote,
      targetNote: initialTargetNote,
      targetFrequency: initialTargetFrequency,
    );
  }

  final AppPreferences preferences;
  final Instrument currentInstrument;
  final List<Instrument> customInstruments;
  final Temperament currentTemperament;
  final List<Temperament> customTemperaments;
  final StretchTuning currentStretchTuning;
  final List<StretchTuning> customStretchTunings;
  final bool preferFlat;
  final double referenceFrequency;
  final MusicalNote referenceNote;
  final MusicalNote rootNote;
  final double? currentFrequency;
  final MusicalNote? detectedNote;
  final MusicalNote? targetNote;
  final double? targetFrequency;
  final double centsDeviation;
  final TuningState tuningState;
  final Float32List? spectrumAmplitudes;
  final Float32List? correlationValues;
  final Float32List? waveformSnapshot;
  final LineCoordinates? frequencyPlotData;
  final LineCoordinates? correlationPlotData;
  final double correlationPlotDataYZeroPosition;
  final List<double>? harmonicFrequencies;
  final double estimatedInharmonicity;
  final PitchAlgorithm? pitchAlgorithm;
  final PitchEstimateSource estimateSource;
  final bool phaseRefined;
  final int sampleRate;
  final int frameSeq;
  final bool isAudioRunning;
  final AudioSourceError? audioError;
  final bool isHardwareMuted;
  final Color? systemAccentColor;

  /// Active musical note notation and octave representation settings.
  NotePrintOptions get notePrintOptions => NotePrintOptions.fromPreferences(
    preferences,
    languageCode:
        preferences.language ?? PlatformDispatcher.instance.locale.languageCode,
  );

  TunerAppState copyWith({
    AppPreferences? preferences,
    Instrument? currentInstrument,
    List<Instrument>? customInstruments,
    Temperament? currentTemperament,
    List<Temperament>? customTemperaments,
    StretchTuning? currentStretchTuning,
    List<StretchTuning>? customStretchTunings,
    bool? preferFlat,
    double? referenceFrequency,
    MusicalNote? referenceNote,
    MusicalNote? rootNote,
    double? currentFrequency,
    bool clearCurrentFrequency = false,
    MusicalNote? detectedNote,
    bool clearDetectedNote = false,
    MusicalNote? targetNote,
    bool clearTargetNote = false,
    double? targetFrequency,
    bool clearTargetFrequency = false,
    double? centsDeviation,
    TuningState? tuningState,
    Float32List? spectrumAmplitudes,
    Float32List? correlationValues,
    Float32List? waveformSnapshot,
    LineCoordinates? frequencyPlotData,
    LineCoordinates? correlationPlotData,
    double? correlationPlotDataYZeroPosition,
    List<double>? harmonicFrequencies,
    double? estimatedInharmonicity,
    PitchAlgorithm? pitchAlgorithm,
    PitchEstimateSource? estimateSource,
    bool? phaseRefined,
    int? sampleRate,
    int? frameSeq,
    bool? isAudioRunning,
    AudioSourceError? audioError,
    bool clearAudioError = false,
    bool? isHardwareMuted,
    Color? systemAccentColor,
    bool clearSystemAccentColor = false,
  }) {
    return TunerAppState(
      preferences: preferences ?? this.preferences,
      currentInstrument: currentInstrument ?? this.currentInstrument,
      customInstruments: customInstruments ?? this.customInstruments,
      currentTemperament: currentTemperament ?? this.currentTemperament,
      customTemperaments: customTemperaments ?? this.customTemperaments,
      currentStretchTuning: currentStretchTuning ?? this.currentStretchTuning,
      customStretchTunings: customStretchTunings ?? this.customStretchTunings,
      preferFlat: preferFlat ?? this.preferFlat,
      referenceFrequency: referenceFrequency ?? this.referenceFrequency,
      referenceNote: referenceNote ?? this.referenceNote,
      rootNote: rootNote ?? this.rootNote,
      currentFrequency: clearCurrentFrequency
          ? null
          : (currentFrequency ?? this.currentFrequency),
      detectedNote: clearDetectedNote
          ? null
          : (detectedNote ?? this.detectedNote),
      targetNote: clearTargetNote ? null : (targetNote ?? this.targetNote),
      targetFrequency: clearTargetFrequency
          ? null
          : (targetFrequency ?? this.targetFrequency),
      centsDeviation: centsDeviation ?? this.centsDeviation,
      tuningState: tuningState ?? this.tuningState,
      spectrumAmplitudes: spectrumAmplitudes ?? this.spectrumAmplitudes,
      correlationValues: correlationValues ?? this.correlationValues,
      waveformSnapshot: waveformSnapshot ?? this.waveformSnapshot,
      frequencyPlotData: frequencyPlotData ?? this.frequencyPlotData,
      correlationPlotData: correlationPlotData ?? this.correlationPlotData,
      correlationPlotDataYZeroPosition:
          correlationPlotDataYZeroPosition ??
          this.correlationPlotDataYZeroPosition,
      harmonicFrequencies: harmonicFrequencies ?? this.harmonicFrequencies,
      estimatedInharmonicity:
          estimatedInharmonicity ?? this.estimatedInharmonicity,
      pitchAlgorithm: pitchAlgorithm ?? this.pitchAlgorithm,
      estimateSource: estimateSource ?? this.estimateSource,
      phaseRefined: phaseRefined ?? this.phaseRefined,
      sampleRate: sampleRate ?? this.sampleRate,
      frameSeq: frameSeq ?? this.frameSeq,
      isAudioRunning: isAudioRunning ?? this.isAudioRunning,
      audioError: clearAudioError ? null : (audioError ?? this.audioError),
      isHardwareMuted: isHardwareMuted ?? this.isHardwareMuted,
      systemAccentColor: clearSystemAccentColor
          ? null
          : (systemAccentColor ?? this.systemAccentColor),
    );
  }
}
