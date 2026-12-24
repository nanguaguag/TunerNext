import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import 'metro_icon.dart';

/// Positive cycle or tap count, optionally gated by an auto-start switch.
class CycleDialog extends StatefulWidget {
  const CycleDialog({
    super.key,
    required this.keyPrefix,
    required this.icon,
    required this.title,
    required this.label,
    required this.initial,
    required this.maxCycles,
    required this.onConfirm,
    this.autofocus = false,
    this.showCount = true,
    this.controls,
  });

  final String keyPrefix, icon, title, label;
  final int initial, maxCycles;
  final ValueChanged<int> onConfirm;
  final bool autofocus;
  final bool showCount;
  final Widget? controls;

  @override
  State<CycleDialog> createState() => _CycleDialogState();
}

class _CycleDialogState extends State<CycleDialog> {
  late final cycle = TextEditingController(text: widget.initial.toString());

  @override
  void dispose() {
    cycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final compact =
        MediaQuery.sizeOf(context).height -
            MediaQuery.viewInsetsOf(context).bottom <
        240;
    final value = int.tryParse(cycle.text, radix: 10);
    final error = !widget.showCount
        ? null
        : value == null || value > widget.maxCycles
        ? l.mustBeValidNumber
        : value <= 0
        ? l.metroValueMustBeGreaterThanZero
        : null;
    void confirm() {
      if (error == null) {
        widget.onConfirm(widget.showCount ? value! : widget.initial);
      }
    }

    return AlertDialog(
      scrollable: true,
      insetPadding: compact ? const EdgeInsets.symmetric(horizontal: 24) : null,
      iconPadding: compact ? const EdgeInsets.only(top: 4) : null,
      titleTextStyle: compact ? Theme.of(context).textTheme.titleMedium : null,
      contentPadding: compact ? const EdgeInsets.fromLTRB(24, 4, 24, 0) : null,
      actionsPadding: compact
          ? const EdgeInsets.symmetric(horizontal: 16)
          : null,
      icon: MetroIcon(widget.icon),
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.controls != null) widget.controls!,
          AnimatedSize(
            duration: const Duration(milliseconds: 180),
            alignment: Alignment.topCenter,
            child: !widget.showCount
                ? const SizedBox.shrink()
                : Padding(
                    padding: EdgeInsets.only(
                      top: widget.controls == null ? 0 : 24,
                    ),
                    child: TextField(
                      key: Key('${widget.keyPrefix}-cycle'),
                      autofocus: widget.autofocus,
                      controller: cycle,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => confirm(),
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        filled: true,
                        labelText: widget.label,
                        errorText: error,
                        errorMaxLines: 3,
                        suffixIcon: IconButton(
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).deleteButtonTooltip,
                          icon: const MetroIcon('clear_24px'),
                          onPressed: () => setState(cycle.clear),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        TextButton(
          key: Key('${widget.keyPrefix}-confirm'),
          onPressed: error == null ? confirm : null,
          child: Text(l.confirm),
        ),
      ],
    );
  }
}
