import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/core/import/incoming_text_file.dart';
import 'package:tuner_flutter/domain/instruments/instrument.dart';
import 'package:tuner_flutter/domain/instruments/instrument_io.dart';

void main() {
  IncomingTextFile file(String name, String content) =>
      IncomingTextFile(name, Uint8List.fromList(utf8.encode(content)));

  test(
    'recognizes each Kotlin-compatible text format without relying on extension',
    () {
      final instrumentText = InstrumentIO.instrumentsListToString([
        const Instrument(name: 'Custom', stableId: 42, isChromatic: true),
      ]);
      expect(
        file('unknown.txt', instrumentText).parse().kind,
        IncomingFileKind.instruments,
      );
      expect(
        file(
          'unknown.txt',
          '! demo.scl\nDemo\n2\n!\n700.0\n2/1\n',
        ).parse().kind,
        IncomingFileKind.temperaments,
      );
      expect(
        file(
          'unknown.txt',
          '# version=2.0.0\n\n# Curve\n# Desc\n440.0 2.0\n',
        ).parse().kind,
        IncomingFileKind.stretchTunings,
      );
    },
  );

  test('rejects empty, invalid, oversized and native error events', () {
    expect(() => file('empty.txt', '').parse(), throwsFormatException);
    expect(
      () => file('bad.txt', 'not a tuning').parse(),
      throwsFormatException,
    );
    expect(
      () => IncomingTextFile.fromPlatformEvent({
        'name': 'large.txt',
        'bytes': Uint8List(2 * 1024 * 1024 + 1),
      }),
      throwsFormatException,
    );
    expect(
      () => IncomingTextFile.fromPlatformEvent({'error': 'Read denied'}),
      throwsFormatException,
    );
  });
}
