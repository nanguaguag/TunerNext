import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/domain/temperaments/predefined_temperament.dart';
import 'package:tuner_flutter/domain/tuning/frequency_to_note_converter.dart';
import 'package:tuner_flutter/dsp/analysis/offline_audio_analyzer.dart';
import 'package:tuner_flutter/ui/plot/static_pitch_timeline_plot.dart';

AnalysisFrame _frame(double time, double frequency) => AnalysisFrame(
  timeSeconds: time,
  frequency: frequency,
  confidence: 0.9,
  rms: 0.2,
  isSilence: false,
);

Widget _view(
  List<AnalysisFrame> frames, {
  FrequencyToNoteConverter? converter,
}) => MaterialApp(
  theme: ThemeData(
    colorScheme: const ColorScheme.light(primary: Color(0xffff00ff)),
  ),
  home: Scaffold(
    body: RepaintBoundary(
      key: const Key('timeline-image'),
      child: SizedBox(
        width: 360,
        height: 240,
        child: StaticPitchTimelinePlot(
          frames: frames,
          durationSeconds: 10,
          currentTime: 0,
          onSeekTime: (_) {},
          converter: converter,
        ),
      ),
    ),
  ),
);

Future<List<int>> _curveYs(WidgetTester tester, int x) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const Key('timeline-image')),
  );
  return (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    final ys = <int>[];
    for (var y = 0; y < image.height; y++) {
      final offset = (y * image.width + x) * 4;
      if (data.getUint8(offset) > 220 &&
          data.getUint8(offset + 1) < 40 &&
          data.getUint8(offset + 2) > 220) {
        ys.add(y);
      }
    }
    image.dispose();
    return ys;
  }))!;
}

void main() {
  for (final frequency in [30.0, 4500.0, 6000.0]) {
    testWidgets(
      'offline $frequency Hz trace is inside plot rather than pinned to an edge',
      (tester) async {
        // A brief valid note must also survive the old 2%/98% range truncation.
        final frames = [
          for (var i = 0; i < 200; i++) _frame(i * 0.025, 440),
          _frame(5, frequency),
        ];
        await tester.pumpWidget(_view(frames));
        await tester.pump();
        final ys = await _curveYs(tester, 196); // t=5 at x=48+(360-64)/2
        expect(ys, isNotEmpty);
        expect(
          ys.every((y) => y > 14 && y < 214),
          isTrue,
          reason: 'actual curve pixels $ys',
        );
      },
    );
  }

  testWidgets(
    'offline non-finite frames are gaps and never enter Canvas coordinates',
    (tester) async {
      await tester.pumpWidget(
        _view([
          _frame(0, 440),
          _frame(1, double.nan),
          _frame(2, double.infinity),
          _frame(3, 0),
          _frame(4, 442),
        ]),
      );
      expect(tester.takeException(), isNull);
      expect(await _curveYs(tester, 78), isEmpty); // invalid frame at t=1
    },
  );

  testWidgets('changing temperament invalidates the offline painter', (
    tester,
  ) async {
    final frames = [_frame(0, 440), _frame(1, 880)];
    dynamic painter() => tester
        .widget<CustomPaint>(
          find.descendant(
            of: find.byType(StaticPitchTimelinePlot),
            matching: find.byType(CustomPaint),
          ),
        )
        .painter!;
    await tester.pumpWidget(
      _view(frames, converter: FrequencyToNoteConverter()),
    );
    final old = painter();
    await tester.pumpWidget(
      _view(
        frames,
        converter: FrequencyToNoteConverter(
          temperament: PredefinedTemperaments.findByName('EDO 19'),
        ),
      ),
    );
    expect(painter().shouldRepaint(old), isTrue);
  });
}
