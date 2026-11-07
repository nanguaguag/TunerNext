import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/dsp/filters/pitch_signal_quality.dart';
import 'package:tuner_flutter/dsp/pitch/mcleod_pitch_method.dart';

import '../support/acoustic_signals.dart';

void main() {
  test('AC RMS removes DC without changing the input frame', () {
    final quality = PitchSignalQuality(2048);
    final dc = Float32List.fromList(List.filled(2048, 0.25));
    expect(quality.prepare(dc), isTrue);
    expect(quality.rms, 0);
    expect(quality.samples, everyElement(0));
    expect(dc, everyElement(0.25));
    expect(quality.spectralFlatness(), 1);

    // Exactly 32 cycles; no residual sample mean.
    final tone = bowedTone(length: 2048, frequency: 44100 / 64, rms: 0.02);
    expect(quality.prepare(tone), isTrue);
    expect(quality.rms, closeTo(0.02, 1e-8));
    expect(quality.periodicity(64), closeTo(1, 1e-6));
    expect(quality.spectralFlatness(), lessThan(0.01));
    expect(quality.periodicity(1025), 0);
    expect(quality.periodicity(double.nan), 0);
  });

  test('flatness is gain invariant and separates white noise from tones', () {
    final quality = PitchSignalQuality(2048);
    final noise = gaussianNoise(2048, rms: 0.1);
    quality.prepare(noise);
    final loudFlatness = quality.spectralFlatness();
    expect(loudFlatness, greaterThan(0.5));
    normalizeRms(noise, 0.001);
    quality.prepare(noise);
    expect(quality.spectralFlatness(), closeTo(loudFlatness, 1e-6));
  });

  test(
    'MPM excludes colored-noise maxima inside the initial positive lobe',
    () {
      final noise = pinkNoise(2048 * 12, seed: 2026, rms: 0.02);
      final quality = PitchSignalQuality(2048)
        ..prepare(noise.sublist(19968, 19968 + 2048));
      final detection = McLeodPitchDetector().detectPitch(
        samples: quality.samples,
        sampleRate: 44100,
      );
      expect(detection.isSilence, isTrue);
      expect(detection.frequency, 0);
    },
  );

  for (final frequency in [196.0, 880.0, 1760.0, 2500.0, 3500.0, 4000.0]) {
    test('signal evidence preserves $frequency Hz strong-harmonic vibrato', () {
      const size = 2048;
      final tone = bowedTone(
        length: 22050,
        frequency: frequency,
        vibratoCents: 40,
      );
      final quality = PitchSignalQuality(size);
      final detector = McLeodPitchDetector();
      for (var offset = 0; offset + size <= tone.length; offset += 512) {
        quality.prepare(tone.sublist(offset, offset + size));
        final detected = detector.detectPitch(
          samples: quality.samples,
          sampleRate: 44100,
        );
        expect(detected.isSilence, isFalse);
        expect(quality.periodicity(detected.periodSamples), greaterThan(0.6));
        expect(quality.spectralFlatness(), lessThan(0.5));
      }
    });
  }
}
