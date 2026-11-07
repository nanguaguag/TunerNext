import 'dart:math' as math;
import 'dart:typed_data';

/// Deterministic Gaussian noise (Box–Muller), normalized to the requested RMS.
Float32List gaussianNoise(int length, {int seed = 42, double rms = 0.02}) {
  final random = math.Random(seed);
  final samples = Float32List(length);
  for (var i = 0; i < length; i += 2) {
    final radius = math.sqrt(-2 * math.log(1 - random.nextDouble()));
    final phase = 2 * math.pi * random.nextDouble();
    samples[i] = radius * math.cos(phase);
    if (i + 1 < length) samples[i + 1] = radius * math.sin(phase);
  }
  return normalizeRms(samples, rms);
}

/// Pink-noise approximation using Paul Kellet's octave-spaced IIR filter.
/// The filter is warmed up before retaining samples; no frame is repeated.
Float32List pinkNoise(int length, {int seed = 42, double rms = 0.02}) {
  const warmup = 16384;
  final white = gaussianNoise(length + warmup, seed: seed, rms: 1);
  final samples = Float32List(length);
  var b0 = 0.0;
  var b1 = 0.0;
  var b2 = 0.0;
  var b3 = 0.0;
  var b4 = 0.0;
  var b5 = 0.0;
  var b6 = 0.0;
  for (var i = 0; i < white.length; i++) {
    final w = white[i];
    b0 = 0.99886 * b0 + w * 0.0555179;
    b1 = 0.99332 * b1 + w * 0.0750759;
    b2 = 0.96900 * b2 + w * 0.1538520;
    b3 = 0.86650 * b3 + w * 0.3104856;
    b4 = 0.55000 * b4 + w * 0.5329522;
    b5 = -0.7616 * b5 - w * 0.0168980;
    if (i >= warmup) {
      samples[i - warmup] = b0 + b1 + b2 + b3 + b4 + b5 + b6 + w * 0.5362;
    }
    b6 = w * 0.115926;
  }
  return normalizeRms(samples, rms);
}

Float32List normalizeRms(Float32List samples, double rms) {
  var sum = 0.0;
  for (final sample in samples) {
    sum += sample * sample;
  }
  final scale = sum > 0 ? rms / math.sqrt(sum / samples.length) : 0.0;
  for (var i = 0; i < samples.length; i++) {
    samples[i] *= scale;
  }
  return samples;
}

/// Phase-continuous harmonic tone with sinusoidal vibrato in cents.
/// Integrates instantaneous frequency; sin(2π f(t)t) is not a vibrato model.
Float32List bowedTone({
  required int length,
  int sampleRate = 44100,
  double frequency = 1760,
  double vibratoCents = 0,
  double vibratoHz = 6,
  List<double> harmonics = const [0.2, 0.6, 0.3],
  List<double> Function(double time)? harmonicEnvelope,
  double rms = 0.1,
}) {
  final samples = Float32List(length);
  var phase = 0.0;
  for (var i = 0; i < length; i++) {
    final time = i / sampleRate;
    final cents = vibratoCents * math.sin(2 * math.pi * vibratoHz * time);
    final instantaneousFrequency = frequency * math.pow(2, cents / 1200);
    final amplitudes = harmonicEnvelope?.call(time) ?? harmonics;
    var value = 0.0;
    for (var h = 1; h <= amplitudes.length; h++) {
      if (h * instantaneousFrequency < sampleRate / 2) {
        value += amplitudes[h - 1] * math.sin(h * phase);
      }
    }
    samples[i] = value;
    phase =
        (phase + 2 * math.pi * instantaneousFrequency / sampleRate) %
        (2 * math.pi);
  }
  return normalizeRms(samples, rms);
}
