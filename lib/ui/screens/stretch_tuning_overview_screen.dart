import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/share/share_helper.dart';
import '../../domain/stretch_tuning/predefined_stretch_tunings.dart';
import '../../domain/stretch_tuning/stretch_tuning.dart';
import '../../domain/stretch_tuning/stretch_tuning_io.dart';
import '../../l10n/app_localizations.dart';
import 'stretch_tuning_editor_screen.dart';

/// Screen listing available stretch tunings (Predefined and Custom) with selection and editing.
///
/// 1:1 parity with Kotlin `de.moekadu.tuner.ui.screens.StretchTuningOverview`.
class StretchTuningOverviewScreen extends StatefulWidget {
  const StretchTuningOverviewScreen({
    super.key,
    this.selectedStretchTuningId,
    this.customStretchTunings = const [],
    this.onSelectStretchTuning,
    this.onCustomStretchTuningsChanged,
  });

  final int? selectedStretchTuningId;
  final List<StretchTuning> customStretchTunings;
  final ValueChanged<StretchTuning>? onSelectStretchTuning;
  final ValueChanged<List<StretchTuning>>? onCustomStretchTuningsChanged;

  @override
  State<StretchTuningOverviewScreen> createState() =>
      _StretchTuningOverviewScreenState();
}

class _StretchTuningOverviewScreenState
    extends State<StretchTuningOverviewScreen> {
  late List<StretchTuning> _customTunings;
  int? _selectedId;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _customTunings = List<StretchTuning>.from(widget.customStretchTunings);
    _selectedId =
        widget.selectedStretchTuningId ?? PredefinedStretchTunings.idNoStretch;
  }

  @override
  void didUpdateWidget(StretchTuningOverviewScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.customStretchTunings != oldWidget.customStretchTunings) {
      _customTunings = List<StretchTuning>.from(widget.customStretchTunings);
    }
    if (widget.selectedStretchTuningId != oldWidget.selectedStretchTuningId &&
        widget.selectedStretchTuningId != null) {
      _selectedId = widget.selectedStretchTuningId;
    }
  }

  List<StretchTuning> get _predefinedTunings => [
    PredefinedStretchTunings.noStretch(),
    PredefinedStretchTunings.railsback(),
  ];

  void _onAddNew() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => StretchTuningEditorScreen(
          initialStretchTuning: StretchTuning(
            name: 'New Stretch Tuning',
            description: '',
            unstretchedFrequencies: [110.0, 220.0, 440.0, 880.0, 1760.0],
            stretchInCents: [-5.0, -2.0, 0.0, 3.0, 8.0],
            stableId: DateTime.now().millisecondsSinceEpoch,
          ),
          onSave: (newTuning) {
            setState(() {
              _customTunings.add(newTuning);
              _selectedId = newTuning.stableId;
            });
            widget.onCustomStretchTuningsChanged?.call(_customTunings);
            widget.onSelectStretchTuning?.call(newTuning);
          },
        ),
      ),
    );
  }

  void _onEdit(StretchTuning tuning) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => StretchTuningEditorScreen(
          initialStretchTuning: tuning,
          onSave: (updated) {
            setState(() {
              final idx = _customTunings.indexWhere(
                (t) => t.stableId == tuning.stableId,
              );
              if (idx >= 0) {
                _customTunings[idx] = updated;
              }
              if (_selectedId == tuning.stableId) {
                _selectedId = updated.stableId;
              }
            });
            widget.onCustomStretchTuningsChanged?.call(_customTunings);
            if (_selectedId == updated.stableId) {
              widget.onSelectStretchTuning?.call(updated);
            }
          },
        ),
      ),
    );
  }

  void _onDelete(StretchTuning tuning) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n?.deleteStretchTuning ?? 'Delete Stretch Tuning'),
        content: Text(
          l10n?.deleteStretchTuningConfirm(tuning.name) ??
              'Are you sure you want to delete "${tuning.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n?.cancel ?? 'Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              final wasSelected = _selectedId == tuning.stableId;
              setState(() {
                _customTunings.removeWhere(
                  (t) => t.stableId == tuning.stableId,
                );
                if (wasSelected) {
                  _selectedId = PredefinedStretchTunings.idNoStretch;
                }
              });
              widget.onCustomStretchTuningsChanged?.call(_customTunings);
              if (wasSelected) {
                widget.onSelectStretchTuning?.call(
                  PredefinedStretchTunings.noStretch(),
                );
              }
            },
            child: Text(l10n?.delete ?? 'Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _importStretchTunings() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['st', 'txt'],
      );
      if (files.isEmpty || files.first.path == null) return;
      final content = await File(files.first.path!).readAsString();
      if (content.trim().isEmpty) return;

      final parsed = StretchTuningIO.parseStretchTunings(content);
      if (!parsed.isOk || parsed.stretchTunings.isEmpty) {
        if (!mounted) return;
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              parsed.errors.isNotEmpty
                  ? parsed.errors.first
                  : (l10n?.invalidStretchTuningFile ??
                        'Invalid stretch tuning file.'),
            ),
          ),
        );
        return;
      }

      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      final baseId = DateTime.now().millisecondsSinceEpoch;
      final imported = List<StretchTuning>.generate(
        parsed.stretchTunings.length,
        (i) {
          final st = parsed.stretchTunings[i];
          return StretchTuning(
            name: st.name.isNotEmpty
                ? st.name
                : (l10n?.importedStretchName(i + 1) ??
                      'Imported Stretch ${i + 1}'),
            description: st.description,
            unstretchedFrequencies: st.unstretchedFrequencies,
            stretchInCents: st.stretchInCents,
            keys: st.keys,
            stableId: st.stableId != StretchTuning.noStableId
                ? st.stableId
                : baseId + i,
          );
        },
      );

      setState(() {
        _customTunings.addAll(imported);
      });
      widget.onCustomStretchTuningsChanged?.call(_customTunings);
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.failedToImportStretchTunings('$e') ??
                'Failed to import stretch tunings: $e',
          ),
        ),
      );
    }
  }

  Future<void> _exportStretchTunings() async {
    if (_customTunings.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    try {
      final serialized = StretchTuningIO.stretchTuningsToString(
        _customTunings,
        includeStableId: true,
      );
      await FilePicker.saveFile(
        fileName: 'stretch_tunings.st',
        bytes: Uint8List.fromList(utf8.encode(serialized)),
        mimeType: 'text/plain',
        dialogTitle:
            l10n?.exportCustomStretchTunings ?? 'Export Custom Stretch Tunings',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.failedToExportStretchTunings('$e') ??
                'Failed to export stretch tunings: $e',
          ),
        ),
      );
    }
  }

  Future<void> _shareStretchTunings() async {
    if (_customTunings.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final serialized = StretchTuningIO.stretchTuningsToString(
      _customTunings,
      includeStableId: true,
    );
    final result = await ShareHelper.shareText(
      content: serialized,
      fileName: 'stretch_tunings.st',
      mimeType: 'text/plain',
      subject: l10n?.stretchTuning ?? 'Stretch Tuning',
    );
    if (!mounted) return;
    if (result.status == ShareStatus.savedFallback) {
      final file =
          result.savedUri?.pathSegments.lastOrNull?.split('/').last ??
          result.fileName ??
          'stretch_tunings.st';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.databaseNumSaved(_customTunings.length, file) ??
                'Saved ${_customTunings.length} items to $file',
          ),
        ),
      );
      return;
    }
    if (result.status != ShareStatus.failed) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n?.failedToShare(result.errorMessage ?? '') ??
              'Failed to share: ${result.errorMessage ?? ''}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    final filteredPredefined = _predefinedTunings.where((t) {
      if (_searchQuery.isEmpty) return true;
      final name = _localizedTuningName(t, l10n);
      return name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    final filteredCustom = _customTunings.where((t) {
      if (_searchQuery.isEmpty) return true;
      return t.name.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n?.stretchTuning ?? 'Stretch Tuning'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_open_outlined),
            tooltip: l10n?.importStretchTunings ?? 'Import stretch tunings',
            onPressed: _importStretchTunings,
          ),
          if (_customTunings.isNotEmpty) ...[
            IconButton(
              icon: const Icon(Icons.save_alt),
              tooltip:
                  l10n?.exportCustomStretchTunings ??
                  'Export custom stretch tunings',
              onPressed: _exportStretchTunings,
            ),
            IconButton(
              icon: const Icon(Icons.share_outlined),
              tooltip: l10n?.shareFile ?? 'Share',
              onPressed: _shareStretchTunings,
            ),
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n?.createNewStretchTuning ?? 'Create new stretch tuning',
        onPressed: _onAddNew,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText:
                    l10n?.searchStretchTuningsHint ??
                    'Search stretch tunings...',
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              onChanged: (val) => setState(() => _searchQuery = val.trim()),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 80.0),
              children: [
                if (filteredPredefined.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16.0, 12.0, 16.0, 4.0),
                    child: Text(
                      l10n?.predefinedSection ?? 'PREDEFINED',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ...filteredPredefined.map(
                    (t) => _buildTuningTile(t, isCustom: false),
                  ),
                ],
                if (filteredCustom.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 4.0),
                    child: Text(
                      l10n?.customSection ?? 'CUSTOM',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ...filteredCustom.map(
                    (t) => _buildTuningTile(t, isCustom: true),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _localizedTuningName(StretchTuning t, AppLocalizations? l10n) {
    if (t.stableId == PredefinedStretchTunings.idNoStretch) {
      return l10n?.noStretchTuning ?? t.name;
    }
    if (t.stableId == PredefinedStretchTunings.idRailsback) {
      return l10n?.railsback ?? t.name;
    }
    return t.name;
  }

  String _localizedTuningDescription(StretchTuning t, AppLocalizations? l10n) {
    if (t.stableId == PredefinedStretchTunings.idNoStretch) {
      return l10n?.stretchTuningOff ?? t.description;
    }
    if (t.stableId == PredefinedStretchTunings.idRailsback) {
      return l10n?.railsbackDescription ?? t.description;
    }
    return t.description;
  }

  Widget _buildTuningTile(StretchTuning tuning, {required bool isCustom}) {
    final isSelected = tuning.stableId == _selectedId;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final displayName = _localizedTuningName(tuning, l10n);
    final displayDesc = _localizedTuningDescription(tuning, l10n);

    return ListTile(
      leading: isSelected
          ? Icon(Icons.check_circle, color: theme.colorScheme.primary)
          : const Icon(Icons.radio_button_unchecked),
      title: Text(
        displayName,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: displayDesc.isNotEmpty
          ? Text(displayDesc, maxLines: 2, overflow: TextOverflow.ellipsis)
          : null,
      trailing: isCustom
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: l10n?.editLabel ?? 'Edit',
                  onPressed: () => _onEdit(tuning),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: l10n?.deleteLabel ?? 'Delete',
                  onPressed: () => _onDelete(tuning),
                ),
              ],
            )
          : null,
      onTap: () {
        setState(() => _selectedId = tuning.stableId);
        widget.onSelectStretchTuning?.call(tuning);
        Navigator.of(context).pop();
      },
    );
  }
}
