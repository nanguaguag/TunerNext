import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/domain/models/musical_note.dart';
import 'package:tuner_flutter/domain/models/tuning_state.dart';
import 'package:tuner_flutter/domain/tuning/frequency_to_note_converter.dart';
import 'package:tuner_flutter/ui/screens/instrument_tuner_screen.dart';
import 'package:tuner_flutter/ui/tuning/pitch_history.dart';
import 'package:tuner_flutter/ui/tuning/pitch_history_state.dart';

final _converter = FrequencyToNoteConverter();
const _target = MusicalNote(base: BaseNote.a, octave: 4);

Widget _view(PitchHistoryState state, {double height = 240}) => MaterialApp(
  home: Scaffold(
    body: RepaintBoundary(
      key: const Key('live-image'),
      child: SizedBox(
        width: 360,
        height: height,
        child: PitchHistory(
          state: state,
          converter: _converter,
          targetNote: _target,
          targetFrequency: 440,
          tuningState: TuningState.tooHigh,
          tickLineColor: const Color(0xff0000ff),
        ),
      ),
    ),
  ),
);

dynamic _painter(WidgetTester tester) => tester
    .widget<CustomPaint>(
      find.descendant(
        of: find.byType(PitchHistory),
        matching: find.byType(CustomPaint),
      ),
    )
    .painter!;

(double, double) _range(WidgetTester tester) {
  final painter = _painter(tester);
  return (painter.indexMin as double, painter.indexMax as double);
}

void _expectVisible(WidgetTester tester, double frequency) {
  final (min, max) = _range(tester);
  final painter = _painter(tester);
  final index = (painter.converter as FrequencyToNoteConverter).scaleFrequencies
      .getFrequencyIndex(frequency);
  final height =
      tester.getSize(find.byType(PitchHistory)).height -
      (painter.padding as EdgeInsets).vertical;
  final y = (max - index) / (max - min) * height;
  // Largest existing circle/triangle extent: (1.5 + 1.3 * 1.2) * size / 2.
  expect(
    y,
    inInclusiveRange(15.3, height - 15.3),
    reason: '$frequency Hz, range $min..$max',
  );
}

void main() {
  testWidgets('live grid remains readable over a wide locked-target range', (
    tester,
  ) async {
    final state = PitchHistoryState(capacity: 80)..addFrequency(3500);
    addTearDown(state.dispose);
    await tester.pumpWidget(_view(state));
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(const Key('live-image')),
    );
    final clusters = await tester.runAsync(() async {
      final image = await boundary.toImage();
      final data = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!;
      var clusters = 0;
      var previousBlue = false;
      for (var y = 0; y < image.height; y++) {
        final offset = (y * image.width + 100) * 4;
        final blue =
            data.getUint8(offset) < 80 &&
            data.getUint8(offset + 1) < 80 &&
            data.getUint8(offset + 2) > 200;
        if (blue && !previousBlue) clusters++;
        previousBlue = blue;
      }
      image.dispose();
      return clusters;
    });
    expect(clusters, inInclusiveRange(1, 15));
  });

  testWidgets(
    'main screen delivers changing high notes to a visible current point',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(const MaterialApp(home: InstrumentTunerScreen()));
      for (final frequency in [440.0, 3500.0, 196.0, 4000.0]) {
        await tester.pumpWidget(
          MaterialApp(home: InstrumentTunerScreen(currentFrequency: frequency)),
        );
        expect(_painter(tester).state.latestFrequency, frequency);
        _expectVisible(tester, frequency);
      }
    },
  );

  testWidgets('small live plot keeps the complete high-note triangle visible', (
    tester,
  ) async {
    final state = PitchHistoryState(capacity: 80);
    addTearDown(state.dispose);
    await tester.pumpWidget(_view(state, height: 120));
    state.addFrequency(4500);
    await tester.pump();
    _expectVisible(tester, 4500);
  });

  testWidgets('all voiced Flower Dance frames stay inside the live viewport', (
    tester,
  ) async {
    final fixture =
        jsonDecode(
              File(
                'test/fixtures/flower_dance_pitch_track.json',
              ).readAsStringSync(),
            )
            as Map<String, dynamic>;
    final track = fixture['frequencies'] as List<dynamic>;
    final hop = Duration(
      microseconds:
          ((fixture['hopSize'] as int) / (fixture['sampleRate'] as int) * 1e6)
              .round(),
    );
    final state = PitchHistoryState(capacity: 129);
    addTearDown(state.dispose);
    await tester.pumpWidget(_view(state));
    var hidden = 0;
    var voiced = 0;
    for (final sample in track) {
      final frequency = (sample as num?)?.toDouble();
      state.addFrequency(frequency);
      await tester.pump(hop);
      if (frequency == null) continue;
      voiced++;
      final (min, max) = _range(tester);
      final index = _converter.scaleFrequencies.getFrequencyIndex(frequency);
      if (index < min || index > max) hidden++;
    }
    debugPrint('Flower Dance: $hidden hidden points / $voiced voiced frames');
    expect(voiced, fixture['voicedFrames']);
    expect(hidden, 0);
  });

  testWidgets(
    'abrupt high and low notes remain visible on every animation frame',
    (tester) async {
      final state = PitchHistoryState(capacity: 80);
      addTearDown(state.dispose);
      await tester.pumpWidget(_view(state));
      for (final frequency in [3500.0, 196.0, 4500.0, 440.0]) {
        state.addFrequency(frequency);
        await tester.pump();
        _expectVisible(tester, frequency);
        for (var i = 0; i < 18; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          _expectVisible(tester, frequency);
        }
      }
    },
  );

  testWidgets('continuous steady samples let viewport contraction finish', (
    tester,
  ) async {
    final state = PitchHistoryState(capacity: 80)..addFrequency(3500);
    addTearDown(state.dispose);
    await tester.pumpWidget(_view(state));
    state.addFrequency(440);
    await tester.pump();
    for (var i = 0; i < 14; i++) {
      state.addFrequency(440);
      await tester.pump(const Duration(milliseconds: 23));
    }
    final targetIndex = _converter.getNoteIndex(_target)!.toDouble();
    final (min, max) = _range(tester);
    expect(min, closeTo(targetIndex - 1.5, 1e-9));
    expect(max, closeTo(targetIndex + 1.5, 1e-9));
  });

  testWidgets('6 Hz high vibrato does not make the note grid oscillate', (
    tester,
  ) async {
    final state = PitchHistoryState(capacity: 80)..addFrequency(3520);
    addTearDown(state.dispose);
    await tester.pumpWidget(_view(state));
    final initial = _range(tester);
    for (var i = 0; i < 90; i++) {
      final frequency =
          3520.0 *
          math.pow(2, 40 * math.sin(2 * math.pi * 6 * i * 0.023) / 1200);
      state.addFrequency(frequency);
      await tester.pump(const Duration(milliseconds: 23));
      _expectVisible(tester, frequency);
      expect(_range(tester), initial);
    }
  });

  testWidgets(
    'manual wheel pan stops active follow animation until tap reset',
    (tester) async {
      final state = PitchHistoryState(capacity: 80)..addFrequency(3500);
      addTearDown(state.dispose);
      await tester.pumpWidget(_view(state));
      state.addFrequency(440);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final finder = find.byType(PitchHistory);
      await tester.sendEventToBinding(
        PointerScrollEvent(
          position: tester.getCenter(finder),
          scrollDelta: const Offset(0, 60),
        ),
      );
      await tester.pump();
      final manual = _range(tester);
      state.addFrequency(4000);
      await tester.pump(const Duration(milliseconds: 300));
      expect(_range(tester), manual);
      await tester.tap(finder);
      await tester.pump();
      _expectVisible(tester, 4000);
    },
  );

  testWidgets('fixed bounds still repaint fresh samples and silence gaps', (
    tester,
  ) async {
    final state = PitchHistoryState(capacity: 80)..addFrequency(440);
    addTearDown(state.dispose);
    await tester.pumpWidget(_view(state));
    var previous = _painter(tester);
    for (final frequency in [441.0, null, 442.0]) {
      state.addFrequency(frequency);
      await tester.pump();
      final current = _painter(tester);
      expect(current.shouldRepaint(previous), isTrue);
      previous = current;
    }
  });

  testWidgets('silence preserves last viewport and clears the current point', (
    tester,
  ) async {
    final state = PitchHistoryState(capacity: 80)..addFrequency(3500);
    addTearDown(state.dispose);
    await tester.pumpWidget(_view(state));
    final before = _range(tester);
    for (var i = 0; i < 20; i++) {
      state.addFrequency(null);
      await tester.pump(const Duration(milliseconds: 23));
    }
    expect(_range(tester), before);
    expect(_painter(tester).state.latestFrequency, isNull);
    state.clear();
    await tester.pumpAndSettle();
    final index = _converter.getNoteIndex(_target)!.toDouble();
    expect(_range(tester), (index - 1.5, index + 1.5));
  });
}
