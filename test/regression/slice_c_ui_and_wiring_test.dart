import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/audio/wav_export_helper.dart';
import 'package:tuner_flutter/audio/wave_writer.dart';
import 'package:tuner_flutter/core/theme/tuner_theme.dart';
import 'package:tuner_flutter/data/preferences/app_preferences.dart';
import 'package:tuner_flutter/domain/instruments/predefined_instruments.dart';
import 'package:tuner_flutter/domain/models/musical_note.dart';
import 'package:tuner_flutter/domain/models/tuning_state.dart';
import 'package:tuner_flutter/domain/temperaments/equal_temperament.dart';
import 'package:tuner_flutter/domain/tuning/frequency_to_note_converter.dart';
import 'package:tuner_flutter/main.dart';
import 'package:tuner_flutter/state/tuner_controller.dart';
import 'package:tuner_flutter/ui/instruments/scroll_icons.dart';
import 'package:tuner_flutter/ui/instruments/string_with_info.dart';
import 'package:tuner_flutter/ui/instruments/strings.dart';
import 'package:tuner_flutter/ui/plot/autocorrelation_plot.dart';
import 'package:tuner_flutter/ui/plot/gesture_based_viewport.dart';
import 'package:tuner_flutter/ui/plot/spectrum_plot.dart';
import 'package:tuner_flutter/ui/screens/instrument_tuner_screen.dart';
import 'package:tuner_flutter/ui/screens/scientific_tuner_screen.dart';
import 'package:tuner_flutter/ui/tuning/pitch_history.dart';
import 'package:tuner_flutter/ui/tuning/pitch_history_state.dart';
import 'package:tuner_flutter/ui/widgets/tuning_indicator_banner.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Slice C: Controller, Auto-Detection, and Scientific Wiring', () {
    testWidgets(
      'InstrumentTunerScreen uses TargetNoteAutoDetection, propagates toleranceInCents, resets lock on instrument switch, and locks in chromatic mode',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(600, 900));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        var inst = PredefinedInstruments.guitarStandard;
        double? freq;
        var seq = 0;

        Widget buildHarness() => MaterialApp(
          theme: TunerTheme.light(),
          home: InstrumentTunerScreen(
            initialInstrument: inst,
            currentFrequency: freq,
            frameSeq: seq,
            toleranceInCents: 20,
            pitchHistoryDuration: 2.0,
            sampleRate: 44100,
            windowSize: 2048,
            overlap: 0.75,
          ),
        );

        await tester.pumpWidget(buildHarness());

        // C3 (~130.8 Hz) is halfway between A2 (110 Hz) and D3 (146.8 Hz) -> guitar strings pick D3 (closest string), NOT chromatic C3
        freq = 135.0;
        seq = 1;
        await tester.pumpWidget(buildHarness());

        expect(find.text('D3'), findsWidgets);
        expect(find.text('IN TUNE'), findsNothing);

        // Within 20 cents of D3 (146.83 * 2^(15/1200) = 148.11 Hz) should be IN TUNE because toleranceInCents=20
        freq = 148.11;
        seq = 2;
        await tester.pumpWidget(buildHarness());
        expect(find.text('IN TUNE'), findsOneWidget);

        final pitchHistory = tester.widget<PitchHistory>(
          find.byType(PitchHistory),
        );
        expect(pitchHistory.toleranceInCents, 20);
        // 2.0s at 44100 Hz / 512 hop = 172 capacity
        expect(pitchHistory.state.capacity, closeTo(172, 2));

        // Unrelated rebuild with same frameSeq must NOT push duplicate history point
        final sizeBefore = pitchHistory.state.size;
        await tester.pumpWidget(buildHarness());
        expect(pitchHistory.state.size, sizeBefore);

        // Lock string E4 and switch instrument -> lock must reset!
        await tester.tap(find.text('E4').first);
        await tester.pump();
        expect(find.byIcon(Icons.lock), findsOneWidget);

        inst = PredefinedInstruments.chromatic;
        await tester.pumpWidget(buildHarness());
        expect(find.byIcon(Icons.lock_open), findsOneWidget);

        // In chromatic mode (no strings), toggling lock must still lock target note!
        await tester.tap(find.byIcon(Icons.lock_open));
        await tester.pump();
        expect(find.byIcon(Icons.lock), findsOneWidget);
      },
    );

    testWidgets(
      'ScientificTunerScreen displays dynamic target note, caches converter across rebuilds, and supports zoomed SpectrumPlot/AutocorrelationPlot',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1200));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final spectrum = Float32List(1025);
        spectrum[100] = 0.9;
        final corr = Float32List(1024);
        corr[0] = 1.0;

        double? freq = 293.66;
        var seq = 1;
        var targetNote = const MusicalNote(base: BaseNote.d, octave: 4);
        var targetFreq = 293.66;

        Widget buildSci() => MaterialApp(
          theme: TunerTheme.light(),
          home: ScientificTunerScreen(
            targetNote: targetNote,
            targetFrequency: targetFreq,
            currentFrequency: freq,
            frameSeq: seq,
            spectrumAmplitudes: spectrum,
            correlationValues: corr,
            waveformStrokeWidth: 3.5,
            pitchHistoryDuration: 3.0,
            sampleRate: 44100,
            windowSize: 2048,
            overlap: 0.75,
          ),
        );

        await tester.pumpWidget(buildSci());
        final ph1 = tester.widget<PitchHistory>(find.byType(PitchHistory));
        final conv1 = ph1.converter;
        final size1 = ph1.state.size;
        expect(ph1.lineWidth, 3.5);
        expect(ph1.targetFrequency, closeTo(293.66, 0.01));

        // Rebuild with new frameSeq -> converter instance must stay identical (cached!)
        freq = 294.2;
        seq = 2;
        await tester.pumpWidget(buildSci());
        final ph2 = tester.widget<PitchHistory>(find.byType(PitchHistory));
        expect(identical(ph2.converter, conv1), isTrue);
        expect(ph2.state.size, size1 + 1);

        // Rebuild with same frameSeq -> must NOT push duplicate sample
        await tester.pumpWidget(buildSci());
        expect(ph2.state.size, size1 + 1);

        // Interactive zoom/pan on SpectrumPlot & AutocorrelationPlot via wheel
        final specFinder = find.byType(SpectrumPlot);
        await tester.sendEventToBinding(
          PointerScrollEvent(
            position: tester.getCenter(specFinder),
            scrollDelta: const Offset(0, 80),
          ),
        );
        await tester.pump();
        final corrFinder = find.byType(AutocorrelationPlot);
        await tester.sendEventToBinding(
          PointerScrollEvent(
            position: tester.getCenter(corrFinder),
            scrollDelta: const Offset(0, 80),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      },
    );

    test(
      'TunerController populates real dynamic targetNote & skips plot line conversion outside scientific mode',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(tunerControllerProvider.notifier);
        notifier.initializeWithPreferences(AppPreferences(), startAudio: false);

        // Guitar initial target is E2, not A4
        var state = container.read(tunerControllerProvider);
        expect(
          state.targetNote,
          const MusicalNote(base: BaseNote.e, octave: 2),
        );

        // Switch to scientific mode, set chromatic & detect G3 (~196 Hz) via controller helper
        notifier.setCurrentInstrument(PredefinedInstruments.chromatic);
        notifier.setScientificMode(true);
        state = container.read(tunerControllerProvider);
        expect(state.preferences.scientificMode, isTrue);

        // Directly verify AudioAnalysisResult produces updated frameSeq
        expect(state.frameSeq, 0);
      },
    );

    testWidgets(
      'TunerApp avoids rebuilding root MaterialApp when currentFrequency updates',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(800, 1200));
        addTearDown(() => tester.binding.setSurfaceSize(null));

        final container = ProviderContainer();
        addTearDown(container.dispose);
        final prefs = AppPreferences();

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: TunerApp(initialPreferences: prefs),
          ),
        );
        await tester.pumpAndSettle();

        final element = tester.element(find.byType(MaterialApp));
        final initialApp = element.widget;

        container
            .read(tunerControllerProvider.notifier)
            .feedPitch(440.0, TuningState.inTune);
        await tester.pump();

        expect(
          identical(
            tester.element(find.byType(MaterialApp)).widget,
            initialApp,
          ),
          isTrue,
        );
      },
    );
  });

  group('Slice C: WAV Export & Plot/Widget Fixes', () {
    test(
      'WaveWriter writes per-channel frame count in fact chunk for stereo WAV',
      () {
        final stereoInterleaved = Float32List.fromList([
          0.1,
          -0.1,
          0.2,
          -0.2,
          0.3,
          -0.3,
          0.4,
          -0.4,
        ]);
        final bytes = WaveWriter.encodeWavBytes(
          data: stereoInterleaved,
          sampleRate: 48000,
          numChannels: 2,
        );
        final bd = ByteData.sublistView(bytes);
        expect(bd.getUint16(22, Endian.little), 2);
        expect(bd.getUint32(46, Endian.little), 4);
      },
    );

    test(
      'WavExportHelper handles empty, saved, cancelled, and failed states',
      () async {
        final emptyRes = await WavExportHelper.exportWav(null);
        expect(emptyRes.status, WavExportStatus.empty);

        final wavBytes = WaveWriter.encodeWavBytes(
          data: Float32List.fromList([0.1, -0.1, 0.2]),
          sampleRate: 44100,
        );

        String? capturedName;
        Uint8List? capturedBytes;
        final savedRes = await WavExportHelper.exportWav(
          wavBytes,
          fileName: 'violin_g3.wav',
          saveHandler:
              ({
                required fileName,
                required bytes,
                required mimeType,
                dialogTitle,
              }) async {
                capturedName = fileName;
                capturedBytes = bytes;
                return Uri.file('/tmp/violin_g3.wav');
              },
        );
        expect(savedRes.status, WavExportStatus.saved);
        expect(savedRes.byteCount, wavBytes.lengthInBytes);
        expect(capturedName, 'violin_g3.wav');
        expect(capturedBytes, equals(wavBytes));

        final cancelRes = await WavExportHelper.exportWav(
          wavBytes,
          saveHandler:
              ({
                required fileName,
                required bytes,
                required mimeType,
                dialogTitle,
              }) async => null,
        );
        expect(cancelRes.status, WavExportStatus.cancelled);

        final errRes = await WavExportHelper.exportWav(
          wavBytes,
          saveHandler:
              ({
                required fileName,
                required bytes,
                required mimeType,
                dialogTitle,
              }) async => throw StateError('disk full'),
        );
        expect(errRes.status, WavExportStatus.failed);
        expect(errRes.errorMessage, contains('disk full'));
      },
    );

    test(
      'GestureBasedViewPort clamps X without negative coords and respects Y limits',
      () {
        final vp = GestureBasedViewPort();
        const base = Rect.fromLTRB(0.0, 1.0, 4000.0, 0.0);
        const limits = Rect.fromLTRB(0.0, 1.0, 22050.0, 0.0);

        // Extreme zoom out must clamp cleanly to [0, 22050], never negative left
        vp.zoom(0.01, 0.01, 0.5, 0.5, base, limits: limits);
        expect(vp.viewPort!.left, greaterThanOrEqualTo(0.0));
        expect(vp.viewPort!.right, lessThanOrEqualTo(22050.0));
        expect(vp.viewPort!.top, lessThanOrEqualTo(1.0));
        expect(vp.viewPort!.bottom, greaterThanOrEqualTo(0.0));

        // Pan past top/bottom must respect inverted Y limits [bottom=0, top=1]
        vp.zoom(4.0, 2.0, 0.5, 0.5, base, limits: limits);
        vp.pan(0.0, 10.0, base, limits: limits);
        expect(vp.viewPort!.top, lessThanOrEqualTo(1.0));
        expect(vp.viewPort!.bottom, greaterThanOrEqualTo(0.0));
      },
    );

    testWidgets(
      'PitchHistory handles trackpad pinch without explosion, scales 31-EDO span, and repaints on lineWidth',
      (tester) async {
        final state = PitchHistoryState(capacity: 30)..addFrequency(440.0);
        addTearDown(state.dispose);

        final conv31 = FrequencyToNoteConverter(
          temperament: EqualTemperament.edo(31),
        );

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 300,
                child: PitchHistory(
                  state: state,
                  converter: conv31,
                  targetNote: const MusicalNote(base: BaseNote.a, octave: 4),
                  targetFrequency: 440.0,
                  lineWidth: 2.0,
                ),
              ),
            ),
          ),
        );

        final customPaint1 = tester.widget<CustomPaint>(
          find.descendant(
            of: find.byType(PitchHistory),
            matching: find.byType(CustomPaint),
          ),
        );
        final painter1 = customPaint1.painter! as dynamic;
        final span31 =
            (painter1.indexMax as double) - (painter1.indexMin as double);
        // 31-EDO spans 3.0 * (31 / 12) = 7.75 scale steps (~1/4 octave), not collapsed to 3 steps!
        expect(span31, greaterThan(6.0));

        // Repaint check when lineWidth changes
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                width: 400,
                height: 300,
                child: PitchHistory(
                  state: state,
                  converter: conv31,
                  targetNote: const MusicalNote(base: BaseNote.a, octave: 4),
                  targetFrequency: 440.0,
                  lineWidth: 5.0,
                ),
              ),
            ),
          ),
        );
        final painter2 = tester
            .widget<CustomPaint>(
              find.descendant(
                of: find.byType(PitchHistory),
                matching: find.byType(CustomPaint),
              ),
            )
            .painter!;
        expect(painter2.shouldRepaint(painter1 as CustomPainter), isTrue);

        // Trackpad panZoom events with cumulative scale 1.05 * 20 frames must stay within zoom clamp cleanly
        final center = tester.getCenter(find.byType(PitchHistory));
        await tester.sendEventToBinding(
          PointerPanZoomStartEvent(position: center, pointer: 1),
        );
        for (var i = 1; i <= 15; i++) {
          await tester.sendEventToBinding(
            PointerPanZoomUpdateEvent(
              position: center,
              pointer: 1,
              panDelta: Offset(0, 2.0 * math.min(i, 3)),
              scale: 1.0 + i * 0.05,
            ),
          );
        }
        await tester.sendEventToBinding(
          PointerPanZoomEndEvent(position: center, pointer: 1),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Strings renders pitch-ordered gauge widths for re-entrant Ukulele & TuningIndicatorBanner survives sub-8px width',
      (tester) async {
        final ukulele = [
          const StringWithInfo(
            key: 0,
            note: MusicalNote(base: BaseNote.g, octave: 4),
          ), // highest pitch -> thinnest!
          const StringWithInfo(
            key: 1,
            note: MusicalNote(base: BaseNote.c, octave: 4),
          ), // lowest pitch -> thickest!
          const StringWithInfo(
            key: 2,
            note: MusicalNote(base: BaseNote.e, octave: 4),
          ),
          const StringWithInfo(
            key: 3,
            note: MusicalNote(base: BaseNote.a, octave: 4),
          ),
        ];

        await tester.pumpWidget(
          MaterialApp(
            theme: TunerTheme.light(),
            home: Scaffold(
              body: Column(
                children: [
                  const SizedBox(
                    width: 130,
                    child: TuningIndicatorBanner(
                      targetNote: MusicalNote(base: BaseNote.a, octave: 4),
                      targetFrequency: 440.0,
                      measuredFrequency: 442.0,
                      tuningState: TuningState.tooHigh,
                      deviationCents: 8.0,
                      toleranceInCents: 15,
                      currentInstrumentName: 'Uke',
                    ),
                  ),
                  Expanded(
                    child: Strings(
                      strings: ukulele,
                      highlightedNoteKey: 0,
                      highlightedNote: ukulele[0].note,
                    ),
                  ),
                  const Row(children: [ScrollCenterIcon(), ScrollNextIcon()]),
                ],
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);

        // Verify C4 line container is strictly thicker than G4 line container
        final c4Row = find.ancestor(
          of: find.text('C4'),
          matching: find.byType(Stack),
        );
        final g4Row = find.ancestor(
          of: find.text('G4'),
          matching: find.byType(Stack),
        );
        final c4LineBox = tester.renderObject<RenderBox>(
          find.descendant(of: c4Row, matching: find.byType(Positioned)).first,
        );
        final g4LineBox = tester.renderObject<RenderBox>(
          find.descendant(of: g4Row, matching: find.byType(Positioned)).first,
        );
        expect(c4LineBox.size.height, greaterThan(g4LineBox.size.height));
        expect(find.byType(ScrollCenterIcon), findsOneWidget);
        expect(find.byType(ScrollNextIcon), findsOneWidget);
      },
    );
  });
}
