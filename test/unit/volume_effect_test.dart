import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/audio/metronome_mixer.dart';
import 'package:tuner_flutter/domain/metronome/random_mute.dart';
import 'package:tuner_flutter/domain/metronome/rhythm.dart';
import 'package:tuner_flutter/domain/metronome/volume_effect.dart';

void main() {
  const tempo = Tempo(bpm: 120);
  const quarter = 24000;
  final sample = {
    Drum.woodblock: Float32List.fromList([1, -.5, .25, -.125]),
  };

  test(
    'Volume keeps continuous gain across JSON and rejects invalid settings',
    () {
      final effect = VolumeEffect(id: 2, volume: .31725, enabled: false);
      final restored = VolumeEffect.fromJson(jsonDecode(jsonEncode(effect)));
      expect(restored.id, 2);
      expect(restored.volume, .31725);
      expect(restored.enabled, isFalse);
      expect(restored.copyWith(enabled: true).volume, .31725);
      expect(
        VolumeEffect.fromJson({'id': 1, 'volume': 0, 'enabled': true}).volume,
        0,
      );
      for (final invalid in [-.001, 1.001, double.nan, double.infinity]) {
        expect(() => effect.copyWith(volume: invalid), throwsFormatException);
      }
      expect(() => VolumeEffect(id: 0), throwsFormatException);
    },
  );

  test(
    'Enabled effects multiply note volumes before clipping simultaneous notes',
    () {
      final effects = [
        VolumeEffect(id: 1, volume: .5),
        VolumeEffect(id: 2, volume: 0, enabled: false),
        VolumeEffect(id: 3, volume: .25),
      ];
      expect(VolumeEffect.scaling([]), 1);
      expect(VolumeEffect.scaling(effects), .125);
      expect(VolumeEffect.scaling(effects.reversed), .125);
      const half = RhythmNote(volume: .5);
      final mixer = MetronomeMixer(
        Rhythm([
          [const RhythmNote()],
          [half],
        ]),
        tempo,
        sample,
        volumeScaling: VolumeEffect.scaling(effects),
      );
      expect(mixer.render(2), [.1875, -.09375]);
      expect(half.volume, .5);
    },
  );

  test('Gain changes rescale ringing tails without losing voices at zero', () {
    final mixer = MetronomeMixer(Rhythm.initial(), tempo, sample);
    expect(mixer.render(1).single, 1);
    mixer.volumeScaling = .5;
    expect(mixer.render(1).single, -.25);
    mixer.volumeScaling = 0;
    expect(mixer.render(1).single, 0);
    mixer.volumeScaling = .25;
    expect(mixer.render(1).single, -.03125);
    expect(mixer.render(quarter - 3).last, .25);
    expect(mixer.position(quarter).beat, 1);
  });

  test('Zero gain preserves random draws and delayed mute timing', () {
    var draws = 0;
    final mixer = MetronomeMixer(
      Rhythm.initial(),
      tempo,
      sample,
      volumeScaling: 0,
      mutes: [RandomMute(id: 1, startCycle: 2)],
      draw: () => ++draws == 1 ? .1 : .9,
    );
    expect(mixer.render(quarter + 1).every((v) => v == 0), isTrue);
    expect(draws, 1);
    expect(mixer.position(0).muteCountdowns, {1: 1});
    expect(mixer.position(quarter).muteCountdowns, {1: 0});
    mixer.volumeScaling = .5;
    final pcm = mixer.render(quarter);
    expect(pcm.first, 0);
    expect(pcm.last, .5);
    expect(draws, 2);
    expect(mixer.position(2 * quarter).beat, 2);
  });

  test(
    'One-shot previews bypass random mute but follow the same volume control',
    () {
      final preview = MetronomeMixer(
        Rhythm.initial(),
        tempo,
        sample,
        once: true,
        volumeScaling: .25,
        mutes: [RandomMute(id: 4, percent: 100)],
      );
      expect(preview.render(1).single, .25);
      preview.volumeScaling = .5;
      expect(preview.render(3), [-.25, .125, -.0625]);
      expect(preview.finished, isTrue);
      expect(preview.position(3).muteCountdowns, isEmpty);
    },
  );
}
