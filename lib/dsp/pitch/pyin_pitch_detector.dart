import 'dart:math' as math;
import 'dart:typed_data';

import '../../domain/models/dsp_enums.dart';
import '../fft/fft.dart';
import '../filters/acoustic_weighting.dart';
import 'pitch_detector_interface.dart';
import 'polynomial_fit.dart';

/// Candidate observation produced by pYIN's probabilistic Beta threshold model.
class PyinCandidate {
  const PyinCandidate({
    required this.frequency,
    required this.periodSamples,
    required this.cmndfValue,
    required this.probability,
  });

  final double frequency;
  final double periodSamples;
  final double cmndfValue;
  final double probability;
}

/// Probabilistic YIN (pYIN) pitch detector with Beta prior threshold distribution
/// and Hidden Markov Model (HMM) Viterbi continuity tracking.
///
/// References:
/// Matthias Mauch & Simon Dixon, "pYIN: A Fundamental Frequency Estimator Using
/// Probabilistic Threshold Distributions", ICASSP 2014.
class PyinPitchDetector implements PitchDetector {
  PyinPitchDetector({
    this.silenceThresholdRms = 1e-4,
    this.betaAlpha = 2.0,
    this.betaBeta = 18.0,
    this.numThresholds = 40,
    this.voicedThreshold = 0.05,
    this.maxPitchJumpSemitones = 3.0,
    this.binsPerSemitone = 5,
    this.minMidi = 12,
    this.maxMidi = 120,
  }) : numVoicedBins = (maxMidi - minMidi) * binsPerSemitone {
    _initBetaPriors();
    _initHmmState();
  }

  /// Minimum RMS level required to treat a frame as non-silent.
  final double silenceThresholdRms;

  /// Alpha shape parameter for the Beta(alpha, beta) YIN threshold prior.
  final double betaAlpha;

  /// Beta shape parameter for the Beta(alpha, beta) YIN threshold prior.
  final double betaBeta;

  /// Number of discrete YIN thresholds sampled across `(0, 1)`.
  final int numThresholds;

  /// Minimum total voiced probability to accept a pitched frame.
  final double voicedThreshold;

  /// Local transition bandwidth (in semitones) favored by the HMM pitch continuity prior.
  final double maxPitchJumpSemitones;

  /// Pitch grid density in HMM bins per semitone (default 5 -> 20 cents per bin).
  final int binsPerSemitone;

  /// Lowest MIDI note represented in the HMM pitch grid (MIDI 12 ≈ 16.35 Hz).
  final int minMidi;

  /// Highest MIDI note represented in the HMM pitch grid (MIDI 120 ≈ 8372 Hz).
  final int maxMidi;

  /// Total voiced pitch states in the HMM grid.
  final int numVoicedBins;

  late final Float64List _thresholds;
  late final Float64List _thresholdWeights;

  late final Float64List _logVoicedProbs;
  late final Float64List _nextLogVoicedProbs;
  late final Float64List _emissionProbs;
  late final Float64List _binFrequencies;
  double _logUnvoicedProb = math.log(0.5);
  bool _hasActiveTrack = false;
  int _consecutiveUnvoiced = 0;

  FFT? _fftForward;
  FFT? _fftWeight;
  Float32List? _bufA;
  Float32List? _bufB;
  Float32List? _specA;
  Float32List? _specB;
  Float32List? _xCorr;
  Float32List? _weightedBuf;
  Float32List? _diffBuf;
  Float32List? _cmndfBuf;

  void _initBetaPriors() {
    _thresholds = Float64List(numThresholds);
    _thresholdWeights = Float64List(numThresholds);
    var sum = 0.0;
    for (var i = 0; i < numThresholds; i++) {
      final s = (i + 0.5) / numThresholds;
      _thresholds[i] = s;
      // Beta(alpha, beta) density proportional to s^(alpha-1) * (1-s)^(beta-1)
      final density =
          math.pow(s, betaAlpha - 1.0).toDouble() *
          math.pow(1.0 - s, betaBeta - 1.0).toDouble();
      _thresholdWeights[i] = density;
      sum += density;
    }
    if (sum > 0) {
      for (var i = 0; i < numThresholds; i++) {
        _thresholdWeights[i] /= sum;
      }
    }
  }

  void _initHmmState() {
    _logVoicedProbs = Float64List(numVoicedBins);
    _nextLogVoicedProbs = Float64List(numVoicedBins);
    _emissionProbs = Float64List(numVoicedBins);
    _binFrequencies = Float64List(numVoicedBins);
    reset();
  }

  @override
  void reset() {
    final uniformLog = -math.log(numVoicedBins);
    for (var i = 0; i < numVoicedBins; i++) {
      _logVoicedProbs[i] = uniformLog;
      _nextLogVoicedProbs[i] = uniformLog;
      _emissionProbs[i] = 0.0;
      _binFrequencies[i] = 0.0;
    }
    _logUnvoicedProb = math.log(0.5);
    _hasActiveTrack = false;
    _consecutiveUnvoiced = 0;
  }

  static int _nextPowerOfTwo(int n) {
    var p = 1;
    while (p < n) {
      p <<= 1;
    }
    return p;
  }

  void _ensureBuffers(int n) {
    final fftLen = _nextPowerOfTwo(2 * n);
    if (_fftForward == null || _fftForward!.size != fftLen) {
      _fftForward = FFT(fftLen);
      _bufA = Float32List(fftLen);
      _bufB = Float32List(fftLen);
      _specA = Float32List(fftLen + 2);
      _specB = Float32List(fftLen + 2);
      _xCorr = Float32List(fftLen);
    }
    final weightLen = _nextPowerOfTwo(n);
    if (_fftWeight == null || _fftWeight!.size != weightLen) {
      _fftWeight = FFT(weightLen);
      _weightedBuf = Float32List(weightLen);
    }
    final w = n ~/ 2;
    if (_diffBuf == null || _diffBuf!.length != w) {
      _diffBuf = Float32List(w);
      _cmndfBuf = Float32List(w);
    }
  }

  Float32List _applyWeightingIfNeeded(
    Float32List samples,
    int sampleRate,
    AcousticWeighting? weighting,
  ) {
    if (weighting == null || weighting.mode == AcousticWeightingMode.none) {
      return samples;
    }
    final n = samples.length;
    final fft = _fftWeight!;
    final weightLen = fft.size;
    final work = _weightedBuf!;
    for (var i = 0; i < n; i++) {
      work[i] = samples[i];
    }
    for (var i = n; i < weightLen; i++) {
      work[i] = 0.0;
    }

    // Reuse _specA when weightLen <= fftLen (always true since fftLen >= 2*n >= weightLen).
    final spec = _specA!;
    fft.fftReal(work, spec);
    final numBins = FFT.numFrequenciesReal(weightLen);
    final df = sampleRate / weightLen;
    for (var k = 0; k < numBins; k++) {
      final gain = weighting.applyToAmplitude(1.0, k * df);
      spec[2 * k] *= gain;
      spec[2 * k + 1] *= gain;
    }
    fft.ifftReal(spec, work);
    final invScale = 2.0 / weightLen;
    for (var i = 0; i < n; i++) {
      work[i] *= invScale;
    }
    return Float32List.sublistView(work, 0, n);
  }

  /// Computes YIN's exact un-windowed squared-difference function
  /// $d(\tau) = \sum_{j=0}^{W-1} (x[j] - x[j+\tau])^2$ for $\tau \in [0, W-1]$
  /// where $W = \lfloor N / 2 \rfloor$.
  void computeDifferenceFunction(Float32List samples, Float32List diffOut) {
    final n = samples.length;
    final w = diffOut.length;
    if (w <= 0 || n < 2 * w) return;

    _ensureBuffers(n);
    final fft = _fftForward!;
    final m = fft.size;
    final a = _bufA!;
    final b = _bufB!;
    final specA = _specA!;
    final specB = _specB!;
    final xCorr = _xCorr!;

    var e0 = 0.0;
    for (var i = 0; i < w; i++) {
      final v = samples[i];
      a[i] = v;
      b[i] = v;
      e0 += v * v;
    }
    for (var i = w; i < n; i++) {
      a[i] = 0.0;
      b[i] = samples[i];
    }
    for (var i = n; i < m; i++) {
      a[i] = 0.0;
      b[i] = 0.0;
    }

    fft.fftReal(a, specA);
    fft.fftReal(b, specB);

    // Cross-correlation r(tau) = sum_j a[j] * b[j+tau] = IFFT(conj(A) * B).
    final numBins = FFT.numFrequenciesReal(m);
    for (var k = 0; k < numBins; k++) {
      final iRe = 2 * k;
      final iIm = iRe + 1;
      final aRe = specA[iRe];
      final aIm = specA[iIm];
      final bRe = specB[iRe];
      final bIm = specB[iIm];
      specA[iRe] = aRe * bRe + aIm * bIm;
      specA[iIm] = aRe * bIm - aIm * bRe;
    }
    fft.ifftReal(specA, xCorr);

    final invScale = 2.0 / m;
    var eTau = e0;
    diffOut[0] = 0.0;
    for (var tau = 1; tau < w; tau++) {
      final oldVal = samples[tau - 1];
      final newVal = samples[tau + w - 1];
      eTau += newVal * newVal - oldVal * oldVal;
      if (eTau < 0.0) eTau = 0.0;
      final cross = xCorr[tau] * invScale;
      final d = e0 + eTau - 2.0 * cross;
      diffOut[tau] = d > 0.0 ? d : 0.0;
    }
  }

  /// Computes YIN Cumulative Mean Normalized Difference Function (CMNDF) in-place or out.
  static void computeCmndf(Float32List diff, Float32List cmndfOut) {
    final len = math.min(diff.length, cmndfOut.length);
    if (len == 0) return;
    cmndfOut[0] = 1.0;
    var runningSum = 0.0;
    for (var tau = 1; tau < len; tau++) {
      runningSum += diff[tau];
      if (runningSum <= 1e-12) {
        cmndfOut[tau] = 1.0;
      } else {
        cmndfOut[tau] = diff[tau] * tau / runningSum;
      }
    }
  }

  /// Extracts probabilistic frequency candidates across Beta-distributed YIN thresholds.
  List<PyinCandidate> extractCandidates(
    Float32List cmndf, {
    required int sampleRate,
    required double frequencyMin,
    required double frequencyMax,
  }) {
    final w = cmndf.length;
    if (w < 6 || sampleRate <= 0) return const [];

    final tauMin = math.max(
      2,
      (sampleRate / math.max(frequencyMax, 1.0)).floor(),
    );
    final tauMax = math.min(
      w - 2,
      (sampleRate / math.max(frequencyMin, 1.0)).ceil(),
    );
    if (tauMax <= tauMin) return const [];

    final rawMinima = <(double lag, double val)>[];
    for (var tau = tauMin; tau <= tauMax; tau++) {
      final v = cmndf[tau];
      if (v < cmndf[tau - 1] && v <= cmndf[tau + 1]) {
        final fit = getPeakOfPolynomialFit(
          cmndf[tau - 1],
          v,
          cmndf[tau + 1],
          tau.toDouble(),
          1.0,
        );
        final refinedLag = fit.timeOrIndex.clamp(
          (tau - 0.5).toDouble(),
          (tau + 0.5).toDouble(),
        );
        final refinedVal = math.max(0.0, math.min(v, fit.value));
        rawMinima.add((refinedLag, refinedVal));
      }
    }

    if (rawMinima.isEmpty) return const [];

    final probs = Float64List(rawMinima.length);
    // Assign 99% of each Beta threshold's mass to the FIRST local minimum below threshold
    // (eliminating octave-up bias) and 1% mass across deeper sub-threshold dips.
    const priorFirstBias = 0.99;
    for (var k = 0; k < numThresholds; k++) {
      final thresh = _thresholds[k];
      final weight = _thresholdWeights[k];
      var firstIdx = -1;
      var subCount = 0;
      for (var i = 0; i < rawMinima.length; i++) {
        if (rawMinima[i].$2 < thresh) {
          if (firstIdx == -1) firstIdx = i;
          subCount++;
        }
      }
      if (firstIdx == -1) continue;
      if (subCount == 1) {
        probs[firstIdx] += weight;
      } else {
        probs[firstIdx] += weight * priorFirstBias;
        final remainder = weight * (1.0 - priorFirstBias) / (subCount - 1);
        for (var i = 0; i < rawMinima.length; i++) {
          if (i != firstIdx && rawMinima[i].$2 < thresh) {
            probs[i] += remainder;
          }
        }
      }
    }

    final candidates = <PyinCandidate>[];
    for (var i = 0; i < rawMinima.length; i++) {
      final lag = rawMinima[i].$1;
      final val = rawMinima[i].$2;
      final p = probs[i];
      if (lag <= 0 || p <= 1e-6) continue;
      final freq = sampleRate / lag;
      if (freq < frequencyMin || freq > frequencyMax) continue;
      candidates.add(
        PyinCandidate(
          frequency: freq,
          periodSamples: lag,
          cmndfValue: val,
          probability: p,
        ),
      );
    }

    // Fallback when signal is weakly periodic near global min (e.g. heavy vibrato).
    if (candidates.isEmpty) {
      var bestIdx = 0;
      for (var i = 1; i < rawMinima.length; i++) {
        if (rawMinima[i].$2 < rawMinima[bestIdx].$2) bestIdx = i;
      }
      final bestVal = rawMinima[bestIdx].$2;
      if (bestVal < 0.5) {
        final lag = rawMinima[bestIdx].$1;
        final freq = sampleRate / lag;
        if (freq >= frequencyMin && freq <= frequencyMax) {
          candidates.add(
            PyinCandidate(
              frequency: freq,
              periodSamples: lag,
              cmndfValue: bestVal,
              probability: (1.0 - bestVal).clamp(0.05, 0.5),
            ),
          );
        }
      }
    }

    return candidates;
  }

  int _frequencyToBin(double frequency) {
    final midi = 69.0 + 12.0 * (math.log(frequency / 440.0) / math.ln2);
    final bin = ((midi - minMidi) * binsPerSemitone).round();
    return bin.clamp(0, numVoicedBins - 1);
  }

  @override
  PitchDetectionResult detectPitch({
    required Float32List samples,
    required int sampleRate,
    double frequencyMin = 16.0,
    double frequencyMax = 20000.0,
    AcousticWeighting? weighting,
  }) {
    final n = samples.length;
    if (n < 16 || sampleRate <= 0) return PitchDetectionResult.silence;

    var sumSq = 0.0;
    for (var i = 0; i < n; i++) {
      final s = samples[i];
      if (!s.isFinite) return PitchDetectionResult.silence;
      sumSq += s * s;
    }
    final rms = math.sqrt(sumSq / n);
    if (rms < silenceThresholdRms) {
      _advanceUnvoiced();
      return PitchDetectionResult.silence;
    }

    _ensureBuffers(n);
    final prepared = _applyWeightingIfNeeded(samples, sampleRate, weighting);
    final diff = _diffBuf!;
    final cmndf = _cmndfBuf!;
    computeDifferenceFunction(prepared, diff);
    computeCmndf(diff, cmndf);

    final candidates = extractCandidates(
      cmndf,
      sampleRate: sampleRate,
      frequencyMin: frequencyMin,
      frequencyMax: frequencyMax,
    );

    if (candidates.isEmpty) {
      _advanceUnvoiced();
      return PitchDetectionResult.silence;
    }

    var totalVoicedProb = 0.0;
    _emissionProbs.fillRange(0, numVoicedBins, 0.0);
    final bestCandByBin = List<PyinCandidate?>.filled(numVoicedBins, null);

    for (final c in candidates) {
      totalVoicedProb += c.probability;
      final bin = _frequencyToBin(c.frequency);
      _emissionProbs[bin] += c.probability;
      final existing = bestCandByBin[bin];
      if (existing == null || c.probability > existing.probability) {
        bestCandByBin[bin] = c;
      }
      _binFrequencies[bin] = c.frequency;
    }
    totalVoicedProb = totalVoicedProb.clamp(0.0, 1.0);

    if (totalVoicedProb < voicedThreshold) {
      _advanceUnvoiced();
      return PitchDetectionResult.silence;
    }

    final winner = _viterbiStep(
      totalVoicedProb: totalVoicedProb,
      bestCandByBin: bestCandByBin,
    );
    if (winner == null) {
      return PitchDetectionResult.silence;
    }

    final confidence = ((1.0 - winner.cmndfValue) * 0.7 + totalVoicedProb * 0.3)
        .clamp(0.0, 1.0);
    final noiseRatio = winner.cmndfValue.clamp(0.0, 1.0);

    return PitchDetectionResult(
      frequency: winner.frequency,
      confidence: confidence,
      periodSamples: winner.periodSamples,
      isSilence: false,
      noiseRatio: noiseRatio,
      harmonicEnergy: rms * rms,
    );
  }

  void _advanceUnvoiced() {
    _consecutiveUnvoiced++;
    if (_consecutiveUnvoiced >= 3) {
      reset();
    } else {
      _logUnvoicedProb = math.log(0.9);
    }
  }

  PyinCandidate? _viterbiStep({
    required double totalVoicedProb,
    required List<PyinCandidate?> bestCandByBin,
  }) {
    _consecutiveUnvoiced = 0;

    if (!_hasActiveTrack) {
      // Frame 0: uniform prior so valid initial onset resolves immediately.
      _hasActiveTrack = true;
      var bestBin = -1;
      var bestEmission = -1.0;
      for (var i = 0; i < numVoicedBins; i++) {
        final em = _emissionProbs[i];
        if (em > 0) {
          _logVoicedProbs[i] = math.log(em);
          if (em > bestEmission && bestCandByBin[i] != null) {
            bestEmission = em;
            bestBin = i;
          }
        } else {
          _logVoicedProbs[i] = -30.0;
        }
      }
      _logUnvoicedProb = math.log(math.max(1e-6, 1.0 - totalVoicedProb));
      if (bestBin < 0) return null;
      return bestCandByBin[bestBin];
    }

    final jumpRadiusBins = (maxPitchJumpSemitones * binsPerSemitone).round();
    final jumpSigmaBins = math.max(1.0, binsPerSemitone * 0.75);

    // Best global previous log-prob allows clean instrument string transitions (e.g. E2 -> G3)
    // while keeping a strong local Gaussian continuity advantage against octave errors.
    var globalMaxPrevLog = -1e9;
    for (var i = 0; i < numVoicedBins; i++) {
      if (_logVoicedProbs[i] > globalMaxPrevLog) {
        globalMaxPrevLog = _logVoicedProbs[i];
      }
    }
    const largeJumpPenaltyLog = -9.0; // e^-9 ≈ 1.2e-4
    const unvoicedToVoicedPenaltyLog = -6.0;

    var maxNextLog = -1e9;
    var bestBin = -1;

    for (var curr = 0; curr < numVoicedBins; curr++) {
      final em = _emissionProbs[curr];
      if (em <= 0) {
        _nextLogVoicedProbs[curr] = -35.0;
        continue;
      }

      var bestPrevTransition = math.max(
        globalMaxPrevLog + largeJumpPenaltyLog,
        _logUnvoicedProb + unvoicedToVoicedPenaltyLog,
      );

      final pStart = math.max(0, curr - jumpRadiusBins);
      final pEnd = math.min(numVoicedBins - 1, curr + jumpRadiusBins);
      for (var prev = pStart; prev <= pEnd; prev++) {
        final d = (curr - prev).toDouble();
        // Smooth continuity log-transition (Gaussian kernel around 0 lag change).
        final transLog = -0.5 * (d * d) / (jumpSigmaBins * jumpSigmaBins);
        final candidateLog = _logVoicedProbs[prev] + transLog;
        if (candidateLog > bestPrevTransition) {
          bestPrevTransition = candidateLog;
        }
      }

      final postLog = bestPrevTransition + math.log(em);
      _nextLogVoicedProbs[curr] = postLog;
      if (postLog > maxNextLog && bestCandByBin[curr] != null) {
        maxNextLog = postLog;
        bestBin = curr;
      }
    }

    // Check unvoiced state competition (only silence strongly noisy frames).
    final unvoicedEmissionLog = math.log(math.max(1e-6, 1.0 - totalVoicedProb));
    final stayUnvoiced = _logUnvoicedProb + math.log(0.8);
    final voicedToUnvoiced = globalMaxPrevLog + math.log(0.05);
    final nextUnvoicedLog =
        math.max(stayUnvoiced, voicedToUnvoiced) + unvoicedEmissionLog;

    // Normalize log-probabilities to keep numerically stable over indefinite streams.
    final normAnchor = math.max(maxNextLog, nextUnvoicedLog);
    for (var i = 0; i < numVoicedBins; i++) {
      _logVoicedProbs[i] = (_nextLogVoicedProbs[i] - normAnchor).clamp(
        -35.0,
        0.0,
      );
    }
    _logUnvoicedProb = (nextUnvoicedLog - normAnchor).clamp(-35.0, 0.0);

    if (bestBin < 0 || bestCandByBin[bestBin] == null) {
      return null;
    }
    if (nextUnvoicedLog > maxNextLog + 2.5 && totalVoicedProb < 0.35) {
      return null;
    }
    return bestCandByBin[bestBin];
  }
}
