import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/audio/audio_messages.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/dsp/fft/fft.dart';
import 'package:tuner_flutter/dsp/fft/frequency_spectrum.dart';
import 'package:tuner_flutter/dsp/filters/acoustic_weighting.dart';
import 'package:tuner_flutter/dsp/pitch/harmonics.dart';
import 'package:tuner_flutter/dsp/pitch/inharmonicity_detector.dart';
import 'package:tuner_flutter/dsp/pipeline/tuner_dsp_pipeline.dart';
import 'package:tuner_flutter/dsp/windowing/windowing.dart';
import 'package:tuner_flutter/state/tuner_controller.dart';

Float32List _synthesizeStiffHarmonics({
  required double f0,
  required int sampleRate,
  required int length,
  required int numHarmonics,
  required double stiffnessB,
}) {
  final out = Float32List(length);
  for (var n = 1; n <= numHarmonics; n++) {
    final fn = n * f0 * math.sqrt(1.0 + stiffnessB * n * n);
    if (fn >= sampleRate * 0.45) break;
    final amp = 1.0 / n;
    for (var i = 0; i < length; i++) {
      out[i] += amp * math.sin(2.0 * math.pi * fn * i / sampleRate);
    }
  }
  return out;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Harmonics & HarmonicPredictor', () {
    test('Harmonics sorts by harmonicNumber and respects maxCapacity', () {
      final harmonics = Harmonics(3);
      harmonics.addHarmonic(
        harmonicNumber: 4,
        frequency: 441.0,
        spectrumIndex: 40,
        spectrumAmplitudeSquared: 0.4,
      );
      harmonics.addHarmonic(
        harmonicNumber: 1,
        frequency: 110.0,
        spectrumIndex: 10,
        spectrumAmplitudeSquared: 1.0,
      );
      harmonics.addHarmonic(
        harmonicNumber: 2,
        frequency: 220.2,
        spectrumIndex: 20,
        spectrumAmplitudeSquared: 0.8,
      );
      harmonics.addHarmonic(
        harmonicNumber: 3,
        frequency: 330.6,
        spectrumIndex: 30,
        spectrumAmplitudeSquared: 0.6,
      );

      expect(harmonics.size, 3);
      expect(harmonics.toSortedFrequencies(), [110.0, 220.2, 441.0]);
      harmonics.sort();
      expect(harmonics[0].harmonicNumber, 1);
      expect(harmonics[2].harmonicNumber, 4);
    });

    test('HarmonicPredictor tracks quadratic dispersion curve accurately', () {
      final predictor = HarmonicPredictor();
      const f1 = 110.0;
      const beta = 0.0005;
      for (var h = 1; h <= 5; h++) {
        predictor.add(h, f1 * h * (1.0 + beta * h));
      }
      final pred6 = predictor.predict(6);
      final expected6 = f1 * 6 * (1.0 + beta * 6);
      expect(pred6, closeTo(expected6, 1e-4));
    });

    test('findHarmonics extracts ideal and stretched string peaks', () {
      const sampleRate = 48000;
      const frameSize = 4096;
      const f0 = 220.0;
      const bTrue = 4.0e-4;

      final signal = _synthesizeStiffHarmonics(
        f0: f0,
        sampleRate: sampleRate,
        length: frameSize,
        numHarmonics: 8,
        stiffnessB: bTrue,
      );
      final win = Windowing.getWindow(WindowingFunction.hanning, frameSize);
      final windowed = Float32List(frameSize);
      for (var i = 0; i < frameSize; i++) {
        windowed[i] = signal[i] * win[i];
      }

      final fft = FFT(frameSize);
      final spec = FrequencySpectrum(
        frameSize ~/ 2 + 1,
        sampleRate / frameSize,
      );
      fft.fftReal(windowed, spec.spectrum);
      spec.computeAmplitudeSpectrumSquared();

      final out = Harmonics();
      findHarmonics(
        outHarmonics: out,
        baseFrequency: f0,
        frequencyMin: 30.0,
        frequencyMax: 5000.0,
        spectrum: spec,
      );

      expect(out.size, greaterThanOrEqualTo(6));
      final sorted = out.items.toList()..sort();
      for (final h in sorted) {
        final expected =
            h.harmonicNumber *
            f0 *
            math.sqrt(1.0 + bTrue * h.harmonicNumber * h.harmonicNumber);
        expect(h.frequency, closeTo(expected, 1.5));
      }
    });
  });

  group('InharmonicityDetector', () {
    test('computePairwiseLogInharmonicity matches Kotlin formula', () {
      const f1 = 110.0;
      const expAlpha = 0.015;
      final f4 = f1 * math.pow(4.0, 1.0 + expAlpha);
      final result = computePairwiseLogInharmonicity(
        frequency1: f1,
        harmonicNumber1: 1,
        frequency2: f4,
        harmonicNumber2: 4,
      );
      expect(result, closeTo(expAlpha, 1e-9));
    });

    test(
      'computeStiffnessFactorB recovers B = 4e-4 from synthetic stiff string',
      () {
        const f0 = 146.83;
        const bTrue = 4.0e-4;
        final harmonics = Harmonics();
        for (var n = 1; n <= 8; n++) {
          final fn = n * f0 * math.sqrt(1.0 + bTrue * n * n);
          harmonics.addHarmonic(
            harmonicNumber: n,
            frequency: fn,
            spectrumIndex: n * 10,
            spectrumAmplitudeSquared: 1.0 / (n * n),
          );
        }

        final detector = InharmonicityDetector(maxNumHarmonics: 8);
        final estimatedB = detector.computeStiffnessFactorB(
          harmonics,
          weighting: AcousticZeroWeighting(),
        );
        expect(estimatedB, closeTo(bTrue, 2e-5));
        expect(detector.computeInharmonicity(harmonics), greaterThan(0.0));
      },
    );
  });

  group('Pipeline & Controller harmonic integration', () {
    test(
      'TunerDspPipeline populates harmonicFrequencies and estimatedInharmonicity',
      () {
        const sampleRate = 48000;
        const frameSize = 4096;
        const f0 = 130.81; // C3
        const bTrue = 5.0e-4;
        final signal = _synthesizeStiffHarmonics(
          f0: f0,
          sampleRate: sampleRate,
          length: frameSize,
          numHarmonics: 8,
          stiffnessB: bTrue,
        );

        final pipeline = TunerDspPipeline(
          frameSize: frameSize,
          algorithm: PitchAlgorithm.mpm,
          useMedianFilter: false,
          useOctaveJumpGate: false,
          useSmoother: false,
        );

        final res = pipeline.process(signal, sampleRate: sampleRate);
        expect(res.isSilence, isFalse);
        expect(res.smoothedFrequency, closeTo(f0, 1.5));
        expect(res.harmonicFrequencies.length, greaterThanOrEqualTo(5));
        expect(res.harmonicFrequencies.first, closeTo(f0, 2.0));
        expect(res.estimatedInharmonicity, closeTo(bTrue, 1.5e-4));

        final msg = AudioAnalysisResult.fromPipelineResult(res);
        expect(msg.harmonicFrequencies, equals(res.harmonicFrequencies));
        expect(msg.estimatedInharmonicity, res.estimatedInharmonicity);
      },
    );

    test(
      'TunerController updates state harmonicFrequencies and clears on silence',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(tunerControllerProvider.notifier);
        notifier.initializeWithPreferences(AppPreferences(), startAudio: false);

        notifier.debugApplyAnalysisResult(
          const AudioAnalysisResult(
            rawFrequency: 220.0,
            smoothedFrequency: 220.0,
            confidence: 0.95,
            rms: 0.2,
            isSilence: false,
            algorithm: PitchAlgorithm.mpm,
            executionLatency: Duration(milliseconds: 1),
            harmonicFrequencies: [220.0, 440.4, 661.2, 882.5],
            estimatedInharmonicity: 3.5e-4,
          ),
        );

        var state = container.read(tunerControllerProvider);
        expect(state.harmonicFrequencies, [220.0, 440.4, 661.2, 882.5]);
        expect(state.estimatedInharmonicity, closeTo(3.5e-4, 1e-9));

        notifier.debugApplyAnalysisResult(
          const AudioAnalysisResult(
            rawFrequency: 0.0,
            smoothedFrequency: 0.0,
            confidence: 0.0,
            rms: 0.0,
            isSilence: true,
            algorithm: PitchAlgorithm.mpm,
            executionLatency: Duration.zero,
          ),
        );
        state = container.read(tunerControllerProvider);
        expect(state.harmonicFrequencies, isEmpty);
        expect(state.estimatedInharmonicity, 0.0);
      },
    );
  });
}
