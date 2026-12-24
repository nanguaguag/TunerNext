import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/domain/models/musical_note.dart';
import 'package:tuner_flutter/domain/models/tuning_state.dart';
import 'package:tuner_flutter/ui/plot/autocorrelation_plot.dart';
import 'package:tuner_flutter/ui/plot/spectrum_plot.dart';
import 'package:tuner_flutter/ui/screens/scientific_tuner_screen.dart';
import 'package:tuner_flutter/ui/staff/note_staff.dart';
import 'package:tuner_flutter/ui/staff/note_staff_painter.dart';
import 'package:tuner_flutter/ui/tuning/pitch_history.dart';

void main() {
  group('ScientificTunerScreen Widget Tests', () {
    testWidgets('staff moves an exact E-flat by its own deviation', (
      tester,
    ) async {
      const eFlat = MusicalNote(
        base: BaseNote.e,
        modifier: NoteModifier.flat,
        octave: 2,
      );
      await tester.pumpWidget(
        const MaterialApp(
          home: ScientificTunerScreen(
            targetNote: MusicalNote(base: BaseNote.e, octave: 2),
            currentNote: eFlat,
            currentFrequency: 77.78174593052023,
            centsDeviation: -100,
          ),
        ),
      );
      final paint = tester.widget<CustomPaint>(
        find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint && widget.painter is NoteStaffPainter,
        ),
      );
      final painter = paint.painter! as NoteStaffPainter;
      expect(painter.centsDeviation, -100);
      expect(painter.currentNoteDeviation, closeTo(0, 1e-8));
    });

    testWidgets('renders all 3 plots and overflow menu in portrait mode', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      var wavExported = false;
      var openedPrefs = false;

      await tester.pumpWidget(
        MaterialApp(
          home: ScientificTunerScreen(
            targetNote: const MusicalNote(base: BaseNote.a, octave: 4),
            currentFrequency: 440.0,
            tuningState: TuningState.inTune,
            canNavigateUp: true,
            onOpenPreferences: () => openedPrefs = true,
            onExportWav: () => wavExported = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Scientific Tuner'), findsOneWidget);
      expect(find.text('Frequency Spectrum (FFT) · FS²'), findsOneWidget);
      expect(find.text('Autocorrelation R_xx(τ)'), findsOneWidget);
      expect(find.text('Pitch History'), findsOneWidget);

      expect(find.byType(SpectrumPlot), findsOneWidget);
      expect(find.byType(AutocorrelationPlot), findsOneWidget);
      expect(find.byType(PitchHistory), findsOneWidget);
      expect(find.byType(NoteStaff), findsOneWidget);

      // Verify Export WAV action inside overflow menu in AppBar
      final moreBtn = find.byKey(
        const ValueKey('scientific_more_actions_button'),
      );
      expect(moreBtn, findsOneWidget);
      await tester.tap(moreBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Export WAV snapshot'));
      await tester.pumpAndSettle();
      expect(wavExported, isTrue);

      // Verify Settings action
      final settingsIcon = find.byIcon(Icons.settings);
      expect(settingsIcon, findsOneWidget);
      await tester.tap(settingsIcon);
      expect(openedPrefs, isTrue);
    });

    testWidgets('renders side-by-side layout in landscape mode', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        const MaterialApp(
          home: ScientificTunerScreen(
            targetNote: MusicalNote(base: BaseNote.a, octave: 4),
            currentFrequency: 440.0,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Scientific Tuner'), findsOneWidget);
      expect(find.text('Frequency Spectrum (FFT) · FS²'), findsOneWidget);
      expect(find.text('Autocorrelation R_xx(τ)'), findsOneWidget);
      expect(find.text('Pitch History'), findsOneWidget);
      expect(find.byType(NoteStaff), findsOneWidget);
    });

    testWidgets('compact viewport tolerates enlarged text without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.8)),
            child: const ScientificTunerScreen(
              targetNote: MusicalNote(base: BaseNote.a, octave: 4),
              currentFrequency: 440,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ScientificTunerScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'compact landscape tolerates very large text without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(568, 320);
        tester.view.devicePixelRatio = 1;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        await tester.pumpWidget(
          MaterialApp(
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2.5)),
              child: const ScientificTunerScreen(
                targetNote: MusicalNote(base: BaseNote.a, octave: 4),
                currentFrequency: 440,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(ScientificTunerScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'renders dense SpectrumPlot and AutocorrelationPlot when raw buffers provided',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1200));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final spectrum = Float32List(1025);
        spectrum[100] = 1.0;
        final correlation = Float32List(1024);
        correlation[0] = 1.0;

        await tester.pumpWidget(
          MaterialApp(
            home: ScientificTunerScreen(
              spectrumAmplitudes: spectrum,
              correlationValues: correlation,
              currentFrequency: 440.0,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(SpectrumPlot), findsOneWidget);
        expect(find.byType(AutocorrelationPlot), findsOneWidget);
        expect(
          tester.widget<SpectrumPlot>(find.byType(SpectrumPlot)).title,
          contains('FS²'),
        );
        expect(
          tester
              .widget<AutocorrelationPlot>(find.byType(AutocorrelationPlot))
              .maxLagMs,
          40.0,
        );
      },
    );

    testWidgets('renders instrument list action and handles click', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(800, 1200);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      var instrumentClicked = false;

      await tester.pumpWidget(
        MaterialApp(
          home: ScientificTunerScreen(
            onOpenInstrumentList: () => instrumentClicked = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final instrumentBtn = find.byIcon(Icons.queue_music);
      expect(instrumentBtn, findsOneWidget);
      await tester.tap(instrumentBtn);
      expect(instrumentClicked, isTrue);
    });
  });
}
