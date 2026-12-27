import 'dart:convert' show utf8;
import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';

/// The most bytes of a text file a preview reads; a tile shows only a few
/// lines of it.
const int _textPrefixLength = 4096;

/// Which layers a preview draws for its item.
enum MediaPreviewLook { image, video, audio, text, file }

/// The look of an item, with the text its text look shows.
class MediaPreviewContent {
  const new(this.look, {this.text});

  /// Which layers to draw.
  final MediaPreviewLook look;

  /// The first lines of a text file; null for every other look.
  final String? text;
}

/// What [item] draws. A file with a cover draws as a picture, and a text
/// file with no text to show draws as a file.
MediaPreviewContent mediaPreviewContentOf(MediaViewerItem item) {
  if (item.isVideo) return const MediaPreviewContent(MediaPreviewLook.video);
  final file = item.file;
  if (!item.isFile || file == null || item.picture != null) {
    return const MediaPreviewContent(MediaPreviewLook.image);
  }
  final kind = previewKindOf(file);
  if (kind == MediaViewerPreviewKind.audio) {
    return const MediaPreviewContent(MediaPreviewLook.audio);
  }
  final text = kind == MediaViewerPreviewKind.text
      ? mediaPreviewTextOf(file)
      : null;
  return text == null
      ? const MediaPreviewContent(MediaPreviewLook.file)
      : MediaPreviewContent(MediaPreviewLook.text, text: text);
}

/// The start of the text in [file], with line feeds as its line ends; null for
/// a file whose bytes are not in memory, are empty, or are not UTF-8.
///
/// Reads the first 4,096 bytes only, so a file that breaks later still has
/// text.
String? mediaPreviewTextOf(MediaViewerFile? file) {
  if (file is! MediaViewerBytesFile) return null;
  final bytes = file.bytes;
  var end = bytes.length;
  if (end > _textPrefixLength) {
    end = _textPrefixLength;
    // A continuation byte at the cut belongs to a character past it.
    while (end > 0 && bytes[end] & 0xC0 == 0x80) {
      end--;
    }
  }
  try {
    final text = utf8.decode(Uint8List.sublistView(bytes, 0, end));
    return text.isEmpty ? null : text.replaceAll('\r\n', '\n');
  } on FormatException {
    return null;
  }
}
