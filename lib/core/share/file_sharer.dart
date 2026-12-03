import 'dart:io';

import 'package:flutter/painting.dart' show Rect;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Writes text files to the temp folder and opens the share sheet for them.
/// Tests replace it, since the share sheet is a platform view.
class FileSharer {
  /// Creates the sharer. [dir] replaces the temp folder (tests).
  const new({this.dir});

  /// Folder for the files; null is the app's temp folder.
  final String? dir;

  /// Shares [files] (name to text). [origin] anchors the sheet on iPad. The
  /// temp files are deleted once the share sheet returns, or fails.
  Future<void> share(Map<String, String> files, {Rect? origin}) async {
    final base = dir ?? (await getTemporaryDirectory()).path;
    final paths = <String>[];
    try {
      for (final MapEntry(:key, :value) in files.entries) {
        final path = p.join(base, key);
        paths.add(path);
        await File(path).writeAsString(value, flush: true);
      }
      await present(paths, origin: origin);
    } finally {
      for (final f in paths) {
        final file = File(f);
        if (file.existsSync()) file.deleteSync();
      }
    }
  }

  /// Opens the share sheet for the files at [paths]. Tests replace it.
  Future<void> present(List<String> paths, {Rect? origin}) =>
      SharePlus.instance.share(
        ShareParams(
          files: [for (final f in paths) XFile(f, mimeType: 'text/csv')],
          sharePositionOrigin: origin,
        ),
      );
}
