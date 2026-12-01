import 'package:flutter/material.dart';

/// Uses the same setting presentation from the main screen and settings list.
void openSubSetting(
  BuildContext context, {
  required Widget Function(bool asPage) builder,
}) {
  final platform = Theme.of(context).platform;
  final isDesktop =
      platform == TargetPlatform.macOS ||
      platform == TargetPlatform.windows ||
      platform == TargetPlatform.linux;
  if (isDesktop) {
    showDialog<void>(context: context, builder: (_) => builder(false));
  } else {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => builder(true)));
  }
}
