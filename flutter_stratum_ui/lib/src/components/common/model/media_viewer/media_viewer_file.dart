import 'package:flutter/foundation.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/media_viewer_file.freezed.dart';

/// The file a media viewer item carries: its bytes, a local path, or a loader.
///
/// [mimeType] decides the preview kind and [byteSize] is the size in bytes;
/// both may be null. The viewer reads a path or calls a loader only when a
/// preview, a clip's first play, or an action needs the file. It previews none
/// over 100 MiB, but a clip on a path plays at any size off the web.
@valueModel
sealed class MediaViewerFile with _$MediaViewerFile {
  /// A file already in memory.
  const factory bytes(
    Uint8List bytes, {
    required String name,
    String? mimeType,
    int? byteSize,
  }) = MediaViewerBytesFile;

  /// A file on the device, read from [path] when needed.
  ///
  /// Never build [path] from a stranger's input, and resolve links first: an
  /// action saves whatever the path leads to.
  const factory path(
    String path, {
    required String name,
    String? mimeType,
    int? byteSize,
  }) = MediaViewerPathFile;

  /// A file the app fetches; [load] reports progress from 0 to 1.
  ///
  /// The viewer holds all the bytes [load] returns, so the app must bound its
  /// own download. Pass [byteSize] when known: the viewer calls no loader to
  /// preview a file that declares more than 100 MiB.
  const factory load(
    Future<Uint8List> Function(ValueChanged<double> onProgress) load, {
    required String name,
    String? mimeType,
    int? byteSize,
  }) = MediaViewerLoadedFile;
}
