import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../domain/metronome/rhythm.dart';

/// Only the controller attached to the Android practice tab owns a session.
/// The writer isolate never creates a second session for a preview or tap-in.
class MetronomeTransport {
  MetronomeTransport({
    this.channel = const MethodChannel('de.moekadu.tuner/transport'),
  });
  final MethodChannel channel;
  int _id = 0;
  String title = 'Metronome';
  String locale = 'en';
  String play = 'Play', pause = 'Pause', stop = 'Stop playback';
  Map<String, Object>? _current;

  void listen(void Function(String) command) {
    channel.setMethodCallHandler((call) async {
      if (_current != null && call.arguments == _id) command(call.method);
    });
  }

  Map<String, Object> _metadata(Tempo tempo) {
    final digits = switch (tempo.step) {
      .125 => 3,
      .25 => 2,
      .5 => 1,
      _ => 0,
    };
    final format = NumberFormat.decimalPattern(locale)
      ..turnOffGrouping()
      ..minimumFractionDigits = digits
      ..maximumFractionDigits = tempo.bpm.remainder(tempo.step) == 0
          ? digits
          : 4;
    return {
      'id': _id,
      'title': title,
      'play': play,
      'pause': pause,
      'stop': stop,
      'bpm': '${format.format(tempo.bpm)} bpm',
    };
  }

  Future<void> begin(Tempo tempo) async {
    _id++;
    _current = _metadata(tempo);
    final ok = await channel.invokeMethod<bool>('begin', _current);
    if (ok != true) throw StateError('Media playback unavailable');
  }

  void update(Tempo tempo) {
    final last = _current;
    if (last == null) return;
    final data = _metadata(tempo);
    if (data.keys.every((key) => data[key] == last[key])) return;
    _current = data;
    channel.invokeMethod<void>('metadata', data).ignore();
  }

  Future<void> end() async {
    if (_current == null) return;
    _current = null;
    await channel.invokeMethod<void>('end');
  }

  void dispose() {
    channel.setMethodCallHandler(null);
    end().ignore();
  }
}
