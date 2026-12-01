import 'dart:typed_data';

/// One-sided FFT bin power in squared full-scale amplitude units (FS²).
///
/// The window's coherent gain makes a bin-centered sine of peak amplitude A
/// have power A², independent of frame size or the selected window. DC is
/// deliberately suppressed because the input has already been DC removed.
class PowerSpectrum {
  PowerSpectrum._();

  static Float32List fromRealFft(Float32List fftOutput, Float32List window) {
    final binCount = window.length ~/ 2 + 1;
    final power = Float32List(binCount);
    var windowSum = 0.0;
    for (final coefficient in window) {
      windowSum += coefficient;
    }
    final squaredGain = windowSum * windowSum;
    if (squaredGain <= 0) return power;

    for (var bin = 1; bin < binCount; bin++) {
      final real = fftOutput[2 * bin];
      final imaginary = fftOutput[2 * bin + 1];
      // Nyquist is not duplicated in the two-sided transform.
      final oneSidedFactor = bin == binCount - 1 ? 1.0 : 4.0;
      power[bin] =
          ((real * real + imaginary * imaginary) * oneSidedFactor / squaredGain)
              .clamp(0.0, 1.0);
    }
    return power;
  }
}
