import 'package:flutter/material.dart';

import '../../domain/models/musical_note.dart';
import '../../domain/models/note_print_options.dart';
import '../../domain/temperaments/temperament.dart';
import '../../domain/temperaments/temperament_circle_of_fifths.dart';
import '../../l10n/app_localizations.dart';

/// Modal dialog for choosing the temperament's tonal root note (independent of
/// the concert reference pitch such as A4 = 440 Hz).
///
/// 1:1 parity with Kotlin `de.moekadu.tuner.ui.preferences.RootNoteDialog`.
class RootNoteDialog extends StatefulWidget {
  const RootNoteDialog({
    super.key,
    required this.initialRootNote,
    required this.temperament,
    required this.onDone,
    this.notePrintOptions = const NotePrintOptions(),
    this.preferFlat = false,
    this.warning,
    this.onDismiss,
  });

  final MusicalNote initialRootNote;
  final Temperament temperament;
  final ValueChanged<MusicalNote> onDone;
  final NotePrintOptions notePrintOptions;
  final bool preferFlat;
  final String? warning;
  final VoidCallback? onDismiss;

  @override
  State<RootNoteDialog> createState() => _RootNoteDialogState();
}

class _RootNoteDialogState extends State<RootNoteDialog> {
  late final List<MusicalNote> _rootNotes;
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    final candidates = widget.temperament.possibleRootNotes;
    _rootNotes = candidates.isNotEmpty
        ? candidates
        : [const MusicalNote(base: BaseNote.c, octave: 4)];
    final idx = _rootNotes.indexWhere(
      (n) =>
          n.base == widget.initialRootNote.base &&
          n.modifier == widget.initialRootNote.modifier,
    );
    if (idx >= 0) {
      _selectedIndex = idx;
    } else {
      final enhIdx = _rootNotes.indexWhere(
        (n) => n.matches(
          widget.initialRootNote,
          matchEnharmonic: true,
          ignoreOctave: true,
        ),
      );
      _selectedIndex = enhIdx >= 0 ? enhIdx : 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final selectedRoot = _rootNotes[_selectedIndex];
    final previewTemperament = widget.temperament.withRootNote(selectedRoot);
    final previewNotes = previewTemperament.notes;
    final previewCents = previewTemperament.cents;
    final previewRationals = previewTemperament.rationalNumbers;
    final circle = previewTemperament.circleOfFifths;

    return AlertDialog(
      icon: const Icon(Icons.music_note),
      title: Text(
        previewTemperament.name,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.warning != null && widget.warning!.isNotEmpty) ...[
                Text(
                  widget.warning!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              Text(
                l10n?.rootNote ?? 'Root Note',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: List.generate(_rootNotes.length, (i) {
                  final note = _rootNotes[i];
                  final label = widget.notePrintOptions.formatNote(
                    note,
                    withOctave: false,
                    preferFlat: widget.preferFlat,
                  );
                  return ChoiceChip(
                    label: Text(label),
                    selected: i == _selectedIndex,
                    visualDensity: VisualDensity.compact,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedIndex = i);
                      }
                    },
                  );
                }),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.restore, size: 16),
                label: Text(l10n?.useDefault ?? 'Use Default'),
                onPressed: () => setState(() => _selectedIndex = 0),
              ),
              const Divider(height: 24),
              Text(
                l10n?.scaleIntervals ?? 'Scale Intervals',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Table(
                border: TableBorder.all(
                  color: theme.colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(4),
                ),
                columnWidths: const {
                  0: FlexColumnWidth(2),
                  1: FlexColumnWidth(2),
                  2: FlexColumnWidth(2),
                },
                children: [
                  TableRow(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(6),
                        child: Text(
                          l10n?.noteColumn ?? 'Note',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(6),
                        child: Text(
                          l10n?.centsColumn ?? 'Cents',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(6),
                        child: Text(
                          l10n?.ratioColumn ?? 'Ratio',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  for (var i = 0; i < previewTemperament.size; i++)
                    TableRow(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(6),
                          child: Text(
                            i < previewNotes.length
                                ? widget.notePrintOptions.formatNote(
                                    previewNotes[i],
                                    withOctave: false,
                                    preferFlat: widget.preferFlat,
                                  )
                                : '$i',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(6),
                          child: Text(
                            previewCents[i].toStringAsFixed(1),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(6),
                          child: Text(
                            previewRationals != null &&
                                    i < previewRationals.length
                                ? '${previewRationals[i].numerator}/${previewRationals[i].denominator}'
                                : previewTemperament.ratios[i].toStringAsFixed(
                                    4,
                                  ),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
              if (circle != null) ...[
                const SizedBox(height: 16),
                Text(
                  l10n?.circleOfFifths ?? 'Circle of Fifths',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                _CirclePreviewList(circle: circle),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            widget.onDismiss?.call();
            Navigator.of(context, rootNavigator: true).pop();
          },
          child: Text(l10n?.cancel ?? 'Cancel'),
        ),
        FilledButton(
          onPressed: () {
            widget.onDone(selectedRoot);
            Navigator.of(context, rootNavigator: true).pop();
          },
          child: Text(l10n?.done ?? 'Done'),
        ),
      ],
    );
  }
}

class _CirclePreviewList extends StatelessWidget {
  const _CirclePreviewList({required this.circle});

  final TemperamentCircleOfFifths circle;

  @override
  Widget build(BuildContext context) {
    final entries = <(String, String)>[
      ('C – G', circle.cg.toHumanReadable()),
      ('G – D', circle.gd.toHumanReadable()),
      ('D – A', circle.da.toHumanReadable()),
      ('A – E', circle.ae.toHumanReadable()),
      ('E – B', circle.eb.toHumanReadable()),
      ('B – F♯', circle.bfSharp.toHumanReadable()),
      ('F♯ – C♯', circle.fSharpCSharp.toHumanReadable()),
      ('C♯ – G♯', circle.cSharpGSharp.toHumanReadable()),
      ('G♯ – E♭', circle.gSharpEFlat.toHumanReadable()),
      ('E♭ – B♭', circle.eFlatBFlat.toHumanReadable()),
      ('B♭ – F', circle.bFlatF.toHumanReadable()),
      ('F – C', circle.fc.toHumanReadable()),
    ];
    return Column(
      children: [
        for (final entry in entries)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
            child: Row(
              children: [
                SizedBox(
                  width: 72,
                  child: Text(
                    entry.$1,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    entry.$2,
                    textAlign: TextAlign.end,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
