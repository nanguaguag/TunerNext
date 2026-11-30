import 'package:flutter/material.dart';

import '../../domain/models/note_print_options.dart';
import '../../domain/temperaments/chain_of_fifths.dart';
import '../../domain/temperaments/fifth_modification.dart';
import '../../domain/temperaments/temperament.dart';
import '../../domain/temperaments/temperament_circle_of_fifths.dart';
import '../../l10n/app_localizations.dart';

/// Modal dialog showing mathematical and historical details of a musical temperament.
///
/// 1:1 parity with Kotlin `de.moekadu.tuner.ui.temperaments.TemperamentDetailsDialog`.
class TemperamentInfoDialog extends StatelessWidget {
  const TemperamentInfoDialog({
    super.key,
    required this.temperament,
    this.notePrintOptions = const NotePrintOptions(),
    this.preferFlat = false,
  });

  final Temperament temperament;
  final NotePrintOptions notePrintOptions;
  final bool preferFlat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final intervals = temperament.cents;
    final notes = temperament.notes;
    final rationals = temperament.rationalNumbers;
    final ratios = temperament.ratios;
    final circle = temperament.circleOfFifths;
    final chain = temperament.chainOfFifths;

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.info_outline),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              temperament.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Abbreviation & Root
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  Chip(
                    label: Text(temperament.abbreviation),
                    visualDensity: VisualDensity.compact,
                  ),
                  Chip(
                    label: Text(
                      l10n?.rootWithValue(
                            notePrintOptions.formatNote(
                              temperament.rootNote,
                              withOctave: false,
                              preferFlat: preferFlat,
                            ),
                          ) ??
                          'Root: ${notePrintOptions.formatNote(temperament.rootNote, withOctave: false, preferFlat: preferFlat)}',
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Description
              if (temperament.description.isNotEmpty) ...[
                Text(
                  temperament.description,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
              ],

              // Circle of Fifths / Chain of Fifths Modification Table
              if (circle != null || chain != null) ...[
                Text(
                  l10n?.circleOfFifths ?? 'Circle of Fifths Modifications',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                _buildCircleOfFifthsTable(context, circle, chain),
                const SizedBox(height: 6),
                Text(
                  l10n?.commaLegend ??
                      'PC = Pythagorean comma (531441/524288), SC = Syntonic comma (81/80), S = Schisma (32805/32768).',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Rational intervals if applicable
              if (rationals != null) ...[
                Text(
                  l10n?.harmonicFrequencyRatios ?? 'Harmonic Frequency Ratios',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: rationals
                      .map(
                        (r) => Chip(
                          label: Text(
                            '${r.numerator}/${r.denominator}',
                            style: const TextStyle(fontSize: 11),
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 16),
              ],

              // Scale Cents & Ratio Table
              Text(
                l10n?.scaleDegreeIntervalsCents ??
                    'Scale Degree Intervals (Cents)',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Table(
                border: TableBorder.all(
                  color: theme.colorScheme.outlineVariant,
                  width: 1,
                  borderRadius: BorderRadius.circular(4),
                ),
                columnWidths: const {
                  0: FixedColumnWidth(34),
                  1: FlexColumnWidth(2),
                  2: FlexColumnWidth(2),
                  3: FlexColumnWidth(2),
                },
                children: [
                  TableRow(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
                    children: [
                      const Padding(
                        padding: EdgeInsets.all(6.0),
                        child: Text(
                          '#',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(6.0),
                        child: Text(
                          l10n?.noteColumn ?? 'Note',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(6.0),
                        child: Text(
                          l10n?.centsColumn ?? 'Cents',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(6.0),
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
                  for (int i = 0; i < intervals.length; i++)
                    TableRow(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(6.0),
                          child: Text(
                            '$i',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(6.0),
                          child: Text(
                            _noteLabelForDegree(i, notes),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(6.0),
                          child: Text(
                            intervals[i].toStringAsFixed(2),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(6.0),
                          child: Text(
                            rationals != null && i < rationals.length
                                ? '${rationals[i].numerator}/${rationals[i].denominator}'
                                : (i < ratios.length
                                      ? ratios[i].toStringAsFixed(4)
                                      : ''),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
          child: Text(l10n?.acknowledged ?? 'Close'),
        ),
      ],
    );
  }

  String _noteLabelForDegree(int index, List notes) {
    if (notes.isEmpty) return '$index';
    if (index == temperament.size) {
      final rootStr = notePrintOptions.formatNote(
        notes.first,
        withOctave: false,
        preferFlat: preferFlat,
      );
      return '$rootStr (8va)';
    }
    if (index < notes.length) {
      return notePrintOptions.formatNote(
        notes[index],
        withOctave: false,
        preferFlat: preferFlat,
      );
    }
    return '$index';
  }

  Widget _buildCircleOfFifthsTable(
    BuildContext context,
    TemperamentCircleOfFifths? circle,
    ChainOfFifths? chain,
  ) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final rows = <(String step, FifthModification mod)>[];

    if (circle != null) {
      rows.addAll([
        ('C – G', circle.cg),
        ('G – D', circle.gd),
        ('D – A', circle.da),
        ('A – E', circle.ae),
        ('E – B', circle.eb),
        ('B – F♯', circle.bfSharp),
        ('F♯ – C♯', circle.fSharpCSharp),
        ('C♯ – G♯', circle.cSharpGSharp),
        ('G♯ – E♭', circle.gSharpEFlat),
        ('E♭ – B♭', circle.eFlatBFlat),
        ('B♭ – F', circle.bFlatF),
        (l10n?.closingFifthFC ?? 'F – C (closing)', circle.fc),
      ]);
    } else if (chain != null) {
      for (var i = 0; i < chain.fifths.length; i++) {
        rows.add((
          l10n?.fifthIndex(i + 1) ?? 'Fifth ${i + 1}',
          chain.fifths[i],
        ));
      }
      rows.add((
        l10n?.closingGap ?? 'Closing gap',
        chain.getClosingCircleCorrection(),
      ));
    }

    return Table(
      border: TableBorder.all(
        color: theme.colorScheme.outlineVariant,
        width: 1,
        borderRadius: BorderRadius.circular(4),
      ),
      columnWidths: const {
        0: FlexColumnWidth(2),
        1: FlexColumnWidth(2),
        2: FlexColumnWidth(1.5),
      },
      children: [
        TableRow(
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.all(6.0),
              child: Text(
                l10n?.fifthColumn ?? 'Fifth',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(6.0),
              child: Text(
                l10n?.modificationColumn ?? 'Modification',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(6.0),
              child: Text(
                l10n?.offsetColumn ?? 'Offset',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        for (final row in rows)
          TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.all(6.0),
                child: Text(row.$1, style: const TextStyle(fontSize: 12)),
              ),
              Padding(
                padding: const EdgeInsets.all(6.0),
                child: Text(
                  row.$2.toHumanReadable(),
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(6.0),
                child: Text(
                  '${row.$2.cents >= 0 ? '+' : ''}${row.$2.cents.toStringAsFixed(2)} ¢',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
      ],
    );
  }
}
