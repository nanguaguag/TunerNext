import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/dsp/analysis/offline_audio_analyzer.dart';
import 'package:tuner_flutter/dsp/pipeline/tuner_dsp_pipeline.dart';

void main() {
  const sampleRate = 48000;
  const bassB0 = 30.867706;
  const pianoA0 = 27.5;
  final frameSize = AppPreferences().windowSize;

  Float32List tone(double frequency, List<double> harmonics) {
    final samples = Float32List(frameSize);
    for (var i = 0; i < frameSize; i++) {
      for (var h = 0; h < harmonics.length; h++) {
        samples[i] +=
            0.5 *
            harmonics[h] *
            math.sin(2 * math.pi * frequency * (h + 1) * i / sampleRate);
      }
    }
    return samples;
  }

  test('48 kHz factory window resolves B0 and A0 in every pitch mode', () {
    expect(frameSize, 4096);
    for (final frequency in [bassB0, pianoA0]) {
      for (final algorithm in PitchAlgorithm.values) {
        final result = TunerDspPipeline(
          frameSize: frameSize,
          algorithm: algorithm,
          sensitivity: 100,
        ).process(tone(frequency, const [1.0]), sampleRate: sampleRate);
        expect(result.isSilence, isFalse, reason: '$algorithm $frequency Hz');
        expect(
          result.rawFrequency,
          closeTo(frequency, 0.5),
          reason: '$algorithm $frequency Hz',
        );
      }
    }
  });

  test('48 kHz B0 with missing fundamental remains correctly identified', () {
    final samples = tone(bassB0, const [0.0, 1.0, 0.6, 0.3]);
    for (final algorithm in PitchAlgorithm.values) {
      final result = TunerDspPipeline(
        frameSize: frameSize,
        algorithm: algorithm,
        sensitivity: 100,
      ).process(samples, sampleRate: sampleRate);
      expect(result.isSilence, isFalse, reason: '$algorithm');
      expect(result.rawFrequency, closeTo(bassB0, 0.5));
    }
  });

  test(
    'offline analysis uses the factory window to resolve 48 kHz B0',
    () async {
      final result = await OfflineAudioAnalyzer.analyze(
        samples: tone(bassB0, const [1.0, 0.7, 0.4]),
        sampleRate: sampleRate,
        windowSize: frameSize,
        stride: frameSize ~/ 2,
        sensitivity: 100,
        includeSpectra: false,
      );
      expect(result.frames, isNotEmpty);
      expect(result.frames.first.isSilence, isFalse);
      expect(result.frames.first.frequency, closeTo(bassB0, 0.5));
    },
  );

  test('48 kHz broadband noise is rejected in every pitch mode', () {
    final random = math.Random(20261201);
    final noise = Float32List.fromList(
      List.generate(frameSize, (_) => 0.25 * (random.nextDouble() * 2 - 1)),
    );
    for (final algorithm in PitchAlgorithm.values) {
      final result = TunerDspPipeline(
        frameSize: frameSize,
        algorithm: algorithm,
        sensitivity: 100,
      ).process(noise, sampleRate: sampleRate);
      expect(result.isSilence, isTrue, reason: '$algorithm');
    }
  });

  test('long rectangular window retains a clear 440 Hz fundamental', () {
    const frequency = 440.0;
    final samples = Float32List.fromList(
      List.generate(
        frameSize,
        (i) => 0.6 * math.sin(2 * math.pi * frequency * i / 44100),
      ),
    );
    final result = TunerDspPipeline(
      frameSize: frameSize,
      algorithm: PitchAlgorithm.mpm,
      windowingFunction: WindowingFunction.tophat,
      numFaultyValues: 4,
    ).process(samples, sampleRate: 44100);
    expect(result.isSilence, isFalse);
    expect(result.rawFrequency, closeTo(frequency, 2.0));
  });
}
