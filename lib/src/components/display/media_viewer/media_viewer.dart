import 'dart:async' show unawaited;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show curveOf, durationOf;
import 'package:flutter_stratum_ui/src/components/common/base/stateful_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_caption.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_visibility.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_dismiss.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_pager.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_side_buttons.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_top_bar.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The viewer's full-screen stage: a black ground, the item in view, and the
/// controls inside the notch and system-bar insets.
///
/// Reads every dark-theme token from [ThemeMode.dark], whatever the app's
/// mode. Out of range, [initialIndex] falls to the nearest valid index.
class MediaViewer extends StratumStatefulWidget {
  const new({
    super.key,
    required this.items,
    this.initialIndex = 0,
    this.actions = const [],
    this.semanticLabel,
    this.zoomInLabel,
    this.zoomOutLabel,
    this.nextLabel,
    this.previousLabel,
    this.videoBadgeLabel,
    this.positionLabelBuilder,
  }) : assert(items.length > 0, 'A MediaViewer needs at least one item.'),
       super(themeMode: ThemeMode.dark);

  /// The items to show; at least one.
  final List<MediaViewerItem> items;

  /// The zero-based place of the item shown first.
  final int initialIndex;

  /// The app's own actions, drawn after the zoom buttons.
  final List<MediaViewerAction> actions;

  /// The route's screen-reader name; null reads the built-in label.
  final String? semanticLabel;

  /// The zoom in button's name; null reads the built-in label.
  final String? zoomInLabel;

  /// The zoom out button's name; null reads the built-in label.
  final String? zoomOutLabel;

  /// The next button's name; null reads the built-in label.
  final String? nextLabel;

  /// The previous button's name; null reads the built-in label.
  final String? previousLabel;

  /// The video badge's text; null reads the built-in label.
  final String? videoBadgeLabel;

  /// Words the position of an item, from its one-based place, the item
  /// count, and the item; null reads the built-in text.
  final String Function(int position, int count, MediaViewerItem item)?
  positionLabelBuilder;

  @override
  State<MediaViewer> createState() => MediaViewerState();
}

/// The state of [MediaViewer]: the item in view, its zoom, and the pager.
///
/// Each part of the stage listens to the values it draws, so a page change
/// or a zoom frame rebuilds only the parts it changes.
class MediaViewerState extends State<MediaViewer>
    with SingleTickerProviderStateMixin {
  late final _current = ValueNotifier<int>(
    widget.initialIndex.clamp(0, widget.items.length - 1),
  );
  late final _zoom = MediaViewerZoomController(vsync: this);
  late final _pager = MediaViewerPagerController(initialPage: _current.value);
  final _chrome = MediaViewerChromeVisibility();
  final _isLocked = ValueNotifier<bool>(false);
  final _canZoomIn = ValueNotifier<bool>(true);
  final _canZoomOut = ValueNotifier<bool>(false);
  final _isDetailed = ValueNotifier<bool>(false);

  /// What the current page draws beside its item: the zoom limits its
  /// actions follow and whether it shows the full detail.
  late final _currentLooks = Listenable.merge([
    _canZoomIn,
    _canZoomOut,
    _isDetailed,
  ]);

  /// The page widgets by index, made once, so a pager rebuild rebuilds no
  /// page.
  final _pages = <int, Widget>{};
  Animation<double>? _routeAnimation;
  bool _wasHandingOff = false;

  /// The one zoom of the item in view; it returns to 1× on a page change.
  MediaViewerZoomController get zoom => _zoom;

  /// The zero-based place of the item in view.
  int get index => _current.value;

  /// Shows the item at [index] at once, with no page animation.
  @visibleForTesting
  void showItem(int index) {
    assert(
      index >= 0 && index < widget.items.length,
      'showItem index $index lies outside the ${widget.items.length} items.',
    );
    _pager.jumpToPage(index);
    _commit(index);
  }

  @override
  void initState() {
    super.initState();
    _zoom.handOff = _pager;
    _zoom.addListener(_syncLock);
    _pager.addListener(_onPagerChanged);
  }

  @override
  void didUpdateWidget(MediaViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    _pages.clear();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _pages.clear();
    _chrome.isScreenReaderOn = MediaQuery.accessibleNavigationOf(context);
    _startChromeWhenOpen();
    final level = StratumTheme.of(context).animation.normal;
    _pager.useMotion(
      duration: context.reducesMotion ? Duration.zero : durationOf(level),
      curve: curveOf(level),
    );
  }

  /// Runs the chrome's hide timer once the route's open transition ends, so
  /// the chrome shows for its whole first 3 seconds.
  void _startChromeWhenOpen() {
    if (_routeAnimation != null) return;
    final animation = ModalRoute.of(context)?.animation;
    if (animation == null || animation.isCompleted) {
      _chrome.start();
      return;
    }
    _routeAnimation = animation..addStatusListener(_onRouteStatus);
  }

  void _onRouteStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _routeAnimation?.removeStatusListener(_onRouteStatus);
    _chrome.start();
  }

  @override
  void dispose() {
    _routeAnimation?.removeStatusListener(_onRouteStatus);
    _zoom
      ..removeListener(_syncLock)
      ..dispose();
    _pager
      ..removeListener(_onPagerChanged)
      ..dispose();
    _chrome.dispose();
    _current.dispose();
    _isLocked.dispose();
    _canZoomIn.dispose();
    _canZoomOut.dispose();
    _isDetailed.dispose();
    super.dispose();
  }

  /// Makes [page] the item in view, returns its zoom to 1×, and drops the
  /// full detail of the item that leaves.
  void _commit(int page) {
    if (page == _current.value || !mounted) return;
    _zoom.reset(animate: false);
    _isDetailed.value = false;
    _current.value = page;
  }

  void _onSettled(int page) {
    if (!_pager.isHoldingPage) _commit(page);
  }

  void _onPagerChanged() {
    final isHoldingPage = _pager.isHoldingPage;
    if (_wasHandingOff && !isHoldingPage) _commit(_pager.currentPage);
    _wasHandingOff = isHoldingPage;
    _syncLock();
  }

  /// Locks the pager while the item is zoomed or a hand-off drag runs,
  /// redraws the item's actions when a zoom limit is reached or left, and
  /// shows the item's full detail once it zooms past 1×, until it leaves.
  void _syncLock() {
    if (!mounted) return;
    if (_zoom.isZoomed) _isDetailed.value = true;
    _isLocked.value = _zoom.isZoomed || _pager.isHoldingPage;
    _canZoomIn.value = _zoom.canZoomIn;
    _canZoomOut.value = _zoom.canZoomOut;
  }

  /// Pops the viewer through its navigator while its route is the current
  /// one, so a `PopScope` stays in charge.
  Future<void> _close() async {
    if (ModalRoute.of(context)?.isCurrent ?? false) {
      await Navigator.maybePop(context);
    }
  }

  /// The page a step counts from: the one a move in flight lands on, else
  /// the one in view.
  int get _stepBase => _pager.movingTo ?? _pager.currentPage;

  void _pageBy(int step) => _moveTo(_stepBase + step);

  bool _canPageBy(int step) {
    final target = _stepBase + step;
    return !_zoom.isZoomed && target >= 0 && target < widget.items.length;
  }

  /// Moves to [page]; a move still in flight lands at once first, so the
  /// item in view keeps up with a held key or quick presses.
  void _moveTo(int page) {
    final landing = _pager.movingTo;
    if (landing != null) {
      _pager.jumpToPage(landing);
      _commit(landing);
    }
    unawaited(_pager.moveTo(page));
  }

  @override
  Widget build(BuildContext context) {
    final label =
        widget.semanticLabel ?? builtInLabelsOf(context).mediaViewerLabel;
    // Esc sits above the focus scope so it also reaches a scope node that
    // holds focus itself, and it asks the route to pop through the
    // navigator, so a `PopScope` stays in charge. The arrow keys page here
    // too: a zoomed item's pan action sits below and takes them first.
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: label,
      child: Shortcuts(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
          SingleActivator(LogicalKeyboardKey.arrowLeft): _PageIntent(
            isRight: false,
          ),
          SingleActivator(LogicalKeyboardKey.arrowRight): _PageIntent(
            isRight: true,
          ),
        },
        child: Actions(
          actions: {
            DismissIntent: CallbackAction<DismissIntent>(
              onInvoke: (_) {
                unawaited(_close());
                return null;
              },
            ),
            _PageIntent: _PageAction(
              isRtl: Directionality.of(context) == TextDirection.rtl,
              canPageBy: _canPageBy,
              pageBy: _pageBy,
            ),
          },
          child: MediaViewerZoomKeys(
            controller: _zoom,
            child: FocusTraversalGroup(
              policy: OrderedTraversalPolicy(),
              child: FocusScope(
                autofocus: true,
                child: MediaViewerDismiss(
                  isEnabled: () => !_zoom.isZoomed,
                  onClose: _close,
                  overlay: MediaViewerChromeFade(
                    visibility: _chrome,
                    child: ContainerLayout(
                      style: WidgetStyle(
                        padding: MediaQuery.viewPaddingOf(context),
                      ),
                      child: StackLayout(
                        fit: StackFit.expand,
                        children: _controls(),
                      ),
                    ),
                  ),
                  child: ValueListenableBuilder<bool>(
                    valueListenable: _isLocked,
                    builder: (context, isLocked, _) => MediaViewerPager(
                      controller: _pager,
                      itemCount: widget.items.length,
                      isLocked: isLocked,
                      onSettled: _onSettled,
                      itemBuilder: _page,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _page(BuildContext context, int index) => _pages[index] ??= _PageSlot(
    key: ValueKey(index),
    index: index,
    current: _current,
    looks: _currentLooks,
    builder: (context, isCurrent) => MediaViewerPage(
      item: widget.items[index],
      position: index + 1,
      count: widget.items.length,
      zoom: isCurrent ? _zoom : null,
      isDetailed: isCurrent && _isDetailed.value,
      onTap: _chrome.tap,
      onDoubleTap: _chrome.doubleTapped,
      customActions: isCurrent ? _itemActions(context) : null,
      videoBadgeLabel: widget.videoBadgeLabel,
      positionLabelBuilder: widget.positionLabelBuilder,
    ),
  );

  /// The screen-reader actions of the item in view: each one the chrome's
  /// button of the same name, absent where that button is disabled or gone.
  Map<CustomSemanticsAction, VoidCallback> _itemActions(BuildContext context) {
    final labels = builtInLabelsOf(context);
    final index = _current.value;
    return {
      if (index < widget.items.length - 1)
        CustomSemanticsAction(
          label: widget.nextLabel ?? labels.nextLabel,
        ): () =>
            _pageBy(1),
      if (index > 0)
        CustomSemanticsAction(
          label: widget.previousLabel ?? labels.previousLabel,
        ): () =>
            _pageBy(-1),
      if (_canZoomIn.value)
        CustomSemanticsAction(label: widget.zoomInLabel ?? labels.zoomInLabel):
            _zoom.zoomIn,
      if (_canZoomOut.value)
        CustomSemanticsAction(
          label: widget.zoomOutLabel ?? labels.zoomOutLabel,
        ): _zoom.zoomOut,
      CustomSemanticsAction(label: labels.closeButtonLabel): () =>
          unawaited(_close()),
    };
  }

  /// One chrome part, keyed by its Tab [order] so a part that comes or goes
  /// never hands its state to another.
  Widget _part(double order, Widget child) => MediaViewerChromePart(
    key: ValueKey(order),
    visibility: _chrome,
    order: order,
    child: child,
  );

  /// The controls inside the notch and bar insets: the top bar, the caption
  /// above the strip, and, with 2 or more items, the side buttons and strip.
  List<Widget> _controls() {
    final hasMany = widget.items.length > 1;
    return [
      if (hasMany)
        _part(
          _sideOrder,
          MediaViewerSideButtons(
            index: _current,
            count: widget.items.length,
            previousLabel: widget.previousLabel,
            nextLabel: widget.nextLabel,
            onPrevious: () => _pageBy(-1),
            onNext: () => _pageBy(1),
          ),
        ),
      Align(
        alignment: Alignment.topCenter,
        child: _part(
          _topOrder,
          MediaViewerTopBar(
            items: widget.items,
            index: _current,
            actions: widget.actions,
            zoom: _zoom,
            canZoomIn: _canZoomIn,
            canZoomOut: _canZoomOut,
            onClose: _close,
            zoomInLabel: widget.zoomInLabel,
            zoomOutLabel: widget.zoomOutLabel,
            positionLabelBuilder: widget.positionLabelBuilder,
          ),
        ),
      ),
      Align(
        alignment: Alignment.bottomCenter,
        child: ValueListenableBuilder<int>(
          valueListenable: _current,
          child: hasMany
              ? _part(
                  _stripOrder,
                  MediaViewerStrip(
                    items: widget.items,
                    index: _current,
                    positionLabelBuilder: widget.positionLabelBuilder,
                    onPicked: _moveTo,
                  ),
                )
              : null,
          builder: (context, index, strip) {
            final caption = widget.items[index].caption;
            return ColumnLayout(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (caption != null && caption.isNotEmpty)
                  _part(_captionOrder, MediaViewerCaption(text: caption)),
                ?strip,
              ],
            );
          },
        ),
      ),
    ];
  }
}

/// A page that rebuilds only when it becomes or stops being the item in
/// view, or, while current, when [looks] notifies.
class _PageSlot extends StatefulWidget {
  const new({
    super.key,
    required this.index,
    required this.current,
    required this.looks,
    required this.builder,
  });

  final int index;
  final ValueListenable<int> current;
  final Listenable looks;
  final Widget Function(BuildContext context, bool isCurrent) builder;

  @override
  State<_PageSlot> createState() => _PageSlotState();
}

class _PageSlotState extends State<_PageSlot> {
  late bool _isCurrent = _isCurrentNow;

  bool get _isCurrentNow => widget.current.value == widget.index;

  @override
  void initState() {
    super.initState();
    widget.current.addListener(_onCurrent);
    widget.looks.addListener(_onLooks);
  }

  @override
  void didUpdateWidget(_PageSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    oldWidget.current.removeListener(_onCurrent);
    oldWidget.looks.removeListener(_onLooks);
    widget.current.addListener(_onCurrent);
    widget.looks.addListener(_onLooks);
    _isCurrent = _isCurrentNow;
  }

  @override
  void dispose() {
    widget.current.removeListener(_onCurrent);
    widget.looks.removeListener(_onLooks);
    super.dispose();
  }

  void _onCurrent() {
    if (_isCurrentNow == _isCurrent) return;
    setState(() => _isCurrent = _isCurrentNow);
  }

  void _onLooks() {
    if (_isCurrent) setState(() {});
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _isCurrent);
}

/// The Tab order of the chrome: the top bar, the side buttons, the caption,
/// then the strip.
const double _topOrder = 0;
const double _sideOrder = 1;
const double _captionOrder = 2;
const double _stripOrder = 3;

/// A step to the item on the arrow key's side of the screen.
class _PageIntent extends Intent {
  const new({required this.isRight});

  final bool isRight;
}

/// Pages only an item at 1× with a neighbor that way, so any other press
/// bubbles on.
class _PageAction extends Action<_PageIntent> {
  new({required this.isRtl, required this.canPageBy, required this.pageBy});

  final bool isRtl;
  final bool Function(int step) canPageBy;
  final void Function(int step) pageBy;

  int _step(_PageIntent intent) => intent.isRight != isRtl ? 1 : -1;

  @override
  bool isEnabled(_PageIntent intent) => canPageBy(_step(intent));

  @override
  Object? invoke(_PageIntent intent) {
    pageBy(_step(intent));
    return null;
  }
}
