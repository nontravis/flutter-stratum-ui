import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_previewer.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_type.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_announcement.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_band.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_between_bars.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_cannot_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_cache.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_held_image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_pager_rest.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_previewed_file.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_route.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_text_file.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// How long the pager stands still between two pages, as under a finger that
/// holds it, before the files of both load.
const Duration _stillTime = Duration(milliseconds: 300);

/// The page of a file item: its preview, or the cannot-preview card.
///
/// Only an image, a UTF-8 text file, or a file one of the viewer's previewers
/// takes loads for its page, up to [kMediaViewerMaxPreviewBytes]; a larger one
/// shows the card. It loads from [files] once the pager rests or stands still,
/// never while the strip scrubs past it, when its cover or mark stands in. A
/// centered spinner, over the item's cover, shows from the page's first frame
/// until the file has loaded. A load that fails shows
/// the card with its own line and a Retry button. Only a ready
/// image, text, and previewed file zoom; the rest stays at 1x. A video or
/// audio file shows its file mark, and every other kind the card.
/// The card, the mark, and a text cut short each show an Open with button when
/// the viewer lists that action and it takes the item. The card and the mark
/// keep clear of the viewer's bars, and scroll when the room between is short.
///
/// A tagged item with no cover shares its mark, and so flies it, only while the
/// page shows that mark: on the card, and on a video or audio file's page. A
/// page that shows content, or waits for it, shares nothing. A page with a
/// cover or a flying mark keeps its full strength while the viewer opens; any
/// other fades in with the viewer's ground.
///
/// While the page is in view, a screen reader hears each wait for its file
/// start once and end: in [name] when the content shows, else in the card's own
/// words, which it hears too when content gives way to the card.
class MediaViewerFilePage extends StatefulWidget {
  const new({
    super.key,
    required this.item,
    required this.name,
    required this.files,
    required this.imageBuilder,
    required this.standInBuilder,
    this.isScrubbing = false,
    this.zoom,
    this.handOff,
    this.cannotPreviewLabel,
    this.retryLabel,
    this.fileFailedLabel,
    this.loadFailedLabel,
    this.onDoubleTap,
    this.onWheelStep,
  });

  /// The file item to draw.
  final MediaViewerItem item;

  /// What a screen reader reads the page as.
  final String name;

  /// The viewer's cache of loaded files.
  final MediaViewerFileCache files;

  /// Whether the strip is being scrubbed past this page, which loads nothing
  /// until the strip rests.
  final bool isScrubbing;

  /// Draws a ready image file from the holder of its bytes, in the box the
  /// page fills; calls `onDrawn` as the picture shows, and `onFailed` for the
  /// card when the bytes do not draw.
  final Widget Function(
    BuildContext context,
    MediaViewerHeldBytes held, {
    required VoidCallback onDrawn,
    required WidgetBuilder onFailed,
  })
  imageBuilder;

  /// Draws the item's cover, else its mark, for a page the strip scrubs past.
  final WidgetBuilder standInBuilder;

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

  /// The card's second line for a file that arrived and could not be opened;
  /// null reads the built-in text.
  final String? fileFailedLabel;

  /// The card's line after a failed load; null reads the built-in text.
  final String? loadFailedLabel;

  /// The Open with button of the file page around [context]; null when the
  /// viewer lists no such action for its item.
  static Widget? openWithOf(BuildContext context) =>
      context.findAncestorStateOfType<_MediaViewerFilePageState>()?._openWith();

  @override
  State<MediaViewerFilePage> createState() => _MediaViewerFilePageState();
}

class _MediaViewerFilePageState extends State<MediaViewerFilePage> {
  /// The page's hold on its file, so the cache keeps it while it is mounted.
  late MediaViewerFileClaim _claim;

  /// The bytes that did not draw, so the card comes out of the zoom for them
  /// alone and a file that loads again draws afresh.
  MediaViewerHeldBytes? _undrawn;

  /// Whether the shared mark stood on the page as the open began, so that a
  /// flight could pair with it; null before the page shows one.
  bool? _isMarkThereFromStart;

  /// The previewers that threw when asked for a kind, never asked again.
  final _broken = Set<MediaViewerPreviewer>.identity();

  /// The wait for the pager to rest before the file loads.
  MediaViewerRestWait? _restWait;

  /// Whether the page shows a spinner whose end is still to be told.
  bool _isWaiting = false;

  /// Keeps the one spinner through a file's load and its opening, since a new
  /// one would say again that the file loads.
  final GlobalKey _spinnerKey = GlobalKey();

  /// Whether the file's content shows, so a card in its place is news.
  bool _hasContent = false;

  /// Whether the page has started its first load, or the wait for it.
  bool _hasStarted = false;

  /// The words that ended the last wait, and how many waits have ended, so
  /// each end is told once.
  String? _waitEnd;
  int _waitsEnded = 0;

  /// Tells whether a button or a text of the page holds focus; it takes none.
  final _pageFocus = FocusNode(canRequestFocus: false, skipTraversal: true);

  @override
  void initState() {
    super.initState();
    _claimFile();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasStarted) return;
    _hasStarted = true;
    // With reduced motion each step of a held arrow key lands at once, so a
    // page it passes rests too, for less than the wait.
    final hasJumpedHere =
        context.reducesMotion && MediaViewerRoute.isOpenedOf(context).value;
    _loadOnceResting(waitsStill: hasJumpedHere);
  }

  @override
  void dispose() {
    _restWait?.cancel();
    _claim.state.removeListener(_keepFocus);
    _claim.giveBack();
    _pageFocus.dispose();
    super.dispose();
  }

  void _claimFile() {
    _claim = widget.files.claim(widget.item);
    _claim.state.addListener(_keepFocus);
  }

  /// Takes focus to the item before a load replaces the card that holds it,
  /// whether Retry or an action started the load.
  void _keepFocus() {
    final file = widget.item.file;
    if (!_pageFocus.hasFocus || file == null || !_isLoadedToDraw(file)) return;
    if (_claim.state.value is! MediaViewerFileLoading) return;
    context.findAncestorStateOfType<MediaViewerState>()?.keepFocusFromPage();
  }

  @override
  void didUpdateWidget(MediaViewerFilePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isNew =
        !identical(oldWidget.item, widget.item) ||
        !identical(oldWidget.files, widget.files);
    if (isNew) {
      final old = _claim;
      old.state.removeListener(_keepFocus);
      _claimFile();
      old.giveBack();
      _hasContent = false;
      _isMarkThereFromStart = null;
    }
    if (isNew || oldWidget.isScrubbing) _loadOnceResting();
  }

  /// Loads the file now when the pager rests, else once it does or stands
  /// still, so a page passed by loads nothing. With [waitsStill] only standing
  /// still counts.
  void _loadOnceResting({bool waitsStill = false}) {
    _restWait?.cancel();
    final file = widget.item.file;
    if (widget.isScrubbing || file == null || !_isLoadedToDraw(file)) return;
    void load() => widget.files.preview(widget.item);
    bool isResting() => !waitsStill && isMediaViewerPagerResting(context);
    if (isResting()) {
      load();
    } else {
      _restWait = MediaViewerRestWait(
        context,
        isResting,
        load,
        stillTime: _stillTime,
      );
    }
  }

  bool _isLoadedToDraw(MediaViewerFile file) => switch (previewKindOf(file)) {
    MediaViewerPreviewKind.image || MediaViewerPreviewKind.text => true,
    _ => _previewerOf(file) != null,
  };

  /// The app's previewer for [file]; null when none takes its kind or one
  /// throws when asked, and for a kind the viewer shows itself.
  MediaViewerPreviewer? _previewerOf(MediaViewerFile file) {
    final kind = previewKindOf(file);
    if (kind == MediaViewerPreviewKind.image ||
        kind == MediaViewerPreviewKind.text ||
        isPlayableFile(file)) {
      return null;
    }
    final viewer = context.findAncestorStateOfType<MediaViewerState>();
    for (final previewer
        in viewer?.widget.previewers ?? const <MediaViewerPreviewer>[]) {
      if (_broken.contains(previewer)) return null;
      try {
        if (previewer.canPreview(kind)) return previewer;
      } on Object catch (error, stack) {
        _broken.add(previewer);
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'flutter_stratum_ui',
            context: ErrorDescription('while asking a media viewer previewer'),
          ),
        );
        return null;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _pageFocus,
    includeSemantics: false,
    child: StackLayout(
      fit: StackFit.expand,
      children: [
        _page(context),
        if (_waitEnd case final words?)
          MediaViewerAnnouncement(words, key: ValueKey(_waitsEnded)),
      ],
    ),
  );

  /// Ends the wait, if one runs, in [words]. The build that calls it goes on,
  /// so the words come after its frame.
  void _endWait(String words) {
    if (!_isWaiting) return;
    _isWaiting = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.zoom == null) return;
      setState(() {
        _waitEnd = words;
        _waitsEnded++;
      });
    });
  }

  void _onContent() {
    _hasContent = true;
    _endWait(widget.name);
  }

  Widget _page(BuildContext context) {
    final file = widget.item.file;
    if (file == null) return _fixed(const SizedBox.shrink());
    if (isPlayableFile(file)) {
      return _faded(sharesMark: true, _fixed(_playable(file)));
    }
    return ValueListenableBuilder(
      valueListenable: _claim.state,
      // An action may load a file with no preview, which tells its size.
      builder: (context, state, _) => _isLoadedToDraw(file)
          ? _faded(sharesMark: _isCard(state), _loaded(file, state))
          : _faded(sharesMark: true, _fixed(_card(file))),
    );
  }

  /// Fades [child] once: on the close alone where a cover or a flying mark
  /// draws it, else with the ground both ways, since nothing flies to it.
  Widget _faded(Widget child, {required bool sharesMark}) {
    final tag = widget.item.tag;
    if (sharesMark) {
      // A mark that shows later has no flight, though its tag has a source.
      _isMarkThereFromStart ??= MediaViewerRoute.isAtStartOf(context);
    }
    final isFullOnOpen =
        widget.item.picture != null ||
        (sharesMark &&
            _isMarkThereFromStart! &&
            tag != null &&
            MediaViewerRoute.hasSourceOf(context, tag));
    return MediaViewerItemFade(
      opacity: isFullOnOpen
          ? MediaViewerRoute.itemFadeOf(context)
          : MediaViewerRoute.fadeOf(context),
      child: child,
    );
  }

  /// Whether [state] shows the card of a file that was to preview.
  bool _isCard(MediaViewerFileState state) => switch (state) {
    MediaViewerFileFailed() || MediaViewerFileTooLarge() => true,
    MediaViewerFileReady(:final held) => identical(held, _undrawn),
    _ => false,
  };

  Widget? _openWith() {
    final viewer = context.findAncestorStateOfType<MediaViewerState>();
    final action = viewer?.openWithFor(widget.item);
    if (viewer == null || action == null) return null;
    return MediaViewerOpenWithButton(
      viewer: viewer,
      action: action,
      item: widget.item,
    );
  }

  /// The mark is up from the first frame, so a tagged one flies on the open.
  Widget _playable(MediaViewerFile file) {
    final tag = widget.item.tag;
    final mark = MediaViewerFileMark(file: file, size: mediaViewerPageMarkSize);
    final shown = tag == null ? mark : _shared(mark, tag);
    final openWith = _openWith();
    if (openWith == null) return _betweenBars(shown);
    final space = StratumTheme.of(context).space;
    return _betweenBars(
      Padding(
        padding: EdgeInsets.all(space.lg),
        child: ColumnLayout(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          gap: space.md,
          children: [shown, openWith],
        ),
      ),
    );
  }

  Widget _betweenBars(Widget child) =>
      MediaViewerBetweenBars(isInView: widget.zoom != null, child: child);

  Widget _shared(Widget mark, Object tag) => SharedElement(
    tag: tag,
    borderRadius: BorderRadius.zero,
    fit: BoxFit.contain,
    // The opener's picture is no part of the mark's flight.
    flyDestinationAlone: true,
    child: mark,
  );

  /// What [state] draws.
  Widget _loaded(MediaViewerFile file, MediaViewerFileState state) =>
      switch (state) {
        MediaViewerFileIdle() when widget.isScrubbing => _fixed(
          widget.standInBuilder(context),
        ),
        MediaViewerFileIdle() => _fixed(_waiting(null)),
        MediaViewerFileLoading(:final progress) => _fixed(_waiting(progress)),
        MediaViewerFileReady(:final held) when identical(held, _undrawn) =>
          _fixed(_card(file, hasFailed: _previewerOf(file) != null)),
        MediaViewerFileReady(:final held) => _preview(file, held),
        MediaViewerFileTooLarge() => _fixed(_card(file)),
        MediaViewerFileFailed() => _fixed(
          _card(file, onRetry: () => widget.files.retry(widget.item)),
        ),
      };

  /// The look of a page whose file is on its way: the spinner, over the item's
  /// cover when it has one.
  Widget _waiting(double? progress) => StackLayout(
    fit: StackFit.expand,
    children: [
      if (widget.item.picture != null) widget.standInBuilder(context),
      _spinner(progress),
    ],
  );

  /// The spinner at the center. Over a cover it stands on the chrome's dark
  /// ground. A page beside the one in view shows a spinner that says nothing,
  /// as one not [isSpoken] does.
  Widget _spinner(double? progress, {bool isSpoken = true}) {
    _isWaiting = true;
    final theme = StratumTheme.of(context);
    return Center(
      child: ContainerLayout(
        style: WidgetStyle(
          padding: EdgeInsets.all(theme.space.xs2),
          borderRadius: BorderRadius.circular(theme.radius.full),
          backgroundColor: widget.item.picture == null
              ? null
              : mediaViewerBandColor(theme),
        ),
        child: widget.zoom == null || !isSpoken
            ? const StratumSpinnerIndeterminate(
                size: null,
                themeMode: ThemeMode.dark,
              )
            : StratumSpinner(
                key: _spinnerKey,
                type: progress == null
                    ? StratumSpinnerType.indeterminate
                    : StratumSpinnerType.progress,
                value: progress,
                themeMode: ThemeMode.dark,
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

  Widget _preview(MediaViewerFile file, MediaViewerHeldBytes held) {
    final previewer = _previewerOf(file);
    Widget undrawn() {
      _markUndrawn(held);
      // It shares its mark from the next frame, once out of the zoom.
      return _card(file, hasFailed: previewer != null, isShared: false);
    }

    if (previewKindOf(file) == MediaViewerPreviewKind.image) {
      return _zoomed(
        widget.imageBuilder(
          context,
          held,
          onDrawn: _onContent,
          onFailed: (_) => undrawn(),
        ),
      );
    }
    if (previewer != null) {
      return MediaViewerPreviewedFile(
        key: ObjectKey(held),
        previewer: previewer,
        file: file,
        held: held,
        fixedBuilder: _fixed,
        zoomedBuilder: (child, scroll) => _zoomed(child, scroller: scroll),
        loadingBuilder: ({required isSpoken}) =>
            _spinner(null, isSpoken: isSpoken),
        onShown: _onContent,
        cardBuilder: undrawn,
        zoom: widget.zoom,
        handOff: widget.handOff,
      );
    }
    return MediaViewerTextFile(
      key: ObjectKey(held),
      held: held,
      fixedBuilder: _fixed,
      zoomedBuilder: (child, scroll) => _zoomed(child, scroller: scroll),
      loadingBuilder: () => _spinner(null),
      onShown: _onContent,
      cardBuilder: undrawn,
      zoom: widget.zoom,
      handOff: widget.handOff,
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

  /// The lines the card shows, as one phrase.
  String _cardWords({required bool hasFailed, required bool isLoadFailed}) {
    final labels = builtInLabelsOf(context);
    if (isLoadFailed) {
      return widget.loadFailedLabel ?? labels.mediaViewerLoadFailed;
    }
    return [
      widget.cannotPreviewLabel ?? labels.mediaViewerCannotPreview,
      if (hasFailed) widget.fileFailedLabel ?? labels.mediaViewerFileFailed,
    ].join(', ');
  }

  /// The cannot-preview card; [isShared] lets the mark of a tagged item with no
  /// cover fly.
  Widget _card(
    MediaViewerFile file, {
    bool hasFailed = false,
    VoidCallback? onRetry,
    bool isShared = true,
  }) {
    // A cover, not the mark, is the picture of an item that has one.
    final tag = isShared && widget.item.picture == null
        ? widget.item.tag
        : null;
    if (_hasContent) {
      _hasContent = false;
      _isWaiting = true;
    }
    _endWait(_cardWords(hasFailed: hasFailed, isLoadFailed: onRetry != null));
    return _betweenBars(
      MediaViewerCannotPreview(
        file: file,
        loadedSize: _claim.loadedSize,
        hasFailed: hasFailed,
        openWith: _openWith(),
        onRetry: onRetry,
        cannotPreviewLabel: widget.cannotPreviewLabel,
        retryLabel: widget.retryLabel,
        fileFailedLabel: widget.fileFailedLabel,
        loadFailedLabel: widget.loadFailedLabel,
        wrapMark: tag == null ? null : (mark) => _shared(mark, tag),
      ),
    );
  }
}
