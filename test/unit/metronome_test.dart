import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/domain/metronome/rhythm.dart';
import 'package:tuner_flutter/audio/metronome_mixer.dart';

void main() {
  const note = RhythmNote();
  const short = RhythmNote(value: NoteValue.eighth);
  const triplet = RhythmNote(value: NoteValue.eighth, tuplet: Tuplet.triplet);
  final samples = {
    Drum.woodblock: Float32List.fromList([.25, -.125]),
  };

  test(
    'Tap-in suppresses bounce, weights inner intervals and resets on a tempo jump',
    () {
      final taps = TapTempo();
      const tempo = Tempo();
      expect(taps.add(0, tempo), isNull);
      expect(taps.add(49000, tempo), isNull);
      expect(taps.add(500000, tempo), 500000);
      taps.add(1010000, tempo);
      expect(taps.add(1510000, tempo), 505000);
      expect(taps.add(2300000, tempo), isNull);
      expect(taps.count, 1);
      expect(taps.add(10000000, tempo), isNull);
      expect(taps.count, 1);
      expect(taps.add(500000, tempo), isNull);
      expect(taps.count, 1);
      expect(taps.add(1000000, tempo), 500000);
    },
  );

  test('Tempo quantization and reference duration', () {
    const t = Tempo();
    expect(t.change(bpm: 0).bpm, 20);
    expect(t.change(bpm: 500).bpm, 400);
    expect(t.change(step: .125, bpm: 100.07).bpm, 100.125);
    expect(t.change(beat: NoteValue.eighth).framesPerTick, 960);
    expect(t.change(beat: NoteValue.sixteenth).framesPerTick, 1920);
    expect(t.change(min: 23, max: 397, step: 5, bpm: 399).bpm, 395);
  });

  test(
    'Lines share onsets, rest until the longest ends, and loop together',
    () {
      final rhythm = Rhythm([
        [note, short],
        [triplet, triplet, triplet],
      ]);
      expect(rhythm.ticks, [0, 20, 40, 60]);
      expect(rhythm.columns, [
        [0, 3],
        [0, 1, 2],
      ]);
      expect(rhythm.length, 90);
      final mixer = MetronomeMixer(rhythm, const Tempo(), samples);
      final pcm = mixer.render(43201);
      expect(pcm[0], .5);
      expect(pcm[9600], .25);
      expect(pcm[19200], .25);
      expect(pcm[28800], .25);
      expect(pcm[43200], .5);
      expect(pcm.where((s) => s > 0), hasLength(5));
    },
  );

  test(
    'Rests, zero gain and volume are applied to actual PCM across chunks',
    () {
      final rhythm = Rhythm([
        [
          const RhythmNote(sound: Drum.rest),
          const RhythmNote(volume: 0),
          const RhythmNote(volume: .5),
        ],
      ]);
      final mixer = MetronomeMixer(rhythm, const Tempo(), samples);
      expect(mixer.render(57600).every((s) => s == 0), isTrue);
      expect(mixer.render(1), [.125]);
      expect(mixer.render(2), [-.0625, 0]);
    },
  );

  test(
    'Fractional frames never accumulate rounding drift at block boundaries',
    () {
      const t = Tempo(bpm: 397);
      final mixer = MetronomeMixer(
        Rhythm([
          [
            const RhythmNote(
              value: NoteValue.sixteenth,
              tuplet: Tuplet.quintuplet,
            ),
          ],
        ]),
        t,
        samples,
      );
      var frame = 0;
      var n = 0;
      while (frame < 480000) {
        final pcm = mixer.render(733);
        for (final s in pcm) {
          if (s > 0) expect(frame, (n++ * 48000 * 60 / 397 / 5).round());
          frame++;
        }
      }
      expect(n, 331);
    },
  );

  test('Changing speed preserves phase and tap-in can align a future beat', () {
    final rhythm = Rhythm([
      [note],
    ]);
    final mixer = MetronomeMixer(rhythm, const Tempo(), samples);
    mixer.render(14400);
    mixer.configure(rhythm, const Tempo(bpm: 200));
    expect(mixer.render(7200).every((s) => s == 0), isTrue);
    expect(mixer.render(1).single, .25);
    mixer.configure(rhythm, const Tempo(bpm: 120), nextBeatFrame: 47000);
    expect(mixer.render(47000 - 21601).where((s) => s > 0), isEmpty);
    expect(mixer.render(1).single, .25);
  });

  test('Marker and beat switch on the same rounded frame as the PCM onset', () {
    final score = Rhythm([
      [note, note],
    ]);
    for (final bpm in [397.0, 512.0, 102.4]) {
      final tempo = Tempo(bpm: bpm, max: 1000);
      final mixer = MetronomeMixer(score, tempo, samples);
      for (var i = 1; i <= 12; i++) {
        final frame = (i * 48000 * 60 / bpm).round();
        final before = mixer.position(frame - 1);
        expect(before.beat, i - 1);
        expect(before.column, (i - 1) % 2);
        final at = mixer.position(frame);
        expect(at.beat, i);
        expect(at.column, i % 2);
        expect(mixer.render(frame + 1 - mixer.frame).last, .25);
      }
    }
  });
}
