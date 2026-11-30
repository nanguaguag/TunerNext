import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Single row in the temperament editor table representing a pitch step.
///
/// 1:1 parity with Kotlin `de.moekadu.tuner.ui.temperaments.TemperamentTableLine`.
class TemperamentTableLine extends StatefulWidget {
  const TemperamentTableLine({
    super.key,
    required this.index,
    required this.noteName,
    required this.cents,
    this.isOctaveLine = false,
    this.errorMessage,
    required this.onCentsChanged,
    this.onNoteNameChanged,
  });

  final int index;
  final String noteName;
  final double cents;
  final bool isOctaveLine;
  final String? errorMessage;
  final ValueChanged<double> onCentsChanged;
  final ValueChanged<String>? onNoteNameChanged;

  @override
  State<TemperamentTableLine> createState() => _TemperamentTableLineState();
}

class _TemperamentTableLineState extends State<TemperamentTableLine> {
  late final TextEditingController _centsController;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _centsController = TextEditingController(
      text: widget.cents.toStringAsFixed(2),
    );
  }

  @override
  void didUpdateWidget(TemperamentTableLine oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((oldWidget.cents - widget.cents).abs() > 1e-6 && !_focusNode.hasFocus) {
      final parsed = double.tryParse(_centsController.text.trim());
      if (parsed == null || (parsed - widget.cents).abs() > 1e-4) {
        _centsController.text = widget.cents.toStringAsFixed(2);
      }
    }
  }

  @override
  void dispose() {
    _centsController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasError = widget.errorMessage != null;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 2.0),
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
      decoration: BoxDecoration(
        color: hasError
            ? theme.colorScheme.errorContainer.withValues(alpha: 0.25)
            : (widget.isOctaveLine
                  ? theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.4,
                    )
                  : Colors.transparent),
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: Row(
        children: [
          // Index Badge
          SizedBox(
            width: 32.0,
            child: Text(
              '${widget.index}',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.outline,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          // Note Name
          Expanded(
            flex: 3,
            child: InkWell(
              borderRadius: BorderRadius.circular(4.0),
              onTap: widget.onNoteNameChanged != null
                  ? () => _editNoteName(context)
                  : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 4.0,
                  vertical: 6.0,
                ),
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        widget.noteName,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (widget.onNoteNameChanged != null) ...[
                      const SizedBox(width: 4.0),
                      Icon(
                        Icons.edit_outlined,
                        size: 14.0,
                        color: theme.colorScheme.outline,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          // Cents Input
          Expanded(
            flex: 4,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (widget.index == 0)
                  Text(
                    '0.00 ¢',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  )
                else
                  TextFormField(
                    controller: _centsController,
                    focusNode: _focusNode,
                    textAlign: TextAlign.end,
                    decoration: const InputDecoration(
                      suffixText: ' ¢',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 8.0,
                        vertical: 8.0,
                      ),
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (val) {
                      final parsed = double.tryParse(val.trim());
                      if (parsed != null && parsed.isFinite) {
                        widget.onCentsChanged(parsed);
                      }
                    },
                  ),
                if (hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 2.0),
                    child: Text(
                      widget.errorMessage!,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.error,
                        fontSize: 10,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _editNoteName(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => _EditNoteNameDialog(
        index: widget.index,
        initialName: widget.noteName,
        onSave: (text) => widget.onNoteNameChanged?.call(text),
      ),
    );
  }
}

class _EditNoteNameDialog extends StatefulWidget {
  const _EditNoteNameDialog({
    required this.index,
    required this.initialName,
    required this.onSave,
  });

  final int index;
  final String initialName;
  final ValueChanged<String> onSave;

  @override
  State<_EditNoteNameDialog> createState() => _EditNoteNameDialogState();
}

class _EditNoteNameDialogState extends State<_EditNoteNameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(
        l10n?.editNoteIndexName(widget.index) ??
            'Edit Note #${widget.index} Name',
      ),
      content: TextField(
        controller: _controller,
        decoration: InputDecoration(
          labelText: l10n?.noteNameLabel ?? 'Note name',
          border: const OutlineInputBorder(),
        ),
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n?.cancel ?? 'Cancel'),
        ),
        FilledButton(
          onPressed: () {
            final text = _controller.text.trim();
            if (text.isNotEmpty) {
              widget.onSave(text);
            }
            Navigator.of(context).pop();
          },
          child: Text(l10n?.save ?? 'Save'),
        ),
      ],
    );
  }
}
