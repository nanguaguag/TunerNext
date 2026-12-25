import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../audio/audio_messages.dart';
import '../audio/audio_pipeline_coordinator.dart';
import '../audio/audio_source_interface.dart';
import '../data/preferences/app_preferences.dart';
import '../domain/instruments/instrument.dart';
import '../domain/instruments/instrument_io.dart';
import '../domain/instruments/predefined_instruments.dart';
import '../domain/instruments/target_note_auto_detection.dart';
import '../domain/models/musical_note.dart';
import '../domain/models/tuning_state.dart';
import '../domain/scala/scala_parser.dart';
import '../domain/scala/scala_serializer.dart';
import '../domain/stretch_tuning/predefined_stretch_tunings.dart';
import '../domain/stretch_tuning/stretch_tuning.dart';
import '../domain/stretch_tuning/stretch_tuning_io.dart';
import '../domain/temperaments/custom_temperament.dart';
import '../domain/temperaments/predefined_temperament.dart';
import '../domain/temperaments/temperament.dart';
import '../domain/tuning/frequency_to_note_converter.dart';
import '../ui/plot/line_coordinates.dart';
import '../ui/staff/staff_models.dart';
import 'tuner_state.dart';

/// Main Riverpod notifier managing active application state, settings persistence,
/// and live audio DSP telemetry synchronization.
class TunerController extends Notifier<TunerAppState> {
  Future<void> customDataReady = Future<void>.value();
  static const _kCustomInstrumentsKey = 'pref_custom_instruments_data';
  static const _kCurrentInstrumentIdKey = 'pref_current_instrument_id';
  static const _kCustomTemperamentsKey = 'pref_custom_temperaments_scl';
  static const _kCurrentTemperamentIdKey = 'pref_current_temperament_id';
  static const _kCustomStretchTuningsKey = 'pref_custom_stretch_tunings_data';
  static const _kCurrentStretchTuningIdKey = 'pref_current_stretch_tuning_id';
  static const MethodChannel platformChannel = MethodChannel(
    'de.moekadu.tuner/platform',
  );

  /// Brief hangover duration (120 ms) preventing transient 1-2 frame breath
  /// or noise glitches from snapping the live pitch indicator to gray.
  static const int pitchDropoutHangoverMicros = 120000;

  late final AudioPipelineCoordinator _audioCoordinator;
  late FrequencyToNoteConverter _pitchConverter;
  late TargetNoteAutoDetection _targetDetector;
  StreamSubscription<AudioAnalysisResult>? _analysisSubscription;
  StreamSubscription<AudioSourceError?>? _errorSubscription;
  StreamSubscription<bool>? _mutedSubscription;
  AppPreferences? _preferences;
  int? _activeTemperamentId;
  int? _activeStretchTuningId;
  bool _isResettingSettings = false;
  Future<void>? _startingAudio;
  bool _resumeAfterMetronome = false;
  bool _mockAudio = false;
  int? _lastVoicedTimestampMicros;

  @override
  TunerAppState build() {
    _audioCoordinator = AudioPipelineCoordinator();
    final initial = TunerAppState.initial();
    _rebuildPitchConverter(
      440.0,
      const MusicalNote(base: BaseNote.a, octave: 4),
      10,
      initial.currentTemperament,
      initial.currentStretchTuning,
      initial.currentInstrument,
      initial.preferFlat,
    );
    ref.onDispose(() {
      _syncKeepScreenOn(false);
      _syncDisplayOnLockScreen(false);
      _analysisSubscription?.cancel();
      _errorSubscription?.cancel();
      _mutedSubscription?.cancel();
      _audioCoordinator.dispose();
      _preferences?.removeListener(_onPreferencesChanged);
      _preferences = null;
    });
    return initial;
  }

  void _rebuildPitchConverter(
    double freq,
    MusicalNote note,
    int tolerance, [
    Temperament? temperament,
    StretchTuning? stretchTuning,
    Instrument? instrument,
    bool? preferFlat,
  ]) {
    final resolvedTemperament = temperament ?? state.currentTemperament;
    final resolvedStretch = stretchTuning ?? state.currentStretchTuning;
    final resolvedInstrument = instrument ?? state.currentInstrument;
    final resolvedPreferFlat = preferFlat ?? state.preferFlat;

    _pitchConverter = FrequencyToNoteConverter(
      referenceFrequency: freq,
      referenceMidi: note.midiNumber,
      referenceNote: note,
      temperament: resolvedTemperament,
      stretchTuning: resolvedStretch,
      toleranceInCents: tolerance.toDouble(),
    );
    final detectorInstrument =
        (resolvedInstrument.isChromatic || resolvedInstrument.strings.isEmpty)
        ? null
        : resolvedInstrument;
    _targetDetector = TargetNoteAutoDetection(
      scaleFrequencies: _pitchConverter.scaleFrequencies,
      instrument: detectorInstrument,
      toleranceInCents: tolerance.toDouble(),
      referenceMidi: note.midiNumber,
      noteResolver: (idx) =>
          _pitchConverter.getNoteOfIndex(idx, preferSharp: !resolvedPreferFlat),
      indexResolver: (n) => _pitchConverter.getNoteIndex(n),
    );
  }

  MusicalNote _defaultTargetFor(Instrument inst, MusicalNote refNote) =>
      inst.strings.isNotEmpty ? inst.strings.first : refNote;

  void initializeWithPreferences(
    AppPreferences preferences, {
    bool startAudio = true,
    bool forceMock = false,
  }) {
    if (_preferences != null) {
      _preferences!.removeListener(_onPreferencesChanged);
    }
    _preferences = preferences;
    _activeTemperamentId = null;
    _activeStretchTuningId = null;

    state = TunerAppState.initial(preferences: preferences);
    _rebuildPitchConverter(
      preferences.referenceFrequency,
      preferences.referenceNote,
      preferences.toleranceInCents,
      state.currentTemperament,
    );

    preferences.addListener(_onPreferencesChanged);
    _syncKeepScreenOn(preferences.keepScreenOn);
    _syncDisplayOnLockScreen(preferences.displayOnLockScreen);
    unawaited(_loadSystemAccentColor());

    customDataReady = Future.wait([
      loadCustomInstruments(),
      loadCustomTemperaments(),
      loadCustomStretchTunings(),
    ]);

    if (startAudio) {
      startAudioPipeline(forceMock: forceMock);
    }
  }

  void _onPreferencesChanged() {
    _syncKeepScreenOn(state.preferences.keepScreenOn);
    _syncDisplayOnLockScreen(state.preferences.displayOnLockScreen);
    if (state.preferences.temperamentName != state.currentTemperament.name) {
      _activeTemperamentId = null;
    }
    if (state.preferences.stretchTuningName !=
        state.currentStretchTuning.name) {
      _activeStretchTuningId = null;
    }
    final temp = _resolveActiveTemperament(state.customTemperaments);
    final stretch = _resolveActiveStretchTuning(state.customStretchTunings);
    if (_activeTemperamentId == null) {
      _activeTemperamentId = temp.stableId;
      if (!_isResettingSettings) {
        _saveActiveId(_kCurrentTemperamentIdKey, temp.stableId);
      }
    }
    if (_activeStretchTuningId == null) {
      _activeStretchTuningId = stretch.stableId;
      if (!_isResettingSettings) {
        _saveActiveId(_kCurrentStretchTuningIdKey, stretch.stableId);
      }
    }
    _rebuildPitchConverter(
      state.preferences.referenceFrequency,
      state.preferences.referenceNote,
      state.preferences.toleranceInCents,
      temp,
      stretch,
    );
    _audioCoordinator.reconfigure(state.preferences);
    final tNote =
        state.targetNote ??
        _defaultTargetFor(
          state.currentInstrument,
          state.preferences.referenceNote,
        );
    state = state.copyWith(
      currentTemperament: temp,
      currentStretchTuning: stretch,
      preferFlat: state.preferences.preferFlat,
      referenceFrequency: state.preferences.referenceFrequency,
      referenceNote: state.preferences.referenceNote,
      rootNote: state.preferences.rootNote,
      targetFrequency: _pitchConverter.noteToFrequency(tNote),
    );
  }

  Temperament _resolveActiveTemperament(List<Temperament> custom) {
    final id = _activeTemperamentId;
    if (id != null) {
      for (final temperament in [
        ...custom,
        ...PredefinedTemperaments.getAll(rootNote: state.preferences.rootNote),
      ]) {
        if (temperament.stableId == id) {
          return temperament.withRootNote(state.preferences.rootNote);
        }
      }
    }
    return PredefinedTemperaments.findByNameOrCustom(
      state.preferences.temperamentName,
      custom,
      rootNote: state.preferences.rootNote,
    );
  }

  StretchTuning _resolveActiveStretchTuning(List<StretchTuning> custom) {
    final id = _activeStretchTuningId;
    if (id != null) {
      for (final tuning in [...custom, ...PredefinedStretchTunings.all]) {
        if (tuning.stableId == id) return tuning;
      }
    }
    return PredefinedStretchTunings.findByName(
      state.preferences.stretchTuningName,
      customStretchTunings: custom,
    );
  }

  Future<void> _saveActiveId(String key, int id) async {
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setInt(key, id);
    } catch (e) {
      debugPrint('Error saving active tuning ID: $e');
    }
  }

  void _syncKeepScreenOn(bool enable) {
    try {
      WakelockPlus.toggle(enable: enable).catchError((Object _) {});
    } catch (_) {
      // Graceful fallback for test or unsupported environments.
    }
  }

  void _syncDisplayOnLockScreen(bool enable) {
    try {
      platformChannel
          .invokeMethod<void>('setDisplayOnLockScreen', {'enabled': enable})
          .catchError((Object _) {});
    } catch (_) {
      // Graceful fallback for desktop/test environments.
    }
  }

  Future<void> _loadSystemAccentColor() async {
    try {
      final argb = await platformChannel.invokeMethod<int>(
        'getSystemAccentColor',
      );
      if (argb != null) {
        state = state.copyWith(systemAccentColor: Color(argb));
      }
    } catch (_) {
      // Graceful fallback for non-Android 12+ or test environments.
    }
  }

  /// Resets preferences and active selections while preserving user-created assets.
  Future<void> resetAllSettings() async {
    _activeTemperamentId = null;
    _activeStretchTuningId = null;
    _isResettingSettings = true;
    try {
      await state.preferences.resetToDefaults();
    } finally {
      _isResettingSettings = false;
      _activeTemperamentId = null;
      _activeStretchTuningId = null;
    }
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.remove(_kCurrentInstrumentIdKey);
      await sp.remove(_kCurrentTemperamentIdKey);
      await sp.remove(_kCurrentStretchTuningIdKey);
    } catch (_) {}

    const defaultInstrument = PredefinedInstruments.guitarStandard;
    final defaultTemp = PredefinedTemperaments.edo12(
      rootNote: state.preferences.rootNote,
    );
    final defaultStretch = PredefinedStretchTunings.noStretch();
    _rebuildPitchConverter(
      state.preferences.referenceFrequency,
      state.preferences.referenceNote,
      state.preferences.toleranceInCents,
      defaultTemp,
      defaultStretch,
      defaultInstrument,
      state.preferences.preferFlat,
    );
    _audioCoordinator.reconfigure(state.preferences);
    _syncKeepScreenOn(state.preferences.keepScreenOn);
    _syncDisplayOnLockScreen(state.preferences.displayOnLockScreen);

    final tNote = _defaultTargetFor(
      defaultInstrument,
      state.preferences.referenceNote,
    );
    state = state.copyWith(
      currentInstrument: defaultInstrument,
      currentTemperament: defaultTemp,
      currentStretchTuning: defaultStretch,
      preferFlat: state.preferences.preferFlat,
      referenceFrequency: state.preferences.referenceFrequency,
      referenceNote: state.preferences.referenceNote,
      rootNote: state.preferences.rootNote,
      targetNote: tNote,
      targetFrequency: _pitchConverter.noteToFrequency(tNote),
    );
  }

  /// Starts the platform microphone or mock audio source and connects the Isolate pipeline.
  Future<void> startAudioPipeline({bool forceMock = false}) {
    return _startingAudio ??= _startAudio(forceMock).whenComplete(() {
      _startingAudio = null;
    });
  }

  Future<void> _startAudio(bool forceMock) async {
    _mockAudio = forceMock;
    await _errorSubscription?.cancel();
    _errorSubscription = _audioCoordinator.errorStream.listen((
      AudioSourceError? error,
    ) {
      state = state.copyWith(
        isAudioRunning: _audioCoordinator.isRunning,
        audioError: error,
        clearAudioError: error == null,
      );
    });

    await _mutedSubscription?.cancel();
    _mutedSubscription = _audioCoordinator.hardwareMutedStream.listen((
      bool muted,
    ) {
      state = state.copyWith(isHardwareMuted: muted);
    });

    await _audioCoordinator.start(
      preferences: state.preferences,
      forceMock: forceMock,
    );
    if (!ref.mounted) return;

    await _analysisSubscription?.cancel();
    _analysisSubscription = _audioCoordinator.uiAnalysisStream.listen(
      (AudioAnalysisResult result) {
        _onAudioAnalysisResult(result);
      },
      onError: (Object error) {
        debugPrint('TunerController audio analysis error: $error');
      },
    );

    final err = _audioCoordinator.lastError;
    state = state.copyWith(
      isAudioRunning: _audioCoordinator.isRunning,
      audioError: err,
      clearAudioError: err == null,
    );
  }

  /// Wait for any pending permission request before handing off the microphone.
  Future<void> suspendForMetronome() async {
    await _startingAudio;
    if (!ref.mounted) return;
    _lastVoicedTimestampMicros = null;
    _resumeAfterMetronome = _audioCoordinator.isRunning;
    await _analysisSubscription?.cancel();
    await _audioCoordinator.stop();
    if (ref.mounted) state = state.copyWith(isAudioRunning: false);
  }

  void resumeFromMetronome() {
    if (!_resumeAfterMetronome) return;
    _resumeAfterMetronome = false;
    unawaited(startAudioPipeline(forceMock: _mockAudio));
  }

  /// Stops and retries starting the audio capture pipeline (e.g. after permission grant).
  Future<void> retryAudioPipeline() async {
    _lastVoicedTimestampMicros = null;
    await _audioCoordinator.stop();
    await startAudioPipeline();
  }

  /// Opens OS application settings for granting microphone permission when permanently denied.
  Future<bool> openAudioSettings() =>
      _audioCoordinator.openPermissionSettings();

  /// Applies a synthetic [AudioAnalysisResult] frame in unit tests.
  @visibleForTesting
  void debugApplyAnalysisResult(AudioAnalysisResult result) =>
      _onAudioAnalysisResult(result);

  void _onAudioAnalysisResult(AudioAnalysisResult result) {
    final isVoiced =
        !result.isSilence &&
        result.smoothedFrequency > 0 &&
        !result.smoothedFrequency.isNaN;

    final corrZero = state.preferences.scientificMode
        ? result.correlationZeroPosition
        : 0.5;

    final timestamp = result.timestampMicros;
    if (!isVoiced) {
      final lastVoiced = _lastVoicedTimestampMicros;
      final elapsed = (lastVoiced != null && timestamp != null && timestamp > 0)
          ? timestamp - lastVoiced
          : null;
      if (state.currentFrequency != null &&
          elapsed != null &&
          elapsed >= 0 &&
          elapsed < pitchDropoutHangoverMicros) {
        // Hold the active pitch indicator across brief dropouts while keeping
        // spectrum, autocorrelation, and waveform displays responsive.
        state = state.copyWith(
          spectrumAmplitudes: result.spectrumAmplitudes,
          correlationValues: result.correlationValues,
          waveformSnapshot: result.waveformSnapshot,
          correlationPlotDataYZeroPosition: corrZero,
          sampleRate: result.sampleRate ?? _audioCoordinator.sampleRate,
          isAudioRunning: _audioCoordinator.isRunning,
        );
        return;
      }
      _lastVoicedTimestampMicros = null;
    } else if (timestamp != null && timestamp > 0) {
      _lastVoicedTimestampMicros = timestamp;
    }

    double? detectedFreq;
    MusicalNote? detectedNote;
    var resolvedTarget =
        state.targetNote ??
        _defaultTargetFor(state.currentInstrument, state.referenceNote);
    var resolvedTargetFreq = _pitchConverter.noteToFrequency(resolvedTarget);
    double centsDev = 0.0;
    TuningState stateParam = TuningState.unknown;

    if (isVoiced) {
      detectedFreq = result.smoothedFrequency;
      final assessment = _pitchConverter.evaluatePitch(
        detectedFreq,
        preferSharp: !state.preferFlat,
      );
      detectedNote = assessment.target.note;
      resolvedTarget =
          _targetDetector.detect(detectedFreq, resolvedTarget) ?? detectedNote;
      resolvedTargetFreq = _pitchConverter.noteToFrequency(resolvedTarget);
      centsDev = _pitchConverter.centsDeviation(
        detectedFreq,
        resolvedTargetFreq,
      );
      stateParam = _pitchConverter.determineTuningState(centsDev);
    }

    state = state.copyWith(
      currentFrequency: detectedFreq,
      clearCurrentFrequency: detectedFreq == null,
      detectedNote: detectedNote,
      clearDetectedNote: detectedNote == null,
      targetNote: resolvedTarget,
      targetFrequency: resolvedTargetFreq,
      centsDeviation: centsDev,
      tuningState: stateParam,
      spectrumAmplitudes: result.spectrumAmplitudes,
      correlationValues: result.correlationValues,
      waveformSnapshot: result.waveformSnapshot,
      correlationPlotDataYZeroPosition: corrZero,
      harmonicFrequencies: detectedFreq != null
          ? (result.harmonicFrequencies ?? const [])
          : const [],
      estimatedInharmonicity: detectedFreq != null
          ? result.estimatedInharmonicity
          : 0.0,
      pitchAlgorithm: result.algorithm,
      estimateSource: result.estimateSource,
      phaseRefined: result.phaseRefined,
      sampleRate: result.sampleRate ?? _audioCoordinator.sampleRate,
      frameSeq: state.frameSeq + 1,
      isAudioRunning: _audioCoordinator.isRunning,
    );
  }

  /// Exports recent audio as a WAV snapshot.
  Uint8List? exportWavSnapshot() {
    return _audioCoordinator.exportWavSnapshot(
      durationSeconds: state.preferences.waveWriterDuration,
    );
  }

  // --- Persistence for Custom Instruments and Active Selection ---
  Future<void> loadCustomInstruments() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final data = sp.getString(_kCustomInstrumentsKey);
      var loadedCustom = <Instrument>[];
      if (data != null && data.isNotEmpty) {
        final parsed = InstrumentIO.stringToInstruments(data);
        if (parsed.isOk && parsed.instruments.isNotEmpty) {
          loadedCustom = parsed.instruments;
          state = state.copyWith(customInstruments: loadedCustom);
        }
      }

      final activeId = sp.getInt(_kCurrentInstrumentIdKey);
      if (activeId != null) {
        final all = [...loadedCustom, ...PredefinedInstruments.all];
        final match = all.where((i) => i.stableId == activeId).firstOrNull;
        if (match != null) {
          state = state.copyWith(currentInstrument: match);
        }
      }
    } catch (e) {
      debugPrint('Error loading custom instruments: $e');
    }
  }

  Future<void> _saveCustomInstruments() async {
    try {
      final sp = await SharedPreferences.getInstance();
      final str = InstrumentIO.instrumentsListToString(state.customInstruments);
      await sp.setString(_kCustomInstrumentsKey, str);
    } catch (e) {
      debugPrint('Error saving custom instruments: $e');
    }
  }

  Future<void> _saveCurrentInstrumentId(int stableId) async {
    try {
      final sp = await SharedPreferences.getInstance();
      await sp.setInt(_kCurrentInstrumentIdKey, stableId);
    } catch (e) {
      debugPrint('Error saving current instrument id: $e');
    }
  }

  // --- Persistence for Custom Temperaments (.scl) & Stretch Tunings ---
  Future<void> loadCustomTemperaments() async {
    try {
      final sp = await SharedPreferences.getInstance();
      _activeTemperamentId = sp.getInt(_kCurrentTemperamentIdKey);
      final raw = sp.getString(_kCustomTemperamentsKey);
      if (raw == null || raw.trim().isEmpty) return;

      final parsed = const ScalaParser().parseScl(raw);
      if (!parsed.isOk || parsed.scales.isEmpty) return;

      final baseId = DateTime.now().millisecondsSinceEpoch;
      final loaded = <CustomTemperament>[];
      for (var i = 0; i < parsed.scales.length; i++) {
        loaded.add(
          CustomTemperament.fromScalaScale(
            parsed.scales[i],
            stableId: parsed.scales[i].stableId ?? -(baseId + i + 100),
          ),
        );
      }

      final active = _resolveActiveTemperament(loaded);
      _rebuildPitchConverter(
        state.preferences.referenceFrequency,
        state.preferences.referenceNote,
        state.preferences.toleranceInCents,
        active,
        state.currentStretchTuning,
      );
      final tNote =
          state.targetNote ??
          _defaultTargetFor(state.currentInstrument, state.referenceNote);
      state = state.copyWith(
        customTemperaments: loaded,
        currentTemperament: active,
        targetFrequency: _pitchConverter.noteToFrequency(tNote),
      );
      if (parsed.scales.any((scale) => scale.stableId == null)) {
        await _saveCustomTemperaments(loaded);
      }
    } catch (e) {
      debugPrint('Error loading custom temperaments: $e');
    }
  }

  Future<void> _saveCustomTemperaments(List<Temperament> customList) async {
    try {
      final sp = await SharedPreferences.getInstance();
      if (customList.isEmpty) {
        await sp.remove(_kCustomTemperamentsKey);
        return;
      }
      const serializer = ScalaSerializer();
      final buffer = StringBuffer();
      for (var i = 0; i < customList.length; i++) {
        final t = customList[i];
        if (t is CustomTemperament) {
          if (i > 0) buffer.writeln('!');
          buffer.write(
            serializer.serializeScl(t.toScalaScale(), includeStableId: true),
          );
        }
      }
      await sp.setString(_kCustomTemperamentsKey, buffer.toString());
    } catch (e) {
      debugPrint('Error saving custom temperaments: $e');
    }
  }

  Future<void> loadCustomStretchTunings() async {
    try {
      final sp = await SharedPreferences.getInstance();
      _activeStretchTuningId = sp.getInt(_kCurrentStretchTuningIdKey);
      final raw = sp.getString(_kCustomStretchTuningsKey);
      if (raw == null || raw.trim().isEmpty) return;

      final parsed = StretchTuningIO.parseStretchTunings(raw);
      if (!parsed.isOk || parsed.stretchTunings.isEmpty) return;

      final loaded = List<StretchTuning>.generate(
        parsed.stretchTunings.length,
        (i) {
          final st = parsed.stretchTunings[i];
          if (st.stableId != StretchTuning.noStableId) return st;
          return StretchTuning(
            name: st.name,
            description: st.description,
            unstretchedFrequencies: st.unstretchedFrequencies,
            stretchInCents: st.stretchInCents,
            keys: st.keys,
            stableId: DateTime.now().millisecondsSinceEpoch + i,
          );
        },
      );

      final active = _resolveActiveStretchTuning(loaded);
      _rebuildPitchConverter(
        state.preferences.referenceFrequency,
        state.preferences.referenceNote,
        state.preferences.toleranceInCents,
        state.currentTemperament,
        active,
      );
      final tNote =
          state.targetNote ??
          _defaultTargetFor(state.currentInstrument, state.referenceNote);
      state = state.copyWith(
        customStretchTunings: loaded,
        currentStretchTuning: active,
        targetFrequency: _pitchConverter.noteToFrequency(tNote),
      );
      if (parsed.stretchTunings.any(
        (tuning) => tuning.stableId == StretchTuning.noStableId,
      )) {
        await _saveCustomStretchTunings(loaded);
      }
    } catch (e) {
      debugPrint('Error loading custom stretch tunings: $e');
    }
  }

  Future<void> _saveCustomStretchTunings(List<StretchTuning> customList) async {
    try {
      final sp = await SharedPreferences.getInstance();
      if (customList.isEmpty) {
        await sp.remove(_kCustomStretchTuningsKey);
        return;
      }
      final str = StretchTuningIO.stretchTuningsToString(
        customList,
        includeStableId: true,
      );
      await sp.setString(_kCustomStretchTuningsKey, str);
    } catch (e) {
      debugPrint('Error saving custom stretch tunings: $e');
    }
  }

  void setScientificMode(bool enabled) {
    state.preferences.setScientificMode(enabled);
    state = state.copyWith();
  }

  void setThemeMode(ThemeMode mode) {
    state.preferences.setThemeMode(mode);
    state = state.copyWith();
  }

  void setStaffClef(StaffClef clef) {
    state.preferences.setStaffClef(clef);
    state = state.copyWith();
  }

  void setKeySignature(int keySignature) {
    state.preferences.setKeySignature(keySignature);
    state = state.copyWith();
  }

  void togglePreferFlat() {
    setPreferFlat(!state.preferFlat);
  }

  void setPreferFlat(bool preferFlat) {
    state.preferences.setPreferFlat(preferFlat);
    _rebuildPitchConverter(
      state.preferences.referenceFrequency,
      state.preferences.referenceNote,
      state.preferences.toleranceInCents,
      state.currentTemperament,
      state.currentStretchTuning,
      state.currentInstrument,
      preferFlat,
    );
    state = state.copyWith(preferFlat: preferFlat);
  }

  void setReferenceFrequency(double freq) {
    state.preferences.setReferenceFrequency(freq);
    _rebuildPitchConverter(
      freq,
      state.referenceNote,
      state.preferences.toleranceInCents,
    );
    final tNote =
        state.targetNote ??
        _defaultTargetFor(state.currentInstrument, state.referenceNote);
    state = state.copyWith(
      referenceFrequency: freq,
      targetFrequency: _pitchConverter.noteToFrequency(tNote),
    );
  }

  void setReferenceNote(MusicalNote note) {
    state.preferences.setReferenceNote(note);
    _rebuildPitchConverter(
      state.referenceFrequency,
      note,
      state.preferences.toleranceInCents,
    );
    final tNote =
        state.targetNote ?? _defaultTargetFor(state.currentInstrument, note);
    state = state.copyWith(
      referenceNote: note,
      targetNote: tNote,
      targetFrequency: _pitchConverter.noteToFrequency(tNote),
    );
  }

  void setCurrentInstrument(Instrument instrument) {
    _rebuildPitchConverter(
      state.preferences.referenceFrequency,
      state.preferences.referenceNote,
      state.preferences.toleranceInCents,
      state.currentTemperament,
      state.currentStretchTuning,
      instrument,
      state.preferFlat,
    );
    final tNote = _defaultTargetFor(instrument, state.referenceNote);
    state = state.copyWith(
      currentInstrument: instrument,
      targetNote: tNote,
      targetFrequency: _pitchConverter.noteToFrequency(tNote),
    );
    _saveCurrentInstrumentId(instrument.stableId);
  }

  void addCustomInstrument(Instrument instrument) {
    final list = List<Instrument>.from(state.customInstruments)
      ..add(instrument);
    _rebuildPitchConverter(
      state.preferences.referenceFrequency,
      state.preferences.referenceNote,
      state.preferences.toleranceInCents,
      state.currentTemperament,
      state.currentStretchTuning,
      instrument,
      state.preferFlat,
    );
    final tNote = _defaultTargetFor(instrument, state.referenceNote);
    state = state.copyWith(
      customInstruments: list,
      currentInstrument: instrument,
      targetNote: tNote,
      targetFrequency: _pitchConverter.noteToFrequency(tNote),
    );
    _saveCustomInstruments();
    _saveCurrentInstrumentId(instrument.stableId);
  }

  void updateCustomInstrument(Instrument instrument) {
    final list = List<Instrument>.from(state.customInstruments);
    final idx = list.indexWhere((i) => i.stableId == instrument.stableId);
    if (idx >= 0) {
      list[idx] = instrument;
    }
    final isCurrent = state.currentInstrument.stableId == instrument.stableId;
    if (isCurrent) {
      _rebuildPitchConverter(
        state.preferences.referenceFrequency,
        state.preferences.referenceNote,
        state.preferences.toleranceInCents,
        state.currentTemperament,
        state.currentStretchTuning,
        instrument,
        state.preferFlat,
      );
    }
    state = state.copyWith(
      customInstruments: list,
      currentInstrument: isCurrent ? instrument : null,
    );
    _saveCustomInstruments();
  }

  void deleteCustomInstrument(Instrument instrument) {
    final list = List<Instrument>.from(state.customInstruments)
      ..removeWhere((i) => i.stableId == instrument.stableId);
    final isCurrent = state.currentInstrument.stableId == instrument.stableId;
    final fallback = isCurrent
        ? PredefinedInstruments.guitarStandard
        : state.currentInstrument;
    if (isCurrent) {
      _rebuildPitchConverter(
        state.preferences.referenceFrequency,
        state.preferences.referenceNote,
        state.preferences.toleranceInCents,
        state.currentTemperament,
        state.currentStretchTuning,
        fallback,
        state.preferFlat,
      );
    }
    final tNote = isCurrent
        ? _defaultTargetFor(fallback, state.referenceNote)
        : state.targetNote;
    state = state.copyWith(
      customInstruments: list,
      currentInstrument: fallback,
      targetNote: tNote,
      targetFrequency: tNote != null
          ? _pitchConverter.noteToFrequency(tNote)
          : null,
    );
    _saveCustomInstruments();
    if (isCurrent) {
      _saveCurrentInstrumentId(fallback.stableId);
    }
  }

  /// Replaces the editable list after a batch delete or undo in one state write.
  void replaceCustomInstruments(List<Instrument> instruments) {
    final selected = state.currentInstrument;
    final stillAvailable =
        selected.isPredefined ||
        instruments.any((item) => item.stableId == selected.stableId);
    final next = stillAvailable
        ? selected
        : PredefinedInstruments.guitarStandard;
    if (!stillAvailable) {
      _rebuildPitchConverter(
        state.preferences.referenceFrequency,
        state.preferences.referenceNote,
        state.preferences.toleranceInCents,
        state.currentTemperament,
        state.currentStretchTuning,
        next,
        state.preferFlat,
      );
    }
    final target = stillAvailable
        ? state.targetNote
        : _defaultTargetFor(next, state.referenceNote);
    state = state.copyWith(
      customInstruments: List<Instrument>.unmodifiable(instruments),
      currentInstrument: next,
      targetNote: target,
      targetFrequency: target == null
          ? null
          : _pitchConverter.noteToFrequency(target),
    );
    _saveCustomInstruments();
    if (!stillAvailable) _saveCurrentInstrumentId(next.stableId);
  }

  void setCurrentTemperament(Temperament temperament) {
    state.preferences.setTemperamentName(temperament.name);
    _activeTemperamentId = temperament.stableId;
    _saveActiveId(_kCurrentTemperamentIdKey, temperament.stableId);
    _rebuildPitchConverter(
      state.preferences.referenceFrequency,
      state.preferences.referenceNote,
      state.preferences.toleranceInCents,
      temperament,
    );
    final tNote =
        state.targetNote ??
        _defaultTargetFor(state.currentInstrument, state.referenceNote);
    state = state.copyWith(
      currentTemperament: temperament,
      targetFrequency: _pitchConverter.noteToFrequency(tNote),
    );
  }

  void setRootNote(MusicalNote rootNote) {
    state.preferences.setRootNote(rootNote);
    final updatedTemp = state.currentTemperament.withRootNote(rootNote);
    _rebuildPitchConverter(
      state.preferences.referenceFrequency,
      state.preferences.referenceNote,
      state.preferences.toleranceInCents,
      updatedTemp,
    );
    final tNote =
        state.targetNote ??
        _defaultTargetFor(state.currentInstrument, state.referenceNote);
    state = state.copyWith(
      rootNote: rootNote,
      currentTemperament: updatedTemp,
      targetFrequency: _pitchConverter.noteToFrequency(tNote),
    );
  }

  void addCustomTemperament(CustomTemperament temperament) {
    final list = List<Temperament>.from(state.customTemperaments)
      ..add(temperament);
    state.preferences.setTemperamentName(temperament.name);
    _activeTemperamentId = temperament.stableId;
    _saveActiveId(_kCurrentTemperamentIdKey, temperament.stableId);
    _rebuildPitchConverter(
      state.preferences.referenceFrequency,
      state.preferences.referenceNote,
      state.preferences.toleranceInCents,
      temperament,
    );
    state = state.copyWith(
      customTemperaments: list,
      currentTemperament: temperament,
    );
    _saveCustomTemperaments(list);
  }

  void updateCustomTemperament(CustomTemperament temperament) {
    final list = List<Temperament>.from(state.customTemperaments);
    final idx = list.indexWhere((t) => t.stableId == temperament.stableId);
    if (idx >= 0) {
      list[idx] = temperament;
    } else {
      list.add(temperament);
    }
    final isCurrent = state.currentTemperament.stableId == temperament.stableId;
    if (isCurrent) {
      state.preferences.setTemperamentName(temperament.name);
      _activeTemperamentId = temperament.stableId;
      _saveActiveId(_kCurrentTemperamentIdKey, temperament.stableId);
      _rebuildPitchConverter(
        state.preferences.referenceFrequency,
        state.preferences.referenceNote,
        state.preferences.toleranceInCents,
        temperament,
      );
    }
    state = state.copyWith(
      customTemperaments: list,
      currentTemperament: isCurrent ? temperament : null,
    );
    _saveCustomTemperaments(list);
  }

  void deleteCustomTemperament(Temperament temperament) {
    final list = List<Temperament>.from(state.customTemperaments)
      ..removeWhere(
        (t) => t.stableId == temperament.stableId && t.name == temperament.name,
      );
    final isCurrent =
        state.currentTemperament.stableId == temperament.stableId &&
        state.currentTemperament.name == temperament.name;
    final fallback = isCurrent
        ? PredefinedTemperaments.edo12(rootNote: state.rootNote)
        : state.currentTemperament;
    if (isCurrent) {
      state.preferences.setTemperamentName(fallback.name);
      _activeTemperamentId = fallback.stableId;
      _saveActiveId(_kCurrentTemperamentIdKey, fallback.stableId);
      _rebuildPitchConverter(
        state.preferences.referenceFrequency,
        state.preferences.referenceNote,
        state.preferences.toleranceInCents,
        fallback,
      );
    }
    state = state.copyWith(
      customTemperaments: list,
      currentTemperament: fallback,
    );
    _saveCustomTemperaments(list);
  }

  List<CustomTemperament> importCustomTemperamentsFromScl(String content) {
    final parsed = const ScalaParser().parseScl(content);
    if (!parsed.isOk || parsed.scales.isEmpty) {
      return const [];
    }
    final baseId = DateTime.now().millisecondsSinceEpoch;
    final imported = <CustomTemperament>[];
    for (var i = 0; i < parsed.scales.length; i++) {
      imported.add(
        CustomTemperament.fromScalaScale(
          parsed.scales[i],
          stableId: -(baseId + i + 1),
        ),
      );
    }
    final list = List<Temperament>.from(state.customTemperaments)
      ..addAll(imported);
    state = state.copyWith(customTemperaments: list);
    _saveCustomTemperaments(list);
    return imported;
  }

  void setCurrentStretchTuning(StretchTuning stretchTuning) {
    state.preferences.setStretchTuningName(stretchTuning.name);
    _activeStretchTuningId = stretchTuning.stableId;
    _saveActiveId(_kCurrentStretchTuningIdKey, stretchTuning.stableId);
    _rebuildPitchConverter(
      state.preferences.referenceFrequency,
      state.preferences.referenceNote,
      state.preferences.toleranceInCents,
      state.currentTemperament,
      stretchTuning,
    );
    final tNote =
        state.targetNote ??
        _defaultTargetFor(state.currentInstrument, state.referenceNote);
    state = state.copyWith(
      currentStretchTuning: stretchTuning,
      targetFrequency: _pitchConverter.noteToFrequency(tNote),
    );
  }

  void setCustomStretchTunings(List<StretchTuning> tunings) {
    final current = state.currentStretchTuning;
    final isPredefined =
        current.stableId == PredefinedStretchTunings.idNoStretch ||
        current.stableId == PredefinedStretchTunings.idRailsback;
    final nextActive = isPredefined
        ? current
        : tunings.where((t) => t.stableId == current.stableId).firstOrNull ??
              PredefinedStretchTunings.noStretch();
    final activeChanged = !identical(nextActive, current);
    if (activeChanged) {
      state.preferences.setStretchTuningName(nextActive.name);
      _activeStretchTuningId = nextActive.stableId;
      _saveActiveId(_kCurrentStretchTuningIdKey, nextActive.stableId);
      _rebuildPitchConverter(
        state.preferences.referenceFrequency,
        state.preferences.referenceNote,
        state.preferences.toleranceInCents,
        state.currentTemperament,
        nextActive,
      );
    }
    final targetNote =
        state.targetNote ??
        _defaultTargetFor(state.currentInstrument, state.referenceNote);
    state = state.copyWith(
      customStretchTunings: List<StretchTuning>.unmodifiable(tunings),
      currentStretchTuning: nextActive,
      targetFrequency: activeChanged
          ? _pitchConverter.noteToFrequency(targetNote)
          : state.targetFrequency,
    );
    _saveCustomStretchTunings(tunings);
  }

  void feedPitch(double? frequency, [TuningState? tuningState]) {
    state = state.copyWith(
      currentFrequency: frequency,
      clearCurrentFrequency: frequency == null,
      tuningState: tuningState ?? state.tuningState,
    );
  }

  void updateAcoustics({
    double? frequency,
    TuningState? stateParam,
    Float32List? spectrum,
    Float32List? waveform,
    LineCoordinates? freqData,
    LineCoordinates? corrData,
  }) {
    state = state.copyWith(
      currentFrequency: frequency,
      clearCurrentFrequency: frequency == null,
      tuningState: stateParam ?? state.tuningState,
      spectrumAmplitudes: spectrum ?? state.spectrumAmplitudes,
      waveformSnapshot: waveform ?? state.waveformSnapshot,
      frequencyPlotData: freqData ?? state.frequencyPlotData,
      correlationPlotData: corrData ?? state.correlationPlotData,
    );
  }
}

/// Global provider for TunerController
final tunerControllerProvider =
    NotifierProvider<TunerController, TunerAppState>(TunerController.new);
