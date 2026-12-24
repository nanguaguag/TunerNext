import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/core/theme/tuner_theme.dart';
import 'package:tuner_flutter/domain/instruments/predefined_instruments.dart';
import 'package:tuner_flutter/ui/instruments/instrument_button.dart';
import 'package:tuner_flutter/ui/instruments/strings.dart';
import 'package:tuner_flutter/ui/screens/instrument_tuner_screen.dart';
import 'package:tuner_flutter/ui/tuning/pitch_history.dart';

void main() {
  group('InstrumentTunerScreen Widget', () {
    testWidgets('renders all major components: button, strings, plot', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: TunerTheme.light(),
          home: const InstrumentTunerScreen(
            initialInstrument: PredefinedInstruments.guitarStandard,
          ),
        ),
      );

      // Verify InstrumentButton
      expect(find.byType(InstrumentButton), findsOneWidget);
      expect(find.text('6-string guitar'), findsOneWidget);

      // Verify Strings fretboard
      expect(find.byType(Strings), findsOneWidget);

      // Verify PitchHistory canvas
      expect(find.byType(PitchHistory), findsOneWidget);
    });

    testWidgets('tap on string locks target note', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: TunerTheme.light(),
          home: const InstrumentTunerScreen(
            initialInstrument: PredefinedInstruments.guitarStandard,
          ),
        ),
      );

      // Tap on D3 string
      await tester.tap(find.text('D3'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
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
          theme: TunerTheme.light(),
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(1.8)),
            child: const InstrumentTunerScreen(
              initialInstrument: PredefinedInstruments.guitarStandard,
            ),
          ),
        ),
      );

      expect(find.byType(InstrumentTunerScreen), findsOneWidget);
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
            theme: TunerTheme.light(),
            home: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2.5)),
              child: const InstrumentTunerScreen(
                initialInstrument: PredefinedInstruments.guitarStandard,
              ),
            ),
          ),
        );
        expect(find.byType(InstrumentTunerScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('overflow menu provides import, export, and share actions', (
      tester,
    ) async {
      var imported = false;
      var exported = false;
      var shared = false;
      await tester.pumpWidget(
        MaterialApp(
          theme: TunerTheme.light(),
          home: InstrumentTunerScreen(
            initialInstrument: PredefinedInstruments.guitarStandard,
            onOpenAudioAnalysis: () => imported = true,
            onExportWav: () => exported = true,
            onShareWav: () => shared = true,
          ),
        ),
      );

      final moreBtn = find.byKey(
        const ValueKey('instrument_more_actions_button'),
      );
      expect(moreBtn, findsOneWidget);

      await tester.tap(moreBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Import & Analyze Audio'));
      await tester.pumpAndSettle();
      expect(imported, isTrue);

      await tester.tap(moreBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Export WAV snapshot'));
      await tester.pumpAndSettle();
      expect(exported, isTrue);

      await tester.tap(moreBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      expect(shared, isTrue);
    });
  });
}
