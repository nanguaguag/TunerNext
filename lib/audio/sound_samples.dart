// Metronome SoundSine envelope and SoundBank sample handling (GPL-3.0).
import 'dart:math' as math;
import 'dart:typed_data';

import '../domain/metronome/rhythm.dart';
import '../domain/metronome/sound_bank.dart';
import 'audio_file_loader.dart';

typedef SoundClip = ({Float32List samples, bool shortened});

/// Prepare a mono clip once at import. The mixer never performs sample-rate
/// conversion in its real-time loop.
abstract final class SoundSamples {
  static const rate = Tempo.sampleRate;
  static const maxSeconds = 5;

  static SoundClip prepare(DecodedAudio input) {
    final source = input.sampleRate;
    if (source <= 0 || input.samples.isEmpty) {
      throw const FormatException('Empty sound');
    }
    final length = math.min(source * maxSeconds, input.samples.length);
    final data = Float32List.sublistView(input.samples, 0, length);
    if (data.any((v) => !v.isFinite)) {
      throw const FormatException('Non-finite sample');
    }
    return (
      samples: source == rate
          ? Float32List.fromList(data)
          : _resample(data, source),
      shortened: length < input.samples.length,
    );
  }

  // Windowed sinc, with the low-pass cutoff reduced before decimation.
  // Integer time keeps a five-second clip exactly five seconds long. Reuse
  // the polyphase weights for recurring fractions (160 at 44.1 kHz).
  static Float32List _resample(Float32List input, int source) {
    final out = Float32List((input.length * rate + source - 1) ~/ source);
    final cutoff = math.min(1.0, rate / source);
    final radius = (24 / cutoff).ceil();
    final kernels = <int, Float64List>{};
    Float64List kernel(int remainder) {
      final weights = Float64List(2 * radius);
      for (var k = 0; k < weights.length; k++) {
        final x = k - radius + 1 - remainder / rate;
        final angle = math.pi * x * cutoff;
        final window = .5 + .5 * math.cos(math.pi * x / radius);
        weights[k] = window * (angle == 0 ? 1 : math.sin(angle) / angle);
      }
      return weights;
    }

    for (var i = 0; i < out.length; i++) {
      final start = i * source ~/ rate - radius + 1;
      final remainder = (i * source) % rate;
      final weights = kernels[remainder] ??= kernel(remainder);
      final end = math.min(weights.length, input.length - start);
      double value = 0, scale = 0;
      for (var k = math.max(0, -start); k < end; k++) {
        value += input[start + k] * weights[k];
        scale += weights[k];
      }
      out[i] = (value / scale).clamp(-1.0, 1.0);
    }
    return out;
  }

  /// Match the original 2 ms raised-cosine attack and 20 ms release,
  /// including their overlap for very short selections.
  static Float32List sine(BankSound sound) {
    final frames = (rate * sound.seconds!).round();
    final attack = math.min(frames, rate ~/ 500);
    final release = math.min(frames, rate ~/ 50);
    final omega = 2 * math.pi * sound.frequency! / rate;
    final samples = Float32List(frames + 1);
    for (var i = 1; i < frames; i++) {
      var level = sound.volume;
      if (i < attack) level *= .5 - .5 * math.cos(math.pi * i / attack);
      if (frames - i < release) {
        level *= .5 - .5 * math.cos(math.pi * (frames - i) / release);
      }
      samples[i] = level * math.sin(omega * i);
    }
    return samples;
  }

  static Float32List atVolume(Float32List samples, double volume) {
    if (volume == 1) return samples;
    final scaled = Float32List(samples.length);
    for (var i = 0; i < samples.length; i++) {
      scaled[i] = samples[i] * volume;
    }
    return scaled;
  }
}
