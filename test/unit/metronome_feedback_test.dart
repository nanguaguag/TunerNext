import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/audio/metronome_mixer.dart';
import 'package:tuner_flutter/domain/metronome/feedback.dart';
import 'package:tuner_flutter/domain/metronome/random_mute.dart';
import 'package:tuner_flutter/domain/metronome/rhythm.dart';
import 'package:tuner_flutter/domain/metronome/sound_bank.dart';
import 'package:tuner_flutter/domain/metronome/speed_effect.dart';
import 'package:tuner_flutter/domain/metronome/stop_playback.dart';

void main() {
  final bank = SoundBank.percussion;
  const enabled = FeedbackSettings(vibrate: true);
  const bass = RhythmNote(sound: Drum.bass, volume: .5);
  final samples = {
    Drum.bass: Float32List.fromList([.2]),
  };
  test('Old settings, damaged fields and independent signed frame offsets', () {
    expect(FeedbackSettings.fromJson(null).toJson(), {
      'visual': 0,
      'enabled': false,
      'strength': 50,
      'delay': 0,
    });
    final f = FeedbackSettings.fromJson({
      'visual': -300,
      'delay': 999,
      'strength': [],
      'enabled': true,
    });
    expect(f.lookAhead, 9600);
    expect(f.tail, 9600);
    expect(f.strength, 50);
    expect(f.visualFrame(600), 10200);
    expect(f.change(visualMs: 200).visualFrame(600), -9000);
    expect(f.change(vibrate: false).tail, 0);
    expect(f.change(vibrationMs: -200, visualMs: 0).lookAhead, 9600);
    expect(FeedbackSettings.fromJson(f.toJson()).toJson(), f.toJson());
  });

  test('Logarithmic duration, additive amplitude and half-interval cap', () {
    Pulse? pulse(int strength, {int interval = 48000}) => FeedbackPlan(
      enabled.change(strength: strength),
      bank,
    ).pulse(480, interval, [bass]);
    expect(pulse(0), (frame: 480, durationMs: 26, amplitude: 127));
    expect(pulse(50), (frame: 480, durationMs: 80, amplitude: 127));
    expect(pulse(100), (frame: 480, durationMs: 240, amplitude: 127));
    expect(pulse(100, interval: 4800), (
      frame: 480,
      durationMs: 50,
      amplitude: 127,
    ));
    expect(pulse(100, interval: 95), isNull);
    final plan = FeedbackPlan(enabled, bank);
    expect(plan.pulse(0, 24000, [bass, bass, bass]), (
      frame: 0,
      durationMs: 80,
      amplitude: 255,
    ));
    expect(plan.pulse(0, 24000, [const RhythmNote(sound: Drum.rest)]), isNull);
    expect(plan.pulse(0, 24000, [bass.copyWith(volume: 0)]), isNull);
    expect(
      FeedbackPlan(const FeedbackSettings(), bank).pulse(0, 24000, [bass]),
      isNull,
    );
  });

  test(
    'Custom durations and previews keep the current mapping and skip practice delay',
    () {
      final sound = bank[Drum.bass].adjust(vibrationMs: 142);
      final custom = SoundBank(1, 'Custom', {...bank.sounds, Drum.bass: sound});
      final positive = FeedbackPlan(enabled.change(vibrationMs: 60), custom);
      expect(positive.pulse(12000, 24000, [bass]), (
        frame: 14880,
        durationMs: 142,
        amplitude: 127,
      ));
      final negative = FeedbackPlan(enabled.change(vibrationMs: -200), custom);
      expect(negative.pulse(12000, 24000, [bass])!.frame, 2400);
      expect(negative.pulse(0, 24000, [bass])!.frame, 0);
      final preview = FeedbackPlan(positive.settings, bank, preview: sound);
      expect(preview.pulse(0, 480, [const RhythmNote()], once: true), (
        frame: 0,
        durationMs: 142,
        amplitude: 255,
      ));
    },
  );

  test(
    'Onsets follow the same decisions as PCM, including mute, tempo change and stop',
    () {
      final f = FeedbackPlan(enabled, bank);
      final hits = <Pulse>[];
      final mixer = MetronomeMixer(
        Rhythm([
          [bass],
          [bass],
        ]),
        const Tempo(bpm: 120),
        samples,
        speeds: [SpeedEffect(id: 1, delta: 120, limit: 240)],
        mutes: [RandomMute(id: 2, percent: 100, startCycle: 3)],
        stops: [StopPlayback(id: 3, cycles: 3)],
      );
      mixer.onStrike = (frame, interval, notes) {
        hits.add(f.pulse(frame, interval, notes)!);
      };
      final output = mixer.render(50000);
      expect(output[0], isPositive);
      expect(output[24000], isPositive);
      expect(output[36000], 0);
      expect(output[48000], 0);
      expect(mixer.finished, isTrue);
      expect(hits, [
        (frame: 0, durationMs: 80, amplitude: 255),
        (frame: 24000, durationMs: 80, amplitude: 255),
      ]);
    },
  );

  test(
    'Live delay reversal crosses tempo and counter boundaries without replaying audio',
    () {
      final mixer = MetronomeMixer(
        Rhythm([
          [bass],
        ]),
        const Tempo(bpm: 120),
        samples,
        speeds: [SpeedEffect(id: 1, delta: 120, limit: 240)],
      );
      mixer.render(35000);
      final early = mixer.position(
        enabled.change(visualMs: -200).visualFrame(24000),
      );
      expect(early.bpm, 240);
      expect(early.reading.beats, 2);
      final late = mixer.position(
        enabled.change(visualMs: 200).visualFrame(24000),
      );
      expect(late.bpm, 120);
      expect(late.reading.beats, 1);
      expect(late.reading.tenths, 3);
      expect(mixer.position(24000).reading.beats, 2);
      expect(mixer.frame, 35000);
      expect(mixer.render(1001)[1000], isPositive);
    },
  );
}
