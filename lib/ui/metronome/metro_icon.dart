import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../domain/metronome/rhythm.dart';
import '../../l10n/app_localizations.dart';

String metroMenuTooltip(BuildContext context, String target) =>
    '${MaterialLocalizations.of(context).showMenuTooltip} · $target';

class MetroIcon extends StatelessWidget {
  const MetroIcon(
    this.name, {
    super.key,
    this.size = 24,
    this.width,
    this.color,
    this.fit = BoxFit.contain,
  });
  final String name;
  final double size;
  final double? width;
  final Color? color;
  final BoxFit fit;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/metronome/icons/$name.svg',
    height: size,
    width: width ?? size,
    fit: fit,
    colorFilter: ColorFilter.mode(
      color ??
          IconTheme.of(context).color ??
          Theme.of(context).colorScheme.onSurface,
      BlendMode.srcIn,
    ),
  );
}

extension NoteLabel on NoteValue {
  String label(AppLocalizations l) => switch (this) {
    NoteValue.quarter => l.metroQuarter,
    NoteValue.eighth => l.metroEighth,
    NoteValue.sixteenth => l.metroSixteenth,
  };
  String get icon => 'ic_note_duration_$name';

  String spoken(AppLocalizations l, Tuplet tuplet) =>
      tuplet == Tuplet.normal ? label(l) : '${label(l)} × ${tuplet.count}';
}

extension DrumLabel on Drum {
  String label(AppLocalizations l) => switch (this) {
    Drum.bass => l.metroBaseDrum,
    Drum.snare => l.metroSnare,
    Drum.sticks => l.metroSticks,
    Drum.woodblock => l.metroWoodblock,
    Drum.claves => l.metroClaves,
    Drum.hihat => l.metroHihat,
    Drum.rest => l.metroNoteRest,
  };
}

class BeatIcon extends StatelessWidget {
  const BeatIcon(this.value, this.tuplet, {super.key, required this.size});
  final NoteValue value;
  final Tuplet tuplet;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      MetroIcon(value.icon, size: size),
      if (tuplet != Tuplet.normal)
        Text('${tuplet.count}', style: Theme.of(context).textTheme.labelSmall),
    ],
  );
}
