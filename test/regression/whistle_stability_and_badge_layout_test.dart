import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:record/record.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/audio/audio_messages.dart';
import 'package:tuner_flutter/audio/microphone_audio_source.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/domain/models/tuning_state.dart';
import 'package:tuner_flutter/dsp/pipeline/tuner_dsp_pipeline.dart';
import 'package:tuner_flutter/state/tuner_controller.dart';
import 'package:tuner_flutter/ui/plot/spectrum_plot.dart';
import 'package:tuner_flutter/ui/screens/scientific_tuner_screen.dart';

Float32List _whistleWithBreathNoise({
  required double frequency,
  required int sampleRate,
  int length = 2048,
  double toneAmplitude = 0.20,
  double noiseAmplitude = 0.08,
  int seed = 42,
}) {
  final rng = math.Random(seed);
  final out = Float32List(length);
  for (var i = 0; i < length; i++) {
    final tone =
        toneAmplitude * math.sin(2 * math.pi * frequency * i / sampleRate);
    final noise = noiseAmplitude * (2.0 * rng.nextDouble() - 1.0);
    out[i] = (tone + noise).clamp(-1.0, 1.0);
  }
  return out;
}

Float32List _broadbandNoise({int length = 2048, double amplitude = 0.15}) {
  final rng = math.Random(99);
  final out = Float32List(length);
  for (var i = 0; i < length; i++) {
    out[i] = amplitude * (2.0 * rng.nextDouble() - 1.0);
  }
  return out;
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Android UNPROCESSED audio source selection', () {
    test(
      'prefers unprocessed on Android and falls back to mic/default',
      () async {
        final attempted = <AndroidAudioSource>[];
        final driver = RecordPluginMicrophoneDriver(
          platformOverride: TargetPlatform.android,
          startStreamOverride: (config) async {
            expect(config.autoGain, isFalse);
            expect(config.echoCancel, isFalse);
            expect(config.noiseSuppress, isFalse);
            attempted.add(config.androidConfig.audioSource);
            if (config.androidConfig.audioSource ==
                AndroidAudioSource.unprocessed) {
              throw StateError('UNPROCESSED unsupported on mock device');
            }
            return const Stream<Uint8List>.empty();
          },
        );

        await driver.startStream(48000);
        expect(attempted, [
          AndroidAudioSource.unprocessed,
          AndroidAudioSource.mic,
        ]);
      },
    );

    test('uses unprocessed directly when Android device supports it', () async {
      final attempted = <AndroidAudioSource>[];
      final driver = RecordPluginMicrophoneDriver(
        platformOverride: TargetPlatform.android,
        startStreamOverride: (config) async {
          attempted.add(config.androidConfig.audioSource);
          return const Stream<Uint8List>.empty();
        },
      );

      await driver.startStream(48000);
      expect(attempted, [AndroidAudioSource.unprocessed]);
    });
  });

  group('High-register whistle DSP stability', () {
    test(
      'tracks 1500 Hz whistle with breath hiss continuously without dropping and still rejects pure noise',
      () {
        final pipeline = TunerDspPipeline(
          frameSize: 2048,
          algorithm: PitchAlgorithm.mpm,
          sensitivity: 70,
          mpmCutoffClarity: 0.55,
        );

        for (var frame = 0; frame < 6; frame++) {
          final whistle = _whistleWithBreathNoise(
            frequency: 1500.0,
            sampleRate: 48000,
            seed: 100 + frame,
          );
          final res = pipeline.process(
            whistle,
            sampleRate: 48000,
            hopSize: 512,
          );
          expect(
            res.isSilence,
            isFalse,
            reason: 'whistle frame $frame dropped',
          );
          expect(res.smoothedFrequency, closeTo(1500.0, 5.0));
          expect(res.estimateSource, PitchEstimateSource.twmOverride);
        }

        // Pure broadband breath noise without a whistle tone must remain rejected.
        final noiseOnly = _broadbandNoise();
        final noiseRes = pipeline.process(
          noiseOnly,
          sampleRate: 48000,
          hopSize: 512,
        );
        expect(noiseRes.isSilence, isTrue);
      },
    );
  });

  group('Real-time pitch dropout hangover', () {
    test(
      'holds voiced pitch across <120 ms glitches and turns unknown after sustained silence',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final notifier = container.read(tunerControllerProvider.notifier);

        // 1. Voiced frame at t = 1.000 s
        notifier.debugApplyAnalysisResult(
          const AudioAnalysisResult(
            rawFrequency: 1500.0,
            smoothedFrequency: 1500.0,
            confidence: 0.95,
            rms: 0.1,
            isSilence: false,
            algorithm: PitchAlgorithm.mpm,
            estimateSource: PitchEstimateSource.twmOverride,
            executionLatency: Duration.zero,
            timestampMicros: 1000000,
          ),
        );
        var state = container.read(tunerControllerProvider);
        expect(state.currentFrequency, 1500.0);
        expect(state.tuningState, isNot(TuningState.unknown));
        final seqAfterVoiced = state.frameSeq;

        // 2. Brief 50 ms silence glitch -> held active without advancing frameSeq
        notifier.debugApplyAnalysisResult(
          const AudioAnalysisResult(
            rawFrequency: 0.0,
            smoothedFrequency: 0.0,
            confidence: 0.0,
            rms: 0.0001,
            isSilence: true,
            algorithm: PitchAlgorithm.mpm,
            executionLatency: Duration.zero,
            timestampMicros: 1050000,
          ),
        );
        state = container.read(tunerControllerProvider);
        expect(state.currentFrequency, 1500.0);
        expect(state.tuningState, isNot(TuningState.unknown));
        expect(state.frameSeq, seqAfterVoiced);

        // 3. Recovery within hangover window at t = 1.080 s
        notifier.debugApplyAnalysisResult(
          const AudioAnalysisResult(
            rawFrequency: 1502.0,
            smoothedFrequency: 1502.0,
            confidence: 0.94,
            rms: 0.1,
            isSilence: false,
            algorithm: PitchAlgorithm.mpm,
            estimateSource: PitchEstimateSource.twmOverride,
            executionLatency: Duration.zero,
            timestampMicros: 1080000,
          ),
        );
        state = container.read(tunerControllerProvider);
        expect(state.currentFrequency, 1502.0);
        expect(state.frameSeq, seqAfterVoiced + 1);

        // 4. Sustained silence (>120 ms past last voiced frame) -> turns unknown
        notifier.debugApplyAnalysisResult(
          const AudioAnalysisResult(
            rawFrequency: 0.0,
            smoothedFrequency: 0.0,
            confidence: 0.0,
            rms: 0.0001,
            isSilence: true,
            algorithm: PitchAlgorithm.mpm,
            executionLatency: Duration.zero,
            timestampMicros: 1250000,
          ),
        );
        state = container.read(tunerControllerProvider);
        expect(state.currentFrequency, isNull);
        expect(state.tuningState, TuningState.unknown);
      },
    );
  });

  group('ScientificTunerScreen Material 3 pitch badge layout stability', () {
    testWidgets(
      'pitch source pill lives in AppBar and causes zero vertical shift between idle and MPM -> TWM',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(
          const MaterialApp(
            home: ScientificTunerScreen(
              currentFrequency: null,
              pitchAlgorithm: PitchAlgorithm.mpm,
              estimateSource: PitchEstimateSource.selected,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.byKey(const ValueKey('pitch_estimate_source')),
          ),
          findsOneWidget,
        );
        expect(find.text('MPM'), findsOneWidget);
        final idleSpectrumRect = tester.getRect(find.byType(SpectrumPlot));

        await tester.pumpWidget(
          const MaterialApp(
            home: ScientificTunerScreen(
              currentFrequency: 1500.0,
              pitchAlgorithm: PitchAlgorithm.mpm,
              estimateSource: PitchEstimateSource.twmOverride,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('MPM → TWM'), findsOneWidget);
        final activeSpectrumRect = tester.getRect(find.byType(SpectrumPlot));
        expect(activeSpectrumRect, idleSpectrumRect);
      },
    );
  });
}
