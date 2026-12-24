import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/audio/metronome_mixer.dart';
import 'package:tuner_flutter/domain/metronome/rhythm.dart';

void main() {
  test(
    'One hour of 20 ms writes keeps mixed tuplets aligned to the sample grid',
    () {
      // Compare with an independent integer clock. A quarter is 60 ticks,
      // 137.125 bpm is 1097/8 and the longest row is 147 ticks.
      const bpmNumerator = 1097;
      const denominator = bpmNumerator * 60;
      const numerator = 48000 * 60 * 8;
      const offsets = [0, 10, 22, 37, 57, 60, 87];
      const total = 48000 * 3600;
      const step = 960;
      const sixteenth = NoteValue.sixteenth;
      final mixer = MetronomeMixer(
        Rhythm(const [
          [
            RhythmNote(value: sixteenth, tuplet: Tuplet.triplet),
            RhythmNote(value: sixteenth, tuplet: Tuplet.quintuplet),
            RhythmNote(value: sixteenth),
            RhythmNote(value: NoteValue.eighth, tuplet: Tuplet.triplet),
            RhythmNote(value: NoteValue.eighth),
            RhythmNote(),
          ],
          [RhythmNote(), RhythmNote()],
        ]),
        const Tempo(bpm: 137.125, step: .125),
        {
          Drum.woodblock: Float32List.fromList([.25]),
        },
      );
      int tick(int i) =>
          (i ~/ offsets.length) * 147 + offsets[i % offsets.length];
      int frame(int i) =>
          (tick(i) * numerator + denominator ~/ 2) ~/ denominator;
      var index = 0;
      var next = frame(index);
      var last = 0;
      for (var start = 0; start < total; start += step) {
        final block = mixer.render(step);
        // The test voice lasts one sample. Check the gaps too, so duplicate
        // strikes cannot pass just because every expected onset was present.
        for (var offset = 0; offset < step; offset++) {
          if (start + offset != next) {
            if (block[offset] != 0) {
              fail('Unexpected PCM at ${start + offset} before onset $index');
            }
            continue;
          }
          final column = index % offsets.length;
          if (block[offset] != (column == 0 ? .5 : .25)) {
            fail('Missing or displaced PCM onset $index at $next');
          }
          final head = mixer.position(next);
          // Each 147-tick bar starts beats at 0, 60 and 120 ticks.
          final bars = index ~/ offsets.length;
          final beats = bars * 3 + offsets[column] ~/ 60 + 1;
          if (head.column != column ||
              head.reading.bars != bars ||
              head.reading.beats != beats) {
            fail('Playhead out of sync at $next, onset $index');
          }
          last = next;
          next = frame(++index);
        }
      }
      expect(mixer.frame, total);
      expect(last, lessThan(total));
      expect(next, greaterThanOrEqualTo(total));
      expect(mixer.position(total).reading.tenths, 36000);
      expect(index, 23509);
    },
  );
}
