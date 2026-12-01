import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/audio/audio_file_loader.dart';
import 'package:tuner_flutter/audio/wave_writer.dart';
import 'package:tuner_flutter/domain/instruments/instrument.dart';
import 'package:tuner_flutter/domain/instruments/instrument_icon.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/domain/models/musical_note.dart';
import 'package:tuner_flutter/domain/temperaments/equal_temperament.dart';
import 'package:tuner_flutter/dsp/analysis/offline_audio_analyzer.dart';
import 'package:tuner_flutter/state/tuner_controller.dart';
import 'package:tuner_flutter/ui/instruments/instruments_screen.dart';
import 'package:tuner_flutter/ui/screens/audio_analysis_screen.dart';

void main() {
  group('Slice F2: OfflineAudioAnalyzer Isolate & AudioAnalysisScreen', () {
    testWidgets('short unvoiced clip explains missing pitch data', (
      tester,
    ) async {
      final result = OfflineAnalysisResult(
        frames: const [
          AnalysisFrame(
            timeSeconds: 0,
            frequency: 0,
            confidence: 0,
            rms: 0.1,
            isSilence: true,
            isPartialWindow: true,
          ),
        ],
        durationSeconds: 0.02,
        sampleRate: 48000,
        algorithm: PitchAlgorithm.mpm,
        weightingMode: AcousticWeightingMode.none,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: AudioAnalysisScreen(
            analysisResult: result,
            fileName: 'short.wav',
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Not enough audio samples for pitch analysis.'),
        findsOneWidget,
      );
    });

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

    test(
      'Built-in whistle asset removed and AudioFileLoader decodes AAC/MP3 via native channel and host codec',
      () async {
        expect(File('assets/audio/test_music.wav').existsSync(), isFalse);
        expect(
          AudioFileLoader.supportedExtensions,
          containsAll(['wav', 'aac', 'm4a', 'mp3', 'flac', 'ogg']),
        );

        final tempDir = await Directory.systemTemp.createTemp('audio_fmt_');
        addTearDown(() => tempDir.delete(recursive: true));

        const sr = 44100;
        final pcm = Float32List(sr ~/ 2);
        for (var i = 0; i < pcm.length; i++) {
          pcm[i] = 0.55 * math.sin(2 * math.pi * 440.0 * i / sr);
        }

        final int16Bytes = ByteData(pcm.length * 2);
        for (var i = 0; i < pcm.length; i++) {
          int16Bytes.setInt16(i * 2, (pcm[i] * 32767).round(), Endian.little);
        }

        final aacFile = File('${tempDir.path}/tone.aac');
        await aacFile.writeAsBytes([0xFF, 0xF1, 0x50, 0x80]);

        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(TunerController.platformChannel, (
              call,
            ) async {
              if (call.method == 'decodeAudioFile') {
                return {
                  'sampleRate': sr,
                  'pcm16Bytes': int16Bytes.buffer.asUint8List(),
                };
              }
              return null;
            });
        addTearDown(() {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(TunerController.platformChannel, null);
        });

        final channelDecoded = await AudioFileLoader.loadFromFile(aacFile.path);
        expect(channelDecoded.sampleRate, sr);
        expect(channelDecoded.samples.length, pcm.length);

        final offlineChannelRes = await OfflineAudioAnalyzer.analyze(
          samples: channelDecoded.samples,
          sampleRate: channelDecoded.sampleRate,
          includeSpectra: false,
        );
        expect(
          offlineChannelRes.getFrameAt(0.25).frequency,
          closeTo(440.0, 2.0),
        );

        // Also test real encoded .m4a (AAC) and .mp3 round-trip if ffmpeg is present
        final srcWav = File('${tempDir.path}/src.wav');
        await srcWav.writeAsBytes(
          WaveWriter.encodeWavBytes(data: pcm, sampleRate: sr),
        );
        final mp3File = File('${tempDir.path}/tone.mp3');
        final m4aFile = File('${tempDir.path}/tone.m4a');

        ProcessResult? ffCheck;
        try {
          ffCheck = await Process.run('ffmpeg', ['-version']);
        } catch (_) {}

        if (ffCheck != null && ffCheck.exitCode == 0) {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMethodCallHandler(TunerController.platformChannel, null);
          final mp3Enc = await Process.run('ffmpeg', [
            '-y',
            '-i',
            srcWav.path,
            mp3File.path,
          ]);
          final m4aEnc = await Process.run('ffmpeg', [
            '-y',
            '-i',
            srcWav.path,
            '-c:a',
            'aac',
            m4aFile.path,
          ]);
          if (mp3Enc.exitCode == 0) {
            final mp3Decoded = await AudioFileLoader.loadFromFile(mp3File.path);
            final mp3Res = await OfflineAudioAnalyzer.analyze(
              samples: mp3Decoded.samples,
              sampleRate: mp3Decoded.sampleRate,
              includeSpectra: false,
            );
            expect(mp3Res.getFrameAt(0.25).frequency, closeTo(440.0, 3.0));
          }
          if (m4aEnc.exitCode == 0) {
            final m4aDecoded = await AudioFileLoader.loadFromFile(m4aFile.path);
            final m4aRes = await OfflineAudioAnalyzer.analyze(
              samples: m4aDecoded.samples,
              sampleRate: m4aDecoded.sampleRate,
              includeSpectra: false,
            );
            expect(m4aRes.getFrameAt(0.25).frequency, closeTo(440.0, 3.0));
          }
        }
      },
    );
  });
}
