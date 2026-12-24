/// @docImport 'package:flutter_stratum_ui/src/components/display/image/image.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/video/video.dart';
library;

import 'dart:async' show unawaited;

import 'package:flutter/semantics.dart' show SemanticsProperties;
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/file_name.dart';
import 'package:flutter_stratum_ui/src/components/control/button_pointer_states.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_look.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_surface.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Shows one picture, clip, or file at a small size, from the same item the
/// media viewer takes, and opens the viewer on it when pressed.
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
/// - Reads one button, "Open picture, `name`", with the word of the item's
///   real kind; with [opensViewer] false it reads one image named `name`
/// - The name is [semanticLabel], else the item's label, else the shown
///   [fileName], else the file's name; name a picture by what it shows
/// - An item with no `tag` still enlarges from the preview; an app that opens
///   the viewer from [onPressed] sets the item's `tag` for the enlarge, and
///   two previews on one screen must not share a tag
class StratumMediaPreview extends StratumStatefulWidget {
  const new({
    super.key,
    required this.item,
    this.semanticLabel,
    this.fileName,
    this.opensViewer = true,
    this.openLabel,
    this.ratio = StratumMediaRatio.square,
    super.customWidth,
    super.customHeight,
    super.state,
    this.onPressed,
  }) : assert(
         opensViewer || onPressed == null,
         'StratumMediaPreview.onPressed never runs with opensViewer false.',
       ),
       assert(
         openLabel != '',
         'StratumMediaPreview.openLabel must not be empty; pass null for the '
         'built-in phrase.',
       ),
       assert(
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

  /// Whether a press opens the viewer or runs [onPressed]; false shows the
  /// picture with no hover or press look and no Tab stop.
  final bool opensViewer;

  /// The whole phrase a screen reader reads for the button, name included;
  /// null reads the built-in one.
  final String? openLabel;

  /// Runs on a press in place of opening the viewer.
  final VoidCallback? onPressed;

  /// The ratio of the box when the parent leaves the height free.
  final StratumMediaRatio ratio;

  @override
  State<StratumMediaPreview> createState() => _StratumMediaPreviewState();
}

class _StratumMediaPreviewState extends State<StratumMediaPreview>
    with ButtonPointerStates {
  /// The tag of an item that has none. One per preview, so two previews of one
  /// item never collide.
  final Object _ownTag = _PreviewTag();

  @override
  FullWidgetState get forcedState => widget.state;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final opens = widget.opensViewer;
    final content = mediaPreviewContentOf(item);
    final shown = shownFileName(widget.fileName ?? '');
    final name = _name(shown);
    assert(
      opens || name != null,
      'StratumMediaPreview with opensViewer false needs a name; set '
      'semanticLabel.',
    );
    final tag = item.tag ?? _ownTag;
    // The size sits inside the ink well, so its tap target can pass the box.
    return StratumInkWell(
      borderRadius: BorderRadius.circular(StratumTheme.of(context).radius.md),
      tapTargetSize: opens ? TapTargetSize.platform : TapTargetSize.shrinkWrap,
      // The surface draws the tint, under a mark and over a picture.
      disabledPressAnimation: true,
      canRequestFocus: opens,
      onTap: opens ? () => _press(tag) : null,
      semantics: SemanticsProperties(
        button: opens,
        image: opens ? null : true,
        label: opens
            ? widget.openLabel ?? _openPhrase(context, name)
            : name ?? _kindWord(context),
      ),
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
                tag: tag,
                text: content.text,
                fileName: shown.isEmpty ? null : shown,
                isHovered:
                    opens &&
                    (hovered || widget.state == FullWidgetState.hovered),
                isPressed:
                    opens &&
                    (pressed || widget.state == FullWidgetState.pressed),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _press(Object tag) {
    final onPressed = widget.onPressed;
    if (onPressed != null) return onPressed();
    unawaited(
      showMediaViewer(context, items: [widget.item.copyWith(tag: tag)]),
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

  /// The name a screen reader reads, or null for none. A name drawn on screen
  /// comes before the file's own, so a voice user can say what they see.
  String? _name(String shownName) {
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
    return null;
  }

  /// The item's real kind, so a file with a cover is still a file.
  MediaViewerPreviewKind get _kind {
    final item = widget.item;
    final file = item.file;
    if (item.isVideo) return MediaViewerPreviewKind.video;
    if (!item.isFile || file == null) return MediaViewerPreviewKind.image;
    return previewKindOf(file);
  }

  String _kindWord(BuildContext context) {
    final labels = builtInLabelsOf(context);
    return switch (_kind) {
      MediaViewerPreviewKind.image => labels.mediaPreviewPicture,
      MediaViewerPreviewKind.video => labels.videoKindLabel,
      MediaViewerPreviewKind.audio => labels.mediaPreviewAudio,
      _ => labels.mediaPreviewFile,
    };
  }

  String _openPhrase(BuildContext context, String? name) {
    final labels = builtInLabelsOf(context);
    final (String bare, String Function(String) named) = switch (_kind) {
      MediaViewerPreviewKind.image => (
        labels.mediaPreviewOpenPicture,
        labels.mediaPreviewOpenPictureNamed,
      ),
      MediaViewerPreviewKind.video => (
        labels.mediaPreviewOpenVideo,
        labels.mediaPreviewOpenVideoNamed,
      ),
      MediaViewerPreviewKind.audio => (
        labels.mediaPreviewOpenAudio,
        labels.mediaPreviewOpenAudioNamed,
      ),
      _ => (labels.mediaPreviewOpenFile, labels.mediaPreviewOpenFileNamed),
    };
    return name == null ? bare : named(name);
  }
}

/// The tag of one preview whose item has none.
class _PreviewTag;
