// Metronome SceneIO / Scene2 text format, including the pre-5.0 reader.
// Adapted from Michael Moessner's Metronome (GPL-3.0).
import 'dart:collection';
import 'dart:convert';

import 'random_mute.dart';
import 'rhythm.dart';
import 'scene.dart';
import 'speed_effect.dart';
import 'stop_playback.dart';
import 'stopwatch_effect.dart';
import 'tap_in.dart';
import 'volume_effect.dart';

typedef _Json = Map<String, dynamic>;
typedef _Duration = (NoteValue, Tuplet);

const _drums = {
  Drum.bass: 'A',
  Drum.snare: 'C',
  Drum.sticks: 'CRim',
  Drum.woodblock: 'EPrime',
  Drum.claves: 'GPrime',
  Drum.hihat: 'HiHat',
  Drum.rest: 'Pause',
};
const _units = {
  NoteValue.quarter: '4th',
  NoteValue.eighth: '8th',
  NoteValue.sixteenth: '16th',
};
const _styles = {
  TickStyle.off: 'Off',
  TickStyle.alternate: 'Alternate',
  TickStyle.bounce: 'Bounce',
  TickStyle.blink: 'Blink',
};

String _duration(NoteValue note, Tuplet tuplet) =>
    _units[note]! + (tuplet == Tuplet.normal ? '' : tuplet.count.toString());

_Duration _parseDuration(String text, {bool legacy = false}) {
  for (final value in NoteValue.values) {
    for (final tuplet in Tuplet.values) {
      if (legacy) {
        if (text.toLowerCase() ==
            value.name + (tuplet == Tuplet.normal ? '' : tuplet.name)) {
          return (value, tuplet);
        }
      } else if (text == _duration(value, tuplet)) {
        return (value, tuplet);
      }
    }
  }
  throw const FormatException('Invalid note duration');
}

double _gain(num n) {
  if (!n.isFinite || n < 0 || n > 1) {
    throw const FormatException('Invalid volume');
  }
  return n.toDouble();
}

String _note(RhythmNote note) =>
    '${_drums[note.sound]}|${_duration(note.value, note.tuplet)}|${note.volume.toStringAsFixed(3)}';

RhythmNote _parseNote(String text) {
  final parts = text.split('|');
  if (parts.length != 3) throw const FormatException('Malformed note');
  final drum =
      _drums.keys.where((d) => _drums[d] == parts.first).firstOrNull ??
      Drum.bass;
  final (value, tuplet) = _parseDuration(parts[1]);
  return RhythmNote(
    sound: drum,
    value: value,
    tuplet: tuplet,
    volume: _gain(double.parse(parts[2])),
  );
}

abstract final class SceneIO {
  static const version = '6.2.0';
  static const _headerLength = 50;
  static final _version = RegExp(r'^(\d+)\.\d+(?:\.\d+)?(?:[-+][\w.-]+)?$');

  static bool looksLikeArchive(String text) =>
      text.length >= _headerLength &&
      _version.hasMatch(text.substring(0, _headerLength).trim());

  static String serialize(Iterable<PracticeScene> scenes) {
    final body = const JsonEncoder.withIndent(
      '    ',
    ).convert(scenes.map(_encode).toList());
    return '${version.padLeft(_headerLength)}\n$body';
  }

  static List<PracticeScene> deserialize(String text) {
    if (text.startsWith('\uFEFF')) text = text.substring(1);
    if (!looksLikeArchive(text)) {
      throw const FormatException('Invalid scene header');
    }
    final major = int.parse(
      text.substring(0, _headerLength).trim().split('.').first,
    );
    final body = text.substring(_headerLength);
    try {
      if (major < 5) return _legacy(body, major);
      // Decode the entire archive before appending anything to the library.
      return [for (final item in jsonDecode(body) as List) _decode(item)];
    } on TypeError {
      throw const FormatException('Invalid scene field');
    } on ArgumentError {
      throw const FormatException('Invalid scene value');
    }
  }

  static _Json _encode(PracticeScene scene) {
    final s = scene.snapshot;
    final items = <String, (String, _Json)>{
      for (final e in s.mutes)
        'mute-${e.id}': (
          'WidgetRandomMute',
          {
            'type': 'RandomMuteEffect',
            'key': e.id,
            'isActivated': e.enabled,
            'muteProbability': e.percent / 100,
            'startAtNthCycle': e.startCycle,
          },
        ),
      for (final e in s.volumes)
        'volume-${e.id}': (
          'WidgetVolume',
          {
            'type': 'VolumeEffect',
            'key': e.id,
            'isActivated': e.enabled,
            'volume': e.volume,
          },
        ),
      for (final e in s.speeds)
        'speed-effect-${e.id}': (
          'WidgetModifyBpm',
          {
            'type': 'ModifySpeedEffect',
            'key': e.id,
            'isActivated': e.enabled,
            'changeSpeedEveryNthCycle': e.every,
            'bpmStep': e.delta,
            'limit': e.limit,
            'stopPlaybackAtLimit': e.stopAtLimit,
          },
        ),
      for (final e in s.stops)
        'stop-${e.id}': (
          'WidgetStopPlayback',
          {
            'type': 'StopPlaybackEffect',
            'key': e.id,
            'isActivated': e.enabled,
            'stopAfterNCycles': e.cycles,
          },
        ),
      for (final e in s.tapIns)
        'tap-in-${e.id}': (
          'WidgetTapIn',
          {
            'type': 'TapInEffect',
            'key': e.id,
            'autoStart': e.autoStart,
            'playAfterNTaps': e.taps,
          },
        ),
      for (final e in s.stopwatches)
        'stopwatch-${e.id}': (
          'WidgetStopwatch',
          {
            'type': 'StopwatchEffect',
            'key': e.id,
            'isActivated': e.enabled,
            'countTime': e.countTime,
            'timePeriodMillis': e.periodMillis,
            'countBeats': e.countBeats,
            'countNoteLines': e.countBars,
          },
        ),
    };
    final effects = [for (final key in s.effectOrder) items[key]!.$2];
    final widgets = <_Json>[];
    final panels = [...s.order]..insert(s.sceneIndex, 'scene');
    for (final name in panels) {
      final expanded = !s.collapsed.contains(name);
      final key = widgets.length;
      switch (name) {
        case 'scene':
          widgets.add({'type': 'WidgetScene', 'key': key, 'isExpanded': false});
        case 'play':
          widgets.add({
            'type': 'WidgetVisualTicks',
            'key': key,
            'tickBarStyle': _styles[s.style],
          });
        case 'speed':
          widgets.add({
            'type': 'WidgetSpeed',
            'key': key,
            'stepsPerCm': s.sensitivity,
            'isExpanded': expanded,
          });
        case 'rhythm':
          widgets.add({
            'type': 'WidgetRhythm',
            'key': key,
            'isExpanded': expanded,
          });
        default:
          final (widget, effect) = items[name]!;
          widgets.add({
            'type': widget,
            'key': key,
            'effectKey': effect['key'],
            if (widget != 'WidgetTapIn') 'isExpanded': expanded,
          });
      }
    }
    widgets.add({'type': 'WidgetAddEffect', 'key': widgets.length});
    return {
      'title': scene.title,
      'beatDurationType': _duration(s.beat, s.beatTuplet),
      'bpm': s.bpm,
      'rhythm': [for (final line in s.rhythm.lines) line.map(_note).join(',')],
      'effects': {'effects': effects},
      'widgets': {'widgets': widgets},
    };
  }

  static PracticeScene _decode(_Json data) {
    final (beat, tuplet) = _parseDuration(data['beatDurationType']);
    final rhythm = Rhythm([
      for (final line in (data['rhythm'] as List).cast<String>())
        line.isEmpty
            ? <RhythmNote>[]
            : line.split(',').map(_parseNote).toList(),
    ]);
    final effects = _Effects();
    for (final effect in (data['effects'] as _Json)['effects'] as List) {
      effects.add(effect);
    }
    final order = <String>[];
    final collapsed = <String>{};
    final seen = <String>{};
    var style = TickStyle.alternate;
    var sensitivity = 3;
    final widgets = data['widgets'] == null
        ? const []
        : (data['widgets'] as _Json)['widgets'] as List;
    for (final item in widgets.cast<_Json>()) {
      final type = item['type'] as String;
      if (item['key'] is! int) {
        throw const FormatException('Invalid widget key');
      }
      final expanded = item['isExpanded'] as bool? ?? true;
      String? name;
      switch (type) {
        case 'WidgetAddEffect':
          continue;
        case 'WidgetScene':
          name = 'scene';
        case 'WidgetPlay':
        case 'WidgetVisualTicks':
          name = 'play';
          final tick = item['tickBarStyle'] as String? ?? 'Alternate';
          style =
              _styles.keys.where((s) => _styles[s] == tick).firstOrNull ??
              TickStyle.alternate;
        case 'WidgetSpeed':
          name = 'speed';
          sensitivity = item['stepsPerCm'] as int? ?? 3;
        case 'WidgetRhythm':
          name = 'rhythm';
        default:
          final matches = effects.links[(type, item['effectKey'] as int)];
          if (matches == null || matches.isEmpty) {
            throw const FormatException('Unmatched effect widget');
          }
          name = matches.removeFirst();
      }
      if (!seen.add(name)) throw const FormatException('Duplicate panel');
      order.add(name);
      if (!expanded &&
          name != 'play' &&
          name != 'scene' &&
          type != 'WidgetTapIn') {
        collapsed.add(name);
      }
    }
    // Older files may omit the widget list or some built-ins.
    order.insertAll(
      0,
      ['scene', 'play', 'speed', 'rhythm'].where((n) => !seen.contains(n)),
    );
    order.addAll(effects.names.where((n) => !seen.contains(n)));
    final sceneIndex = order.indexOf('scene');
    order.removeAt(sceneIndex);
    final snapshot = PracticeSnapshot(
      rhythm: rhythm,
      bpm: (data['bpm'] as num).toDouble(),
      beat: beat,
      beatTuplet: tuplet,
      style: style,
      sensitivity: sensitivity,
      sceneIndex: sceneIndex,
      order: order,
      effectOrder: effects.names,
      collapsed: collapsed,
      mutes: effects.mutes,
      volumes: effects.volumes,
      speeds: effects.speeds,
      stops: effects.stops,
      tapIns: effects.tapIns,
      stopwatches: effects.stopwatches,
    );
    return PracticeScene(0, data['title'], snapshot);
  }

  static List<PracticeScene> _legacy(String body, int major) {
    final scenes = <PracticeScene>[];
    var pos = 0;
    String read(int size) {
      if (pos + size > body.length) {
        throw const FormatException('Truncated scene');
      }
      final field = body.substring(pos, pos + size);
      pos += size;
      return field.trim();
    }

    while (pos < body.length) {
      final title = read(200);
      read(15); // Old date and time fields.
      final bpm = double.parse(read(12));
      final (beat, tuplet) = major >= 4
          ? _parseDuration(read(30), legacy: true)
          : (NoteValue.quarter, Tuplet.normal);
      final end = body.indexOf('END', pos);
      if (end < 0) throw const FormatException('Missing scene terminator');
      final tokens = read(end - pos).split(RegExp(r'\s+'));
      pos += 3;
      final tagged = tokens.first.startsWith('#');
      final version = tagged ? int.parse(tokens.first.substring(1)) : 0;
      if (version != 0 && version != 1) {
        throw const FormatException('Unknown note version');
      }
      final width = version == 1 ? 3 : 2;
      final start = tagged ? 1 : 0;
      if ((tokens.length - start) % width != 0) {
        throw const FormatException('Incomplete note');
      }
      final line = <RhythmNote>[];
      for (var i = start; i < tokens.length; i += width) {
        final type = int.parse(tokens[i]);
        if (type < 0) throw const FormatException('Invalid sound');
        final (value, group) = version == 1
            ? _parseDuration(tokens[i + 2], legacy: true)
            : (NoteValue.quarter, Tuplet.normal);
        line.add(
          RhythmNote(
            sound: Drum.values[type.clamp(0, Drum.values.length - 1)],
            value: value,
            tuplet: group,
            volume: _gain(double.parse(tokens[i + 1])),
          ),
        );
      }
      scenes.add(
        PracticeScene(
          0,
          title,
          PracticeSnapshot(
            rhythm: Rhythm([line]),
            bpm: bpm,
            beat: beat,
            beatTuplet: tuplet,
          ),
        ),
      );
    }
    return scenes;
  }
}

// Kotlin keys are signed Longs. Rebind by widget kind and occurrence so even
// duplicate external keys remain independent after import and re-export.
class _Effects {
  final mutes = <RandomMute>[];
  final volumes = <VolumeEffect>[];
  final speeds = <SpeedEffect>[];
  final stops = <StopPlayback>[];
  final tapIns = <TapIn>[];
  final stopwatches = <StopwatchEffect>[];
  final names = <String>[];
  final links = <(String, int), Queue<String>>{};

  void add(_Json e) {
    final key = e['key'] as int;
    final id = names.length + 1;
    final enabled = e['isActivated'] as bool? ?? true;
    void link(String widget, String prefix) {
      final name = '$prefix-$id';
      names.add(name);
      (links[(widget, key)] ??= Queue<String>()).add(name);
    }

    switch (e['type']) {
      case 'RandomMuteEffect':
        final probability = _gain(e['muteProbability'] ?? .5);
        final start = e['startAtNthCycle'] as int? ?? 0;
        mutes.add(
          RandomMute(
            id: id,
            percent: (probability * 100).round(),
            startCycle: start == 0 ? 1 : start,
            enabled: enabled,
          ),
        );
        link('WidgetRandomMute', 'mute');
      case 'VolumeEffect':
        volumes.add(
          VolumeEffect(
            id: id,
            volume: _gain(e['volume']),
            enabled: e['isActivated'],
          ),
        );
        link('WidgetVolume', 'volume');
      case 'ModifySpeedEffect':
        speeds.add(
          SpeedEffect(
            id: id,
            delta: (e['bpmStep'] as num? ?? 1).toDouble(),
            every: e['changeSpeedEveryNthCycle'] ?? 1,
            limit: (e['limit'] as num? ?? 500).toDouble(),
            stopAtLimit: e['stopPlaybackAtLimit'] ?? false,
            enabled: enabled,
          ),
        );
        link('WidgetModifyBpm', 'speed-effect');
      case 'StopPlaybackEffect':
        stops.add(
          StopPlayback(
            id: id,
            cycles: e['stopAfterNCycles'],
            enabled: e['isActivated'],
          ),
        );
        link('WidgetStopPlayback', 'stop');
      case 'TapInEffect':
        tapIns.add(
          TapIn(id: id, autoStart: e['autoStart'], taps: e['playAfterNTaps']),
        );
        link('WidgetTapIn', 'tap-in');
      case 'StopwatchEffect':
        stopwatches.add(
          StopwatchEffect(
            id: id,
            countTime: e['countTime'],
            periodMillis: e['timePeriodMillis'],
            countBeats: e['countBeats'],
            countBars: e['countNoteLines'],
            enabled: enabled,
          ),
        );
        link('WidgetStopwatch', 'stopwatch');
      default:
        throw const FormatException('Unknown effect');
    }
  }
}
