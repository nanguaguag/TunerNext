import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/share/share_helper.dart';
import '../../domain/instruments/instrument.dart';
import '../../domain/instruments/instrument_extension.dart';
import '../../domain/instruments/instrument_io.dart';
import '../../domain/instruments/predefined_instruments.dart';
import '../../l10n/app_localizations.dart';
import 'instrument_editor_screen.dart';
import 'instrument_icons.dart';

/// Comprehensive instrument management screen.
///
/// 1:1 parity with Kotlin `de.moekadu.tuner.ui.instruments.Instruments`.
/// Supports:
/// - Browsing all predefined instruments (Guitar, Bass, Ukulele, Violin, etc.).
/// - Search filter by instrument name.
/// - Adding new custom instruments via [InstrumentEditorScreen].
/// - Editing existing custom instruments.
/// - Active instrument selection.
class InstrumentsScreen extends StatefulWidget {
  const InstrumentsScreen({
    super.key,
    required this.selectedInstrument,
    this.customInstruments = const [],
    required this.onSelectInstrument,
    this.onAddCustomInstrument,
    this.onUpdateCustomInstrument,
    this.onDeleteCustomInstrument,
    this.onCustomInstrumentsChanged,
    this.onShareSelectedInstruments,
  });

  final Instrument selectedInstrument;
  final List<Instrument> customInstruments;
  final ValueChanged<Instrument> onSelectInstrument;
  final ValueChanged<Instrument>? onAddCustomInstrument;
  final ValueChanged<Instrument>? onUpdateCustomInstrument;
  final ValueChanged<Instrument>? onDeleteCustomInstrument;
  final ValueChanged<List<Instrument>>? onCustomInstrumentsChanged;
  final Future<void> Function(List<Instrument>)? onShareSelectedInstruments;

  @override
  State<InstrumentsScreen> createState() => _InstrumentsScreenState();
}

class _InstrumentsScreenState extends State<InstrumentsScreen> {
  late List<Instrument> _customList;
  String _searchQuery = '';
  final Set<int> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _customList = List.from(widget.customInstruments);
  }

  @override
  void didUpdateWidget(InstrumentsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.customInstruments != oldWidget.customInstruments) {
      _customList = List.from(widget.customInstruments);
    }
  }

  List<Instrument> get _allPredefined => PredefinedInstruments.all;

  List<Instrument> _getFilteredPredefined(AppLocalizations? l10n) {
    if (_searchQuery.trim().isEmpty) return _allPredefined;
    final q = _searchQuery.toLowerCase();
    return _allPredefined
        .where(
          (i) =>
              i.name.toLowerCase().contains(q) ||
              i.getLocalizedName(l10n).toLowerCase().contains(q),
        )
        .toList();
  }

  List<Instrument> _getFilteredCustom(AppLocalizations? l10n) {
    if (_searchQuery.trim().isEmpty) return _customList;
    final q = _searchQuery.toLowerCase();
    return _customList
        .where(
          (i) =>
              i.name.toLowerCase().contains(q) ||
              i.getLocalizedName(l10n).toLowerCase().contains(q),
        )
        .toList();
  }

  void _openEditor({Instrument? instrumentToEdit, bool isDuplicate = false}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => InstrumentEditorScreen(
          initialInstrument: instrumentToEdit,
          onSaveInstrument: (saved) {
            setState(() {
              if (instrumentToEdit != null && !isDuplicate) {
                final idx = _customList.indexWhere(
                  (inst) => inst.stableId == instrumentToEdit.stableId,
                );
                if (idx >= 0) {
                  _customList[idx] = saved;
                } else {
                  _customList.add(saved);
                }
                widget.onUpdateCustomInstrument?.call(saved);
              } else {
                _customList.add(saved);
                widget.onAddCustomInstrument?.call(saved);
              }
            });
          },
        ),
      ),
    );
  }

  void _confirmDelete(Instrument inst) {
    final l10n = AppLocalizations.of(context);
    final instName = inst.getLocalizedName(l10n);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n?.deleteInstrument ?? 'Delete Instrument'),
        content: Text(
          l10n?.deleteInstrumentConfirm(instName) ??
              'Are you sure you want to delete "$instName"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n?.cancel ?? 'Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _deleteInstruments([inst]);
            },
            child: Text(
              l10n?.delete ?? 'Delete',
              style: const TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _toggleSelection(Instrument instrument) {
    setState(() {
      if (!_selectedIds.add(instrument.stableId)) {
        _selectedIds.remove(instrument.stableId);
      }
    });
  }

  void _deleteSelected() {
    final selected = _customList
        .where((item) => _selectedIds.contains(item.stableId))
        .toList();
    if (selected.isNotEmpty) _deleteInstruments(selected);
  }

  void _deleteInstruments(List<Instrument> instruments) {
    final removed = instruments.map((item) => item.stableId).toSet();
    final before = List<Instrument>.from(_customList);
    setState(() {
      _customList.removeWhere((item) => removed.contains(item.stableId));
      _selectedIds.clear();
    });
    if (widget.onCustomInstrumentsChanged != null) {
      widget.onCustomInstrumentsChanged!(_customList);
    } else {
      for (final item in instruments) {
        widget.onDeleteCustomInstrument?.call(item);
      }
    }
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          l10n?.itemsDeleted(instruments.length) ??
              '${instruments.length} items deleted',
        ),
        action: SnackBarAction(
          label: l10n?.undo ?? 'Undo',
          onPressed: () {
            if (!mounted) return;
            setState(() => _customList = before);
            if (widget.onCustomInstrumentsChanged != null) {
              widget.onCustomInstrumentsChanged!(before);
            } else {
              for (final item in instruments) {
                widget.onAddCustomInstrument?.call(item);
              }
            }
            if (instruments.any(
              (item) => item.stableId == widget.selectedInstrument.stableId,
            )) {
              widget.onSelectInstrument(widget.selectedInstrument);
            }
          },
        ),
      ),
    );
  }

  Future<void> _importInstruments() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['txt', 'ins', 'tuner'],
      );
      if (files.isEmpty || files.first.path == null) return;
      final content = await File(files.first.path!).readAsString();
      if (content.trim().isEmpty) return;

      final parsed = InstrumentIO.stringToInstruments(content);
      if (!parsed.isOk || parsed.instruments.isEmpty) {
        if (!mounted) return;
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              parsed.errors.isNotEmpty
                  ? parsed.errors.first
                  : (l10n?.invalidInstrumentFile ?? 'Invalid instrument file.'),
            ),
          ),
        );
        return;
      }

      final baseId = DateTime.now().millisecondsSinceEpoch;
      final imported = List<Instrument>.generate(parsed.instruments.length, (
        i,
      ) {
        final inst = parsed.instruments[i];
        return inst.copyWith(
          stableId: inst.stableId != Instrument.noStableId
              ? inst.stableId
              : baseId + i,
        );
      });
      setState(() {
        _customList.addAll(imported);
      });
      for (final inst in imported) {
        widget.onAddCustomInstrument?.call(inst);
      }
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.failedToImportInstruments('$e') ??
                'Failed to import instruments: $e',
          ),
        ),
      );
    }
  }

  Future<void> _exportInstruments() async {
    if (_customList.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    try {
      final raw = InstrumentIO.instrumentsListToString(_customList);
      await FilePicker.saveFile(
        fileName: 'custom_instruments.txt',
        bytes: Uint8List.fromList(utf8.encode(raw)),
        mimeType: 'text/plain',
        dialogTitle:
            l10n?.exportCustomInstruments ?? 'Export Custom Instruments',
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.failedToExportInstruments('$e') ??
                'Failed to export instruments: $e',
          ),
        ),
      );
    }
  }

  Future<void> _shareInstruments([List<Instrument>? selected]) async {
    final instruments = selected ?? _customList;
    if (instruments.isEmpty) return;
    if (selected != null && widget.onShareSelectedInstruments != null) {
      await widget.onShareSelectedInstruments!(instruments);
      return;
    }
    final l10n = AppLocalizations.of(context);
    final raw = InstrumentIO.instrumentsListToString(instruments);
    final result = await ShareHelper.shareText(
      content: raw,
      fileName: 'custom_instruments.txt',
      mimeType: 'text/plain',
      subject: l10n?.instruments ?? 'Instruments',
    );
    if (!mounted) return;
    if (result.status == ShareStatus.savedFallback) {
      final file =
          result.savedUri?.pathSegments.lastOrNull?.split('/').last ??
          result.fileName ??
          'custom_instruments.txt';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            l10n?.databaseNumSaved(instruments.length, file) ??
                'Saved ${instruments.length} items to $file',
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
    final predefined = _getFilteredPredefined(l10n);
    final custom = _getFilteredCustom(l10n);
    final selectedCustom = _customList
        .where((item) => _selectedIds.contains(item.stableId))
        .toList();
    final selectedAll = [
      ..._customList,
      ..._allPredefined,
    ].where((item) => _selectedIds.contains(item.stableId)).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _selectedIds.isEmpty
              ? (l10n?.instruments ?? 'Instruments')
              : '${_selectedIds.length}',
        ),
        leading: _selectedIds.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => setState(_selectedIds.clear),
              ),
        actions: _selectedIds.isNotEmpty
            ? [
                IconButton(
                  key: const ValueKey('share_selected_instruments'),
                  icon: const Icon(Icons.share_outlined),
                  tooltip: l10n?.shareFile ?? 'Share',
                  onPressed: () => _shareInstruments(selectedAll),
                ),
                if (selectedCustom.isNotEmpty)
                  IconButton(
                    key: const ValueKey('delete_selected_instruments'),
                    icon: const Icon(Icons.delete_outline),
                    tooltip: l10n?.delete ?? 'Delete',
                    onPressed: _deleteSelected,
                  ),
              ]
            : [
                IconButton(
                  icon: const Icon(Icons.file_open_outlined),
                  tooltip: l10n?.importInstruments ?? 'Import instruments',
                  onPressed: _importInstruments,
                ),
                if (_customList.isNotEmpty) ...[
                  IconButton(
                    icon: const Icon(Icons.save_alt),
                    tooltip:
                        l10n?.exportCustomInstruments ??
                        'Export custom instruments',
                    onPressed: _exportInstruments,
                  ),
                  IconButton(
                    icon: const Icon(Icons.share_outlined),
                    tooltip: l10n?.shareFile ?? 'Share',
                    onPressed: _shareInstruments,
                  ),
                ],
              ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: l10n?.newInstrument ?? 'New Instrument',
        onPressed: () => _openEditor(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              decoration: InputDecoration(
                hintText: l10n?.searchInstruments ?? 'Search instruments...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 0,
                ),
              ),
              onChanged: (q) {
                setState(() {
                  _searchQuery = q;
                });
              },
            ),
          ),
          const Divider(),

          // Instrument list
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(bottom: 80.0),
              children: [
                if (custom.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: Text(
                      l10n?.customInstruments ?? 'Custom Instruments',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  for (final inst in custom)
                    _buildInstrumentTile(inst, isCustom: true),
                  const Divider(),
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    l10n?.predefinedInstruments ?? 'Predefined Instruments',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                for (final inst in predefined)
                  _buildInstrumentTile(inst, isCustom: false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstrumentTile(Instrument inst, {required bool isCustom}) {
    final l10n = AppLocalizations.of(context);
    final displayName = inst.getLocalizedName(l10n);
    final selected = widget.selectedInstrument;
    final isSelected =
        (inst.stableId != Instrument.noStableId &&
            selected.stableId != Instrument.noStableId)
        ? inst.stableId == selected.stableId
        : inst.name == selected.name;
    final stringsSubtitle = inst.isChromatic
        ? (l10n?.allSemitonesChromatic ?? 'All semitones (Chromatic)')
        : inst.strings.map((s) => s.name).join(' • ');

    return ListTile(
      leading: InstrumentIconWidget(
        icon: inst.icon,
        size: 32,
        color: isSelected
            ? Theme.of(context).colorScheme.primary
            : Theme.of(context).colorScheme.onSurface,
      ),
      title: Text(
        displayName,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      subtitle: Text(
        stringsSubtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: _selectedIds.isNotEmpty
          ? Checkbox(
              value: _selectedIds.contains(inst.stableId),
              onChanged: (_) => _toggleSelection(inst),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isCustom) ...[
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    tooltip: l10n?.editInstrument ?? 'Edit',
                    onPressed: () => _openEditor(instrumentToEdit: inst),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy_outlined, size: 20),
                    tooltip: l10n?.duplicate ?? 'Duplicate',
                    onPressed: () => _openEditor(
                      instrumentToEdit: inst.copyWith(
                        name: '${inst.name} (${l10n?.duplicate ?? 'Copy'})',
                        stableId: DateTime.now().millisecondsSinceEpoch,
                      ),
                      isDuplicate: true,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20),
                    tooltip: l10n?.delete ?? 'Delete',
                    onPressed: () => _confirmDelete(inst),
                  ),
                ] else if (!inst.isChromatic) ...[
                  IconButton(
                    icon: const Icon(Icons.copy_outlined, size: 20),
                    tooltip: l10n?.duplicate ?? 'Duplicate',
                    onPressed: () => _openEditor(
                      instrumentToEdit: inst.copyWith(
                        name:
                            '$displayName (${l10n?.customInstruments ?? 'Custom'})',
                        stableId: DateTime.now().millisecondsSinceEpoch,
                      ),
                      isDuplicate: true,
                    ),
                  ),
                ],
                if (isSelected)
                  Icon(
                    Icons.check_circle,
                    color: Theme.of(context).colorScheme.primary,
                  ),
              ],
            ),
      onTap: () {
        if (_selectedIds.isNotEmpty) {
          _toggleSelection(inst);
          return;
        }
        widget.onSelectInstrument(inst);
        Navigator.of(context).pop();
      },
      onLongPress: () => _toggleSelection(inst),
    );
  }
}
