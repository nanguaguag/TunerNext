import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Modal dialog for modifying or inserting a stretch tuning control point line.
///
/// 1:1 parity with Kotlin `de.moekadu.tuner.ui.stretchtuning.ModifyStretchTuningLineDialog`.
class ModifyStretchTuningLineDialog extends StatefulWidget {
  const ModifyStretchTuningLineDialog({
    super.key,
    required this.initialUnstretchedFrequency,
    required this.initialStretchInCents,
    required this.pointKey,
    this.existingFrequencies = const [],
    required this.onConfirmed,
  });

  final double initialUnstretchedFrequency;
  final double initialStretchInCents;
  final int pointKey;
  final List<double> existingFrequencies;
  final void Function(
    double unstretchedFrequency,
    double stretchInCents,
    int pointKey,
  )
  onConfirmed;

  @override
  State<ModifyStretchTuningLineDialog> createState() =>
      _ModifyStretchTuningLineDialogState();
}

class _ModifyStretchTuningLineDialogState
    extends State<ModifyStretchTuningLineDialog> {
  late final TextEditingController _freqController;
  late final TextEditingController _centsController;
  final _formKey = GlobalKey<FormState>();

  bool _isDuplicateFreq(double f) {
    return widget.existingFrequencies.any((e) => (e - f).abs() < 1e-4);
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      final f = double.tryParse(_freqController.text.trim());
      final s = double.tryParse(_centsController.text.trim());
      if (f != null &&
          s != null &&
          f.isFinite &&
          s.isFinite &&
          f > 0 &&
          f <= 50000.0 &&
          s.abs() <= 1200.0 &&
          !_isDuplicateFreq(f)) {
        widget.onConfirmed(f, s, widget.pointKey);
        Navigator.of(context).pop();
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _freqController = TextEditingController(
      text: widget.initialUnstretchedFrequency.toStringAsFixed(2),
    );
    _centsController = TextEditingController(
      text: widget.initialStretchInCents.toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _freqController.dispose();
    _centsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n?.editStretchPoint ?? 'Edit Stretch Point'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _freqController,
              decoration: InputDecoration(
                labelText: l10n?.frequencyHz ?? 'Frequency (Hz)',
                suffixText: 'Hz',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              autofocus: true,
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return l10n?.frequencyRequired ?? 'Frequency is required';
                }
                final num = double.tryParse(val.trim());
                if (num == null || !num.isFinite || num <= 0) {
                  return l10n?.mustBePositiveNumber ??
                      'Must be a positive number';
                }
                if (num > 50000.0) {
                  return l10n?.mustBeMax50000Hz ?? 'Must be <= 50000 Hz';
                }
                if (_isDuplicateFreq(num)) {
                  return l10n?.frequencyAlreadyExists ??
                      'Frequency already exists';
                }
                return null;
              },
            ),
            const SizedBox(height: 16.0),
            TextFormField(
              controller: _centsController,
              decoration: InputDecoration(
                labelText: l10n?.stretchCents ?? 'Stretch in Cents',
                suffixText: '¢',
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return l10n?.stretchRequired ?? 'Stretch is required';
                }
                final num = double.tryParse(val.trim());
                if (num == null || !num.isFinite) {
                  return l10n?.mustBeValidNumber ?? 'Must be a valid number';
                }
                if (num.abs() > 1200.0) {
                  return l10n?.mustBeBetweenPlusMinus1200 ??
                      'Must be between -1200 and +1200 ¢';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n?.cancel ?? 'Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(l10n?.confirm ?? 'Confirm'),
        ),
      ],
    );
  }
}
