import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/metronome/rhythm.dart';
import '../../l10n/app_localizations.dart';
import '../../state/metronome_controller.dart';
import 'metro_dialog.dart';
import 'metro_icon.dart';
import 'metro_slider.dart';

String tempoText(BuildContext context, double value, [double? step]) {
  final digits = switch (step) {
    .125 => 3,
    .25 => 2,
    .5 => 1,
    _ => 0,
  };
  final format =
      NumberFormat.decimalPattern(Localizations.localeOf(context).languageCode)
        ..turnOffGrouping()
        ..minimumFractionDigits = digits
        ..maximumFractionDigits = step == null || value.remainder(step) != 0
            ? 4
            : digits;
  return format.format(value);
}

Future<void> showBeatNote(
  BuildContext context,
  MetronomeController controller,
) async {
  final l = AppLocalizations.of(context)!;
  final value = await showMetroDialog<NoteValue>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final note in NoteValue.values.reversed)
            MetroIcon(note.icon, size: 32, width: 22),
        ],
      ),
      title: Text(l.metroBeatNote),
      scrollable: true,
      content: RadioGroup<NoteValue>(
        groupValue: controller.tempo.beatTuplet == Tuplet.normal
            ? controller.tempo.beat
            : null,
        onChanged: (note) => Navigator.pop(ctx, note),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final note in NoteValue.values.reversed)
              RadioListTile<NoteValue>(
                value: note,
                minTileHeight: 48,
                contentPadding: EdgeInsets.zero,
                title: Row(
                  children: [
                    MetroIcon(note.icon, size: 32),
                    const SizedBox(width: 16),
                    Flexible(
                      child: Text(
                        note.label(l),
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
      ],
    ),
  );
  if (value != null) controller.setTempo(controller.tempo.change(beat: value));
}

Future<void> showTickStyle(
  BuildContext context,
  MetronomeController controller, {
  bool scenes = false,
}) async {
  final l = AppLocalizations.of(context)!;
  final titles = [l.metroOff, l.metroAlternate, l.metroBounce, l.metroBlink];
  final value = await showMetroDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const MetroIcon('ic_flash'),
      title: Text(l.metroTickVisualization),
      scrollable: true,
      content: RadioGroup<String>(
        groupValue: scenes
            ? controller.sceneStyle?.name ?? 'follow'
            : controller.style.name,
        onChanged: (style) => Navigator.pop(ctx, style),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (scenes) ...[
              RadioListTile<String>(
                value: 'follow',
                contentPadding: EdgeInsets.zero,
                title: Text(l.metroFollowTheme),
              ),
              const Divider(height: 17),
            ],
            for (final style in TickStyle.values)
              RadioListTile<String>(
                value: style.name,
                contentPadding: EdgeInsets.zero,
                title: Text(titles[style.index]),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
      ],
    ),
  );
  if (value == null || !context.mounted) return;
  if (scenes) {
    controller.setSceneStyle(
      value == 'follow' ? null : TickStyle.values.byName(value),
    );
  } else {
    controller.setStyle(TickStyle.values.byName(value));
  }
}

Future<void> showSensitivity(
  BuildContext context,
  MetronomeController controller,
) async {
  final l = AppLocalizations.of(context)!;
  var steps = controller.sensitivity;
  final value = await showMetroDialog<int>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, refresh) => AlertDialog(
        icon: const MetroIcon('ic_sensitivity'),
        title: Text(
          l.metroSpeedChangingSensitivity,
          textAlign: TextAlign.start,
        ),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MetroSlider(
              title: l.metroSpeedChangingSensitivity,
              format: (v) => l.metroStepsPerCm(v.round()),
              value: steps.toDouble(),
              min: 1,
              max: 10,
              divisions: 9,
              onChanged: (v) => refresh(() => steps = v.round()),
            ),
            Text(l.metroStepsPerCm(steps)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, steps),
            child: Text(l.confirm),
          ),
        ],
      ),
    ),
  );
  if (value != null) controller.setSensitivity(value);
}

Future<void> showBpmDialog(
  BuildContext context,
  MetronomeController controller, {
  bool limits = false,
}) async {
  final updated = await showMetroDialog<Tempo>(
    context: context,
    builder: (_) => _BpmDialog(tempo: controller.tempo, limits: limits),
  );
  if (updated == null) return;
  // A speed effect may have advanced while the range dialog was open.
  controller.setTempo(
    limits
        ? controller.tempo.change(min: updated.min, max: updated.max)
        : updated,
  );
}

class _BpmDialog extends StatefulWidget {
  const _BpmDialog({required this.tempo, required this.limits});
  final Tempo tempo;
  final bool limits;
  @override
  State<_BpmDialog> createState() => _BpmDialogState();
}

class _BpmDialogState extends State<_BpmDialog> {
  late final first = TextEditingController(
    text: widget.limits
        ? tempoText(context, widget.tempo.min)
        : tempoText(context, widget.tempo.bpm, widget.tempo.step),
  );
  late final second = TextEditingController(
    text: tempoText(context, widget.tempo.max),
  );

  @override
  void dispose() {
    first.dispose();
    if (widget.limits) second.dispose();
    super.dispose();
  }

  double? _parse(TextEditingController c) {
    final n = double.tryParse(c.text.trim().replaceAll(',', '.'));
    return n != null && n.isFinite ? n : null;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final limits = widget.limits;
    final a = _parse(first), b = limits ? _parse(second) : null;
    String? error(double? value) {
      if (value == null) return l.mustBeValidNumber;
      if (limits && (value < 1 || value > 1000)) {
        return l.mustBeBetweenRange(1, 1000);
      }
      return null;
    }

    final endError = limits && a != null && b != null && b < a
        ? l.decreasingValueError
        : error(b);
    final valid = error(a) == null && (!limits || endError == null);
    void confirm() {
      if (valid) {
        Navigator.pop(
          context,
          limits
              ? widget.tempo.change(min: a, max: b)
              : widget.tempo.change(bpm: a),
        );
      }
    }

    Widget field(TextEditingController c, String? label, String? message) =>
        TextField(
          controller: c,
          autofocus: !limits,
          onChanged: (_) => setState(() {}),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => confirm(),
          decoration: InputDecoration(
            labelText: label,
            errorText: message,
            suffixText: 'bpm',
            filled: true,
            suffixIcon: IconButton(
              icon: const MetroIcon('clear_24px'),
              tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
              onPressed: () => setState(c.clear),
            ),
          ),
        );
    final compact =
        MediaQuery.sizeOf(context).height -
            MediaQuery.viewInsetsOf(context).bottom <
        240;
    return AlertDialog(
      scrollable: true,
      iconPadding: compact ? const EdgeInsets.only(top: 4) : null,
      titleTextStyle: compact ? Theme.of(context).textTheme.titleMedium : null,
      contentPadding: compact ? const EdgeInsets.fromLTRB(24, 4, 24, 0) : null,
      actionsPadding: compact
          ? const EdgeInsets.symmetric(horizontal: 16)
          : null,
      icon: MetroIcon(limits ? 'ic_minmax' : 'ic_bpm'),
      title: Text(limits ? l.metroSpeedLimits : l.metroBeatsPerMinute),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          field(first, limits ? l.metroMinimumSpeed : null, error(a)),
          if (limits) ...[
            const SizedBox(height: 16),
            field(second, l.metroMaximumSpeed, endError),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        TextButton(onPressed: valid ? confirm : null, child: Text(l.confirm)),
      ],
    );
  }
}
