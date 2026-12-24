import 'dart:io';
import 'dart:isolate';
import 'dart:math';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../audio/audio_file_loader.dart';
import '../audio/sound_samples.dart';
import '../audio/wave_writer.dart';
import '../domain/metronome/sound_bank.dart';

typedef PickedSound = ({String name, Uri uri});
typedef ImportedSound = ({String file, double seconds, bool shortened});

/// Keep only private, relative identifiers in preferences. Neither a picker
/// grant nor an absolute application directory is needed on the next launch.
class SoundFiles {
  const SoundFiles({this.directory});
  final Directory? directory;

  Future<Directory> get _folder async =>
      directory ??
      Directory(
        '${(await getApplicationSupportDirectory()).path}/imported-sounds',
      );

  Future<PickedSound?> pick() async {
    final files = await FilePicker.pickFiles(type: FileType.audio);
    if (files.isEmpty) return null;
    return (name: files.single.name, uri: files.single.uri);
  }

  Future<ImportedSound> importFile(Uri uri) async {
    final audio = await AudioFileLoader.decodeMetronomeSound(uri);
    final clip = await Isolate.run(() => SoundSamples.prepare(audio));
    return store(clip);
  }

  Future<ImportedSound> store(SoundClip clip) async {
    final folder = await _folder;
    await folder.create(recursive: true);
    final id =
        'sample-${DateTime.now().microsecondsSinceEpoch}-${Random.secure().nextInt(1 << 31)}.wav';
    final file = File('${folder.path}/$id');
    await file.create(exclusive: true);
    try {
      await file.writeAsBytes(
        WaveWriter.encodeWavBytes(
          data: clip.samples,
          sampleRate: SoundSamples.rate,
        ),
        flush: true,
      );
    } catch (_) {
      await file.delete();
      rethrow;
    }
    return (
      file: id,
      seconds: clip.samples.length / SoundSamples.rate,
      shortened: clip.shortened,
    );
  }

  Future<Float32List?> read(String id) async {
    if (!BankSound.validFile.hasMatch(id)) return null;
    try {
      final file = File('${(await _folder).path}/$id');
      if (await file.length() >
          58 + 4 * SoundSamples.rate * SoundSamples.maxSeconds) {
        return null;
      }
      final audio = AudioFileLoader.decodeWavBytes(await file.readAsBytes());
      if (audio.sampleRate != SoundSamples.rate ||
          audio.samples.isEmpty ||
          audio.samples.any((v) => !v.isFinite)) {
        return null;
      }
      return audio.samples;
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    } on RangeError {
      return null;
    }
  }

  // Only remove files allocated by this importer and no longer referenced
  // by a saved bank. Copies share the original file.
  Future<void> remove(Set<String> ids) async {
    if (ids.isEmpty) return;
    final folder = await _folder;
    for (final id in ids.where(BankSound.validFile.hasMatch)) {
      final file = File('${folder.path}/$id');
      if (await file.exists()) await file.delete();
    }
  }
}
