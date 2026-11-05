import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/domain/models/musical_note.dart';
import 'package:tuner_flutter/domain/models/tuning_state.dart';
import 'package:tuner_flutter/dsp/analysis/offline_audio_analyzer.dart';
import 'package:tuner_flutter/ui/plot/static_pitch_timeline_plot.dart';

void main() {
  group('StaticPitchTimelinePlot Jump Break & Robust Y-Axis Tests', () {
    testWidgets('Pinch, two-finger pan and wheel stay within time bounds', (
      tester,
    ) async {
      final frames = List<AnalysisFrame>.generate(
        21,
        (i) => AnalysisFrame(
          timeSeconds: i * 0.5,
          frequency: 440,
          confidence: 0.9,
          rms: 0.2,
          isSilence: false,
        ),
      );
      var seekTime = -1.0;
      final finder = find.byType(StaticPitchTimelinePlot);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 360,
              child: StaticPitchTimelinePlot(
                frames: frames,
                durationSeconds: 10,
                currentTime: 5,
                onSeekTime: (value) => seekTime = value,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      (double, double) viewport() {
        final paint = tester.widget<CustomPaint>(
          find.descendant(of: finder, matching: find.byType(CustomPaint)),
        );
        final dynamic painter = paint.painter!;
        return (
          painter.visibleStartSeconds as double,
          painter.visibleEndSeconds as double,
        );
      }

      final initial = viewport();
      expect(initial, (0.0, 10.0));

      final center = tester.getCenter(finder);
      final leftFinger = await tester.startGesture(
        center - const Offset(60, 0),
        pointer: 1,
      );
      final rightFinger = await tester.startGesture(
        center + const Offset(60, 0),
        pointer: 2,
      );
      await rightFinger.moveTo(center + const Offset(180, 0));
      await tester.pump();
      await leftFinger.up();
      await rightFinger.up();
      await tester.pump();

      final zoomed = viewport();
      expect(zoomed.$2 - zoomed.$1, lessThan(10.0));
      expect(zoomed.$1, greaterThanOrEqualTo(0.0));
      expect(zoomed.$2, lessThanOrEqualTo(10.0));

      final panCenter = tester.getCenter(finder);
      final panLeft = await tester.startGesture(
        panCenter - const Offset(40, 0),
        pointer: 3,
      );
      final panRight = await tester.startGesture(
        panCenter + const Offset(40, 0),
        pointer: 4,
      );
      await panLeft.moveBy(const Offset(-100, 0));
      await panRight.moveBy(const Offset(-100, 0));
      await tester.pump();
      await panLeft.up();
      await panRight.up();
      await tester.pump();
      final panned = viewport();
      expect(panned, isNot(zoomed));
      expect(panned.$1, greaterThanOrEqualTo(0.0));
      expect(panned.$2, lessThanOrEqualTo(10.0));

      for (final dx in [100000.0, -100000.0]) {
        await tester.sendEventToBinding(
          PointerScrollEvent(
            position: tester.getCenter(finder),
            scrollDelta: Offset(dx, 0),
          ),
        );
        await tester.pump();
        final scrolled = viewport();
        expect(scrolled.$1, greaterThanOrEqualTo(0.0));
        expect(scrolled.$2, lessThanOrEqualTo(10.0));
      }

      // Single-pointer dragging retains seek behavior in the active time window.
      await tester.drag(finder, const Offset(80, 0));
      await tester.pump();
      final afterSeek = viewport();
      expect(seekTime, inInclusiveRange(afterSeek.$1, afterSeek.$2));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Renders frames with large pitch jumps without error or crash', (
      tester,
    ) async {
      await tester.binding.setSurfaceSize(const Size(800, 600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      // Create alternating frames mimicking polyphonic song (bass 65Hz vs cymbals 12000Hz vs vocal 440Hz)
      final frames = <AnalysisFrame>[
        const AnalysisFrame(
          timeSeconds: 0.0,
          frequency: 65.0, // G1
          confidence: 0.9,
          rms: 0.2,
          isSilence: false,
        ),
        const AnalysisFrame(
          timeSeconds: 0.05,
          frequency: 12000.0, // High cymbal spike
          confidence: 0.8,
          rms: 0.2,
          isSilence: false,
        ),
        const AnalysisFrame(
          timeSeconds: 0.10,
          frequency: 440.0, // A4 Vocal melody
          confidence: 0.95,
          rms: 0.3,
          isSilence: false,
        ),
        const AnalysisFrame(
          timeSeconds: 0.15,
          frequency: 442.0, // A4 Vocal melody (continuous)
          confidence: 0.96,
          rms: 0.3,
          isSilence: false,
        ),
        const AnalysisFrame(
          timeSeconds: 0.20,
          frequency: 0.0, // Silence
          confidence: 0.0,
          rms: 0.0,
          isSilence: true,
        ),
        const AnalysisFrame(
          timeSeconds: 0.30,
          frequency: 330.0, // E4 Vocal melody after silence
          confidence: 0.92,
          rms: 0.25,
          isSilence: false,
        ),
      ];

      double seekTarget = -1.0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 400,
              child: StaticPitchTimelinePlot(
                frames: frames,
                durationSeconds: 1.0,
                currentTime: 0.10,
                onSeekTime: (t) => seekTarget = t,
                targetNote: const MusicalNote(base: BaseNote.a, octave: 4),
                targetFrequency: 440.0,
                tuningState: TuningState.inTune,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // CustomPaint is rendered
      expect(find.byType(CustomPaint), findsWidgets);

      // Tap on plot to seek
      await tester.tapAt(const Offset(400, 200));
      await tester.pumpAndSettle();

      expect(seekTarget, greaterThan(0.0));
      expect(seekTarget, lessThanOrEqualTo(1.0));
    });

    testWidgets(
      'Wide pitch span (> 48 semitones) adapts Y-axis labels cleanly',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 600));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        // Frames spanning from C2 (~65Hz) to C7 (~2093Hz) - span > 60 semitones
        final frames = <AnalysisFrame>[
          const AnalysisFrame(
            timeSeconds: 0.0,
            frequency: 65.4, // C2
            confidence: 0.9,
            rms: 0.2,
            isSilence: false,
          ),
          const AnalysisFrame(
            timeSeconds: 0.5,
            frequency: 2093.0, // C7
            confidence: 0.9,
            rms: 0.2,
            isSilence: false,
          ),
        ];

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 800,
                height: 400,
                child: StaticPitchTimelinePlot(
                  frames: frames,
                  durationSeconds: 1.0,
                  currentTime: 0.0,
                  onSeekTime: (_) {},
                  targetNote: const MusicalNote(base: BaseNote.a, octave: 4),
                  targetFrequency: 440.0,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(CustomPaint), findsWidgets);
      },
    );
  });
}
