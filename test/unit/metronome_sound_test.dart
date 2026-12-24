import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuner_flutter/audio/audio_file_loader.dart';
import 'package:tuner_flutter/audio/metronome_mixer.dart';
import 'package:tuner_flutter/audio/sound_samples.dart';
import 'package:tuner_flutter/data/sound_files.dart';
import 'package:tuner_flutter/domain/metronome/rhythm.dart';
import 'package:tuner_flutter/domain/metronome/sound_bank.dart';
import 'package:tuner_flutter/state/sound_library.dart';

class _Delayed extends SoundFiles {
  final reading = Completer<Float32List?>();
  @override
  Future<Float32List?> read(String id) => reading.future;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final builtIn = SoundBank.percussion;
  final initial = builtIn[Drum.bass];
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test(
    'Undo restores deleted entries without overriding an explicit preset selection',
    () async {
      final library = SoundLibrary((_) {});
      addTearDown(library.dispose);
      final a = library.save('A', SoundBank.sineWaves.sounds);
      library.select(a.id);
      final removed = library.delete({a.id});
      library.select(SoundBank.percussion.id);
      library.save('B', builtIn.sounds);
      library.undo(removed);
      await library.flush();
      expect(library.active, SoundBank.percussion);
      expect(library.custom.map((b) => b.name), ['A', 'B']);
      expect(
        () => library.save('overwrite', builtIn.sounds, editId: -1),
        throwsStateError,
      );
    },
  );

  test('Broken display preferences do not discard saved sound banks', () async {
    final library = SoundLibrary((_) {});
    addTearDown(library.dispose);
    final bank = library.save('A', SoundBank.sineWaves.sounds);
    library.select(bank.id);
    await library.flush();
    final prefs = await SharedPreferences.getInstance();
    const key = SoundLibrary.preferencesKey;
    final data = jsonDecode(prefs.getString(key)!);
    data['customExpanded'] = 0;
    data.remove('defaultsExpanded');
    await prefs.setString(key, jsonEncode(data));
    final restored = SoundLibrary((_) {});
    addTearDown(restored.dispose);
    await restored.load();
    expect(restored.custom.single.name, 'A');
    expect(restored.active.id, bank.id);
    expect(restored.customExpanded, isTrue);
    expect(restored.defaultsExpanded, isTrue);
    restored.expand(predefined: true);
    await restored.flush();
    expect(jsonDecode(prefs.getString(key)!)['banks'], data['banks']);
  });

  test(
    'Corrupt saved bank identifiers leave the complete existing library intact',
    () async {
      final library = SoundLibrary((_) {});
      addTearDown(library.dispose);
      final a = library.save('A', SoundBank.sineWaves.sounds);
      library.select(a.id);
      await library.flush();
      final prefs = await SharedPreferences.getInstance();
      final data = jsonDecode(prefs.getString(SoundLibrary.preferencesKey)!);
      data['banks'].add(data['banks'].first);
      await prefs.setString(SoundLibrary.preferencesKey, jsonEncode(data));
      await library.load();
      expect(library.saveFailed, isTrue);
      expect(library.active, a);
      expect(library.custom, [a]);
    },
  );

  test(
    'Both reference banks map all seven positions and vibration lengths',
    () {
      expect(SoundBank.defaults.map((b) => b.id), [-1, -2]);
      for (final bank in SoundBank.defaults) {
        expect(bank.sounds.values.map((s) => s.vibrationMs), [
          80,
          65,
          65,
          50,
          35,
          35,
          0,
        ]);
        expect(bank[Drum.rest].source, SoundSource.mute);
        expect(
          jsonEncode(SoundBank.fromJson(jsonDecode(jsonEncode(bank)))),
          jsonEncode(bank),
        );
        expect(() => bank.sounds.clear(), throwsUnsupportedError);
      }
      expect(builtIn.sounds.values.map((s) => s.record), [
        ...Drum.values.take(6),
        null,
      ]);
      final sine = SoundBank.sineWaves.sounds.values;
      expect(sine.map((s) => s.frequency), [
        440,
        523,
        523,
        659,
        783,
        783,
        null,
      ]);
      expect(sine.map((s) => s.seconds), [.1, .1, .2, .1, .1, .3, null]);
    },
  );

  test(
    'Changing source retains per-slot volume and vibration without mutating presets',
    () {
      final sound = initial
          .adjust(volume: .25, vibrationMs: 180)
          .sine(20, 2)
          .mute()
          .imported('sample', 'sample-1-2.wav')
          .builtIn(Drum.sticks);
      expect(sound.volume, .25);
      expect(sound.vibrationMs, 180);
      expect(initial.volume, 1);
      expect(initial.record, Drum.bass);
      for (final make in [
        () => initial.adjust(volume: double.nan),
        () => initial.adjust(volume: -.01),
        () => initial.adjust(vibrationMs: -1),
        () => initial.sine(19.99, 1),
        () => initial.sine(20001, 1),
        () => initial.sine(440, 0),
        () => initial.sine(440, 2.01),
        () => initial.sine(double.nan, 1),
        () => initial.builtIn(Drum.rest),
        () => initial.imported('bad', '../sample-1-2.wav'),
      ]) {
        expect(make, throwsFormatException);
      }
    },
  );

  test(
    'Sine envelope matches the 2 ms attack, 20 ms release and overlapping fades',
    () {
      for (final seconds in [.1, .001, 2.0]) {
        final pcm = SoundSamples.sine(
          initial.sine(523, seconds).adjust(volume: .5),
        );
        final n = (48000 * seconds).round();
        expect(pcm.length, n + 1);
        expect(pcm.first, 0);
        expect(pcm.last, 0);
        for (int i = 1; i < n; i += 7) {
          double fade(int j, int len) => j >= len
              ? 1
              : math.pow(math.sin(math.pi * j / (2 * len)), 2).toDouble();
          final reference =
              .5 *
              math.sin(2 * math.pi * 523 * i / 48000) *
              fade(i, math.min(n, 96)) *
              fade(n - i, math.min(n, 960));
          expect(pcm[i], closeTo(reference, 3e-8));
        }
      }
    },
  );

  SoundClip prepare(Float32List values, int rate) => SoundSamples.prepare(
    DecodedAudio(samples: values, sampleRate: rate, duration: Duration.zero),
  );

  test(
    'Resampling uses ceil frame count, stable DC gain and a low-pass filter before decimation',
    () {
      for (final rate in [8000, 22050, 44100, 48000, 96000]) {
        final dc = Float32List(1999)..fillRange(0, 1999, .25);
        final result = prepare(dc, rate);
        expect(result.samples.length, (dc.length * 48000 / rate).ceil());
        expect(result.samples.every((x) => x == .25), isTrue);
        expect(result.shortened, isFalse);
      }
      final alternating = Float32List.fromList(
        List.generate(2000, (i) => i.isEven ? 1.0 : -1.0),
      );
      final filtered = prepare(alternating, 96000).samples;
      expect(filtered.sublist(50, 950).every((x) => x.abs() < .0001), isTrue);
      final impulse = Float32List(4410)..[441] = 1;
      final out = prepare(impulse, 44100).samples;
      expect(out.length, 4800);
      expect(out.indexOf(out.reduce(math.max)), 480);
      expect(out[480], 1);
    },
  );

  test(
    'Exactly five seconds is retained, extra frames are marked and discarded',
    () {
      for (final rate in [44100, 48000]) {
        final n = rate * 5;
        final values = Float32List(n + 1)..[n] = 1;
        expect(
          prepare(Float32List.sublistView(values, 0, n), rate).shortened,
          isFalse,
        );
        final result = prepare(values, rate);
        expect(result.shortened, isTrue);
        expect(result.samples.length, 240000);
        expect(result.samples.every((v) => v == 0), isTrue);
      }
      expect(() => prepare(Float32List(0), 48000), throwsFormatException);
      expect(
        () => prepare(Float32List.fromList([double.nan]), 48000),
        throwsFormatException,
      );
    },
  );

  test(
    'Changing bank preserves old tails and uses the new mapping on the next onset, including rest',
    () {
      final mixer = MetronomeMixer(
        Rhythm([
          [
            const RhythmNote(),
            const RhythmNote(sound: Drum.rest),
            const RhythmNote(),
          ],
        ]),
        const Tempo(bpm: 120),
        {
          Drum.woodblock: Float32List(24001)
            ..[0] = .125
            ..[24000] = .25,
        },
      );
      expect(mixer.render(24000).first, .125);
      mixer.samples = {
        Drum.rest: Float32List.fromList([.5]),
        Drum.woodblock: Float32List(0),
      };
      expect(mixer.render(24000).first, .75);
      expect(mixer.render(1).single, 0);
      expect(mixer.position(48000).beat, 2);
    },
  );

  test(
    'Content URI decoding persists only private mono WAV and drops missing or damaged samples',
    () async {
      final directory = await Directory.systemTemp.createTemp('sound-test');
      addTearDown(() => directory.delete(recursive: true));
      final files = SoundFiles(directory: directory);
      const channel = MethodChannel('de.moekadu.tuner/platform');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'decodeMetronomeSound');
        expect(call.arguments['path'], 'content://picker/123');
        return {
          'sampleRate': 24000,
          'pcm16Bytes': Uint8List.fromList([0, 64, 0, 64]),
        };
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final result = await files.importFile(Uri.parse('content://picker/123'));
      expect(result.seconds, 4 / 48000);
      expect(result.shortened, isFalse);
      expect(await files.read(result.file), [.5, .5, .5, .5]);
      final wave = File('${directory.path}/${result.file}');
      expect(
        AudioFileLoader.decodeWavBytes(await wave.readAsBytes()).sampleRate,
        48000,
      );
      await wave.writeAsBytes([1, 2, 3]);
      expect(await files.read(result.file), isNull);
      await files.remove({result.file});
      expect(await files.read(result.file), isNull);
      expect(await files.read('../x.wav'), isNull);
    },
  );

  test(
    'Copies keep shared files across edits, deletion, undo and restart',
    () async {
      final directory = await Directory.systemTemp.createTemp('sound-bank');
      addTearDown(() => directory.delete(recursive: true));
      final files = SoundFiles(directory: directory);
      final stored = await files.store((
        samples: Float32List.fromList([.5, -.25]),
        shortened: false,
      ));
      final bank = SoundLibrary((_) {}, files: files);
      addTearDown(bank.dispose);
      final first = bank.save('A', {
        ...builtIn.sounds,
        Drum.claves: initial.imported('A', stored.file).adjust(volume: .5),
      });
      final second = bank.save('B', first.sounds);
      bank.select(second.id);
      bank.save('replaced', builtIn.sounds, editId: first.id);
      bank.expand(predefined: true);
      await bank.releaseUnused();
      expect(await files.read(stored.file), isNotNull);
      await bank.flush();
      late Map<Drum, Float32List> loaded;
      final restored = SoundLibrary((data) => loaded = data, files: files);
      addTearDown(restored.dispose);
      await restored.load();
      expect(restored.active.id, second.id);
      expect(restored.defaultsExpanded, isFalse);
      expect(loaded[Drum.claves], [.25, -.125]);
      final deleted = restored.delete({second.id});
      expect(restored.active.id, -1);
      restored.undo(deleted);
      await restored.flush();
      expect(restored.active.id, second.id);
      await restored.releaseUnused();
      expect(await files.read(stored.file), isNotNull);
      await files.remove({stored.file});
      restored.select(second.id);
      await restored.flush();
      expect(restored.missing, {Drum.claves});
      expect(loaded[Drum.claves], isEmpty);
      expect(loaded[Drum.snare], isNotEmpty);
    },
  );

  test(
    'A slower file read cannot override the latest selected sound bank',
    () async {
      final files = _Delayed();
      final actions = <Map<Drum, Float32List>>[];
      final library = SoundLibrary(actions.add, files: files);
      addTearDown(library.dispose);
      final custom = library.save('Wait', {
        ...builtIn.sounds,
        Drum.bass: initial.imported('test', 'sample-1-2.wav'),
      });
      library.select(custom.id);
      library.select(-2);
      await library.flush();
      files.reading.complete(Float32List.fromList([.5]));
      await Future<void>.delayed(Duration.zero);
      expect(actions.single[Drum.bass]!.length, 4801);
      expect(library.active.id, -2);
    },
  );
}
