import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/audio/metronome_mixer.dart';
import 'package:tuner_flutter/domain/metronome/random_mute.dart';
import 'package:tuner_flutter/domain/metronome/rhythm.dart';
import 'package:tuner_flutter/domain/metronome/speed_effect.dart';

void main() {
  const tempo = Tempo(bpm: 120);
  const quarter = 24000;
  const note = RhythmNote();
  final one = Rhythm.initial();
  final samples = {
    Drum.woodblock: Float32List.fromList([.25, -.125]),
  };
  final faster = SpeedEffect(id: 1, delta: 60, every: 2, limit: 240);

  test('Signed steps round on the tempo grid and respect both limits', () {
    const t = Tempo(bpm: 100, step: 5, min: 23, max: 397);
    SpeedEffect effect(double delta, double limit) =>
        SpeedEffect(id: 1, delta: delta, limit: limit);
    expect(effect(7, 120).advance(t).bpm, 105);
    expect(effect(-8, 60).advance(t).bpm, 90);
    expect(effect(30, 114).advance(t).bpm, 110);
    expect(effect(-30, 86).advance(t).bpm, 90);
    expect(effect(500, 2000).advance(t).bpm, 395);
    expect(effect(-500, -10).advance(t).bpm, 25);
    expect(effect(2, 90).advance(t).bpm, 100);
    expect(effect(-2, 110).advance(t).bpm, 100);
    expect(effect(0, 110).advance(t).bpm, 100);
    final fractional = effect(-.375, 50);
    expect(fractional.advance(t.change(step: .125)).bpm, 99.625);
    expect(
      SpeedEffect.fromJson(fractional.toJson()).toJson(),
      fractional.toJson(),
    );
    for (final n in [double.nan, double.infinity, double.negativeInfinity]) {
      expect(() => effect(n, 100), throwsFormatException);
      expect(() => effect(1, n), throwsFormatException);
    }
    for (final n in [0, -1, 2147483648]) {
      expect(() => faster.copyWith(every: n), throwsFormatException);
    }
  });

  test(
    'PCM and the delayed playhead use the same loop boundary for each step',
    () {
      final mixer = MetronomeMixer(
        Rhythm([
          [note, note],
          [note],
        ]),
        tempo,
        samples,
        speeds: [faster],
        mutes: [RandomMute(id: 2, percent: 100, startCycle: 5)],
      );
      final pcm = mixer.render(184001);
      expect(
        [
          for (var i = 0; i < pcm.length; i++)
            if (pcm[i] > 0) i,
        ],
        [0, 24000, 48000, 72000, 96000, 112000, 128000, 144000],
      );
      expect(pcm[96000], .5);
      expect(mixer.position(0).speedStates[1], (atLimit: false, cycles: 2));
      final before = mixer.position(95999);
      expect(before.bpm, 120);
      expect(before.speedStates[1]!.cycles, 1);
      expect(before.column, 1);
      expect(before.beat, 3);
      final at = mixer.position(96000);
      expect(at.bpm, 180);
      expect(at.column, 0);
      expect(at.beat, 4);
      expect(at.fraction, 0);
      expect(at.speedStates[1]!.cycles, 2);
      expect(mixer.position(112000).column, 1);
      expect(mixer.position(159999).muteCountdowns[2], 1);
      final limit = mixer.position(160000);
      expect(limit.bpm, 240);
      expect(limit.muteCountdowns[2], 0);
      expect(limit.speedStates[1], (atLimit: true, cycles: null));
      expect(mixer.position(184000).beat, 10);
      expect(mixer.finished, isFalse);
    },
  );

  test(
    'Deceleration plays the full last interval and never starts an extra note',
    () {
      final mixer = MetronomeMixer(
        one,
        tempo,
        samples,
        speeds: [faster.copyWith(delta: -45, limit: 90, stopAtLimit: true)],
      );
      final pcm = mixer.render(112000);
      expect(
        [
          for (var i = 0; i < pcm.length; i++)
            if (pcm[i] > 0) i,
        ],
        [0, 24000, 48000, 80000],
      );
      expect(mixer.position(48000).speedStates[1], (atLimit: true, cycles: 2));
      expect(mixer.position(80000).speedStates[1], (atLimit: true, cycles: 1));
      expect(mixer.finished, isFalse);
      expect(mixer.render(1), [0]);
      expect(mixer.finished, isTrue);
      expect(mixer.render(32000).every((s) => s == 0), isTrue);
      expect(mixer.position(mixer.frame).bpm, 90);
    },
  );

  test(
    'Starting at the target drains existing tails and auditions ignore speed effects',
    () {
      final tail = Float32List(quarter + 3)
        ..[0] = .5
        ..[quarter + 2] = .125;
      final effects = [
        faster.copyWith(every: 1, limit: 120, stopAtLimit: true),
      ];
      final mixer = MetronomeMixer(one, tempo, {
        Drum.woodblock: tail,
      }, speeds: effects);
      expect(mixer.render(quarter + 1).last, 0);
      expect(mixer.finished, isFalse);
      expect(mixer.render(2), [0, .125]);
      expect(mixer.finished, isTrue);
      final preview = MetronomeMixer(
        one,
        tempo,
        samples,
        once: true,
        speeds: effects,
      );
      expect(preview.render(2), [.25, -.125]);
      expect(preview.finished, isTrue);
      expect(preview.position(0).speedStates, isEmpty);
    },
  );

  test(
    'The fractional frame remainder survives many changes and odd block sizes',
    () {
      final mixer = MetronomeMixer(
        Rhythm([
          [
            const RhythmNote(
              value: NoteValue.sixteenth,
              tuplet: Tuplet.triplet,
            ),
          ],
        ]),
        const Tempo(bpm: 173, beat: NoteValue.eighth, step: .125),
        samples,
        speeds: [SpeedEffect(id: 1, delta: .375, limit: 400)],
      );
      var expected = 0.0;
      var count = 0;
      while (count < 300) {
        final start = mixer.frame;
        final pcm = mixer.render(733);
        for (var i = 0; i < pcm.length; i++) {
          if (pcm[i] <= 0) continue;
          expect(start + i, expected.round());
          final bpm = 173 + count * .375;
          final head = mixer.position(start + i);
          expect(head.bpm, bpm);
          expect(head.beat, count ~/ 3);
          expected += 960000 / bpm;
          count++;
        }
      }
    },
  );

  test(
    'Order matters, edits keep the last change, re-enabling starts a fresh interval',
    () {
      final down = SpeedEffect(id: 2, delta: -30, limit: 60);
      final up = faster.copyWith(every: 1, limit: 150);
      final mixer = MetronomeMixer(one, tempo, samples, speeds: [up, down]);
      mixer.render(quarter + 1);
      expect(mixer.position(quarter).bpm, 120);
      mixer.configure(one, tempo, speeds: [down, up]);
      mixer.render(quarter);
      expect(mixer.position(2 * quarter).bpm, 150);
      mixer.configure(one, const Tempo(bpm: 150), speeds: [faster]);
      mixer.render(19200);
      expect(mixer.position(mixer.frame - 1).speedStates[1]!.cycles, 1);
      mixer.configure(
        one,
        const Tempo(bpm: 150),
        speeds: [faster.copyWith(enabled: false)],
      );
      expect(mixer.position(mixer.frame).speedStates, isEmpty);
      mixer.configure(one, const Tempo(bpm: 150), speeds: [faster]);
      mixer.render(19200);
      expect(mixer.position(mixer.frame - 1).speedStates[1]!.cycles, 2);
      mixer.render(19200);
      expect(mixer.position(mixer.frame - 1).bpm, 150);
      mixer.render(19200);
      expect(mixer.position(mixer.frame - 1).bpm, 210);
    },
  );

  test(
    'Enabling on a rest starts the interval without changing a partial cycle',
    () {
      final line = Rhythm([
        [note, const RhythmNote(sound: Drum.rest)],
      ]);
      final mixer = MetronomeMixer(line, tempo, samples);
      mixer.render(1);
      mixer.configure(line, tempo, speeds: [faster.copyWith(every: 1)]);
      expect(mixer.render(quarter).last, 0);
      final rest = mixer.position(quarter);
      expect(rest.bpm, 120);
      expect(rest.speedStates[1]!.cycles, 1);
      expect(mixer.render(quarter).last, .25);
      expect(mixer.position(2 * quarter).bpm, 180);
      expect(mixer.render(32000).last, .25);
      expect(mixer.position(80000).bpm, 240);
    },
  );

  test(
    'Moving past the target pauses the effect and disabling it cancels a scheduled stop',
    () {
      final speed = faster.copyWith(every: 1, limit: 150, stopAtLimit: true);
      final mixer = MetronomeMixer(
        one,
        const Tempo(bpm: 180),
        samples,
        speeds: [speed],
      );
      mixer.render(32000);
      expect(mixer.position(31999).bpm, 180);
      expect(mixer.finished, isFalse);
      mixer.configure(one, tempo);
      expect(mixer.render(1).single, .25);
      final atTarget = mixer.position(32000);
      expect(atTarget.bpm, 150);
      expect(atTarget.speedStates[1], (atLimit: true, cycles: 1));
      mixer.configure(
        one,
        const Tempo(bpm: 150),
        speeds: [speed.copyWith(enabled: false)],
      );
      expect(mixer.render(19200).last, .25);
      expect(mixer.position(51200).speedStates, isEmpty);
      expect(mixer.finished, isFalse);
    },
  );

  test(
    'An unrelated score edit cannot roll back buffered audio or a manual override',
    () {
      final mixer = MetronomeMixer(
        one,
        tempo,
        samples,
        speeds: [faster.copyWith(every: 1)],
      );
      mixer.render(quarter + 1);
      expect(mixer.position(quarter - 1).bpm, 120);
      mixer.configure(
        one,
        tempo,
        tempoRevision: 0,
        mutes: [RandomMute(id: 2, percent: 0)],
      );
      expect(mixer.render(16000).last, .25);
      expect(mixer.position(quarter).bpm, 180);
      expect(mixer.position(40000).bpm, 240);
      mixer.configure(one, tempo, tempoRevision: 1, speeds: []);
      final head = mixer.position(mixer.frame);
      expect(head.tempoRevision, 1);
      expect(head.bpm, 120);
      expect(head.speedStates, isEmpty);
    },
  );
}
