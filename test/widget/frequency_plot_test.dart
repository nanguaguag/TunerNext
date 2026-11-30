import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/ui/plot/spectrum_plot.dart';

void main() {
  group('SpectrumPlot Widget Tests', () {
    testWidgets('renders SpectrumPlot with spectrum data and markers', (
      tester,
    ) async {
      final spectrum = Float32List(1025);
      spectrum[20] = 1.0;
      spectrum[40] = 0.6;
      spectrum[60] = 0.3;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 250,
              child: SpectrumPlot(
                spectrum: spectrum,
                sampleRate: 44100,
                targetFrequency: 440.0,
                currentFrequency: 440.0,
                harmonicFrequencies: const [440.0, 880.0, 1320.0],
              ),
            ),
          ),
        ),
      );

      expect(find.byType(SpectrumPlot), findsOneWidget);
      expect(find.text('440.0 Hz'), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('tap resets viewport gesture and tolerates null spectrum', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 250,
              child: SpectrumPlot(spectrum: null, targetFrequency: 440.0),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(SpectrumPlot));
      await tester.pump();
      expect(find.byType(SpectrumPlot), findsOneWidget);
    });
  });
}
