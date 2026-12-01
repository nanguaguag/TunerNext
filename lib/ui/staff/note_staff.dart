// Copyright 2026 Tuner Project Authors. All rights reserved.
// Use of this source code is governed by a GNU-style license that can be
// found in the LICENSE file.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../core/theme/tuner_colors.dart';
import '../../domain/models/musical_note.dart';
import '../../domain/models/note_print_options.dart';
import '../../domain/models/tuning_state.dart';
import '../../l10n/app_localizations.dart';
import 'note_staff_painter.dart';
import 'staff_models.dart';

/// Interactive five-line musical staff widget displaying the target note,
/// live detected pitch, Gonville clefs, key signatures, and accidentals.
class NoteStaff extends StatelessWidget {
  const NoteStaff({
    super.key,
    this.note,
    this.targetNote,
    this.currentNote,
    this.centsDeviation = 0.0,
    this.currentNoteDeviation,
    this.tuningState = TuningState.unknown,
    this.showTargetNote = true,
    this.showCurrentNote = true,
    this.isChromatic = false,
    this.preferFlat = false,
    this.notePrintOptions,
    this.temperamentSize = 12,
    this.staffClef,
    StaffClef? clef,
    this.onStaffClefChanged,
    ValueChanged<StaffClef>? onClefChanged,
    this.keySignature = 0,
    this.onKeySignatureChanged,
    this.onTap,
  }) : _staffClef = staffClef ?? clef ?? StaffClef.grand,
       _onStaffClefChanged = onStaffClefChanged ?? onClefChanged;

  final MusicalNote? note;
  final MusicalNote? targetNote;
  final MusicalNote? currentNote;
  final double centsDeviation;
  final double? currentNoteDeviation;
  final TuningState tuningState;
  final bool showTargetNote;
  final bool showCurrentNote;
  final bool isChromatic;
  final bool preferFlat;
  final NotePrintOptions? notePrintOptions;
  final int temperamentSize;
  final StaffClef? staffClef;
  final StaffClef _staffClef;
  final ValueChanged<StaffClef>? onStaffClefChanged;
  final ValueChanged<StaffClef>? _onStaffClefChanged;
  final int keySignature;
  final ValueChanged<int>? onKeySignatureChanged;
  final VoidCallback? onTap;

  StaffClef get activeStaffClef => _staffClef;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tunerColors = TunerColors.of(context);
    final l10n = AppLocalizations.of(context);
    final target = targetNote ?? (currentNote == null ? note : null);
    final current = currentNote;
    final effectiveKeySignature = temperamentSize == 12 ? keySignature : null;
    String formatted(MusicalNote value) {
      final spelled = spellNote(
        value,
        preferFlat: preferFlat,
        keySignature: effectiveKeySignature,
      ).note;
      return notePrintOptions?.formatNote(spelled, preserveSpelling: true) ??
          spelled.name;
    }

    final semanticsParts = <String>[];
    if (showTargetNote && !isChromatic && target != null) {
      semanticsParts.add(
        '${l10n?.staffTargetShort ?? 'Target'}: ${formatted(target)}',
      );
    }
    if (showCurrentNote && current != null) {
      final deviation = currentNoteDeviation ?? centsDeviation;
      final sign = deviation > 0 ? '+' : '';
      semanticsParts.add(
        '${l10n?.staffCurrentShort ?? 'Current'}: ${formatted(current)}, '
        '${l10n?.staffDeviationShort ?? 'Deviation'}: '
        '$sign${deviation.toStringAsFixed(1)}¢',
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          Semantics(
            label: semanticsParts.join(', '),
            child: CustomPaint(
              size: Size.infinite,
              painter: NoteStaffPainter(
                note: note,
                targetNote: targetNote,
                currentNote: currentNote,
                centsDeviation: centsDeviation,
                currentNoteDeviation: currentNoteDeviation,
                tuningState: tuningState,
                showTargetNote: showTargetNote,
                showCurrentNote: showCurrentNote,
                isChromatic: isChromatic,
                preferFlat: preferFlat,
                notePrintOptions: notePrintOptions,
                temperamentSize: temperamentSize,
                staffClef: _staffClef,
                keySignature: keySignature,
                staffColor: theme.colorScheme.onSurface,
                inTuneColor: tunerColors.positive,
                outOfTuneColor: tunerColors.negative,
                unknownTuningColor: theme.colorScheme.primary,
                borderColor: theme.colorScheme.outlineVariant,
                targetLabel: l10n?.staffTargetShort ?? 'Target',
                textScaler: MediaQuery.textScalerOf(context),
                textDirection: Directionality.of(context),
              ),
            ),
          ),

          // Top right: Key signature control buttons (standard 12-tone temperaments only)
          if (onKeySignatureChanged != null && temperamentSize == 12)
            Positioned(
              top: 6,
              right: 6,
              child: Builder(
                builder: (context) {
                  final l10n = AppLocalizations.of(context);
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _KeySignatureButton(
                        symbol: '♭',
                        tooltip:
                            l10n?.keySignatureFlat ?? 'Add flat / remove sharp',
                        enabled: keySignature > -maxKeySignature,
                        onPressed: () =>
                            onKeySignatureChanged!(keySignature - 1),
                      ),
                      const SizedBox(width: 4),
                      _KeySignatureButton(
                        symbol: '♯',
                        tooltip:
                            l10n?.keySignatureSharp ??
                            'Add sharp / remove flat',
                        enabled: keySignature < maxKeySignature,
                        onPressed: () =>
                            onKeySignatureChanged!(keySignature + 1),
                      ),
                    ],
                  );
                },
              ),
            ),

          // Bottom right: Clef selector popup menu
          if (_onStaffClefChanged != null)
            Positioned(
              bottom: 6,
              right: 6,
              child: _ClefSelectorButton(
                currentClef: _staffClef,
                onSelected: _onStaffClefChanged,
              ),
            ),
        ],
      ),
    );
  }
}

class _KeySignatureButton extends StatelessWidget {
  const _KeySignatureButton({
    required this.symbol,
    required this.tooltip,
    required this.enabled,
    required this.onPressed,
  });

  final String symbol;
  final String tooltip;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: 32,
      height: 32,
      child: IconButton.filledTonal(
        padding: EdgeInsets.zero,
        iconSize: 18,
        tooltip: tooltip,
        onPressed: enabled ? onPressed : null,
        style: IconButton.styleFrom(
          backgroundColor: enabled
              ? theme.colorScheme.surfaceContainerHighest
              : theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.38,
                ),
        ),
        icon: Text(
          symbol,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: enabled
                ? theme.colorScheme.onSurfaceVariant
                : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.38),
          ),
        ),
      ),
    );
  }
}

class _ClefSelectorButton extends StatelessWidget {
  const _ClefSelectorButton({
    required this.currentClef,
    required this.onSelected,
  });

  final StaffClef currentClef;
  final ValueChanged<StaffClef> onSelected;

  String _localizedClef(StaffClef clef, AppLocalizations? l10n) {
    return switch (clef) {
      StaffClef.grand => l10n?.staffClefGrand ?? clef.displayName,
      StaffClef.treble => l10n?.staffClefTreble ?? clef.displayName,
      StaffClef.tenor => l10n?.staffClefTenor ?? clef.displayName,
      StaffClef.bass => l10n?.staffClefBass ?? clef.displayName,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return PopupMenuButton<StaffClef>(
      initialValue: currentClef,
      tooltip: l10n?.selectClef ?? 'Select clef',
      onSelected: onSelected,
      icon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _ClefVectorIcon(
              clef: currentClef,
              color: theme.colorScheme.onSurfaceVariant,
              size: 18,
            ),
            const SizedBox(width: 4),
            Text(
              _localizedClef(currentClef, l10n),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      itemBuilder: (context) => StaffClef.values.map((clef) {
        return PopupMenuItem<StaffClef>(
          value: clef,
          child: Row(
            children: [
              _ClefVectorIcon(
                clef: clef,
                color: clef == currentClef
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurfaceVariant,
                size: 20,
              ),
              const SizedBox(width: 10),
              Text(_localizedClef(clef, l10n)),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _ClefVectorIcon extends StatelessWidget {
  const _ClefVectorIcon({
    required this.clef,
    required this.color,
    this.size = 18.0,
  });

  final StaffClef clef;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _ClefVectorIconPainter(clef: clef, color: color),
      ),
    );
  }
}

class _ClefVectorIconPainter extends CustomPainter {
  const _ClefVectorIconPainter({required this.clef, required this.color});

  final StaffClef clef;
  final Color color;

  void _drawSingleClef(
    Canvas canvas,
    ClefGlyph glyph,
    Rect targetRect,
    Paint paint,
  ) {
    final isTreble = glyph == ClefGlyph.treble;
    final path = isTreble
        ? NoteStaffPainter.cachedTrebleClefPath
        : NoteStaffPainter.cachedBassClefPath;
    final srcWidth = isTreble ? trebleClefWidth : bassClefWidth;
    final srcTop = isTreble ? trebleClefTop : bassClefTop;
    final srcBottom = isTreble ? trebleClefBottom : bassClefBottom;
    final srcHeight = srcBottom - srcTop;

    final scale = math.min(
      targetRect.width / srcWidth,
      targetRect.height / srcHeight,
    );
    final dx = targetRect.left + (targetRect.width - srcWidth * scale) * 0.5;
    final dy =
        targetRect.top +
        (targetRect.height - srcHeight * scale) * 0.5 -
        srcTop * scale;

    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale, scale);
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    switch (clef) {
      case StaffClef.treble:
        _drawSingleClef(canvas, ClefGlyph.treble, Offset.zero & size, paint);
        break;
      case StaffClef.bass:
        _drawSingleClef(canvas, ClefGlyph.bass, Offset.zero & size, paint);
        break;
      case StaffClef.tenor:
        _drawSingleClef(
          canvas,
          ClefGlyph.treble,
          Rect.fromLTWH(0, 0, size.width, size.height * 0.78),
          paint,
        );
        final tp = TextPainter(
          text: TextSpan(
            text: '8',
            style: TextStyle(
              color: color,
              fontSize: math.max(7.0, size.height * 0.28),
              fontWeight: FontWeight.bold,
              fontStyle: FontStyle.italic,
              height: 1.0,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(
          canvas,
          Offset((size.width - tp.width) * 0.5, size.height - tp.height),
        );
        break;
      case StaffClef.grand:
        _drawSingleClef(
          canvas,
          ClefGlyph.treble,
          Rect.fromLTWH(0, 0, size.width, size.height * 0.54),
          paint,
        );
        _drawSingleClef(
          canvas,
          ClefGlyph.bass,
          Rect.fromLTWH(0, size.height * 0.56, size.width, size.height * 0.42),
          paint,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _ClefVectorIconPainter oldDelegate) {
    return oldDelegate.clef != clef || oldDelegate.color != color;
  }
}
