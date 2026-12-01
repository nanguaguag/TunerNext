import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/audio/audio_messages.dart';
import 'package:tuner_flutter/audio/audio_processing_isolate.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/dsp/analysis/offline_audio_analyzer.dart';
import 'package:tuner_flutter/dsp/fft/fft.dart';
import 'package:tuner_flutter/dsp/pipeline/tuner_dsp_pipeline.dart';
import 'package:tuner_flutter/dsp/pitch/two_way_mismatch.dart';
import 'package:tuner_flutter/dsp/windowing/windowing.dart';

void main() {
  const sampleRate = 44100;
  const frameSize = 2048;

  Float32List synthTone(
    double f0,
    List<double> harmonics, {
    int length = frameSize,
    int rate = sampleRate,
    double amplitude = 0.4,
    double dcOffset = 0.0,
    double hum50Amp = 0.0,
  }) {
    final out = Float32List(length);
    for (var i = 0; i < length; i++) {
      final t = i / rate;
      var s = 0.0;
      for (var h = 0; h < harmonics.length; h++) {
        s += harmonics[h] * math.sin(2.0 * math.pi * f0 * (h + 1) * t);
      }
      if (hum50Amp > 0) {
        s += hum50Amp * math.sin(2.0 * math.pi * 50.0 * t);
      }
      out[i] = amplitude * s + dcOffset;
    }
    return out;
  }

  group('Slice B DSP & Violin G3 Regression Tests', () {
    test(
      'Violin G3 (196 Hz) with weak fundamental and dominant 5th harmonic (980 Hz) never jumps to B4',
      () {
        // Realistic violin G3 open string where 3rd/5th partials dominate over f0.
        // Previously TWM penalized subharmonics vs strongestPeak (980 Hz -> B4 = 490 Hz)
        // or unweighted TWM hijacked MPM/Classic.
        final g3 = synthTone(196.0, const [
          0.12, // G3 (196 Hz) weak fundamental
          0.65, // G4 (392 Hz)
          0.95, // D5 (588 Hz)
          0.75, // G5 (784 Hz)
          1.20, // B5 (980 Hz) strongest peak (5 * 196 = 2 * 490!)
          0.45, // D6 (1176 Hz)
          0.25,
          0.15,
        ]);

        for (final algo in [
          PitchAlgorithm.mpm,
          PitchAlgorithm.twm,
          PitchAlgorithm.classic,
          PitchAlgorithm.hybridJacobsen,
        ]) {
          final pipeline = TunerDspPipeline(
            frameSize: frameSize,
            algorithm: algo,
          );
          for (var i = 0; i < 4; i++) {
            final res = pipeline.process(g3, sampleRate: sampleRate);
            expect(res.isSilence, isFalse, reason: '$algo frame=$i');
            expect(
              res.rawFrequency,
              closeTo(196.0, 2.0),
              reason: '$algo should lock onto G3 196 Hz, not B4 ~490 Hz',
            );
            expect(res.smoothedFrequency, closeTo(196.0, 2.0));
          }
        }
      },
    );

    test(
      'Violin G3 soft (-50 dBFS) and 50 Hz hum-contaminated under A-weighting remain responsive',
      () {
        final prefs = AppPreferences();
        expect(prefs.sensitivity, 70);

        // Soft G3 around -50 dBFS (RMS ~0.003)
        final softG3 = synthTone(196.0, const [
          0.4,
          0.8,
          0.5,
          0.3,
        ], amplitude: 0.004);
        final softPipe = TunerDspPipeline(
          frameSize: frameSize,
          algorithm: PitchAlgorithm.mpm,
          sensitivity: prefs.sensitivity,
        );
        final softRes = softPipe.process(softG3, sampleRate: sampleRate);
        expect(softRes.isSilence, isFalse);
        expect(softRes.rawFrequency, closeTo(196.0, 2.0));

        // G3 contaminated by 50 Hz mains hum under A-weighting
        final hummedG3 = synthTone(
          196.0,
          const [0.6, 1.0, 0.7, 0.4],
          amplitude: 0.15,
          hum50Amp: 0.12,
        );
        for (final algo in [PitchAlgorithm.mpm, PitchAlgorithm.twm]) {
          final aPipe = TunerDspPipeline(
            frameSize: frameSize,
            algorithm: algo,
            weightingMode: AcousticWeightingMode.aWeighting,
            sensitivity: prefs.sensitivity,
          );
          final humRes = aPipe.process(hummedG3, sampleRate: sampleRate);
          expect(humRes.isSilence, isFalse, reason: '$algo with A-weighting');
          expect(humRes.rawFrequency, closeTo(196.0, 3.0));
        }
      },
    );

    test(
      'Bass E1 (41.2 Hz) and 5-string Bass B0 (30.9 Hz) are detected at default frameSize 2048',
      () {
        for (final freq in [41.203, 30.868]) {
          final bassTone = synthTone(freq, const [1.0, 0.7, 0.4, 0.2]);
          for (final algo in [PitchAlgorithm.mpm, PitchAlgorithm.twm]) {
            final pipeline = TunerDspPipeline(
              frameSize: frameSize,
              algorithm: algo,
            );
            final res = pipeline.process(bassTone, sampleRate: sampleRate);
            expect(res.isSilence, isFalse, reason: '$algo f0=$freq');
            expect(res.rawFrequency, closeTo(freq, 1.0));
          }
        }
      },
    );

    test(
      'DSP-P0-1: 2-frame octave spike followed by restored 440 Hz never causes delayed 3-frame 880 Hz jump',
      () {
        final pipeline = TunerDspPipeline(
          frameSize: frameSize,
          algorithm: PitchAlgorithm.mpm,
          useOctaveJumpGate: true,
          useMedianFilter: true,
          useSmoother: true,
        );
        final f440 = synthTone(440.0, const [1.0]);
        final f880 = synthTone(880.0, const [1.0]);
        final inputs = [f440, f440, f880, f880, f440, f440, f440];

        for (var i = 0; i < inputs.length; i++) {
          final res = pipeline.process(
            inputs[i],
            sampleRate: sampleRate,
            hopSize: 512,
          );
          expect(res.isSilence, isFalse);
          expect(
            res.smoothedFrequency,
            closeTo(440.0, 2.0),
            reason: 'Frame $i must remain near 440 Hz, not spike to 880 Hz',
          );
        }
      },
    );

    test(
      'DSP-P0-3: Hann-windowed pure sine extractPeaks emits exactly 1 peak without +/- 4.72*df sidelobes',
      () {
        final sine = synthTone(440.0, const [1.0], amplitude: 0.9);
        final win = Windowing.getWindow(WindowingFunction.hanning, frameSize);
        final fft = FFT(2 * frameSize);
        final padded = Float32List(2 * frameSize);
        final spectrum = Float32List(2 * frameSize + 2);
        for (var i = 0; i < frameSize; i++) {
          padded[i] = sine[i] * win[i];
        }
        fft.fftReal(padded, spectrum);

        final peaks = TwoWayMismatchDetector.extractPeaks(
          spectrum,
          sampleRate,
          2 * frameSize,
          16.0,
          sampleRate / 2,
        );
        expect(peaks.length, 1);
        expect(peaks.first.frequency, closeTo(440.0, 1.0));
      },
    );

    test(
      'DSP-P1-2: TWM aligns inharmonic piano bass (B=0.002) and avoids uphill concave fit',
      () {
        const f0 = 80.0;
        const b = 0.002;
        final samples = Float32List(frameSize);
        for (var i = 0; i < frameSize; i++) {
          final t = i / sampleRate;
          var s = 0.0;
          for (var n = 2; n <= 8; n++) {
            final fn = n * f0 * math.sqrt(1.0 + b * n * n);
            s += (1.0 / n) * math.sin(2.0 * math.pi * fn * t);
          }
          samples[i] = 0.5 * s;
        }

        final detector = TwoWayMismatchDetector(
          inharmonicity: b,
          maxMismatchError: 0.45,
        );
        final res = detector.detectPitch(
          samples: samples,
          sampleRate: sampleRate,
          frequencyMin: 40.0,
          frequencyMax: 1000.0,
        );
        expect(res.isSilence, isFalse);
        expect(res.frequency, closeTo(f0, 1.5));
      },
    );

    test(
      'DSP-P0-5: hybridJacobsen refines pitch using Jacobsen 3-bin complex interpolation',
      () {
        final tone = synthTone(440.0, const [1.0, 0.3]);
        final pipeline = TunerDspPipeline(
          frameSize: frameSize,
          algorithm: PitchAlgorithm.hybridJacobsen,
          useSpectralRefinement: false,
        );
        final res = pipeline.process(tone, sampleRate: sampleRate);
        expect(res.isSilence, isFalse);
        expect(res.algorithm, PitchAlgorithm.hybridJacobsen);
        expect(res.rawFrequency, closeTo(440.0, 0.5));
      },
    );

    test(
      'DSP-P1-4 / DSP-P2-3: WindowingFunction propagates to isolate and OfflineAudioAnalyzer handles DC & nearest frame',
      () async {
        final isolate = AudioProcessingIsolate();
        await isolate.start(
          sampleRate: sampleRate,
          windowSize: frameSize,
          stride: 512,
          windowingFunction: WindowingFunction.hamming,
          includeSpectrum: true,
          maxFps: null,
        );
        isolate.configure(windowingFunction: WindowingFunction.tophat);

        final completer = Completer<AudioAnalysisResult>();
        final sub = isolate.unthrottledResultStream.listen((res) {
          if (!res.isSilence && !completer.isCompleted) {
            completer.complete(res);
          }
        });

        final dcBiased = synthTone(
          440.0,
          const [1.0],
          length: frameSize * 2,
          amplitude: 0.2,
          dcOffset: 0.6,
        );
        isolate.postSamples(dcBiased);
        final liveRes = await completer.future.timeout(
          const Duration(seconds: 3),
        );
        // DC bin 0 is suppressed; peak power retains the input amplitude scale.
        expect(liveRes.spectrumAmplitudes![0], 0.0);
        final bin440 = (440.0 * frameSize / sampleRate).round();
        expect(liveRes.spectrumAmplitudes![bin440], closeTo(0.02103, 0.001));

        await sub.cancel();
        await isolate.dispose();

        // OfflineAudioAnalyzer nearest-frame & DC immunity
        final offline = await OfflineAudioAnalyzer.analyze(
          samples: dcBiased,
          sampleRate: sampleRate,
          windowSize: frameSize,
          stride: 512,
          windowingFunction: WindowingFunction.hamming,
        );
        expect(offline.frames, isNotEmpty);
        expect(offline.frames.first.spectrum![0], 0.0);
        expect(
          offline.frames.first.spectrum![bin440],
          closeTo(0.029645, 0.001),
        );

        // Each frame is marked at its center, so 0.002s selects frame 0.
        final nearest = offline.getFrameAt(0.002);
        expect(nearest.timeSeconds, frameSize / (2 * sampleRate));
      },
    );

    test(
      'FFT(1) throws ArgumentError instead of reading uninitialized output',
      () {
        expect(() => FFT(1), throwsArgumentError);
      },
    );
  });
}
