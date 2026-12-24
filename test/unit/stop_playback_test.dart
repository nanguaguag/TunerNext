import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/audio/metronome_mixer.dart';
import 'package:tuner_flutter/domain/metronome/random_mute.dart';
import 'package:tuner_flutter/domain/metronome/rhythm.dart';
import 'package:tuner_flutter/domain/metronome/speed_effect.dart';
import 'package:tuner_flutter/domain/metronome/stop_playback.dart';

void main() {
  const tempo = Tempo(bpm: 120);
  const beat = 24000;
  const note = RhythmNote();
  final one = Rhythm.initial();
  final samples = {
    Drum.woodblock: Float32List.fromList([.25, -.125]),
  };
  final twice = StopPlayback(id: 1, cycles: 2);

  test('Defaults and stored values match the positive Android Int range', () {
    expect(StopPlayback(id: 4).cycles, 16);
    final last = twice.copyWith(cycles: 2147483647, enabled: false);
    expect(StopPlayback.fromJson(last.toJson()).toJson(), last.toJson());
    expect(() => StopPlayback(id: 0), throwsFormatException);
    for (final n in [-1, 0, 2147483648]) {
      expect(() => twice.copyWith(cycles: n), throwsFormatException);
    }
  });

  test(
    'Stops at the longest line boundary, after rests and simultaneous notes',
    () {
      final rhythm = Rhythm([
        [note, note, const RhythmNote(sound: Drum.rest)],
        [note],
      ]);
      final mixer = MetronomeMixer(rhythm, tempo, samples, stops: [twice]);
      final pcm = mixer.render(6 * beat);
      expect(
        [
          for (var i = 0; i < pcm.length; i++)
            if (pcm[i] > 0) i,
        ],
        [0, beat, 3 * beat, 4 * beat],
      );
      expect(pcm[3 * beat], .5);
      expect(mixer.finished, isFalse);
      expect(mixer.render(1).single, 0);
      expect(mixer.finished, isTrue);
      expect(mixer.position(0).stopCountdowns, {1: 2});
      expect(mixer.position(3 * beat - 1).stopCountdowns, {1: 2});
      expect(mixer.position(3 * beat).stopCountdowns, {1: 1});
      expect(mixer.position(6 * beat - 1).stopCountdowns, {1: 1});
      final drained = mixer.position(6 * beat);
      expect(drained.stopCountdowns, {1: 0});
      expect(drained.column, 2);
      expect(drained.beat, 5);
      expect(mixer.render(beat).every((s) => s == 0), isTrue);
    },
  );

  test('Zero gain and random mute still count, previews bypass stops', () {
    final mixer = MetronomeMixer(
      one,
      tempo,
      samples,
      mutes: [RandomMute(id: 3, percent: 100, startCycle: 2)],
      stops: [twice],
      volumeScaling: 0,
    );
    expect(mixer.render(beat).every((s) => s == 0), isTrue);
    mixer.volumeScaling = 1;
    expect(mixer.render(beat + 1).every((s) => s == 0), isTrue);
    expect(mixer.position(beat).muteCountdowns, {3: 0});
    expect(mixer.position(beat).stopCountdowns, {1: 1});
    expect(mixer.finished, isTrue);
    final preview = MetronomeMixer(
      one,
      tempo,
      samples,
      once: true,
      stops: [twice],
    );
    expect(preview.render(2), [.25, -.125]);
    expect(preview.position(0).stopCountdowns, isEmpty);
    expect(preview.finished, isTrue);
  });

  test(
    'Drains the last voice without starting another cycle across blocks',
    () {
      final tail = Float32List(beat + 3)
        ..[0] = .5
        ..[beat + 2] = .125;
      final mixer = MetronomeMixer(
        one,
        tempo,
        {Drum.woodblock: tail},
        stops: [twice.copyWith(cycles: 1)],
      );
      expect(mixer.render(beat + 1).last, 0);
      expect(mixer.finished, isFalse);
      expect(mixer.position(beat).stopCountdowns, {1: 0});
      expect(mixer.render(2), [0, .125]);
      expect(mixer.finished, isTrue);
    },
  );

  test(
    'Adding mid-cycle, moving and editing preserve independent starting points',
    () {
      final two = Rhythm([
        [note, note],
      ]);
      final other = StopPlayback(id: 2, cycles: 6);
      final mixer = MetronomeMixer(two, tempo, samples, stops: [other]);
      mixer.render(beat * 2 + 1);
      mixer.configure(two, tempo, stops: [twice, other]);
      // The second note of this cycle is the first onset seen by the new stop.
      expect(mixer.render(beat * 2).last, .25);
      expect(mixer.position(beat * 3).stopCountdowns, {1: 2, 2: 5});
      expect(mixer.position(beat * 4).stopCountdowns, {1: 1, 2: 4});
      mixer.configure(two, tempo, stops: [other, twice.copyWith(cycles: 3)]);
      expect(mixer.position(beat * 4 + 1).stopCountdowns, {1: 2, 2: 4});
      expect(mixer.render(beat * 2).last, .25);
      expect(mixer.position(beat * 6).stopCountdowns, {1: 1, 2: 3});
      expect(mixer.render(beat * 2).last, 0);
      expect(mixer.finished, isTrue);
      expect(mixer.position(beat * 8).stopCountdowns, {1: 0, 2: 2});
    },
  );

  test('Rapid re-enable starts over and deleting clears queued badges', () {
    final mixer = MetronomeMixer(one, tempo, samples, stops: [twice]);
    mixer.render(beat + 1);
    expect(mixer.position(0).stopCountdowns, {1: 2});
    mixer.configure(one, tempo, stops: [twice.copyWith(enabled: false)]);
    expect(mixer.position(1).stopCountdowns, isEmpty);
    mixer.configure(one, tempo, stops: [twice]);
    expect(mixer.render(beat).last, .25);
    expect(mixer.position(beat).stopCountdowns, {1: 2});
    expect(mixer.position(beat * 2).stopCountdowns, {1: 2});
    expect(mixer.render(beat).last, .25);
    mixer.configure(one, tempo, stops: []);
    expect(mixer.position(beat * 3).stopCountdowns, isEmpty);
    expect(mixer.render(beat).last, .25);
    expect(mixer.finished, isFalse);
    final restarted = MetronomeMixer(one, tempo, samples, stops: [twice]);
    restarted.render(1);
    expect(restarted.position(0).stopCountdowns, {1: 2});
  });

  test('An already passed target is inactive until extended or restarted', () {
    final mixer = MetronomeMixer(
      one,
      tempo,
      samples,
      stops: [twice.copyWith(cycles: 8)],
    );
    mixer.render(3 * beat + 1);
    mixer.configure(one, tempo, stops: [twice]);
    expect(mixer.position(3 * beat).stopCountdowns, isEmpty);
    expect(mixer.render(beat).last, .25);
    mixer.configure(one, tempo, stops: [twice.copyWith(cycles: 5)]);
    expect(mixer.position(4 * beat).stopCountdowns, {1: 1});
    expect(mixer.render(beat).last, 0);
    expect(mixer.finished, isTrue);
  });

  test(
    'Earlier stop wins and a skipped note cannot advance the speed wheel',
    () {
      final speed = SpeedEffect(
        id: 2,
        delta: 60,
        limit: 240,
        stopAtLimit: true,
      );
      for (final count in [2, 3, 5]) {
        final mixer = MetronomeMixer(
          one,
          tempo,
          samples,
          speeds: [speed],
          stops: [twice.copyWith(cycles: count)],
        );
        final pcm = mixer.render(52001);
        expect([
          for (var i = 0; i < pcm.length; i++)
            if (pcm[i] > 0) i,
        ], count == 2 ? [0, beat] : [0, beat, 40000]);
        expect(mixer.position(beat).bpm, 180);
        expect(mixer.position(40000).bpm, count == 2 ? 180 : 240);
        expect(mixer.finished, isTrue);
      }
    },
  );

  test(
    'Manual tempo and rhythm edits do not count elapsed beats as cycles',
    () {
      final mixer = MetronomeMixer(
        Rhythm([
          [note, note],
        ]),
        tempo,
        samples,
        stops: [twice.copyWith(cycles: 3)],
      );
      mixer.render(4 * beat + 1);
      mixer.configure(one, const Tempo(bpm: 240));
      expect(mixer.position(mixer.frame).stopCountdowns, {1: 1});
      expect(mixer.render(beat ~/ 2 + 1).every((s) => s <= 0), isTrue);
      expect(mixer.finished, isTrue);
    },
  );
}
