import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_file_name.dart';

const String _textType = 'text/plain; charset=utf-8';
const String _pdfType = 'application/pdf';

/// Whether [file] is of a kind a browser tab may show: a picture, a PDF, a
/// video, audio, or text.
///
/// HTML and SVG are of no such kind, since their scripts would run in the
/// app's own origin. [canPlay] answers whether the browser may play the type a
/// video or audio tab would get: it downloads one it cannot, and leaves the tab
/// empty.
bool canShowInTab(
  MediaViewerFile file, {
  required bool Function(String mimeType) canPlay,
}) => switch (previewKindOf(file)) {
  // A HEIC or HEIF picture is one most browsers download.
  MediaViewerPreviewKind.image => !const {
    'image/heic',
    'image/heif',
  }.contains(safeMimeType(file)),
  MediaViewerPreviewKind.pdf || MediaViewerPreviewKind.text => true,
  MediaViewerPreviewKind.video ||
  MediaViewerPreviewKind.audio => canPlay(_playerTypeOf(file)),
  MediaViewerPreviewKind.none => false,
};

/// The type a tab is told for [bytes] of a [file] that [canShowInTab], or null
/// when the bytes are not of its kind.
///
/// The type comes from this package's own lists, never from the sender's text.
/// A picture and a PDF are told apart by the bytes they start with.
String? tabMimeTypeOf(MediaViewerFile file, Uint8List bytes) =>
    switch (previewKindOf(file)) {
      MediaViewerPreviewKind.image => _pictureTypeOf(bytes),
      MediaViewerPreviewKind.pdf =>
        _holds(bytes, '%PDF-'.codeUnits) ? _pdfType : null,
      // A browser runs nothing in plain text, whatever the text says.
      MediaViewerPreviewKind.text => _textType,
      MediaViewerPreviewKind.video ||
      MediaViewerPreviewKind.audio => _playerTypeOf(file),
      MediaViewerPreviewKind.none => null,
    };

/// The type of a video or audio [file] by its extension, else the common one
/// of its kind.
String _playerTypeOf(MediaViewerFile file) {
  final type = safeMimeType(file);
  if (type.startsWith('video/') || type.startsWith('audio/')) return type;
  return previewKindOf(file) == MediaViewerPreviewKind.video
      ? 'video/mp4'
      : 'audio/mpeg';
}

/// The type of the picture [bytes] start as, of those every browser shows.
String? _pictureTypeOf(Uint8List bytes) {
  if (_holds(bytes, const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A])) {
    return 'image/png';
  }
  if (_holds(bytes, const [0xFF, 0xD8, 0xFF])) return 'image/jpeg';
  if (_holds(bytes, 'GIF87a'.codeUnits) || _holds(bytes, 'GIF89a'.codeUnits)) {
    return 'image/gif';
  }
  if (_holds(bytes, 'RIFF'.codeUnits) &&
      _holds(bytes, 'WEBP'.codeUnits, at: 8)) {
    return 'image/webp';
  }
  return null;
}

/// Whether [bytes] hold [signature] from the index [at].
bool _holds(Uint8List bytes, List<int> signature, {int at = 0}) {
  if (bytes.length < at + signature.length) return false;
  for (var i = 0; i < signature.length; i++) {
    if (bytes[at + i] != signature[i]) return false;
  }
  return true;
}
