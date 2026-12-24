import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/l10n/app_localizations.dart';
import 'package:tuner_flutter/ui/plot/autocorrelation_plot.dart';
import 'package:tuner_flutter/ui/plot/gesture_based_viewport.dart';
import 'package:tuner_flutter/ui/plot/oscilloscope_plot.dart';
import 'package:tuner_flutter/ui/screens/scientific_tuner_screen.dart';

Float32List _makeSineWave(double freq, int sampleRate, int count) {
  final out = Float32List(count);
  for (var i = 0; i < count; i++) {
    out[i] = 0.6 * math.sin(2.0 * math.pi * freq * i / sampleRate);
  }
  return out;
}

void main() {
  group('OscilloscopePlot Widget Tests', () {
    testWidgets('renders waveform trace, Vpp badge, and supports tap reset', (
      tester,
    ) async {
      final wave = _makeSineWave(440.0, 44100, 2048);
      final vp = GestureBasedViewPort();
      addTearDown(vp.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 340,
                height: 200,
                child: OscilloscopePlot(
                  waveform: wave,
                  sampleRate: 44100,
                  currentFrequency: 440.0,
                  title: 'Oscilloscope',
                  gestureBasedViewPort: vp,
                ),
              ),
            ),
          ),
        ),
      );

      expect(find.byType(OscilloscopePlot), findsOneWidget);
      expect(find.text('Oscilloscope'), findsOneWidget);
      expect(find.textContaining('Vpp'), findsOneWidget);

      await tester.tap(find.byType(OscilloscopePlot));
      await tester.pump();
      expect(find.byType(OscilloscopePlot), findsOneWidget);
    });

    testWidgets('handles null/empty waveform without exceptions', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 320,
              height: 160,
              child: OscilloscopePlot(waveform: null),
            ),
          ),
        ),
      );
      expect(find.byType(OscilloscopePlot), findsOneWidget);
      expect(find.textContaining('Vpp'), findsNothing);
    });

    testWidgets(
      'ScientificTunerScreen toggles AutocorrelationPlot <-> OscilloscopePlot and invokes onShareWav',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(420, 780));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        var sharedPressed = false;
        final wave = _makeSineWave(220.0, 48000, 2048);
        final corr = Float32List.fromList(List.filled(512, 0.5));

        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('zh'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ScientificTunerScreen(
              waveformSnapshot: wave,
              correlationValues: corr,
              currentFrequency: 220.0,
              sampleRate: 48000,
              waveWriterDuration: 2,
              onExportWav: () {},
              onShareWav: () => sharedPressed = true,
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(AutocorrelationPlot), findsOneWidget);
        expect(find.byType(OscilloscopePlot), findsNothing);

        await tester.tap(
          find.byKey(const ValueKey('scientific_oscilloscope_toggle')),
        );
        await tester.pump();

        expect(find.byType(OscilloscopePlot), findsOneWidget);
        expect(find.byType(AutocorrelationPlot), findsNothing);
        expect(find.text('时域示波器'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey('scientific_more_actions_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('scientific_share_wav_button')),
        );
        await tester.pumpAndSettle();
        expect(sharedPressed, isTrue);
      },
    );
  });
}
