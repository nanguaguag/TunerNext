import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';

/// Outcome status of a WAV file export operation.
enum WavExportStatus {
  /// WAV bytes were saved to a user-selected location.
  saved,

  /// The user dismissed the save file dialog.
  cancelled,

  /// No audio samples were available in the snapshot buffer.
  empty,

  /// Saving failed due to a platform or I/O error.
  failed,
}

/// Immutable result describing a completed [WavExportHelper.exportWav] attempt.
class WavExportResult {
  const WavExportResult({
    required this.status,
    this.uri,
    this.byteCount = 0,
    this.fileName,
    this.errorMessage,
  });

  final WavExportStatus status;
  final Uri? uri;
  final int byteCount;
  final String? fileName;
  final String? errorMessage;
}

/// Callback signature matching [FilePicker.saveFile] for testable WAV persistence.
typedef WavSaveHandler =
    Future<Uri?> Function({
      required String fileName,
      required Uint8List bytes,
      required String mimeType,
      String? dialogTitle,
    });

/// Helper responsible for persisting captured WAV snapshots to user-selected files.
class WavExportHelper {
  WavExportHelper._();

  /// Formats a timestamped default filename for WAV exports.
  static String defaultFileName([DateTime? now]) {
    final t = now ?? DateTime.now();
    String p2(int v) => v.toString().padLeft(2, '0');
    return 'tuner_${t.year}${p2(t.month)}${p2(t.day)}_'
        '${p2(t.hour)}${p2(t.minute)}${p2(t.second)}.wav';
  }

  /// Writes [wavBytes] to disk via [FilePicker.saveFile] (or an injected [saveHandler]).
  static Future<WavExportResult> exportWav(
    Uint8List? wavBytes, {
    String? fileName,
    WavSaveHandler? saveHandler,
  }) async {
    if (wavBytes == null || wavBytes.isEmpty) {
      return const WavExportResult(status: WavExportStatus.empty, byteCount: 0);
    }

    final resolvedName = (fileName != null && fileName.isNotEmpty)
        ? fileName
        : defaultFileName();
    final handler = saveHandler ?? _defaultSaveHandler;

    try {
      final uri = await handler(
        fileName: resolvedName,
        bytes: wavBytes,
        mimeType: 'audio/wav',
        dialogTitle: 'Export WAV Snapshot',
      );
      if (uri == null) {
        return WavExportResult(
          status: WavExportStatus.cancelled,
          byteCount: wavBytes.lengthInBytes,
          fileName: resolvedName,
        );
      }
      return WavExportResult(
        status: WavExportStatus.saved,
        uri: uri,
        byteCount: wavBytes.lengthInBytes,
        fileName: resolvedName,
      );
    } catch (e) {
      return WavExportResult(
        status: WavExportStatus.failed,
        byteCount: wavBytes.lengthInBytes,
        fileName: resolvedName,
        errorMessage: e.toString(),
      );
    }
  }

  static Future<Uri?> _defaultSaveHandler({
    required String fileName,
    required Uint8List bytes,
    required String mimeType,
    String? dialogTitle,
  }) {
    return FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
      dialogTitle: dialogTitle,
    );
  }
}
