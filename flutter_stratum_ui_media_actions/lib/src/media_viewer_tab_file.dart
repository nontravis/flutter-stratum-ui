import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_file_name.dart';

/// A browser tab opened at a press, before its file is ready.
abstract interface class MediaViewerBrowserTab {
  /// Shows [bytes] as [mimeType] in the tab; false when the reader has closed
  /// it.
  bool show(Uint8List bytes, {required String mimeType});

  /// Closes the tab.
  void close();
}

const String _textType = 'text/plain; charset=utf-8';
const String _pdfType = 'application/pdf';

/// Whether [file] is of a kind a browser tab may show: a picture, a PDF, a
/// video, audio, or text.
///
/// HTML and SVG are of no such kind, since their scripts would run in the
/// app's own origin.
bool canShowInTab(MediaViewerFile file) => switch (previewKindOf(file)) {
  // A HEIC or HEIF picture is one most browsers download.
  MediaViewerPreviewKind.image => !const {
    'image/heic',
    'image/heif',
  }.contains(safeMimeType(file)),
  MediaViewerPreviewKind.pdf ||
  MediaViewerPreviewKind.text ||
  MediaViewerPreviewKind.video ||
  MediaViewerPreviewKind.audio => true,
  MediaViewerPreviewKind.none => false,
};

/// The type a tab is told for [bytes] of [file], or null when it may not show
/// them.
///
/// The type comes from this package's own lists, never from the sender's text.
/// A picture and a PDF are told apart by the bytes they start with.
String? tabMimeTypeOf(MediaViewerFile file, Uint8List bytes) {
  if (!canShowInTab(file)) return null;
  return switch (previewKindOf(file)) {
    MediaViewerPreviewKind.image => _pictureTypeOf(bytes),
    MediaViewerPreviewKind.pdf =>
      _holds(bytes, '%PDF-'.codeUnits) ? _pdfType : null,
    // A browser runs nothing in plain text, whatever the text says.
    MediaViewerPreviewKind.text => _textType,
    MediaViewerPreviewKind.video => _playerTypeOf(file, orElse: 'video/mp4'),
    MediaViewerPreviewKind.audio => _playerTypeOf(file, orElse: 'audio/mpeg'),
    MediaViewerPreviewKind.none => null,
  };
}

String _playerTypeOf(MediaViewerFile file, {required String orElse}) {
  final type = safeMimeType(file);
  return type.startsWith('video/') || type.startsWith('audio/') ? type : orElse;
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
