/// @docImport 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
library;

import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_focus_gate.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_focus.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// One page a [ModalPages.push] shows over the page before it, inside the
/// same [ModalLayout] surface.
///
/// A page past the first shows a header with a Back button and [title] in
/// its top slot, then [top] below it, [tab], and [body], with no space
/// between them.
class ModalPage {
  const new({
    required this.title,
    this.top,
    this.tab,
    required this.body,
    this.scrollBody = true,
  });

  /// The header text and the screen reader's name for the page.
  final String title;

  /// The slot below the header; null shows none.
  final Widget? top;

  /// The slot below [top]; null shows none.
  final Widget? tab;

  /// The slot below [tab].
  final Widget body;

  /// Whether a scroll view wraps [body], as for `ModalLayout.scrollBody`.
  final bool scrollBody;
}

/// The page stack of the nearest [ModalLayout] above a context.
///
/// A [ModalLayout] holds its first page and every page pushed over it, in
/// the same surface, route, and scrim. A page leaves by [pop], the header's
/// Back button, or Esc, and the page below shows as it was left.
final class ModalPages {
  const new _(this._controller, this._leaveShown);

  final ModalPagesController _controller;

  /// Leaves the shown page as the header's Back button does.
  final VoidCallback _leaveShown;

  /// The stack of the nearest modal layout above [context].
  ///
  /// It takes no dependency on the layout, so it works in `initState`, as
  /// `Navigator.of` does. A debug build asserts when no modal layout sits
  /// above [context].
  static ModalPages of(BuildContext context) {
    final pages = maybeOf(context);
    assert(
      pages != null,
      'ModalPages.of() found no ModalLayout above this context.',
    );
    return pages!;
  }

  /// The stack of the nearest modal layout above [context], else null.
  ///
  /// A modal layout's show call ends the search at its route, so what it shows
  /// is no page of a layout around it. Any other route pushed on a navigator
  /// inside a layout, such as a plain dialog, still finds that layout.
  static ModalPages? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<ModalPagesScope>()?.pages;

  /// Shows [page] over the shown page and returns the value it leaves with,
  /// or null when it leaves by Back, Esc, or the whole modal closing.
  ///
  /// A page past the first draws its header through the page header scope
  /// that `StratumApplication` provides.
  Future<T?> push<T>(ModalPage page) => _controller.push<T>(page);

  /// Leaves the shown page with [result]; does nothing on the first page.
  void pop<T>([T? result]) => _controller.pop<T>(result);

  /// Whether a page past the first shows, so [pop] has a page to leave.
  bool get canPop => _controller.canPop;

  /// Leaves [page] as the header's Back button does, so a route's pop guard
  /// can refuse; does nothing unless [page] is the shown page.
  ///
  /// Internal: a page that leaves by its own content calls it.
  @internal
  void leave(ModalPage page) {
    if (_controller.entries.lastOrNull?.page != page) return;
    _leaveShown();
  }
}

/// One pushed page with the future its push returns and the focus the
/// pusher held.
///
/// Internal: `layout.dart` hides it.
@internal
class ModalPageEntry {
  new(this.page, this.pusherFocus);

  final ModalPage page;

  /// The node that held focus when the page was pushed; a pop gives it back.
  final FocusNode? pusherFocus;

  final Completer<Object?> result = Completer<Object?>();
}

/// Something in a page of a modal layout that asks before the page closes.
@internal
abstract interface class ModalPageGuard {
  /// Whether the page holds unsaved changes now.
  bool get holdsPage;

  /// The depth in the tree; of the guards on one page, the deepest asks.
  int get depth;

  /// Asks the EndUser, and runs [goOn] once when the answer is to leave;
  /// [closing] then names every guard that [goOn] closes, before it runs.
  void askToLeave(
    VoidCallback goOn, {
    required Iterable<ModalPageGuard> Function() closing,
  });
}

/// Implemented by the routes that show a modal layout.
@internal
abstract interface class PagedModalRoute {
  ModalPagesController get pages;

  /// Closes the route whatever page shows, unless something in it refuses.
  Future<void> closeWhole();
}

/// Marks one page of the stack for the widgets in it.
@internal
class ModalPageEntryScope extends InheritedWidget {
  const new({
    super.key,
    required this.pages,
    required this.entry,
    required super.child,
  });

  /// The stack that holds the page.
  final ModalPagesController pages;

  /// The page; null is the first page.
  final ModalPageEntry? entry;

  @override
  bool updateShouldNotify(ModalPageEntryScope oldWidget) =>
      pages != oldWidget.pages || entry != oldWidget.entry;
}

/// The pushed pages of one [ModalLayout], oldest first.
///
/// Internal: `layout.dart` hides it.
@internal
class ModalPagesController extends ChangeNotifier {
  new({this.focus});

  /// The gate of the route that shows the layout; null for one drawn inline.
  final ModalFocusGate? focus;

  final List<ModalPageEntry> _entries = [];

  /// The pushed pages, oldest first; the last shows.
  List<ModalPageEntry> get entries => List.unmodifiable(_entries);

  bool _disposed = false;

  bool get canPop => _entries.isNotEmpty;

  /// The guards in the pages, each with its page; null is the first page.
  final Map<ModalPageGuard, ModalPageEntry?> _guards = {};

  /// Whether a refused close of the whole route is being handed to what
  /// refused it, so a guard that hears of it goes on to close the whole route.
  bool isClosingWhole = false;

  /// Adds [guard] for [page], or moves it there; a null [page] is the first.
  void addGuard(ModalPageGuard guard, {required ModalPageEntry? page}) =>
      _guards[guard] = page;

  void removeGuard(ModalPageGuard guard) => _guards.remove(guard);

  /// Whether a route shows [page] under another one, so no way out but one
  /// that closes the whole route reaches it.
  bool isCovered(ModalPageEntry? page) =>
      focus != null && page != _entries.lastOrNull;

  /// Whether leaving the shown page would lose unsaved changes.
  bool get holdsShownPage => _guardHolding([_entries.lastOrNull]) != null;

  /// Asks before the shown page closes; false when nothing there holds it, and
  /// then [goOn] never runs.
  bool askToLeaveShown(VoidCallback goOn) {
    final shown = _entries.lastOrNull;
    // A page that is no longer the shown one by the answer stays.
    return _ask(() => [if (_entries.lastOrNull == shown) shown], goOn);
  }

  /// Asks before every page closes, as [askToLeaveShown] does for one.
  bool askToCloseAll(VoidCallback goOn) =>
      _ask(() => [null, ..._entries], goOn);

  /// Reads [closing], the pages that [goOn] closes, now and at the answer.
  bool _ask(List<ModalPageEntry?> Function() closing, VoidCallback goOn) {
    final guard = _guardHolding(closing());
    guard?.askToLeave(goOn, closing: () => _guardsOn(closing()));
    return guard != null;
  }

  List<ModalPageGuard> _guardsOn(List<ModalPageEntry?> pages) => [
    for (final MapEntry(key: guard, value: page) in _guards.entries)
      if (pages.contains(page)) guard,
  ];

  /// The deepest guard that holds the topmost held page of [closing].
  ModalPageGuard? _guardHolding(List<ModalPageEntry?> closing) {
    for (final page in closing.reversed) {
      ModalPageGuard? deepest;
      for (final MapEntry(key: guard, value: its) in _guards.entries) {
        if (its == page &&
            guard.holdsPage &&
            (deepest == null || guard.depth > deepest.depth)) {
          deepest = guard;
        }
      }
      if (deepest != null) return deepest;
    }
    return null;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<T?> push<T>(ModalPage page) {
    if (_disposed) return Future<T?>.value();
    final focus = this.focus;
    final entry = ModalPageEntry(
      page,
      focus == null ? FocusManager.instance.primaryFocus : focus.focused,
    );
    _entries.add(entry);
    notifyListeners();
    return entry.result.future.then((value) => value as T?);
  }

  void pop<T>([T? result]) {
    if (_entries.isEmpty) return;
    final entry = _entries.removeLast();
    notifyListeners();
    entry.result.complete(result);
    _restoreFocus(entry.pusherFocus);
  }

  /// Completes every open page's result with null and drops the stack, with
  /// no notice, for a layout that closes or leaves the tree.
  void completeAllWithNull() {
    for (final entry in _entries.reversed) {
      entry.result.complete(null);
    }
    _entries.clear();
  }

  void _restoreFocus(FocusNode? node) {
    if (node == null) return;
    bool take() {
      if (node.context == null || !node.canRequestFocus) return false;
      node.requestFocus();
      // A scope that held focus itself held it for no control.
      return node is! FocusScopeNode;
    }

    SchedulerBinding.instance.addPostFrameCallback((_) {
      final focus = _disposed ? null : this.focus;
      focus == null ? take() : focus.request(take);
    });
  }
}

/// Hands a [ModalPagesController] to the pages below it.
///
/// Internal: `layout.dart` hides it.
@internal
class ModalPagesScope extends InheritedWidget {
  new({
    super.key,
    required ModalPagesController this.controller,
    required VoidCallback leaveShown,
    required super.child,
  }) : pages = ModalPages._(controller, leaveShown);

  /// Ends the pages of a layout around a modal route, whose own layout is no
  /// content of theirs.
  const new end({super.key, required super.child})
    : controller = null,
      pages = null;

  /// Null where no layout lies between here and the modal route.
  final ModalPagesController? controller;

  /// The stack as the content reads it; null with no [controller].
  final ModalPages? pages;

  @override
  bool updateShouldNotify(ModalPagesScope oldWidget) =>
      controller != oldWidget.controller;
}

/// Where a page of the stack sits against the shown one.
///
/// Internal: `layout.dart` hides it.
@internal
enum ModalPagePlacement {
  /// The page the stack shows, in place.
  shown,

  /// A page under the shown one, parked a page width to the start side.
  covered,

  /// A page that left the stack, sliding out to the end side.
  popped,
}

/// Slides one page of the stack between its places, and fades it in under
/// reduced motion.
///
/// A page not [ModalPagePlacement.shown] takes no room, so the stack's height
/// is the shown page's alone while the pages slide. Internal: `layout.dart`
/// hides it.
@internal
class ModalPageMotion extends StatefulWidget {
  const new({
    super.key,
    required this.placement,
    required this.entering,
    required this.duration,
    required this.curve,
    required this.reduced,
    required this.child,
    required this.onSettled,
    required this.onGone,
  });

  final ModalPagePlacement placement;

  /// Whether the page was pushed after its stack showed, so it slides in
  /// instead of resting in place.
  final bool entering;

  final Duration duration;
  final Curve curve;

  /// Whether the page fades in with no slide and the pages it covers vanish
  /// at once.
  final bool reduced;

  /// Runs when the shown page has finished moving in.
  final VoidCallback onSettled;

  /// Runs when a popped page has finished moving out.
  final VoidCallback onGone;

  final Widget child;

  @override
  State<ModalPageMotion> createState() => _ModalPageMotionState();
}

class _ModalPageMotionState extends State<ModalPageMotion>
    with SingleTickerProviderStateMixin {
  /// The page's place in page widths toward the end side: 0 shown, -1
  /// covered, 1 popped or not yet in.
  late final AnimationController _place = AnimationController(
    vsync: this,
    lowerBound: -1,
    upperBound: 1,
    value: widget.entering ? 1 : _rest(widget.placement),
  );

  late final Animation<Offset> _slide = _place.drive(
    Tween<Offset>(begin: Offset.zero, end: const Offset(1, 0)),
  );

  late final Animation<double> _fade = _place.drive(_FadeIn());

  static double _rest(ModalPagePlacement placement) => switch (placement) {
    ModalPagePlacement.shown => 0,
    ModalPagePlacement.covered => -1,
    ModalPagePlacement.popped => 1,
  };

  /// Marks the page in the focus tree, so its stops can be found without a
  /// scope of its own: Tab keeps running on to the handle or close button.
  final FocusNode _pageFocus = FocusNode(
    debugLabel: 'ModalPage',
    canRequestFocus: false,
    skipTraversal: true,
  );

  /// Whether the page is moving, which keeps a page that is not shown on
  /// screen until it has slid out of view.
  final ValueNotifier<bool> _moving = ValueNotifier(false);

  @override
  void initState() {
    super.initState();
    _place.addStatusListener(_onPlaceStatus);
    if (widget.entering) {
      _move();
      _focusFirstStop();
    }
  }

  @override
  void didUpdateWidget(ModalPageMotion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.placement == widget.placement) return;
    _move();
    // A page uncovered by a pop: the pusher takes focus back when it still
    // can, and this takes the page's first stop when it cannot.
    if (oldWidget.placement == ModalPagePlacement.covered &&
        widget.placement == ModalPagePlacement.shown) {
      _focusFirstStop();
    }
  }

  @override
  void dispose() {
    _pageFocus.dispose();
    _place.dispose();
    _moving.dispose();
    super.dispose();
  }

  void _onPlaceStatus(AnimationStatus status) {
    _moving.value = _place.isAnimating;
  }

  /// Moves focus to the page's first stop after its header once the frame
  /// that shows it has run, unless focus already sits inside the page.
  ///
  /// The move waits one microtask past the frame, so a page body's own
  /// autofocus, which the focus manager applies in a microtask, wins.
  void _focusFirstStop() {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      scheduleMicrotask(() {
        if (!mounted) return;
        final gate = context
            .getInheritedWidgetOfExactType<ModalPagesScope>()
            ?.controller
            ?.focus;
        gate == null ? _takeFirstStop() : gate.requestPageStop(_takeFirstStop);
      });
    });
  }

  bool _takeFirstStop() {
    if (!mounted || widget.placement != ModalPagePlacement.shown) return false;
    if (isFocusWithin(FocusManager.instance.primaryFocus, _pageFocus)) {
      return true;
    }
    final context = _pageFocus.context;
    if (context == null) return false;
    final stops = _pageFocus.traversalDescendants.where(
      (node) => !node.ancestors.any((a) => a is _HeaderFocusNode),
    );
    final policy = FocusTraversalGroup.of(context);
    // The group's own order, so the stop is the one Tab reaches first;
    // the policy has no public way to rank a subset of stops.
    // ignore: invalid_use_of_protected_member
    final first = policy.sortDescendants(stops, _pageFocus).firstOrNull;
    first?.requestFocus();
    return first != null;
  }

  void _move() {
    final placement = widget.placement;
    final isShown = placement == ModalPagePlacement.shown;
    final duration = widget.reduced && !isShown
        ? Duration.zero
        : widget.duration;
    unawaited(
      _place
          .animateTo(_rest(placement), duration: duration, curve: widget.curve)
          .then((_) {
            if (!mounted || widget.placement != placement) return;
            switch (placement) {
              case ModalPagePlacement.shown:
                widget.onSettled();
              case ModalPagePlacement.popped:
                widget.onGone();
              case ModalPagePlacement.covered:
                break;
            }
          }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textDirection = Directionality.of(context);
    final isShown = widget.placement == ModalPagePlacement.shown;
    return _OutOfFlow(
      outOfFlow: !isShown,
      child: ValueListenableBuilder<bool>(
        valueListenable: _moving,
        builder: (context, moving, child) =>
            Offstage(offstage: !isShown && !moving, child: child),
        child: FadeTransition(
          opacity: widget.reduced ? _fade : kAlwaysCompleteAnimation,
          child: SlideTransition(
            position: widget.reduced
                ? const AlwaysStoppedAnimation<Offset>(Offset.zero)
                : _slide,
            textDirection: textDirection,
            // A layer of its own, as each route of a navigator has, so a
            // slide moves the page without repainting what it holds.
            child: RepaintBoundary(
              child: Focus(
                focusNode: _pageFocus,
                includeSemantics: false,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Sizes itself to its child's height, and while [animate] is set moves
/// between two child heights over [duration] on [curve].
///
/// A height change while [animate] is false lays out at once, with no frame
/// at the old height. It clips to its own box while it moves, so a sliding
/// page never paints outside the surface. Internal: `layout.dart` hides it.
@internal
class ModalPageHeight extends StatefulWidget {
  const new({
    super.key,
    required this.animate,
    required this.duration,
    required this.curve,
    required this.child,
  });

  /// Whether a child height change that starts now animates.
  final bool animate;

  final Duration duration;
  final Curve curve;
  final Widget child;

  @override
  State<ModalPageHeight> createState() => _ModalPageHeightState();
}

class _ModalPageHeightState extends State<ModalPageHeight>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _PageHeight(
    animate: widget.animate && widget.duration > Duration.zero,
    duration: widget.duration,
    curve: widget.curve,
    controller: _controller,
    child: widget.child,
  );
}

class _PageHeight extends SingleChildRenderObjectWidget {
  const new({
    required this.animate,
    required this.duration,
    required this.curve,
    required this.controller,
    required super.child,
  });

  final bool animate;
  final Duration duration;
  final Curve curve;
  final AnimationController controller;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPageHeight(
    animate: animate,
    duration: duration,
    curve: curve,
    controller: controller,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderPageHeight renderObject,
  ) {
    renderObject
      ..animate = animate
      ..duration = duration
      ..curve = curve;
  }
}

/// The eased progress past which a move has no distance left to retarget.
const double _settledEase = 1e-6;

class _RenderPageHeight extends RenderShiftedBox {
  new({
    required this.animate,
    required this.duration,
    required this.curve,
    required this.controller,
  }) : super(null);

  bool animate;
  Duration duration;
  Curve curve;
  final AnimationController controller;

  /// The child height of the last layout.
  double? _last;

  /// The height the move leaves from and the one it arrives at.
  double _from = 0;
  double _target = 0;

  /// Whether this box is in its own layout, when a clock restart must not
  /// dirty it again.
  bool _laying = false;

  bool get _moving => controller.isAnimating;

  void _onTick() {
    if (!_laying) markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    controller.addListener(_onTick);
  }

  @override
  void detach() {
    controller.removeListener(_onTick);
    super.detach();
  }

  /// Aims the running move at [natural] without restarting its clock: the
  /// height stays where it is now and reaches [natural] when the clock ends.
  void _retarget(double natural) {
    final eased = curve.transform(controller.value);
    final current = _currentHeight(natural);
    final remaining = 1 - eased;
    _from = remaining.abs() < _settledEase
        ? natural
        : (current - natural * eased) / remaining;
    _target = natural;
  }

  double _currentHeight(double natural) {
    if (!controller.isAnimating) return natural;
    return _from + (_target - _from) * curve.transform(controller.value);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      child?.getDryLayout(constraints) ?? constraints.smallest;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    _laying = true;
    child.layout(constraints, parentUsesSize: true);
    final natural = child.size.height;
    final last = _last;
    _last = natural;
    final starts = !_moving && animate && last != null && last != natural;
    final retargets = _moving && natural != _target;
    if (starts) {
      _from = last;
      _target = natural;
      controller
        ..duration = duration
        ..forward(from: 0);
    } else if (retargets) {
      _retarget(natural);
    }
    _laying = false;
    final height = _moving ? _currentHeight(natural) : natural;
    size = constraints.constrain(Size(child.size.width, height));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!animate && !_moving) return super.paint(context, offset);
    context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
    );
  }
}

/// Opacity 1 at rest and 0 a page width away.
class _FadeIn extends Animatable<double> {
  @override
  double transform(double t) => 1 - t.abs();
}

/// Lays its child out as a box of its own, then reports the smallest size
/// while [outOfFlow], so the child paints beside its siblings without
/// adding to a [Stack]'s size.
class _OutOfFlow extends SingleChildRenderObjectWidget {
  const new({required this.outOfFlow, required super.child});

  final bool outOfFlow;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderOutOfFlow(outOfFlow);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderOutOfFlow renderObject,
  ) {
    renderObject.outOfFlow = outOfFlow;
  }
}

class _RenderOutOfFlow extends RenderProxyBox {
  new(this._outOfFlow);

  bool _outOfFlow;

  set outOfFlow(bool value) {
    if (value == _outOfFlow) return;
    _outOfFlow = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    if (!_outOfFlow) return super.performLayout();
    child?.layout(constraints);
    size = constraints.smallest;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _outOfFlow ? constraints.smallest : super.computeDryLayout(constraints);

  @override
  double computeMinIntrinsicWidth(double height) =>
      _outOfFlow ? 0 : super.computeMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _outOfFlow ? 0 : super.computeMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _outOfFlow ? 0 : super.computeMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _outOfFlow ? 0 : super.computeMaxIntrinsicHeight(width);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      _outOfFlow ? null : super.computeDistanceToActualBaseline(baseline);
}

/// Builds the header of a page past the first for the [ModalLayout] below
/// it, so a layer that may import the Back button supplies it.
///
/// `StratumApplication` provides one on every app. Internal: `layout.dart`
/// hides it.
@internal
class ModalPageHeaderScope extends InheritedWidget {
  const new({
    super.key,
    required ModalPageHeaderBuilder builder,
    required super.child,
  }) : _source = builder;

  final ModalPageHeaderBuilder _source;

  /// Builds the header with the page's `title` and the `onBack` its Back
  /// button runs, marked so a page's focus skips the header's stops.
  ModalPageHeaderBuilder get builder =>
      (context, {required title, required onBack}) => _HeaderStops(
        child: _source(context, title: title, onBack: onBack),
      );

  /// The nearest scope above [context], else null.
  static ModalPageHeaderScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ModalPageHeaderScope>();

  @override
  bool updateShouldNotify(ModalPageHeaderScope oldWidget) =>
      _source != oldWidget._source;
}

/// Builds a page header from the page's `title` and the `onBack` its Back
/// button runs.
typedef ModalPageHeaderBuilder = Widget Function(
  BuildContext context, {
  required String title,
  required VoidCallback onBack,
});

/// A focus node that marks the stops under it as a page's header.
class _HeaderFocusNode extends FocusNode {
  new() : super(canRequestFocus: false, skipTraversal: true);
}

/// Marks [child] as a page's header in the focus tree, adding no node to
/// semantics.
class _HeaderStops extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_HeaderStops> createState() => _HeaderStopsState();
}

class _HeaderStopsState extends State<_HeaderStops> {
  final _HeaderFocusNode _node = _HeaderFocusNode();

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      Focus(focusNode: _node, includeSemantics: false, child: widget.child);
}
