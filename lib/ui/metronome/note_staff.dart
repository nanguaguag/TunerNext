import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../../audio/metronome_mixer.dart';
import '../../domain/metronome/rhythm.dart';
import '../../l10n/app_localizations.dart';
import 'metro_icon.dart';

/// The selector, preview and editor share the source staff and note artwork.
class NoteStaff extends StatelessWidget {
  const NoteStaff({
    super.key,
    required this.notes,
    required this.columns,
    required this.columnCount,
    this.selected = const {},
    this.onTap,
    this.onLongPress,
    this.onMove,
    this.height = 56,
    this.showTuplets = true,
  });
  final List<RhythmNote> notes;
  final List<int> columns;
  final int columnCount;
  final Set<RhythmNote> selected;
  final ValueChanged<int>? onTap, onLongPress;
  final void Function(RhythmNote note, int to)? onMove;
  final double height;
  final bool showTuplets;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l = AppLocalizations.of(context)!;
    final top = showTuplets ? height * .18 : 0.0;
    return SizedBox(
      height: height + top,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cell = constraints.maxWidth / math.max(columnCount, 1);
          double center(int i) => (columns[i] + .5) * cell;
          final width = math.min(cell, height * .53);
          final target = onTap == null ? width : math.min(cell, 48.0);
          Widget staff(Color color, double staffWidth) => MetroIcon(
            'ic_notelines',
            size: height,
            width: staffWidth,
            color: color,
            fit: BoxFit.fill,
          );
          Widget symbol(int i) {
            final n = notes[i];
            final suffix = n.value == NoteValue.quarter
                ? ''
                : '_${n.value.name}';
            final active = selected.contains(n);
            final color = active ? colors.onPrimary : colors.onSurface;
            final scale = .5 + .5 * n.volume;
            return Semantics(
              label: n.sound.label(l),
              value: showTuplets
                  ? '${n.value.spoken(l, n.tuplet)}, ${l.metroVolumeAndPercent((n.volume * 100).round())}'
                  : null,
              customSemanticsActions: onMove == null
                  ? null
                  : {
                      if (i > 0)
                        CustomSemanticsAction(label: l.metroMoveLeft): () =>
                            onMove!(n, i - 1),
                      if (i + 1 < notes.length)
                        CustomSemanticsAction(label: l.metroMoveRight): () =>
                            onMove!(n, i + 1),
                    },
              selected: active,
              button: onTap != null,
              child: GestureDetector(
                key: ValueKey(n),
                behavior: HitTestBehavior.opaque,
                onTap: onTap == null ? null : () => onTap!(i),
                onLongPress: onLongPress == null ? null : () => onLongPress!(i),
                dragStartBehavior: DragStartBehavior.down,
                onHorizontalDragUpdate: onMove == null
                    ? null
                    : (event) {
                        // The dragged note moves after each reorder. Keep the
                        // pointer in the stationary staff's coordinate system.
                        final staff = context.findRenderObject() as RenderBox;
                        final x = staff.globalToLocal(event.globalPosition).dx;
                        var nearest = i;
                        for (var j = 0; j < notes.length; j++) {
                          if ((center(j) - x).abs() <
                              (center(nearest) - x).abs()) {
                            nearest = j;
                          }
                        }
                        onMove!(n, nearest);
                      },
                child: Center(
                  child: SizedBox(
                    width: width,
                    height: height,
                    child: Material(
                      color: active ? colors.primary : Colors.transparent,
                      borderRadius: BorderRadius.circular(5),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (active)
                            Positioned.fill(child: staff(color, width)),
                          Transform.scale(
                            scale: scale,
                            alignment: Alignment(0, 2 * n.sound.center - 1),
                            child: MetroIcon(
                              'ic_note2_${n.sound.glyph}$suffix',
                              size: height,
                              width: width,
                              color: n.volume == 0
                                  ? color.withValues(alpha: .6)
                                  : color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          return Stack(
            children: [
              Positioned(
                top: top,
                left: 0,
                right: 0,
                child: staff(colors.onSurface, constraints.maxWidth),
              ),
              if (showTuplets)
                for (final group in _tuplets(notes))
                  Positioned(
                    top: 0,
                    height: top,
                    left: center(group.first) - width * .36,
                    width:
                        center(group.last) - center(group.first) + width * .72,
                    child: CustomPaint(
                      painter: _Bracket(
                        group.complete ? colors.onSurface : colors.error,
                        group.type.count,
                      ),
                    ),
                  ),
              for (var i = 0; i < notes.length; i++)
                Positioned(
                  // Only drag reordering needs identity. A read-only rhythm
                  // can repeat the same immutable note in several columns.
                  key: onMove == null ? null : ObjectKey(notes[i]),
                  left: center(i) - target / 2,
                  top: top,
                  width: target,
                  height: height,
                  child: symbol(i),
                ),
            ],
          );
        },
      ),
    );
  }
}

typedef _Group = ({int first, int last, Tuplet type, bool complete});

Iterable<_Group> _tuplets(List<RhythmNote> notes) sync* {
  var start = 0;
  while (start < notes.length) {
    final type = notes[start].tuplet;
    if (type == Tuplet.normal) {
      start++;
      continue;
    }
    var end = start, total = 0, shortest = 60;
    while (end < notes.length && notes[end].tuplet == type) {
      final duration = notes[end].value.ticks;
      final unit = math.min(shortest, duration);
      if (total + duration > type.count * unit) break;
      shortest = unit;
      total += duration;
      end++;
      if (total == type.count * unit) break;
    }
    yield (
      first: start,
      last: end - 1,
      type: type,
      complete: total == type.count * shortest,
    );
    start = end;
  }
}

class _Bracket extends CustomPainter {
  const _Bracket(this.color, this.count);
  final Color color;
  final int count;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.width / 2, y = size.height / 2;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    if (center > 6) {
      canvas.drawPath(
        Path()
          ..moveTo(.5, y + 4)
          ..lineTo(.5, y)
          ..lineTo(center - 5, y)
          ..moveTo(center + 5, y)
          ..lineTo(size.width - .5, y)
          ..lineTo(size.width - .5, y + 4),
        p,
      );
    }
    final text = TextPainter(
      text: TextSpan(
        text: '$count',
        style: TextStyle(fontSize: 11, color: color),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(canvas, Offset(center - text.width / 2, y - text.height / 2));
    text.dispose();
  }

  @override
  bool shouldRepaint(_Bracket oldDelegate) =>
      oldDelegate.color != color || oldDelegate.count != count;
}

class RhythmPreview extends StatelessWidget {
  const RhythmPreview({
    super.key,
    required this.rhythm,
    required this.position,
  });
  final Rhythm rhythm;
  final ValueNotifier<Playhead?> position;
  @override
  Widget build(BuildContext context) {
    final count = rhythm.ticks.length;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = math.max(constraints.maxWidth, count * 26.0);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: width,
            child: Column(
              children: [
                for (var i = 0; i < rhythm.lines.length; i++)
                  NoteStaff(
                    notes: rhythm.lines[i],
                    columns: rhythm.columns[i],
                    columnCount: count,
                    height: 49,
                  ),
                SizedBox(
                  height: 10,
                  width: width,
                  child: ValueListenableBuilder(
                    valueListenable: position,
                    child: MetroIcon(
                      'ic_note_position_indicator',
                      key: const Key('metro-position'),
                      size: 8,
                      width: 12,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    builder: (context, head, marker) {
                      if (head == null || head.column >= count) {
                        return const SizedBox.shrink();
                      }
                      return Stack(
                        children: [
                          Positioned(
                            left: (head.column + .5) * width / count - 6,
                            width: 12,
                            height: 8,
                            child: marker!,
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
