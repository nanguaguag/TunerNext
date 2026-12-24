import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/instruments/instrument.dart';
import '../../domain/instruments/instrument_io.dart';
import '../../domain/metronome/scene.dart';
import '../../domain/metronome/scene_io.dart';
import '../../domain/scala/scala_parser.dart';
import '../../domain/scala/scala_scale.dart';
import '../../domain/stretch_tuning/stretch_tuning.dart';
import '../../domain/stretch_tuning/stretch_tuning_io.dart';

enum IncomingFileKind { instruments, temperaments, stretchTunings, scenes }

class IncomingTextFile {
  const IncomingTextFile(this.name, this.bytes);

  final String name;
  final Uint8List bytes;

  static IncomingTextFile fromPlatformEvent(Object? event) {
    if (event is! Map) throw const FormatException('Invalid file event');
    if (event['error'] != null) {
      throw FormatException('${event['error']}');
    }
    final name = event['name'];
    final bytes = event['bytes'];
    if (name is! String || bytes is! Uint8List) {
      throw const FormatException('Invalid file event');
    }
    if (bytes.length > 2 * 1024 * 1024) {
      throw const FormatException('Text import exceeds 2 MiB');
    }
    return IncomingTextFile(name, bytes);
  }

  IncomingFileContents parse() {
    final content = utf8.decode(bytes);
    if (content.trim().isEmpty) throw const FormatException('Empty file');

    // Scene files have a fixed-width header. Do not let a damaged scene
    // archive fall through to the tuner's more permissive text parsers.
    if (SceneIO.looksLikeArchive(content)) {
      final scenes = SceneIO.deserialize(content);
      if (scenes.isEmpty) throw const FormatException('Empty scene file');
      return IncomingFileContents.scenes(scenes);
    }
    // A filename may be absent from ACTION_SEND.
    final instruments = InstrumentIO.stringToInstruments(content);
    if (instruments.isOk && instruments.instruments.isNotEmpty) {
      return IncomingFileContents.instruments(instruments.instruments);
    }
    final scales = const ScalaParser().parseScl(content);
    if (scales.isOk && scales.scales.isNotEmpty) {
      return IncomingFileContents.temperaments(scales.scales);
    }
    final stretch = StretchTuningIO.parseStretchTunings(content);
    if (stretch.isOk && stretch.stretchTunings.isNotEmpty) {
      return IncomingFileContents.stretchTunings(stretch.stretchTunings);
    }
    throw FormatException('Unsupported or invalid text file: $name');
  }
}

class IncomingFileContents {
  const IncomingFileContents._(
    this.kind, {
    this.instruments = const [],
    this.scales = const [],
    this.stretchTunings = const [],
    this.scenes = const [],
  });

  factory IncomingFileContents.instruments(List<Instrument> value) =>
      IncomingFileContents._(IncomingFileKind.instruments, instruments: value);

  factory IncomingFileContents.scenes(List<PracticeScene> value) =>
      IncomingFileContents._(IncomingFileKind.scenes, scenes: value);

  factory IncomingFileContents.temperaments(List<ScalaScale> value) =>
      IncomingFileContents._(IncomingFileKind.temperaments, scales: value);

  factory IncomingFileContents.stretchTunings(List<StretchTuning> value) =>
      IncomingFileContents._(
        IncomingFileKind.stretchTunings,
        stretchTunings: value,
      );

  final IncomingFileKind kind;
  final List<Instrument> instruments;
  final List<ScalaScale> scales;
  final List<StretchTuning> stretchTunings;
  final List<PracticeScene> scenes;
  int get count => switch (kind) {
    IncomingFileKind.instruments => instruments.length,
    IncomingFileKind.temperaments => scales.length,
    IncomingFileKind.stretchTunings => stretchTunings.length,
    IncomingFileKind.scenes => scenes.length,
  };
}

class IncomingFileBridge {
  const IncomingFileBridge();

  static const _methodChannel = MethodChannel('de.moekadu.tuner/platform');
  static const _eventChannel = EventChannel('de.moekadu.tuner/opened_file');

  Stream<Object?> get openedFiles => _eventChannel.receiveBroadcastStream();

  Future<Object?> getInitialOpenFile() async =>
      _methodChannel.invokeMethod<Object?>('getInitialOpenFile');
}
