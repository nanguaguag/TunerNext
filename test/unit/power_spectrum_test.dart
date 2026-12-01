import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/domain/models/dsp_enums.dart';
import 'package:tuner_flutter/dsp/fft/fft.dart';
import 'package:tuner_flutter/dsp/fft/power_spectrum.dart';
import 'package:tuner_flutter/dsp/windowing/windowing.dart';

void main() {
  const size = 1024;
  const sineBin = 128;

  for (final windowType in WindowingFunction.values) {
    test('power spectrum retains full-scale units with $windowType', () {
      final window = Windowing.getWindow(windowType, size);
      final fft = FFT(size);

      Float32List spectrumFor(double amplitude) {
        final samples = Float32List(size);
        for (var i = 0; i < size; i++) {
          samples[i] =
              amplitude *
              math.sin(2 * math.pi * sineBin * i / size) *
              window[i];
        }
        final output = Float32List(size + 2);
        fft.fftReal(samples, output);
        return PowerSpectrum.fromRealFft(output, window);
      }

      final loud = spectrumFor(0.2);
      final quiet = spectrumFor(0.1);
      expect(loud[0], 0.0);
      expect(loud[sineBin], closeTo(0.04, 1e-5));
      expect(quiet[sineBin], closeTo(0.01, 1e-5));
      expect(loud[sineBin] / quiet[sineBin], closeTo(4.0, 1e-4));
    });
  }
}
