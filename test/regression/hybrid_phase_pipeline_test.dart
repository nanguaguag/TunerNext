import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/dsp/pipeline/tuner_dsp_pipeline.dart';

void main() {
  const sampleRate = 48000;
  const frameSize = 4096;
  const hop = 512;
  const frequency = 443.7;

  Float32List frame(int start, int rate) => Float32List.fromList(
    List<double>.generate(
      frameSize,
      (i) => 0.5 * math.sin(2 * math.pi * frequency * (start + i) / rate),
    ),
  );

  TunerDspPipeline pipeline() => TunerDspPipeline(
    frameSize: frameSize,
    algorithm: PitchAlgorithm.hybridJacobsen,
    useSpectralRefinement: false,
    useMedianFilter: false,
    useOctaveJumpGate: false,
    useSmoother: false,
    sensitivity: 100,
  );

  test(
    'live Hybrid uses contiguous frame phases and clears history on gaps',
    () {
      final dsp = pipeline();
      final first = dsp.process(
        frame(0, sampleRate),
        sampleRate: sampleRate,
        hopSize: hop,
        frameStartSample: 0,
      );
      final second = dsp.process(
        frame(hop, sampleRate),
        sampleRate: sampleRate,
        hopSize: hop,
        frameStartSample: hop,
      );
      expect(first.phaseRefined, isFalse);
      expect(second.phaseRefined, isTrue);
      expect(second.rawFrequency, closeTo(frequency, 1.0));

      final afterGap = dsp.process(
        frame(hop * 3, sampleRate),
        sampleRate: sampleRate,
        hopSize: hop,
        frameStartSample: hop * 3,
      );
      expect(afterGap.phaseRefined, isFalse);
      dsp.reset();
      final afterReset = dsp.process(
        frame(hop * 4, sampleRate),
        sampleRate: sampleRate,
        hopSize: hop,
        frameStartSample: hop * 4,
      );
      expect(afterReset.phaseRefined, isFalse);
    },
  );

  test(
    'phase history is not reused across sample rates or implicit frames',
    () {
      final dsp = pipeline();
      dsp.process(
        frame(0, sampleRate),
        sampleRate: sampleRate,
        hopSize: hop,
        frameStartSample: 0,
      );
      final changedRate = dsp.process(
        frame(hop, 44100),
        sampleRate: 44100,
        hopSize: hop,
        frameStartSample: hop,
      );
      expect(changedRate.phaseRefined, isFalse);
      final implicit = dsp.process(
        frame(hop * 2, 44100),
        sampleRate: 44100,
        hopSize: hop,
      );
      expect(implicit.phaseRefined, isFalse);
    },
  );
}
