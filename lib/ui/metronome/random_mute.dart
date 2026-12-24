import 'package:flutter/material.dart';

import '../../domain/metronome/random_mute.dart';
import '../../l10n/app_localizations.dart';
import '../../state/metronome_controller.dart';
import 'cycle_dialog.dart';
import 'effect_card.dart';
import 'metro_dialog.dart';
import 'metro_slider.dart';

typedef _MuteSettings = ({int percent, int cycle});

Future<void> editMuteDialog(
  BuildContext context,
  MetronomeController controller, [
  MutePanel? panel,
]) async {
  final settings = await showMetroDialog<_MuteSettings>(
    context: context,
    builder: (_) => _MuteDialog(initial: panel?.effect),
  );
  if (!context.mounted || settings == null) return;
  if (panel == null) {
    controller.addMute(percent: settings.percent, startCycle: settings.cycle);
  } else {
    controller.editMute(
      panel,
      percent: settings.percent,
      startCycle: settings.cycle,
    );
  }
}

class _MuteDialog extends StatefulWidget {
  const _MuteDialog({this.initial});
  final RandomMute? initial;
  @override
  State<_MuteDialog> createState() => _MuteDialogState();
}

class _MuteDialogState extends State<_MuteDialog> {
  late int percent = widget.initial?.percent ?? 50;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return CycleDialog(
      keyPrefix: 'mute',
      icon: 'ic_random_mute',
      title: l.metroRandomMute,
      label: l.metroStartAtNthCycle,
      initial: widget.initial?.startCycle ?? 1,
      maxCycles: RandomMute.maxCycle,
      onConfirm: (cycle) =>
          Navigator.pop(context, (percent: percent, cycle: cycle)),
      controls: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          MetroSlider(
            title: l.metroRandomMute,
            sliderKey: const Key('mute-probability'),
            value: percent.toDouble(),
            max: 100,
            divisions: 20,
            format: (v) => l.percent(v.round()),
            onChanged: (v) => setState(() => percent = v.round()),
          ),
          Text(switch (percent) {
            0 => l.metroNoNotesMuted,
            100 => l.metroNotesAlwaysMuted,
            _ => l.metroProbabilityToBeMuted(percent),
          }),
        ],
      ),
    );
  }
}

class RandomMuteCard extends StatelessWidget {
  const RandomMuteCard({
    super.key,
    required this.controller,
    required this.panel,
    required this.menu,
  });
  final MetronomeController controller;
  final MutePanel panel;
  final Widget menu;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final effect = panel.effect;
    final small = controller.collapsed.contains(panel);
    final title = small
        ? l.metroRandomMuteProbability(effect.percent)
        : l.metroRandomMute;
    return EffectCard(
      panel: panel,
      menu: menu,
      icon: 'ic_random_mute',
      title: title,
      enabled: effect.enabled,
      onChanged: (enabled) => controller.editMute(panel, enabled: enabled),
      onTap: () => editMuteDialog(context, controller, panel),
      decorateTitle: (label) => CycleCountdown(
        label: label,
        panel: panel,
        position: controller.position,
        remaining: (head) =>
            effect.enabled ? head.muteCountdowns[effect.id] : null,
        dotAtZero: true,
      ),
      body: small
          ? null
          : Text(
              '${l.metroProbabilityToBeMuted(effect.percent)}\n${l.metroStartAtNthCycleValue(effect.startCycle)}',
            ),
    );
  }
}
