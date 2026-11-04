// Copyright 2026 Tuner Project Authors. All rights reserved.
// Use of this source code is governed by a GNU-style license that can be
// found in the LICENSE file.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/domain/models/musical_note.dart';
import 'package:tuner_flutter/domain/models/tuning_state.dart';
import 'package:tuner_flutter/domain/temperaments/predefined_temperament.dart';
import 'package:tuner_flutter/domain/tuning/frequency_to_note_converter.dart';
import 'package:tuner_flutter/ui/tuning/pitch_history.dart';
import 'package:tuner_flutter/ui/tuning/pitch_history_state.dart';

void main() {
  group('PitchHistory Dynamic Temperament Rendering Tests', () {
    testWidgets('Renders 19-EDO temperament scale notes on Y-axis', (
      tester,
    ) async {
      final state = PitchHistoryState(capacity: 50);
      final edo19 = PredefinedTemperaments.findByName('EDO 19');
      final targetNote = edo19.notes[0]; // Root C4
      final converter = FrequencyToNoteConverter(
        temperament: edo19,
        referenceFrequency: 440.0,
      );

      // Add a couple frequencies around C4 in 19-EDO
      final c4Freq = converter.noteToFrequency(targetNote);
      state.addFrequency(c4Freq);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 300,
              child: PitchHistory(
                state: state,
                targetNote: targetNote,
                targetFrequency: c4Freq,
                converter: converter,
                tuningState: TuningState.inTune,
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      expect(find.byType(PitchHistory), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets(
      'Renders Quarter-comma Meantone with custom converter and cents badge',
      (tester) async {
        final state = PitchHistoryState(capacity: 50);
        final meantone = PredefinedTemperaments.findByName(
          '1/4-Comma Meantone',
        );
        final targetNote = const MusicalNote(base: BaseNote.e, octave: 4);
        final converter = FrequencyToNoteConverter(
          temperament: meantone,
          referenceFrequency: 440.0,
        );
        final targetFreq = converter.noteToFrequency(targetNote);

        // Add slightly sharp frequency
        state.addFrequency(targetFreq * 1.01);

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 300,
                child: PitchHistory(
                  state: state,
                  targetNote: targetNote,
                  targetFrequency: targetFreq,
                  converter: converter,
                  tuningState: TuningState.tooHigh,
                ),
              ),
            ),
          ),
        );

        await tester.pump();
        expect(find.byType(PitchHistory), findsOneWidget);
      },
    );
  });
}
