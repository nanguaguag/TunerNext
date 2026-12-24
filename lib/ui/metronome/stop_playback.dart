// Adapted from Metronome StopPlaybackEffectDialog and WidgetStopPlayback (GPL-3.0).
import 'package:flutter/material.dart';

import '../../domain/metronome/stop_playback.dart';
import '../../l10n/app_localizations.dart';
import '../../state/metronome_controller.dart';
import 'cycle_dialog.dart';
import 'effect_card.dart';
import 'metro_dialog.dart';

Future<void> editStopDialog(
  BuildContext context,
  MetronomeController controller, [
  StopPanel? panel,
]) async {
  final l = AppLocalizations.of(context)!;
  final cycles = await showMetroDialog<int>(
    context: context,
    builder: (ctx) => CycleDialog(
      keyPrefix: 'stop',
      icon: 'ic_stop',
      title: l.metroStopPlayback,
      label: l.metroCyclesUntilStop,
      initial: panel?.effect.cycles ?? StopPlayback.defaultCycles,
      maxCycles: StopPlayback.maxCycles,
      autofocus: true,
      onConfirm: (value) => Navigator.pop(ctx, value),
    ),
  );
  if (!context.mounted || cycles == null) return;
  if (panel == null) {
    controller.addStop(cycles: cycles);
  } else {
    controller.editStop(panel, cycles: cycles);
  }
}

class StopPlaybackCard extends StatelessWidget {
  const StopPlaybackCard({
    super.key,
    required this.controller,
    required this.panel,
    required this.menu,
  });

  final MetronomeController controller;
  final StopPanel panel;
  final Widget menu;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final effect = panel.effect;
    return EffectCard(
      panel: panel,
      menu: menu,
      icon: 'ic_stop',
      title: l.metroStopPlayback,
      enabled: effect.enabled,
      onChanged: (enabled) => controller.editStop(panel, enabled: enabled),
      onTap: () => editStopDialog(context, controller, panel),
      decorateTitle: (label) => CycleCountdown(
        label: label,
        panel: panel,
        position: controller.position,
        remaining: (head) =>
            effect.enabled ? head.stopCountdowns[effect.id] : null,
      ),
      body: controller.collapsed.contains(panel)
          ? null
          : Text(l.metroStopPlaybackAfterNCycles(effect.cycles)),
    );
  }
}
