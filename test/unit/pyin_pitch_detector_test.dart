import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/dsp/filters/acoustic_weighting.dart';
import 'package:tuner_flutter/dsp/pipeline/tuner_dsp_pipeline.dart';
import 'package:tuner_flutter/dsp/pitch/pyin_pitch_detector.dart';

Float32List _sineWave({
  required double frequency,
  required int sampleRate,
  required int length,
  double amplitude = 0.5,
  double phaseOffset = 0.0,
}) {
  final out = Float32List(length);
  for (var i = 0; i < length; i++) {
    out[i] =
        amplitude *
        math.sin(2.0 * math.pi * frequency * i / sampleRate + phaseOffset);
  }
  return out;
}

void main() {
  group('PyinPitchDetector Unit Tests', () {
    test(
      'FFT squared-difference function matches textbook O(N^2) YIN formula',
      () {
        final detector = PyinPitchDetector();
        final samples = _sineWave(
          frequency: 329.63,
          sampleRate: 44100,
          length: 512,
        );
        // Add harmonic + small DC
        for (var i = 0; i < samples.length; i++) {
          samples[i] +=
              0.2 * math.sin(2.0 * math.pi * 659.26 * i / 44100 + 0.4) + 0.05;
        }

        const w = 256;
        final fftDiff = Float32List(w);
        detector.computeDifferenceFunction(samples, fftDiff);

        for (var tau = 0; tau < w; tau++) {
          var direct = 0.0;
          for (var j = 0; j < w; j++) {
            final d = samples[j] - samples[j + tau];
            direct += d * d;
          }
          expect(fftDiff[tau], closeTo(direct, 1e-3), reason: 'tau=$tau');
        }
      },
    );

    test('accurately tracks pure tones from E2 (82.4 Hz) to C8 (4186 Hz)', () {
      const sampleRate = 44100;
      const frameSize = 4096;
      const testFreqs = [82.4069, 110.0, 261.6256, 440.0, 1046.5023, 4186.009];

      for (final freq in testFreqs) {
        final detector = PyinPitchDetector();
        final frame = _sineWave(
          frequency: freq,
          sampleRate: sampleRate,
          length: frameSize,
        );
        final res = detector.detectPitch(
          samples: frame,
          sampleRate: sampleRate,
        );
        expect(res.isSilence, isFalse, reason: 'freq=$freq');
        final centsErr = 1200.0 * (math.log(res.frequency / freq) / math.ln2);
        expect(
          centsErr.abs(),
          lessThan(3.0),
          reason: 'freq=$freq detected=${res.frequency}',
        );
        expect(res.confidence, greaterThan(0.8));
      }
    });

    test('suppresses octave doubling on strong-overtone complex waveform', () {
      const sampleRate = 44100;
      const frameSize = 4096;
      const f0 = 196.0; // Violin G3
      final samples = Float32List(frameSize);
      for (var i = 0; i < frameSize; i++) {
        final t = i / sampleRate;
        samples[i] =
            0.22 * math.sin(2.0 * math.pi * f0 * t) +
            0.55 * math.sin(2.0 * math.pi * 2 * f0 * t + 0.3) +
            0.40 * math.sin(2.0 * math.pi * 3 * f0 * t + 0.9) +
            0.18 * math.sin(2.0 * math.pi * 4 * f0 * t + 1.4);
      }

      final detector = PyinPitchDetector();
      final res = detector.detectPitch(
        samples: samples,
        sampleRate: sampleRate,
      );
      expect(res.isSilence, isFalse);
      expect(res.frequency, closeTo(f0, 1.5));
    });

    test('rejects silence and white noise', () {
      final detector = PyinPitchDetector();
      expect(
        detector
            .detectPitch(samples: Float32List(2048), sampleRate: 44100)
            .isSilence,
        isTrue,
      );

      final rng = math.Random(42);
      final noise = Float32List(4096);
      for (var i = 0; i < noise.length; i++) {
        noise[i] = (rng.nextDouble() * 2.0 - 1.0) * 0.4;
      }
      final noiseRes = detector.detectPitch(samples: noise, sampleRate: 44100);
      expect(noiseRes.isSilence, isTrue);
    });

    test('HMM Viterbi resists single-frame transient octave glitch', () {
      const sampleRate = 44100;
      const frameSize = 4096;
      final detector = PyinPitchDetector();
      final a4 = _sineWave(
        frequency: 440.0,
        sampleRate: sampleRate,
        length: frameSize,
      );

      // Establish active HMM track around 440 Hz
      for (var k = 0; k < 4; k++) {
        final r = detector.detectPitch(samples: a4, sampleRate: sampleRate);
        expect(r.frequency, closeTo(440.0, 1.0));
      }

      // Inject mixed 440 Hz + transient 880 Hz (stronger 2nd harmonic blip)
      final glitch = Float32List(frameSize);
      for (var i = 0; i < frameSize; i++) {
        glitch[i] =
            0.18 * math.sin(2.0 * math.pi * 440.0 * i / sampleRate) +
            0.65 * math.sin(2.0 * math.pi * 880.0 * i / sampleRate);
      }
      final duringGlitch = detector.detectPitch(
        samples: glitch,
        sampleRate: sampleRate,
      );
      expect(duringGlitch.isSilence, isFalse);
      expect(duringGlitch.frequency, closeTo(440.0, 2.0));
    });

    test('HMM smoothly tracks intentional string change (E2 -> G3 -> A4)', () {
      const sampleRate = 44100;
      const frameSize = 4096;
      final detector = PyinPitchDetector();

      for (final target in [82.41, 196.0, 440.0]) {
        final wave = _sineWave(
          frequency: target,
          sampleRate: sampleRate,
          length: frameSize,
        );
        late final res = detector.detectPitch(
          samples: wave,
          sampleRate: sampleRate,
        );
        expect(res.isSilence, isFalse);
        expect(res.frequency, closeTo(target, target * 0.01));
      }
    });

    test('supports A-weighting attenuation of low-frequency hum', () {
      const sampleRate = 44100;
      const frameSize = 4096;
      final humPlusA4 = Float32List(frameSize);
      for (var i = 0; i < frameSize; i++) {
        humPlusA4[i] =
            0.35 * math.sin(2.0 * math.pi * 50.0 * i / sampleRate) +
            0.25 * math.sin(2.0 * math.pi * 440.0 * i / sampleRate);
      }
      final detector = PyinPitchDetector();
      final res = detector.detectPitch(
        samples: humPlusA4,
        sampleRate: sampleRate,
        weighting: AcousticAWeighting(),
      );
      expect(res.isSilence, isFalse);
      expect(res.frequency, closeTo(440.0, 2.0));
    });

    test('TunerDspPipeline dispatches PitchAlgorithm.pyin cleanly', () {
      const sampleRate = 44100;
      const frameSize = 4096;
      final pipeline = TunerDspPipeline(
        frameSize: frameSize,
        algorithm: PitchAlgorithm.pyin,
      );
      final d4 = _sineWave(
        frequency: 293.6648,
        sampleRate: sampleRate,
        length: frameSize,
      );
      final out = pipeline.process(d4, sampleRate: sampleRate);
      expect(out.isSilence, isFalse);
      expect(out.algorithm, PitchAlgorithm.pyin);
      expect(out.rawFrequency, closeTo(293.6648, 0.5));
      expect(out.smoothedFrequency, closeTo(293.6648, 0.5));
    });
  });
}
