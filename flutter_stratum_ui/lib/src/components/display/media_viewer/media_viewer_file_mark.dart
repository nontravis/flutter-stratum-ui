import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_format.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_mark.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

const String _svgMime = 'image/svg+xml';

/// The height of the mark a page shows, in logical px.
const double mediaViewerPageMarkSize = 128;

/// Whether [file] is a clip or a sound, which the viewer shows as its cover or
/// its mark and never loads to draw.
bool isPlayableFile(MediaViewerFile file) {
  final kind = previewKindOf(file);
  return kind == MediaViewerPreviewKind.video ||
      kind == MediaViewerPreviewKind.audio;
}

/// The glyph family of [file]'s mark, for a name whose extension has no mark
/// of its own.
StratumFileKind mediaViewerMarkKindOf(MediaViewerFile file) {
  final mime = file.mimeType?.split(';').first.trim().toLowerCase();
  if (mime == _svgMime) return StratumFileKind.vector;
  return switch (previewKindOf(file)) {
    MediaViewerPreviewKind.image => StratumFileKind.bitmap,
    MediaViewerPreviewKind.video => StratumFileKind.video,
    MediaViewerPreviewKind.audio => StratumFileKind.music,
    MediaViewerPreviewKind.pdf ||
    MediaViewerPreviewKind.text => StratumFileKind.docs,
    MediaViewerPreviewKind.none => StratumFileKind.other,
  };
}

/// The mark of [file], [size] logical px tall, or scaled into the box its
/// parent forces on it.
///
/// Draws the tile of the File component, scaled whole, so its label and glyph
/// keep their place at every size. It always draws in the dark theme's tokens,
/// and the text scale leaves it as it is.
class MediaViewerFileMark extends StatelessWidget {
  const new({
    super.key,
    required this.file,
    this.tile = const Size(fileMarkWidth, fileMarkHeight),
    required this.size,
  });

  /// The file whose format, else preview kind, the mark shows.
  final MediaViewerFile file;

  /// The mark's height in logical px.
  final double size;

  /// The tile drawn before it is scaled to [size]; its glyph and label keep
  /// their own size in it.
  final Size tile;

  @override
  Widget build(BuildContext context) => givenSubtree(
    windowSize: null,
    // A flight builds the mark outside the viewer, which gives the dark mode.
    themeMode: ThemeMode.dark,
    child: SizedBox(
      width: size * tile.width / tile.height,
      height: size,
      child: FittedBox(
        child: MediaQuery.withNoTextScaling(
          child: FileMark(
            format: fileFormatOf(file.name),
            kind: mediaViewerMarkKindOf(file),
            markWidth: tile.width,
            markHeight: tile.height,
          ),
        ),
      ),
    ),
  );
}
