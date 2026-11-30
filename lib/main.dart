import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'audio/audio_file_loader.dart';
import 'audio/wav_export_helper.dart';
import 'core/share/share_helper.dart';
import 'core/theme/tuner_theme.dart';
import 'data/preferences/app_preferences.dart';
import 'domain/instruments/instrument.dart';
import 'domain/models/musical_note.dart';
import 'domain/stretch_tuning/stretch_tuning.dart';
import 'domain/temperaments/temperament.dart';
import 'dsp/analysis/offline_audio_analyzer.dart';
import 'l10n/app_localizations.dart';
import 'state/tuner_controller.dart';
import 'state/tuner_state.dart';
import 'ui/dialogs/reference_note_dialog.dart';
import 'ui/dialogs/temperament_dialog.dart';
import 'ui/instruments/instruments_screen.dart';
import 'ui/screens/audio_analysis_screen.dart';
import 'ui/screens/instrument_tuner_screen.dart';
import 'ui/screens/preferences_screen.dart';
import 'ui/screens/scientific_tuner_screen.dart';
import 'ui/screens/stretch_tuning_overview_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = AppPreferences();
  await prefs.load();
  runApp(ProviderScope(child: TunerApp(initialPreferences: prefs)));
}

/// Root widget of the Tuner Flutter application.
///
/// Orchestrates dynamic M3 theming, global preference synchronization,
/// and smooth switching between [InstrumentTunerScreen] and [ScientificTunerScreen].
class TunerApp extends ConsumerStatefulWidget {
  const TunerApp({super.key, this.initialPreferences});

  final AppPreferences? initialPreferences;

  @override
  ConsumerState<TunerApp> createState() => _TunerAppState();
}

class _TunerAppState extends ConsumerState<TunerApp> {
  Locale? _resolveLocale(String? code) {
    if (code == null || code.isEmpty) return null;
    return Locale(code);
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialPreferences != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(tunerControllerProvider.notifier)
            .initializeWithPreferences(widget.initialPreferences!);
      });
    }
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
      onGenerateTitle: (ctx) => AppLocalizations.of(ctx)?.appName ?? 'Tuner',
      debugShowCheckedModeBanner: false,
      theme: TunerTheme.light(seedColor: seedColor),
      darkTheme: TunerTheme.dark(pureBlack: pureBlack, seedColor: seedColor),
      themeMode: themeMode,
      locale: _resolveLocale(language),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const TunerHomeScreen(),
    );
  }
}

/// Dynamic home coordinator switching between Instrument Tuner and Scientific Tuner.
class TunerHomeScreen extends ConsumerWidget {
  const TunerHomeScreen({super.key});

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
              customTemperaments: liveState.customTemperaments,
              customStretchTunings: liveState.customStretchTunings,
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
    showDialog<void>(
      context: context,
      builder: (_) => Consumer(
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
          return ReferenceNoteDialog(
            initialNote: liveNote,
            initialFrequency: liveRefFreq,
            detectedFrequency: liveFreq,
            preferFlat: livePreferFlat,
            notePrintOptions: livePrintOpts,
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

  void _openAudioAnalysis(BuildContext context, WidgetRef ref) async {
    final state = ref.read(tunerControllerProvider);
    final outerL10n = AppLocalizations.of(context);

    final choice = await showDialog<String>(
      context: context,
      builder: (ctx) {
        final l10n = AppLocalizations.of(ctx) ?? outerL10n;
        return AlertDialog(
          title: Text(l10n?.importAudioTitle ?? 'Import Audio for Analysis'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n?.selectAudioSourcePrompt ??
                    'Select an audio source to analyze offline:',
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.music_note, color: Colors.blue),
                title: Text(
                  l10n?.sampleWhistleTitle ?? 'Sample Whistle Audio (Built-in)',
                ),
                subtitle: Text(
                  l10n?.sampleWhistleSubtitle ??
                      'High-clarity whistle test WAV (18.5s)',
                ),
                onTap: () => Navigator.of(ctx).pop('builtin://whistle'),
              ),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.folder_open, color: Colors.orange),
                title: Text(
                  l10n?.chooseAudioFileTitle ??
                      'Choose Audio File from Device...',
                ),
                subtitle: Text(
                  l10n?.chooseAudioFileSubtitle ??
                      'Standard .wav (uncompressed PCM)',
                ),
                onTap: () async {
                  final files = await FilePicker.pickFiles(
                    type: FileType.custom,
                    allowedExtensions: ['wav', 'm4a', 'mp3', 'aac', 'flac'],
                  );
                  if (files.isNotEmpty && files.first.path != null) {
                    if (ctx.mounted) {
                      Navigator.of(ctx).pop(files.first.path);
                    }
                  }
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n?.cancel ?? 'Cancel'),
            ),
          ],
        );
      },
    );

    if (choice == null || choice.isEmpty || !context.mounted) return;
    final l10n = AppLocalizations.of(context) ?? outerL10n;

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
              ],
            ),
          ),
        ),
      ),
    );

    try {
      final DecodedAudio decoded;
      final String fileName;
      if (choice == 'builtin://whistle') {
        decoded = await AudioFileLoader.loadDefaultTestWhistle();
        fileName = l10n?.sampleWhistleFileName ?? 'Sample Whistle (WAV)';
      } else {
        decoded = await AudioFileLoader.loadFromFile(choice);
        fileName = choice.split('/').last;
      }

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
      );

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
                        'Failed to load audio: $e\n\nPlease select an uncompressed standard WAV (.wav) file, or use the built-in whistle sample.'),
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
        onRetryAudio: notifier.retryAudioPipeline,
        onOpenAudioSettings: notifier.openAudioSettings,
        onOpenInstrumentList: () => _openInstruments(context, ref, state),
        onExportWav: () async {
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
                    exportL10n?.savedWavSnapshot(
                          target,
                          exportResult.byteCount,
                        ) ??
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
        },
        onShareWav: () async {
          final bytes = notifier.exportWavSnapshot();
          final shareResult = await ShareHelper.shareBytes(
            bytes: bytes,
            fileName: WavExportHelper.defaultFileName(),
            mimeType: 'audio/wav',
            subject:
                AppLocalizations.of(context)?.exportWav ??
                'Export WAV snapshot',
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
        },
        onOpenAudioAnalysis: () => _openAudioAnalysis(context, ref),
        onOpenInstrumentTunerMode: () => notifier.setScientificMode(false),
        onOpenPreferences: () => _openPreferences(context, state),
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
      currentFrequency: state.currentFrequency,
      notePrintOptions: state.notePrintOptions,
      frameSeq: state.frameSeq,
      sampleRate: state.sampleRate,
      pitchHistoryDuration: state.preferences.pitchHistoryDuration,
      windowSize: state.preferences.windowSize,
      overlap: state.preferences.overlapPercent / 100.0,
      audioError: state.audioError,
      isHardwareMuted: state.isHardwareMuted,
      onRetryAudio: notifier.retryAudioPipeline,
      onOpenAudioSettings: notifier.openAudioSettings,
      onOpenScientificMode: () => notifier.setScientificMode(true),
      onOpenAudioAnalysis: () => _openAudioAnalysis(context, ref),
      onOpenPreferences: () => _openPreferences(context, state),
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
