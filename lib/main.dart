import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'audio/audio_file_loader.dart';
import 'audio/wav_export_helper.dart';
import 'core/import/incoming_text_file.dart';
import 'core/share/share_helper.dart';
import 'core/theme/tuner_theme.dart';
import 'data/preferences/app_preferences.dart';
import 'domain/instruments/instrument.dart';
import 'domain/instruments/predefined_instruments.dart';
import 'domain/models/musical_note.dart';
import 'domain/stretch_tuning/stretch_tuning.dart';
import 'domain/stretch_tuning/predefined_stretch_tunings.dart';
import 'domain/temperaments/custom_temperament.dart';
import 'domain/temperaments/predefined_temperament.dart';
import 'domain/temperaments/temperament.dart';
import 'dsp/analysis/offline_audio_analyzer.dart';
import 'l10n/app_localizations.dart';
import 'state/tuner_controller.dart';
import 'state/tuner_state.dart';
import 'ui/dialogs/reference_note_dialog.dart';
import 'ui/dialogs/temperament_dialog.dart';
import 'ui/preferences/sub_setting_navigation.dart';
import 'ui/instruments/instruments_screen.dart';
import 'ui/metronome/practice_tabs.dart';
import 'ui/screens/audio_analysis_screen.dart';
import 'ui/screens/instrument_tuner_screen.dart';
import 'ui/screens/preferences_screen.dart';
import 'ui/screens/scientific_tuner_screen.dart';
import 'ui/screens/stretch_tuning_overview_screen.dart';

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = AppPreferences();
  await prefs.load();
  runApp(
    ProviderScope(
      child: TunerApp(initialPreferences: prefs, initialLaunchArgs: args),
    ),
  );
}

/// Root widget of the Tuner Flutter application.
///
/// Orchestrates dynamic M3 theming, global preference synchronization,
/// and smooth switching between [InstrumentTunerScreen] and [ScientificTunerScreen].
class TunerApp extends ConsumerStatefulWidget {
  const TunerApp({
    super.key,
    this.initialPreferences,
    this.incomingFileBridge,
    this.initialLaunchArgs = const [],
  });

  final AppPreferences? initialPreferences;
  final IncomingFileBridge? incomingFileBridge;
  final List<String> initialLaunchArgs;

  @override
  ConsumerState<TunerApp> createState() => _TunerAppState();
}

class _TunerAppState extends ConsumerState<TunerApp> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();
  final _practiceKey = GlobalKey<PracticeTabsState>();
  StreamSubscription<Object?>? _openedFileSubscription;
  Future<void> _importQueue = Future<void>.value();

  Locale? _resolveLocale(String? code) {
    if (code == null || code.isEmpty) return null;
    final parts = code.split(RegExp('[-_]'));
    return Locale(
      parts.first,
      parts.length == 2 ? parts.last.toUpperCase() : null,
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.initialPreferences != null) {
        ref
            .read(tunerControllerProvider.notifier)
            .initializeWithPreferences(
              widget.initialPreferences!,
              startAudio: false,
            );
      }
      if (!kIsWeb) {
        final bridge = widget.incomingFileBridge ?? const IncomingFileBridge();
        if (widget.incomingFileBridge != null) {
          _attachOpenedFileStream(bridge);
        }
        unawaited(_loadInitialFile(bridge));
      } else if (widget.initialPreferences != null) {
        unawaited(_practiceKey.currentState?.startTunerWhenVisible());
      }
    });
  }

  void _attachOpenedFileStream(IncomingFileBridge bridge) {
    if (_openedFileSubscription != null) return;
    _openedFileSubscription = bridge.openedFiles.listen(
      _enqueueIncomingFile,
      onError: (Object error) {
        if (error is! MissingPluginException &&
            !(error is PlatformException && error.code == 'UNIMPLEMENTED')) {
          _showImportMessage('$error');
        }
      },
    );
  }

  Object? _readInitialLaunchArgFile() {
    for (final rawArg in widget.initialLaunchArgs) {
      final candidate = rawArg.trim();
      if (candidate.isEmpty || candidate.startsWith('-')) continue;
      final file = File(candidate);
      if (!file.existsSync()) continue;
      final length = file.lengthSync();
      if (length > 2 * 1024 * 1024) {
        return {'error': 'Text import exceeds 2 MiB'};
      }
      final name = candidate.split(RegExp(r'[/\\]')).last;
      return {'name': name, 'bytes': file.readAsBytesSync()};
    }
    return null;
  }

  Future<void> _loadInitialFile(IncomingFileBridge bridge) async {
    try {
      Object? event;
      var nativeChannelSupported = false;
      try {
        event = await bridge.getInitialOpenFile();
        nativeChannelSupported = true;
      } on MissingPluginException {
        // Desktop/test hosts without native open-file channel fall through.
      } on PlatformException catch (error) {
        if (error.code != 'UNIMPLEMENTED') rethrow;
      }
      if (nativeChannelSupported && mounted) {
        _attachOpenedFileStream(bridge);
      }
      event ??= _readInitialLaunchArgFile();
      if (event != null) _enqueueIncomingFile(event);
      await _importQueue;
    } catch (error) {
      _showImportMessage('$error');
    } finally {
      // A cold launch into the scene library needs no microphone permission.
      if (mounted && widget.initialPreferences != null) {
        _practiceKey.currentState?.startTunerWhenVisible();
      }
    }
  }

  void _enqueueIncomingFile(Object? event) {
    _importQueue = _importQueue.then((_) => _handleIncomingFile(event));
  }

  Future<void> _handleIncomingFile(Object? event) async {
    IncomingTextFile? file;
    try {
      file = IncomingTextFile.fromPlatformEvent(event);
      final contents = file.parse();
      final notifier = ref.read(tunerControllerProvider.notifier);
      await notifier.customDataReady;
      if (!mounted) return;
      final state = ref.read(tunerControllerProvider);
      final seed = DateTime.now().microsecondsSinceEpoch;
      switch (contents.kind) {
        case IncomingFileKind.scenes:
          await _practiceKey.currentState?.importScenes(contents.scenes);
          return;
        case IncomingFileKind.instruments:
          final usedIds = {
            for (final instrument in state.customInstruments)
              instrument.stableId,
            for (final instrument in PredefinedInstruments.all)
              instrument.stableId,
          };
          for (var i = 0; i < contents.instruments.length; i++) {
            final item = contents.instruments[i];
            final id = item.stableId;
            final uniqueId = id == Instrument.noStableId || usedIds.contains(id)
                ? seed + i
                : id;
            usedIds.add(uniqueId);
            notifier.addCustomInstrument(item.copyWith(stableId: uniqueId));
          }
        case IncomingFileKind.temperaments:
          final usedIds = {
            ...state.customTemperaments.map((item) => item.stableId),
            ...PredefinedTemperaments.getAll().map((item) => item.stableId),
          };
          for (var i = 0; i < contents.scales.length; i++) {
            final scale = contents.scales[i];
            final id = scale.stableId;
            final uniqueId = id == null || usedIds.contains(id)
                ? -(seed + i)
                : id;
            usedIds.add(uniqueId);
            notifier.addCustomTemperament(
              CustomTemperament.fromScalaScale(scale, stableId: uniqueId),
            );
          }
        case IncomingFileKind.stretchTunings:
          final usedIds = {
            ...state.customStretchTunings.map((item) => item.stableId),
            PredefinedStretchTunings.idNoStretch,
            PredefinedStretchTunings.idRailsback,
          };
          final imported = <StretchTuning>[];
          for (var i = 0; i < contents.stretchTunings.length; i++) {
            final item = contents.stretchTunings[i];
            final id = item.stableId;
            final uniqueId =
                id == StretchTuning.noStableId || usedIds.contains(id)
                ? seed + i
                : id;
            usedIds.add(uniqueId);
            imported.add(
              StretchTuning(
                name: item.name.isEmpty ? file.name : item.name,
                description: item.description,
                unstretchedFrequencies: item.unstretchedFrequencies,
                stretchInCents: item.stretchInCents,
                keys: item.keys,
                stableId: uniqueId,
              ),
            );
          }
          notifier.setCustomStretchTunings([
            ...state.customStretchTunings,
            ...imported,
          ]);
      }
      _showImportMessage('${file.name}: ${contents.count}');
    } on FormatException catch (error) {
      final context = _practiceKey.currentState?.importMessageContext;
      if (file == null || context == null || !context.mounted) {
        _showImportMessage('$error');
        return;
      }
      final l = AppLocalizations.of(context)!;
      _showImportMessage(
        file.bytes.isEmpty ? l.fileEmpty(file.name) : l.fileInvalid(file.name),
      );
    } catch (error) {
      _showImportMessage('$error');
    }
  }

  void _showImportMessage(String message) {
    if (!mounted) return;
    final context = _practiceKey.currentState?.importMessageContext;
    final messenger = context == null
        ? _messengerKey.currentState
        : ScaffoldMessenger.of(context);
    messenger?.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _openedFileSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(
      tunerControllerProvider.select((s) => s.preferences.themeMode),
    );
    final pureBlack = ref.watch(
      tunerControllerProvider.select((s) => s.preferences.pureBlack),
    );
    final useSystemColor = ref.watch(
      tunerControllerProvider.select((s) => s.preferences.useSystemColor),
    );
    final systemAccentColor = ref.watch(
      tunerControllerProvider.select((s) => s.systemAccentColor),
    );
    final language = ref.watch(
      tunerControllerProvider.select((s) => s.preferences.language),
    );
    final seedColor = useSystemColor ? systemAccentColor : null;

    return MaterialApp(
      scaffoldMessengerKey: _messengerKey,
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx)?.appName ?? 'Tuner',
      debugShowCheckedModeBanner: false,
      theme: TunerTheme.light(seedColor: seedColor),
      darkTheme: TunerTheme.dark(pureBlack: pureBlack, seedColor: seedColor),
      themeMode: themeMode,
      locale: _resolveLocale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: PracticeTabs(
        key: _practiceKey,
        tuner: const TunerHomeScreen(showPreferencesButton: false),
      ),
    );
  }
}

/// Dynamic home coordinator switching between Instrument Tuner and Scientific Tuner.
class TunerHomeScreen extends ConsumerWidget {
  const TunerHomeScreen({super.key, this.showPreferencesButton = true});

  final bool showPreferencesButton;

  void _openPreferences(BuildContext context, TunerAppState state) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Consumer(
          builder: (ctx, consumerRef, _) {
            final liveState = consumerRef.watch(tunerControllerProvider);
            final liveNotifier = consumerRef.read(
              tunerControllerProvider.notifier,
            );
            return PreferencesScreen(
              preferences: liveState.preferences,
              currentFrequency: liveState.currentFrequency,
              sampleRate: liveState.sampleRate,
              customTemperaments: liveState.customTemperaments,
              selectedTemperament: liveState.currentTemperament,
              customStretchTunings: liveState.customStretchTunings,
              selectedStretchTuning: liveState.currentStretchTuning,
              onSelectTemperament: liveNotifier.setCurrentTemperament,
              onAddCustomTemperament: liveNotifier.addCustomTemperament,
              onUpdateCustomTemperament: liveNotifier.updateCustomTemperament,
              onDeleteCustomTemperament: liveNotifier.deleteCustomTemperament,
              onSelectStretchTuning: liveNotifier.setCurrentStretchTuning,
              onCustomStretchTuningsChanged:
                  liveNotifier.setCustomStretchTunings,
              onResetAllSettings: liveNotifier.resetAllSettings,
            );
          },
        ),
      ),
    );
  }

  void _openInstruments(
    BuildContext context,
    WidgetRef ref,
    TunerAppState state,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => InstrumentsScreen(
          selectedInstrument: state.currentInstrument,
          customInstruments: state.customInstruments,
          onSelectInstrument: (Instrument inst) {
            ref
                .read(tunerControllerProvider.notifier)
                .setCurrentInstrument(inst);
          },
          onAddCustomInstrument: (Instrument inst) {
            ref
                .read(tunerControllerProvider.notifier)
                .addCustomInstrument(inst);
          },
          onUpdateCustomInstrument: (Instrument inst) {
            ref
                .read(tunerControllerProvider.notifier)
                .updateCustomInstrument(inst);
          },
          onDeleteCustomInstrument: (Instrument inst) {
            ref
                .read(tunerControllerProvider.notifier)
                .deleteCustomInstrument(inst);
          },
          onCustomInstrumentsChanged: (instruments) => ref
              .read(tunerControllerProvider.notifier)
              .replaceCustomInstruments(instruments),
        ),
      ),
    );
  }

  void _openStretchTuning(
    BuildContext context,
    WidgetRef ref,
    TunerAppState state,
  ) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StretchTuningOverviewScreen(
          selectedStretchTuningId: state.currentStretchTuning.stableId,
          customStretchTunings: state.customStretchTunings,
          onSelectStretchTuning: (StretchTuning st) {
            ref
                .read(tunerControllerProvider.notifier)
                .setCurrentStretchTuning(st);
          },
          onCustomStretchTuningsChanged: (List<StretchTuning> tunings) {
            ref
                .read(tunerControllerProvider.notifier)
                .setCustomStretchTunings(tunings);
          },
        ),
      ),
    );
  }

  void _openReferenceNoteDialog(
    BuildContext context,
    WidgetRef ref,
    TunerAppState state,
  ) {
    openSubSetting(
      context,
      builder: (asPage) => Consumer(
        builder: (_, consumerRef, _) {
          final liveFreq = consumerRef.watch(
            tunerControllerProvider.select((s) => s.currentFrequency),
          );
          final liveNote = consumerRef.watch(
            tunerControllerProvider.select((s) => s.referenceNote),
          );
          final liveRefFreq = consumerRef.watch(
            tunerControllerProvider.select((s) => s.referenceFrequency),
          );
          final livePreferFlat = consumerRef.watch(
            tunerControllerProvider.select((s) => s.preferFlat),
          );
          final livePrintOpts = consumerRef.watch(
            tunerControllerProvider.select((s) => s.notePrintOptions),
          );
          final liveTemperament = consumerRef.watch(
            tunerControllerProvider.select((s) => s.currentTemperament),
          );
          return ReferenceNoteDialog(
            asPage: asPage,
            initialNote: liveNote,
            initialFrequency: liveRefFreq,
            detectedFrequency: liveFreq,
            preferFlat: livePreferFlat,
            notePrintOptions: livePrintOpts,
            temperament: liveTemperament,
            onConfirm: (MusicalNote note, double freq) {
              consumerRef
                  .read(tunerControllerProvider.notifier)
                  .setReferenceNote(note);
              consumerRef
                  .read(tunerControllerProvider.notifier)
                  .setReferenceFrequency(freq);
            },
          );
        },
      ),
    );
  }

  void _openTemperamentDialog(
    BuildContext context,
    WidgetRef ref,
    TunerAppState state,
  ) {
    showDialog<void>(
      context: context,
      builder: (_) => TemperamentDialog(
        selectedTemperament: state.currentTemperament,
        customTemperaments: state.customTemperaments,
        rootNote: state.rootNote,
        notePrintOptions: state.notePrintOptions,
        preferFlat: state.preferFlat,
        onSelectTemperament: (Temperament temp) {
          ref
              .read(tunerControllerProvider.notifier)
              .setCurrentTemperament(temp);
        },
        onRootNoteChanged: (MusicalNote root) {
          ref.read(tunerControllerProvider.notifier).setRootNote(root);
        },
        onAddCustomTemperament: ref
            .read(tunerControllerProvider.notifier)
            .addCustomTemperament,
        onUpdateCustomTemperament: ref
            .read(tunerControllerProvider.notifier)
            .updateCustomTemperament,
        onDeleteCustomTemperament: ref
            .read(tunerControllerProvider.notifier)
            .deleteCustomTemperament,
      ),
    );
  }

  Future<void> _exportWav(
    BuildContext context,
    TunerController notifier,
  ) async {
    final exportResult = await WavExportHelper.exportWav(
      notifier.exportWavSnapshot(),
    );
    if (!context.mounted) return;
    final exportL10n = AppLocalizations.of(context);
    switch (exportResult.status) {
      case WavExportStatus.saved:
        final target =
            exportResult.uri?.pathSegments.lastOrNull ??
            exportResult.fileName ??
            'tuner.wav';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              exportL10n?.savedWavSnapshot(target, exportResult.byteCount) ??
                  'Saved WAV snapshot: $target (${exportResult.byteCount} bytes)',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        break;
      case WavExportStatus.cancelled:
        break;
      case WavExportStatus.empty:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              exportL10n?.noCapturedAudioToExport ??
                  'No captured audio available to export yet',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        break;
      case WavExportStatus.failed:
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              exportL10n?.failedToSaveWavSnapshot(
                    exportResult.errorMessage ?? 'unknown error',
                  ) ??
                  'Failed to save WAV snapshot: ${exportResult.errorMessage ?? 'unknown error'}',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
        break;
    }
  }

  Future<void> _shareWav(BuildContext context, TunerController notifier) async {
    final bytes = notifier.exportWavSnapshot();
    final shareResult = await ShareHelper.shareBytes(
      bytes: bytes,
      fileName: WavExportHelper.defaultFileName(),
      mimeType: 'audio/wav',
      subject: AppLocalizations.of(context)?.exportWav ?? 'Export WAV snapshot',
    );
    if (!context.mounted) return;
    final shareL10n = AppLocalizations.of(context);
    if (shareResult.status == ShareStatus.empty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            shareL10n?.noCapturedAudioToExport ??
                'No captured audio available to export yet',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (shareResult.status == ShareStatus.failed) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            shareL10n?.failedToShare(
                  shareResult.errorMessage ?? 'unknown error',
                ) ??
                'Failed to share: ${shareResult.errorMessage ?? 'unknown error'}',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (shareResult.status == ShareStatus.savedFallback) {
      final target =
          shareResult.savedUri?.pathSegments.lastOrNull ??
          shareResult.fileName ??
          'tuner.wav';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            shareL10n?.savedWavSnapshot(target, shareResult.byteCount) ??
                'Saved WAV snapshot: $target (${shareResult.byteCount} bytes)',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _openAudioAnalysis(BuildContext context, WidgetRef ref) async {
    final state = ref.read(tunerControllerProvider);
    final outerL10n = AppLocalizations.of(context);
    final files = await FilePicker.pickFiles(
      dialogTitle: outerL10n?.importAudioTitle ?? 'Import Audio for Analysis',
      type: FileType.custom,
      allowedExtensions: AudioFileLoader.supportedExtensions,
    );
    if (files.isEmpty ||
        files.first.path == null ||
        files.first.path!.isEmpty) {
      return;
    }
    final choice = files.first.path!;
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context) ?? outerL10n;
    final cancellation = OfflineAnalysisCancellation();
    var cancelled = false;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  l10n?.decodingAnalyzingAudio ??
                      'Decoding and analyzing audio...',
                ),
                TextButton(
                  onPressed: () {
                    cancelled = true;
                    cancellation.cancel();
                    Navigator.of(context).pop();
                  },
                  child: Text(l10n?.cancel ?? 'Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final decoded = await AudioFileLoader.loadFromFile(choice);
      if (cancelled) return;
      final fileName = choice.split(RegExp(r'[/\\]')).last;

      final stride =
          (state.preferences.windowSize *
                  (1.0 - state.preferences.overlapPercent / 100.0))
              .round()
              .clamp(1, state.preferences.windowSize);
      final result = await OfflineAudioAnalyzer.analyze(
        samples: decoded.samples,
        sampleRate: decoded.sampleRate,
        windowSize: state.preferences.windowSize,
        stride: stride,
        algorithm: state.preferences.pitchAlgorithm,
        weightingMode: state.preferences.acousticWeighting,
        windowingFunction: state.preferences.windowingFunction,
        sensitivity: state.preferences.sensitivity,
        smootherOrder: state.preferences.numMovingAverage,
        numFaultyValues: state.preferences.pitchHistoryNumFaultyValues,
        mpmCutoffClarity: state.preferences.mpmCutoffClarity,
        mpmPeakThresholdRatio: state.preferences.mpmPeakThresholdRatio,
        twmMaxHarmonics: state.preferences.twmMaxHarmonics,
        twmInharmonicity: state.preferences.twmInharmonicity,
        twmMaxMismatchError: state.preferences.twmMaxMismatchError,
        useMedianFilter: state.preferences.medianFilter,
        useOctaveJumpGate: state.preferences.octaveJumpGate,
        includeSpectra: false,
        cancellation: cancellation,
      );
      if (cancelled) return;

      if (context.mounted) {
        Navigator.of(context).pop(); // dismiss loading
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AudioAnalysisScreen(
              analysisResult: result,
              fileName: fileName,
              decodedAudio: decoded,
              audioPath: choice,
              initialInstrument: state.currentInstrument,
              customInstruments: state.customInstruments,
              temperament: state.currentTemperament,
              referenceFrequency: state.referenceFrequency,
              referenceNote: state.referenceNote,
              stretchTuning: state.currentStretchTuning,
              toleranceInCents: state.preferences.toleranceInCents,
              preferFlat: state.preferFlat,
              notePrintOptions: state.notePrintOptions,
              windowSize: state.preferences.windowSize,
              stride: stride,
              windowingFunction: state.preferences.windowingFunction,
              sensitivity: state.preferences.sensitivity,
              smootherOrder: state.preferences.numMovingAverage,
              numFaultyValues: state.preferences.pitchHistoryNumFaultyValues,
              mpmCutoffClarity: state.preferences.mpmCutoffClarity,
              mpmPeakThresholdRatio: state.preferences.mpmPeakThresholdRatio,
              twmMaxHarmonics: state.preferences.twmMaxHarmonics,
              twmInharmonicity: state.preferences.twmInharmonicity,
              twmMaxMismatchError: state.preferences.twmMaxMismatchError,
              useMedianFilter: state.preferences.medianFilter,
              useOctaveJumpGate: state.preferences.octaveJumpGate,
              onSelectNewFile: () {
                Navigator.of(context).pop();
                _openAudioAnalysis(context, ref);
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (cancelled || e is OfflineAnalysisCancelled) return;
      if (context.mounted) {
        final errL10n = AppLocalizations.of(context) ?? l10n;
        Navigator.of(context).pop(); // dismiss loading
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(
              errL10n?.audioDecodingNoticeTitle ?? 'Audio Decoding Notice',
            ),
            content: Text(
              e is FormatException
                  ? e.message
                  : (errL10n?.failedToLoadAudio('$e') ??
                        'Failed to load audio: $e'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(errL10n?.ok ?? 'OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(tunerControllerProvider);
    final notifier = ref.read(tunerControllerProvider.notifier);
    final resolvedTargetNote =
        state.targetNote ??
        (state.currentInstrument.strings.isNotEmpty
            ? state.currentInstrument.strings.first
            : state.referenceNote);
    final resolvedTargetFreq =
        state.targetFrequency ?? state.referenceFrequency;

    if (state.preferences.scientificMode) {
      return ScientificTunerScreen(
        targetNote: resolvedTargetNote,
        currentNote: state.detectedNote,
        centsDeviation: state.centsDeviation,
        isChromatic:
            state.currentInstrument.isChromatic ||
            state.currentInstrument.strings.isEmpty,
        showStaffTargetNote: state.preferences.showStaffTargetNote,
        showStaffCurrentNote: state.preferences.showStaffCurrentNote,
        targetFrequency: resolvedTargetFreq,
        referenceFrequency: state.referenceFrequency,
        referenceNote: state.referenceNote,
        temperamentName: state.currentTemperament.abbreviation.isNotEmpty
            ? state.currentTemperament.abbreviation
            : state.currentTemperament.name,
        temperament: state.currentTemperament,
        stretchTuningName: state.currentStretchTuning.name,
        stretchTuning: state.currentStretchTuning,
        preferFlat: state.preferFlat,
        currentFrequency: state.currentFrequency,
        tuningState: state.tuningState,
        toleranceInCents: state.preferences.toleranceInCents,
        spectrumAmplitudes: state.spectrumAmplitudes,
        pitchAlgorithm: state.pitchAlgorithm,
        estimateSource: state.estimateSource,
        phaseRefined: state.phaseRefined,
        correlationValues: state.correlationValues,
        waveformSnapshot: state.waveformSnapshot,
        frequencyPlotData: state.frequencyPlotData,
        correlationPlotData: state.correlationPlotData,
        correlationPlotDataYZeroPosition:
            state.correlationPlotDataYZeroPosition,
        harmonicFrequencies: state.harmonicFrequencies,
        estimatedInharmonicity: state.estimatedInharmonicity,
        waveWriterDuration: state.preferences.waveWriterDuration,
        currentInstrument: state.currentInstrument,
        waveformStrokeWidth: state.preferences.waveformStrokeWidth,
        pitchHistoryNoteSpacing: state.preferences.pitchHistoryNoteSpacing,
        pitchHistoryExponentialScale:
            state.preferences.pitchHistoryExponentialScale,
        initialStaffClef: state.preferences.staffClef,
        initialKeySignature: state.preferences.keySignature,
        onStaffClefChanged: notifier.setStaffClef,
        onKeySignatureChanged: notifier.setKeySignature,
        notePrintOptions: state.notePrintOptions,
        frameSeq: state.frameSeq,
        sampleRate: state.sampleRate,
        pitchHistoryDuration: state.preferences.pitchHistoryDuration,
        windowSize: state.preferences.windowSize,
        overlap: state.preferences.overlapPercent / 100.0,
        audioError: state.audioError,
        isHardwareMuted: state.isHardwareMuted,
        sectionOrder: state.preferences.scientificSectionOrder,
        enabledSections: state.preferences.enabledScientificSections,
        onRetryAudio: notifier.retryAudioPipeline,
        onOpenAudioSettings: notifier.openAudioSettings,
        onOpenInstrumentList: () => _openInstruments(context, ref, state),
        onExportWav: () => _exportWav(context, notifier),
        onShareWav: () => _shareWav(context, notifier),
        onOpenAudioAnalysis: () => _openAudioAnalysis(context, ref),
        onOpenInstrumentTunerMode: () => notifier.setScientificMode(false),
        onOpenPreferences: showPreferencesButton
            ? () => _openPreferences(context, state)
            : null,
        onTogglePreferFlat: notifier.togglePreferFlat,
        onOpenReferenceNote: () =>
            _openReferenceNoteDialog(context, ref, state),
        onOpenTemperament: () => _openTemperamentDialog(context, ref, state),
        onOpenStretchTuning: () => _openStretchTuning(context, ref, state),
      );
    }

    return InstrumentTunerScreen(
      initialInstrument: state.currentInstrument,
      initialTemperament: state.currentTemperament,
      customTemperaments: state.customTemperaments,
      initialRootNote: state.rootNote,
      initialReferenceNote: state.referenceNote,
      initialReferenceFrequency: state.referenceFrequency,
      initialStretchTuningName: state.currentStretchTuning.name,
      initialStretchTuning: state.currentStretchTuning,
      initialPreferFlat: state.preferFlat,
      chromaticAsStaff: state.preferences.chromaticAsStaff,
      showStaffTargetNote: state.preferences.showStaffTargetNote,
      showStaffCurrentNote: state.preferences.showStaffCurrentNote,
      initialStaffClef: state.preferences.staffClef,
      initialKeySignature: state.preferences.keySignature,
      onStaffClefChanged: notifier.setStaffClef,
      onKeySignatureChanged: notifier.setKeySignature,
      toleranceInCents: state.preferences.toleranceInCents,
      waveformStrokeWidth: state.preferences.waveformStrokeWidth,
      pitchHistoryNoteSpacing: state.preferences.pitchHistoryNoteSpacing,
      pitchHistoryExponentialScale:
          state.preferences.pitchHistoryExponentialScale,
      currentFrequency: state.currentFrequency,
      notePrintOptions: state.notePrintOptions,
      frameSeq: state.frameSeq,
      sampleRate: state.sampleRate,
      pitchHistoryDuration: state.preferences.pitchHistoryDuration,
      windowSize: state.preferences.windowSize,
      overlap: state.preferences.overlapPercent / 100.0,
      audioError: state.audioError,
      isHardwareMuted: state.isHardwareMuted,
      waveWriterDuration: state.preferences.waveWriterDuration,
      onRetryAudio: notifier.retryAudioPipeline,
      onOpenAudioSettings: notifier.openAudioSettings,
      onOpenScientificMode: () => notifier.setScientificMode(true),
      onOpenAudioAnalysis: () => _openAudioAnalysis(context, ref),
      onExportWav: () => _exportWav(context, notifier),
      onShareWav: () => _shareWav(context, notifier),
      onOpenPreferences: showPreferencesButton
          ? () => _openPreferences(context, state)
          : null,
      onOpenInstrumentList: () => _openInstruments(context, ref, state),
      onOpenStretchTuning: () => _openStretchTuning(context, ref, state),
      onTogglePreferFlat: notifier.togglePreferFlat,
      onTemperamentChanged: notifier.setCurrentTemperament,
      onRootNoteChanged: notifier.setRootNote,
      onAddCustomTemperament: notifier.addCustomTemperament,
      onUpdateCustomTemperament: notifier.updateCustomTemperament,
      onDeleteCustomTemperament: notifier.deleteCustomTemperament,
      onReferenceNoteChanged: (note, freq) {
        notifier.setReferenceNote(note);
        notifier.setReferenceFrequency(freq);
      },
    );
  }
}
