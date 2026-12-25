import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart'
    show MethodChannel, MissingPluginException, PlatformException, rootBundle;

/// Represents decoded uncompressed single-channel float audio data.
class DecodedAudio {
  const DecodedAudio({
    required this.samples,
    required this.sampleRate,
    required this.duration,
  });

  /// Normalized audio samples in range `[-1.0, 1.0]`.
  final Float32List samples;

  /// Audio sample rate in Hertz (e.g. 44100, 48000).
  final int sampleRate;

  /// Duration of the audio track.
  final Duration duration;
}

/// Service capable of decoding WAV audio files and converting media files to PCM.
class AudioFileLoader {
  static const int maxDecodedPcmBytes = 128 * 1024 * 1024;
  const AudioFileLoader();

  /// Maximum file size permitted for offline loading (100 MB) to guard against OOM.
  static const int maxFileSizeBytes = 100 * 1024 * 1024;

  /// Audio file extensions selectable and decodable across supported platforms.
  static const List<String> supportedExtensions = [
    'wav',
    'mp3',
    'aac',
    'm4a',
    'flac',
    'ogg',
    'opus',
    'aiff',
    'aif',
    'caf',
    'mp4',
    'webm',
  ];

  static const MethodChannel _platformChannel = MethodChannel(
    'de.moekadu.tuner/platform',
  );

  /// Decodes raw standard RIFF/WAVE binary bytes into [DecodedAudio].
  /// Supports 8/16/24/32-bit PCM and 32-bit IEEE float WAV (mono or stereo),
  /// including standard WAVE_FORMAT_EXTENSIBLE PCM/float subformats.
  static DecodedAudio decodeWavBytes(Uint8List bytes) {
    if (bytes.lengthInBytes < 12) {
      throw const FormatException(
        'Invalid WAV file: data too short for RIFF header',
      );
    }

    final byteData = ByteData.sublistView(bytes);

    // Validate RIFF header
    final riff = String.fromCharCodes(bytes.sublist(0, 4));
    final wave = String.fromCharCodes(bytes.sublist(8, 12));
    final isRf64 = riff == 'RF64';
    if ((riff != 'RIFF' && !isRf64) || wave != 'WAVE') {
      throw const FormatException(
        'Invalid WAV format: missing RIFF/WAVE signature',
      );
    }
    if (isRf64 && byteData.getUint32(4, Endian.little) != 0xffffffff) {
      throw const FormatException('Invalid RF64 file: missing size sentinel');
    }

    // Parse chunks
    var offset = 12;
    int? audioFormat;
    int? numChannels;
    int? sampleRate;
    int? bitsPerSample;
    int? validBitsPerSample;
    int? blockAlign;
    int? rf64DataSize;
    var hasDs64 = false;
    final rf64ChunkSizes = <String, List<int>>{};
    int dataOffset = -1;
    int dataSize = 0;

    while (offset + 8 <= bytes.lengthInBytes) {
      final chunkId = String.fromCharCodes(bytes.sublist(offset, offset + 4));
      final rawChunkSize = byteData.getUint32(offset + 4, Endian.little);
      offset += 8;
      var chunkSize = rawChunkSize;
      if (chunkId == 'ds64') {
        if (!isRf64 || chunkSize < 28) {
          throw const FormatException(
            'Invalid WAV file: unexpected ds64 chunk',
          );
        }
        if (offset + chunkSize > bytes.lengthInBytes) {
          throw const FormatException(
            'Invalid RF64 file: truncated ds64 chunk',
          );
        }
        final riffSize = byteData.getUint64(offset, Endian.little);
        final dataSize64 = byteData.getUint64(offset + 8, Endian.little);
        if (riffSize > bytes.lengthInBytes - 8 ||
            dataSize64 > bytes.lengthInBytes) {
          throw const FormatException(
            'Invalid RF64 file: ds64 size exceeds file',
          );
        }
        rf64DataSize = dataSize64;
        final tableLength = byteData.getUint32(offset + 24, Endian.little);
        if (28 + tableLength * 12 > chunkSize) {
          throw const FormatException(
            'Invalid RF64 file: truncated ds64 table',
          );
        }
        for (var i = 0; i < tableLength; i++) {
          final entryOffset = offset + 28 + i * 12;
          final id = String.fromCharCodes(
            bytes.sublist(entryOffset, entryOffset + 4),
          );
          final size = byteData.getUint64(entryOffset + 4, Endian.little);
          rf64ChunkSizes.putIfAbsent(id, () => []).add(size);
        }
        hasDs64 = true;
      } else if (rawChunkSize == 0xffffffff) {
        if (!isRf64 || !hasDs64) {
          throw const FormatException(
            'Invalid WAV file: unresolved chunk size',
          );
        }
        if (chunkId == 'data' && rf64DataSize != null) {
          chunkSize = rf64DataSize;
          rf64DataSize = null;
        } else {
          final tableSizes = rf64ChunkSizes[chunkId];
          if (tableSizes == null || tableSizes.isEmpty) {
            throw FormatException(
              'Invalid RF64 file: missing ds64 size for $chunkId',
            );
          }
          chunkSize = tableSizes.removeAt(0);
        }
      }

      if (offset + chunkSize > bytes.lengthInBytes) {
        throw const FormatException(
          'Invalid WAV file: chunk exceeds file size',
        );
      }
      if (chunkId == 'fmt ') {
        if (chunkSize < 16) {
          throw const FormatException(
            'Invalid WAV file: fmt chunk is too short',
          );
        }
        audioFormat = byteData.getUint16(offset, Endian.little);
        numChannels = byteData.getUint16(offset + 2, Endian.little);
        sampleRate = byteData.getUint32(offset + 4, Endian.little);
        blockAlign = byteData.getUint16(offset + 12, Endian.little);
        bitsPerSample = byteData.getUint16(offset + 14, Endian.little);
        validBitsPerSample = bitsPerSample;
        if (audioFormat == 0xfffe) {
          if (chunkSize < 40 ||
              byteData.getUint16(offset + 16, Endian.little) < 22) {
            throw const FormatException(
              'Invalid WAV file: WAVE_FORMAT_EXTENSIBLE fmt chunk is too short',
            );
          }
          const guidTail = [0, 0, 16, 0, 128, 0, 0, 170, 0, 56, 155, 113];
          for (var i = 0; i < guidTail.length; i++) {
            if (byteData.getUint8(offset + 28 + i) != guidTail[i]) {
              throw const FormatException(
                'Unsupported WAVE_FORMAT_EXTENSIBLE subformat GUID',
              );
            }
          }
          final validBits = byteData.getUint16(offset + 18, Endian.little);
          if (validBits == 0 || validBits > bitsPerSample) {
            throw const FormatException(
              'Invalid WAV file: invalid extensible valid-bits value',
            );
          }
          validBitsPerSample = validBits;
          audioFormat = byteData.getUint32(offset + 24, Endian.little);
        }
      } else if (chunkId == 'data') {
        dataOffset = offset;
        dataSize = chunkSize;
      }
      // RIFF chunks are word aligned; the pad byte is not part of chunkSize.
      offset += chunkSize + (chunkSize.isOdd ? 1 : 0);
    }
    if (isRf64 && !hasDs64) {
      throw const FormatException('Invalid RF64 file: missing ds64 chunk');
    }
    if (offset != bytes.lengthInBytes) {
      throw const FormatException('Invalid WAV file: truncated chunk header');
    }

    if (audioFormat == null ||
        numChannels == null ||
        sampleRate == null ||
        bitsPerSample == null ||
        dataOffset < 0) {
      throw const FormatException(
        'Invalid WAV file: missing fmt or data chunk',
      );
    }
    if (numChannels <= 0 || sampleRate <= 0) {
      throw const FormatException(
        'Invalid WAV file: invalid channel count or sample rate',
      );
    }

    Float32List samples;

    final validBits = validBitsPerSample!;
    final bytesPerSample = (bitsPerSample + 7) ~/ 8;
    final expectedBlockAlign = bytesPerSample * numChannels;
    if (blockAlign != expectedBlockAlign ||
        dataSize % expectedBlockAlign != 0) {
      throw const FormatException(
        'Invalid WAV file: data does not contain complete aligned sample frames',
      );
    }

    if (audioFormat == 1 &&
        (bitsPerSample == 8 ||
            bitsPerSample == 16 ||
            bitsPerSample == 24 ||
            bitsPerSample == 32)) {
      final totalPcmSamples = dataSize ~/ bytesPerSample;
      final totalFrames = totalPcmSamples ~/ numChannels;
      samples = Float32List(totalFrames);

      for (var f = 0; f < totalFrames; f++) {
        var sum = 0.0;
        for (var c = 0; c < numChannels; c++) {
          final sIdx = dataOffset + (f * numChannels + c) * bytesPerSample;
          if (bitsPerSample == 8) {
            // 8-bit PCM is unsigned and centered at 128.
            final sample = byteData.getUint8(sIdx) - 128;
            sum +=
                (sample >> (bitsPerSample - validBits)) /
                math.pow(2.0, validBits - 1);
          } else if (bitsPerSample == 16) {
            final sample = byteData.getInt16(sIdx, Endian.little);
            sum +=
                (sample >> (bitsPerSample - validBits)) /
                math.pow(2.0, validBits - 1);
          } else if (bitsPerSample == 24) {
            var value =
                byteData.getUint8(sIdx) |
                (byteData.getUint8(sIdx + 1) << 8) |
                (byteData.getUint8(sIdx + 2) << 16);
            if ((value & 0x800000) != 0) value -= 0x1000000;
            sum +=
                (value >> (bitsPerSample - validBits)) /
                math.pow(2.0, validBits - 1);
          } else {
            final sample = byteData.getInt32(sIdx, Endian.little);
            sum +=
                (sample >> (bitsPerSample - validBits)) /
                math.pow(2.0, validBits - 1);
          }
        }
        samples[f] = (sum / numChannels).clamp(-1.0, 1.0);
      }
    } else if (audioFormat == 3 &&
        bitsPerSample == 32 &&
        validBitsPerSample == 32) {
      // 32-bit IEEE 754 Float
      final totalPcmSamples = dataSize ~/ 4;
      final totalFrames = totalPcmSamples ~/ numChannels;
      samples = Float32List(totalFrames);

      for (var f = 0; f < totalFrames; f++) {
        var sum = 0.0;
        for (var c = 0; c < numChannels; c++) {
          final sIdx = (f * numChannels + c) * 4;
          if (dataOffset + sIdx + 4 <= bytes.lengthInBytes) {
            final sample = byteData.getFloat32(
              dataOffset + sIdx,
              Endian.little,
            );
            if (!sample.isNaN) sum += sample;
          }
        }
        final average = sum / numChannels;
        samples[f] = average.isNaN ? 0.0 : average.clamp(-1.0, 1.0);
      }
    } else {
      throw FormatException(
        'Unsupported WAV encoding: format=$audioFormat, bits=$bitsPerSample, channels=$numChannels',
      );
    }

    final durationSec = samples.isNotEmpty ? samples.length / sampleRate : 0.0;
    return DecodedAudio(
      samples: samples,
      sampleRate: sampleRate,
      duration: Duration(milliseconds: (durationSec * 1000).round()),
    );
  }

  /// Loads and decodes an audio file from Flutter assets bundle.
  static Future<DecodedAudio> loadFromAsset(String assetPath) async {
    final byteData = await rootBundle.load(assetPath);
    final bytes = byteData.buffer.asUint8List(
      byteData.offsetInBytes,
      byteData.lengthInBytes,
    );
    return decodeWavBytes(bytes);
  }

  /// A picker may grant a temporary content URI with no local file path.
  /// Native decoders stop as soon as they see more than five seconds; desktop
  /// platforms without a native channel fall back to [loadFromFile] and keep
  /// at most five seconds plus one sentinel frame so truncation is preserved.
  static Future<DecodedAudio> decodeMetronomeSound(Uri uri) async {
    final pathArg = uri.scheme == 'file' ? uri.toFilePath() : uri.toString();
    PlatformException? nativeError;
    try {
      final result = await _platformChannel.invokeMapMethod<String, Object?>(
        'decodeMetronomeSound',
        {'path': pathArg},
      );
      if (result == null) throw const FormatException('Missing audio data');
      return pcm16BytesToDecodedAudio(
        result['pcm16Bytes'] as Uint8List,
        result['sampleRate'] as int,
      );
    } on MissingPluginException {
      // Desktop / host VM fallback below.
    } on PlatformException catch (e) {
      if (e.code != 'UNIMPLEMENTED') {
        nativeError = e;
      }
    }

    if (uri.scheme.isNotEmpty && uri.scheme != 'file') {
      if (nativeError != null) throw nativeError;
      throw FormatException('Unsupported audio URI scheme: ${uri.scheme}');
    }
    final localPath = uri.scheme == 'file' ? uri.toFilePath() : uri.toString();
    final DecodedAudio decoded;
    try {
      decoded = await loadFromFile(localPath);
    } catch (_) {
      if (nativeError != null) throw nativeError;
      rethrow;
    }
    final limit = decoded.sampleRate * 5 + 1;
    if (decoded.samples.length <= limit) return decoded;
    final trimmed = Float32List.sublistView(decoded.samples, 0, limit);
    final durationSec = trimmed.length / decoded.sampleRate;
    return DecodedAudio(
      samples: trimmed,
      sampleRate: decoded.sampleRate,
      duration: Duration(milliseconds: (durationSec * 1000).round()),
    );
  }

  /// Converts little-endian 16-bit mono PCM bytes returned by native platform
  /// decoders into normalized [DecodedAudio].
  @visibleForTesting
  static DecodedAudio pcm16BytesToDecodedAudio(
    Uint8List pcm16Bytes,
    int sampleRate,
  ) {
    if (pcm16Bytes.lengthInBytes > maxDecodedPcmBytes) {
      throw const FormatException('Decoded PCM exceeds 128 MiB.');
    }
    if (sampleRate <= 0) {
      throw FormatException('Invalid sample rate from decoder: $sampleRate');
    }
    final sampleCount = pcm16Bytes.lengthInBytes ~/ 2;
    if (sampleCount == 0) {
      throw const FormatException('Decoded audio contains zero samples.');
    }
    final byteData = ByteData.sublistView(pcm16Bytes);
    final samples = Float32List(sampleCount);
    for (var i = 0; i < sampleCount; i++) {
      samples[i] = (byteData.getInt16(i * 2, Endian.little) / 32768.0).clamp(
        -1.0,
        1.0,
      );
    }
    final durationSec = samples.length / sampleRate;
    return DecodedAudio(
      samples: samples,
      sampleRate: sampleRate,
      duration: Duration(milliseconds: (durationSec * 1000).round()),
    );
  }

  /// Loads and decodes an audio file from local storage at [path].
  ///
  /// Uses direct RIFF/RF64 decoding for WAV files, native OS media decoders
  /// (`AVFoundation` on macOS/iOS, `MediaExtractor`+`MediaCodec` on Android)
  /// for AAC/M4A/MP3/FLAC/OGG, and system CLI transcoding fallback on host tools.
  static Future<DecodedAudio> loadFromFile(
    String path, {
    int maxBytes = maxFileSizeBytes,
    Future<Map<Object?, Object?>?> Function(String path)? nativeDecoderOverride,
  }) async {
    final file = File(path);
    if (!await file.exists()) {
      throw FileSystemException('Audio file not found at path', path);
    }
    final fileLength = await file.length();
    if (fileLength > maxBytes) {
      final sizeMb = (fileLength / (1024 * 1024)).toStringAsFixed(1);
      final limitMb = (maxBytes / (1024 * 1024)).toStringAsFixed(1);
      throw FormatException(
        'Audio file is too large ($sizeMb MB). Maximum supported size is $limitMb MB.',
      );
    }

    // Inspect magic bytes in case a WAV file was saved without .wav extension.
    bool hasWavSignature = false;
    final raf = await file.open();
    try {
      final header = await raf.read(12);
      if (header.length == 12) {
        final riff = String.fromCharCodes(header.sublist(0, 4));
        final wave = String.fromCharCodes(header.sublist(8, 12));
        hasWavSignature = (riff == 'RIFF' || riff == 'RF64') && wave == 'WAVE';
      }
    } finally {
      try {
        await raf.close();
      } catch (_) {}
    }

    final lower = path.toLowerCase();
    if (lower.endsWith('.wav') || hasWavSignature) {
      final bytes = await file.readAsBytes();
      return decodeWavBytes(bytes);
    }

    // 1. Try native platform decoder (AVFoundation on macOS/iOS, MediaCodec on Android)
    String? nativeDecodeError;
    try {
      final nativeResult = nativeDecoderOverride != null
          ? await nativeDecoderOverride(path)
          : await _platformChannel.invokeMapMethod<Object?, Object?>(
              'decodeAudioFile',
              {'path': path},
            );
      if (nativeResult != null) {
        final sr = nativeResult['sampleRate'];
        final pcmBytes = nativeResult['pcm16Bytes'];
        if (sr is int && pcmBytes is Uint8List) {
          return pcm16BytesToDecodedAudio(pcmBytes, sr);
        }
      }
    } on MissingPluginException {
      // Host VM tests / desktop targets without native channel fall through below.
    } on PlatformException catch (e) {
      if (e.code != 'UNIMPLEMENTED') {
        // A native decoder can reject a container or codec the host transcoder
        // supports. Keep its diagnostic for the final error if fallback fails.
        nativeDecodeError =
            e.message ?? 'Native audio decoding failed: ${e.code}';
      }
    }

    // 2. Fallback transcoding for m4a, aac, mp3, flac, ogg via system tools
    final tempDir = Directory.systemTemp;
    final tempWavPath =
        '${tempDir.path}/tuner_transcode_${DateTime.now().microsecondsSinceEpoch}.wav';

    ProcessResult? result;
    String? fallbackError;
    if (Platform.isMacOS) {
      const afconvertPath = '/usr/bin/afconvert';
      final exe = File(afconvertPath).existsSync()
          ? afconvertPath
          : 'afconvert';
      try {
        result = await Process.run(exe, [
          '-f',
          'WAVE',
          '-d',
          'LEI16',
          '-c',
          '1',
          path,
          tempWavPath,
        ]);
      } catch (error) {
        fallbackError = error.toString();
      }
    }

    if (result == null || result.exitCode != 0) {
      try {
        result = await Process.run('ffmpeg', [
          '-y',
          '-i',
          path,
          '-ac',
          '1',
          '-f',
          'wav',
          tempWavPath,
        ]);
      } catch (error) {
        fallbackError = error.toString();
      }
    }

    final tempFile = File(tempWavPath);
    if (await tempFile.exists()) {
      try {
        if (await tempFile.length() > maxDecodedPcmBytes) {
          throw const FormatException('Decoded audio exceeds 128 MiB.');
        }
        final bytes = await tempFile.readAsBytes();
        return decodeWavBytes(bytes);
      } finally {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
    }

    throw FormatException(
      'Unable to decode audio file: $path. ${nativeDecodeError ?? fallbackError ?? 'Supported formats include WAV, AAC, M4A, MP3, FLAC, and OGG.'}',
    );
  }
}
