// Adapted from Metronome ModifySpeedEffectDialog and WidgetModifyBpm (GPL-3.0).
import 'package:flutter/material.dart';

import '../../domain/metronome/rhythm.dart';
import '../../domain/metronome/speed_effect.dart';
import '../../l10n/app_localizations.dart';
import '../../state/metronome_controller.dart';
import 'effect_card.dart';
import 'metro_dialog.dart';
import 'metro_icon.dart';
import 'tempo_dialogs.dart';

typedef _Settings = ({double delta, int every, double limit, bool stopAtLimit});

Future<void> editSpeedDialog(
  BuildContext context,
  MetronomeController controller, [
  SpeedPanel? panel,
]) async {
  final result = await showMetroDialog<_Settings>(
    context: context,
    builder: (_) =>
        _SpeedDialog(tempo: controller.tempo, initial: panel?.effect),
  );
  if (!context.mounted || result == null) return;
  if (panel == null) {
    controller.addSpeed(
      delta: result.delta,
      every: result.every,
      limit: result.limit,
      stopAtLimit: result.stopAtLimit,
    );
  } else {
    controller.editSpeed(
      panel,
      delta: result.delta,
      every: result.every,
      limit: result.limit,
      stopAtLimit: result.stopAtLimit,
    );
  }
}

class _SpeedDialog extends StatefulWidget {
  const _SpeedDialog({required this.tempo, this.initial});
  final Tempo tempo;
  final SpeedEffect? initial;

  @override
  State<_SpeedDialog> createState() => _SpeedDialogState();
}

class _SpeedDialogState extends State<_SpeedDialog> {
  late final delta = TextEditingController(
    text: tempoText(context, widget.initial?.delta ?? widget.tempo.step),
  );
  late final interval = TextEditingController(
    text: '${widget.initial?.every ?? 1}',
  );
  late final limit = TextEditingController(
    text: tempoText(context, widget.initial?.limit ?? widget.tempo.max),
  );
  late bool stop = widget.initial?.stopAtLimit ?? false;

  @override
  void dispose() {
    delta.dispose();
    interval.dispose();
    limit.dispose();
    super.dispose();
  }

  double? _number(String text) {
    final value = double.tryParse(
      text.trim().replaceAll(',', '.').replaceAll('−', '-'),
    );
    return value != null && value.isFinite ? value : null;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final tempo = widget.tempo;
    final change = _number(delta.text);
    final end = _number(limit.text);
    final every = int.tryParse(interval.text, radix: 10);
    final cycleError = every == null || every > SpeedEffect.maxCycles
        ? l.mustBeValidNumber
        : every < 1
        ? l.metroValueMustBeGreaterThanZero
        : null;
    final valid = change != null && end != null && cycleError == null;
    void confirm() {
      if (valid) {
        Navigator.pop(context, (
          delta: change,
          every: every!,
          limit: end,
          stopAtLimit: stop,
        ));
      }
    }

    final size = MediaQuery.sizeOf(context);
    final compact = size.height - MediaQuery.viewInsetsOf(context).bottom < 240;
    final stacked =
        size.width < 360 || MediaQuery.textScalerOf(context).scale(16) > 20;
    final theme = Theme.of(context).textTheme;
    Widget field(
      String key,
      TextEditingController value,
      String label,
      String? error,
    ) => TextField(
      key: Key(key),
      controller: value,
      keyboardType: value == interval
          ? TextInputType.number
          : const TextInputType.numberWithOptions(signed: true, decimal: true),
      textInputAction: TextInputAction.done,
      onChanged: (_) => setState(() {}),
      onSubmitted: (_) => confirm(),
      decoration: InputDecoration(
        filled: true,
        labelText: label,
        errorText: error,
        errorMaxLines: 4,
        suffixText: value == interval ? l.metroCycles : 'bpm',
        suffixStyle: theme.bodySmall,
      ),
    );
    final stepField = field(
      'speed-delta',
      delta,
      l.metroChangeBy,
      change == null ? l.mustBeValidNumber : null,
    );
    final cycleField = field('speed-every', interval, l.metroEvery, cycleError);
    final multiple = (change ?? 0) / tempo.step;
    return AlertDialog(
      scrollable: true,
      insetPadding: compact ? const EdgeInsets.symmetric(horizontal: 24) : null,
      contentPadding: compact ? const EdgeInsets.fromLTRB(24, 16, 24, 8) : null,
      actionsPadding: compact
          ? const EdgeInsets.symmetric(horizontal: 16)
          : null,
      icon: const MetroIcon('ic_ramp'),
      title: Text(l.metroModifyBpm),
      content: SizedBox(
        width: 312,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (stacked) ...[
              stepField,
              const SizedBox(height: 12),
              cycleField,
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: stepField),
                  const SizedBox(width: 12),
                  Expanded(child: cycleField),
                ],
              ),
            const SizedBox(height: 12),
            field(
              'speed-limit',
              limit,
              l.metroStopAt,
              end == null ? l.mustBeValidNumber : null,
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              key: const Key('speed-stop'),
              value: stop,
              onChanged: (value) => setState(() => stop = value!),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: Text(l.metroStopPlaybackAtLimit),
            ),
            AnimatedSize(
              duration: const Duration(milliseconds: 150),
              alignment: Alignment.topLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if ((multiple - multiple.roundToDouble()).abs() > .01)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        l.metroStepWarning(
                          delta.text,
                          tempoText(context, tempo.step),
                        ),
                        style: theme.labelSmall,
                      ),
                    ),
                  if (end != null && (end < tempo.min || end > tempo.max))
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(
                        l.metroLimitWarning(
                          limit.text,
                          tempoText(context, tempo.min),
                          tempoText(context, tempo.max),
                        ),
                        style: theme.labelSmall,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        TextButton(
          key: const Key('speed-confirm'),
          onPressed: valid ? confirm : null,
          child: Text(l.confirm),
        ),
      ],
    );
  }
}

class SpeedEffectCard extends StatelessWidget {
  const SpeedEffectCard({
    super.key,
    required this.controller,
    required this.panel,
    required this.menu,
  });

  final MetronomeController controller;
  final SpeedPanel panel;
  final Widget menu;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final effect = panel.effect;
    final small = controller.collapsed.contains(panel);
    final sign = effect.delta.isNegative ? '' : '+';
    final summary = l.metroModifyBpmSummary(
      effect.every,
      '$sign${tempoText(context, effect.delta)}',
    );
    return EffectCard(
      panel: panel,
      menu: menu,
      icon: 'ic_ramp',
      title: small ? summary : l.metroModifyBpm,
      enabled: effect.enabled,
      onChanged: (enabled) => controller.editSpeed(panel, enabled: enabled),
      onTap: () => editSpeedDialog(context, controller, panel),
      decorateTitle: (label) => ValueListenableBuilder(
        valueListenable: controller.position,
        child: label,
        builder: (context, head, child) {
          final status = head?.speedStates[effect.id];
          if (!effect.enabled || status == null) return child!;
          final colors = Theme.of(context).colorScheme;
          final holding = status.atLimit && status.cycles == null;
          return Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Wrap(
              spacing: 4,
              children: [
                Padding(padding: const EdgeInsets.only(top: 4), child: child),
                Badge(
                  key: Key('${panel.storageKey}-countdown'),
                  backgroundColor: holding ? Colors.transparent : colors.error,
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (status.atLimit)
                        Semantics(
                          label: l.metroLimitReached,
                          child: MetroIcon(
                            'ic_limit_reached',
                            size: 14,
                            color: holding ? colors.error : colors.onError,
                          ),
                        ),
                      if (status.cycles != null)
                        Padding(
                          padding: EdgeInsets.only(
                            left: status.atLimit ? 4 : 0,
                          ),
                          child: Text('${status.cycles}'),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
      body: small
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(summary),
                Text(l.metroModifyBpmLimit(tempoText(context, effect.limit))),
                if (effect.stopAtLimit) Text(l.metroPlaybackStopsAtLimit),
              ],
            ),
    );
  }
}
