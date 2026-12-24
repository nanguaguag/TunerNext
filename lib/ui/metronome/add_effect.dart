import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../state/metronome_controller.dart';
import 'metro_dialog.dart';
import 'metro_icon.dart';
import 'random_mute.dart';
import 'speed_effect.dart';
import 'stop_playback.dart';
import 'stopwatch_effect.dart';

enum _EffectKind { randomMute, volume, speed, stop, tapIn, stopwatch }

class AddEffectButton extends StatelessWidget {
  const AddEffectButton({super.key, required this.controller});
  final MetronomeController controller;

  Future<void> _choose(BuildContext context) async {
    final l = AppLocalizations.of(context)!;
    final selected = await showMetroDialog<_EffectKind>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const MetroIcon('ic_widget'),
        title: Text(l.metroAddEffect),
        scrollable: true,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('add-random-mute'),
              leading: const MetroIcon('ic_random_mute'),
              title: Text(l.metroRandomMute),
              onTap: () => Navigator.pop(ctx, _EffectKind.randomMute),
            ),
            ListTile(
              key: const Key('add-volume'),
              leading: const MetroIcon('ic_volume_up'),
              title: Text(l.metroVolume),
              onTap: () => Navigator.pop(ctx, _EffectKind.volume),
            ),
            ListTile(
              key: const Key('add-speed-effect'),
              leading: const MetroIcon('ic_ramp'),
              title: Text(l.metroModifyBpm),
              onTap: () => Navigator.pop(ctx, _EffectKind.speed),
            ),
            ListTile(
              key: const Key('add-stop-playback'),
              leading: const MetroIcon('ic_stop'),
              title: Text(l.metroStopPlayback),
              onTap: () => Navigator.pop(ctx, _EffectKind.stop),
            ),
            ListTile(
              key: const Key('add-tap-in'),
              leading: const MetroIcon('touch_triple_24px'),
              title: Text(l.metroTapIn),
              onTap: () => Navigator.pop(ctx, _EffectKind.tapIn),
            ),
            ListTile(
              key: const Key('add-stopwatch'),
              leading: const MetroIcon('timer_24px'),
              title: Text(l.metroStopwatch),
              onTap: () => Navigator.pop(ctx, _EffectKind.stopwatch),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l.cancel),
          ),
        ],
      ),
    );
    if (!context.mounted || selected == null) return;
    switch (selected) {
      case _EffectKind.randomMute:
        await editMuteDialog(context, controller);
      case _EffectKind.volume:
        controller.addVolume();
      case _EffectKind.speed:
        await editSpeedDialog(context, controller);
      case _EffectKind.stop:
        await editStopDialog(context, controller);
      case _EffectKind.tapIn:
        controller.addTapIn();
      case _EffectKind.stopwatch:
        await editStopwatchDialog(context, controller);
    }
  }

  @override
  Widget build(BuildContext context) => TextButton.icon(
    key: const Key('add-effect'),
    style: TextButton.styleFrom(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      minimumSize: const Size.fromHeight(64),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    onPressed: () => _choose(context),
    icon: const MetroIcon('add_24px'),
    label: Text(AppLocalizations.of(context)!.metroAddEffect),
  );
}
