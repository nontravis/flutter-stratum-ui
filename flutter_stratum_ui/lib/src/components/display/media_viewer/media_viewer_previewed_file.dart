import 'dart:async';
import 'dart:collection' show SplayTreeMap;
import 'dart:math' as math;

import 'package:flutter/foundation.dart'
    show ErrorDescription, ValueListenable, clampDouble;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_previewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_extents.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_hand_off.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_held_image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_scroll_gestures.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A loaded file that a [MediaViewerPreviewer] shows, with the scroll, zoom,
/// and card it builds with.
///
/// Give each file its own key.
class MediaViewerPreviewedFile extends StatefulWidget {
  const new({
    super.key,
    required this.previewer,
    required this.file,
    required this.held,
    required this.item,
    required this.fixedBuilder,
    required this.zoomedBuilder,
    required this.loadingBuilder,
    required this.cardBuilder,
    this.zoom,
    this.handOff,
    required this.onShown,
    required this.onLooksGone,
  });

  final MediaViewerPreviewer previewer;
  final MediaViewerFile file;
  final MediaViewerHeldBytes held;

  /// The item whose thumbnail takes the small picture the previewer offers.
  final MediaViewerItem item;

  /// Holds a child at 1x.
  final Widget Function(Widget child) fixedBuilder;

  /// Puts the pages inside the zoom, which reads their scroll controller.
  /// While `isReady` is false they are not shown yet and take no zoom.
  final Widget Function(
    Widget child,
    ScrollController scroll, {
    required bool isReady,
  })
  zoomedBuilder;

  /// Draws the loading look until the previewer has pages; `isSpoken` for the
  /// one a screen reader hears, of which only one is mounted at a time.
  final Widget Function({required bool isSpoken}) loadingBuilder;

  /// Draws the cannot-preview card.
  final Widget Function() cardBuilder;

  /// The zoom around the page; null on a page that is not in view.
  final MediaViewerZoomController? zoom;

  /// The viewer's swipe, which a sideways drag goes to.
  final MediaViewerHandOff? handOff;

  /// Runs when the previewer's pages show, and when anything else first does
  /// that is neither its loading look nor the card.
  final VoidCallback onShown;

  /// Runs when the last of the previewer's loading looks has gone.
  final VoidCallback onLooksGone;

  @override
  State<MediaViewerPreviewedFile> createState() =>
      _MediaViewerPreviewedFileState();
}

class _MediaViewerPreviewedFileState extends State<MediaViewerPreviewedFile> {
  final _scroll = ScrollController();

  /// Stands in for the chrome of a page shown outside a viewer.
  final _noChrome = MediaViewerChromeExtents();

  late Listenable _view = _viewOf(widget.zoom);

  /// The loading look a screen reader hears; null while none is mounted.
  _LoadingLookState? _spokenLook;

  /// The loading looks mounted now, the oldest first.
  final _looks = <_LoadingLookState>{};

  /// The viewer that holds an offer of this page's file.
  MediaViewerState? _offeredTo;

  /// Whether the previewer has asked for the viewer's scroll of pages.
  bool _hasPages = false;
  bool _hasShown = false;

  /// What the previewer's pages wait for, and whether they may show.
  Future<void>? _ready;
  bool _isReady = true;

  /// Whether the previewer's own failure has been reported.
  bool _hasReported = false;

  /// Whether the previewer threw, after which it builds no more.
  bool _hasThrown = false;

  Listenable _viewOf(MediaViewerZoomController? zoom) =>
      Listenable.merge([_scroll, zoom?.transformation]);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkOwnContent());
  }

  /// Tells that the previewer shows content of its own, when the frame just
  /// drawn has neither its loading look nor pages nor the card.
  void _checkOwnContent() {
    final isWaiting = _looks.isNotEmpty || _hasPages;
    if (!mounted || isWaiting || _hasReported || _hasThrown) return;
    _onShown();
  }

  void _onShown() {
    if (_hasShown) return;
    _hasShown = true;
    widget.onShown();
  }

  /// Holds the pages back until [ready] ends, or the one that replaces it.
  /// Pages that have shown stay.
  void _waitFor(Future<void>? ready) {
    if (identical(ready, _ready) && _hasPages) return;
    final hasShownPages = _hasPages && _isReady;
    _ready = ready;
    _hasPages = true;
    if (hasShownPages) {
      ready?.ignore();
      return;
    }
    _isReady = ready == null;
    if (ready == null) return;
    unawaited(
      // Its own future, so one that has already ended calls back after this
      // build.
      Future<void>.value(ready).then(
        (_) => _endHold(ready),
        onError: (Object error, StackTrace stack) =>
            _endHold(ready, () => _reportFailure(error, stack)),
      ),
    );
  }

  /// Shows the pages and runs [report], unless [ended] no longer holds them.
  void _endHold(Future<void> ended, [VoidCallback? report]) {
    if (!mounted || !identical(ended, _ready)) return;
    report?.call();
    setState(() => _isReady = true);
  }

  @override
  void didUpdateWidget(MediaViewerPreviewedFile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.zoom != widget.zoom) _view = _viewOf(widget.zoom);
  }

  @override
  void dispose() {
    _offeredTo?.withdrawThumbnail(widget.item, by: this);
    _scroll.dispose();
    _noChrome.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bytes = widget.held.bytes;
    if (bytes == null) return widget.fixedBuilder(const SizedBox.shrink());
    // The viewer words each page, the app's own text winning.
    final viewer = context.findAncestorStateOfType<MediaViewerState>();
    final pageLabel =
        viewer?.pdfPageLabel ?? builtInLabelsOf(context).mediaViewerPdfPage;
    final chrome = viewer?.chromeExtents ?? _noChrome;
    return _built(
      MediaViewerPreviewRequest(
        bytes: bytes,
        file: widget.file,
        isInView: widget.zoom != null,
        view: _view,
        pageLabel: pageLabel,
        offerThumbnail: (draw) {
          if (!mounted) return;
          _offeredTo = viewer;
          viewer?.offerThumbnail(widget.item, draw, by: this);
        },
        loading: _loadingLook,
        cannotPreview: (error) {
          _reportFailure(error);
          return widget.fixedBuilder(widget.cardBuilder());
        },
        pages:
            ({
              required count,
              required aspectRatioOf,
              required pageBuilder,
              ready,
            }) {
              _waitFor(ready);
              final zoom = _isReady ? widget.zoom : null;
              return _held(
                MediaViewerScrollbar(
                  controller: _scroll,
                  insets: chrome,
                  overlap: StratumTheme.of(context).space.xl4,
                  zoom: zoom,
                  child: widget.zoomedBuilder(
                    _PageList(
                      count: count,
                      aspectRatioOf: aspectRatioOf,
                      pageBuilder: pageBuilder,
                      pageLabel: pageLabel,
                      scroll: _scroll,
                      chrome: chrome,
                      zoom: zoom,
                      handOff: widget.handOff,
                      viewer: viewer,
                      isInView: widget.zoom != null,
                      isReady: _isReady,
                      onShown: widget.onShown,
                    ),
                    _scroll,
                    isReady: _isReady,
                  ),
                ),
              );
            },
      ),
    );
  }

  Widget _loadingLook() => _LoadingLook(
    file: this,
    builder: ({required isSpoken}) =>
        widget.fixedBuilder(widget.loadingBuilder(isSpoken: isSpoken)),
  );

  /// [pages], laid out so they can draw but unseen, unread, and out of reach
  /// under the loading look until they are ready.
  Widget _held(Widget pages) => StackLayout(
    fit: StackFit.expand,
    children: [
      IgnorePointer(
        ignoring: !_isReady,
        child: ExcludeFocus(
          excluding: !_isReady,
          child: Opacity(opacity: _isReady ? 1 : 0, child: pages),
        ),
      ),
      if (!_isReady) _loadingLook(),
    ],
  );

  /// Gives the voice to the oldest look left, after the frame that took the
  /// speaking one away, unless a look mounted in its place has it.
  void _passVoice() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted) return;
    if (_spokenLook == null) _looks.firstOrNull?._takeVoice();
    if (_looks.isEmpty) widget.onLooksGone();
    _checkOwnContent();
  });

  /// Reports the [error] the previewer gave for the file, once however often it
  /// builds; [stack] is where it was thrown, when known.
  void _reportFailure(Object error, [StackTrace? stack]) {
    if (_hasReported) return;
    _hasReported = true;
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack ?? (error is Error ? error.stackTrace : null),
        library: 'flutter_stratum_ui',
        context: ErrorDescription('while previewing a media viewer file'),
        // The file is at fault, so a crash reporter may skip it.
        silent: true,
      ),
    );
  }

  /// What the previewer builds from [request], or the card once it threw.
  Widget _built(MediaViewerPreviewRequest request) {
    if (!_hasThrown) {
      try {
        return widget.previewer.build(context, request);
      } on Object catch (error, stack) {
        _hasThrown = true;
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stack,
            library: 'flutter_stratum_ui',
            context: ErrorDescription('while a media viewer previewer built'),
          ),
        );
      }
    }
    return widget.fixedBuilder(widget.cardBuilder());
  }
}

/// One loading look of a previewer, which may show several, as one for each
/// page. A screen reader hears the oldest one mounted.
class _LoadingLook extends StatefulWidget {
  const new({required this.file, required this.builder});

  final _MediaViewerPreviewedFileState file;
  final Widget Function({required bool isSpoken}) builder;

  @override
  State<_LoadingLook> createState() => _LoadingLookState();
}

class _LoadingLookState extends State<_LoadingLook> {
  @override
  void initState() {
    super.initState();
    _join();
  }

  @override
  void activate() {
    super.activate();
    _join();
  }

  /// Gives the voice up before a look that takes this one's place mounts.
  @override
  void deactivate() {
    final file = widget.file.._looks.remove(this);
    if (identical(file._spokenLook, this)) {
      file
        .._spokenLook = null
        .._passVoice();
    }
    super.deactivate();
  }

  void _join() {
    widget.file._looks.add(this);
    widget.file._spokenLook ??= this;
  }

  void _takeVoice() => setState(() => widget.file._spokenLook = this);

  @override
  Widget build(BuildContext context) =>
      widget.builder(isSpoken: identical(widget.file._spokenLook, this));
}

/// The flattest and the tallest page box, as width over height. A file may
/// declare any size, and a page a pixel high would build every page at once.
const double _minAspectRatio = 1 / 5;
const double _maxAspectRatio = 20;

/// How far a page's top may sit from the scroll's place and still be there.
const double _placeTolerance = 1;

/// Pages in one vertical scroll on the viewer's own black, laid out only near
/// the screen, each named by [pageLabel].
class _PageList extends StatefulWidget {
  const new({
    required this.count,
    required this.aspectRatioOf,
    required this.pageBuilder,
    required this.pageLabel,
    required this.scroll,
    required this.chrome,
    required this.zoom,
    required this.handOff,
    required this.viewer,
    required this.isInView,
    required this.isReady,
    required this.onShown,
  });

  final int count;
  final double Function(int index) aspectRatioOf;
  final IndexedWidgetBuilder pageBuilder;
  final String Function(int page, int count) pageLabel;
  final ScrollController scroll;
  final ValueListenable<EdgeInsets> chrome;
  final MediaViewerZoomController? zoom;
  final MediaViewerHandOff? handOff;

  /// The viewer whose chrome a tap toggles and whose keys step the pages.
  final MediaViewerState? viewer;

  /// Whether the item is the one in view, also while its pages wait with no
  /// zoom.
  final bool isInView;

  /// Whether the pages show; [onShown] runs once they do.
  final bool isReady;
  final VoidCallback onShown;

  @override
  State<_PageList> createState() => _PageListState();
}

class _PageListState extends State<_PageList> with MediaViewerScrollGestures {
  /// The boxes of the pages built now, by index.
  final _built = SplayTreeMap<int, BuildContext>();

  /// The room above the first page, which a step keeps above each page.
  double _topRoom = 0;
  double _gap = 0;

  @override
  ScrollController get scroll => widget.scroll;

  @override
  MediaViewerZoomController? get zoom => widget.zoom;

  @override
  bool get isInView => widget.isInView;

  @override
  MediaViewerHandOff? get handOff => widget.handOff;

  @override
  ValueListenable<EdgeInsets> get chrome => widget.chrome;

  /// A page holds no text to select, so a mouse drags it too.
  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
    PointerDeviceKind.mouse,
  };

  @override
  void initState() {
    super.initState();
    _syncStepper();
    if (widget.isReady) _tellShown();
  }

  @override
  void didUpdateWidget(_PageList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncStepper();
    if (widget.isReady && !oldWidget.isReady) _tellShown();
  }

  void _tellShown() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted) widget.onShown();
  });

  @override
  void dispose() {
    widget.viewer?.dropPageStepper(this);
    super.dispose();
  }

  void _syncStepper() {
    if (widget.zoom != null) {
      widget.viewer?.holdPageStepper(this, _stepBy);
    } else {
      widget.viewer?.dropPageStepper(this);
    }
  }

  double _ratioOf(int index) {
    final ratio = widget.aspectRatioOf(index);
    return ratio.isNaN
        ? 1
        : clampDouble(ratio, _minAspectRatio, _maxAspectRatio);
  }

  @override
  Widget build(BuildContext context) {
    final theme = StratumTheme.of(context, themeMode: ThemeMode.dark);
    return pointers(
      child: touches(
        context,
        onTap: () => widget.viewer?.tapItem(),
        child: _pages(context, theme),
      ),
    );
  }

  Widget _pages(BuildContext context, StratumTheme theme) {
    final sides = MediaQuery.viewPaddingOf(context);
    _gap = theme.space.md;
    final last = widget.count - 1;
    return blocks(
      itemCount: widget.count,
      itemBuilder: (context, index, room) {
        _topRoom = room.top + _gap;
        return _PageColumn(
          top: index == 0 ? _topRoom : 0,
          bottom: index == last
              ? math.max(room.bottom, sides.bottom) + _gap
              : _gap,
          child: _BuiltPage(
            index: index,
            built: _built,
            child: Semantics(
              container: true,
              image: true,
              label: widget.pageLabel(index + 1, widget.count),
              child: ExcludeSemantics(
                child: AspectRatio(
                  aspectRatio: _ratioOf(index),
                  child: widget.pageBuilder(context, index),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// The scroll offset that puts the built page [index] below the chrome; null
  /// when it is not laid out.
  double? _offsetOf(int index) {
    final box = _built[index]?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return null;
    return RenderAbstractViewport.of(box).getOffsetToReveal(box, 0).offset -
        _topRoom;
  }

  /// Scrolls to the page [step] after the one at the top of the screen.
  void _stepBy(int step) {
    if (!scroll.hasClients) return;
    final zoom = this.zoom;
    final panned = zoom == null
        ? 0.0
        : -zoom.transformation.value.getTranslation().y / zoom.scale;
    final top = scroll.position.pixels + panned + _placeTolerance;
    int? current;
    for (final index in _built.keys) {
      final offset = _offsetOf(index);
      if (offset != null && (current == null || offset <= top)) current = index;
    }
    if (current == null) return;
    final target = current + step;
    if (target < 0 || target >= widget.count) return;
    _jumpTo(_offsetOf(target) ?? _besideOffset(current, step));
    // A page's own top, not the place the zoom was panned to.
    if (zoom != null) zoom.panBy(Offset(0, zoom.viewport.height * zoom.scale));
    // A page not laid out before may have landed off the estimate.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final offset = _offsetOf(target);
      if (offset != null) _jumpTo(offset);
    });
  }

  /// Where the page [step] beside [current] starts, from its declared size.
  double _besideOffset(int current, int step) {
    final box = _built[current]!.findRenderObject()! as RenderBox;
    final offset = _offsetOf(current)!;
    return step > 0
        ? offset + box.size.height + _gap
        : offset - _gap - box.size.width / _ratioOf(current + step);
  }

  void _jumpTo(double offset) {
    final position = scroll.position;
    final target = clampDouble(
      offset,
      position.minScrollExtent,
      position.maxScrollExtent,
    );
    if ((target - position.pixels).abs() > _placeTolerance / 2) {
      position.jumpTo(target);
    }
  }
}

/// The column a page sits in: the reading width, centered, clear of the
/// window's sides.
class _PageColumn extends StatelessWidget {
  const new({required this.top, this.bottom = 0, required this.child});

  final double top;
  final double bottom;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final sides = MediaQuery.viewPaddingOf(context);
    return Padding(
      padding: EdgeInsets.only(
        left: sides.left,
        right: sides.right,
        top: top,
        bottom: bottom,
      ),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: StratumTheme.of(context).layouts.maxWidthRead,
          ),
          child: child,
        ),
      ),
    );
  }
}

/// [child] where the first page of a previewed file rests, below the chrome of
/// the viewer around it.
class MediaViewerFirstPagePlace extends StatelessWidget {
  const new({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final gap = StratumTheme.of(context).space.md;
    final chrome = context
        .findAncestorStateOfType<MediaViewerState>()
        ?.chromeExtents;
    if (chrome == null) return _PageColumn(top: gap, child: child);
    return ValueListenableBuilder(
      valueListenable: chrome,
      builder: (context, insets, child) =>
          _PageColumn(top: insets.top + gap, child: child!),
      child: child,
    );
  }
}

/// Lists its box in [built] while the page [index] is mounted.
class _BuiltPage extends StatefulWidget {
  const new({required this.index, required this.built, required this.child});

  final int index;
  final Map<int, BuildContext> built;
  final Widget child;

  @override
  State<_BuiltPage> createState() => _BuiltPageState();
}

class _BuiltPageState extends State<_BuiltPage> {
  @override
  void initState() {
    super.initState();
    widget.built[widget.index] = context;
  }

  @override
  void dispose() {
    widget.built.remove(widget.index);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
