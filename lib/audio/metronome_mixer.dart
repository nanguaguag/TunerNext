import 'dart:collection';
import 'dart:math' as math;
import 'dart:typed_data';

import '../domain/metronome/feedback.dart';
import '../domain/metronome/random_mute.dart';
import '../domain/metronome/rhythm.dart';
import '../domain/metronome/speed_effect.dart';
import '../domain/metronome/stop_playback.dart';
import '../domain/metronome/stopwatch_effect.dart';

class _Voice {
  _Voice(this.samples, this.volume, this.start);
  final Float32List samples;
  final double volume;
  final int start;
}

class Playhead {
  const Playhead({
    required this.column,
    required this.beat,
    required this.fraction,
    required this.bpm,
    this.tempoRevision = 0,
    this.muteCountdowns = const {},
    this.speedStates = const {},
    this.stopCountdowns = const {},
    this.reading = emptyReading,
  });
  final int column, beat, tempoRevision;
  final double fraction, bpm;
  final Map<int, int> muteCountdowns;
  final Map<int, SpeedStatus> speedStates;
  final Map<int, int> stopCountdowns;
  final PracticeReading reading;
}

// A block can contain multiple tempo changes before AudioTrack plays it.
// Retain each grid until the playhead reaches its first sample.
typedef _Clock = ({
  int frame,
  int cycle,
  int beats,
  Rhythm rhythm,
  Tempo tempo,
  double origin,
  int tempoRevision,
  Map<int, SpeedStatus> speeds,
});

/// Renders successive PCM blocks. Round absolute onset positions only once,
/// so fractional samples are carried across both block and loop boundaries.
class MetronomeMixer {
  MetronomeMixer(
    this._rhythm,
    this._tempo,
    this.samples, {
    this.once = false,
    this.volumeScaling = 1,
    List<RandomMute> mutes = const [],
    List<SpeedEffect> speeds = const [],
    List<StopPlayback> stops = const [],
    this._tempoRevision = 0,
    double Function()? draw,
  }) : _draw = draw ?? math.Random().nextDouble {
    if (_rhythm.length == 0) throw ArgumentError('Empty rhythm');
    _setMutes(mutes);
    _setSpeeds(speeds);
    _setStops(stops);
    _heard = _clock(0);
    _history.add(_heard);
  }
  Rhythm _rhythm;
  Tempo _tempo;
  // A bank swap only affects future onsets. Voices already ringing keep
  // their original buffer and the rhythm, clocks and effects keep running.
  Map<Drum, Float32List> samples;
  final bool once;
  void Function(int onset, int interval, List<RhythmNote> notes)? onStrike;
  double volumeScaling;
  final _voices = <_Voice>[];
  final double Function() _draw;
  List<RandomMute> _mutes = const [];
  final _firstCycle = <int, int>{};
  final _active = <RandomMute>[];
  int _cycle = 0;
  int _beats = 0, _nextBeatTick = 0, _barEndTick = 0;
  bool _muteChanged = false;
  List<SpeedEffect> _speeds = const [];
  final _lastUpdate = <int, int>{};
  Map<int, SpeedStatus> _speedStates = const {};
  int _tempoRevision;
  List<StopPlayback> _stops = const [];
  final _stopOrigins = <int, int>{};
  int? _displayedStopCycle;
  Map<int, int> _stopCountdowns = const {};
  int? _stopFrame;
  final _timeline = Queue<_Clock>();
  late _Clock _heard;
  final _history = Queue<_Clock>();
  Map<int, int>? _displayed;
  int frame = 0;
  double _origin = 0;
  int _loop = 0, _column = 0;
  int _onset(int tick) => (_origin + tick * _tempo.framesPerTick).round();
  int get _nextFrame => _onset(_loop * _rhythm.length + _rhythm.ticks[_column]);
  bool get finished =>
      (_stopFrame != null || (once && _loop > 0)) && _voices.isEmpty;

  _Clock _clock(int start) => (
    frame: start,
    cycle: _cycle,
    beats: _beats,
    rhythm: _rhythm,
    tempo: _tempo,
    origin: _origin,
    tempoRevision: _tempoRevision,
    speeds: _speedStates,
  );

  void _setStops(List<StopPlayback> stops) {
    if (once || (_stops.isEmpty && stops.isEmpty)) return;
    _stops = stops.where((e) => e.enabled).toList();
    final retained = _stops.map((e) => e.id).toSet();
    _stopOrigins.removeWhere((id, _) => !retained.contains(id));
    _displayedStopCycle = null;
  }

  Map<int, int> _remainingStops(int cycle) {
    if (_stops.isEmpty) return const {};
    if (cycle == _displayedStopCycle) return _stopCountdowns;
    final counts = <int, int>{};
    for (final stop in _stops) {
      final first = _stopOrigins[stop.id] ?? cycle;
      final left = stop.cycles - math.max<int>(0, cycle - first);
      // As in StopNotelistEffect, a live edit can move a target into the
      // past. Hide that countdown until the interval is extended or reset.
      if (left >= 0) counts[stop.id] = left;
    }
    _displayedStopCycle = cycle;
    return _stopCountdowns = Map.unmodifiable(counts);
  }

  void _setSpeeds(List<SpeedEffect> speeds) {
    if (once) return;
    _speeds = speeds.where((e) => e.enabled).toList();
    final retained = _speeds.map((e) => e.id).toSet();
    _lastUpdate.removeWhere((id, _) => !retained.contains(id));
  }

  // A settings edit can refresh the badge between notes. Only actual onsets
  // initialize an effect, and only column zero can step or stop playback.
  void _applySpeeds({int? onset}) {
    final states = <int, SpeedStatus>{};
    var tempo = _tempo;
    for (final effect in _speeds) {
      final id = effect.id;
      final target = effect.target(tempo);
      if (target == null) {
        if (onset != null) _lastUpdate[id] = _cycle;
        continue;
      }
      var last = _lastUpdate[id] ?? _cycle;
      if (onset != null && _column == 0 && _cycle - last >= effect.every) {
        if (tempo.bpm == target && effect.stopAtLimit) {
          _stopFrame = onset;
          return;
        }
        tempo = effect.advance(tempo);
        last = _cycle;
      }
      if (onset != null) _lastUpdate[id] = last;
      final atLimit = tempo.bpm == target;
      states[id] = (
        atLimit: atLimit,
        cycles: atLimit && !effect.stopAtLimit
            ? null
            : math.max(1, last + effect.every - _cycle),
      );
    }
    _speedStates = Map.unmodifiable(states);
    if (tempo.bpm != _tempo.bpm) {
      // Anchor on the exact fractional boundary, not its rounded PCM index.
      final tick = _loop * _rhythm.length;
      final boundary = _origin + tick * _tempo.framesPerTick;
      _origin = boundary - tick * tempo.framesPerTick;
      _tempo = tempo;
    }
  }

  void _setMutes(List<RandomMute> mutes) {
    if (once || (_mutes.isEmpty && mutes.isEmpty)) return;
    _mutes = mutes.where((m) => m.enabled).toList();
    final retained = _mutes.map((m) => m.id).toSet();
    _firstCycle.removeWhere((id, _) => !retained.contains(id));
    _displayed = null;
    _muteChanged = true;
  }

  int _remaining(RandomMute mute, int cycle) {
    final first = _firstCycle[mute.id] ?? cycle;
    return math.max(0, mute.startCycle - 1 - math.max(0, cycle - first));
  }

  // The stopwatch counts beat events within each bar, including those
  // between notes. A partial last beat ends at the next bar's downbeat.
  void _countBeatsBefore(int end) {
    if (once) return;
    while (_nextBeatTick < _barEndTick) {
      final start = _onset(_nextBeatTick);
      if (start >= end) break;
      if (start >= frame) {
        _beats++;
        _timeline.add(_clock(start));
      }
      _nextBeatTick += _tempo.beatTicks;
    }
  }

  void _prepareOnset(int onset) {
    _countBeatsBefore(onset);
    // Count musical loops actually started. Changing the score length can
    // change _loop (the time grid) without playing another cycle.
    final newCycle = _column == 0 || _cycle == 0;
    if (newCycle) _cycle++;
    if (_stops.isNotEmpty &&
        (newCycle || _stopOrigins.length < _stops.length)) {
      for (final stop in _stops) {
        final first = _stopOrigins.putIfAbsent(stop.id, () => _cycle);
        if (_column == 0 && _cycle - first == stop.cycles) {
          // No note or tempo change belongs to the unplayed cycle.
          _stopFrame = onset;
          return;
        }
      }
    }
    final updateSpeed =
        _speeds.isNotEmpty && (newCycle || _lastUpdate.length < _speeds.length);
    if (updateSpeed) {
      _applySpeeds(onset: onset);
      if (_stopFrame != null) return;
    }
    if (newCycle && !once) {
      final start = _loop * _rhythm.length;
      _barEndTick = start + _rhythm.length;
      _nextBeatTick = start;
      _countBeatsBefore(onset + 1);
    } else if (updateSpeed) {
      _timeline.add(_clock(onset));
    }
    if (!_muteChanged && (!newCycle || _active.length == _mutes.length)) return;
    _muteChanged = false;
    _active.clear();
    for (final mute in _mutes) {
      _firstCycle.putIfAbsent(mute.id, () => _cycle);
      if (_remaining(mute, _cycle) == 0) _active.add(mute);
    }
  }

  bool _muted() {
    for (final effect in _active) {
      if (effect.percent == 100 ||
          (effect.percent > 0 && _draw() <= effect.percent / 100)) {
        return true;
      }
    }
    return false;
  }

  Playhead position(int head) {
    // Show zero during the tail without moving the marker to a phantom beat.
    final atEnd = _stopFrame != null && head >= _stopFrame!;
    final elapsedFrames = atEnd ? _stopFrame! : head;
    if (atEnd) head = _stopFrame! - 1;
    while (_timeline.isNotEmpty && _timeline.first.frame <= head) {
      _history.add(_timeline.removeFirst());
    }
    // A live change from -200 to +200 ms may rewind only the display.
    while (_history.length > 1 &&
        _history.elementAt(1).frame < head - 400 * framesPerMs) {
      _history.removeFirst();
    }
    final clock = _history.lastWhere(
      (c) => c.frame <= head,
      orElse: () => _history.first,
    );
    if (_heard != clock) {
      _heard = clock;
      _displayed = null;
    }
    final tempo = _heard.tempo, rhythm = _heard.rhythm;
    final elapsed = math.max(0.0, head - _heard.origin);
    int onset(int tick) => (_heard.origin + tick * tempo.framesPerTick).round();
    // Use the render clock for both indicators, including half-frame ties.
    // Rounding can put the next onset one frame before the ideal boundary.
    final ticks = elapsed / tempo.framesPerTick;
    int cycle(int length) {
      final index = (ticks / length).floor();
      return onset((index + 1) * length) <= head ? index + 1 : index;
    }

    final beat = cycle(tempo.beatTicks);
    final start = cycle(rhythm.length) * rhythm.length;
    var lo = 0, hi = rhythm.ticks.length;
    while (lo + 1 < hi) {
      final mid = (lo + hi) ~/ 2;
      if (onset(start + rhythm.ticks[mid]) <= head) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    final beatFrame = onset(beat * tempo.beatTicks);
    final fraction = ((head - beatFrame) / tempo.framesPerBeat).clamp(0.0, 1.0);
    return Playhead(
      reading: once
          ? emptyReading
          : (
              tenths: elapsedFrames ~/ (Tempo.sampleRate ~/ 10),
              bars: math.max(0, _heard.cycle - 1),
              beats: _heard.beats,
            ),
      column: lo,
      beat: beat,
      fraction: fraction,
      bpm: tempo.bpm,
      tempoRevision: _heard.tempoRevision,
      speedStates: _heard.speeds,
      stopCountdowns: _remainingStops(atEnd ? _cycle : _heard.cycle),
      muteCountdowns: _displayed ??= Map.unmodifiable({
        for (final mute in _mutes) mute.id: _remaining(mute, _heard.cycle),
      }),
    );
  }

  void configure(
    Rhythm rhythm,
    Tempo tempo, {
    int? nextBeatFrame,
    List<RandomMute>? mutes,
    List<SpeedEffect>? speeds,
    List<StopPlayback>? stops,
    int? tempoRevision,
  }) {
    if (rhythm.length == 0) throw ArgumentError('Empty rhythm');
    if (_stopFrame != null) return;
    if (mutes != null) _setMutes(mutes);
    if (speeds != null) _setSpeeds(speeds);
    if (stops != null) _setStops(stops);
    // A rhythm or effect edit carries the last audible BPM. The renderer
    // may have stepped ahead. Only a manual tempo command supersedes it.
    if (tempoRevision == _tempoRevision) tempo = _tempo;
    if (tempoRevision != null) _tempoRevision = tempoRevision;
    final ticks = (frame - _origin) / _tempo.framesPerTick;
    if (_tempo.framesPerTick != tempo.framesPerTick) {
      _origin = frame - ticks * tempo.framesPerTick;
    }
    if (nextBeatFrame != null) {
      final nearest = ((nextBeatFrame - _origin) / tempo.framesPerBeat).round();
      _origin = nextBeatFrame - nearest * tempo.framesPerBeat;
    }
    // A tap can move the onset we just emitted ahead of the write cursor.
    // Preserve the next event index to avoid striking that note twice.
    final sameGrid =
        _rhythm.length == rhythm.length &&
        _rhythm.ticks.length == rhythm.ticks.length &&
        _rhythm.ticks.asMap().entries.every(
          (e) => rhythm.ticks[e.key] == e.value,
        );
    final beatChanged = tempo.beatTicks != _tempo.beatTicks;
    _rhythm = rhythm;
    _tempo = tempo;
    if (!sameGrid) {
      _loop = ((frame - _origin) / tempo.framesPerTick / rhythm.length).floor();
      _column = 0;
    }
    while (_nextFrame < frame) {
      _advance();
    }
    if ((!sameGrid || beatChanged) && _cycle > 0) {
      // Keep the accumulated count. Only the remaining beat positions
      // within the current bar follow the new grid.
      _barEndTick = (_column == 0 ? _loop : _loop + 1) * rhythm.length;
      final start = _barEndTick - rhythm.length;
      final beat = tempo.beatTicks;
      final index = (((frame - _origin) / tempo.framesPerTick - start) / beat)
          .floor();
      _nextBeatTick = start + math.max(1, index) * beat;
    }
    _applySpeeds();
    _timeline.add(_clock(frame));
  }

  void _advance() {
    if (++_column == _rhythm.ticks.length) {
      _column = 0;
      _loop++;
    }
  }

  Float32List render(int count) {
    final output = Float32List(count);
    final end = frame + count;
    while (_stopFrame == null && (!once || _loop == 0) && _nextFrame < end) {
      final onset = _nextFrame;
      _prepareOnset(onset);
      if (_stopFrame != null) break;
      final strikes = onStrike == null ? null : <RhythmNote>[];
      for (final note in _rhythm.events[_column]) {
        final sound = samples[note.sound];
        if (note.volume <= 0) continue;
        if (sound != null && sound.isNotEmpty) {
          if (_muted()) continue;
          _voices.add(_Voice(sound, note.volume, onset));
        }
        strikes?.add(note);
      }
      _advance();
      if (strikes != null && strikes.isNotEmpty) {
        onStrike!(onset, _nextFrame - onset, strikes);
      }
    }
    if (_stopFrame == null) _countBeatsBefore(end);
    _voices.removeWhere((voice) {
      final stop = voice.start + voice.samples.length;
      // Like MetronomeMixer::mix_audio, scale each voice per block, including
      // tails started at an earlier gain and immediate note previews.
      final volume = voice.volume * volumeScaling;
      for (var i = math.max(frame, voice.start); i < math.min(end, stop); i++) {
        output[i - frame] += voice.samples[i - voice.start] * volume;
      }
      return stop <= end;
    });
    for (var i = 0; i < count; i++) {
      output[i] = output[i].clamp(-1.0, 1.0);
    }
    frame = end;
    return output;
  }
}
