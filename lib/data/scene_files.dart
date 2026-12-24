import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../core/share/share_helper.dart';

typedef SceneFile = ({String name, Uint8List bytes});

/// Keep document URIs in the platform picker, including cloud-backed files.
class SceneFiles {
  const SceneFiles();

  Future<SceneFile?> pick() async {
    final picked = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['txt'],
    );
    if (picked.isEmpty) return null;
    final file = picked.single;
    return (name: file.name, bytes: await file.readAsBytes());
  }

  Future<Uri?> write(String contents) => FilePicker.saveFile(
    fileName: 'metronome.txt',
    bytes: Uint8List.fromList(utf8.encode(contents)),
    mimeType: 'text/plain',
  );

  Future<ShareResult> share(String contents) => ShareHelper.shareText(
    fileName: 'metronome-scenes.txt',
    content: contents,
  );
}
