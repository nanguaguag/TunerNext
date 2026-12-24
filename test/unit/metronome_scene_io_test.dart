import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/audio/metronome_mixer.dart';
import 'package:tuner_flutter/core/import/incoming_text_file.dart';
import 'package:tuner_flutter/domain/metronome/rhythm.dart';
import 'package:tuner_flutter/domain/metronome/scene.dart';
import 'package:tuner_flutter/domain/metronome/scene_io.dart';

void main() {
  final original = File(
    'test/fixtures/metronome/scenes-6.2.0.txt',
  ).readAsStringSync();
  final roundTrip = File(
    'test/fixtures/metronome/scenes-6.2.0-roundtrip.txt',
  ).readAsStringSync();
  List<dynamic> records() => jsonDecode(original.substring(50));
  String archive(Object data) => '${'6.2.0'.padLeft(50)}\n${jsonEncode(data)}';

  test(
    'Kotlin 6.2.0 SceneIO fixture with signed Long keys, both note lines and all six effects',
    () {
      final scenes = SceneIO.deserialize(original);
      expect(scenes.map((s) => s.title), ['摇摆 🎵', 'Test title 2']);
      final s = scenes.first.snapshot;
      expect(s.bpm, 123.5);
      expect(s.beat, NoteValue.eighth);
      expect(s.beatTuplet, Tuplet.triplet);
      expect(s.rhythm.lines.first.map((n) => n.sound), [
        Drum.sticks,
        Drum.rest,
      ]);
      expect(s.rhythm.lines.first.first.volume, .625);
      expect(s.rhythm.lines.last.first.tuplet, Tuplet.quintuplet);
      expect(s.mutes.single.percent, 35);
      expect(s.mutes.single.startCycle, 3);
      expect(s.volumes.single.volume, .375);
      expect(s.volumes.single.enabled, isFalse);
      expect(s.speeds.single.delta, -5);
      expect(s.speeds.single.stopAtLimit, isTrue);
      expect(s.speeds.single.every, 2);
      expect(s.stops.single.cycles, 9);
      expect(s.tapIns.single.taps, 4);
      expect(s.stopwatches.single.periodMillis, 300);
      expect(s.stopwatches.single.countBars, isTrue);
      expect(s.order, [
        'play',
        'speed',
        'rhythm',
        'mute-1',
        'volume-2',
        'speed-effect-3',
        'stop-4',
        'tap-in-5',
        'stopwatch-6',
      ]);
      expect(s.collapsed, {'speed'});
      expect(scenes.last.snapshot.order, ['play', 'speed', 'rhythm']);
      // The second fixture is the Kotlin reserialization of our export.
      final exported = SceneIO.serialize(scenes);
      expect(exported.substring(0, 51), '${'6.2.0'.padLeft(50)}\n');
      expect(SceneIO.serialize(SceneIO.deserialize(roundTrip)), exported);
      expect(jsonEncode(SceneIO.deserialize(exported)), jsonEncode(scenes));
    },
  );

  test(
    'Every duration and drum round-trips with a moved scene card and a nondefault layout',
    () {
      final notes = [
        for (final drum in Drum.values)
          for (final value in NoteValue.values)
            for (final tuplet in Tuplet.values)
              RhythmNote(
                sound: drum,
                value: value,
                tuplet: tuplet,
                volume: .125,
              ),
      ];
      for (final beat in NoteValue.values) {
        for (final tuplet in Tuplet.values) {
          final snap = PracticeSnapshot(
            rhythm: Rhythm([notes]),
            bpm: 142.125,
            beat: beat,
            beatTuplet: tuplet,
            style: TickStyle.bounce,
            sensitivity: 8,
            sceneIndex: 2,
            order: const ['speed', 'play', 'rhythm'],
            collapsed: const ['rhythm'],
          );
          final text = SceneIO.serialize([
            PracticeScene(99, 'A 🎶 " quoted', snap),
          ]);
          final got = SceneIO.deserialize(text).single;
          expect(jsonEncode(got.snapshot), jsonEncode(snap));
          expect(got.title, 'A 🎶 " quoted');
          expect(got.id, 0);
        }
      }
    },
  );

  test('Imported tuplet beats drive the PCM grid and stopwatch', () {
    final scene = SceneIO.deserialize(original).first.snapshot;
    final tempo = const Tempo(
      bpm: 120,
    ).change(beat: scene.beat, beatTuplet: scene.beatTuplet);
    expect(tempo.beatTicks, 20);
    expect(tempo.change(bpm: 130).beatTicks, 20);
    expect(tempo.change(beat: NoteValue.eighth).beatTicks, 30);
    final mixer = MetronomeMixer(Rhythm.initial(), tempo, {
      Drum.woodblock: Float32List.fromList([1]),
    });
    final pcm = mixer.render(72001);
    expect(
      [
        for (var i = 0; i < pcm.length; i++)
          if (pcm[i] > 0) i,
      ],
      [0, 72000],
    );
    expect(mixer.position(71999).reading.beats, 3);
    expect(mixer.position(72000).reading.beats, 4);
  });

  test(
    'Repeated effect and widget IDs bind by type and occurrence, not by title',
    () {
      final scene = records().first;
      final effects = scene['effects']['effects'] as List;
      final widgets = scene['widgets']['widgets'] as List;
      effects.add({...effects[1] as Map, 'volume': .75});
      widgets.insert(6, {...widgets[5] as Map, 'isExpanded': false});
      final scenes = SceneIO.deserialize(archive([scene, scene]));
      expect(scenes.length, 2);
      final s = scenes.first.snapshot;
      expect(s.volumes.map((v) => v.volume), [.375, .75]);
      expect(s.volumes.map((v) => v.id).toSet().length, 2);
      expect(s.collapsed, {'speed', 'volume-7'});
      final reencoded = jsonDecode(SceneIO.serialize(scenes).substring(50));
      final keys = [
        for (final e in reencoded[0]['effects']['effects']) e['key'],
      ];
      expect(keys.toSet().length, 7);
      expect(reencoded[0]['widgets']['widgets'][6]['effectKey'], 7);
    },
  );

  test('Kotlin omitted defaults, optional widgets and unknown metadata', () {
    final scene = records().last;
    scene['future'] = true;
    scene['effects']['effects'] = [
      {'type': 'ModifySpeedEffect', 'key': 1},
      {'type': 'RandomMuteEffect', 'key': 2},
    ];
    final got = SceneIO.deserialize(archive([scene])).single.snapshot;
    expect(got.speeds.single.delta, 1);
    expect(got.speeds.single.limit, 500);
    expect(got.mutes.single.percent, 50);
    expect(got.order, ['play', 'speed', 'rhythm', 'speed-effect-1', 'mute-2']);
  });

  test('Version 3 pairs and version 4 tagged notes use fixed-width records', () {
    String record(String title) =>
        '${title.padRight(200)}2022-01-0114:04${'105.5'.padLeft(12)}';
    final old =
        '${'3.0.0'.padLeft(50)}${record('Slow')}0 1.0 4 0.25END${record('Mute')}6 0END';
    final scenes = SceneIO.deserialize(old);
    expect(scenes.map((s) => s.title), ['Slow', 'Mute']);
    expect(scenes.first.snapshot.rhythm.lines.single.last.sound, Drum.claves);
    expect(scenes.last.snapshot.rhythm.lines.single.single.sound, Drum.rest);
    final version4 =
        '${'4.3.1'.padLeft(50)}${record('Sync')}${'Eighth'.padRight(30)}#1 2 0.75 SixteenthQuintuplet 1 1 QuarterEND';
    final s = SceneIO.deserialize(version4).single.snapshot;
    expect(s.beat, NoteValue.eighth);
    expect(s.bpm, 105.5);
    expect(s.rhythm.lines.single.first.ticks, 12);
    expect(s.rhythm.lines.single.first.volume, .75);
    expect(
      () => SceneIO.deserialize(old.substring(0, old.length - 1)),
      throwsFormatException,
    );
    expect(
      () => SceneIO.deserialize(version4.replaceFirst('#1', '#8')),
      throwsFormatException,
    );
  });

  test(
    'Truncation, invalid IDs, invalid volume or a corrupt second scene reject the entire file',
    () {
      final broken = records();
      broken.last.remove('effects');
      for (final text in [
        '',
        'unrelated text',
        original.substring(0, original.length - 1),
        archive(broken),
        archive([null]),
        archive({}),
        original.replaceFirst('0.625', 'NaN'),
        original.replaceFirst('0.625', '1.01'),
        original.replaceFirst('16th3', 'unsupported'),
        original.replaceFirst('8th3', 'bad'),
        original.replaceFirst('123.5', '-1'),
        original.replaceFirst('RandomMuteEffect', 'Unknown'),
        original.replaceFirst('"effectKey": 12', '"effectKey": 177'),
        original.replaceFirst('"playAfterNTaps": 4', '"playAfterNTaps": 0'),
        original.replaceFirst(
          '"timePeriodMillis": 300',
          '"timePeriodMillis": 20',
        ),
      ]) {
        expect(() => SceneIO.deserialize(text), throwsFormatException);
      }
      expect(SceneIO.deserialize(archive([])), isEmpty);
      final file = IncomingTextFile(
        'no extension',
        Uint8List.fromList(utf8.encode(archive(broken))),
      );
      expect(file.parse, throwsFormatException);
    },
  );
}
