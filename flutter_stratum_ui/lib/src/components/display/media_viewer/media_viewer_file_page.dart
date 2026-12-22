import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_type.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_cannot_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_cache.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_held_image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_route.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_text_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The empty-file line on the text page's ground.
class _EmptyText extends StatelessWidget {
  const new(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: ThemeMode.dark);
    return ContainerLayout(
      style: WidgetStyle(
        backgroundColor: theme.color.background.defaults.normal,
      ),
      child: Center(
        child: Semantics(
          container: true,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: StratumTextStyle.body.s14.darkTheme.colorSecondary.build(
              context,
            ),
          ),
        ),
      ),
    );
  }
}

/// The page of a file item: a centered spinner while its file loads, then the
/// file's preview.
///
/// Asks [files] for the file once the page shows, never while the strip
/// scrubs past it, and reads the same cached file on every later view. A file
/// that fails to load shows the cannot-preview card with the failure and a
/// Retry button. A ready image draws inside the zoom only while it decodes;
/// the spinner, the load-failure card, and the card of a file that loaded but
/// does not draw stay fixed at 1x. An image draws through [imageBuilder] and a
/// UTF-8 text file as a text page. A video or audio file loads nothing and
/// shows its file mark; every other kind shows the cannot-preview card. When
/// a tagged item has no cover, its mark flies as a shared element: it lands on
/// the card's own mark, else at the page's center. There it shows only when a
/// flight can pair, stays while the file loads, and fades into the content.
class MediaViewerFilePage extends StatefulWidget {
  const new({
    super.key,
    required this.item,
    required this.files,
    required this.imageBuilder,
    this.isScrubbing = false,
    this.zoom,
    this.handOff,
    this.onDoubleTap,
    this.onWheelStep,
    this.cannotPreviewLabel,
    this.retryLabel,
  });

  /// The file item to draw.
  final MediaViewerItem item;

  /// The viewer's cache of loaded files.
  final MediaViewerFileCache files;

  /// Whether the strip is being scrubbed past this page, which loads nothing
  /// until the strip rests.
  final bool isScrubbing;

  /// Draws a ready image file from the holder of its bytes, in the box the
  /// page fills; calls `onFailed` for the card when the bytes do not draw.
  final Widget Function(
    BuildContext context,
    MediaViewerHeldBytes held,
    WidgetBuilder onFailed,
  )
  imageBuilder;

  /// Zooms and pans a ready picture; null holds it at 1x.
  final MediaViewerZoomController? zoom;

  /// The pager a horizontal drag goes to at 1x.
  final MediaViewerHandOff? handOff;

  /// Runs when a double tap on a ready picture zooms it.
  final VoidCallback? onDoubleTap;

  /// Runs once per wheel burst at 1x, with 1 for the next item and -1 for the
  /// previous one.
  final ValueChanged<int>? onWheelStep;

  /// The card's line; null reads the built-in text.
  final String? cannotPreviewLabel;

  /// The Retry button's text; null reads the built-in text.
  final String? retryLabel;

  @override
  State<MediaViewerFilePage> createState() => _MediaViewerFilePageState();
}

class _MediaViewerFilePageState extends State<MediaViewerFilePage> {
  /// The page's hold on its file, so the cache keeps it while it is mounted.
  late MediaViewerFileClaim _claim;

  /// The bytes that did not draw, so the card comes out of the zoom for them
  /// alone and a file that loads again draws afresh.
  MediaViewerHeldBytes? _undrawn;

  /// Scrolls a text file's page.
  final _scroll = ScrollController();

  /// The bytes [_text] was read from, so a rebuild reads them once.
  MediaViewerHeldBytes? _textSource;

  /// The text of [_textSource]; null when it is not valid UTF-8.
  MediaViewerTextContent? _text;

  /// Moves the one shared mark between the page's center and the card, so a
  /// flight keeps its element.
  final GlobalKey _markKey = GlobalKey();

  /// Whether the card of this build holds the shared mark.
  bool _isMarkInCard = false;

  @override
  void initState() {
    super.initState();
    _claim = widget.files.claim(widget.item);
    _loadUnlessScrubbing();
  }

  @override
  void dispose() {
    _claim.giveBack();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(MediaViewerFilePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isNew =
        !identical(oldWidget.item, widget.item) ||
        !identical(oldWidget.files, widget.files);
    if (isNew) {
      final old = _claim;
      _claim = widget.files.claim(widget.item);
      old.giveBack();
    }
    if (isNew || oldWidget.isScrubbing) _loadUnlessScrubbing();
  }

  void _loadUnlessScrubbing() {
    final file = widget.item.file;
    if (widget.isScrubbing || (file != null && isPlayableFile(file))) return;
    widget.files.bytesOf(widget.item).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final file = widget.item.file;
    if (file != null && isPlayableFile(file)) return _fixed(_playable(file));
    return ValueListenableBuilder(
      valueListenable: _claim.state,
      builder: (context, state, _) => _loaded(state),
    );
  }

  /// The mark is up from the first frame, so a tagged one flies on the open.
  Widget _playable(MediaViewerFile file) {
    final tag = widget.item.tag;
    final mark = MediaViewerFileMark(file: file, size: mediaViewerPageMarkSize);
    return Center(child: tag == null ? mark : _shared(mark, tag));
  }

  Widget _shared(Widget mark, Object tag) => SharedElement(
    key: _markKey,
    tag: tag,
    borderRadius: BorderRadius.zero,
    fit: BoxFit.contain,
    // The opener's picture is no part of the mark's flight.
    flyDestinationAlone: true,
    child: mark,
  );

  /// The tag the mark flies under; null for an untagged item and for one
  /// with a cover, whose cover is its picture.
  Object? get _markTag => widget.item.picture == null ? widget.item.tag : null;

  /// Whether the mark at the page's center can be flown to, so it shows.
  bool get _isLandingShown {
    final tag = _markTag;
    return tag != null &&
        !context.reducesMotion &&
        MediaViewerRoute.hasSourceOf(context, tag);
  }

  /// What [state] draws, with the landing mark over it when the mark flies and
  /// no card holds it.
  Widget _loaded(MediaViewerFileState state) {
    _isMarkInCard = false;
    final content = switch (state) {
      MediaViewerFileIdle() => _fixed(const SizedBox.shrink()),
      MediaViewerFileLoading(:final progress) => _fixed(
        Center(
          // A landing mark holds the center, so the spinner sits below.
          child: Transform.translate(
            offset: Offset(0, _isLandingShown ? mediaViewerPageMarkSize : 0),
            child: StratumSpinner(
              type: progress == null
                  ? StratumSpinnerType.indeterminate
                  : StratumSpinnerType.progress,
              value: progress,
              themeMode: ThemeMode.dark,
            ),
          ),
        ),
      ),
      MediaViewerFileReady(:final held) => _preview(held),
      MediaViewerFileFailed(:final error) => _fixed(
        _card(error: error, onRetry: () => widget.files.retry(widget.item)),
      ),
    };
    final file = widget.item.file;
    final tag = _markTag;
    if (file == null || tag == null) return content;
    return StackLayout(
      fit: StackFit.expand,
      children: [
        content,
        if (!_isMarkInCard)
          _landingMark(file, tag, isArrived: state is MediaViewerFileReady),
      ],
    );
  }

  /// The mark at the page's center, which fades out once the content has
  /// arrived and the route has opened, so it is never faded mid-flight. With
  /// no flight to pair it stays mounted and unseen, for a close whose source
  /// shows up later.
  Widget _landingMark(
    MediaViewerFile file,
    Object tag, {
    required bool isArrived,
  }) {
    final motion = StratumTheme.of(context).animation.normal;
    final isShown = _isLandingShown;
    return IgnorePointer(
      child: Center(
        child: ValueListenableBuilder<bool>(
          valueListenable: MediaViewerRoute.isOpenedOf(context),
          builder: (context, isOpened, child) => AnimatedOpacity(
            opacity: !isShown || (isArrived && isOpened) ? 0 : 1,
            duration: durationOf(motion),
            curve: curveOf(motion),
            // A flight starts only from an element its page still paints.
            alwaysIncludeSemantics: true,
            child: child,
          ),
          child: _shared(
            MediaViewerFileMark(file: file, size: mediaViewerPageMarkSize),
            tag,
          ),
        ),
      ),
    );
  }

  /// Holds [child] at 1x with the paging gestures of a picture.
  Widget _fixed(Widget child) => MediaViewerZoom(
    controller: null,
    handOff: widget.handOff,
    onWheelStep: widget.onWheelStep,
    child: child,
  );

  Widget _zoomed(Widget child, {ScrollController? scroller}) => MediaViewerZoom(
    controller: widget.zoom,
    scroller: scroller,
    handOff: widget.handOff,
    onDoubleTap: widget.onDoubleTap,
    onWheelStep: widget.onWheelStep,
    child: SizedBox.expand(child: child),
  );

  Widget _preview(MediaViewerHeldBytes held) {
    final file = widget.item.file;
    if (file == null) return _fixed(const SizedBox.shrink());
    return switch (previewKindOf(file)) {
      MediaViewerPreviewKind.image when !identical(held, _undrawn) => _zoomed(
        widget.imageBuilder(context, held, (_) {
          _markUndrawn(held);
          return _card(isShared: false);
        }),
      ),
      MediaViewerPreviewKind.text => _textPage(held),
      _ => _fixed(_card()),
    };
  }

  /// The text of [held] inside the zoom, the empty-file line for no bytes, or
  /// the card for bytes that are not text.
  Widget _textPage(MediaViewerHeldBytes held) {
    if (!identical(held, _textSource)) {
      final bytes = held.bytes;
      if (bytes == null) return _fixed(const SizedBox.shrink());
      _textSource = held;
      _text = MediaViewerTextContent.read(bytes);
    }
    final text = _text;
    if (text == null) return _fixed(_card());
    // The viewer words both lines, the app's own text winning.
    final viewer = context.findAncestorStateOfType<MediaViewerState>();
    final labels = builtInLabelsOf(context);
    if (held.bytes?.isEmpty ?? false) {
      return _fixed(
        _EmptyText(viewer?.emptyFileLabel ?? labels.mediaViewerEmptyFile),
      );
    }
    return _zoomed(
      MediaViewerTextPage(
        content: text,
        scroll: _scroll,
        zoom: widget.zoom,
        handOff: widget.handOff,
        onTap: viewer?.tapItem,
        tooLongLabel: viewer?.tooLongLabel ?? labels.mediaViewerTooLong,
      ),
      scroller: _scroll,
    );
  }

  /// Moves the card out of the zoom, after the frame that found the bytes in
  /// [held] do not draw.
  void _markUndrawn(MediaViewerHeldBytes held) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || identical(held, _undrawn)) return;
      setState(() => _undrawn = held);
    });
  }

  /// The cannot-preview card; [isShared] gives it the shared mark, which only
  /// one place may hold.
  Widget _card({Object? error, VoidCallback? onRetry, bool isShared = true}) {
    final file = widget.item.file;
    if (file == null) return const SizedBox.shrink();
    final tag = isShared ? _markTag : null;
    if (tag != null) _isMarkInCard = true;
    return MediaViewerCannotPreview(
      file: file,
      error: error,
      onRetry: onRetry,
      cannotPreviewLabel: widget.cannotPreviewLabel,
      retryLabel: widget.retryLabel,
      wrapMark: tag == null ? null : (mark) => _shared(mark, tag),
    );
  }
}
