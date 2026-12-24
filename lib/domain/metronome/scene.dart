// Adapted from Metronome Scene and WidgetList (GPL-3.0).
import 'dart:convert';

import 'random_mute.dart';
import 'rhythm.dart';
import 'speed_effect.dart';
import 'stop_playback.dart';
import 'stopwatch_effect.dart';
import 'tap_in.dart';
import 'volume_effect.dart';

enum TickStyle { off, alternate, bounce, blink }

/// A scene stores the musical settings and widget layout. BPM limits and
/// quantization are preferences of the player, shared across scenes.
class PracticeSnapshot {
  PracticeSnapshot({
    required this.rhythm,
    required this.bpm,
    required this.beat,
    this.beatTuplet = Tuplet.normal,
    this.style = TickStyle.alternate,
    this.sensitivity = 3,
    this.sceneIndex = 0,
    Iterable<String>? order,
    Iterable<String>? effectOrder,
    Iterable<String> collapsed = const [],
    Iterable<RandomMute> mutes = const [],
    Iterable<VolumeEffect> volumes = const [],
    Iterable<SpeedEffect> speeds = const [],
    Iterable<StopPlayback> stops = const [],
    Iterable<TapIn> tapIns = const [],
    Iterable<StopwatchEffect> stopwatches = const [],
  }) : collapsed = Set.unmodifiable(collapsed),
       mutes = List.unmodifiable(mutes),
       volumes = List.unmodifiable(volumes),
       speeds = List.unmodifiable(speeds),
       stops = List.unmodifiable(stops),
       tapIns = List.unmodifiable(tapIns),
       stopwatches = List.unmodifiable(stopwatches) {
    final defaults = [
      'play',
      'speed',
      'rhythm',
      for (final e in this.mutes) 'mute-${e.id}',
      for (final e in this.volumes) 'volume-${e.id}',
      for (final e in this.speeds) 'speed-effect-${e.id}',
      for (final e in this.stops) 'stop-${e.id}',
      for (final e in this.tapIns) 'tap-in-${e.id}',
      for (final e in this.stopwatches) 'stopwatch-${e.id}',
    ];
    final ids = {
      for (final e in this.mutes) e.id,
      for (final e in this.volumes) e.id,
      for (final e in this.speeds) e.id,
      for (final e in this.stops) e.id,
      for (final e in this.tapIns) e.id,
      for (final e in this.stopwatches) e.id,
    };
    if (ids.length != defaults.length - 3) {
      throw const FormatException('Duplicate effect ID');
    }
    final keys = (order ?? defaults).toList();
    final set = keys.toSet();
    final effects = defaults.skip(3).toSet();
    this.effectOrder = List.unmodifiable(
      effectOrder ?? keys.where(effects.contains),
    );
    if (!bpm.isFinite ||
        bpm <= 0 ||
        rhythm.length == 0 ||
        keys.length != defaults.length ||
        !set.containsAll(defaults) ||
        this.effectOrder.length != effects.length ||
        !this.effectOrder.toSet().containsAll(effects) ||
        !set.containsAll(this.collapsed) ||
        sceneIndex < 0 ||
        sceneIndex > keys.length ||
        sensitivity < 1 ||
        sensitivity > 10) {
      throw const FormatException('Invalid practice settings');
    }
    this.order = List.unmodifiable(keys);
  }

  final Rhythm rhythm;
  final double bpm;
  final NoteValue beat;
  final Tuplet beatTuplet;
  final TickStyle style;
  final int sensitivity, sceneIndex;
  late final List<String> order;
  // In Kotlin, moving a widget need not move its effect in the mixer.
  late final List<String> effectOrder;
  final Set<String> collapsed;
  final List<RandomMute> mutes;
  final List<VolumeEffect> volumes;
  final List<SpeedEffect> speeds;
  final List<StopPlayback> stops;
  final List<TapIn> tapIns;
  final List<StopwatchEffect> stopwatches;

  Map<String, Object> get _effects => {
    'effectOrder': effectOrder,
    'mutes': mutes,
    'volumes': volumes,
    'speeds': speeds,
    'stops': stops,
    'tapIns': tapIns,
    'stopwatches': stopwatches,
  };

  // The original scene indicator ignores purely visual changes.
  bool matchesMusic(PracticeSnapshot other) =>
      bpm == other.bpm &&
      beat == other.beat &&
      beatTuplet == other.beatTuplet &&
      (identical(rhythm, other.rhythm) ||
          jsonEncode(rhythm.lines) == jsonEncode(other.rhythm.lines)) &&
      jsonEncode(_effects) == jsonEncode(other._effects);

  Map<String, Object> toJson() => {
    'lines': rhythm.lines,
    'bpm': bpm,
    'beat': beat.name,
    'beatTuplet': beatTuplet.name,
    'style': style.name,
    'sensitivity': sensitivity,
    'sceneIndex': sceneIndex,
    'panels': order,
    'collapsed': collapsed.toList(),
    ..._effects,
  };

  factory PracticeSnapshot.fromJson(Map<String, dynamic> data) {
    // Practice v1 originally only stored the three fixed panels.
    List<T> effects<T>(String key, T Function(Map<String, dynamic>) parse) => [
      for (final item in data[key] as List? ?? const []) parse(item),
    ];
    return PracticeSnapshot(
      rhythm: Rhythm([
        for (final line in data['lines'] as List)
          [for (final note in line as List) RhythmNote.fromJson(note)],
      ]),
      bpm: (data['bpm'] as num).toDouble(),
      beat: NoteValue.values.byName(data['beat']),
      beatTuplet: Tuplet.values.byName(data['beatTuplet'] ?? 'normal'),
      style: TickStyle.values.byName(data['style']),
      sensitivity: (data['sensitivity'] as int).clamp(1, 10),
      sceneIndex: data['sceneIndex'] ?? 0,
      order: (data['panels'] as List).cast<String>(),
      effectOrder: (data['effectOrder'] as List?)?.cast<String>(),
      collapsed: (data['collapsed'] as List).cast<String>(),
      mutes: effects('mutes', RandomMute.fromJson),
      volumes: effects('volumes', VolumeEffect.fromJson),
      speeds: effects('speeds', SpeedEffect.fromJson),
      stops: effects('stops', StopPlayback.fromJson),
      tapIns: effects('tapIns', TapIn.fromJson),
      stopwatches: effects('stopwatches', StopwatchEffect.fromJson),
    );
  }
}

class PracticeScene {
  const PracticeScene(this.id, this.title, this.snapshot);

  final int id;
  final String title;
  final PracticeSnapshot snapshot;

  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'snapshot': snapshot,
  };
  factory PracticeScene.fromJson(Map<String, dynamic> data) => PracticeScene(
    data['id'],
    data['title'],
    PracticeSnapshot.fromJson(data['snapshot']),
  );
}
