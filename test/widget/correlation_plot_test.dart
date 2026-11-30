import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/ui/plot/autocorrelation_plot.dart';

void main() {
  group('AutocorrelationPlot Widget Tests', () {
    testWidgets('renders AutocorrelationPlot with waveform and zero line', (
      tester,
    ) async {
      final corr = Float32List(1024);
      corr[0] = 1.0;
      corr[100] = 0.9;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 250,
              child: AutocorrelationPlot(
                correlation: corr,
                zeroPositionNormalized: 0.5,
                sampleRate: 44100,
                targetFrequency: 440.0,
                currentFrequency: 440.0,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(AutocorrelationPlot), findsOneWidget);
      expect(find.text('τ = 2.27 ms'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('tap resets viewport gesture and tolerates null correlation', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 250,
              child: AutocorrelationPlot(
                correlation: null,
                targetFrequency: 440.0,
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(AutocorrelationPlot));
      await tester.pump();
      expect(find.byType(AutocorrelationPlot), findsOneWidget);
    });
  });
}
