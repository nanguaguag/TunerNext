import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/audio/audio_file_loader.dart';
import 'package:tuner_flutter/dsp/analysis/offline_audio_analyzer.dart';

/// Manual recording audit using the same decoder and analyzer as the app.
/// flutter test tool/recording_viewport_audit.dart --reporter expanded
/// The generated track is a UI replay fixture, not annotated pitch ground truth.
void main() {
  test(
    'export Flower Dance trajectory for viewport replay',
    () async {
      const source = 'docs/flower_dance.m4a';
      final audio = await AudioFileLoader.loadFromFile(source);
      const windowSize = 2048;
      const hopSize = 1024;
      final result = await OfflineAudioAnalyzer.analyze(
        samples: audio.samples,
        sampleRate: audio.sampleRate,
        windowSize: windowSize,
        stride: hopSize,
      );
      final track = result.extractFrequencies();
      final voiced = track.whereType<double>().toList()..sort();
      var largeJumps = 0;
      var gaps = 0;
      var longestGap = 0;
      var gapLength = 0;
      for (var i = 0; i < track.length; i++) {
        final frequency = track[i];
        if (frequency == null) {
          if (gapLength == 0) gaps++;
          gapLength++;
          longestGap = math.max(longestGap, gapLength);
        } else {
          gapLength = 0;
          if (i > 0 && track[i - 1] != null) {
            final cents = 1200 * math.log(frequency / track[i - 1]!) / math.ln2;
            if (cents.abs() > 350) largeJumps++;
          }
        }
      }
      final hash = await Process.run('shasum', ['-a', '256', source]);
      expect(hash.exitCode, 0);
      final dspCommit = await Process.run('git', [
        'log',
        '-1',
        '--format=%H',
        '--',
        'lib/dsp',
      ]);
      expect(dspCommit.exitCode, 0);
      final metadata = <String, Object>{
        'source': source,
        'sourceSha256': (hash.stdout as String).split(' ').first,
        'dspCommit': (dspCommit.stdout as String).trim(),
        'algorithm': result.algorithm.name,
        'weighting': result.weightingMode.name,
        'sampleRate': audio.sampleRate,
        'windowSize': windowSize,
        'hopSize': hopSize,
        'durationSeconds': result.durationSeconds,
        'frames': track.length,
        'voicedFrames': voiced.length,
        'minFrequency': voiced.first,
        'maxFrequency': voiced.last,
        'adjacentJumpsOver350Cents': largeJumps,
        'unpitchedRuns': gaps,
        'longestUnpitchedSeconds': longestGap * hopSize / audio.sampleRate,
        'hasAnnotatedPitchTruth': false,
      };
      stdout.writeln(const JsonEncoder.withIndent('  ').convert(metadata));
      final fixture = File('test/fixtures/flower_dance_pitch_track.json');
      await fixture.parent.create(recursive: true);
      await fixture.writeAsString(
        '${jsonEncode({...metadata, 'frequencies': track})}\n',
      );
      expect(track, isNotEmpty);
      expect(
        track.whereType<double>().every((f) => f.isFinite && f > 0),
        isTrue,
      );
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
