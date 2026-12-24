// Timing and strength follow Metronome's VibratingNote (GPL-3.0).
import 'dart:math' as math;

import 'rhythm.dart';
import 'sound_bank.dart';

const framesPerMs = Tempo.sampleRate ~/ 1000;

/// Global calibration stays out of scene snapshots and exported archives.
class FeedbackSettings {
  const FeedbackSettings({
    this.visualMs = 0,
    this.vibrate = false,
    this.strength = 50,
    this.vibrationMs = 0,
  });

  final int visualMs, strength, vibrationMs;
  final bool vibrate;

  FeedbackSettings change({
    int? visualMs,
    bool? vibrate,
    int? strength,
    int? vibrationMs,
  }) => FeedbackSettings(
    visualMs: (visualMs ?? this.visualMs).clamp(-200, 200),
    vibrate: vibrate ?? this.vibrate,
    strength: (strength ?? this.strength).clamp(0, 100),
    vibrationMs: (vibrationMs ?? this.vibrationMs).clamp(-200, 200),
  );

  factory FeedbackSettings.fromJson(Object? raw) {
    const defaults = FeedbackSettings();
    if (raw is! Map) return defaults;
    int? read(String key) => raw[key] is int ? raw[key] as int : null;
    return defaults.change(
      visualMs: read('visual'),
      vibrate: raw['enabled'] == true,
      strength: read('strength'),
      vibrationMs: read('delay'),
    );
  }

  Map<String, Object> toJson() => {
    'visual': visualMs,
    'enabled': vibrate,
    'strength': strength,
    'delay': vibrationMs,
  };

  // Only render ahead for negative offsets. At zero, interactive edits keep
  // the original one-block latency. Frame zero cannot precede the start.
  int get lookAhead =>
      -math.min(0, math.min(visualMs, vibrate ? vibrationMs : 0)) * framesPerMs;
  int visualFrame(int head) => head - visualMs * framesPerMs;
  int get tail =>
      math.max(0, math.max(visualMs, vibrate ? vibrationMs : 0)) * framesPerMs;
}

typedef Pulse = ({int frame, int durationMs, int amplitude});

class FeedbackPlan {
  FeedbackPlan(this.settings, SoundBank bank, {BankSound? preview})
    : durations = [
        for (final drum in Drum.values) (preview ?? bank[drum]).vibrationMs,
      ];

  final FeedbackSettings settings;
  final List<int> durations;

  /// Merge simultaneous rows before dispatch. Audio gain and vibration
  /// strength are independent. An immediate audition has no following note.
  Pulse? pulse(
    int onset,
    int interval,
    List<RhythmNote> notes, {
    bool once = false,
  }) {
    if (!settings.vibrate) return null;
    var duration = 0;
    var volume = 0.0;
    for (final note in notes) {
      final ms = durations[note.sound.index];
      if (ms == 0 || note.volume <= 0) continue;
      duration = math.max(duration, ms);
      volume += note.volume;
    }
    final amplitude = (volume * 255).toInt().clamp(0, 255);
    final scale = math.pow(3, (settings.strength - 50) / 50);
    final limit = once ? 2000 : interval ~/ (2 * framesPerMs);
    final ms = math.min(limit, (duration * scale).toInt());
    if (ms <= 0 || amplitude == 0) return null;
    return (
      frame: once
          ? onset
          : math.max(0, onset + settings.vibrationMs * framesPerMs),
      durationMs: ms,
      amplitude: amplitude,
    );
  }
}
