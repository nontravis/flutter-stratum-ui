/// @docImport 'package:flutter_stratum_ui/src/components/display/image/image.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/video/video.dart';
library;

import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/file_name.dart';
import 'package:flutter_stratum_ui/src/components/control/button_pointer_states.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_look.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_surface.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows one picture, clip, or file at a small size, from the same item the
/// media viewer takes.
///
/// The item decides the look: a picture, or a file with a cover, draws cropped
/// to cover the box; a video adds a play glyph; an audio file draws a music
/// glyph; a text file whose bytes are in memory draws its first lines; any
/// other file draws its format's mark. A file on a path or behind a loader is
/// never read for its look. The preview fills the parent's width and takes the
/// height [ratio] gives, or fills a box whose sides are both set.
///
/// ## Use when
///
/// - An upload row shows a file before it is sent
/// - A popover, rich tooltip, or marketing modal shows a picture or a clip
///
/// ## Don't use when
///
/// - A sent message shows an attachment; use the chat attachments instead
/// - Page content shows a picture that never opens; use [StratumImage] or
///   [StratumVideo] instead
///
/// ## Accessibility
///
/// - Reads one image named by [semanticLabel], else the item's label, else the
///   shown [fileName], else the file's name, else the item's kind; name a
///   picture by what it shows
/// - An app that opens the viewer from a press sets the item's `tag` for the
///   enlarge, and two previews on one screen must not share a tag
class StratumMediaPreview extends StratumStatefulWidget {
  const new({
    super.key,
    required this.item,
    this.semanticLabel,
    this.fileName,
    this.ratio = StratumMediaRatio.square,
    super.customWidth,
    super.customHeight,
    super.state,
  }) : assert(
         semanticLabel != '',
         'StratumMediaPreview.semanticLabel must not be empty; pass null for '
         'the name of the item or its file.',
       ),
       assert(
         fileName != '',
         'StratumMediaPreview.fileName must not be empty; pass null to show '
         'no name.',
       );

  /// The image, video, or file to show.
  final MediaViewerItem item;

  /// What the preview shows, in words, read by a screen reader; null reads the
  /// item's label, else [fileName], else the file's name.
  final String? semanticLabel;

  /// The name drawn at the bottom on one line, cut in the middle when long;
  /// null draws none. Hidden and text-direction characters are dropped.
  final String? fileName;

  /// The ratio of the box when the parent leaves the height free.
  final StratumMediaRatio ratio;

  @override
  State<StratumMediaPreview> createState() => _StratumMediaPreviewState();
}

class _StratumMediaPreviewState extends State<StratumMediaPreview>
    with ButtonPointerStates {
  @override
  FullWidgetState get forcedState => widget.state;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final content = mediaPreviewContentOf(item);
    final shown = shownFileName(widget.fileName ?? '');
    return Semantics(
      container: true,
      image: true,
      label: _name(context, shown),
      child: _sized(
        MouseRegion(
          onEnter: (_) => trackPointer(hovered: true),
          onExit: (_) => trackPointer(hovered: false),
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (_) => trackPointer(pressed: true),
            onPointerUp: (_) => trackPointer(pressed: false),
            onPointerCancel: (_) => trackPointer(pressed: false),
            child: ExcludeSemantics(
              child: MediaPreviewSurface(
                look: content.look,
                item: item,
                text: content.text,
                fileName: shown.isEmpty ? null : shown,
                isHovered: hovered || widget.state == FullWidgetState.hovered,
                isPressed: pressed || widget.state == FullWidgetState.pressed,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// [child] in the parent's width and the ratio's height, with each custom
  /// side in place of its own.
  Widget _sized(Widget child) {
    final aspect = widget.ratio.aspectOf(portrait: false);
    final height = widget.customHeight;
    if (height == null) {
      return SizedBox(
        width: widget.customWidth,
        child: AspectRatio(aspectRatio: aspect, child: child),
      );
    }
    // The limit applies only where the parent gives no width to fill.
    return LimitedBox(
      maxWidth: height * aspect,
      child: SizedBox(
        width: widget.customWidth ?? double.infinity,
        height: height,
        child: child,
      ),
    );
  }

  /// The name a screen reader reads. A name drawn on screen comes before the
  /// file's own, so a voice user can say what they see.
  String _name(BuildContext context, String shownName) {
    final item = widget.item;
    final file = item.file;
    for (final name in [
      widget.semanticLabel,
      item.semanticLabel,
      shownName,
      if (file != null) cleanFileName(file.name),
    ]) {
      if (name != null && name.isNotEmpty) return name;
    }
    final labels = builtInLabelsOf(context);
    if (item.isVideo) return labels.videoKindLabel;
    if (!item.isFile || file == null) return labels.mediaPreviewPicture;
    return switch (previewKindOf(file)) {
      MediaViewerPreviewKind.image => labels.mediaPreviewPicture,
      MediaViewerPreviewKind.video => labels.videoKindLabel,
      MediaViewerPreviewKind.audio => labels.mediaPreviewAudio,
      _ => labels.mediaPreviewFile,
    };
  }
}
