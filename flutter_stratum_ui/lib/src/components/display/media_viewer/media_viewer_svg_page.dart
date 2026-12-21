import 'dart:typed_data' show Uint8List;

import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_cannot_preview.dart';
import 'package:flutter_svg/flutter_svg.dart' show SvgPicture;
import 'package:material_ui/material_ui.dart' hide Badge;

/// The most bytes of an SVG the viewer parses; a larger one shows the card.
const int kMediaViewerSvgMaxBytes = 2 * 1024 * 1024;

/// An SVG file drawn as a static picture contained in its box.
///
/// Draws [file]'s cannot-preview card instead when [bytes] pass
/// [kMediaViewerSvgMaxBytes] or fail to parse. A reference the SVG names to
/// another file is never fetched.
class MediaViewerSvgPage extends StatelessWidget {
  const new({
    super.key,
    required this.bytes,
    required this.file,
    this.cannotPreviewLabel,
    this.retryLabel,
  });

  /// The SVG's source.
  final Uint8List bytes;

  /// The file the card names when the SVG cannot draw.
  final MediaViewerFile file;

  /// The card's line; null reads the built-in text.
  final String? cannotPreviewLabel;

  /// The card's Retry text; null reads the built-in text.
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    if (bytes.length > kMediaViewerSvgMaxBytes) return _card();
    return SvgPicture.memory(
      bytes,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => _card(),
    );
  }

  Widget _card() => MediaViewerCannotPreview(
    file: file,
    cannotPreviewLabel: cannotPreviewLabel,
    retryLabel: retryLabel,
  );
}
