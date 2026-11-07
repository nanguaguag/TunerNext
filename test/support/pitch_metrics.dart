import 'dart:math' as math;

double centsOf(double frequency, double reference) =>
    1200 * math.log(frequency / reference) / math.ln2;

double vibratoCentsAt(double time, double amplitude, double rate) =>
    amplitude * math.sin(2 * math.pi * rate * time);

double percentile95(List<double> errors) {
  final sorted = List<double>.of(errors)..sort();
  return sorted[((sorted.length - 1) * 0.95).ceil()];
}

/// Least-squares sinusoidal response with a free DC offset, sampled at real times.
({double amplitude, double phase}) sinusoidalResponse(
  List<double> times,
  List<double> cents,
  double vibratoHz,
) {
  final sin = [for (final t in times) math.sin(2 * math.pi * vibratoHz * t)];
  final cos = [for (final t in times) math.cos(2 * math.pi * vibratoHz * t)];
  double mean(List<double> x) => x.reduce((a, b) => a + b) / x.length;
  final ms = mean(sin), mc = mean(cos), my = mean(cents);
  var ss = 0.0, cc = 0.0, sc = 0.0, sy = 0.0, cy = 0.0;
  for (var i = 0; i < times.length; i++) {
    final s = sin[i] - ms, c = cos[i] - mc, y = cents[i] - my;
    ss += s * s;
    cc += c * c;
    sc += s * c;
    sy += s * y;
    cy += c * y;
  }
  final determinant = ss * cc - sc * sc;
  final a = (sy * cc - cy * sc) / determinant;
  final b = (cy * ss - sy * sc) / determinant;
  return (amplitude: math.sqrt(a * a + b * b), phase: math.atan2(b, a));
}
