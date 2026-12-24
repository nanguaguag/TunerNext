import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../audio/metronome_player.dart';
import '../../audio/metronome_transport.dart';
import '../../domain/metronome/scene.dart';
import '../../l10n/app_localizations.dart';
import '../../state/metronome_controller.dart';
import '../../state/tuner_controller.dart';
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
  bool _active = false;
  bool _startOnReturn = false;
  Completer<void>? _switching;
  BuildContext get importMessageContext =>
      _metro == null ? context : ScenesScreen.contextFor(_metro!) ?? context;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _metro?.foreground();
    if (state == AppLifecycleState.hidden ||
        state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      unawaited(
        state == AppLifecycleState.detached
            ? _metro?.suspend()
            : _metro?.background(),
      );
      unawaited(_metro?.flush());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _metro?.dispose();
    super.dispose();
  }

  Future<void> startTunerWhenVisible() async {
    if (_switching != null) await _switching!.future;
    if (!mounted) return;
    _startOnReturn = _active;
    if (!_active) {
      await ref.read(tunerControllerProvider.notifier).startAudioPipeline();
    }
  }

  Future<void> importScenes(List<PracticeScene> scenes) async {
    if (_switching != null) await _switching!.future;
    if (!mounted) return;
    await _select(1);
    if (!mounted) return;
    final metro = _metro!;
    metro.appendScenes(scenes);
    openScenes(context, metro, imported: scenes.length);
    await metro.flush();
    await WidgetsBinding.instance.endOfFrame;
  }

  Future<void> _select(int index) async {
    if (_switching != null || (index == 1) == _active) return;
    setState(() => _switching = Completer<void>());
    final tuner = ref.read(tunerControllerProvider.notifier);
    try {
      if (index == 1) {
        await Future.wait([
          tuner.suspendForMetronome(),
          if (_metro == null)
            (_metro = MetronomeController(
              output: widget.output,
              preferences: ref.read(tunerControllerProvider).preferences,
              transport:
                  widget.transport ??
                  (widget.output == null ? MetronomeTransport() : null),
            )).load(),
        ]);
      } else {
        await Future.wait([_metro!.suspend(), _metro!.flush()]);
        if (!mounted) return;
        if (_startOnReturn) {
          _startOnReturn = false;
          unawaited(tuner.startAudioPipeline());
        } else {
          tuner.resumeFromMetronome();
        }
      }
      if (mounted) setState(() => _active = index == 1);
    } finally {
      _switching!.complete();
      if (mounted) setState(() => _switching = null);
    }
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
      canPop: !_active,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(0);
      },
      child: Scaffold(
        body: IgnorePointer(
          ignoring: _switching != null,
          child: IndexedStack(
            index: _active ? 1 : 0,
            children: [
              TickerMode(enabled: !_active, child: widget.tuner),
              if (_active) MetronomeScreen(controller: _metro!),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          height: 64,
          selectedIndex: _active ? 1 : 0,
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
          ],
        ),
      ),
    );
  }
}
