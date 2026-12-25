/// @docImport 'package:flutter_stratum_ui/src/components/common/layout/custom_scroll_view_layout.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/common/layout/grid_view_layout.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/common/layout/nested_scroll_view_layout.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/common/layout/page_view_layout.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/common/model/focus_group.dart';
/// @docImport 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
library;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/focus_group.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/scroll_key_layer.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stratum_scrollbar_behavior.dart';
import 'package:flutter_stratum_ui/src/components/common/model/focus_border/stratum_focus_border_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll_focus/scroll_focus_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/text_entry_guard.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/focus_type.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';

/// The scroll behavior for a layout scroll view at [context].
///
/// Starts from the theme's `scrollBehavior` with the theme's `physics` when
/// a [StratumThemeApplication] is above [context]. Without a theme it
/// starts from the [ScrollConfiguration] above the outermost [ScrollFrame],
/// so an outer frame's choices never reach an inner one. A null
/// [scrollbars] keeps the behavior's own choice, which shows a scrollbar on
/// desktop. Wherever the behavior draws a scrollbar, the result draws a
/// [StratumScrollbar] instead. A scroll view's own `physics` parameter
/// applies on top of the result.
ScrollBehavior resolveScrollBehavior(BuildContext context, {bool? scrollbars}) {
  final theme = StratumThemeApplication.maybeOf(context);
  final behavior =
      theme?.scrollBehavior ??
      _ScrollFrameScope.maybeBaseOf(context) ??
      ScrollConfiguration.of(context);
  return StratumScrollbarBehavior(
    base: behavior.copyWith(physics: theme?.physics, scrollbars: scrollbars),
  );
}

/// The media padding on both ends of [axis] at [context], which a layout
/// scroll view pads its content by, as a [BoxScrollView] with no padding of
/// its own does; zero with no [MediaQuery] above.
EdgeInsets scrollAxisMediaPadding(BuildContext context, Axis axis) {
  final padding = MediaQuery.maybePaddingOf(context) ?? EdgeInsets.zero;
  return switch (axis) {
    Axis.vertical => padding.copyWith(left: 0, right: 0),
    Axis.horizontal => padding.copyWith(top: 0, bottom: 0),
  };
}

/// [child] under its media data with the padding on both ends of [axis]
/// removed, since the scroll view around it pads by that padding already, so
/// a `SafeArea` or a nested scroll view inside pads nothing twice.
class ScrollAxisMediaConsumed extends StatelessWidget {
  const new({super.key, required this.axis, required this.child});

  final Axis axis;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeOf(context) == null) return child;
    final vertical = axis == Axis.vertical;
    return MediaQuery.removePadding(
      context: context,
      removeTop: vertical,
      removeBottom: vertical,
      removeLeft: !vertical,
      removeRight: !vertical,
      child: child,
    );
  }
}

/// Applies [resolveScrollBehavior] to the scroll view in [child].
///
/// The behavior also reaches Flutter scroll views inside the items. Layout
/// scroll views among them resolve their own behavior, from the theme or
/// from the configuration above the outermost frame.
class ScrollFrame extends StatelessWidget {
  const new({super.key, this.showScrollbar, required this.child});

  /// Null keeps the behavior's choice: a scrollbar on desktop.
  final bool? showScrollbar;
  final Widget child;

  /// The style of the box around a viewport.
  ///
  /// With [scrollsPadding], the default, the padding moves into the scroll
  /// view so it scrolls with the content; without it the padding stays on
  /// the box and insets the viewport. A rounded box clips the viewport to
  /// its corners unless the style sets its own `clipBehavior`.
  static WidgetStyle boxStyle(WidgetStyle style, {bool scrollsPadding = true}) {
    return style.copyWith(
      padding: scrollsPadding ? null : style.padding,
      clipBehavior:
          style.clipBehavior ??
          (style.borderRadius == null ? null : Clip.antiAlias),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _ScrollFrameScope(
      base:
          _ScrollFrameScope.maybeBaseOf(context) ??
          ScrollConfiguration.of(context),
      child: ScrollConfiguration(
        behavior: resolveScrollBehavior(context, scrollbars: showScrollbar),
        child: child,
      ),
    );
  }
}

/// Carries the [ScrollConfiguration] that was above the outermost
/// [ScrollFrame] down to the frames nested inside it.
class _ScrollFrameScope extends InheritedWidget {
  const new({required this.base, required super.child});

  final ScrollBehavior base;

  static ScrollBehavior? maybeBaseOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ScrollFrameScope>()
        ?.base;
  }

  @override
  bool updateShouldNotify(_ScrollFrameScope oldWidget) =>
      base != oldWidget.base;
}

/// Whether a scroll view takes keyboard focus when its `focusable` is null:
/// on web, mobile web included, and on desktop. Such a scroller is a Tab
/// stop only while it can scroll, as in Firefox.
bool defaultScrollFocusable({
  required bool isWeb,
  required TargetPlatform platform,
}) {
  return isWeb ||
      const {
        TargetPlatform.macOS,
        TargetPlatform.windows,
        TargetPlatform.linux,
      }.contains(platform);
}

/// The screen direction of the arrow [key] when it points along [axis];
/// null for any other key, an arrow across [axis] included.
AxisDirection? arrowAlong(LogicalKeyboardKey key, Axis axis) {
  final direction = switch (key) {
    LogicalKeyboardKey.arrowUp => AxisDirection.up,
    LogicalKeyboardKey.arrowDown => AxisDirection.down,
    LogicalKeyboardKey.arrowLeft => AxisDirection.left,
    LogicalKeyboardKey.arrowRight => AxisDirection.right,
    _ => null,
  };
  if (direction == null || axisDirectionToAxis(direction) != axis) {
    return null;
  }
  return direction;
}

/// Jumps [position] to its end. A lazy list only estimates its extent, so
/// it jumps again after each frame until the extent stops changing, at
/// most three more times, while [attached] holds.
///
/// - [retry]: runs each later jump; by default at once, in the post-frame
///   callback that saw the extent change.
void jumpToEnd(
  ScrollPosition position, {
  required ValueGetter<bool> attached,
  void Function(VoidCallback jump) retry = _jumpNow,
}) {
  void jump(int retries) {
    final extent = position.maxScrollExtent;
    position.jumpTo(extent);
    if (retries == 0) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached() && position.maxScrollExtent != extent) {
        retry(() => jump(retries - 1));
      }
    });
  }

  jump(3);
}

/// Runs [jump] at once: [jumpToEnd]'s default retry.
void _jumpNow(VoidCallback jump) => jump();

bool _isPageKey(LogicalKeyboardKey key) =>
    key == LogicalKeyboardKey.pageUp || key == LogicalKeyboardKey.pageDown;

/// Whether [position] has room left toward the end that [delta] points at.
bool _hasRoom(ScrollPosition position, double delta) {
  final room = delta > 0
      ? position.maxScrollExtent - position.pixels
      : position.pixels - position.minScrollExtent;
  return room > precisionErrorTolerance;
}

/// Whether a page key is held that an area took.
@visibleForTesting
bool get debugIsPageKeyHeld => _PageKeyHold.current != null;

/// The held page key and the area that took its press, one for every area,
/// so an area knows a hold that began in another one. It ends itself on the
/// key's release, wherever focus is then.
class _PageKeyHold {
  new _(this.key, this.owner) {
    HardwareKeyboard.instance.addHandler(_endOnRelease);
  }

  static _PageKeyHold? current;

  final LogicalKeyboardKey key;
  final _ScrollFocusState owner;

  static void take(LogicalKeyboardKey key, _ScrollFocusState owner) {
    end();
    current = _PageKeyHold._(key, owner);
  }

  static void end() {
    final hold = current;
    if (hold == null) return;
    HardwareKeyboard.instance.removeHandler(hold._endOnRelease);
    current = null;
  }

  bool _endOnRelease(KeyEvent event) {
    if (event is KeyUpEvent && event.logicalKey == key) end();
    return false;
  }
}

/// [style]'s duration, else [Duration.zero] for a hand-built [AnimationStyle]
/// that sets none (for example [AnimationStyle.noAnimation]).
Duration _durationOf(AnimationStyle style) => style.duration ?? Duration.zero;

/// [style]'s curve, else [Curves.easeInOutSine] for a hand-built
/// [AnimationStyle] that sets none.
Curve _curveOf(AnimationStyle style) => style.curve ?? Curves.easeInOutSine;

/// How the keys of a [ScrollFocus] move its view.
enum ScrollFocusMode {
  /// Arrows scroll 50 px, Page Up and Page Down 0.8 of the viewport, and
  /// Home and End jump to the first and last item.
  lines,

  /// The view is a [PageView]: arrows along the axis go to the page on that
  /// side of the screen, Page Up and Page Down to the previous and next
  /// page, and Home and End to the first and last page.
  pages,
}

/// Keyboard scrolling for one scroll view: the focus node, the keys,
/// and the focus ring.
///
/// With a null [focusable] on web and desktop, the area is a Tab stop only
/// while its content overflows, under a collapsing header the header's
/// extent included. The stop comes and goes after layout, and the content
/// keeps its State and offset. Focus on an area that stops overflowing
/// stays until the next move, and focus handed to it in code stays too.
/// While it is no stop, a screen reader reads its label and finds it
/// focusable only while it holds focus.
///
/// A change of [focusable] keeps [child]'s State, the scroll offset, and
/// focus. A viewport that holds focus as [focusable] turns off keeps it,
/// with the ring and no keys, until the next move, even if [ownsFocus]
/// turns off with it.
///
/// Sits outside the box's clip, so the ring, which paints outside the box,
/// stays visible: around the box of a scroll view, and in `boxBuilder` for
/// a box layout with `scroll`. When the ring around the box would not lie
/// wholly inside the window, as around a box that fills it, the ring
/// paints inside the box edge, over the content, instead. The box decides
/// after layout, when its own node gains focus and when the window size
/// changes.
///
/// Every layout scroll view, focusable or not, makes its content, inside
/// the box, one traversal group through [contentGroup], so Tab order puts
/// a focusable box's Tab stop before every item inside, and a focused node
/// the view keeps alive off screen comes back into view before a traversal
/// moves from it. Reading order sorts by unclipped rects; without the group
/// an item scrolled above the viewport sorts before the Tab stop, and Tab
/// from that item lands on the stop instead of the next item. The group
/// leaves arrow keys and their history to the group around the box, so
/// desktop arrows move as if it were not there.
///
/// With [ownsFocus] false it wraps a tap
/// surface that takes focus, adds no Tab stop of its own, and acts on keys
/// that bubble up from the surface's node. Both modes build the same
/// widgets, so a flip of [ownsFocus] keeps [child]'s State and the scroll
/// offset. When [ownsFocus] flips while the box's Tab stop holds focus,
/// focus moves after the frame to the new Tab stop: the own node, or the
/// surface's. Focus outside the box, or on an item inside it, stays put.
///
/// While the viewport node holds focus, the arrows along [axis] scroll
/// 50 px, Page Up and Page Down scroll 0.8 of the viewport, and Home and
/// End jump to the first and last item. An arrow or a page moves over the
/// theme's `fast` level, or jumps when the app or the platform asks for
/// less motion. While an item inside holds focus, the arrows keep
/// Flutter's default, and Page Up, Page Down, Home, and End still scroll.
/// No key acts while focus is inside a text field.
///
/// A key this area cannot use goes on to the area around it, else to the
/// platform default: Page Up, Page Down, Home, and End while the content
/// fits, and Page Up or Page Down once the view rests at that end. Home and
/// End stay with an area that can scroll. The arrows on an area that fits
/// keep the platform default, which moves focus. A held page key stays with
/// the area that took its press: the repeats stop at that area's end, and
/// only a new press goes on. Inside a layer open over the page, such as a
/// menu, a drawer, a modal, or a popover, Page Up, Page Down, Home, and End
/// never scroll anything outside the layer.
///
/// The scroll view reads its controller through [controllerOf]: the
/// caller's [controller]; else none when it inherits the
/// [PrimaryScrollController], which the keys then use; else, when
/// [focusable], an internal one.
///
/// In [ScrollFocusMode.pages] the view is a [PageView]. The arrows along
/// [axis] go to the page on that side of the screen, Page Down and Page Up
/// to the next and the previous page, and Home and End to the first and
/// the last page; End needs [pageCount], and without it moves nothing. A
/// page change slides over the theme's `slow` level, or jumps when the app
/// or the platform asks for less motion or the level has no duration; Home
/// and End always jump. A key during a slide counts from the slide's target
/// page. A key that would
/// go past the first or last page is not handled, except that a view still
/// sliding to that page keeps Page Up and Page Down. The page view
/// never inherits the [PrimaryScrollController]: [controller] must be a
/// [PageController], and without one a focusable view gets an internal
/// one.
///
/// Each page sits in [page]. While a node inside a page holds focus, the
/// arrows keep Flutter's default, and when Page Up, Page Down, Home, or End
/// changes the page, focus moves after the change to the first node of the
/// new page in Tab order, else to the view's own node. When focus moves
/// into another page, as Tab does into a neighbor page that
/// `allowImplicitScrolling` built, the view shows that page whole by the
/// same slide or jump.
///
/// In the body of a [NestedScrollView], when the keys scroll through its
/// inner controller, which a vertical scroll view in the body inherits as
/// the [PrimaryScrollController], they move the header and the body as one
/// range: the header's collapse extent, then the body's extent. An arrow
/// or a page first collapses or expands the header and then scrolls the
/// body, and a press that crosses the header's extent moves both; Home
/// expands the header and returns the body to its start, and End scrolls
/// the body to its end and collapses the header. When the inner controller
/// holds several positions, as during a tab swipe, the keys move the one
/// of the scroll view below this widget.
///
/// Exported from `layout/layout.dart`, so an app names it as the key of
/// every scrolling area's app-wide `ScrollFocusStyle`.
class ScrollFocus extends StatefulWidget {
  const new({
    super.key,
    required this.focusable,
    required this.axis,
    this.mode = ScrollFocusMode.lines,
    this.controller,
    this.primary,
    this.pageCount,
    this.semanticsLabel,
    this.borderRadius,
    this.ownsFocus = true,
    required this.child,
    this.customStyle,
  }) : assert(
         semanticsLabel != '',
         'ScrollFocus.semanticsLabel must not be empty; '
         'pass null for no label.',
       );

  /// Whether the viewport takes focus and handles keys: true makes it a Tab
  /// stop whether or not its content fits, false adds no stop and no keys,
  /// and null, the platform default ([defaultScrollFocusable]), makes it a
  /// stop only while it can scroll. A change keeps [child]'s State, the
  /// scroll offset, and focus.
  final bool? focusable;

  /// The scroll axis the arrows act along.
  final Axis axis;

  /// How the keys move the view; it must not change between builds.
  final ScrollFocusMode mode;
  final ScrollController? controller;
  final bool? primary;

  /// The number of pages in [ScrollFocusMode.pages]; null when unknown,
  /// which makes End do nothing.
  final int? pageCount;

  /// Names the viewport for a screen reader, whether or not it takes focus.
  /// Without [ownsFocus] it is read only while the viewport keeps focus after
  /// [focusable] turned off. An empty text asserts in debug builds.
  final String? semanticsLabel;

  /// Shape of the focus ring.
  final BorderRadiusGeometry? borderRadius;

  /// Whether this widget owns the viewport node, the Tab stop; false when
  /// it wraps a tap surface whose node takes focus instead. A surface that
  /// cannot take focus, such as a disabled or hover-only one, leaves it
  /// true.
  final bool ownsFocus;

  /// This area's own style: its `focus` field restyles this area's focus
  /// ring, level 3, over the app-wide `ScrollFocusStyle` under `ScrollFocus`
  /// in `componentPartDefaults`, level 2; every field of
  /// it takes effect.
  final ScrollFocusStyle? customStyle;
  final Widget child;

  /// The controller that the scroll view below the nearest [ScrollFocus]
  /// passes on; null lets it inherit the [PrimaryScrollController] or make
  /// its own.
  static ScrollController? controllerOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ScrollFocusScope>()
        ?.controller;
  }

  /// Wraps [child], the scroll view of a layout scroller inside its box, in
  /// the traversal group that keeps the box's Tab stop ahead of the items
  /// inside and places a focused node kept alive off screen before a
  /// traversal moves from it, also from inside a group of its own.
  static Widget contentGroup(Widget child) {
    return FocusTraversalGroup(
      policy: _contentPolicy,
      child: _PlaceFirstActions(child: child),
    );
  }

  /// Wraps [child], the page at [index] of the page view below a
  /// [ScrollFocus] in [ScrollFocusMode.pages], in its own traversal group,
  /// so Tab finishes one page before the next, and in a node that marks
  /// the page's index. Without the group, reading order would interleave
  /// pages whose rows share one band.
  static Widget page({Key? key, required int index, required Widget child}) {
    return _PageMarker(key: key, index: index, child: child);
  }

  /// Shared by every content group; it keeps no state of its own.
  static final _contentPolicy = _ScrollContentPolicy();

  @override
  State<ScrollFocus> createState() => _ScrollFocusState();
}

class _ScrollFocusState extends State<ScrollFocus> with WidgetsBindingObserver {
  /// The theme's motion, else the package default's: a
  /// [ScrollFocusMode.lines] key moves over `fast`, a page slides over
  /// `slow`, each on its level's curve; both jump when the app or the
  /// platform asks for less motion.
  StratumAnimation get _motion =>
      StratumTheme.maybeOf(context)?.animation ??
      StratumAnimation.packageDefault;

  /// The controller of the last build, which the Tab stop reads with no
  /// inherited lookup: traversal may ask outside a build.
  ScrollController? _builtController;

  /// What [_canScroll] read after the last frame, for [build] to read: a
  /// parent may lay the view out more than once in a frame, and a build in
  /// between would see the range of a layout that does not stay.
  var _settledCanScroll = true;

  /// False between [deactivate] and [activate].
  var _isActive = true;

  var _isSettlePending = false;

  /// Whether [_handleFocusMove] hears each focus move of the app.
  var _isWatchingFocus = false;

  /// Moves [ScrollFocus.child], State and all, between the two trees of
  /// [build].
  final GlobalKey _childKey = GlobalKey();

  // Created on first use and kept until dispose, as StratumInkWell keeps
  // its node.
  FocusNode? _node;
  FocusNode? _surfaceKeys;
  ScrollController? _internalController;

  /// Whether the ring paints inside the box edge, because the ring around
  /// the box would not lie wholly inside the window.
  var _ringInside = false;
  var _ringCheckPending = false;

  /// The page a running key slide goes to; null when no slide runs.
  int? _slideTarget;

  /// Counts page changes, so a slide that a later change interrupts leaves
  /// [_slideTarget] alone.
  var _pageChanges = 0;

  /// The node of each built page, by index.
  final _pageNodes = <int, FocusNode>{};

  bool get _pages => widget.mode == ScrollFocusMode.pages;

  FocusNode get _focusNode =>
      _node ??= _AreaFocusNode(_isTabStop)..addListener(_handleFocusChange);

  bool get _focusable => _resolveFocusable(widget.focusable);

  static bool _resolveFocusable(bool? focusable) =>
      focusable ??
      defaultScrollFocusable(isWeb: kIsWeb, platform: defaultTargetPlatform);

  bool _isTabStop() =>
      _isActive && _focusable && ((widget.focusable ?? false) || _canScroll());

  /// Whether the own node keeps the focus of an area that is no longer
  /// focusable, until another node of its focus scope is asked. Primary focus
  /// is too narrow a test: an inactive window or a dialog takes it for a
  /// while, and it comes back.
  bool get _keepsFocus {
    final node = _node;
    return !_focusable &&
        node != null &&
        node.enclosingScope?.focusedChild == node;
  }

  /// Whether the view below can move at all, the header's extent of a
  /// nested scroll view included; true until the view is laid out.
  bool _canScroll() {
    final controller = _builtController;
    if (controller == null) return true;
    final position = _ownPosition(controller);
    if (position == null || !position.hasContentDimensions) return true;
    var extent = position.maxScrollExtent - position.minScrollExtent;
    final outer = _nestedScrollView(controller)?.outerController;
    if (outer != null && outer.hasClients) {
      final header = outer.position;
      if (header.hasContentDimensions) {
        extent += header.maxScrollExtent - header.minScrollExtent;
      }
    }
    return extent > precisionErrorTolerance;
  }

  /// Rebuilds the semantics when the range became empty or stopped being
  /// empty; the node reads the range by itself. Call it only after layout.
  /// The semantics of an area that is not focusable do not follow the range.
  void _settleRange() {
    if (!_isActive || !_focusable) return;
    final canScroll = _canScroll();
    if (canScroll == _settledCanScroll) return;
    setState(() => _settledCanScroll = canScroll);
  }

  // Flutter reports metrics after the frame that changed them.
  bool _handleMetrics(ScrollMetricsNotification notification) {
    if (notification.depth == 0) _settleRange();
    return false;
  }

  /// Settles the range once this frame is done, for a build that changed
  /// which range counts, which no metrics report tells.
  ///
  /// Under a nested scroll view it goes on after each later frame: the
  /// header's position sits above this widget, so no report of it reaches
  /// here. It asks for no frame of its own.
  void _settleRangeAfterFrame() {
    if (_isSettlePending) return;
    _isSettlePending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _isSettlePending = false;
      if (!mounted || !_focusable) return;
      _settleRange();
      final controller = _builtController;
      if (controller != null && _nestedScrollView(controller) != null) {
        _settleRangeAfterFrame();
      }
    });
  }

  /// The node the [Focus] holds without [ScrollFocus.ownsFocus]: it takes
  /// no focus and only hears keys bubbling up from the tap surface.
  FocusNode get _surfaceKeysNode => _surfaceKeys ??= FocusNode(
    debugLabel: 'ScrollFocus surface keys',
    canRequestFocus: false,
    skipTraversal: true,
  );

  /// Whether the scroll view attaches to the [PrimaryScrollController], by
  /// the rule of `ScrollView` and `SingleChildScrollView`; a [PageView]
  /// never does.
  bool get _inheritsPrimary =>
      !_pages &&
      (widget.primary ??
          (widget.controller == null &&
              PrimaryScrollController.shouldInherit(context, widget.axis)));

  /// The controller handed to the scroll view.
  ScrollController? get _viewController {
    final controller = widget.controller;
    if (controller != null) return controller;
    if (!_focusable || _inheritsPrimary) return null;
    return _internalController ??= _pages
        ? PageController()
        : ScrollController();
  }

  /// The controller the keys scroll through.
  ScrollController? get _keyController {
    final view = _viewController;
    if (view != null) return view;
    return _inheritsPrimary ? PrimaryScrollController.maybeOf(context) : null;
  }

  bool get _ringVisible =>
      _focusNode.hasPrimaryFocus &&
      FocusVisibility.instance.showsRing(FocusType.focusedVisible);

  @override
  void initState() {
    super.initState();
    FocusVisibility.instance.addListener(_handleVisibilityChange);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didUpdateWidget(ScrollFocus oldWidget) {
    super.didUpdateWidget(oldWidget);
    assert(oldWidget.mode == widget.mode, 'ScrollFocus.mode cannot change');
    if (widget.customStyle != oldWidget.customStyle &&
        (_node?.hasPrimaryFocus ?? false)) {
      _placeRingAfterLayout();
    }
    _watchKeptFocus();
    // An area that was not focusable can only have kept focus on its own node.
    final owned =
        oldWidget.ownsFocus || !_resolveFocusable(oldWidget.focusable);
    final owns = widget.ownsFocus;
    if (!_focusable || owned == owns) return;
    // The Focus below still holds the old node here, so this reads the Tab
    // stop as it was before the flip.
    final handler = owned ? _node : _surfaceKeys;
    if (handler == null || !_viewportFocused(handler, owns: owned)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _handOver(owns));
  }

  @override
  void activate() {
    super.activate();
    _isActive = true;
  }

  @override
  void deactivate() {
    _isActive = false;
    super.deactivate();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    FocusVisibility.instance.removeListener(_handleVisibilityChange);
    if (_isWatchingFocus) {
      FocusManager.instance.removeListener(_handleFocusMove);
    }
    _node?.dispose();
    _surfaceKeys?.dispose();
    _internalController?.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // An app-wide restyle of the ring changes the inherited
    // StratumComponentDefaults this reads through focusBorderOutsideReach,
    // which can move the window check's reach while the box holds focus.
    if (_node?.hasPrimaryFocus ?? false) _placeRingAfterLayout();
  }

  @override
  void didChangeMetrics() {
    if (_node?.hasPrimaryFocus ?? false) _placeRingAfterLayout();
  }

  void _handleFocusChange() {
    if (_focusNode.hasPrimaryFocus) _placeRingAfterLayout();
    _watchKeptFocus();
    setState(() {});
  }

  /// Hears each focus move of the app while the own node keeps the focus of an
  /// area no longer focusable without primary focus, and only then: a move
  /// between other nodes, which ends that, tells this node nothing.
  void _watchKeptFocus() {
    final watches = _keepsFocus && !(_node?.hasPrimaryFocus ?? false);
    if (watches == _isWatchingFocus) return;
    _isWatchingFocus = watches;
    if (watches) {
      FocusManager.instance.addListener(_handleFocusMove);
    } else {
      FocusManager.instance.removeListener(_handleFocusMove);
    }
  }

  void _handleFocusMove() {
    _watchKeptFocus();
    if (!_isWatchingFocus) setState(() {});
  }

  void _handleVisibilityChange() {
    if (_node?.hasPrimaryFocus ?? false) setState(() {});
  }

  /// Sets [_ringInside] after the next frame's layout.
  void _placeRingAfterLayout() {
    if (_ringCheckPending) return;
    _ringCheckPending = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _ringCheckPending = false;
      if (!mounted) return;
      final inside = !_outerRingFits();
      if (inside != _ringInside) setState(() => _ringInside = inside);
    });
  }

  /// Levels 2 and 3 of this area's ring, laid together.
  StratumFocusBorderStyle? _ringStyle(BuildContext context) => focusStyleOver(
    StratumComponentDefaults.partsOf<ScrollFocusStyle>(
      context,
      ScrollFocus,
    )?.focus,
    widget.customStyle?.focus,
  );

  /// Whether the box grown by the ring's resolved gap and width, and a
  /// second ring's width when one is set, [focusBorderOutsideReach], lies
  /// wholly inside the window.
  bool _outerRingFits() {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return true;
    final ring =
        MatrixUtils.transformRect(
          box.getTransformTo(null),
          Offset.zero & box.size,
        ).inflate(
          focusBorderOutsideReach(context, customStyle: _ringStyle(context)),
        );
    final view = View.of(context);
    final window = view.physicalSize / view.devicePixelRatio;
    return ring.left >= 0 &&
        ring.top >= 0 &&
        ring.right <= window.width &&
        ring.bottom <= window.height;
  }

  /// Moves focus to the Tab stop of the box after [ScrollFocus.ownsFocus]
  /// flipped to [owns] while the old Tab stop held focus: the own node, or
  /// the nearest focusable node below, the tap surface's. The flip leaves
  /// focus on a surface that can no longer take it, or drops it from the
  /// own node, which leaves the tree. Focus that has meanwhile settled
  /// outside the box stays there.
  void _handOver(bool owns) {
    if (!mounted || !_focusable || widget.ownsFocus != owns) return;
    final handler = owns ? _focusNode : _surfaceKeysNode;
    final primary = FocusManager.instance.primaryFocus;
    if (primary != null && !handler.hasFocus) return;
    final target = owns ? handler : _nearestFocusable(handler);
    target?.requestFocus();
  }

  /// The focusable, traversable node nearest below [node], breadth first.
  static FocusNode? _nearestFocusable(FocusNode node) {
    var level = node.children.toList();
    while (level.isNotEmpty) {
      for (final child in level) {
        if (child.canRequestFocus && !child.skipTraversal) return child;
      }
      level = [for (final child in level) ...child.children];
    }
    return null;
  }

  /// Whether the viewport itself holds focus: [handler], or, when the box
  /// does not [owns] its Tab stop, the tap surface's node, which no
  /// focusable node separates from [handler].
  static bool _viewportFocused(FocusNode handler, {required bool owns}) {
    final primary = FocusManager.instance.primaryFocus;
    if (primary == null) return false;
    if (primary == handler) return true;
    if (owns) return false;
    for (final ancestor in primary.ancestors) {
      if (ancestor == handler) return true;
      if (ancestor.canRequestFocus && !ancestor.skipTraversal) return false;
    }
    return false;
  }

  KeyEventResult _handleKey(FocusNode handler, KeyEvent event) {
    // Not a null onKeyEvent: Focus would keep the node's earlier handler.
    if (!_focusable || event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final paging = _isPageKey(key);
    // A new press, whoever takes it, ends a hold whose release went unseen.
    if (paging && event is KeyDownEvent) _PageKeyHold.end();
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isShiftPressed ||
        keyboard.isControlPressed ||
        keyboard.isAltPressed ||
        keyboard.isMetaPressed ||
        primaryFocusInEditableText()) {
      return KeyEventResult.ignored;
    }
    final controller = _keyController;
    if (controller == null) return KeyEventResult.ignored;
    final position = _keyPosition(controller);
    if (position == null) return KeyEventResult.ignored;
    final leavesArea =
        paging ||
        key == LogicalKeyboardKey.home ||
        key == LogicalKeyboardKey.end;
    if (leavesArea && _isFocusInAnotherLayer()) return KeyEventResult.ignored;
    if (paging && event is KeyRepeatEvent) {
      return _handleHeldPageKey(handler, controller, position, key);
    }
    if (!_canScroll()) return KeyEventResult.ignored;
    final result = _scrollBy(handler, controller, position, key);
    if (paging && result == KeyEventResult.handled) {
      _PageKeyHold.take(key, this);
    }
    return result;
  }

  /// The position the keys move; null when there is none, or, in
  /// [ScrollFocusMode.pages], not exactly one.
  ScrollPosition? _keyPosition(ScrollController controller) {
    if (!_pages) return _ownPosition(controller);
    if (controller is! PageController || controller.positions.length != 1) {
      return null;
    }
    return controller.position;
  }

  /// Whether focus sits in a layer open over this area, or this area in one
  /// that focus is not in.
  bool _isFocusInAnotherLayer() {
    final focus = FocusManager.instance.primaryFocus?.context;
    return focus != null &&
        _isInTree(focus) &&
        ScrollKeyLayer.of(focus) != ScrollKeyLayer.of(context);
  }

  /// A repeat of a held page key stays with the area that took its press:
  /// this one scrolls while it has room, and no other area starts on it.
  KeyEventResult _handleHeldPageKey(
    FocusNode handler,
    ScrollController controller,
    ScrollPosition position,
    LogicalKeyboardKey key,
  ) {
    final hold = _PageKeyHold.current;
    // No area took the press, so the platform default goes on.
    if (hold == null || hold.key != key) return KeyEventResult.ignored;
    if (hold.owner == this) {
      _scrollBy(handler, controller, position, key);
      return KeyEventResult.handled;
    }
    return hold.owner._hasFocusBelow
        ? KeyEventResult.ignored
        : KeyEventResult.handled;
  }

  /// Whether a key from the primary focus still bubbles up to this area.
  bool get _hasFocusBelow =>
      _isActive &&
      ((widget.ownsFocus ? _node : _surfaceKeys)?.hasFocus ?? false);

  KeyEventResult _scrollBy(
    FocusNode handler,
    ScrollController controller,
    ScrollPosition position,
    LogicalKeyboardKey key,
  ) => _pages && controller is PageController
      ? _handlePageKey(handler, controller, key)
      : _handleLineKey(handler, controller, position, key);

  /// The keys of [ScrollFocusMode.lines]; a page key with no room in its
  /// direction is not handled.
  KeyEventResult _handleLineKey(
    FocusNode handler,
    ScrollController controller,
    ScrollPosition position,
    LogicalKeyboardKey key,
  ) {
    final nested = _nestedScrollView(controller);
    if (key == LogicalKeyboardKey.home) {
      // In a nested scroll view the header expands, and the coordinator
      // returns the body to its start.
      final start = nested?.outerController.position ?? position;
      start.jumpTo(start.minScrollExtent);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.end) {
      jumpToEnd(
        position,
        attached: () => mounted && controller.positions.contains(position),
      );
      return KeyEventResult.handled;
    }
    final vertical = position.axis == Axis.vertical;
    final page = _isPageKey(key);
    final AxisDirection? direction;
    if (key == LogicalKeyboardKey.pageUp) {
      direction = vertical ? AxisDirection.up : AxisDirection.left;
    } else if (key == LogicalKeyboardKey.pageDown) {
      direction = vertical ? AxisDirection.down : AxisDirection.right;
    } else if (!_viewportFocused(handler, owns: widget.ownsFocus)) {
      direction = null;
    } else {
      direction = arrowAlong(key, position.axis);
    }
    if (direction == null) return KeyEventResult.ignored;
    // The amounts of Flutter's ScrollAction: a line is 50 px and a page is
    // 0.8 of the viewport.
    final amount = page ? 0.8 * position.viewportDimension : 50.0;
    final delta = direction == position.axisDirection ? amount : -amount;
    final outer = nested?.outerController.position;
    if (page &&
        !(outer == null
            ? _hasRoom(position, delta)
            : _hasNestedRoom(outer, position, delta))) {
      return KeyEventResult.ignored;
    }
    // A zero duration makes moveTo jump.
    final line = context.reducesMotion
        ? AnimationStyle.noAnimation
        : _motion.fast;
    if (outer != null) {
      _moveNested(outer, position, delta, line);
    } else {
      position.moveTo(
        position.pixels + delta,
        duration: line.duration,
        curve: line.curve,
      );
    }
    return KeyEventResult.handled;
  }

  /// The [NestedScrollView] whose body this widget's view scrolls with: the
  /// one above, when [controller] is its inner controller; else null.
  NestedScrollViewState? _nestedScrollView(ScrollController controller) {
    final nested = context.findAncestorStateOfType<NestedScrollViewState>();
    if (nested == null || nested.innerController != controller) return null;
    return nested;
  }

  /// The position of the scroll view below this widget, among the several
  /// that a shared controller, such as a nested scroll view's inner one, may
  /// hold.
  ScrollPosition? _ownPosition(ScrollController controller) {
    for (final position in controller.positions) {
      // A shared controller still holds the position of a view this frame
      // took out of the tree, which may look up no ancestor.
      final scrollable = position.context.storageContext;
      if (!_isInTree(scrollable)) continue;
      if (scrollable.findAncestorStateOfType<_ScrollFocusState>() == this) {
        return position;
      }
    }
    return null;
  }

  /// Moves a nested scroll view by [delta] along one range: [outer]'s
  /// extent, over which the header collapses, then [inner]'s, the body's.
  ///
  /// Moving [inner] by its own offset would collapse the header at once,
  /// because the coordinator maps every inner offset to a collapsed header.
  /// A target within the header's extent moves [outer], and the coordinator
  /// returns the body to its start; a target past it moves [inner], and the
  /// coordinator holds the header collapsed. The move takes [line]'s
  /// duration on its curve; a zero or absent duration jumps.
  static void _moveNested(
    ScrollPosition outer,
    ScrollPosition inner,
    double delta,
    AnimationStyle line,
  ) {
    final header = outer.maxScrollExtent - outer.minScrollExtent;
    final target = clampDouble(
      _nestedOffset(outer, inner) + delta,
      0,
      _nestedEnd(outer, inner),
    );
    if (target <= header) {
      outer.moveTo(
        outer.minScrollExtent + target,
        duration: line.duration,
        curve: line.curve,
      );
    } else {
      inner.moveTo(
        inner.minScrollExtent + target - header,
        duration: line.duration,
        curve: line.curve,
      );
    }
  }

  /// Where the one range of [_moveNested] stands.
  static double _nestedOffset(ScrollPosition outer, ScrollPosition inner) {
    final scrolled = inner.pixels - inner.minScrollExtent;
    return outer.pixels - outer.minScrollExtent + (scrolled > 0 ? scrolled : 0);
  }

  /// The length of the one range of [_moveNested].
  static double _nestedEnd(ScrollPosition outer, ScrollPosition inner) =>
      outer.maxScrollExtent -
      outer.minScrollExtent +
      inner.maxScrollExtent -
      inner.minScrollExtent;

  static bool _hasNestedRoom(
    ScrollPosition outer,
    ScrollPosition inner,
    double delta,
  ) {
    final offset = _nestedOffset(outer, inner);
    final room = delta > 0 ? _nestedEnd(outer, inner) - offset : offset;
    return room > precisionErrorTolerance;
  }

  /// The keys of [ScrollFocusMode.pages]: each goes to one page, counted
  /// from a running slide's target.
  KeyEventResult _handlePageKey(
    FocusNode handler,
    PageController controller,
    LogicalKeyboardKey key,
  ) {
    final count = widget.pageCount;
    final current = _slideTarget ?? (controller.page ?? 0).round();
    final viewportFocused = _viewportFocused(handler, owns: widget.ownsFocus);
    final int target;
    var jump = false;
    if (key == LogicalKeyboardKey.home) {
      target = 0;
      jump = true;
    } else if (key == LogicalKeyboardKey.end) {
      // Handled, so End never goes on to the area around this view.
      if (count == null) return KeyEventResult.handled;
      target = count - 1;
      jump = true;
    } else if (key == LogicalKeyboardKey.pageDown) {
      target = current + 1;
    } else if (key == LogicalKeyboardKey.pageUp) {
      target = current - 1;
    } else {
      if (!viewportFocused) return KeyEventResult.ignored;
      final position = controller.position;
      final direction = arrowAlong(key, position.axis);
      if (direction == null) return KeyEventResult.ignored;
      // The page on that side of the screen.
      target = direction == position.axisDirection ? current + 1 : current - 1;
    }
    final position = controller.position;
    // At rest on an end, which a view may reach between two page numbers, no
    // key but Home and End has anywhere to go.
    final isRestingAtEnd =
        !jump &&
        _slideTarget == null &&
        !_hasPageRoom(controller, forward: target > current);
    if (target < 0 || isRestingAtEnd || !_hasPage(controller, target)) {
      // A view still moving to its first or last page keeps the page key.
      final isMoving =
          _slideTarget != null || position.isScrollingNotifier.value;
      return _isPageKey(key) && isMoving
          ? KeyEventResult.handled
          : KeyEventResult.ignored;
    }
    _goToPage(controller, target, jump: jump, focusPage: !viewportFocused);
    return KeyEventResult.handled;
  }

  /// Whether the view can still move toward its end, or with [forward]
  /// false toward its start. With an unknown page count the end has no
  /// offset, so a page tells: the next one where pages rest centered, else
  /// the one past the trailing edge.
  bool _hasPageRoom(PageController controller, {required bool forward}) {
    final position = controller.position;
    if (!forward || position.maxScrollExtent.isFinite) {
      return _hasRoom(position, forward ? 1 : -1);
    }
    final view = position.context.storageContext
        .findAncestorWidgetOfExactType<PageView>();
    if (view?.padEnds ?? true) {
      return _hasPage(controller, (controller.page ?? 0).round() + 1);
    }
    final viewport = position.viewportDimension;
    final edge = position.pixels + viewport;
    final extent = viewport * controller.viewportFraction;
    return _hasPage(
      controller,
      (edge / extent + precisionErrorTolerance).floor(),
    );
  }

  /// Whether the view has a page at [index], 0 or above. With an unknown
  /// page count the view's own delegate answers, as of this press: at rest
  /// the last page leaves no trace in the scroll metrics.
  bool _hasPage(PageController controller, int index) {
    final count = widget.pageCount;
    if (count != null) return index < count;
    // Asked with the element that builds the pages, so the app's builder
    // reads from it what it reads during layout.
    final pages = _pageElementIn(controller.position.context.storageContext);
    if (pages == null) return true;
    final delegate = (pages.widget as SliverMultiBoxAdaptorWidget).delegate;
    return delegate.build(pages, index) != null;
  }

  /// The element that builds the pages of the view at [context]: the first
  /// lazy sliver below it, above any inside a page.
  static Element? _pageElementIn(BuildContext context) {
    Element? found;
    void visit(Element element) {
      if (found != null) return;
      if (element is SliverMultiBoxAdaptorElement) {
        found = element;
      } else {
        element.visitChildren(visit);
      }
    }

    context.visitChildElements(visit);
    return found;
  }

  /// Slides to [page] over the theme's `slow` level, or jumps there for
  /// [jump], when the app or the platform asks for less motion, or when
  /// the `slow` level has no duration. With [focusPage], focus then moves
  /// into the page, by [_focusPage].
  void _goToPage(
    PageController controller,
    int page, {
    required bool jump,
    bool focusPage = false,
  }) {
    final change = ++_pageChanges;
    void settle() {
      if (!mounted || change != _pageChanges) return;
      _slideTarget = null;
      // A drag that interrupted the slide leaves focus where it is.
      final shown = controller.positions.length == 1
          ? controller.page?.round()
          : null;
      if (focusPage && shown == page) _focusPage(page);
    }

    if (jump ||
        context.reducesMotion ||
        _durationOf(_motion.slow) == Duration.zero) {
      _slideTarget = null;
      controller.jumpToPage(page);
      if (focusPage) {
        WidgetsBinding.instance.addPostFrameCallback((_) => settle());
      }
      return;
    }
    _slideTarget = page;
    unawaited(
      controller
          .animateToPage(
            page,
            duration: _durationOf(_motion.slow),
            curve: _curveOf(_motion.slow),
          )
          .whenComplete(settle),
    );
  }

  /// Focuses the first node of [page] in Tab order, else the view's own
  /// node.
  void _focusPage(int page) {
    final node = _pageNodes[page];
    final first = node == null ? null : firstTabStopIn(node);
    (first ?? _focusNode).requestFocus();
  }

  /// Shows [page] whole after focus moved into it, unless the view already
  /// shows it or slides to it.
  void _showPage(int page) {
    final controller = _keyController;
    if (controller is! PageController || controller.positions.length != 1) {
      return;
    }
    if (_slideTarget == page) return;
    if (_slideTarget == null && controller.page == page.toDouble()) return;
    _goToPage(controller, page, jump: false);
  }

  void _registerPage(int index, FocusNode node) => _pageNodes[index] = node;

  void _unregisterPage(int index, FocusNode node) {
    if (_pageNodes[index] == node) _pageNodes.remove(index);
  }

  @override
  Widget build(BuildContext context) {
    Widget result = _ScrollFocusScope(
      controller: _viewController,
      pages: _pages ? this : null,
      child: KeyedSubtree(key: _childKey, child: widget.child),
    );
    final keepsFocus = _keepsFocus;
    if (!_focusable && !keepsFocus) {
      // Built with no label too, where it adds no node, so a label set or
      // cleared later keeps the child's State.
      final label = widget.ownsFocus ? widget.semanticsLabel : null;
      return Semantics(container: label != null, label: label, child: result);
    }
    _builtController = _keyController;
    _settleRangeAfterFrame();
    // One structure for both modes, so a flip of ownsFocus never remounts
    // the child. Without ownership the Focus holds the surface keys node,
    // unless the own node still keeps focus.
    final owns = widget.ownsFocus || keepsFocus;
    result = Focus(
      focusNode: owns ? _focusNode : _surfaceKeysNode,
      canRequestFocus: owns,
      skipTraversal: !owns,
      // The Semantics below reports focus for the own node only; Focus's
      // own semantics would also mark the internal node as not focusable
      // and so change the surface's semantics tree.
      includeSemantics: false,
      onKeyEvent: _handleKey,
      child: NotificationListener<ScrollMetricsNotification>(
        onNotification: _handleMetrics,
        child: result,
      ),
    );
    // StratumFocusBorder reads the theme; without one the viewport has no
    // ring.
    if (StratumThemeApplication.maybeOf(context) != null) {
      result = StratumFocusBorder(
        state: owns && _ringVisible
            ? FullWidgetState.focused
            : FullWidgetState.normal,
        insideEdge: _ringInside,
        borderRadius: widget.borderRadius,
        customStyle: _ringStyle(context),
        child: result,
      );
    }
    // What Focus's semantics report for the own node; without ownership
    // nothing, so the surface's node speaks alone.
    final isStop =
        _focusable && ((widget.focusable ?? false) || _settledCanScroll);
    final focusable =
        owns &&
        _focusNode.canRequestFocus &&
        (isStop || _focusNode.hasPrimaryFocus);
    return Semantics(
      container: owns,
      label: owns ? widget.semanticsLabel : null,
      focusable: owns ? focusable : null,
      focused: focusable ? _focusNode.hasPrimaryFocus : null,
      onFocus: focusable && defaultTargetPlatform != TargetPlatform.iOS
          ? _focusNode.requestFocus
          : null,
      child: result,
    );
  }
}

/// The area's own node: out of Tab order while the area is no Tab stop, yet
/// always able to take focus, so focus handed to it stays.
class _AreaFocusNode extends FocusNode {
  new(this._isTabStop) : super(debugLabel: 'ScrollFocus');

  final ValueGetter<bool> _isTabStop;

  @override
  bool get skipTraversal => super.skipTraversal || !_isTabStop();
}

/// Whether [context] is still in the tree, so it may look up its ancestors:
/// a deactivated element reads `mounted` true, but its render object is
/// detached.
bool _isInTree(BuildContext context) =>
    context is Element && (context.renderObject?.attached ?? false);

/// The own node of the nearest [ScrollFocus] above [context], a Tab stop or
/// not; null when [context] has left the tree, or that one is not focusable
/// or does not own its focus.
FocusNode? scrollFocusNodeOf(BuildContext context) {
  if (!_isInTree(context)) return null;
  final state = context.findAncestorStateOfType<_ScrollFocusState>();
  if (state == null || !state._focusable || !state.widget.ownsFocus) {
    return null;
  }
  return state._focusNode;
}

/// The policy of [ScrollFocus.contentGroup]: reading order among the
/// items, while the arrows and their history stay with the policy of the
/// nearest group around the scroller.
///
/// Flutter keeps directional history per policy and clears it only in the
/// policy that handles a Tab. A content group with its own history would
/// replay stale entries across the scroller edge: an arrow press could
/// refocus the node it leaves, or jump back over the box.
///
/// A Tab, Shift+Tab, or arrow from a node inside the group reveals the
/// newly focused node in each viewport around it by that viewport's own
/// edge ([revealInViewports]). Flutter's default reveal applies one
/// alignment policy to every viewport, so a page that a scrolled row
/// extends past would not scroll back to it. An arrow that an enclosing
/// policy with its own `requestFocusCallback` handles keeps that reveal.
///
/// A traversal from a node the view keeps alive off screen, whose rect
/// reads NaN, first brings that node back into view ([_placeFirst]), so it
/// starts from the node's own place: the policy does so
/// for a move it runs itself, and [_PlaceFirstActions] for a Tab,
/// Shift+Tab, or arrow from a node whose nearest group lies inside, such as
/// a [FocusGroup] in an item.
class _ScrollContentPolicy extends ReadingOrderTraversalPolicy {
  new() : super(requestFocusCallback: requestFocusInViewports);

  @override
  bool inDirection(FocusNode currentNode, TraversalDirection direction) {
    if (currentNode.context != null && !currentNode.rect.isFinite) {
      return _placeFirst(
        currentNode,
        () => inDirection(currentNode, direction),
        forward: movesForward(direction),
      );
    }
    final enclosing = _enclosing(currentNode);
    if (enclosing == null) return super.inDirection(currentNode, direction);
    final moved = enclosing.inDirection(currentNode, direction);
    // Another callback may animate or center its reveal; a jump now would
    // cancel it.
    if (enclosing.requestFocusCallback !=
        FocusTraversalPolicy.defaultTraversalRequestFocusCallback) {
      return moved;
    }
    // Flutter's default revealed the new node by one alignment policy; the
    // scope already names it, before focus moves in a microtask.
    final target = _focusedLeaf(currentNode.nearestScope);
    if (moved && target != null && target != currentNode) {
      revealInViewports(target);
    }
    return moved;
  }

  /// The node [scope] names as focused, through each nested scope it
  /// names to that scope's own focused node.
  static FocusNode? _focusedLeaf(FocusScopeNode? scope) {
    var node = scope?.focusedChild;
    while (node is FocusScopeNode) {
      final child = node.focusedChild;
      if (child == null) break;
      node = child;
    }
    return node;
  }

  @override
  bool next(FocusNode currentNode) {
    _clearEnclosingHistory(currentNode);
    return _placeFirst(
      currentNode,
      () => super.next(currentNode),
      forward: true,
    );
  }

  @override
  bool previous(FocusNode currentNode) {
    _clearEnclosingHistory(currentNode);
    return _placeFirst(
      currentNode,
      () => super.previous(currentNode),
      forward: false,
    );
  }

  /// Runs [move] from [origin]'s own place: an origin
  /// kept alive off screen reads a NaN rect, so it is brought back first,
  /// by the nearest [ScrollContentBringBack], else by one jump; an origin
  /// the view still cannot place, as when the app holds the scroll, moves
  /// to the first node that shows, the last when not [forward], and with
  /// none shown leaves the scroll content that way ([_leaveContent]). An
  /// origin under no scroll view moves at once.
  bool _placeFirst(
    FocusNode origin,
    bool Function() move, {
    required bool forward,
  }) {
    final context = origin.context;
    if (context == null ||
        origin.rect.isFinite ||
        Scrollable.maybeOf(context) == null) {
      return move();
    }
    final bringBack = ScrollContentBringBack.maybeOf(context) ?? _jumpBack;
    bringBack(origin, () {
      if (!origin.hasPrimaryFocus) return;
      if (origin.rect.isFinite) {
        move();
        return;
      }
      _focusShown(origin, forward: forward);
    });
    return true;
  }

  /// Reveals [node] by its viewport's offsets and runs [then] after the
  /// frame that lays it out.
  static void _jumpBack(FocusNode node, VoidCallback then) {
    revealInViewports(node);
    WidgetsBinding.instance
      ..addPostFrameCallback((_) => then())
      ..scheduleFrame();
  }

  /// Focuses the first node in reading order, or the last when not
  /// [forward], other than [origin], that shows inside the box of
  /// [origin]'s own [Scrollable]; with none, leaves the scroll content
  /// ([_leaveContent]), so the key that asked never keeps focus where the
  /// EndUser cannot see it (WCAG 2.1.2).
  void _focusShown(FocusNode origin, {required bool forward}) {
    final context = origin.context;
    final scrollable = context == null ? null : Scrollable.maybeOf(context);
    final box = scrollable?.context.findRenderObject();
    final scope = origin.nearestScope;
    if (scrollable == null || box is! RenderBox || scope == null) return;
    final view = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    final shown = [
      for (final node in scope.traversalDescendants)
        if (node != origin && _showsIn(node, scrollable, view)) node,
    ];
    if (shown.isEmpty) {
      _leaveContent(origin, forward: forward);
      return;
    }
    final sorted = sortDescendants(shown, origin);
    requestFocusInViewports(forward ? sorted.first : sorted.last);
  }

  /// Moves focus from [origin] out of the content group around it, where
  /// no node shows to move to: to the stop after the group, or when not
  /// [forward] to the stop before it, the box's own Tab stop when the view
  /// is one.
  ///
  /// The group's other nodes skip traversal for the one move, so Flutter's
  /// own order of the scope, every enclosing policy included, holds the
  /// group as [origin] alone, where the group sorts; [origin]'s NaN rect
  /// then decides nothing.
  void _leaveContent(FocusNode origin, {required bool forward}) {
    final binding = origin.context
        ?.findAncestorStateOfType<_PlaceFirstActionsState>();
    final group = binding == null
        ? null
        : Focus.maybeOf(
            binding.context,
            scopeOk: true,
            createDependency: false,
          );
    if (group == null) return;
    final traversable = group.descendantsAreTraversable;
    group.descendantsAreTraversable = false;
    try {
      if (forward) {
        super.next(origin);
      } else {
        super.previous(origin);
      }
    } finally {
      group.descendantsAreTraversable = traversable;
    }
  }

  /// Whether [node] has a finite rect, lies under [scrollable], and
  /// overlaps [view], that scrollable's box on screen.
  static bool _showsIn(FocusNode node, ScrollableState scrollable, Rect view) {
    final context = node.context;
    if (context == null || !node.rect.isFinite) return false;
    return Scrollable.maybeOf(context) == scrollable &&
        node.rect.overlaps(view);
  }

  /// Flutter calls this on the policy of the group a node moved into; the
  /// arrow history that names the node lives in the enclosing policy.
  @override
  void changedScope({FocusNode? node, FocusScopeNode? oldScope}) {
    super.changedScope(node: node, oldScope: oldScope);
    if (node == null) return;
    _enclosing(node)?.changedScope(node: node, oldScope: oldScope);
  }

  /// Clears the arrow history that a Tab from [node] clears without the
  /// content group.
  static void _clearEnclosingHistory(FocusNode node) {
    final scope = node.nearestScope;
    if (scope != null) _enclosing(node)?.invalidateScopeData(scope);
  }

  /// The policy of the nearest group above [node] that is no scroller's
  /// content group.
  static FocusTraversalPolicy? _enclosing(FocusNode node) {
    for (final ancestor in node.ancestors) {
      final policy = FocusTraversalGroup.maybeOfNode(ancestor);
      if (policy is! _ScrollContentPolicy) return policy;
    }
    return null;
  }
}

/// Runs [move] from [origin]'s own place as a scroller's content group
/// does ([_ScrollContentPolicy._placeFirst]), for a stratum policy of a
/// group that may sit inside an item, such as a [FocusGroup]'s.
bool placeOriginFirst(
  FocusNode origin,
  bool Function() move, {
  required bool forward,
}) => ScrollFocus._contentPolicy._placeFirst(origin, move, forward: forward);

/// Whether [direction] moves forward in reading order, which picks the node
/// that shows an origin still unplaced moves to ([placeOriginFirst]).
bool movesForward(TraversalDirection direction) =>
    direction == TraversalDirection.down ||
    direction == TraversalDirection.right;

/// Binds Tab, Shift+Tab, and Flutter's arrows inside a content group, so a
/// move from a node kept alive off screen waits for
/// [_ScrollContentPolicy._placeFirst] even when a group inside owns the
/// node's policy. An app's own action for these
/// intents inside is found first and keeps control.
class _PlaceFirstActions extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_PlaceFirstActions> createState() => _PlaceFirstActionsState();
}

class _PlaceFirstActionsState extends State<_PlaceFirstActions> {
  late final _actions = <Type, Action<Intent>>{
    NextFocusIntent: _PlaceFirstTraversal<NextFocusIntent>(this, (_) => true),
    PreviousFocusIntent: _PlaceFirstTraversal<PreviousFocusIntent>(
      this,
      (_) => false,
    ),
    DirectionalFocusIntent: _PlaceFirstTraversal<DirectionalFocusIntent>(
      this,
      (intent) => movesForward(intent.direction),
    ),
  };

  @override
  Widget build(BuildContext context) {
    return Actions(actions: _actions, child: widget.child);
  }
}

/// Runs a traversal [T] through the action above [_PlaceFirstActions], as
/// with no binding; from a primary focus whose rect reads NaN, only once
/// [_ScrollContentPolicy._placeFirst] has placed it, and the key reads
/// handled meanwhile.
class _PlaceFirstTraversal<T extends Intent> extends ContextAction<T> {
  new(this._binding, this._forward);

  /// The binding's State, whose context lies above the binding.
  final State<_PlaceFirstActions> _binding;

  /// Whether [T] moves forward in reading order.
  final bool Function(T intent) _forward;

  /// The key result of the last [invoke], which [toKeyEventResult] reports.
  KeyEventResult _keyResult = KeyEventResult.ignored;

  @override
  Object? invoke(T intent, [BuildContext? context]) {
    final origin = FocusManager.instance.primaryFocus;
    if (origin == null || origin.context == null || origin.rect.isFinite) {
      return _runAbove(intent, context);
    }
    final moved = ScrollFocus._contentPolicy._placeFirst(origin, () {
      _runAbove(intent, context);
      return true;
    }, forward: _forward(intent));
    _keyResult = KeyEventResult.handled;
    return moved;
  }

  /// Runs [intent] through the action above the binding, found from the
  /// binding's own context, and keeps that action's key result.
  Object? _runAbove(T intent, BuildContext? context) {
    _keyResult = KeyEventResult.ignored;
    if (!_binding.mounted) return null;
    final binding = _binding.context;
    final above = Actions.maybeFind<Intent>(binding, intent: intent);
    if (above == null) return null;
    final (enabled, result) = Actions.of(binding).invokeActionIfEnabled(
      above,
      intent,
      context != null && context.mounted ? context : binding,
    );
    if (enabled) _keyResult = above.toKeyEventResult(intent, result);
    return result;
  }

  @override
  KeyEventResult toKeyEventResult(T intent, Object? invokeResult) => _keyResult;
}

/// How a scroll view brings a focused node it keeps alive off screen back
/// into view before a traversal moves from it ([_ScrollContentPolicy]).
/// Internal: `layout.dart` does not export this file.
class ScrollContentBringBack extends InheritedWidget {
  const new({super.key, required this.bringBack, required super.child});

  /// Brings `node` back, then runs `then`; `then` may run where `node`
  /// still stands when the view cannot reach it.
  final void Function(FocusNode node, VoidCallback then) bringBack;

  /// The hook of the nearest scroll view above [context]; null for none.
  static void Function(FocusNode node, VoidCallback then)? maybeOf(
    BuildContext context,
  ) => context
      .getInheritedWidgetOfExactType<ScrollContentBringBack>()
      ?.bringBack;

  @override
  bool updateShouldNotify(ScrollContentBringBack oldWidget) => false;
}

/// Hands [ScrollFocus]'s controller to the scroll view below it, and, in
/// [ScrollFocusMode.pages], its state to the page markers.
class _ScrollFocusScope extends InheritedWidget {
  const new({
    required this.controller,
    required this.pages,
    required super.child,
  });

  final ScrollController? controller;
  final _ScrollFocusState? pages;

  @override
  bool updateShouldNotify(_ScrollFocusScope oldWidget) =>
      controller != oldWidget.controller || pages != oldWidget.pages;
}

/// The page at [index] of a page view: its own traversal group on the
/// content group's policy, and a node that marks it for the [ScrollFocus]
/// above.
class _PageMarker extends StatefulWidget {
  const new({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_PageMarker> createState() => _PageMarkerState();
}

class _PageMarkerState extends State<_PageMarker> {
  final _node = FocusNode(
    debugLabel: 'ScrollFocus page',
    canRequestFocus: false,
    skipTraversal: true,
  );
  _ScrollFocusState? _pages;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final pages = context
        .dependOnInheritedWidgetOfExactType<_ScrollFocusScope>()
        ?.pages;
    if (pages == _pages) return;
    _pages?._unregisterPage(widget.index, _node);
    _pages = pages?.._registerPage(widget.index, _node);
  }

  @override
  void didUpdateWidget(_PageMarker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index == widget.index) return;
    _pages
      ?.._unregisterPage(oldWidget.index, _node)
      .._registerPage(widget.index, _node);
  }

  @override
  void dispose() {
    _pages?._unregisterPage(widget.index, _node);
    _node.dispose();
    super.dispose();
  }

  void _handleFocusChange(bool focused) {
    if (focused) _pages?._showPage(widget.index);
  }

  @override
  Widget build(BuildContext context) {
    return FocusTraversalGroup(
      policy: ScrollFocus._contentPolicy,
      child: Focus(
        focusNode: _node,
        includeSemantics: false,
        onFocusChange: _handleFocusChange,
        child: widget.child,
      ),
    );
  }
}

/// Builds the scroll view of a layout scroll view: [controller] comes from
/// [ScrollFocus.controllerOf], and [padding] is `style.padding` when the
/// padding scrolls, else null.
typedef ScrollViewBuilder = Widget Function(
  BuildContext context,
  ScrollController? controller,
  EdgeInsetsGeometry? padding,
);

/// The box, keyboard focus, and frame of a layout scroll view.
///
/// Builds [ScrollFocus] around the [ContainerLayout] of [style], when set,
/// then [ScrollFocus.contentGroup], focusable or not, then [ScrollFrame],
/// then the view that [builder] makes. Not exported: the six layout scroll
/// views build through it, [ListViewLayout], [GridViewLayout],
/// [CustomScrollViewLayout], [PageViewLayout], [ReorderableListViewLayout],
/// and [NestedScrollViewLayout].
class ScrollViewBox extends StatelessWidget {
  const new({
    super.key,
    required this.focusable,
    required this.axis,
    this.mode = ScrollFocusMode.lines,
    this.controller,
    this.primary,
    this.pageCount,
    this.semanticsLabel,
    this.showScrollbar,
    this.scrollFocusStyle,
    this.scrollsPadding = true,
    this.padsMediaPadding = false,
    required this.builder,
    this.style,
  });

  final WidgetStyle? style;

  /// Whether the view takes focus and scrolls by keyboard; see
  /// [ScrollFocus.focusable].
  final bool? focusable;
  final Axis axis;

  /// How the keys move the view; see [ScrollFocus].
  final ScrollFocusMode mode;
  final ScrollController? controller;
  final bool? primary;

  /// The number of pages in [ScrollFocusMode.pages]; null when unknown.
  final int? pageCount;
  final String? semanticsLabel;

  /// Null keeps the scroll behavior's choice: a scrollbar on desktop.
  final bool? showScrollbar;

  /// The view's ring style, level 3, beside [style], which draws the box;
  /// handed to [ScrollFocus] as its `customStyle`.
  final ScrollFocusStyle? scrollFocusStyle;

  /// Whether `style.padding` scrolls with the content, handed to [builder];
  /// false keeps it on the box, where it insets the viewport.
  final bool scrollsPadding;

  /// Whether the padding handed to [builder] adds the media padding on both
  /// ends of [axis], of which the view's children read none, as a
  /// [BoxScrollView] with no padding of its own does.
  final bool padsMediaPadding;
  final ScrollViewBuilder builder;

  @override
  Widget build(BuildContext context) {
    // Resolved before the split: an override's padding or radius replaces
    // the whole field, so it must reach the view, the box, and the ring.
    final style = this.style?.resolvedIn(context);
    final padding = scrollsPadding ? style?.padding : null;
    Widget view = ScrollFrame(
      showScrollbar: showScrollbar,
      child: Builder(
        builder: (context) => padsMediaPadding
            ? _withMediaPadding(context, padding)
            : builder(context, ScrollFocus.controllerOf(context), padding),
      ),
    );
    view = ScrollFocus.contentGroup(view);
    if (style != null) {
      view = ContainerLayout(
        style: ScrollFrame.boxStyle(style, scrollsPadding: scrollsPadding),
        child: view,
      );
    }
    return ScrollFocus(
      focusable: focusable,
      axis: axis,
      mode: mode,
      controller: controller,
      primary: primary,
      pageCount: pageCount,
      semanticsLabel: semanticsLabel,
      borderRadius: style?.borderRadius,
      customStyle: scrollFocusStyle,
      child: view,
    );
  }

  /// [builder]'s view, its [padding] plus the media padding on both ends of
  /// [axis], under media data that no longer holds that padding.
  Widget _withMediaPadding(BuildContext context, EdgeInsetsGeometry? padding) {
    final media = scrollAxisMediaPadding(context, axis);
    return ScrollAxisMediaConsumed(
      axis: axis,
      child: builder(
        context,
        ScrollFocus.controllerOf(context),
        (padding ?? EdgeInsets.zero).add(media),
      ),
    );
  }
}
