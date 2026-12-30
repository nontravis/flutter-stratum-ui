/// @docImport 'package:flutter_stratum_ui/src/components/display/image/image.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/display/video/video.dart';
library;

import 'dart:async' show unawaited;
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/semantics.dart'
    show OrdinalSortKey, SemanticsProperties;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/loading_fraction.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/clipped_media_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_picture.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_factory.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/file_name.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_look.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_surface.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The space between the drawn remove button and the corner, in logical px.
const double _removeInset = 8;

/// The space the remove target of a wide box leaves before the middle, since a
/// hit test counts the target's left edge.
const double _centerGap = 0.5;

/// Below it, a preview draws no file name and no remove button, in the theme
/// of the surface that holds it.
@internal
class MediaPreviewPartsScope extends InheritedWidget {
  const new({super.key, required super.child, required this.themeMode});

  /// The theme mode the preview draws in; the viewer it opens does not take it.
  final ThemeMode themeMode;

  /// The scope above [context], else null.
  static MediaPreviewPartsScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MediaPreviewPartsScope>();

  @override
  bool updateShouldNotify(MediaPreviewPartsScope oldWidget) =>
      themeMode != oldWidget.themeMode;
}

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
/// While [loading], or while the picture still decodes, it shows the loading
/// look; a picture that cannot be shown draws the cannot-preview look. In
/// both a press opens nothing.
///
/// With a [playbackFactory], a press on a video or audio item opens the viewer
/// and its clip starts at once. With none, a clip does not play there.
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
/// - A press that starts a clip reads "Play video, `name`" or "Play audio,
///   `name`", so sound never comes unasked
/// - The name is [semanticLabel], else the item's label, else the shown
///   [fileName], else the file's name; name a picture by what it shows
/// - While loading or failed, the button reads as disabled and its name ends in
///   the loading word, with the percent, or in the cannot-preview word
/// - The remove button follows the preview for Tab and a screen reader, and
///   reads "Remove `name`"; over a picture it takes the look that reads there
/// - An item with no `tag` still enlarges from the preview when the viewer
///   draws what the preview draws, else the viewer fades in; an app that opens
///   the viewer from [onPressed] sets the item's `tag` for the enlarge, and
///   two previews on one screen must not share a tag
class StratumMediaPreview extends StratumStatefulWidget {
  const new({
    super.key,
    required this.item,
    this.semanticLabel,
    this.fileName,
    this.opensViewer = true,
    this.playbackFactory,
    this.openLabel,
    this.removeLabel,
    this.loadingLabel,
    this.cannotPreviewLabel,
    this.progress,
    this.ratio = StratumMediaRatio.square,
    super.customWidth,
    super.customHeight,
    super.state,
    super.loading,
    this.onPressed,
    this.onRemove,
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
         removeLabel != '',
         'StratumMediaPreview.removeLabel must not be empty; pass null for the '
         'built-in phrase.',
       ),
       assert(
         loadingLabel != '',
         'StratumMediaPreview.loadingLabel must not be empty; pass null for '
         'the built-in word.',
       ),
       assert(
         cannotPreviewLabel != '',
         'StratumMediaPreview.cannotPreviewLabel must not be empty; pass null '
         'for the built-in word.',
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

  /// The whole phrase a screen reader reads for the remove button; null reads
  /// "Remove" and the name.
  final String? removeLabel;

  /// The word for loading that ends the name while busy; null reads the
  /// built-in one.
  final String? loadingLabel;

  /// The text of a picture that cannot be shown, which also ends the name; a
  /// box with no room for all of it draws a glyph instead. Null reads the
  /// built-in one.
  final String? cannotPreviewLabel;

  /// The share done from 0 to 1 while [loading], held to the nearest end; null
  /// or NaN moves the bar with no end.
  final double? progress;

  /// Plays a video or audio item with a source or a file: a press opens the
  /// viewer and the clip starts at once. Null plays nothing, and so does
  /// [onPressed], which takes the press.
  final MediaPlaybackFactory? playbackFactory;

  /// Runs on a press in place of opening the viewer.
  final VoidCallback? onPressed;

  /// Runs on a press of the remove button, which shows only when this is set.
  /// A preview with it is 48 px or larger, so a press in the middle still
  /// opens.
  final VoidCallback? onRemove;

  /// The ratio of the box when the parent leaves the height free.
  final StratumMediaRatio ratio;

  @override
  State<StratumMediaPreview> createState() => _StratumMediaPreviewState();
}

class _StratumMediaPreviewState extends State<StratumMediaPreview> {
  /// The tag of an item that has none. One per preview, so two previews of one
  /// item never collide.
  final Object _ownTag = _PreviewTag();

  final _ground = MediaGroundPictureLink();

  /// The pointer's hover and press. The tint alone follows it, so neither
  /// rebuilds the picture.
  final _pointer = WidgetStatesController();

  /// The picture's phase; null until the picture reports one, and for an item
  /// with none.
  MediaPreviewPhase? _phase;

  bool get _isDecoding =>
      _phase == MediaPreviewPhase.decoding ||
      _phase == MediaPreviewPhase.previewing;

  bool get _isFailed => !widget.loading && _phase == MediaPreviewPhase.failed;

  /// Whether a picture or its blurred preview is drawn, whether or not the
  /// app is busy. A picture that has not reported yet counts, since one
  /// already decoded shows in its first frame.
  bool get _drawsPicture =>
      widget.item.picture != null &&
      (_phase == null ||
          _phase == MediaPreviewPhase.previewing ||
          _phase == MediaPreviewPhase.shown);

  /// Whether a press does nothing and draws nothing.
  bool get _isInert => widget.loading || _isDecoding || _isFailed;

  /// Whether the press that opens the viewer also starts a clip.
  bool get _pressPlays =>
      widget.onPressed == null &&
      widget.item.canPlayWith(widget.playbackFactory);

  @override
  void didUpdateWidget(StratumMediaPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.item.picture != widget.item.picture) {
      _phase = null;
    } else if (_phase == MediaPreviewPhase.previewing &&
        oldWidget.item.preview != widget.item.preview) {
      // Null would count as a drawn picture.
      _phase = MediaPreviewPhase.decoding;
    }
  }

  @override
  void dispose() {
    _pointer.dispose();
    super.dispose();
  }

  void _track(WidgetState state, {required bool isOn}) {
    // The lift of a press is still heard once the preview has left the tree.
    if (mounted) _pointer.update(state, isOn);
  }

  void _follow(MediaPreviewPhase phase) {
    if (!mounted || phase == _phase) return;
    // A preview that lands after its picture changes nothing.
    final isLatePreview =
        phase == MediaPreviewPhase.previewing &&
        _phase != MediaPreviewPhase.decoding;
    if (isLatePreview) return;
    setState(() => _phase = phase);
  }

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
    final inert = _isInert;
    final slot = MediaPreviewPartsScope.maybeOf(context);
    final hidesParts = slot != null;
    final onRemove = hidesParts ? null : widget.onRemove;
    final removes = onRemove != null;
    final cannotPreview =
        widget.cannotPreviewLabel ??
        builtInLabelsOf(context).mediaViewerCannotPreview;
    final tints = opens && !inert;
    // The size sits inside the ink well, so its tap target can pass the box.
    final preview = StratumInkWell(
      borderRadius: ClippedMediaScope.isOn(context)
          ? BorderRadius.zero
          : BorderRadius.circular(StratumTheme.of(context).radius.md),
      tapTargetSize: opens ? TapTargetSize.platform : TapTargetSize.shrinkWrap,
      // The surface draws the tint, under a mark and over a picture.
      disabledPressAnimation: true,
      canRequestFocus: opens,
      enableFeedback: !inert,
      mouseCursor: inert ? SystemMouseCursors.basic : null,
      // A busy preview keeps a callback, since the surface drops its Tab stop
      // with none.
      onTap: opens ? () => _press(tag) : null,
      semantics: SemanticsProperties(
        button: opens,
        enabled: opens && inert ? false : null,
        image: opens ? null : true,
        label: _semanticsLabel(context, name, cannotPreview),
        sortKey: removes ? const OrdinalSortKey(0) : null,
      ),
      child: _sized(
        MouseRegion(
          onEnter: (_) => _track(WidgetState.hovered, isOn: true),
          onExit: (_) => _track(WidgetState.hovered, isOn: false),
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (_) => _track(WidgetState.pressed, isOn: true),
            onPointerUp: (_) => _track(WidgetState.pressed, isOn: false),
            onPointerCancel: (_) => _track(WidgetState.pressed, isOn: false),
            child: ExcludeSemantics(
              child: MediaPreviewSurface(
                look: content.look,
                item: item,
                tag: tag,
                ground: _ground,
                text: content.text,
                fileName: hidesParts || shown.isEmpty ? null : shown,
                pointer: _pointer,
                forcedState: widget.state,
                showsTint: tints,
                isLoading: widget.loading,
                isDecoding: _isDecoding,
                isFailed: _isFailed,
                isOverDrawnPicture: _drawsPicture,
                fraction: loadingFraction(widget.progress),
                cannotPreviewLabel: cannotPreview,
                onPhase: _follow,
              ),
            ),
          ),
        ),
      ),
    );
    // A group of its own, so the sort keys order this pair alone.
    final drawn = FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Semantics(
        container: removes,
        explicitChildNodes: removes,
        child: StackLayout(
          fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: [
            FocusTraversalOrder(
              order: const NumericFocusOrder(0),
              child: preview,
            ),
            if (onRemove != null) _removeButton(context, name, onRemove),
          ],
        ),
      ),
    );
    return givenSubtree(
      windowSize: null,
      themeMode: slot?.themeMode,
      child: drawn,
    );
  }

  /// The open phrase or the plain name, then what the preview is waiting on or
  /// why it shows nothing.
  String _semanticsLabel(
    BuildContext context,
    String? name,
    String cannotPreview,
  ) {
    final percent = widget.loading
        ? loadingPercent(loadingFraction(widget.progress))
        : null;
    return [
      if (widget.opensViewer)
        widget.openLabel ?? _openPhrase(context, name)
      else
        name ?? _kindWord(context),
      if (widget.loading || _isDecoding)
        widget.loadingLabel ?? builtInLabelsOf(context).loadingLabel,
      ?percent,
      if (_isFailed) cannotPreview,
    ].join(', ');
  }

  /// The remove button at the top end corner, its whole tap target inside the
  /// box and short of the middle of the long side, so a press there reaches
  /// the preview.
  Widget _removeButton(
    BuildContext context,
    String? name,
    VoidCallback onRemove,
  ) {
    final hasPicture = widget.item.picture != null;
    final button = MediaCloseButton(
      label: widget.removeLabel ?? _removePhrase(context, name),
      onRemove: onRemove,
      // The target shrinks with a small box, so it is padded here.
      tapTargetSize: TapTargetSize.shrinkWrap,
      // A color here would win over the look of the picture.
      customStyle: hasPicture
          ? null
          : StratumIconButtonCustomStyle(
              foreground: StratumTheme.of(context)
                  .color
                  .icon
                  .defaults
                  .secondary,
            ),
    );
    return Positioned.fill(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final Size(:width, :height) = constraints.biggest;
          final short = math.min(width, height);
          final half = width > height ? width / 2 - _centerGap : height / 2;
          final room = math.min(half, short);
          final target = math.max(
            MediaCloseButton.side,
            math.min(TapTargetSize.currentMinimum.shortestSide, room),
          );
          final growth = (target - MediaCloseButton.side) / 2;
          final inset = math.max(
            0.0,
            math.min(math.max(_removeInset, growth) - growth, room - target),
          );
          return Align(
            alignment: AlignmentDirectional.topEnd,
            child: Padding(
              padding: EdgeInsetsDirectional.only(top: inset, end: inset),
              child: FocusTraversalOrder(
                order: const NumericFocusOrder(1),
                child: MergeSemantics(
                  child: Semantics(
                    sortKey: const OrdinalSortKey(1),
                    child: TapTargetPadding(
                      minSize: Size.square(target),
                      child: MediaGroundScope(
                        picture: _ground,
                        isOn: hasPicture,
                        child: button,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _removePhrase(BuildContext context, String? name) {
    final labels = builtInLabelsOf(context);
    if (name != null) return labels.removeItemLabel(name);
    final item = widget.item;
    if (item.isFile) return labels.mediaPreviewRemoveFile;
    return item.isVideo ? labels.removeVideoLabel : labels.removePhotoLabel;
  }

  void _press(Object tag) {
    if (_isInert) return;
    final onPressed = widget.onPressed;
    if (onPressed != null) return onPressed();
    unawaited(
      showMediaViewer(
        context,
        items: [widget.item.copyWith(tag: tag)],
        playbackFactory: widget.playbackFactory,
        startFirstClip: _pressPlays,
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
    final plays = _pressPlays;
    final (String bare, String Function(String) named) = switch (_kind) {
      MediaViewerPreviewKind.video when plays => (
        labels.mediaPreviewPlayVideo,
        labels.mediaPreviewPlayVideoNamed,
      ),
      MediaViewerPreviewKind.audio when plays => (
        labels.mediaPreviewPlayAudio,
        labels.mediaPreviewPlayAudioNamed,
      ),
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
