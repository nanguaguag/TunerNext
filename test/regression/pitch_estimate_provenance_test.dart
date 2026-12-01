import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/audio/audio_messages.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/dsp/pipeline/tuner_dsp_pipeline.dart';
import 'package:tuner_flutter/ui/screens/scientific_tuner_screen.dart';

void main() {
  Float32List sine(double frequency) => Float32List.fromList(
    List<double>.generate(
      4096,
      (i) => 0.5 * math.sin(2 * math.pi * frequency * i / 48000),
    ),
  );

  test('result distinguishes selected MPM from accepted TWM override', () {
    final input = sine(440);
    final selected = TunerDspPipeline(
      frameSize: 4096,
      algorithm: PitchAlgorithm.mpm,
      useSpectralRefinement: false,
      sensitivity: 100,
    ).process(input, sampleRate: 48000);
    final fused = TunerDspPipeline(
      frameSize: 4096,
      algorithm: PitchAlgorithm.mpm,
      sensitivity: 100,
    ).process(input, sampleRate: 48000);
    expect(selected.isSilence, isFalse);
    expect(selected.estimateSource, PitchEstimateSource.selected);
    expect(fused.isSilence, isFalse);
    expect(fused.algorithm, PitchAlgorithm.mpm);
    expect(fused.estimateSource, PitchEstimateSource.twmOverride);

    final message = AudioAnalysisResult.fromPipelineResult(fused);
    expect(message.algorithm, PitchAlgorithm.mpm);
    expect(message.estimateSource, PitchEstimateSource.twmOverride);
  });

  testWidgets('scientific UI shows actual candidate route', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ScientificTunerScreen(
          currentFrequency: 440,
          pitchAlgorithm: PitchAlgorithm.mpm,
          estimateSource: PitchEstimateSource.twmOverride,
        ),
      ),
    );
    expect(find.byKey(const ValueKey('pitch_estimate_source')), findsOneWidget);
    expect(find.text('MPM → TWM'), findsOneWidget);
  });
}
