import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';

/// Outcome status of a share operation via [ShareHelper].
enum ShareStatus {
  /// Dispatched cleanly through the native platform share sheet.
  shared,

  /// Platform lacks a native share channel (e.g. desktop); fell back to Save dialog.
  savedFallback,

  /// User dismissed the fallback file save dialog.
  cancelled,

  /// Payload was empty so nothing was shared.
  empty,

  /// Sharing failed due to a platform or I/O error.
  failed,
}

/// Immutable result of calling [ShareHelper.shareBytes] or [ShareHelper.shareText].
class ShareResult {
  const ShareResult({
    required this.status,
    this.fileName,
    this.byteCount = 0,
    this.savedUri,
    this.errorMessage,
  });

  final ShareStatus status;
  final String? fileName;
  final int byteCount;
  final Uri? savedUri;
  final String? errorMessage;
}

/// Testable hook for invoking the native OS share sheet MethodChannel.
typedef NativeShareInvoker =
    Future<bool> Function({
      required Uint8List bytes,
      required String fileName,
      required String mimeType,
      String? subject,
      String? text,
    });

/// Testable hook for fallback file saving when no native share handler exists.
typedef ShareSaveFallbackHandler =
    Future<Uri?> Function({
      required String fileName,
      required Uint8List bytes,
      required String mimeType,
      String? dialogTitle,
    });

/// Cross-platform helper sharing exported tuner files (.wav, .scl, .st, .txt).
///
/// On Android, dispatches to `MainActivity`'s `FileProvider` `Intent.ACTION_SEND`
/// chooser via `de.moekadu.tuner/platform` (`shareFile`). On desktop/unsupported
/// platforms or when the native channel throws [MissingPluginException], falls
/// back cleanly to [FilePicker.saveFile].
class ShareHelper {
  ShareHelper._();

  static const MethodChannel _platformChannel = MethodChannel(
    'de.moekadu.tuner/platform',
  );

  /// Shares UTF-8 plain text written as [fileName] (e.g. `.scl`, `.st`, `.txt`).
  static Future<ShareResult> shareText({
    required String content,
    required String fileName,
    String mimeType = 'text/plain',
    String? subject,
    NativeShareInvoker? nativeShareInvoker,
    ShareSaveFallbackHandler? fallbackSaveHandler,
  }) {
    if (content.isEmpty) {
      return Future.value(
        ShareResult(
          status: ShareStatus.empty,
          fileName: fileName,
          byteCount: 0,
        ),
      );
    }
    final bytes = Uint8List.fromList(utf8.encode(content));
    return shareBytes(
      bytes: bytes,
      fileName: fileName,
      mimeType: mimeType,
      subject: subject,
      nativeShareInvoker: nativeShareInvoker,
      fallbackSaveHandler: fallbackSaveHandler,
    );
  }

  /// Shares raw [bytes] as [fileName] with MIME type [mimeType].
  static Future<ShareResult> shareBytes({
    required Uint8List? bytes,
    required String fileName,
    String mimeType = 'application/octet-stream',
    String? subject,
    String? text,
    NativeShareInvoker? nativeShareInvoker,
    ShareSaveFallbackHandler? fallbackSaveHandler,
  }) async {
    if (bytes == null || bytes.isEmpty) {
      return ShareResult(
        status: ShareStatus.empty,
        fileName: fileName,
        byteCount: 0,
      );
    }

    final resolvedName = fileName.trim().isEmpty
        ? 'tuner_export.dat'
        : fileName;
    final nativeInvoker = nativeShareInvoker ?? _defaultNativeShare;
    final fallbackSaver = fallbackSaveHandler ?? _defaultFallbackSave;

    try {
      final launched = await nativeInvoker(
        bytes: bytes,
        fileName: resolvedName,
        mimeType: mimeType,
        subject: subject,
        text: text,
      );
      if (launched) {
        return ShareResult(
          status: ShareStatus.shared,
          fileName: resolvedName,
          byteCount: bytes.lengthInBytes,
        );
      }
      return ShareResult(
        status: ShareStatus.cancelled,
        fileName: resolvedName,
        byteCount: bytes.lengthInBytes,
      );
    } on MissingPluginException {
      // Desktop / host platform has no Android shareFile channel; fall back to Save dialog.
    } on PlatformException catch (e) {
      if (e.code != 'UNIMPLEMENTED') {
        return ShareResult(
          status: ShareStatus.failed,
          fileName: resolvedName,
          byteCount: bytes.lengthInBytes,
          errorMessage: e.message ?? e.code,
        );
      }
    } catch (e) {
      return ShareResult(
        status: ShareStatus.failed,
        fileName: resolvedName,
        byteCount: bytes.lengthInBytes,
        errorMessage: e.toString(),
      );
    }

    try {
      final savedPath = await fallbackSaver(
        fileName: resolvedName,
        bytes: bytes,
        mimeType: mimeType,
        dialogTitle: subject ?? resolvedName,
      );
      if (savedPath == null) {
        return ShareResult(
          status: ShareStatus.cancelled,
          fileName: resolvedName,
          byteCount: bytes.lengthInBytes,
        );
      }
      return ShareResult(
        status: ShareStatus.savedFallback,
        fileName: resolvedName,
        byteCount: bytes.lengthInBytes,
        savedUri: savedPath,
      );
    } catch (e) {
      return ShareResult(
        status: ShareStatus.failed,
        fileName: resolvedName,
        byteCount: bytes.lengthInBytes,
        errorMessage: e.toString(),
      );
    }
  }

  static Future<bool> _defaultNativeShare({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    String? subject,
    String? text,
  }) async {
    final result = await _platformChannel.invokeMethod<bool>('shareFile', {
      'bytes': bytes,
      'fileName': fileName,
      'mimeType': mimeType,
      'subject': subject,
      'text': text,
    });
    return result ?? true;
  }

  static Future<Uri?> _defaultFallbackSave({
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
