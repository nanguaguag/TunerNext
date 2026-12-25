import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../audio/metronome_player.dart';
import '../../audio/metronome_transport.dart';
import '../../core/platform/platform_capabilities.dart';
import '../../domain/metronome/scene.dart';
import '../../l10n/app_localizations.dart';
import '../../state/metronome_controller.dart';
import '../../state/tuner_controller.dart';
import '../screens/preferences_screen.dart';
import 'metro_icon.dart';
import 'metronome_screen.dart';
import 'scenes_screen.dart';

class PracticeTabs extends ConsumerStatefulWidget {
  const PracticeTabs({
    super.key,
    required this.tuner,
    this.output,
    this.transport,
  });
  final Widget tuner;
  final MetronomeOutput? output;
  final MetronomeTransport? transport;
  @override
  ConsumerState<PracticeTabs> createState() => PracticeTabsState();
}

class PracticeTabsState extends ConsumerState<PracticeTabs>
    with WidgetsBindingObserver {
  MetronomeController? _metro;
  Future<void>? _metroLoad;
  bool _metroInitialized = false;
  bool _settingsInitialized = false;
  int _tabIndex = 0;
  // Tracks which audio domain (0 = tuner, 1 = metronome) was last active so
  // visiting the Settings tab (2) keeps the current audio session alive and
  // still hands off correctly when switching between Tuner and Metronome.
  int _lastAudioTab = 0;
  bool _startOnReturn = false;
  Future<void> _audioQueue = Future<void>.value();

  BuildContext get importMessageContext =>
      _metro == null ? context : ScenesScreen.contextFor(_metro!) ?? context;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    HardwareKeyboard.instance.addHandler(_handleHardwareKey);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _metro?.foreground();
    if (state == AppLifecycleState.detached) {
      unawaited(_metro?.suspend());
      unawaited(_metro?.flush());
    } else if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused) {
      if (PlatformCapabilities.isDesktop) {
        // Desktop users commonly switch to sheet music or minimize windows
        // while practicing; keep audio running and flush pending settings.
        _metro?.setVisible(false);
      } else {
        unawaited(_metro?.background());
      }
      unawaited(_metro?.flush());
    }
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleHardwareKey);
    WidgetsBinding.instance.removeObserver(this);
    _metro?.dispose();
    super.dispose();
  }

  MetronomeController _ensureMetronome() {
    if (_metro == null) {
      _metro = MetronomeController(
        output: widget.output,
        preferences: ref.read(tunerControllerProvider).preferences,
        transport:
            widget.transport ??
            (widget.output == null &&
                    PlatformCapabilities.supportsMetronomeTransport
                ? MetronomeTransport()
                : null),
      );
      _metroLoad = _metro!.load();
    }
    return _metro!;
  }

  Future<void> startTunerWhenVisible() async {
    await _audioQueue;
    if (!mounted) return;
    _startOnReturn = _lastAudioTab == 1;
    if (_lastAudioTab != 1) {
      await ref.read(tunerControllerProvider.notifier).startAudioPipeline();
    }
  }

  Future<void> importScenes(List<PracticeScene> scenes) async {
    if (!mounted) return;
    _select(1);
    await _metroLoad;
    await _audioQueue;
    if (!mounted) return;
    final metro = _metro!;
    metro.appendScenes(scenes);
    openScenes(context, metro, imported: scenes.length);
    await metro.flush();
    await WidgetsBinding.instance.endOfFrame;
  }

  void _enqueueAudioTransition(Future<void> Function() task) {
    _audioQueue = _audioQueue.then((_) => task()).catchError((Object _) {});
  }

  void _select(int index) {
    if (index == _tabIndex) return;
    final previousAudioTab = _lastAudioTab;

    if (index == 1) {
      _ensureMetronome();
      _metroInitialized = true;
      _lastAudioTab = 1;
    } else if (index == 2) {
      _ensureMetronome();
      _settingsInitialized = true;
    } else {
      _lastAudioTab = 0;
    }

    // Switch tab immediately on the next frame without blocking on audio stop/start.
    setState(() => _tabIndex = index);

    if (index == 1 && previousAudioTab != 1) {
      final tuner = ref.read(tunerControllerProvider.notifier);
      final metroLoad = _metroLoad;
      _enqueueAudioTransition(() async {
        await Future.wait([tuner.suspendForMetronome(), ?metroLoad]);
      });
    } else if (index == 0 && previousAudioTab != 0) {
      final tuner = ref.read(tunerControllerProvider.notifier);
      final metro = _metro;
      _enqueueAudioTransition(() async {
        if (metro != null) {
          await Future.wait([metro.suspend(), metro.flush()]);
        }
        if (!mounted || _lastAudioTab != 0) return;
        if (_startOnReturn) {
          _startOnReturn = false;
          unawaited(tuner.startAudioPipeline());
        } else {
          tuner.resumeFromMetronome();
        }
      });
    }
  }

  Widget _buildMergedSettings() {
    final liveState = ref.watch(tunerControllerProvider);
    final liveNotifier = ref.read(tunerControllerProvider.notifier);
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
      onCustomStretchTuningsChanged: liveNotifier.setCustomStretchTunings,
      onResetAllSettings: liveNotifier.resetAllSettings,
      metronomeController: _metro,
    );
  }

  bool _isTextInputFocused() {
    final focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext == null) return false;
    if (focusContext.widget is EditableText) return true;
    return focusContext.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  bool _handleHardwareKey(KeyEvent event) {
    if (!mounted || event is! KeyDownEvent) return false;
    if (ModalRoute.of(context)?.isCurrent != true) return false;
    final hardware = HardwareKeyboard.instance;
    final hasShortcutModifier = PlatformCapabilities.isMacOS
        ? hardware.isMetaPressed &&
              !hardware.isControlPressed &&
              !hardware.isAltPressed
        : hardware.isControlPressed &&
              !hardware.isMetaPressed &&
              !hardware.isAltPressed;

    if (hasShortcutModifier) {
      if (event.logicalKey == LogicalKeyboardKey.digit1) {
        _select(0);
        return true;
      }
      if (event.logicalKey == LogicalKeyboardKey.digit2) {
        _select(1);
        return true;
      }
      if (event.logicalKey == LogicalKeyboardKey.digit3) {
        _select(2);
        return true;
      }
    }

    if (_isTextInputFocused()) return false;

    if (PlatformCapabilities.isDesktop &&
        event.logicalKey == LogicalKeyboardKey.escape &&
        _tabIndex != 0) {
      _select(0);
      return true;
    }

    if (_tabIndex == 1 &&
        _metro != null &&
        event.logicalKey == LogicalKeyboardKey.space &&
        !hardware.isMetaPressed &&
        !hardware.isControlPressed &&
        !hardware.isAltPressed) {
      _metro!.togglePlay();
      return true;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final transport = _metro?.transport;
    if (transport != null) {
      transport.title = l.metroAppName;
      transport.play = l.playAction;
      transport.pause = l.pauseAction;
      transport.stop = l.metroStopPlayback;
      transport.locale = Localizations.localeOf(context).languageCode;
      transport.update(_metro!.tempo);
    }
    return PopScope(
      canPop: _tabIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _tabIndex,
          children: [
            TickerMode(enabled: _tabIndex == 0, child: widget.tuner),
            if (_metroInitialized && _metro != null)
              TickerMode(
                enabled: _tabIndex == 1,
                child: MetronomeScreen(controller: _metro!),
              )
            else
              const SizedBox.shrink(),
            if (_settingsInitialized)
              TickerMode(enabled: _tabIndex == 2, child: _buildMergedSettings())
            else
              const SizedBox.shrink(),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          height: 64,
          selectedIndex: _tabIndex,
          onDestinationSelected: _select,
          destinations: [
            NavigationDestination(
              key: const Key('tuner-tab'),
              icon: const Icon(Icons.tune_rounded),
              label: l.metroTuning,
            ),
            NavigationDestination(
              key: const Key('metronome-tab'),
              icon: const MetroIcon('ic_bpm'),
              label: l.metroAppName,
            ),
            NavigationDestination(
              key: const Key('settings-tab'),
              icon: const Icon(Icons.settings_outlined),
              selectedIcon: const Icon(Icons.settings),
              label: l.settings,
            ),
          ],
        ),
      ),
    );
  }
}
