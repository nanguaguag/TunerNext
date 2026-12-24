import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../audio/audio_file_loader.dart';
import '../audio/sound_samples.dart';
import '../data/sound_files.dart';
import '../domain/metronome/rhythm.dart';
import '../domain/metronome/sound_bank.dart';

typedef BankDeletion = ({
  List<(int, SoundBank)> removed,
  int? activeId,
  int revision,
});

/// One library for all scenes. Only a complete set of resolved samples is
/// sent to the player. A later selection wins over an in-flight file read.
class SoundLibrary extends ChangeNotifier {
  SoundLibrary(this._apply, {this.files = const SoundFiles()});

  static const preferencesKey = 'metronome.sounds.v1';
  final SoundFiles files;
  final void Function(Map<Drum, Float32List>) _apply;
  final _custom = <SoundBank>[];
  final _builtIns = <Drum, Float32List>{};
  List<SoundBank> get custom => List.unmodifiable(_custom);
  SoundBank _active = SoundBank.percussion;
  SoundBank get active => _active;
  int _nextId = 1, _revision = 0;
  bool customExpanded = true, defaultsExpanded = true;
  bool saveFailed = false, _disposed = false;
  Set<Drum> missing = const {};
  final _unused = <String>{};
  Future<void> _writing = Future.value();
  Future<void> _loading = Future.value();

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(preferencesKey);
      if (raw == null || _disposed) return;
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final banks = [
        for (final b in data['banks'] as List) SoundBank.fromJson(b),
      ];
      final ids = <int>{};
      var next = 1;
      for (final bank in banks) {
        if (bank.id < 1 || !ids.add(bank.id)) {
          throw const FormatException('Invalid bank ID');
        }
        if (bank.id >= next) next = bank.id + 1;
      }
      final id = data['active'];
      _custom
        ..clear()
        ..addAll(banks);
      _nextId = next;
      customExpanded = data['customExpanded'] != false;
      defaultsExpanded = data['defaultsExpanded'] != false;
      _active =
          [
            ...SoundBank.defaults,
            ...banks,
          ].where((b) => id is int && b.id == id).firstOrNull ??
          SoundBank.percussion;
      if (_active != SoundBank.percussion) await _resolve();
    } catch (error) {
      saveFailed = true;
      debugPrint('Sound library: $error');
    }
  }

  Future<Float32List?> samples(BankSound sound) async {
    switch (sound.source) {
      case SoundSource.mute:
        return Float32List(0);
      case SoundSource.sine:
        return SoundSamples.sine(sound);
      case SoundSource.file:
        final data = await files.read(sound.file!);
        return data == null ? null : SoundSamples.atVolume(data, sound.volume);
      case SoundSource.builtIn:
        final record = sound.record!;
        if (!_builtIns.containsKey(record)) {
          final audio = await AudioFileLoader.loadFromAsset(record.asset);
          if (audio.sampleRate != SoundSamples.rate) {
            throw FormatException(record.asset);
          }
          _builtIns[record] = audio.samples;
        }
        return SoundSamples.atVolume(_builtIns[record]!, sound.volume);
    }
  }

  Future<void> _resolve() async {
    final revision = ++_revision;
    final bank = active;
    final data = <Drum, Float32List>{};
    final failed = <Drum>{};
    for (final slot in Drum.values) {
      Float32List? value;
      try {
        value = await samples(bank[slot]);
      } catch (error) {
        debugPrint('Loading sound: $error');
      }
      if (revision != _revision || _disposed) return;
      if (value == null) failed.add(slot);
      data[slot] = value ?? Float32List(0);
    }
    missing = Set.unmodifiable(failed);
    _apply(data);
    notifyListeners();
  }

  void select(int id) {
    final bank = [
      ...SoundBank.defaults,
      ..._custom,
    ].where((b) => b.id == id).firstOrNull;
    if (bank == null) return;
    _active = bank;
    _changed(reload: true);
  }

  SoundBank save(String name, Map<Drum, BankSound> sounds, {int? editId}) {
    final bank = SoundBank(editId ?? _nextId++, name, sounds);
    if (editId == null) {
      _custom.add(bank);
      customExpanded = true;
    } else {
      final index = _custom.indexWhere((b) => b.id == editId);
      if (index < 0) throw StateError('Cannot edit this bank');
      _unused.addAll(_custom[index].files);
      _custom[index] = bank;
      if (_active.id == editId) _active = bank;
    }
    _changed(reload: _active == bank);
    return bank;
  }

  void expand({required bool predefined}) {
    if (predefined) {
      defaultsExpanded = !defaultsExpanded;
    } else {
      customExpanded = !customExpanded;
    }
    _changed();
  }

  int? move(Set<int> ids, int direction) {
    if (direction != 1 && direction != -1) throw ArgumentError.value(direction);
    int? first;
    for (
      var i = direction < 0 ? 1 : _custom.length - 2;
      i >= 0 && i < _custom.length;
      i -= direction
    ) {
      final target = i + direction;
      if (ids.contains(_custom[i].id) && !ids.contains(_custom[target].id)) {
        final moving = _custom[i];
        _custom[i] = _custom[target];
        _custom[target] = moving;
        first ??= target;
      }
    }
    if (first != null) _changed();
    return first;
  }

  BankDeletion delete(Set<int> ids) {
    final removed = [
      for (final (i, b) in _custom.indexed)
        if (ids.contains(b.id)) (i, b),
    ];
    final activeId = removed.any((e) => e.$2 == active) ? active.id : null;
    if (removed.isNotEmpty) {
      for (final entry in removed) {
        _unused.addAll(entry.$2.files);
      }
      _custom.removeWhere((b) => ids.contains(b.id));
      if (activeId != null) _active = SoundBank.percussion;
      _changed(reload: activeId != null);
    }
    return (removed: removed, activeId: activeId, revision: _revision);
  }

  void undo(BankDeletion deletion) {
    final ids = _custom.map((b) => b.id).toSet();
    final previous = active;
    for (final (index, bank) in deletion.removed) {
      if (!ids.add(bank.id)) continue;
      _custom.insert(index.clamp(0, _custom.length), bank);
      // An explicit choice after deletion takes precedence, even if the user
      // deliberately chose the fallback percussion bank.
      if (bank.id == deletion.activeId && _revision == deletion.revision) {
        _active = bank;
      }
    }
    _changed(reload: previous != active);
  }

  void _changed({bool reload = false}) {
    if (reload) {
      missing = const {};
      _loading = _resolve();
    }
    _writing = _writing.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        final ok = await prefs.setString(
          preferencesKey,
          jsonEncode({
            'banks': _custom,
            'active': active.id,
            'customExpanded': customExpanded,
            'defaultsExpanded': defaultsExpanded,
          }),
        );
        if (!ok) throw StateError('Unable to write sound banks');
        if (saveFailed) {
          saveFailed = false;
          if (!_disposed) notifyListeners();
        }
      } catch (error) {
        saveFailed = true;
        if (!_disposed) notifyListeners();
      }
    });
    notifyListeners();
  }

  Future<void> flush() async {
    await _writing;
    await _loading;
  }

  Future<void> discardDraft(Set<String> created) async {
    if (created.isEmpty) return;
    final discarded = created.difference({for (final b in _custom) ...b.files});
    try {
      await files.remove(discarded);
    } catch (error) {
      debugPrint('Removing discarded draft samples: $error');
    }
  }

  // Pending undo may still refer to a deleted bank. Collect after leaving
  // the library, and never remove the last persisted copy after a failed save.
  Future<void> releaseUnused() async {
    if (_unused.isEmpty) return;
    await _writing;
    if (saveFailed) return;
    final remove = _unused.difference({for (final b in _custom) ...b.files});
    try {
      await files.remove(remove);
      _unused.removeAll(remove);
    } catch (error) {
      debugPrint('Removing obsolete sound samples: $error');
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
