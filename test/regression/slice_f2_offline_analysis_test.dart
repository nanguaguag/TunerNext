import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/audio/audio_file_loader.dart';
import 'package:tuner_flutter/audio/wave_writer.dart';
import 'package:tuner_flutter/domain/instruments/instrument.dart';
import 'package:tuner_flutter/domain/instruments/instrument_icon.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/domain/models/musical_note.dart';
import 'package:tuner_flutter/domain/temperaments/equal_temperament.dart';
import 'package:tuner_flutter/dsp/analysis/offline_audio_analyzer.dart';
import 'package:tuner_flutter/ui/instruments/instruments_screen.dart';
import 'package:tuner_flutter/ui/screens/audio_analysis_screen.dart';

void main() {
  group('Slice F2: OfflineAudioAnalyzer Isolate & AudioAnalysisScreen', () {
    test(
      'OfflineAudioAnalyzer runs in Isolate.run and omits spectra when includeSpectra=false',
      () async {
        const sr = 44100;
        final samples = Float32List(8192);
        for (var i = 0; i < samples.length; i++) {
          samples[i] = 0.6 * math.sin(2 * math.pi * 440.0 * i / sr);
        }

        final liteResult = await OfflineAudioAnalyzer.analyze(
          samples: samples,
          sampleRate: sr,
          includeSpectra: false,
        );
        expect(liteResult.frames, isNotEmpty);
        expect(liteResult.frames.first.spectrum, isNull);
        expect(liteResult.frames.first.correlation, isNull);
        expect(liteResult.getFrameAt(0.1).frequency, closeTo(440.0, 2.0));
      },
    );

    test(
      'AudioFileLoader enforces maxBytes limit and detects WAV magic bytes without extension',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('slice_f2_');
        addTearDown(() => tempDir.delete(recursive: true));

        final pcm = Float32List(1024);
        for (var i = 0; i < pcm.length; i++) {
          pcm[i] = 0.5 * math.sin(2 * math.pi * 440.0 * i / 44100);
        }
        final wavBytes = WaveWriter.encodeWavBytes(
          data: pcm,
          sampleRate: 44100,
        );

        final noExtFile = File('${tempDir.path}/recording_no_ext');
        await noExtFile.writeAsBytes(wavBytes);
        final decoded = await AudioFileLoader.loadFromFile(noExtFile.path);
        expect(decoded.sampleRate, 44100);
        expect(decoded.samples.length, 1024);

        await expectLater(
          AudioFileLoader.loadFromFile(noExtFile.path, maxBytes: 100),
          throwsA(
            isA<FormatException>().having(
              (e) => e.message,
              'message',
              contains('too large'),
            ),
          ),
        );

        final badFile = File('${tempDir.path}/bad.xyz');
        await badFile.writeAsBytes([1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13]);
        await expectLater(
          AudioFileLoader.loadFromFile(badFile.path),
          throwsFormatException,
        );
      },
    );

    testWidgets(
      'AudioAnalysisScreen respects custom temperament, referenceFrequency, tolerance, and customInstruments',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1000));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        const customInst = Instrument(
          stableId: 8801,
          name: 'Baroque Lute',
          icon: InstrumentIcon.harp,
          strings: [MusicalNote(base: BaseNote.a, octave: 4)],
        );

        final result = OfflineAnalysisResult(
          frames: const [
            AnalysisFrame(
              timeSeconds: 0.0,
              frequency: 415.0,
              confidence: 0.99,
              rms: 0.2,
              isSilence: false,
            ),
          ],
          durationSeconds: 1.0,
          sampleRate: 44100,
          algorithm: PitchAlgorithm.mpm,
          weightingMode: AcousticWeightingMode.none,
        );

        await tester.pumpWidget(
          MaterialApp(
            home: AudioAnalysisScreen(
              analysisResult: result,
              fileName: 'baroque.wav',
              audioPath: '/tmp/assets/baroque.wav',
              initialInstrument: customInst,
              customInstruments: const [customInst],
              temperament: EqualTemperament.edo(19),
              referenceFrequency: 415.0,
              toleranceInCents: 3,
            ),
          ),
        );
        await tester.pumpAndSettle();

        // At 415 Hz reference, 415 Hz A4 should show 0.0c / target 415.0 Hz
        expect(find.text('Baroque Lute'), findsOneWidget);
        expect(find.text('415.0 Hz'), findsWidgets);

        // Instrument selector exposes customInstruments
        await tester.tap(find.text('Baroque Lute'));
        await tester.pumpAndSettle();
        expect(find.byType(InstrumentsScreen), findsOneWidget);
        expect(find.text('Baroque Lute'), findsOneWidget);
      },
    );
  });
}
