import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/audio/audio_file_loader.dart';
import 'package:tuner_flutter/audio/wave_writer.dart';

void main() {
  Uint8List wavWithChunks(List<(String, Uint8List)> chunks) {
    final body = BytesBuilder()..add('WAVE'.codeUnits);
    for (final (id, data) in chunks) {
      body
        ..add(id.codeUnits)
        ..add(
          (ByteData(
            4,
          )..setUint32(0, data.length, Endian.little)).buffer.asUint8List(),
        )
        ..add(data);
      if (data.length.isOdd) body.addByte(0);
    }
    final riffBody = body.toBytes();
    return (BytesBuilder()
          ..add('RIFF'.codeUnits)
          ..add(
            (ByteData(4)..setUint32(0, riffBody.length, Endian.little)).buffer
                .asUint8List(),
          )
          ..add(riffBody))
        .toBytes();
  }

  Uint8List fmt(int bits, {int format = 1, int channels = 1, int rate = 8000}) {
    final bytes = ByteData(16)
      ..setUint16(0, format, Endian.little)
      ..setUint16(2, channels, Endian.little)
      ..setUint32(4, rate, Endian.little)
      ..setUint32(8, rate * channels * (bits ~/ 8), Endian.little)
      ..setUint16(12, channels * (bits ~/ 8), Endian.little)
      ..setUint16(14, bits, Endian.little);
    return bytes.buffer.asUint8List();
  }

  Uint8List extensibleFmt({
    required int subformat,
    int channels = 1,
    int validBits = 32,
  }) {
    final bytes = ByteData(40)
      ..setUint16(0, 0xfffe, Endian.little)
      ..setUint16(2, channels, Endian.little)
      ..setUint32(4, 8000, Endian.little)
      ..setUint32(8, 8000 * channels * 4, Endian.little)
      ..setUint16(12, channels * 4, Endian.little)
      ..setUint16(14, 32, Endian.little)
      ..setUint16(16, 22, Endian.little)
      ..setUint16(18, validBits, Endian.little)
      ..setUint32(20, 0, Endian.little)
      ..setUint32(24, subformat, Endian.little);
    const guidTail = [0, 0, 16, 0, 128, 0, 0, 170, 0, 56, 155, 113];
    for (var i = 0; i < guidTail.length; i++) {
      bytes.setUint8(28 + i, guidTail[i]);
    }
    return bytes.buffer.asUint8List();
  }

  Uint8List rf64Wav(Uint8List samples) {
    final format = fmt(16);
    final riffSize = 4 + (8 + 28) + (8 + format.length) + 8 + samples.length;
    final ds64 = ByteData(28)
      ..setUint64(0, riffSize, Endian.little)
      ..setUint64(8, samples.length, Endian.little)
      ..setUint64(16, samples.length ~/ 2, Endian.little)
      ..setUint32(24, 0, Endian.little);
    final body = BytesBuilder()
      ..add('WAVE'.codeUnits)
      ..add('ds64'.codeUnits)
      ..add((ByteData(4)..setUint32(0, 28, Endian.little)).buffer.asUint8List())
      ..add(ds64.buffer.asUint8List())
      ..add('fmt '.codeUnits)
      ..add(
        (ByteData(
          4,
        )..setUint32(0, format.length, Endian.little)).buffer.asUint8List(),
      )
      ..add(format)
      ..add('data'.codeUnits)
      ..add(
        (ByteData(
          4,
        )..setUint32(0, 0xffffffff, Endian.little)).buffer.asUint8List(),
      )
      ..add(samples);
    return (BytesBuilder()
          ..add('RF64'.codeUnits)
          ..add(
            (ByteData(
              4,
            )..setUint32(0, 0xffffffff, Endian.little)).buffer.asUint8List(),
          )
          ..add(body.toBytes()))
        .toBytes();
  }

  group('AudioFileLoader Unit Tests', () {
    test('Roundtrip 32-bit float WAV encoding and decoding', () {
      const sampleRate = 44100;
      const durationSec = 0.5;
      final numSamples = (sampleRate * durationSec).toInt();
      final original = Float32List(numSamples);

      // 440 Hz Sine wave
      for (var i = 0; i < numSamples; i++) {
        original[i] = math.sin(2 * math.pi * 440.0 * i / sampleRate) * 0.8;
      }

      final wavBytes = WaveWriter.encodeWavBytes(
        data: original,
        sampleRate: sampleRate,
      );

      final decoded = AudioFileLoader.decodeWavBytes(wavBytes);
      expect(decoded.sampleRate, equals(sampleRate));
      expect(decoded.samples.length, equals(numSamples));
      expect(decoded.duration.inMilliseconds, equals(500));

      for (var i = 0; i < numSamples; i++) {
        expect(decoded.samples[i], closeTo(original[i], 1e-5));
      }
    });

    test('Decodes synthetic 16-bit PCM WAV correctly', () {
      const sampleRate = 22050;
      const numSamples = 100;
      final pcmBytes = BytesBuilder();

      // RIFF header
      pcmBytes.add('RIFF'.codeUnits);
      final fileSize = 36 + numSamples * 2;
      final bData = ByteData(4)..setUint32(0, fileSize, Endian.little);
      pcmBytes.add(bData.buffer.asUint8List());
      pcmBytes.add('WAVE'.codeUnits);

      // fmt subchunk
      pcmBytes.add('fmt '.codeUnits);
      final fmtSize = ByteData(4)..setUint32(0, 16, Endian.little);
      pcmBytes.add(fmtSize.buffer.asUint8List());

      final fmtData = ByteData(16)
        ..setUint16(0, 1, Endian.little) // PCM
        ..setUint16(2, 1, Endian.little) // 1 channel
        ..setUint32(4, sampleRate, Endian.little)
        ..setUint32(8, sampleRate * 2, Endian.little) // byteRate
        ..setUint16(12, 2, Endian.little) // blockAlign
        ..setUint16(14, 16, Endian.little); // bitsPerSample
      pcmBytes.add(fmtData.buffer.asUint8List());

      // data subchunk
      pcmBytes.add('data'.codeUnits);
      final dataChunkSize = ByteData(4)
        ..setUint32(0, numSamples * 2, Endian.little);
      pcmBytes.add(dataChunkSize.buffer.asUint8List());

      // Samples: ramp from -0.5 to +0.5
      final sampleBytes = ByteData(numSamples * 2);
      for (var i = 0; i < numSamples; i++) {
        final val = (i / numSamples) - 0.5;
        final int16Val = (val * 32767.0).round().clamp(-32768, 32767);
        sampleBytes.setInt16(i * 2, int16Val, Endian.little);
      }
      pcmBytes.add(sampleBytes.buffer.asUint8List());

      final decoded = AudioFileLoader.decodeWavBytes(pcmBytes.toBytes());
      expect(decoded.sampleRate, equals(sampleRate));
      expect(decoded.samples.length, equals(numSamples));
      expect(decoded.samples[0], closeTo(-0.5, 0.01));
      expect(decoded.samples[numSamples - 1], closeTo(0.49, 0.02));
    });

    test('Sanitizes non-finite 32-bit float WAV samples', () {
      final samples = ByteData(16)
        ..setFloat32(0, double.nan, Endian.little)
        ..setFloat32(4, double.infinity, Endian.little)
        ..setFloat32(8, double.negativeInfinity, Endian.little)
        ..setFloat32(12, 0.25, Endian.little);
      final decoded = AudioFileLoader.decodeWavBytes(
        wavWithChunks([
          ('fmt ', fmt(32, format: 3)),
          ('data', samples.buffer.asUint8List()),
        ]),
      );
      expect(decoded.samples, orderedEquals([0.0, 1.0, -1.0, 0.25]));
    });

    test('Throws on corrupted or truncated WAV data', () {
      expect(
        () => AudioFileLoader.decodeWavBytes(Uint8List(10)),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => AudioFileLoader.decodeWavBytes(Uint8List(50)),
        throwsA(isA<FormatException>()),
      );
    });

    test('Decodes unsigned 8-bit PCM with a non-standard chunk order', () {
      final wav = wavWithChunks([
        ('JUNK', Uint8List.fromList([1, 2, 3])),
        ('fmt ', fmt(8)),
        ('data', Uint8List.fromList([0, 128, 255])),
      ]);
      final decoded = AudioFileLoader.decodeWavBytes(wav);
      expect(decoded.samples, orderedEquals([-1.0, 0.0, 127 / 128]));
    });

    test('Decodes signed 24-bit PCM including its negative endpoint', () {
      final wav = wavWithChunks([
        ('fmt ', fmt(24)),
        ('data', Uint8List.fromList([0, 0, 128, 0, 0, 64])),
      ]);
      final decoded = AudioFileLoader.decodeWavBytes(wav);
      expect(decoded.samples[0], -1.0);
      expect(decoded.samples[1], 0.5);
    });

    test('Decodes 32-bit integer PCM and data-before-fmt chunk order', () {
      final pcm = ByteData(8)
        ..setInt32(0, -2147483648, Endian.little)
        ..setInt32(4, 1073741824, Endian.little);
      final wav = wavWithChunks([
        ('data', pcm.buffer.asUint8List()),
        ('fmt ', fmt(32)),
      ]);
      final decoded = AudioFileLoader.decodeWavBytes(wav);
      expect(decoded.samples, orderedEquals([-1.0, 0.5]));
    });

    test('Decodes standard extensible PCM and float subformats', () {
      final pcm = ByteData(4)..setInt32(0, 1073741824, Endian.little);
      final extensiblePcm = AudioFileLoader.decodeWavBytes(
        wavWithChunks([
          ('fmt ', extensibleFmt(subformat: 1)),
          ('data', pcm.buffer.asUint8List()),
        ]),
      );
      expect(extensiblePcm.samples.single, 0.5);

      final padded24BitSample = ByteData(4)
        ..setInt32(0, 1073741952, Endian.little);
      final valid24BitPcm = AudioFileLoader.decodeWavBytes(
        wavWithChunks([
          ('fmt ', extensibleFmt(subformat: 1, validBits: 24)),
          ('data', padded24BitSample.buffer.asUint8List()),
        ]),
      );
      expect(valid24BitPcm.samples.single, 0.5);

      final float = ByteData(4)..setFloat32(0, -0.25, Endian.little);
      final extensibleFloat = AudioFileLoader.decodeWavBytes(
        wavWithChunks([
          ('fmt ', extensibleFmt(subformat: 3)),
          ('data', float.buffer.asUint8List()),
        ]),
      );
      expect(extensibleFloat.samples.single, -0.25);
    });

    test('Rejects incomplete frames and invalid RF64 metadata', () {
      final partialFrame = wavWithChunks([
        ('fmt ', fmt(16, channels: 2)),
        ('data', Uint8List.fromList([0, 0, 1])),
      ]);
      expect(
        () => AudioFileLoader.decodeWavBytes(partialFrame),
        throwsFormatException,
      );
      final badAlignmentFmt = fmt(16);
      ByteData.sublistView(badAlignmentFmt).setUint16(12, 1, Endian.little);
      final badAlignment = wavWithChunks([
        ('fmt ', badAlignmentFmt),
        ('data', Uint8List.fromList([0, 0])),
      ]);
      expect(
        () => AudioFileLoader.decodeWavBytes(badAlignment),
        throwsFormatException,
      );
      final truncatedHeader = Uint8List.fromList([
        ...wavWithChunks([('fmt ', fmt(16)), ('data', Uint8List(0))]),
        0x01,
      ]);
      expect(
        () => AudioFileLoader.decodeWavBytes(truncatedHeader),
        throwsFormatException,
      );

      final invalidGuid = extensibleFmt(subformat: 1)..[39] = 0;
      final unsupported = wavWithChunks([
        ('fmt ', invalidGuid),
        ('data', Uint8List(4)),
      ]);
      expect(
        () => AudioFileLoader.decodeWavBytes(unsupported),
        throwsFormatException,
      );
      final invalidRf64 = Uint8List.fromList([
        ...'RF64'.codeUnits,
        0xff,
        0xff,
        0xff,
        0xff,
        ...'WAVE'.codeUnits,
      ]);
      expect(
        () => AudioFileLoader.decodeWavBytes(invalidRf64),
        throwsFormatException,
      );
    });

    test('Decodes small RF64 files through ds64 64-bit chunk sizes', () {
      final samples = ByteData(4)
        ..setInt16(0, -16384, Endian.little)
        ..setInt16(2, 8192, Endian.little);
      final decoded = AudioFileLoader.decodeWavBytes(
        rf64Wav(samples.buffer.asUint8List()),
      );
      expect(decoded.samples, orderedEquals([-0.5, 0.25]));
    });

    test(
      'Rejects missing format or truncated chunks without fixed-offset fallback',
      () {
        final missingFmt = wavWithChunks([
          ('data', Uint8List.fromList([0, 0])),
        ]);
        expect(
          () => AudioFileLoader.decodeWavBytes(missingFmt),
          throwsFormatException,
        );

        final truncatedChunk = Uint8List.fromList([
          ...'RIFF'.codeUnits,
          40,
          0,
          0,
          0,
          ...'WAVE'.codeUnits,
          ...'data'.codeUnits,
          8,
          0,
          0,
          0,
          1,
          2,
        ]);
        expect(
          () => AudioFileLoader.decodeWavBytes(truncatedChunk),
          throwsFormatException,
        );
      },
    );
  });
}
