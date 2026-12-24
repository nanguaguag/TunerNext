import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/audio/metronome_mixer.dart';
import 'package:tuner_flutter/domain/metronome/random_mute.dart';
import 'package:tuner_flutter/domain/metronome/rhythm.dart';
import 'package:tuner_flutter/domain/metronome/speed_effect.dart';
import 'package:tuner_flutter/domain/metronome/stop_playback.dart';
import 'package:tuner_flutter/domain/metronome/stopwatch_effect.dart';

void main() {
  const note = RhythmNote();
  const half = RhythmNote(value: NoteValue.eighth);
  const tempo = Tempo(bpm: 120);
  const beat = 24000;
  final samples = {
    Drum.woodblock: Float32List.fromList([.25]),
  };

  test('Stopwatch round trips all options and validates 100 ms steps', () {
    final watch = StopwatchEffect(id: 1);
    expect(watch.countTime, isTrue);
    expect(watch.countBars, isFalse);
    expect(watch.countBeats, isFalse);
    expect(watch.periodMillis, 1000);
    expect(watch.enabled, isTrue);
    for (var ms = 100; ms <= 1000; ms += 100) {
      final saved = watch.copyWith(
        enabled: false,
        countTime: false,
        countBars: true,
        countBeats: true,
        periodMillis: ms,
      );
      expect(StopwatchEffect.fromJson(saved.toJson()).toJson(), saved.toJson());
    }
    expect(() => StopwatchEffect(id: 0), throwsFormatException);
    for (final ms in [-100, 0, 99, 150, 1100]) {
      expect(() => watch.copyWith(periodMillis: ms), throwsFormatException);
    }
  });

  test('Interval flooring is exact before and at subsecond boundaries', () {
    final watch = StopwatchEffect(id: 1, periodMillis: 300);
    final m = MetronomeMixer(Rhythm.initial(), tempo, samples);
    m.render(60000);
    for (final (frame, seconds) in [
      (0, 0.0),
      (14399, 0.0),
      (14400, .3),
      (28799, .3),
      (28800, .6),
      (48000, .9),
      (57600, 1.2),
    ]) {
      expect(
        watch.seconds(m.position(frame).reading),
        seconds,
        reason: 'frame $frame',
      );
    }
  });

  test('Counts actual beat events on a partial bar, even when silent', () {
    final rhythm = Rhythm([
      [note, half],
      [note],
    ]);
    final m = MetronomeMixer(
      rhythm,
      tempo,
      samples,
      mutes: [RandomMute(id: 1, percent: 100, startCycle: 1)],
    );
    expect(m.render(4 * beat).every((v) => v == 0), isTrue);
    for (final (frame, bars, beats) in [
      (0, 0, 1),
      (23999, 0, 1),
      (24000, 0, 2),
      (35999, 0, 2),
      (36000, 1, 3),
      (59999, 1, 3),
      (60000, 1, 4),
      (72000, 2, 5),
    ]) {
      expect(m.position(frame).reading, (
        tenths: frame ~/ 4800,
        bars: bars,
        beats: beats,
      ), reason: 'frame $frame');
    }
  });

  test(
    'Counts subdivision beats within a rest and ignores preview playback',
    () {
      final rhythm = Rhythm([
        [const RhythmNote(sound: Drum.rest)],
      ]);
      const fast = Tempo(bpm: 120, beat: NoteValue.sixteenth);
      final m = MetronomeMixer(rhythm, fast, samples);
      for (var i = 0; i < 9; i++) {
        m.render(beat - 1);
        expect(m.position(m.frame - 1).reading.beats, i + 1);
        m.render(1);
        expect(m.position(m.frame - 1).reading.bars, i ~/ 4);
      }
      final preview = MetronomeMixer(
        Rhythm.initial(),
        tempo,
        samples,
        once: true,
      );
      preview.render(beat);
      expect(preview.position(beat - 1).reading, emptyReading);
    },
  );

  test(
    'Playback head follows rounded boundaries independently of buffer size',
    () {
      const t = Tempo(bpm: 137, beat: NoteValue.eighth);
      final m = MetronomeMixer(Rhythm.initial(), t, samples);
      for (var i = 1; i <= 40; i++) {
        final frame = (i * t.framesPerBeat).round();
        while (m.frame <= frame) {
          m.render(997);
        }
        expect(m.position(frame - 1).reading.beats, i);
        final next = m.position(frame).reading;
        expect(next.beats, i + 1);
        expect(next.bars, i ~/ 2);
        expect(next.tenths, frame ~/ 4800);
      }
    },
  );

  test('A live beat unit edit counts only future events on the new grid', () {
    final rhythm = Rhythm([
      [note, note],
    ]);
    final m = MetronomeMixer(rhythm, tempo, samples);
    m.render(30000);
    expect(m.position(29999).reading.beats, 2);
    m.configure(rhythm, tempo.change(beat: NoteValue.eighth));
    m.render(40000);
    expect(m.position(30000).reading.beats, 2);
    expect(m.position(41999).reading.beats, 2);
    expect(m.position(42000).reading.beats, 3);
    expect(m.position(66000).reading, (tenths: 13, bars: 1, beats: 4));
  });

  test(
    'Editing bar length and resynchronizing does not recount prior beats',
    () {
      final m = MetronomeMixer(Rhythm.initial(), tempo, samples);
      m.render(30000);
      expect(m.position(29999).reading, (tenths: 6, bars: 1, beats: 2));
      final longer = Rhythm([
        [note, note, note],
      ]);
      m.configure(longer, tempo);
      m.render(1000);
      m.configure(longer, tempo, nextBeatFrame: 50000);
      m.render(45000);
      expect(m.position(49999).reading.beats, 2);
      expect(m.position(50000).reading, (tenths: 10, bars: 1, beats: 3));
      expect(m.position(74000).reading, (tenths: 15, bars: 2, beats: 4));
    },
  );

  test(
    'Stops at the musical boundary through speed, gain, mute and long tails',
    () {
      final m = MetronomeMixer(
        Rhythm.initial(),
        tempo,
        {Drum.woodblock: Float32List(60000)},
        speeds: [SpeedEffect(id: 1, delta: 30, limit: 180)],
        stops: [StopPlayback(id: 2, cycles: 3)],
        mutes: [RandomMute(id: 3, percent: 100, startCycle: 3)],
        volumeScaling: 0,
      );
      m.render(90000);
      expect(m.position(0).reading, (tenths: 0, bars: 0, beats: 1));
      expect(m.position(24000).reading, (tenths: 5, bars: 1, beats: 2));
      expect(m.position(43200).reading, (tenths: 9, bars: 2, beats: 3));
      expect(m.position(59199).stopCountdowns[2], 1);
      expect(m.position(59200).stopCountdowns[2], 0);
      expect(m.position(59200).reading, (tenths: 12, bars: 2, beats: 3));
      expect(m.position(85000).reading, (tenths: 12, bars: 2, beats: 3));
    },
  );
}
