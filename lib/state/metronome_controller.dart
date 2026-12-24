import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../audio/metronome_mixer.dart';
import '../audio/metronome_player.dart';
import '../audio/metronome_transport.dart';
import '../data/sound_files.dart';
import '../data/preferences/app_preferences.dart';
import '../domain/metronome/feedback.dart';
import '../domain/metronome/random_mute.dart';
import '../domain/metronome/rhythm.dart';
import '../domain/metronome/scene.dart';
import '../domain/metronome/sound_bank.dart';
import '../domain/metronome/speed_effect.dart';
import '../domain/metronome/stop_playback.dart';
import '../domain/metronome/stopwatch_effect.dart';
import '../domain/metronome/tap_in.dart';
import '../domain/metronome/volume_effect.dart';
import 'sound_library.dart';

export '../domain/metronome/scene.dart' show TickStyle;

sealed class PracticePanel {
  String get storageKey;
}

enum MetroPanel implements PracticePanel {
  play,
  speed,
  rhythm;

  @override
  String get storageKey => name;
}

enum ScenePanel implements PracticePanel {
  library;

  @override
  String get storageKey => 'scene';
}

sealed class EffectPanel implements PracticePanel {
  int get id;
}

final class MutePanel extends EffectPanel {
  MutePanel(this._effect);
  RandomMute _effect;
  RandomMute get effect => _effect;

  @override
  int get id => effect.id;
  @override
  String get storageKey => 'mute-$id';
}

final class VolumePanel extends EffectPanel {
  VolumePanel(this._effect);
  VolumeEffect _effect;
  VolumeEffect get effect => _effect;

  @override
  int get id => effect.id;
  @override
  String get storageKey => 'volume-$id';
}

final class SpeedPanel extends EffectPanel {
  SpeedPanel(this._effect);
  SpeedEffect _effect;
  SpeedEffect get effect => _effect;

  @override
  int get id => effect.id;
  @override
  String get storageKey => 'speed-effect-$id';
}

final class StopPanel extends EffectPanel {
  StopPanel(this._effect);
  StopPlayback _effect;
  StopPlayback get effect => _effect;

  @override
  int get id => effect.id;
  @override
  String get storageKey => 'stop-$id';
}

final class TapInPanel extends EffectPanel {
  TapInPanel(this._effect);
  TapIn _effect;
  TapIn get effect => _effect;

  @override
  int get id => effect.id;
  @override
  String get storageKey => 'tap-in-$id';
}

final class StopwatchPanel extends EffectPanel {
  StopwatchPanel(this._effect);
  StopwatchEffect _effect;
  StopwatchEffect get effect => _effect;

  @override
  int get id => effect.id;
  @override
  String get storageKey => 'stopwatch-$id';
}

enum MetroFailure { playback, preferences }

typedef SceneDeletion = ({List<(int, PracticeScene)> removed, int? activeId});

class MetronomeController extends ChangeNotifier {
  MetronomeController({
    MetronomeOutput? output,
    this.transport,
    this.preferences,
    SoundFiles soundFiles = const SoundFiles(),
  }) : _output = output ?? MetronomePlayer() {
    transport?.listen(_remote);
    sounds = SoundLibrary((bank) {
      _output.setBank(bank);
      _applyFeedback();
    }, files: soundFiles);
  }
  late final SoundLibrary sounds;
  final AppPreferences? preferences;
  FeedbackSettings feedback = const FeedbackSettings();

  void _applyFeedback([BankSound? preview]) {
    final output = _output;
    if (output is MetronomePlayer) {
      output.setFeedback(
        FeedbackPlan(feedback, sounds.active, preview: preview),
      );
    }
  }

  void setFeedback(FeedbackSettings settings) {
    feedback = settings;
    _applyFeedback();
    _changed();
  }

  // Match PreferenceGraph: keep the practice, effects, scenes, custom banks,
  // language and all instrument settings. Only restore general preferences.
  void resetPracticeSettings() {
    final prefs = preferences;
    prefs?.resetPracticeAppearance();
    sounds.select(SoundBank.percussion.id);
    setFeedback(const FeedbackSettings());
    const defaults = Tempo();
    setTempo(
      tempo.change(min: defaults.min, max: defaults.max, step: defaults.step),
    );
  }

  static const preferencesKey = 'metronome.practice.v1';
  final MetronomeOutput _output;
  final MetronomeTransport? transport;
  bool _pausedBySystem = false;

  void _remote(String action) {
    if (_disposed) return;
    switch (action) {
      case 'pause':
        _pausedBySystem = true;
        unawaited(_halt());
      case 'play':
        if (_pausedBySystem && !playing && activeRhythm.length > 0) {
          togglePlay();
        } else if (!playing) {
          unawaited(stop());
        }
      case 'stop':
        unawaited(stop());
    }
  }

  void foreground() {
    final output = _output;
    if (output is MetronomePlayer) output.setVisible(true);
  }

  Future<void> background() async {
    final output = _output;
    if (output is MetronomePlayer) output.setVisible(false);
    if (transport == null) return suspend();
    ++_tapSession;
    if (!playing) await _halt();
  }

  final position = ValueNotifier<Playhead?>(null);
  // Held after stopping, including when the last card is offscreen.
  final reading = ValueNotifier<PracticeReading>(emptyReading);
  Tempo tempo = const Tempo();
  int _tempoRevision = 0;
  Rhythm rhythm = Rhythm.initial();
  Rhythm? _draft;
  Rhythm get activeRhythm => _draft ?? rhythm;
  int sensitivity = 3;
  TickStyle style = TickStyle.alternate;
  List<PracticePanel> panels = [...MetroPanel.values];
  final collapsed = <PracticePanel>{};
  int _nextEffectId = 1;
  // The same panel objects in mixer order. Archives may have a different
  // visual order, even for two speed changes applied on the same cycle.
  List<EffectPanel> _effects = [];
  List<RandomMute> get mutes => [
    for (final panel in _effects.whereType<MutePanel>()) panel.effect,
  ];
  List<SpeedEffect> get speeds => [
    for (final panel in _effects.whereType<SpeedPanel>()) panel.effect,
  ];
  List<StopPlayback> get stops => [
    for (final panel in _effects.whereType<StopPanel>()) panel.effect,
  ];
  Iterable<VolumeEffect> get volumes =>
      _effects.whereType<VolumePanel>().map((panel) => panel.effect);
  double get volumeScaling => VolumeEffect.scaling(volumes);
  bool playing = false;
  bool _disposed = false;
  int _session = 0;
  TapInPanel? _preparedFor;
  int _tapSession = 0;
  int get tapSession => _tapSession;
  SharedPreferences? _prefs;
  MetroFailure? failure;
  Timer? _writeDelay;
  Future<void> _writing = Future.value();

  // The scene card can move among the existing v1 practice panels.
  int _sceneIndex = 0;
  List<PracticePanel> get displayPanels =>
      [...panels]..insert(_sceneIndex, ScenePanel.library);
  final _scenes = <PracticeScene>[];
  List<PracticeScene> get scenes => List.unmodifiable(_scenes);
  int _nextSceneId = 1;
  int? _activeId;
  int get sceneIndex => _scenes.indexWhere((scene) => scene.id == _activeId);
  PracticeScene? get activeScene =>
      _scenes.where((s) => s.id == _activeId).firstOrNull;
  bool get sceneModified =>
      !(activeScene?.snapshot.matchesMusic(snapshot()) ?? true);
  bool compactScenes = false;
  TickStyle? sceneStyle;

  PracticeSnapshot snapshot() => PracticeSnapshot(
    rhythm: rhythm,
    bpm: tempo.bpm,
    beat: tempo.beat,
    beatTuplet: tempo.beatTuplet,
    style: style,
    sensitivity: sensitivity,
    sceneIndex: _sceneIndex,
    order: panels.map((p) => p.storageKey),
    effectOrder: _effects.map((p) => p.storageKey),
    collapsed: collapsed.map((p) => p.storageKey),
    mutes: mutes,
    volumes: volumes,
    speeds: speeds,
    stops: stops,
    tapIns: _effects.whereType<TapInPanel>().map((p) => p.effect),
    stopwatches: _effects.whereType<StopwatchPanel>().map((p) => p.effect),
  );

  void _restore(PracticeSnapshot saved, Tempo limits) {
    final available = <String, PracticePanel>{
      for (final p in MetroPanel.values) p.storageKey: p,
    };
    var nextId = 1;
    for (final p in <EffectPanel>[
      ...saved.mutes.map(MutePanel.new),
      ...saved.volumes.map(VolumePanel.new),
      ...saved.speeds.map(SpeedPanel.new),
      ...saved.stops.map(StopPanel.new),
      ...saved.tapIns.map(TapInPanel.new),
      ...saved.stopwatches.map(StopwatchPanel.new),
    ]) {
      available[p.storageKey] = p;
      if (p.id >= nextId) nextId = p.id + 1;
    }
    final order = [for (final key in saved.order) available[key]!];
    final folded = [for (final key in saved.collapsed) available[key]!];
    tempo = limits.change(
      bpm: saved.bpm,
      beat: saved.beat,
      beatTuplet: saved.beatTuplet,
    );
    _draft = null;
    rhythm = saved.rhythm;
    style = saved.style;
    sensitivity = saved.sensitivity;
    _sceneIndex = saved.sceneIndex;
    panels = order;
    _effects = [
      for (final key in saved.effectOrder) available[key]! as EffectPanel,
    ];
    collapsed
      ..clear()
      ..addAll(folded);
    _nextEffectId = nextId;
  }

  void saveScene(String title, PracticeSnapshot captured) {
    final id = _nextSceneId++;
    _scenes.add(PracticeScene(id, title, captured));
    _activeId = id;
    _changed();
  }

  void appendScenes(List<PracticeScene> incoming) {
    if (incoming.isEmpty) return;
    for (final scene in incoming) {
      _scenes.add(PracticeScene(_nextSceneId++, scene.title, scene.snapshot));
    }
    _changed();
  }

  void overwriteScene() {
    final scene = activeScene;
    if (scene == null) return;
    _scenes[sceneIndex] = PracticeScene(scene.id, scene.title, snapshot());
    _changed();
  }

  void detachScene() {
    _activeId = null;
    _changed();
  }

  void renameScene(int id, String title, {bool copy = false}) {
    final index = _scenes.indexWhere((s) => s.id == id);
    if (index < 0) return;
    final snapshot = _scenes[index].snapshot;
    if (copy) {
      _scenes.insert(index + 1, PracticeScene(_nextSceneId++, title, snapshot));
    } else {
      _scenes[index] = PracticeScene(id, title, snapshot);
    }
    _changed();
  }

  // Traverse from the leading edge so adjacent selected scenes move as a unit.
  int? moveScenes(Set<int> ids, int direction) {
    if (direction != 1 && direction != -1) throw ArgumentError.value(direction);
    int? first;
    for (
      var i = direction < 0 ? 1 : _scenes.length - 2;
      i >= 0 && i < _scenes.length;
      i -= direction
    ) {
      final target = i + direction;
      if (ids.contains(_scenes[i].id) && !ids.contains(_scenes[target].id)) {
        final item = _scenes[i];
        _scenes[i] = _scenes[target];
        _scenes[target] = item;
        first ??= target;
      }
    }
    if (first != null) _changed();
    return first;
  }

  SceneDeletion deleteScenes(Set<int> ids) {
    final removed = [
      for (final (index, scene) in _scenes.indexed)
        if (ids.contains(scene.id)) (index, scene),
    ];
    final active = ids.contains(_activeId) ? _activeId : null;
    if (removed.isNotEmpty) {
      _scenes.removeWhere((s) => ids.contains(s.id));
      if (active != null) _activeId = null;
      _changed();
    }
    return (removed: removed, activeId: active);
  }

  // Merge the removed entries back. A pending undo must not lose later edits
  // or imports, or interrupt a different scene that is now playing.
  void undoSceneDeletion(SceneDeletion deletion) {
    final ids = _scenes.map((s) => s.id).toSet();
    for (final (index, scene) in deletion.removed) {
      if (ids.add(scene.id)) {
        _scenes.insert(index.clamp(0, _scenes.length), scene);
      }
    }
    _activeId ??= deletion.activeId;
    _changed();
  }

  void selectScene(int id) {
    final scene = _scenes.where((s) => s.id == id).firstOrNull;
    if (scene == null) return;
    final resume = playing;
    // Invalidate queued reports and armed taps even on reselect. Starting
    // a new line resets effect origins and the stopwatch together.
    ++_session;
    ++_tapSession;
    ++_tempoRevision;
    _preparedFor = null;
    unawaited(_output.stop());
    playing = false;
    position.value = null;
    _restore(scene.snapshot, tempo);
    _activeId = scene.id;
    if (resume) togglePlay();
    _changed();
  }

  void setSceneStyle(TickStyle? value) {
    sceneStyle = value;
    _changed();
  }

  void toggleSceneView() {
    compactScenes = !compactScenes;
    _changed();
  }

  Future<void> load() async {
    await sounds.load();
    try {
      final prefs = _prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(preferencesKey);
      if (raw == null) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      feedback = FeedbackSettings.fromJson(data['feedback']);
      _applyFeedback();
      // The library shares one preference with the working score. Validate
      // it as a whole, then keep it even if the working score needs a reset.
      final scenes = <PracticeScene>[];
      final ids = <int>{};
      var nextId = 1;
      for (final record in data['scenes'] as List? ?? const []) {
        final scene = PracticeScene.fromJson(record);
        if (scene.id < 1 || !ids.add(scene.id)) {
          throw const FormatException('Invalid scene ID');
        }
        if (scene.id >= nextId) nextId = scene.id + 1;
        scenes.add(scene);
      }
      _scenes
        ..clear()
        ..addAll(scenes);
      _nextSceneId = nextId;
      _activeId = null;
      compactScenes = data['compactScenes'] == true;
      sceneStyle = TickStyle.values
          .where((style) => style.name == data['sceneStyle'])
          .firstOrNull;
      final saved = PracticeSnapshot.fromJson(data);
      final limits = tempo.change(
        step: (data['step'] as num).toDouble(),
        min: (data['min'] as num).toDouble(),
        max: (data['max'] as num).toDouble(),
      );
      _restore(saved, limits);
      final active = data['activeScene'];
      if (active is int && ids.contains(active)) _activeId = active;
    } catch (error) {
      debugPrint('Metronome settings: $error');
      failure = MetroFailure.preferences;
    }
  }

  void _changed() {
    transport?.update(tempo);
    notifyListeners();
    _writeDelay?.cancel();
    _writeDelay = Timer(const Duration(milliseconds: 150), flush);
  }

  Future<void> flush() async {
    if (_writeDelay != null) {
      _writeDelay?.cancel();
      _writeDelay = null;
      _writing = _writing.then((_) => _save());
    }
    await Future.wait([_writing, sounds.flush()]);
  }

  Future<void> _save() async {
    try {
      final data = jsonEncode({
        ...snapshot().toJson(),
        'feedback': feedback,
        'step': tempo.step,
        'min': tempo.min,
        'max': tempo.max,
        'scenes': _scenes,
        'activeScene': _activeId,
        'compactScenes': compactScenes,
        'sceneStyle': sceneStyle?.name,
      });
      final prefs = _prefs ??= await SharedPreferences.getInstance();
      if (!await prefs.setString(preferencesKey, data)) {
        throw StateError('Failed to save practice settings');
      }
      if (!_disposed && failure == MetroFailure.preferences) {
        failure = null;
        notifyListeners();
      }
    } catch (error) {
      if (_disposed) return;
      failure = MetroFailure.preferences;
      notifyListeners();
    }
  }

  void setStyle(TickStyle value) {
    style = value;
    _changed();
  }

  void setSensitivity(int value) {
    sensitivity = value;
    _changed();
  }

  void addMute({required int percent, required int startCycle}) {
    final panel = MutePanel(
      RandomMute(id: _nextEffectId++, percent: percent, startCycle: startCycle),
    );
    _addEffect(panel);
  }

  void editMute(
    MutePanel panel, {
    int? percent,
    int? startCycle,
    bool? enabled,
  }) {
    panel._effect = panel.effect.copyWith(
      percent: percent,
      startCycle: startCycle,
      enabled: enabled,
    );
    _effectChanged(panel);
  }

  void addVolume() {
    final panel = VolumePanel(VolumeEffect(id: _nextEffectId++));
    _addEffect(panel);
  }

  void editVolume(VolumePanel panel, {double? volume, bool? enabled}) {
    panel._effect = panel.effect.copyWith(volume: volume, enabled: enabled);
    _effectChanged(panel);
  }

  void addSpeed({
    required double delta,
    required int every,
    required double limit,
    required bool stopAtLimit,
  }) {
    final panel = SpeedPanel(
      SpeedEffect(
        id: _nextEffectId++,
        delta: delta,
        every: every,
        limit: limit,
        stopAtLimit: stopAtLimit,
      ),
    );
    _addEffect(panel);
  }

  void editSpeed(
    SpeedPanel panel, {
    double? delta,
    int? every,
    double? limit,
    bool? stopAtLimit,
    bool? enabled,
  }) {
    panel._effect = panel.effect.copyWith(
      delta: delta,
      every: every,
      limit: limit,
      stopAtLimit: stopAtLimit,
      enabled: enabled,
    );
    _effectChanged(panel);
  }

  void addStop({required int cycles}) {
    final panel = StopPanel(StopPlayback(id: _nextEffectId++, cycles: cycles));
    _addEffect(panel);
  }

  void editStop(StopPanel panel, {int? cycles, bool? enabled}) {
    panel._effect = panel.effect.copyWith(cycles: cycles, enabled: enabled);
    _effectChanged(panel);
  }

  void addTapIn() {
    _addEffect(TapInPanel(TapIn(id: _nextEffectId++)));
  }

  void editTapIn(
    TapInPanel panel, {
    required bool autoStart,
    required int taps,
  }) {
    panel._effect = TapIn(id: panel.id, autoStart: autoStart, taps: taps);
    _changed();
  }

  void prepareTapIn(TapInPanel panel) {
    if (playing) return;
    _preparedFor = panel;
    _output.prepare();
  }

  void cancelTapIn(TapInPanel panel) {
    if (_preparedFor != panel) return;
    _preparedFor = null;
    unawaited(_output.stop());
  }

  void addStopwatch({
    bool countTime = true,
    int periodMillis = 1000,
    bool countBars = false,
    bool countBeats = false,
  }) {
    final effect = StopwatchEffect(
      id: _nextEffectId,
      countTime: countTime,
      periodMillis: periodMillis,
      countBars: countBars,
      countBeats: countBeats,
    );
    _nextEffectId++;
    _addEffect(StopwatchPanel(effect));
  }

  void editStopwatch(
    StopwatchPanel panel, {
    bool? countTime,
    int? periodMillis,
    bool? countBars,
    bool? countBeats,
    bool? enabled,
  }) {
    panel._effect = panel.effect.copyWith(
      countTime: countTime,
      periodMillis: periodMillis,
      countBars: countBars,
      countBeats: countBeats,
      enabled: enabled,
    );
    _changed();
  }

  void _addEffect(EffectPanel panel) {
    panels.add(panel);
    _effects.add(panel);
    _effectChanged(panel);
  }

  void deleteEffect(EffectPanel panel) {
    final index = panels.indexOf(panel);
    if (index < 0) return;
    if (index < _sceneIndex) _sceneIndex--;
    panels.removeAt(index);
    _effects.remove(panel);
    collapsed.remove(panel);
    _effectChanged(panel);
  }

  void _effectChanged(EffectPanel panel) {
    if (panel is VolumePanel) {
      _output.setVolume(volumeScaling);
    } else if (playing && panel is! TapInPanel && panel is! StopwatchPanel) {
      _output.update(_score());
    }
    _changed();
  }

  void move(PracticePanel panel, int delta) {
    final order = displayPanels;
    final index = order.indexOf(panel);
    if (index < 0 || index + delta < 0 || index + delta >= order.length) return;
    final crossed = order[index + delta];
    order.removeAt(index);
    order.insert(index + delta, panel);
    _sceneIndex = order.indexOf(ScenePanel.library);
    order.removeAt(_sceneIndex);
    panels = order;
    if (panel is EffectPanel) {
      if (crossed is EffectPanel) {
        _effects.remove(panel);
        _effects.insert(_effects.indexOf(crossed) + (delta > 0 ? 1 : 0), panel);
      }
      _effectChanged(panel);
    } else {
      _changed();
    }
  }

  void toggleCollapsed(PracticePanel panel) {
    if (!collapsed.remove(panel)) collapsed.add(panel);
    _changed();
  }

  void setTempo(Tempo value, {int? syncMicros}) {
    _tempoRevision++;
    tempo = value;
    if (playing) _output.update(_score(syncMicros));
    _changed();
  }

  void previewDraft(Rhythm? value) {
    _draft = value;
    if (activeRhythm.length == 0) {
      unawaited(stop());
    } else if (playing) {
      _output.update(_score());
    }
  }

  void finishEdit(Rhythm? saved) {
    if (saved != null) rhythm = saved;
    previewDraft(null);
    if (saved != null) _changed();
  }

  Score _score([int? syncMicros]) => (
    rhythm: activeRhythm,
    tempo: tempo,
    tempoRevision: _tempoRevision,
    syncMicros: syncMicros,
    mutes: mutes,
    speeds: speeds,
    stops: stops,
  );

  void togglePlay() {
    if (playing) {
      unawaited(stop());
    } else if (activeRhythm.length > 0) {
      _preparedFor = null;
      reading.value = emptyReading;
      _pausedBySystem = false;
      playing = true;
      if (failure == MetroFailure.playback) failure = null;
      notifyListeners();
      unawaited(_play(_score(), false));
    }
  }

  void audition(RhythmNote note) {
    if (playing) return;
    _preparedFor = null;
    unawaited(_play(_single(note), true));
  }

  void cancelPreview() {
    if (_disposed || playing) return;
    ++_session;
    unawaited(_output.stop());
  }

  Future<bool> previewSound(BankSound sound) async {
    if (playing || _disposed) return false;
    final id = ++_session;
    _preparedFor = null;
    await _output.stop();
    if (id != _session) return false;
    final samples = await sounds.samples(sound);
    if (samples == null || id != _session) return false;
    if (samples.isEmpty) return true;
    await _play(
      _single(const RhythmNote()),
      true,
      preview: samples,
      previewSound: sound,
    );
    return failure != MetroFailure.playback;
  }

  Score _single(RhythmNote note) => (
    rhythm: Rhythm([
      [note],
    ]),
    tempo: tempo,
    tempoRevision: _tempoRevision,
    syncMicros: null,
    mutes: const <RandomMute>[],
    speeds: const <SpeedEffect>[],
    stops: const <StopPlayback>[],
  );

  Future<void> _play(
    Score score,
    bool once, {
    Float32List? preview,
    BankSound? previewSound,
  }) async {
    final id = ++_session;
    try {
      if (!once && transport != null) {
        await transport!.begin(tempo);
        if (id != _session) return;
        // Edits during focus acquisition belong to the first rendered block.
        score = _score();
      }
      // Audition the editor's mapping independently of practice effects.
      if (preview != null && failure == MetroFailure.playback) failure = null;
      _applyFeedback(previewSound);
      _output.setVolume(preview == null ? volumeScaling : 1);
      await _output.play(
        score,
        (head) {
          if (id != _session) return;
          if (!once) reading.value = head.reading;
          position.value = head;
          // Don't echo automatic steps back into already buffered audio, or
          // overwrite a more recent wheel/tap change with a delayed report.
          if (head.tempoRevision == _tempoRevision && head.bpm != tempo.bpm) {
            tempo = tempo.change(bpm: head.bpm);
            _changed();
          }
        },
        once: once,
        preview: preview,
      );
    } catch (error) {
      if (id != _session) return;
      // Focus denial can happen after tap-in pre-opened a silent sink.
      unawaited(_output.stop());
      debugPrint('Metronome playback: $error');
      failure = MetroFailure.playback;
    }
    if (id != _session) return;
    if (!once) unawaited(transport?.end());
    playing = false;
    position.value = null;
    notifyListeners();
  }

  Future<void> suspend() {
    // PracticeTabs retains the offstage screen. Discard taps across visits.
    _tapSession++;
    return stop();
  }

  Future<void> stop() async {
    _pausedBySystem = false;
    await Future.wait([if (transport != null) transport!.end(), _halt()]);
  }

  Future<void> _halt() {
    ++_session;
    _preparedFor = null;
    playing = false;
    position.value = null;
    notifyListeners();
    return _output.stop();
  }

  @override
  void dispose() {
    _disposed = true;
    _preparedFor = null;
    ++_session;
    unawaited(flush());
    sounds.dispose();
    transport?.dispose();
    unawaited(_output.stop());
    position.dispose();
    reading.dispose();
    super.dispose();
  }
}
