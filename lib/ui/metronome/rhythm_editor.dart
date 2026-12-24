import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../domain/metronome/rhythm.dart';
import '../../l10n/app_localizations.dart';
import '../../state/metronome_controller.dart';
import 'metro_icon.dart';
import 'metro_slider.dart';
import 'note_staff.dart';

class RhythmEditor extends StatefulWidget {
  const RhythmEditor({super.key, required this.controller});
  final MetronomeController controller;
  @override
  State<RhythmEditor> createState() => _RhythmEditorState();
}

class _RhythmEditorState extends State<RhythmEditor> {
  late Rhythm _draft = widget.controller.rhythm;
  final _selected = <RhythmNote>{};
  final _minimized = <List<RhythmNote>>{};
  bool _multi = false;
  RhythmNote _current = const RhythmNote();
  final _clock = Stopwatch()..start();
  int _lastPreview = -100;

  @override
  void initState() {
    super.initState();
    _selectLast();
  }

  void _selectLast() {
    _selected.clear();
    _multi = false;
    _current = _draft.lines.firstWhere((line) => line.isNotEmpty).last;
    _selected.add(_current);
  }

  void _select(RhythmNote note, {bool long = false}) {
    setState(() {
      if (long) _multi = true;
      if (!_multi) _selected.clear();
      if (long || !_selected.remove(note)) {
        _selected.add(note);
      }
      _syncSelection();
    });
  }

  // EditableNoteLinesState averages the volume. When inserting a note from
  // a mixed selection, only the properties shared by every note are copied.
  void _syncSelection() {
    if (_selected.isEmpty) return;
    final first = _selected.first;
    if (_selected.length == 1) {
      _current = first;
      return;
    }
    _current = RhythmNote(
      sound: _selected.every((n) => n.sound == first.sound)
          ? first.sound
          : Drum.woodblock,
      value: _selected.every((n) => n.value == first.value)
          ? first.value
          : NoteValue.quarter,
      tuplet: _selected.every((n) => n.tuplet == first.tuplet)
          ? first.tuplet
          : Tuplet.normal,
      volume:
          _selected.fold<double>(0, (sum, n) => sum + n.volume) /
          _selected.length,
    );
  }

  void _change(void Function(List<List<RhythmNote>>) edit) {
    final lines = [for (final line in _draft.lines) line.toList()];
    final minimized = [
      for (var i = 0; i < lines.length; i++)
        if (_minimized.contains(_draft.lines[i])) lines[i],
    ];
    edit(lines);
    setState(() {
      _draft = Rhythm(lines);
      _minimized.clear();
      for (var i = 0; i < lines.length; i++) {
        if (minimized.contains(lines[i])) _minimized.add(_draft.lines[i]);
      }
      _selected.retainAll(lines.expand((l) => l));
      _syncSelection();
    });
    widget.controller.previewDraft(_draft);
  }

  void _modify({
    Drum? sound,
    NoteValue? value,
    Tuplet? tuplet,
    double? volume,
  }) {
    RhythmNote update(RhythmNote note) => note.copyWith(
      sound: sound,
      value: value,
      tuplet: tuplet,
      volume: volume,
    );
    _current = update(_current);
    _change((lines) {
      for (final line in lines) {
        for (var i = 0; i < line.length; i++) {
          if (_selected.remove(line[i])) {
            line[i] = update(line[i]);
            _selected.add(line[i]);
          }
        }
      }
    });
    if (sound != null ||
        (volume != null &&
            _clock.elapsedMilliseconds - _lastPreview >= 40 &&
            _selected.every((n) => n.sound == _current.sound))) {
      _lastPreview = _clock.elapsedMilliseconds;
      widget.controller.audition(_current);
    }
  }

  void _add([int? row]) {
    _change((lines) {
      if (row == null) lines.add([]);
      final line = lines[row ?? lines.length - 1];
      final at = line.lastIndexWhere(_selected.contains);
      final note = _current.copyWith();
      line.insert(at < 0 ? line.length : at + 1, note);
      if (!_multi) _selected.clear();
      _selected.add(note);
    });
  }

  void _remove(int row) {
    _change((lines) {
      final notes = lines[row];
      if (notes.isEmpty) return;
      final first = notes.indexWhere(_selected.contains);
      if (first < 0) {
        notes.removeLast();
      } else {
        final count = notes.length;
        notes.removeWhere(_selected.contains);
        if (notes.isNotEmpty && notes.length == count - 1) {
          _selected.add(notes[math.min(first, notes.length - 1)]);
        }
      }
    });
  }

  void _deleteOrReset([int? row]) {
    final before = _draft;
    final l = AppLocalizations.of(context)!;
    if (row == null) {
      _change((lines) {
        lines
          ..clear()
          ..add([const RhythmNote()]);
      });
      _selectLast();
    } else {
      _change((lines) => lines.removeAt(row));
      if (_draft.length > 0 && _selected.isEmpty && !_multi) _selectLast();
    }
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l.itemsDeleted(row == null ? before.lines.length : 1)),
          action: SnackBarAction(
            label: l.undo,
            onPressed: () {
              if (!mounted) return;
              _change((lines) {
                lines
                  ..clear()
                  ..addAll(before.lines);
              });
              if (_draft.length > 0) _selectLast();
            },
          ),
        ),
      );
  }

  Widget _selector(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final colors = Theme.of(context).colorScheme;
    final sounds = [
      for (final d in Drum.values) RhythmNote(sound: d, value: _current.value),
    ];
    final label = Theme.of(context).textTheme.labelMedium;
    Set<T> selected<T>(T Function(RhythmNote) get) {
      final values = _selected.map(get).toSet();
      if (values.length > 1) return {};
      return {get(_current)};
    }

    final segmentStyle = SegmentedButton.styleFrom(
      selectedBackgroundColor: colors.primary,
      selectedForegroundColor: colors.onPrimary,
      padding: EdgeInsets.zero,
      minimumSize: const Size(0, 40),
    );
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          SizedBox(
            width: 48,
            height: 232,
            child: Column(
              children: [
                IconButton(
                  tooltip: '${l.metroVolume} 100%',
                  onPressed: () => _modify(volume: 1),
                  icon: const MetroIcon('ic_volume_up'),
                ),
                Expanded(
                  child: MetroSlider(
                    vertical: true,
                    title: l.metroVolume,
                    format: (v) => l.metroPercent((v * 100).round()),
                    sliderKey: const Key('volume'),
                    value: _current.volume,
                    divisions: 100,
                    label: '${(_current.volume * 100).round()}',
                    onChanged: (v) => _modify(volume: v),
                  ),
                ),
                IconButton(
                  tooltip: '${l.metroVolume} 0%',
                  onPressed: () => _modify(volume: 0),
                  icon: const MetroIcon('ic_volume_mute'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.metroSound, textAlign: TextAlign.center, style: label),
                const SizedBox(height: 4),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.outline),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: NoteStaff(
                    notes: sounds,
                    columns: List.generate(sounds.length, (i) => i),
                    columnCount: sounds.length,
                    showTuplets: false,
                    height: 64,
                    selected: {
                      for (final n in sounds)
                        if (selected((s) => s.sound).contains(n.sound)) n,
                    },
                    onTap: (i) => _modify(sound: sounds[i].sound),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  l.metroNoteValue,
                  textAlign: TextAlign.center,
                  style: label,
                ),
                const SizedBox(height: 4),
                SegmentedButton<NoteValue>(
                  style: segmentStyle,
                  emptySelectionAllowed: true,
                  segments: [
                    for (final n in NoteValue.values)
                      ButtonSegment(
                        value: n,
                        tooltip: n.label(l),
                        label: MetroIcon(
                          n.icon,
                          key: Key(n.name),
                          size: 24,
                          width: 20,
                        ),
                      ),
                  ],
                  selected: selected((n) => n.value),
                  onSelectionChanged: (value) {
                    if (value.isNotEmpty) _modify(value: value.first);
                  },
                ),
                const SizedBox(height: 8),
                SegmentedButton<Tuplet>(
                  style: segmentStyle,
                  emptySelectionAllowed: true,
                  segments: [
                    for (final t in Tuplet.values)
                      ButtonSegment(
                        value: t,
                        tooltip: '${l.metroNoteValue} × ${t.count}',
                        label: MetroIcon(
                          'ic_note_duration_${t.name}',
                          key: Key(t.name),
                          size: 24,
                          width: 32,
                        ),
                      ),
                  ],
                  selected: selected((n) => n.tuplet),
                  onSelectionChanged: (value) {
                    if (value.isNotEmpty) _modify(tuplet: value.first);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _line(BuildContext context, int row) {
    final l = AppLocalizations.of(context)!;
    final notes = _draft.lines[row];
    final selected = notes.isNotEmpty && notes.every(_selected.contains);
    final small = _minimized.contains(notes);
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Row(
            children: [
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  l.metroLineN(row + 1),
                  style: Theme.of(context).textTheme.bodyLarge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (!small) ...[
                IconButton(
                  tooltip: l.deleteNote,
                  onPressed: notes.isEmpty ? null : () => _remove(row),
                  icon: const MetroIcon('ic_delete_note'),
                ),
                IconButton(
                  tooltip: l.addNote,
                  onPressed: () => _add(row),
                  icon: const MetroIcon('ic_add_note'),
                ),
                IconButton(
                  tooltip: l.metroSelection,
                  onPressed: () => setState(() {
                    _multi = true;
                    if (selected) {
                      _selected.removeAll(notes);
                    } else {
                      _selected.addAll(notes);
                    }
                    _syncSelection();
                  }),
                  icon: MetroIcon(
                    selected ? 'tab_close_24px' : 'library_add_check_24px',
                  ),
                ),
              ],
              PopupMenuButton<bool>(
                position: PopupMenuPosition.under,
                tooltip: metroMenuTooltip(context, l.metroLineN(row + 1)),
                icon: const MetroIcon('more_vert_24px'),
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: true,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const MetroIcon('delete_24px'),
                      title: Text(l.delete),
                    ),
                  ),
                  PopupMenuItem(
                    value: false,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: MetroIcon(small ? 'ic_maximize' : 'ic_minimize'),
                      title: Text(small ? l.metroMaximize : l.metroMinimize),
                    ),
                  ),
                ],
                onSelected: (delete) {
                  if (delete) {
                    _deleteOrReset(row);
                  } else {
                    setState(() {
                      if (small) {
                        _minimized.remove(notes);
                      } else {
                        _minimized.add(notes);
                      }
                    });
                  }
                },
              ),
            ],
          ),
          if (!small)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: LayoutBuilder(
                builder: (context, box) {
                  final count = _draft.ticks.length;
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: math.max(box.maxWidth, 48.0 * count),
                      child: NoteStaff(
                        notes: notes,
                        columns: _draft.columns[row],
                        columnCount: count,
                        selected: _selected,
                        onTap: (i) => _select(notes[i]),
                        onLongPress: (i) => _select(notes[i], long: true),
                        onMove: (note, to) {
                          final from = _draft.lines[row].indexOf(note);
                          if (from < 0 || from == to) return;
                          _change((lines) {
                            final line = lines[row];
                            line.insert(to, line.removeAt(from));
                          });
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final controller = widget.controller;
    final lines = ListView(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 96),
      children: [
        if (_multi)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            child: FilledButton.icon(
              onPressed: () => setState(() {
                _multi = false;
                _selected.clear();
                _current = const RhythmNote(sound: Drum.claves);
              }),
              icon: const MetroIcon('close_24px'),
              label: Text(l.metroNSelected(_selected.length)),
            ),
          ),
        for (var i = 0; i < _draft.lines.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: _line(context, i),
          ),
        Material(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          child: TextButton.icon(
            onPressed: () => _add(),
            icon: const MetroIcon('add_24px'),
            label: Text(l.metroAddNoteline),
          ),
        ),
      ],
    );
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        titleSpacing: 0,
        title: Text(l.metroRhythm),
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
          icon: const MetroIcon('close_24px'),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _draft.length > 0
                ? () => Navigator.pop(context, _draft)
                : null,
            child: Text(l.save),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) {
            final selector = _selector(context);
            if (box.maxWidth >= 560 && box.maxWidth > box.maxHeight) {
              return Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 412),
                          child: selector,
                        ),
                      ),
                    ),
                  ),
                  Expanded(child: lines),
                ],
              );
            }
            return Column(
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: box.maxHeight * .57),
                  child: SingleChildScrollView(child: selector),
                ),
                Expanded(child: lines),
              ],
            );
          },
        ),
      ),
      floatingActionButton: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FloatingActionButton.extended(
            heroTag: 'reset',
            onPressed: () => _deleteOrReset(),
            icon: const MetroIcon('ic_delete_sweep'),
            label: Text(l.metroReset),
          ),
          const SizedBox(width: 16),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => FloatingActionButton(
              heroTag: 'preview',
              tooltip: controller.playing ? l.pauseAction : l.playAction,
              onPressed: _draft.length == 0 ? null : controller.togglePlay,
              child: MetroIcon(
                controller.playing ? 'ic_pause' : 'play_arrow_24px',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
