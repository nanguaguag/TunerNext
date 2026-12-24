import 'dart:async';
import 'dart:collection';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart';

import '../domain/metronome/feedback.dart';
import '../domain/metronome/sound_bank.dart';
import '../domain/metronome/random_mute.dart';
import '../domain/metronome/rhythm.dart';
import '../domain/metronome/speed_effect.dart';
import '../domain/metronome/stop_playback.dart';
import 'audio_file_loader.dart';
import 'metronome_mixer.dart';

typedef Score = ({
  Rhythm rhythm,
  Tempo tempo,
  int tempoRevision,
  int? syncMicros,
  List<RandomMute> mutes,
  List<SpeedEffect> speeds,
  List<StopPlayback> stops,
});

abstract interface class MetronomeOutput {
  void setBank(Map<Drum, Float32List> samples);

  /// Ready the output for a subsequent play without emitting a note.
  void prepare();
  Future<void> play(
    Score score,
    void Function(Playhead) onPosition, {
    bool once = false,
    Float32List? preview,
  });
  void update(Score score);
  void setVolume(double scaling);
  Future<void> stop();
}

/// One writer at a time, including when a preview is interrupted by Play.
/// A stop during asset loading or isolate startup cancels the pending start.
class MetronomePlayer implements MetronomeOutput {
  Future<Map<Drum, Float32List>>? _bank;
  Map<Drum, Float32List>? _selected;
  bool _previewing = false;
  FeedbackPlan _feedback = FeedbackPlan(
    const FeedbackSettings(),
    SoundBank.percussion,
  );

  bool _visible = true;

  void setVisible(bool visible) {
    _visible = visible;
    _commands?.send(visible);
  }

  void setFeedback(FeedbackPlan plan) {
    _feedback = plan;
    _commands?.send(plan);
  }

  @override
  void setBank(Map<Drum, Float32List> samples) {
    _selected = samples;
    _bank = null;
    if (!_previewing) _commands?.send(samples);
  }

  Future<void> _done = Future.value();
  Future<void>? _prepared;
  void Function(Playhead)? _onPosition;
  int _generation = 0;
  SendPort? _commands;
  Score? _pending;
  double _volume = 1;

  @override
  void setVolume(double scaling) {
    // Slider changes must not resend the score or reschedule any notes.
    _volume = scaling;
    _commands?.send(scaling);
  }

  static Future<Map<Drum, Float32List>> loadBank() async {
    final bank = <Drum, Float32List>{};
    for (final drum in Drum.values) {
      final source = await AudioFileLoader.loadFromAsset(drum.asset);
      if (source.sampleRate != Tempo.sampleRate) {
        throw FormatException(drum.asset);
      }
      bank[drum] = drum == Drum.rest ? Float32List(0) : source.samples;
    }
    return bank;
  }

  @override
  Future<void> stop() {
    _generation++;
    _prepared = null;
    _onPosition = null;
    _commands?.send(null);
    _commands = null;
    _pending = null;
    return _done;
  }

  @override
  void update(Score score) {
    if (_commands == null) {
      _pending = score;
    } else {
      _commands!.send(score);
    }
  }

  @override
  void prepare() {
    if (_prepared != null) return;
    final run = _launch(null, false);
    _prepared = run;
    // A failed speculative open can be retried by the actual play request.
    run.whenComplete(() {
      if (_prepared == run) _prepared = null;
    }).ignore();
  }

  @override
  Future<void> play(
    Score score,
    void Function(Playhead) onPosition, {
    bool once = false,
    Float32List? preview,
  }) {
    final prepared = _prepared;
    if (prepared != null && !once) {
      _prepared = null;
      _onPosition = onPosition;
      update(score);
      return prepared;
    }
    final run = _launch(score, once, preview);
    _onPosition = onPosition;
    return run;
  }

  Future<void> _launch(Score? score, bool once, [Float32List? preview]) {
    final previous = stop();
    _previewing = preview != null;
    final generation = _generation;
    final done = Completer<void>();
    _done = done.future;
    return _run(
      previous,
      generation,
      score,
      once,
      preview,
    ).whenComplete(done.complete);
  }

  Future<void> _run(
    Future<void> previous,
    int generation,
    Score? score,
    bool once,
    Float32List? preview,
  ) async {
    await previous;
    if (generation != _generation) return;
    final events = ReceivePort();
    late final Map<Drum, Float32List> bank;
    events.listen((message) {
      if (message is SendPort) {
        if (generation != _generation) {
          message.send(null);
        } else {
          _commands = message;
          if (preview == null &&
              _selected != null &&
              !identical(_selected, bank)) {
            message.send(_selected);
          }
          // The slider may have moved during isolate startup.
          message.send(_volume);
          message.send(_feedback);
          message.send(_visible);
          if (_pending != null) message.send(_pending);
          _pending = null;
        }
      } else if (message is Playhead && generation == _generation) {
        _onPosition?.call(message);
      }
    });
    try {
      if (preview != null) {
        bank = {score!.rhythm.lines.single.single.sound: preview};
      } else {
        final loaded = _selected ?? await (_bank ??= loadBank());
        bank = _selected ?? loaded;
      }
      if (generation != _generation) return;
      await _startWorker(
        RootIsolateToken.instance!,
        events.sendPort,
        bank,
        score,
        once,
        _volume,
        _feedback,
      );
    } catch (_) {
      _bank = null;
      rethrow;
    } finally {
      events.close();
      if (generation == _generation) _commands = null;
    }
  }
}

// Keep the closure passed to Isolate.run free of UI references.
Future<void> _startWorker(
  RootIsolateToken token,
  SendPort events,
  Map<Drum, Float32List> bank,
  Score? score,
  bool once,
  double volume,
  FeedbackPlan feedback,
) => Isolate.run(
  () => _writeAudio(token, events, bank, score, once, volume, feedback),
  debugName: 'Metronome PCM',
);

Future<void> _writeAudio(
  RootIsolateToken token,
  SendPort events,
  Map<Drum, Float32List> bank,
  Score? score,
  bool once,
  double volume,
  FeedbackPlan feedback,
) async {
  BackgroundIsolateBinaryMessenger.ensureInitialized(token);
  const channel = MethodChannel('de.moekadu.tuner/metronome');
  final commands = ReceivePort();
  final ready = Completer<void>();
  var stopped = false;
  var visible = true;
  var lastReport = -Tempo.sampleRate;
  double? lastBpm;
  var cancelPulses = false;
  final pulses = Queue<Pulse>();
  // A disable followed by re-enable during one blocking write must still
  // reset that effect's starting cycle. Preserve command order until render.
  final pending = <Score>[];
  commands.listen((message) {
    if (message == null) {
      stopped = true;
    } else if (message is bool) {
      visible = message;
      return;
    } else if (message is FeedbackPlan) {
      if (message.settings.vibrate != feedback.settings.vibrate ||
          message.settings.vibrationMs != feedback.settings.vibrationMs ||
          message.settings.strength != feedback.settings.strength) {
        cancelPulses = true;
        pulses.clear();
      }
      feedback = message;
      return;
    } else if (message is double) {
      volume = message;
      return;
    } else if (message is Map<Drum, Float32List>) {
      bank = message;
      return;
    } else {
      pending.add(message as Score);
    }
    if (!ready.isCompleted) ready.complete();
  });
  events.send(commands.sendPort);
  var head = 0;
  int? drainEnd;
  try {
    await channel.invokeMethod<void>('open', Tempo.sampleRate);
    // An armed tap-in opens the sink on the penultimate press. Wait for
    // the final tempo and rhythm (or cancellation) before rendering frame 0.
    if (score == null) await ready.future;
    if (stopped) return;
    final initial = score ?? pending.removeAt(0);
    final mixer = MetronomeMixer(
      initial.rhythm,
      initial.tempo,
      bank,
      once: once,
      volumeScaling: volume,
      mutes: initial.mutes,
      speeds: initial.speeds,
      stops: initial.stops,
      tempoRevision: initial.tempoRevision,
    );
    const size = 960;
    final blocks = Queue<Float32List>();
    var written = 0;
    var previewEnd = 0;
    void strike(int frame, int interval, List<RhythmNote> notes) {
      final pulse = feedback.pulse(frame, interval, notes, once: once);
      if (pulse == null) return;
      pulses.add(pulse);
      if (once) previewEnd = pulse.durationMs * framesPerMs;
    }

    while (!stopped) {
      mixer.samples = bank;
      mixer.volumeScaling = volume;
      for (final change in pending) {
        final delay = change.syncMicros;
        mixer.configure(
          change.rhythm,
          change.tempo,
          mutes: change.mutes,
          speeds: change.speeds,
          stops: change.stops,
          tempoRevision: change.tempoRevision,
          nextBeatFrame: delay == null
              ? null
              : head + (delay * Tempo.sampleRate / 1000000).round(),
        );
      }
      pending.clear();
      // Blocking AudioTrack writes run on an Android background task queue.
      // Backpressure, not UI frame callbacks, determines render cadence.
      final settings = feedback.settings;
      mixer.onStrike = settings.vibrate ? strike : null;
      final ahead = once ? 0 : settings.lookAhead;
      while (mixer.frame < written + size + ahead) {
        blocks.add(mixer.render(size));
        if (mixer.finished) drainEnd ??= mixer.frame;
      }
      // Dispatch one write in advance. Native code rechecks the actual
      // playback head before firing and drops work when the sink changes.
      final due = <int>[];
      while (pulses.isNotEmpty && pulses.first.frame <= head + size) {
        final pulse = pulses.removeFirst();
        due.addAll([pulse.frame, pulse.durationMs, pulse.amplitude]);
      }
      final block = blocks.removeFirst();
      final Object payload = due.isEmpty && !cancelPulses
          ? block
          : [block, cancelPulses, due];
      cancelPulses = false;
      final nextHead = await channel.invokeMethod<int>('write', payload);
      // Android cancels foreground-only output if onStop interrupts a write.
      if (nextHead == null) return;
      head = nextHead;
      written += size;
      final visual = settings.visualFrame(head);
      if (!once && visual >= 0) {
        final position = mixer.position(visual);
        // Keep notification metadata and automatic stops live while the
        // activity is hidden, without sending every animation update.
        if (visible ||
            position.bpm != lastBpm ||
            drainEnd != null ||
            head - lastReport >= Tempo.sampleRate) {
          events.send(position);
          lastBpm = position.bpm;
          lastReport = head;
        }
      }
      // Never truncate the last audible interval for a negative offset.
      if (drainEnd != null &&
          head >=
              (once
                  ? math.max(previewEnd, drainEnd)
                  : drainEnd + settings.tail)) {
        break;
      }
    }
  } finally {
    commands.close();
    await channel.invokeMethod<void>('close');
  }
}
