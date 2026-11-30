import 'dart:math' as math;
import 'dart:typed_data';

import '../fft/frequency_spectrum.dart';
import 'accurate_spectrum_peak.dart';
import 'polynomial_fit.dart';

/// Metadata for a single spectral peak matched as an integer harmonic of $f_0$.
///
/// 1:1 parity with Kotlin `de.moekadu.tuner.notedetection.Harmonic`.
class Harmonic implements Comparable<Harmonic> {
  Harmonic({
    required this.harmonicNumber,
    required this.frequency,
    required this.spectrumIndex,
    required this.spectrumAmplitudeSquared,
  });

  int harmonicNumber;
  double frequency;
  int spectrumIndex;
  double spectrumAmplitudeSquared;

  @override
  int compareTo(Harmonic other) => harmonicNumber - other.harmonicNumber;
}

/// Least-squares quadratic harmonic predictor:
/// $f(h) = f_1 \cdot h \cdot (1 + \beta \cdot h) = f_1 h + \alpha h^2$.
///
/// 1:1 parity with Kotlin `de.moekadu.tuner.notedetection.HarmonicPredictor`.
class HarmonicPredictor {
  double _sumFh = 0.0;
  double _sumFh2 = 0.0;
  double _sumH2 = 0.0;
  double _sumH3 = 0.0;
  double _sumH4 = 0.0;
  double _alpha = 0.0;
  double _beta = 0.0;
  double _f1 = 0.0;

  void clear() {
    _sumFh = 0.0;
    _sumFh2 = 0.0;
    _sumH2 = 0.0;
    _sumH3 = 0.0;
    _sumH4 = 0.0;
    _alpha = 0.0;
    _beta = 0.0;
    _f1 = 0.0;
  }

  void add(int harmonicNumber, double frequency) {
    if (harmonicNumber <= 0) return;
    final h = harmonicNumber.toDouble();
    final hSqr = h * h;
    final hCub = h * hSqr;
    final hQuad = hSqr * hSqr;

    _sumFh += frequency * h;
    _sumFh2 += frequency * hSqr;
    _sumH2 += hSqr;
    _sumH3 += hCub;
    _sumH4 += hQuad;

    final denom = _sumH4 * _sumH2 - _sumH3 * _sumH3;
    if (_f1 == 0.0 || denom.abs() < 1e-12) {
      _f1 = frequency / h;
      _alpha = 0.0;
      _beta = 0.0;
    } else {
      _alpha = (_sumFh2 * _sumH2 - _sumFh * _sumH3) / denom;
      _f1 = (_sumFh - _alpha * _sumH3) / _sumH2;
      _beta = _f1.abs() > 1e-12 ? (_alpha / _f1) : 0.0;
    }
  }

  double predict(int harmonicNumber) =>
      _f1 * harmonicNumber * (1.0 + _beta * harmonicNumber);
}

/// Mutable container storing matched harmonics for a detected fundamental.
///
/// 1:1 parity with Kotlin `de.moekadu.tuner.notedetection.Harmonics`.
class Harmonics {
  Harmonics([this.maxCapacity = 32]);

  final int maxCapacity;
  final List<Harmonic> _items = [];
  bool _isSorted = true;

  int get size => _items.length;
  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;

  Harmonic operator [](int index) => _items[index];

  List<Harmonic> get items => List.unmodifiable(_items);

  /// Frequencies (Hz) sorted in ascending harmonic order.
  List<double> toSortedFrequencies() {
    sort();
    return _items.map((h) => h.frequency).toList(growable: false);
  }

  void addHarmonic({
    required int harmonicNumber,
    required double frequency,
    required int spectrumIndex,
    required double spectrumAmplitudeSquared,
  }) {
    if (_items.length >= maxCapacity) return;
    if (_items.isNotEmpty && _isSorted) {
      _isSorted = harmonicNumber >= _items.last.harmonicNumber;
    }
    _items.add(
      Harmonic(
        harmonicNumber: harmonicNumber,
        frequency: frequency,
        spectrumIndex: spectrumIndex,
        spectrumAmplitudeSquared: spectrumAmplitudeSquared,
      ),
    );
  }

  void sort() {
    if (!_isSorted) {
      _items.sort();
      _isSorted = true;
    }
  }

  void clear() {
    _items.clear();
    _isSorted = true;
  }
}

/// Finds the strict local maximum index with highest value in `[indexBegin, indexEnd)`.
int findGlobalMaximumIndex(int indexBegin, int indexEnd, Float32List values) {
  var globalMaxIndex = -1;
  var globalMaxValue = double.negativeInfinity;
  final start = math.max(indexBegin, 1);
  final end = math.min(indexEnd, values.length - 1);
  for (var i = start; i < end; i++) {
    final v = values[i];
    if (v > globalMaxValue && v >= values[i - 1] && v >= values[i + 1]) {
      globalMaxIndex = i;
      globalMaxValue = v;
    }
  }
  return globalMaxIndex;
}

/// Finds a local spectral peak near [center] exceeding both [threshold] and
/// [minimumFactorOverMean] times the local surrounding mean.
int findLocalMaximumIndex({
  required Float32List values,
  required double center,
  required double searchRadius,
  required double minimumFactorOverMean,
  required int meanRadius,
  double threshold = 0.0,
}) {
  final beginIndex = math.max((center - searchRadius).ceil(), 1);
  final endIndex = math.min(
    (center + searchRadius).floor() + 1,
    values.length - 1,
  );
  if (endIndex <= beginIndex) return -1;

  var maxVal = values[beginIndex];
  var maxIdx = beginIndex;
  for (var i = beginIndex; i < endIndex; i++) {
    if (values[i] > maxVal) {
      maxVal = values[i];
      maxIdx = i;
    }
  }
  if (values[maxIdx - 1] >= maxVal || values[maxIdx + 1] >= maxVal) {
    return -1;
  }

  final meanBegin = math.max(maxIdx - meanRadius, 0);
  final meanEnd = math.min(maxIdx + meanRadius + 1, values.length);
  if (meanEnd <= meanBegin) return -1;

  var average = 0.0;
  final span = meanEnd - meanBegin;
  if (span > 1) {
    for (var i = meanBegin; i < meanEnd; i++) {
      average += values[i];
    }
    average = (average - maxVal) / (span - 1);
  }

  if (maxVal < math.max(average * minimumFactorOverMean, threshold)) {
    return -1;
  }
  return maxIdx;
}

double _accurateFreqAt(
  int index,
  FrequencySpectrum spectrum,
  AccurateSpectrumPeakFrequency? accuratePeak,
) {
  if (accuratePeak != null) {
    return accuratePeak.getFrequency(index);
  }
  final power = spectrum.amplitudeSpectrumSquared;
  if (index <= 0 || index >= power.length - 1) {
    return index * spectrum.df;
  }
  final p0 = power[index - 1];
  final p1 = power[index];
  final p2 = power[index + 1];
  // Log-power (Gaussian) parabolic fit eliminates linear-power scallop bias on Hann peaks.
  final fit = (p0 > 0 && p1 > 0 && p2 > 0)
      ? getPeakOfPolynomialFit(
          math.log(p0),
          math.log(p1),
          math.log(p2),
          index.toDouble(),
          1.0,
        )
      : getPeakOfPolynomialFit(p0, p1, p2, index.toDouble(), 1.0);
  return fit.timeOrIndex * spectrum.df;
}

/// Finds an initial seed spectral peak near a multiple of [frequencyBase].
Harmonic? findSuitableSpectrumPeak({
  required double frequencyBase,
  required double frequencyMax,
  required FrequencySpectrum spectrum,
  required int globalMaximumIndex,
  AccurateSpectrumPeakFrequency? accuratePeak,
  double relativePeakThreshold = 5e-3,
}) {
  if (frequencyBase <= 0 || spectrum.df <= 0 || globalMaximumIndex <= 0) {
    return null;
  }

  const harmonicTolerance = 0.1;
  const maxHarmonicTolerance = 0.2;
  const minimumFactorOverMean = 3.0;

  final ampSpecSqr = spectrum.amplitudeSpectrumSquared;
  final meanRadiusMax = math.max(
    1,
    (frequencyBase / (2.0 * spectrum.df)).round(),
  );
  final meanRadius = math.min(meanRadiusMax, 5);

  final freqGlobalMax = _accurateFreqAt(
    globalMaximumIndex,
    spectrum,
    accuratePeak,
  );
  final harmonicOfGlobalMax = (freqGlobalMax / frequencyBase).round();
  final harmonicErrorMaxHarmonic =
      (harmonicOfGlobalMax - freqGlobalMax / frequencyBase).abs();

  if (harmonicErrorMaxHarmonic < harmonicTolerance && harmonicOfGlobalMax > 0) {
    return Harmonic(
      harmonicNumber: harmonicOfGlobalMax,
      frequency: freqGlobalMax,
      spectrumIndex: globalMaximumIndex,
      spectrumAmplitudeSquared: ampSpecSqr[globalMaximumIndex],
    );
  }

  final searchRadius = maxHarmonicTolerance * frequencyBase / spectrum.df + 1.0;
  final threshold = ampSpecSqr[globalMaximumIndex] * relativePeakThreshold;
  final maxHarmonic = math.max(
    2,
    (globalMaximumIndex * spectrum.df * 1.2 / frequencyBase).ceil(),
  );

  var smallestError = 1.0;
  Harmonic? smallestErrorHarmonic;

  for (var hNum = 1; hNum < maxHarmonic; hNum++) {
    final freq = frequencyBase * hNum;
    if (freq > frequencyMax) break;

    final maxIdx = findLocalMaximumIndex(
      values: ampSpecSqr,
      center: freq / spectrum.df,
      searchRadius: searchRadius,
      minimumFactorOverMean: minimumFactorOverMean,
      meanRadius: meanRadius,
      threshold: threshold,
    );
    if (maxIdx > 0) {
      final actualFreq = _accurateFreqAt(maxIdx, spectrum, accuratePeak);
      final err = (freq - actualFreq).abs() / frequencyBase;
      final candidate = Harmonic(
        harmonicNumber: hNum,
        frequency: actualFreq,
        spectrumIndex: maxIdx,
        spectrumAmplitudeSquared: ampSpecSqr[maxIdx],
      );
      if (err < harmonicTolerance) {
        return candidate;
      }
      if (err < smallestError) {
        smallestError = err;
        smallestErrorHarmonic = candidate;
      }
    }
  }

  if (harmonicOfGlobalMax > 0) {
    return Harmonic(
      harmonicNumber: harmonicOfGlobalMax,
      frequency: freqGlobalMax,
      spectrumIndex: globalMaximumIndex,
      spectrumAmplitudeSquared: ampSpecSqr[globalMaximumIndex],
    );
  }
  return smallestErrorHarmonic;
}

/// Extracts overtone peaks from [spectrum] around candidate [baseFrequency]
/// using quadratic [HarmonicPredictor] tracking (handling inharmonic stiff strings).
///
/// 1:1 parity with Kotlin `findHarmonics` / `findHarmonicsFromSpectrum2`.
void findHarmonics({
  required Harmonics outHarmonics,
  required double baseFrequency,
  required double frequencyMin,
  required double frequencyMax,
  required FrequencySpectrum spectrum,
  AccurateSpectrumPeakFrequency? accuratePeak,
  double harmonicTolerance = 0.1,
  double minimumFactorOverLocalMean = 5.0,
  int maxNumFail = 2,
  double relativePeakThreshold = 5e-3,
}) {
  outHarmonics.clear();
  if (baseFrequency <= 0 || spectrum.df <= 0 || spectrum.size < 4) return;

  final ampSpecSqr = spectrum.amplitudeSpectrumSquared;
  final df = spectrum.df;
  final indexBegin = math.max(
    (frequencyMin / df).ceil(),
    (0.5 * baseFrequency / df).ceil(),
  );
  final indexEnd = math.min(ampSpecSqr.length, (frequencyMax / df).floor() + 1);
  final globalMaxIdx = findGlobalMaximumIndex(indexBegin, indexEnd, ampSpecSqr);
  if (globalMaxIdx <= 0) return;

  final initial = findSuitableSpectrumPeak(
    frequencyBase: baseFrequency,
    frequencyMax: frequencyMax,
    spectrum: spectrum,
    globalMaximumIndex: globalMaxIdx,
    accuratePeak: accuratePeak,
    relativePeakThreshold: relativePeakThreshold,
  );
  if (initial == null || initial.harmonicNumber <= 0) return;

  outHarmonics.addHarmonic(
    harmonicNumber: initial.harmonicNumber,
    frequency: initial.frequency,
    spectrumIndex: initial.spectrumIndex,
    spectrumAmplitudeSquared: initial.spectrumAmplitudeSquared,
  );

  final searchRadius =
      harmonicTolerance * initial.spectrumIndex / initial.harmonicNumber + 1.0;
  final meanRadius = math.min(
    math.max(1, (baseFrequency / (2.0 * df)).round()),
    5,
  );
  final threshold = ampSpecSqr[globalMaxIdx] * relativePeakThreshold;

  final predictor = HarmonicPredictor()
    ..add(initial.harmonicNumber, initial.frequency);

  for (final increment in const [-1, 1]) {
    var prev = initial;
    var probableHarmonic = initial.harmonicNumber + increment;
    var numFail = 0;

    while (numFail < maxNumFail &&
        probableHarmonic > 0 &&
        outHarmonics.size < outHarmonics.maxCapacity) {
      final expectedFreq = predictor.predict(probableHarmonic);
      if (expectedFreq < frequencyMin || expectedFreq > frequencyMax) {
        break;
      }

      final maxIdx = findLocalMaximumIndex(
        values: ampSpecSqr,
        center: expectedFreq / df,
        searchRadius: searchRadius,
        minimumFactorOverMean: minimumFactorOverLocalMean,
        meanRadius: meanRadius,
        threshold: threshold,
      );

      if (maxIdx > 0 && maxIdx != prev.spectrumIndex) {
        final actualFreq = _accurateFreqAt(maxIdx, spectrum, accuratePeak);
        if (actualFreq < frequencyMin || actualFreq > frequencyMax) {
          break;
        }
        final lowerBound = expectedFreq - harmonicTolerance * baseFrequency;
        final upperBound = expectedFreq + harmonicTolerance * baseFrequency;
        if (actualFreq >= lowerBound && actualFreq <= upperBound) {
          outHarmonics.addHarmonic(
            harmonicNumber: probableHarmonic,
            frequency: actualFreq,
            spectrumIndex: maxIdx,
            spectrumAmplitudeSquared: ampSpecSqr[maxIdx],
          );
          predictor.add(probableHarmonic, actualFreq);
          prev = outHarmonics[outHarmonics.size - 1];
          numFail = 0;
        } else {
          numFail++;
        }
      } else {
        numFail++;
      }

      probableHarmonic += increment;
    }
  }

  outHarmonics.sort();
}
