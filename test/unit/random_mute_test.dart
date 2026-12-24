import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/audio/metronome_mixer.dart';
import 'package:tuner_flutter/domain/metronome/random_mute.dart';
import 'package:tuner_flutter/domain/metronome/rhythm.dart';

void main() {
  const tempo = Tempo(bpm: 120);
  const quarter = 24000;
  const note = RhythmNote();
  const halfGain = RhythmNote(volume: .5);
  final samples = {
    Drum.woodblock: Float32List.fromList([.5, -.25]),
  };
  final two = Rhythm([
    [note, note],
  ]);

  test(
    'Each simultaneous note draws separately, at most once across blocks',
    () {
      final draws = [.5, .6, .75, .1].iterator;
      final mixer = MetronomeMixer(
        Rhythm([
          [note],
          [halfGain],
          [const RhythmNote(volume: 0)],
        ]),
        tempo,
        samples,
        mutes: [RandomMute(id: 1)],
        draw: () {
          expect(draws.moveNext(), isTrue);
          return draws.current;
        },
      );
      expect(mixer.render(1).single, .25);
      expect(mixer.render(quarter - 1).first, -.125);
      expect(mixer.render(2), [.5, -.25]);
      expect(draws.moveNext(), isFalse);
      expect(note.volume, 1);
    },
  );

  test(
    'Delay follows the longest line and the badge follows the playback head',
    () {
      final mixer = MetronomeMixer(
        Rhythm([
          [note, note],
          [halfGain],
        ]),
        tempo,
        samples,
        mutes: [RandomMute(id: 4, percent: 100, startCycle: 3)],
      );
      final pcm = mixer.render(quarter * 6 + 1);
      expect(
        [for (var i = 0; i <= 6; i++) pcm[i * quarter]],
        [.75, .5, .75, .5, 0, 0, 0],
      );
      expect(mixer.position(0).muteCountdowns, {4: 2});
      expect(mixer.position(quarter * 2 - 1).muteCountdowns, {4: 2});
      expect(mixer.position(quarter * 2).muteCountdowns, {4: 1});
      expect(mixer.position(quarter * 4).muteCountdowns, {4: 0});
      expect(mixer.position(quarter * 5).column, 1);
    },
  );

  test(
    'Adding mid-cycle, editing, disabling and re-enabling retain only active origins',
    () {
      final mute = RandomMute(id: 7, startCycle: 3, percent: 100);
      final mixer = MetronomeMixer(two, tempo, samples);
      mixer.render(quarter * 2 + 1);
      mixer.configure(two, tempo, mutes: [mute]);
      expect(mixer.render(quarter * 2).last, .5);
      expect(mixer.position(quarter * 4).muteCountdowns, {7: 1});
      final earlier = mute.copyWith(startCycle: 2);
      mixer.configure(two, tempo, mutes: [earlier]);
      expect(mixer.render(quarter).last, 0);
      mixer.configure(two, tempo, mutes: [earlier.copyWith(enabled: false)]);
      expect(mixer.render(quarter).last, .5);
      expect(mixer.position(quarter * 6).muteCountdowns, isEmpty);
      mixer.configure(two, tempo, mutes: [earlier]);
      expect(mixer.render(quarter).last, .5);
      expect(mixer.position(quarter * 7).muteCountdowns, {7: 1});
      expect(mixer.render(quarter).last, 0);
      mixer.configure(two, tempo, mutes: []);
      expect(mixer.render(quarter).last, .5);
    },
  );

  test(
    'Edits update the badge between notes without replaying buffered events',
    () {
      final mute = RandomMute(id: 8, startCycle: 3, percent: 100);
      final mixer = MetronomeMixer(two, tempo, samples, mutes: [mute]);
      mixer.render(quarter * 2 + 1);
      expect(mixer.position(quarter).muteCountdowns, {8: 2});
      final later = mute.copyWith(startCycle: 6);
      mixer.configure(two, tempo, mutes: [later]);
      // The renderer has already started cycle two, the listener has not.
      expect(mixer.position(quarter + 1).muteCountdowns, {8: 5});
      expect(mixer.position(quarter * 2).muteCountdowns, {8: 4});
      mixer.configure(two, tempo, mutes: [mute.copyWith(enabled: false)]);
      expect(mixer.position(quarter * 2).muteCountdowns, isEmpty);
      mixer.configure(two, tempo, mutes: [mute]);
      expect(mixer.position(quarter * 2).muteCountdowns, {8: 2});
      expect(mixer.render(quarter * 4).last, 0);
      mixer.configure(two, tempo, mutes: []);
      expect(mixer.position(quarter * 3).muteCountdowns, isEmpty);
      expect(mixer.position(quarter * 6).muteCountdowns, isEmpty);
      expect(mixer.render(quarter).last, .5);
    },
  );

  test(
    'Effects stack in order, preserve tails and never silence one-shot auditions',
    () {
      final a = RandomMute(id: 1, percent: 0);
      final b = RandomMute(id: 2, percent: 100);
      final mixer = MetronomeMixer(
        two,
        tempo,
        samples,
        mutes: [a],
        draw: () => 0,
      );
      expect(mixer.render(1).single, .5);
      mixer.configure(two, tempo, mutes: [a, b]);
      final pcm = mixer.render(quarter);
      expect(pcm.first, -.25);
      expect(pcm.last, 0);
      expect(mixer.position(quarter).muteCountdowns, {1: 0, 2: 0});
      final preview = MetronomeMixer(
        two,
        tempo,
        samples,
        mutes: [b],
        once: true,
      );
      expect(preview.render(1).single, .5);
      expect(preview.position(0).muteCountdowns, isEmpty);
    },
  );

  test(
    'Tempo changes and rhythm edits never count elapsed time as new cycles',
    () {
      final mute = RandomMute(id: 3, percent: 100, startCycle: 4);
      final mixer = MetronomeMixer(two, tempo, samples, mutes: [mute]);
      mixer.render(quarter * 4 + 1);
      expect(mixer.position(quarter * 4).muteCountdowns, {3: 1});
      mixer.configure(Rhythm.initial(), const Tempo(bpm: 240), mutes: [mute]);
      expect(mixer.render(quarter ~/ 2 + 1).last, 0);
      expect(mixer.position(mixer.frame - 1).muteCountdowns, {3: 0});
      final restarted = MetronomeMixer(two, tempo, samples, mutes: [mute]);
      expect(restarted.render(1).single, .5);
      expect(restarted.position(0).muteCountdowns, {3: 3});
    },
  );
}
