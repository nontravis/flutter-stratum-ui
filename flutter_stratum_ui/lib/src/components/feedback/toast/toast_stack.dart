import 'dart:async' show scheduleMicrotask;
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/gestures.dart' show PointerHoverEvent;
import 'package:flutter/rendering.dart'
    show
        BoxHitTestEntry,
        BoxHitTestResult,
        BoxParentData,
        ClipRectLayer,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        LayerHandle,
        OpacityLayer,
        PaintingContext,
        PipelineOwner,
        RenderProxyBox,
        RenderShiftedBox,
        TransformLayer;
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter/services.dart'
    show
        MouseTrackerAnnotation,
        PointerEnterEventListener,
        PointerExitEventListener;
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/press_surface.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_content_change.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_moving_ease.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_shape.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:toastification/toastification.dart' show ToastificationItem;

/// The height a notice takes at rest, which asks for a new place only where a
/// new height moves it. Public for the host, but no barrel exports it.
final class ToastRestHeight {
  new(this.onMoved);

  /// Runs, during a layout, once a new [value] moves the notice.
  final VoidCallback onMoved;

  /// 0 until a first layout.
  double get value => _value;
  double _value = 0;

  /// The tallest height that moves nothing, as the last placing found it.
  double fit = double.infinity;

  /// Takes the height a layout found.
  void report(double height) {
    final moves = math.max(height, fit) != math.max(_value, fit);
    _value = height;
    if (moves) onMoved();
  }
}

/// One float corner's peek stack: its open notices in show order, and why
/// it shows every notice whole.
///
/// A stack of two or more notices expands while any pointer rests on a
/// notice of it, or anywhere in its area once open, while focus sits inside
/// one, or after a tap on an older card pins it; a pinned stack stays
/// expanded until [collapse], and a lone notice never shows expanded.
/// Public for the host, but no barrel exports it.
final class ToastFloatStack extends ChangeNotifier {
  new({required this.onExpandedChanged, required VoidCallback onMoved})
    : restHeight = ToastRestHeight(onMoved);

  /// The most notices a corner shows; the host closes the oldest past it.
  static const int cap = 3;

  /// Runs each time [expanded] flips, so the host pauses or resumes every
  /// notice's close timer.
  final ValueChanged<bool> onExpandedChanged;

  /// The height its corner takes at rest while collapsed.
  final ToastRestHeight restHeight;

  final List<ToastificationItem> _notices = [];
  final Set<ToastificationItem> _compact = {};

  /// The notice each pointer rests on, by the pointer's device.
  final Map<int, ToastificationItem> _hovered = {};
  final Set<ToastificationItem> _focused = {};

  /// Notices that left while the pointer rested on them: each holds the
  /// stack expanded until the pointer reaches the notice now under it, so a
  /// mouse close never collapses a stack the pointer still rests on.
  final Set<ToastificationItem> _hoverLeft = {};

  /// The devices of the pointers that rest on the corner: on a card, or
  /// anywhere in the area of an open stack.
  final Set<int> _areaHovered = {};

  /// The device whose click collapsed the stack, until it moves over a card
  /// with no button down: a card that comes to rest under it does not open the
  /// stack again.
  int? _collapsedBy;

  /// The notices of the close being notified that run no exit motion.
  final Set<ToastificationItem> _closedAtOnce = {};

  /// The notice whose content changed, set only while this stack notifies of
  /// that change.
  ToastificationItem? _touched;

  /// The notice brought to the front, set only while this stack notifies of
  /// that move.
  ToastificationItem? _broughtForward;
  bool _pinned = false;
  bool _expanded = false;
  bool _disposed = false;

  /// Whether every notice shows whole.
  bool get expanded => _expanded;

  /// Whether focus sits inside one of its notices.
  bool get holdsFocus => _focused.isNotEmpty;

  /// How many notices it holds.
  int get length => _notices.length;

  /// Its notices, oldest first.
  List<ToastificationItem> get notices => List.unmodifiable(_notices);

  /// Whether [notice] closes with no exit motion; true only while this
  /// stack notifies of that close.
  bool closesAtOnce(ToastificationItem notice) =>
      _closedAtOnce.contains(notice);

  /// Whether [notice]'s content changed; true only while this stack
  /// notifies of that change.
  bool isTouched(ToastificationItem notice) => identical(notice, _touched);

  /// Has its corner measure every card again once [notice]'s content changed,
  /// and ease them only when a size did.
  void touch(ToastificationItem notice) {
    if (_disposed || !_notices.contains(notice)) return;
    _touched = notice;
    notifyListeners();
    _touched = null;
  }

  /// Whether [notice] came to the front; true only while this stack
  /// notifies of that move.
  bool isBroughtForward(ToastificationItem notice) =>
      identical(notice, _broughtForward);

  /// Moves [notice] to the front as the newest; its card enters again.
  void bringToFront(ToastificationItem notice) {
    if (_disposed || !_notices.remove(notice)) return;
    _notices.add(notice);
    _broughtForward = notice;
    _update();
    _broughtForward = null;
  }

  /// How far [notice] sits from the newest, 0 for the newest; null once it
  /// left the stack.
  int? depthOf(ToastificationItem notice) {
    final index = _notices.indexOf(notice);
    return index < 0 ? null : _notices.length - 1 - index;
  }

  /// Whether [notice] was called in the compact layout, so an update may
  /// change its width.
  bool isCompact(ToastificationItem notice) => _compact.contains(notice);

  /// Adds [notice] as the newest; a second notice expands the stack when
  /// the pointer or focus already sits inside the first.
  void add(ToastificationItem notice, {bool isCompact = false}) {
    _notices.add(notice);
    if (isCompact) _compact.add(notice);
    _update();
  }

  /// Drops [notice] and every reason it held the stack expanded. A hover it
  /// held lasts while its exit runs, until [exitsSettled], then until the
  /// frame after, once the pointer has entered the notice now under it.
  /// [atOnce] closes it with no exit motion.
  void remove(ToastificationItem notice, {bool atOnce = false}) {
    if (_disposed || !_notices.remove(notice)) return;
    _compact.remove(notice);
    if (_hovered.containsValue(notice)) {
      _hovered.removeWhere((_, hovered) => identical(hovered, notice));
      _hoverLeft.add(notice);
      if (atOnce) _holdHoverPastFrame(notice);
    }
    _focused.remove(notice);
    if (_notices.isEmpty) {
      _pinned = false;
      _areaHovered.clear();
      _hoverLeft.clear();
      _collapsedBy = null;
    }
    if (atOnce) _closedAtOnce.add(notice);
    _update();
    _closedAtOnce.remove(notice);
  }

  /// Records whether the pointer of [device] rests on [notice]; [hasMoved]
  /// tells a move of the pointer from a card that came under it.
  void hover(
    ToastificationItem notice, {
    required int device,
    required bool inside,
    required bool hasMoved,
  }) {
    if (hasMoved && device == _collapsedBy) _collapsedBy = null;
    if (inside && device == _collapsedBy) return;
    if (_disposed || !_notices.contains(notice)) return;
    final isHovered = identical(_hovered[device], notice);
    if (inside == isHovered) return;
    if (inside) {
      _hovered[device] = notice;
      // The corner heard of a mouse that was still, and hears of it no more.
      _areaHovered.add(device);
    } else {
      _hovered.remove(device);
    }
    _update();
  }

  /// Records whether the pointer of [device] rests on the corner, the gaps
  /// between the cards of an open stack included, so a card that moves off a
  /// still pointer as the stack opens does not close it.
  void hoverArea({required int device, required bool inside}) {
    if (_disposed || (inside && device == _collapsedBy)) return;
    if (inside && _notices.isNotEmpty) {
      _areaHovered.add(device);
    } else {
      _areaHovered.remove(device);
    }
    _update();
  }

  /// Records whether focus sits inside [notice].
  void focus(ToastificationItem notice, {required bool inside}) {
    if (_disposed || !_notices.contains(notice)) return;
    if (inside) {
      _focused.add(notice);
    } else {
      _focused.remove(notice);
    }
    _update();
  }

  /// Expands the stack until [collapse], whatever the pointer and focus do.
  void pin() {
    if (_disposed) return;
    _pinned = true;
    _update();
  }

  /// Collapses the stack and forgets every reason it was expanded, for a tap
  /// or click of [device].
  void collapse({required int device}) {
    if (_disposed) return;
    _collapsedBy = device;
    _pinned = false;
    _hovered.clear();
    _areaHovered.clear();
    _focused.clear();
    _hoverLeft.clear();
    _update();
  }

  @override
  void dispose() {
    // Ends the expanded pause the host holds on every notice, which would
    // otherwise never lift.
    if (_expanded) {
      _expanded = false;
      onExpandedChanged(false);
    }
    _disposed = true;
    super.dispose();
  }

  /// Lets the hover of every notice that left go, past the next frame's
  /// pointer update: the corner calls it once their exits have run.
  void exitsSettled() {
    if (_disposed) return;
    _hoverLeft.toList().forEach(_holdHoverPastFrame);
  }

  /// Keeps [notice]'s hover past the next frame's pointer update, which
  /// runs in a post-frame callback and enters whatever now lies under the
  /// pointer, then drops it.
  void _holdHoverPastFrame(ToastificationItem notice) {
    SchedulerBinding.instance
      ..addPostFrameCallback(
        (_) => scheduleMicrotask(() {
          if (_disposed || !_hoverLeft.remove(notice)) return;
          _update();
        }),
      )
      ..ensureVisualUpdate();
  }

  void _update() {
    // A lone notice has no stack to fan out, so it never expands.
    final expanded =
        _notices.length >= 2 &&
        (_pinned ||
            _hovered.isNotEmpty ||
            _areaHovered.isNotEmpty ||
            _focused.isNotEmpty ||
            _hoverLeft.isNotEmpty);
    if (expanded != _expanded) {
      _expanded = expanded;
      onExpandedChanged(expanded);
    }
    notifyListeners();
  }
}

/// One float corner's notices, laid out by this one widget on one timeline:
/// each change of [stack]'s order or shape eases every notice from where it is
/// to its new place together, on `Curves.easeInOutSine` over [duration]. A new
/// size of a notice moves those places while the timeline runs, and starts
/// it again only at its end, so updates that keep coming hold no card back.
///
/// Each whole notice has its own width, at the corner's [side]; an older one
/// of a collapsed corner takes the newest one's size.
///
/// - A new notice slides in from the screen edge in front of the older
///   ones, its card opaque from the first frame while only its content
///   fades in; each older one stays the same card, scaled back as its
///   content fades out.
/// - A notice pushed past the cap, or an older card of a collapsed corner
///   that closes, scales back one more step with no peek (or stays whole at
///   the far end of an expanded stack) while the whole card fades out, then
///   drops once the timeline settles; the cards behind it move forward.
/// - A whole notice that leaves slides out to the screen edge as it fades;
///   a notice closed at once drops at once.
/// - A notice brought to the front enters again as a new one does, its
///   element and state kept.
class ToastFloatCorner extends StatefulWidget {
  const new({
    super.key,
    required this.stack,
    required this.atTop,
    required this.side,
    required this.duration,
    required this.viewOf,
    required this.onEmptied,
  });

  final ToastFloatStack stack;

  /// Whether the corner anchors to the top screen edge.
  final bool atTop;

  /// Where a notice narrower than the corner sits across it: -1 left,
  /// 0 center, 1 right.
  final double side;

  /// The time of each change, zero under reduced motion.
  final Duration duration;

  /// The view of a notice of [stack], built once when it joins the corner
  /// and kept until it has left.
  final Widget Function(ToastificationItem notice) viewOf;

  /// Runs after the frame in which the corner's last notice has left.
  final VoidCallback onEmptied;

  /// How long the corner above [context] still moves its cards, read in the
  /// build of a view in it: the whole time of a change at rest, since a new
  /// size then starts the motion in that frame's layout.
  static Duration timeToRestOf(BuildContext context) =>
      _stateOf(context)._timeToRest;

  /// Whether the corner above [context] starts its motion in this frame, read
  /// in the build of a view in it.
  static bool startsOverIn(BuildContext context) =>
      _stateOf(context)._startsOver;

  static _ToastFloatCornerState _stateOf(BuildContext context) =>
      context.findAncestorStateOfType<_ToastFloatCornerState>()!;

  @override
  State<ToastFloatCorner> createState() => _ToastFloatCornerState();
}

class _ToastFloatCornerState extends State<ToastFloatCorner>
    with TickerProviderStateMixin {
  /// Moves the cards to their places.
  late final AnimationController _motion = AnimationController(
    vsync: this,
    value: 1,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _motion,
    curve: Curves.easeInOutSine,
  );

  /// Fades the content of the cards, apart from [_motion] so that a new
  /// size never holds a fade back.
  late final AnimationController _fade = AnimationController(
    vsync: this,
    value: 1,
  );
  late final CurvedAnimation _fadeCurve = CurvedAnimation(
    parent: _fade,
    curve: Curves.easeInOutSine,
  );

  /// Fades the leaving cards out, restarted only as one more leaves, so
  /// changes that keep restarting [_motion] never keep them on screen.
  late final AnimationController _exit = AnimationController(
    vsync: this,
    value: 1,
  )..addStatusListener(_exited);
  late final CurvedAnimation _exitCurve = CurvedAnimation(
    parent: _exit,
    curve: Curves.easeInOutSine,
  );

  /// Every notice the corner draws, oldest first, leaving ones included.
  final List<_CornerEntry> _entries = [];

  /// Counts the timeline's starts for a new order or shape: each card eases
  /// from where a start finds it.
  int _generation = 0;

  /// Counts the content changes, after each of which a card may have a new
  /// size.
  int _contentChanges = 0;

  /// Whether a content change waits for the frame that shows it.
  bool _isContentDue = false;

  /// Whether a compact notice takes part in the motion that runs, or in the
  /// next one: the surfaces of its corner then ease beside the cards.
  bool _movesCompact = false;

  /// Whether [initState] has run, after which a change may rebuild.
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    widget.stack.addListener(_follow);
    _resync();
    _ready = true;
  }

  @override
  void didUpdateWidget(ToastFloatCorner oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reduced motion turned on mid-change lands the stack at once.
    if (widget.duration == Duration.zero) {
      if (_motion.isAnimating) _motion.value = 1;
      if (_fade.isAnimating) _fade.value = 1;
      if (_exit.isAnimating) _exit.value = 1;
    }
    if (identical(oldWidget.stack, widget.stack)) return;
    oldWidget.stack.removeListener(_follow);
    widget.stack.addListener(_follow);
  }

  @override
  void dispose() {
    widget.stack.removeListener(_follow);
    _curve.dispose();
    _motion.dispose();
    _fadeCurve.dispose();
    _fade.dispose();
    _exitCurve.dispose();
    _exit.dispose();
    super.dispose();
  }

  // Tab reaches the notices top to bottom, as they sit on screen: a scaled
  // card's controls sit apart from where reading order would put them.
  @override
  Widget build(BuildContext context) {
    _restartForLateContent();
    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: _CornerLayout(
        atTop: widget.atTop,
        side: widget.side,
        gap: context.theme.space.xs2,
        progress: _curve,
        generation: _generation,
        contentChanges: _contentChanges,
        onSizeChanged: () => _restart(_motion),
        onHover: widget.stack.hoverArea,
        onRestHeight: widget.stack.restHeight.report,
        children: [
          for (final (index, entry) in _entries.indexed)
            _SlotPose(
              key: ObjectKey(entry.item),
              whole: entry.whole,
              opacity: entry.opacity,
              depth: entry.depth,
              expanded: entry.expanded,
              outermost: entry.outermost,
              leaving: entry.leaving,
              evicting: entry.evicting,
              entries: entry.entries,
              child: FocusTraversalOrder(
                order: NumericFocusOrder(
                  (widget.atTop ? _entries.length - 1 - index : index)
                      .toDouble(),
                ),
                child: entry.view,
              ),
            ),
        ],
      ),
    );
  }

  /// Starts [_motion] over for a content change too near its end to share the
  /// time left. It runs before the views build, so a surface that eases beside
  /// the cards reads the same time as they take, whether a size changed or
  /// not.
  void _restartForLateContent() {
    final isDue = _isContentDue;
    _isContentDue = false;
    if (!isDue || !_movesCompact || !_motion.isAnimating) return;
    if (_motion.value == 0 || ToastMovingEase.takesNewTarget(_curve.value)) {
      return;
    }
    _generation++;
    _restart(_motion);
  }

  void _follow() {
    _resync();
    setState(() {});
  }

  void _restart(AnimationController controller) => controller
    ..duration = widget.duration
    ..forward(from: 0);

  bool get _startsOver => _motion.isAnimating && _motion.value == 0;

  Duration get _timeToRest => _motion.isAnimating
      ? widget.duration * (1 - _motion.value)
      : widget.duration;

  /// Reads [ToastFloatCorner.stack] and, when that gives a notice a new
  /// place, eases every notice from where it is to where its place puts it.
  void _resync() {
    final stack = widget.stack;
    final live = stack.notices;
    final heldCompact = _holdsCompact;
    final left = <_CornerEntry>{};
    for (final entry in _entries) {
      if (entry.leaving || live.contains(entry.item)) continue;
      left.add(entry);
      final atOnce = stack.closesAtOnce(entry.item);
      if (entry.isPastLastBack) {
        entry.evict();
      } else if (entry.isBack && !atOnce) {
        entry.leaveBehind();
      } else {
        entry.leave(atOnce: atOnce);
      }
    }
    _entries.removeWhere((entry) => entry.gone);
    // A card that left at once runs no exit, so it restarts none.
    final restartsExit = left.any((entry) => !entry.gone);
    for (final item in live) {
      if (_entries.any((entry) => identical(entry.item, item))) continue;
      _entries.add(
        _CornerEntry(
          item,
          widget.viewOf(item),
          isCompact: stack.isCompact(item),
        ),
      );
    }
    // The newest draws last, so one brought to the front moves to the end.
    final forward = _entries.indexWhere(
      (entry) => stack.isBroughtForward(entry.item),
    );
    if (forward >= 0) _entries.add(_entries.removeAt(forward)..enterAgain());
    for (final entry in _entries) {
      if (!entry.leaving) entry.place(stack);
    }
    if (_entries.any((entry) => stack.isTouched(entry.item))) {
      _contentChanges++;
      _isContentDue = true;
    }
    if (_entries.any((entry) => entry.hasNewAim)) {
      for (final entry in _entries) {
        entry.aim(_fadeCurve, _exitCurve, restartsExit: restartsExit);
      }
      _generation++;
      _restart(_motion);
      _restart(_fade);
    }
    _movesCompact =
        heldCompact || _holdsCompact || (_movesCompact && _motion.isAnimating);
    if (restartsExit) _restart(_exit);
    if (_entries.isEmpty) _reportEmpty();
  }

  bool get _holdsCompact => _entries.any((entry) => entry.isCompact);

  /// Drops the notices that have left once their exit ends.
  void _exited(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    widget.stack.exitsSettled();
    final before = _entries.length;
    _entries.removeWhere((entry) => entry.leaving);
    if (_entries.length == before) return;
    if (_ready) setState(() {});
    if (_entries.isEmpty) _reportEmpty();
  }

  void _reportEmpty() {
    SchedulerBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted && _entries.isEmpty) widget.onEmptied();
      })
      ..ensureVisualUpdate();
  }
}

/// One notice of a [ToastFloatCorner]: its place in the stack and its two
/// fades, each easing from where the last change left it; the corner's layout
/// eases its geometry.
final class _CornerEntry {
  new(this.item, this.view, {required this.isCompact});

  /// The deepest depth that shows behind the newest; a notice pushed past
  /// it is over the corner's cap.
  static const int _lastBackDepth = ToastFloatStack.cap - 1;

  final ToastificationItem item;
  final Widget view;

  /// Whether the notice was called in the compact layout.
  final bool isCompact;

  int depth = 0;
  bool expanded = false;
  bool outermost = false;

  /// How many times the card has entered again, as the one brought to the
  /// front.
  int entries = 0;

  /// Whether the notice has left its stack and runs its exit.
  bool leaving = false;

  /// Whether the notice left from behind the newest, as the overflow or a
  /// close: it scales back one more step while it fades out, then drops once
  /// the timeline settles.
  bool evicting = false;

  /// Whether the notice has left with no exit to run.
  bool gone = false;

  /// The place the last [aim] eased toward, null before the first one.
  int? _aimedDepth;
  bool _aimedExpanded = false;
  bool _aimedLeaving = false;

  /// How opaque its content paints: 0 pushed back, 1 whole. A new notice
  /// starts at 0, so only its content fades in.
  Animation<double> whole = const AlwaysStoppedAnimation(0);

  /// How opaque the whole card paints: 0 faded out, 1 opaque. A new notice
  /// starts opaque, so no older content shows through it as it enters.
  Animation<double> opacity = const AlwaysStoppedAnimation(1);

  bool get isBack => depth > 0 && !expanded;

  /// Whether its last place put it behind the last older card shown.
  bool get isPastLastBack => depth > _lastBackDepth;

  double get _wholeEnd => isBack ? 0 : 1;
  double get _opacityEnd => leaving ? 0 : 1;

  /// Takes the notice's place from [stack], which still holds it.
  void place(ToastFloatStack stack) {
    depth = stack.depthOf(item)!;
    expanded = stack.expanded;
    outermost = depth > 0 && depth == stack.length - 1;
  }

  /// Has the corner's next layout ease the card from the pose of a new one,
  /// where it lands as the front card.
  void enterAgain() => entries++;

  /// Marks the notice left: it runs its exit, or drops at once.
  void leave({required bool atOnce}) {
    leaving = true;
    gone = atOnce;
  }

  /// Marks a notice that closes from behind the newest: it takes one more
  /// step back than the place it held, then fades out as an overflow does.
  void leaveBehind() {
    depth++;
    evict();
  }

  /// Marks the notice left from behind: it fades out behind the others
  /// and hands the outermost card's tap band to the one in front of it.
  void evict() {
    leaving = true;
    evicting = true;
    outermost = false;
  }

  /// Whether its place is another than the last [aim] eased toward, however
  /// far that ease has come.
  bool get hasNewAim =>
      depth != _aimedDepth ||
      expanded != _aimedExpanded ||
      leaving != _aimedLeaving;

  /// Eases both fades from their value now to their end, on [curve] as it
  /// starts again. A card that left fades on [exit], where only [restartsExit]
  /// starts its fade again.
  void aim(
    Animation<double> curve,
    Animation<double> exit, {
    required bool restartsExit,
  }) {
    _aimedDepth = depth;
    _aimedExpanded = expanded;
    _aimedLeaving = leaving;
    whole = _ease(curve, whole.value, _wholeEnd);
    if (!leaving) {
      opacity = _ease(curve, opacity.value, _opacityEnd);
    } else if (restartsExit) {
      opacity = _ease(exit, opacity.value, _opacityEnd);
    }
  }

  static Animation<double> _ease(
    Animation<double> curve,
    double from,
    double to,
  ) {
    if (from != to) return curve.drive(Tween(begin: from, end: to));
    return to == 0 ? kAlwaysDismissedAnimation : kAlwaysCompleteAnimation;
  }
}

/// Hands one notice's place and fades to its [ToastStackSlot].
class _SlotPose extends InheritedWidget {
  const new({
    super.key,
    required this.whole,
    required this.opacity,
    required this.depth,
    required this.expanded,
    required this.outermost,
    required this.leaving,
    required this.evicting,
    required this.entries,
    required super.child,
  });

  /// How opaque the notice's content paints, which fades it as it moves
  /// back and forward.
  final Animation<double> whole;

  /// How opaque the whole card paints, which fades it in and out.
  final Animation<double> opacity;
  final int depth;
  final bool expanded;
  final bool outermost;
  final bool leaving;

  /// Whether the notice fades out behind the others as the overflow.
  final bool evicting;

  /// How many times the card has entered again.
  final int entries;

  bool get isBack => depth > 0 && !expanded;

  static _SlotPose of(BuildContext context) {
    final pose = context.dependOnInheritedWidgetOfExactType<_SlotPose>();
    assert(pose != null, 'a ToastStackSlot builds only in a ToastFloatCorner');
    return pose!;
  }

  @override
  bool updateShouldNotify(_SlotPose oldWidget) =>
      whole != oldWidget.whole ||
      opacity != oldWidget.opacity ||
      depth != oldWidget.depth ||
      expanded != oldWidget.expanded ||
      outermost != oldWidget.outermost ||
      leaving != oldWidget.leaving ||
      evicting != oldWidget.evicting ||
      entries != oldWidget.entries;
}

/// One float notice in its corner's peek stack: whole when it is the
/// newest or the stack is expanded, else the same card scaled down behind
/// the newest with its content faded out.
///
/// Hover and focus inside it expand the stack, a tap on an older card pins
/// the stack expanded, and a tap outside an expanded stack runs
/// [onTapOutside]. Its place and motion come from the [ToastFloatCorner]
/// above it.
class ToastStackSlot extends StatelessWidget {
  const new({
    super.key,
    required this.stack,
    required this.item,
    required this.child,
    this.contentFade = kAlwaysCompleteAnimation,
    required this.size,
    required this.onTapOutside,
  });

  final ToastFloatStack stack;
  final ToastificationItem item;

  /// The notice's own fade of its content, beside the stack's: the host's
  /// fade-in under reduced motion.
  final Animation<double> contentFade;

  /// The notice's size, which sets how far its card peeks once pushed back.
  final WidgetSize size;

  /// Runs on a tap outside every notice of [stack] while it is expanded, with
  /// the tap's device.
  final ValueChanged<int> onTapOutside;

  /// The notice's view.
  final Widget child;

  void _hover(PointerEvent event, {required bool inside}) => stack.hover(
    item,
    device: event.device,
    inside: inside,
    hasMoved: event is PointerHoverEvent && event.delta != Offset.zero,
  );

  @override
  Widget build(BuildContext context) {
    final pose = _SlotPose.of(context);
    final isBack = pose.isBack;
    return _CardPlace(
      depth: pose.depth,
      expanded: pose.expanded,
      leaving: pose.leaving,
      evicting: pose.evicting,
      outermost: pose.outermost,
      entries: pose.entries,
      peek: _peekOf(context, size),
      child: IgnorePointer(
        ignoring: pose.leaving,
        child: MouseRegion(
          cursor: isBack
              ? WidgetStateMouseCursor.adaptiveClickable.resolve(
                  const <WidgetState>{},
                )
              : MouseCursor.defer,
          hitTestBehavior: HitTestBehavior.deferToChild,
          onEnter: (event) => _hover(event, inside: true),
          // A mouse that was still when the card came under it enters no more.
          onHover: (event) => _hover(event, inside: true),
          onExit: (event) => _hover(event, inside: false),
          child: TapRegion(
            groupId: stack,
            enabled: pose.expanded,
            onTapOutside: (event) => onTapOutside(event.device),
            child: GestureDetector(
              behavior: HitTestBehavior.deferToChild,
              excludeFromSemantics: true,
              onTap: isBack ? stack.pin : null,
              // A pushed-back card takes a pointer on its whole card,
              // never on its faded controls, which keep their semantics
              // actions for a screen reader.
              child: _SlotHit(
                backOnly: isBack,
                child: ToastFade(
                  opacity: pose.opacity,
                  child: ToastContentOpacity(
                    opacity: pose.whole,
                    fade: contentFade,
                    child: PressSurface(isPressable: isBack, child: child),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A corner's resting stack of [looks], oldest first, drawn still as a
/// collapsed bottom corner draws it: the catalog's stacked look.
class ToastStackPreview extends StatelessWidget {
  const new({
    super.key,
    required this.looks,
    this.side = 0,
    required this.size,
  });

  /// The size of every notice, which sets how far each older card peeks.
  final WidgetSize size;

  /// Where a stack narrower than its box sits across it: -1 left, 0 center,
  /// 1 right.
  final double side;
  final List<Widget> looks;

  /// Whether [look] is as wide as its content; any other fills the stack.
  static bool _hugs(Widget look) {
    if (look is! StratumToastPlainLook) return false;
    return look.notice.drawnLayout == StratumToastLayout.compact;
  }

  @override
  Widget build(BuildContext context) {
    final peek = _peekOf(context, size);
    final newest = looks.length - 1;
    return _CornerLayout(
      atTop: false,
      side: side,
      gap: context.theme.space.xs2,
      progress: kAlwaysCompleteAnimation,
      generation: 0,
      contentChanges: 0,
      children: [
        for (final (index, look) in looks.indexed)
          _CardPlace(
            depth: newest - index,
            expanded: false,
            leaving: false,
            evicting: false,
            outermost: false,
            entries: 0,
            peek: peek,
            child: ToastContentOpacity(
              opacity: index == newest
                  ? kAlwaysCompleteAnimation
                  : kAlwaysDismissedAnimation,
              child: SizedBox(
                width: _hugs(look) ? null : double.infinity,
                child: look,
              ),
            ),
          ),
      ],
    );
  }
}

/// How far an older card of [size] shows past the card in front of it.
double _peekOf(BuildContext context, WidgetSize size) {
  final space = context.theme.space;
  return StratumToastMetrics.isMediumStep(size) ? space.xs2 : space.sm;
}

/// Hands the opacity of a stacked card's content to the look inside it:
/// 0 while the card is pushed back, 1 while it shows whole.
///
/// Package-internal: the plain look reads it, an app look does not, so an
/// app look's content stays opaque behind the newest.
class ToastContentOpacity extends InheritedWidget {
  const new({
    super.key,
    required this.opacity,
    this.fade = kAlwaysCompleteAnimation,
    required super.child,
  });

  /// The stack's fade of the content as the card moves back and forward.
  final Animation<double> opacity;

  /// The notice's own fade of its content, applied on top of [opacity].
  final Animation<double> fade;

  /// The content opacity of the card above [context], or null outside a
  /// stack; a new fade each time either fade changes.
  static Animation<double>? maybeOf(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<ToastContentOpacity>();
    if (scope == null) return null;
    if (identical(scope.fade, kAlwaysCompleteAnimation)) return scope.opacity;
    return _Product(scope.opacity, scope.fade);
  }

  @override
  bool updateShouldNotify(ToastContentOpacity oldWidget) =>
      !identical(opacity, oldWidget.opacity) ||
      !identical(fade, oldWidget.fade);
}

/// A look's content: fit to the card's size, dissolved into its new self
/// under a [ToastChangeScope], and faded by the [ToastContentOpacity] above
/// it; with neither above, [child] as is.
class ToastCardContent extends StatelessWidget {
  const new({super.key, this.cutsToWidth = false, required this.child});

  /// Whether the old content of a change is cut at the card's width too, for a
  /// card whose width eases.
  final bool cutsToWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final changes = ToastChangeScope.maybeOf(context) != null;
    final opacity = ToastContentOpacity.maybeOf(context);
    if (!changes && opacity == null) return child;
    // The fit goes inside, so the dissolve reads the card's height from its own
    // size and cuts the old content there.
    Widget content = ToastCardFit(
      // An eased size repaints the fit on every frame; the content's own
      // layer spares its text and buttons.
      child: RepaintBoundary(child: child),
    );
    if (changes) {
      content = ToastContentDissolve(cutsToWidth: cutsToWidth, child: content);
    }
    if (opacity == null) return content;
    return ToastFade(
      opacity: opacity,
      child: _StillWhileHidden(opacity: opacity, child: content),
    );
  }
}

/// Stops the tickers of [child] while [opacity] rests at 0, so a spinner
/// nobody sees asks for no frame; a fade from 0 frees them as it starts, in
/// the build that hands it over.
class _StillWhileHidden extends StatefulWidget {
  const new({required this.opacity, required this.child});

  final Animation<double> opacity;
  final Widget child;

  @override
  State<_StillWhileHidden> createState() => _StillWhileHiddenState();
}

class _StillWhileHiddenState extends State<_StillWhileHidden> {
  late bool _isHidden = _restsAtZero;

  bool get _restsAtZero =>
      widget.opacity.value == 0 && !widget.opacity.isAnimating;

  @override
  void initState() {
    super.initState();
    widget.opacity.addStatusListener(_follow);
  }

  @override
  void didUpdateWidget(_StillWhileHidden oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.opacity, widget.opacity)) return;
    oldWidget.opacity.removeStatusListener(_follow);
    widget.opacity.addStatusListener(_follow);
    _isHidden = _restsAtZero;
  }

  @override
  void dispose() {
    widget.opacity.removeStatusListener(_follow);
    super.dispose();
  }

  void _follow(AnimationStatus _) {
    final isHidden = _restsAtZero;
    if (isHidden != _isHidden) setState(() => _isHidden = isHidden);
  }

  @override
  Widget build(BuildContext context) =>
      TickerMode(enabled: !_isHidden, child: widget.child);
}

/// Lays [child] out at its own size and takes the size it is given, so a
/// pushed-back card takes the newest card's size with no overflow and no new
/// line break; a child larger than the card is cut at the card's edges.
class ToastCardFit extends SingleChildRenderObjectWidget {
  const new({super.key, this.atTop = false, required Widget super.child});

  /// Whether the card sits at a top corner, so [child] keeps to the card's
  /// bottom, the side that peeks past the card in front; else its top.
  final bool atTop;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderCardFit(atTop: atTop, textDirection: Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderCardFit)
        ..atTop = atTop
        ..textDirection = Directionality.of(context);
}

class _RenderCardFit extends RenderShiftedBox {
  new({required bool atTop, required TextDirection textDirection})
    : _atTop = atTop,
      _textDirection = textDirection,
      super(null);

  bool _atTop;
  set atTop(bool value) {
    if (value == _atTop) return;
    _atTop = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  final LayerHandle<ClipRectLayer> _clip = LayerHandle<ClipRectLayer>();

  /// The width the child took the last time the card left it a choice of
  /// size; null before that.
  double? _ownWidth;

  /// Whether the child runs past the size the card takes.
  bool _overflows = false;

  /// The child keeps its own width in a card on its way to another one's, or
  /// at it; else it follows the card's, whose padding may ease.
  BoxConstraints _childConstraints(BoxConstraints constraints) {
    final ownWidth = _ownWidth;
    return constraints.isTight && ownWidth != null && _isCardOffItsWidth
        ? BoxConstraints.tightFor(width: ownWidth)
        : constraints.copyWith(minHeight: 0, maxHeight: double.infinity);
  }

  /// Whether the corner lays the card around this content out at another width
  /// than the card's own; false outside a corner.
  bool get _isCardOffItsWidth {
    for (RenderObject? node = this; node != null; node = node.parent) {
      if (node.parentData case final _CardParentData data) {
        return data.isOffItsWidth;
      }
    }
    return false;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(
      child.getDryLayout(_childConstraints(constraints)),
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_childConstraints(constraints), parentUsesSize: true);
    if (!constraints.isTight) _ownWidth = child.size.width;
    size = constraints.constrain(child.size);
    _overflows =
        child.size.height > size.height || child.size.width > size.width;
    (child.parentData! as BoxParentData).offset = Offset(
      _textDirection == TextDirection.rtl ? size.width - child.size.width : 0,
      _atTop ? size.height - child.size.height : 0,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_overflows) {
      _clip.layer = null;
      super.paint(context, offset);
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
      oldLayer: _clip.layer,
    );
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }
}

/// Lays a swipe [child] out as wide as its corner around a card that may be
/// narrower, and takes the card's own size, so a narrow card follows the
/// finger, closes, and slides off as far as one that fills the corner.
///
/// The card is the [ToastSwipeCard] inside [child]; between the two go only
/// widgets that hand on the constraints and take the size they get back.
class ToastSwipeRoom extends SingleChildRenderObjectWidget {
  const new({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSwipeRoom();
}

class _RenderSwipeRoom extends RenderProxyBox {
  /// The corner's width, from the last layout that left the card a choice.
  double _width = 0;

  /// The width [_RenderSwipeCard] gave its card in this layout.
  double _cardWidth = 0;

  @override
  void performLayout() {
    if (!constraints.hasTightWidth) _width = constraints.maxWidth;
    final child = this.child!
      ..layout(
        constraints.copyWith(maxWidth: math.max(_width, constraints.maxWidth)),
        parentUsesSize: true,
      );
    size = constraints.constrain(Size(_cardWidth, child.size.height));
  }
}

/// The card inside a [ToastSwipeRoom], at the start of the room's box.
class ToastSwipeCard extends SingleChildRenderObjectWidget {
  const new({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSwipeCard();
}

class _RenderSwipeCard extends RenderProxyBox {
  _RenderSwipeRoom get _room {
    var ancestor = parent;
    while (ancestor is! _RenderSwipeRoom) {
      ancestor = ancestor!.parent;
    }
    return ancestor;
  }

  @override
  void performLayout() {
    // The room widens only the greatest width, so a tight height tells a card
    // held at one size, whose width is the least one.
    final child = this.child!
      ..layout(
        constraints.hasTightHeight
            ? constraints.copyWith(maxWidth: constraints.minWidth)
            : constraints,
        parentUsesSize: true,
      );
    _room._cardWidth = child.size.width;
    size = Size(constraints.maxWidth, child.size.height);
  }
}

/// Where a card sits on its corner's timeline, measured from the screen
/// edge: its far edge, its scale, and its size before the scale.
final class _Pose {
  const new({required this.far, required this.scale, required this.size});

  final double far;
  final double scale;
  final Size size;

  /// Its edge toward the screen edge.
  double get near => far - scale * size.height;

  /// This pose as a corner that was [before] wide and now is [after] shows
  /// it: a card as wide as the corner stays so, and none is wider.
  _Pose inCorner({required double before, required double after}) => _Pose(
    far: far,
    scale: scale,
    size: Size(
      size.width >= before ? after : math.min(size.width, after),
      size.height,
    ),
  );

  bool isAt(_Pose other) =>
      far == other.far && scale == other.scale && size == other.size;

  _Pose lerpTo(_Pose end, double t) => _Pose(
    far: lerpDouble(far, end.far, t)!,
    scale: lerpDouble(scale, end.scale, t)!,
    // `Size.lerp` rounds even between equal sizes, which would lay a card
    // that keeps its size out again.
    size: Size(
      lerpDouble(size.width, end.size.width, t)!,
      lerpDouble(size.height, end.size.height, t)!,
    ),
  );
}

/// Hands one card's place in its stack to the corner that lays it out.
class _CardPlace extends ParentDataWidget<_CardParentData> {
  const new({
    required this.depth,
    required this.expanded,
    required this.leaving,
    required this.evicting,
    required this.outermost,
    required this.entries,
    required this.peek,
    required super.child,
  });

  final int depth;
  final bool expanded;
  final bool leaving;
  final bool evicting;
  final bool outermost;

  /// How many times the card has entered again; one more starts it from the
  /// pose of a card that joins.
  final int entries;

  /// How far the card shows past the card in front of it once pushed back,
  /// in logical px.
  final double peek;

  @override
  void applyParentData(RenderObject renderObject) {
    final data = renderObject.parentData! as _CardParentData;
    if (data.depth == depth &&
        data.expanded == expanded &&
        data.leaving == leaving &&
        data.evicting == evicting &&
        data.outermost == outermost &&
        data.entries == entries &&
        data.peek == peek) {
      return;
    }
    if (data.entries != entries) data.isEntering = true;
    data
      ..depth = depth
      ..expanded = expanded
      ..leaving = leaving
      ..evicting = evicting
      ..outermost = outermost
      ..entries = entries
      ..peek = peek;
    renderObject.parent?.markNeedsLayout();
  }

  @override
  Type get debugTypicalAncestorWidgetClass => _CornerLayout;
}

class _CardParentData extends ContainerBoxParentData<RenderBox> {
  int depth = 0;
  bool expanded = false;
  bool leaving = false;
  bool evicting = false;
  bool outermost = false;
  int entries = 0;
  double peek = 0;

  /// Whether the card entered again since the latest layout.
  bool isEntering = false;

  /// The card's own size, from the latest layout at it.
  Size natural = Size.zero;

  /// Whether the card is laid out at another width than its own.
  bool isOffItsWidth = false;

  /// Where the current ease starts; null until the card's first layout.
  _Pose? from;

  /// Where the current ease ends; null until the card's first layout.
  _Pose? rest;

  /// Where the card sits as last painted.
  _Pose now = const _Pose(far: 0, scale: 1, size: Size.zero);

  /// Scales and places the card in its corner, as last painted.
  Matrix4 transform = Matrix4.identity();

  final LayerHandle<TransformLayer> layer = LayerHandle<TransformLayer>();

  /// Whether the card takes a place in the stack, the overflow included,
  /// rather than leaving on its own.
  bool get isStacked => !leaving || evicting;
}

/// Hears the pointer of a device come onto a corner or leave it.
typedef _AreaHover = void Function({required int device, required bool inside});

/// Lays one corner's cards out from the screen edge, oldest first in
/// [children], the newest nearest the edge and painted last.
class _CornerLayout extends MultiChildRenderObjectWidget {
  const new({
    required this.atTop,
    required this.side,
    required this.gap,
    required this.progress,
    required this.generation,
    required this.contentChanges,
    this.onSizeChanged,
    this.onHover,
    this.onRestHeight,
    super.children,
  });

  /// Whether the corner anchors to the top screen edge.
  final bool atTop;

  /// Where a card narrower than the corner sits across it: -1 left,
  /// 0 center, 1 right.
  final double side;

  /// The gap between two whole cards of an expanded corner, in logical px.
  final double gap;

  /// The corner's timeline, 0 at a start and 1 at rest.
  final Animation<double> progress;

  /// Counts the timeline's starts for a new order or shape: each card eases
  /// from where one finds it.
  final int generation;

  /// Counts the content changes: the layout after one measures every card.
  final int contentChanges;

  /// Restarts [progress] from 0; runs in the layout that finds a content
  /// change gave a card a new size with no run left to take it.
  final VoidCallback? onSizeChanged;

  /// Runs as the pointer comes onto the corner's hover area and leaves it.
  final _AreaHover? onHover;

  /// Takes the collapsed corner's height at rest, after each layout.
  final ValueChanged<double>? onRestHeight;

  @override
  _RenderCorner createRenderObject(BuildContext context) => _RenderCorner(
    atTop: atTop,
    side: side,
    gap: gap,
    progress: progress,
    generation: generation,
    contentChanges: contentChanges,
    onSizeChanged: onSizeChanged,
    onHover: onHover,
    onRestHeight: onRestHeight,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderCorner renderObject) {
    renderObject
      ..generation = generation
      ..contentChanges = contentChanges
      ..onSizeChanged = onSizeChanged
      ..onHover = onHover
      ..onRestHeight = onRestHeight
      ..progress = progress
      ..atTop = atTop
      ..side = side
      ..gap = gap;
  }
}

/// Places each card by one scale and move on the corner's timeline.
///
/// The newest sits whole at the screen edge, on the corner's side. Collapsed,
/// each older card is scaled down per depth about the newest one's center
/// line, at the newest card's size, and shows its own peek past the card in
/// front of it; the overflow shows no peek. Expanded, every card sits whole at
/// its own size, one gap apart.
///
/// A timeline tick only repaints: the scale and move are paint transforms,
/// and the box holds the space of every card's start and rest. A card lays
/// out again only when the cards change, or while its size eases between its
/// own and the newest card's.
class _RenderCorner extends RenderBox
    with ContainerRenderObjectMixin<RenderBox, _CardParentData>
    implements MouseTrackerAnnotation {
  new({
    required bool atTop,
    required double side,
    required double gap,
    required Animation<double> progress,
    required int generation,
    required int contentChanges,
    required this.onSizeChanged,
    required this.onHover,
    required this.onRestHeight,
  }) : _atTop = atTop,
       _side = side,
       _gap = gap,
       _progress = progress,
       _generation = generation,
       _contentChanges = contentChanges;

  /// How much smaller each older card is than the one in front of it.
  static const double _scalePerDepth = 0.1;

  /// The least height the outermost older card takes a tap across, in
  /// logical px, the WCAG 2.5.8 minimum target; past its peek it reaches it
  /// by a clear band on its side away from the screen edge.
  static const double _leastTapTarget = 24;

  bool _atTop;
  set atTop(bool value) {
    if (value == _atTop) return;
    _atTop = value;
    markNeedsLayout();
  }

  double _side;
  set side(double value) {
    if (value == _side) return;
    _side = value;
    markNeedsLayout();
  }

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  Animation<double> _progress;
  set progress(Animation<double> value) {
    if (identical(value, _progress)) return;
    if (attached) {
      _progress.removeListener(_tick);
      value.addListener(_tick);
    }
    _progress = value;
    markNeedsLayout();
  }

  int _generation;

  /// Starts a new ease for every card from where it sits now.
  set generation(int value) {
    if (value == _generation) return;
    _generation = value;
    _ease.restart();
    _easeFromNow();
    _needsMeasure = true;
    markNeedsLayout();
  }

  int _contentChanges;
  set contentChanges(int value) {
    if (value == _contentChanges) return;
    _contentChanges = value;
    _easesSizes = true;
    _needsMeasure = true;
    markNeedsLayout();
  }

  VoidCallback? onSizeChanged;

  _AreaHover? onHover;

  ValueChanged<double>? onRestHeight;

  @override
  PointerEnterEventListener get onEnter =>
      (event) => onHover?.call(device: event.device, inside: true);

  @override
  PointerExitEventListener get onExit =>
      (event) => onHover?.call(device: event.device, inside: false);

  @override
  MouseCursor get cursor => MouseCursor.defer;

  @override
  bool get validForMouseTracker => attached;

  final ToastMovingEase _ease = ToastMovingEase();

  /// Whether a content change waits for the layout that finds its size.
  bool _easesSizes = false;

  /// Whether this layout restarts the timeline, whose first tick then asks
  /// for no other one.
  bool _isRestarting = false;

  void _easeFromNow() {
    for (final child in _cards) {
      final data = _dataOf(child);
      if (data.from != null) data.from = data.now;
    }
  }

  /// Whether the next layout measures every card's own size first.
  bool _needsMeasure = true;

  /// The corner's width the cards were last measured in.
  double? _measuredWidth;

  /// Whether a card's size eases this timeline, so each tick lays it out.
  bool _extentMoves = false;

  /// The timeline's progress the transforms were last set for.
  double? _settledAt;

  /// Whether a card left with no exit since the latest layout.
  bool _droppedAtOnce = false;

  /// The outermost older card whose tap band runs past its peek, if any.
  RenderBox? _bandCard;

  /// That band, in this box's coordinates.
  Rect _band = Rect.zero;

  /// The front card the latest layout found, which enters by sliding in.
  RenderBox? _front;

  List<RenderBox> get _cards => [
    for (var child = firstChild; child != null; child = childAfter(child))
      child,
  ];

  static _CardParentData _dataOf(RenderBox child) =>
      child.parentData! as _CardParentData;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _CardParentData) {
      child.parentData = _CardParentData();
    }
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _progress.addListener(_tick);
  }

  @override
  void detach() {
    _progress.removeListener(_tick);
    super.detach();
  }

  @override
  void insert(RenderBox child, {RenderBox? after}) {
    _needsMeasure = true;
    super.insert(child, after: after);
  }

  @override
  void remove(RenderBox child) {
    // A card that ran its exit leaves marked leaving; any other drops at
    // once.
    if (!_dataOf(child).leaving) _droppedAtOnce = true;
    _needsMeasure = true;
    super.remove(child);
  }

  @override
  void move(RenderBox child, {RenderBox? after}) {
    _needsMeasure = true;
    super.move(child, after: after);
  }

  /// Follows the timeline: a repaint, or a layout while a card's size
  /// eases and once the timeline lands, when the box takes its rest size.
  void _tick() {
    if (_isRestarting) return;
    if (_extentMoves || _progress.value >= 1) {
      markNeedsLayout();
      markNeedsSemanticsUpdate();
    } else {
      // The semantics rects follow the paint transforms.
      markNeedsPaint();
      markNeedsSemanticsUpdate();
    }
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final cards = _cards;
    final before = _measuredWidth;
    if (before != null && before != width) _fitPoses(cards, before, width);
    if (_needsMeasure || width != before) _measure(cards, width);
    if (_easesSizes) _easeNewSizes(cards);
    final t = _ease.advance(_progress.value);
    // A card laid out at its own size may come out at a new one, which
    // moves every rest; one more pass takes it in.
    for (var pass = 0; pass < 2; pass++) {
      final rests = _restsOf(cards);
      if (_droppedAtOnce) _closeGapsAtOnce(cards, rests);
      for (final card in cards) {
        final data = _dataOf(card);
        final rest = rests[card]!;
        // A card that entered again joins anew only as the front one; pushed
        // back in the same frame, it eases from where it sits.
        if (data.isEntering && identical(card, _front)) data.from = null;
        data
          ..isEntering = false
          ..from ??= _entryOf(card, rest)
          ..rest = rest;
      }
      if (!_layOut(cards, width, t)) break;
    }
    _extentMoves =
        t < 1 &&
        cards.any((card) {
          final data = _dataOf(card);
          return data.from!.size != data.rest!.size;
        });
    size = constraints.constrain(Size(width, _heightOf(cards, t)));
    _backToFront = _orderBackToFront(cards);
    _settle(t);
    _reportRestHeight(cards);
  }

  /// Reports the front card's height and each older one's peek, which no
  /// ease and no open stack changes; nothing while every card leaves, so a
  /// corner on its way out keeps its place.
  void _reportRestHeight(List<RenderBox> cards) {
    var height = 0.0;
    for (final card in cards) {
      final data = _dataOf(card);
      if (data.leaving) continue;
      height += data.depth == 0 ? data.natural.height : data.peek;
    }
    if (height > 0) onRestHeight?.call(height);
  }

  /// Eases each card on from where it is when the content that changed moves
  /// where a card rests; a timeline that starts in this frame anyway takes the
  /// new rests.
  void _easeNewSizes(List<RenderBox> cards) {
    _easesSizes = false;
    if (_progress.value == 0) return;
    final rests = _restsOf(cards);
    final moves = cards.any((card) {
      final last = _dataOf(card).rest;
      return last != null && !last.isAt(rests[card]!);
    });
    if (!moves) return;
    _easeFromNow();
    if (_ease.retarget(_progress.value)) return;
    _isRestarting = true;
    onSizeChanged?.call();
    _isRestarting = false;
  }

  /// Brings the poses the running ease reads to the corner's new width at
  /// once, so no card on its way passes the corner.
  static void _fitPoses(List<RenderBox> cards, double before, double after) {
    for (final card in cards) {
      final data = _dataOf(card);
      data
        ..from = data.from?.inCorner(before: before, after: after)
        ..rest = data.rest?.inCorner(before: before, after: after)
        ..now = data.now.inCorner(before: before, after: after);
    }
  }

  /// Lays every card out at its own size, within the corner's [width], and
  /// keeps that size.
  void _measure(List<RenderBox> cards, double width) {
    _needsMeasure = false;
    _measuredWidth = width;
    for (final card in cards) {
      card.layout(BoxConstraints(maxWidth: width), parentUsesSize: true);
      _dataOf(card).natural = card.size;
    }
  }

  /// Lays each card out at its size for [t] and returns whether a card laid
  /// out at its own size came out at a new one.
  bool _layOut(List<RenderBox> cards, double width, double t) {
    var changed = false;
    for (final card in cards) {
      final data = _dataOf(card);
      final eased = data.from!.lerpTo(data.rest!, t).size;
      data.isOffItsWidth = eased.width != data.natural.width;
      if (eased != data.natural) {
        card.layout(BoxConstraints.tight(eased));
        continue;
      }
      card.layout(BoxConstraints(maxWidth: width), parentUsesSize: true);
      if (card.size == data.natural) continue;
      data.natural = card.size;
      changed = true;
    }
    return changed;
  }

  /// Orders cards from the screen edge out; a card leaving from behind sits
  /// behind the card that took its depth.
  static int _byDepth(RenderBox a, RenderBox b) {
    final (first, second) = (_dataOf(a), _dataOf(b));
    final byDepth = first.depth.compareTo(second.depth);
    if (byDepth != 0) return byDepth;
    return (first.evicting ? 1 : 0).compareTo(second.evicting ? 1 : 0);
  }

  /// The cards in paint order, the deepest first and the newest last, so a
  /// card leaving from behind paints and takes a hit behind the card that
  /// took its depth; set by each layout, the only time a depth changes.
  List<RenderBox> _backToFront = const [];

  static List<RenderBox> _orderBackToFront(List<RenderBox> cards) {
    final position = {for (final (i, card) in cards.indexed) card: i};
    return [...cards]..sort((a, b) {
      final order = _byDepth(b, a);
      return order != 0 ? order : position[a]!.compareTo(position[b]!);
    });
  }

  /// Where each card rests: the stacked ones from the screen edge out, the
  /// leaving ones where their exit ends.
  Map<RenderBox, _Pose> _restsOf(List<RenderBox> cards) {
    final stacked = [
      for (final card in cards)
        if (_dataOf(card).isStacked) card,
    ]..sort(_byDepth);
    final front = stacked.firstOrNull;
    _front = front;
    final frontSize = front == null ? Size.zero : _dataOf(front).natural;
    final staysAsDrawn = _leavesNarrow(cards);
    final rests = <RenderBox, _Pose>{};
    var far = 0.0;
    for (final (index, card) in stacked.indexed) {
      final data = _dataOf(card);
      final rest = staysAsDrawn
          ? data.from ?? data.now
          : _restAt(index, data, frontSize, far);
      rests[card] = rest;
      far = rest.far;
    }
    for (final card in cards) {
      rests[card] ??= _exitOf(_dataOf(card));
    }
    return rests;
  }

  /// Whether every card leaves a corner that has drawn one narrower than
  /// itself: with no card left in front to take a size from, one that leaves
  /// from behind would otherwise spread to its own.
  bool _leavesNarrow(List<RenderBox> cards) {
    final width = _measuredWidth!;
    return cards.every((card) => _dataOf(card).leaving) &&
        cards.any((card) {
          final data = _dataOf(card);
          final drawn = (data.from ?? data.now).size;
          // A card that joined and left in one frame has drawn nothing.
          return drawn != Size.zero &&
              (data.natural.width < width || drawn.width < width);
        });
  }

  /// Moves each whole card of an expanded corner by the space a card that
  /// dropped at once freed, so the card under the pointer stays under it
  /// and the stack keeps its hover; its other changes still ease.
  void _closeGapsAtOnce(List<RenderBox> cards, Map<RenderBox, _Pose> rests) {
    _droppedAtOnce = false;
    for (final card in cards) {
      final data = _dataOf(card);
      final from = data.from;
      final last = data.rest;
      if (!data.expanded || from == null || last == null) continue;
      data.from = _Pose(
        far: from.far + rests[card]!.far - last.far,
        scale: from.scale,
        size: from.size,
      );
    }
  }

  /// The rest of the card [index] steps from the newest, whose own size is
  /// [front]; the far edge of the card before it lies [far] from the screen
  /// edge.
  _Pose _restAt(int index, _CardParentData data, Size front, double far) {
    final own = data.natural;
    if (index == 0) return _Pose(far: own.height, scale: 1, size: own);
    if (data.expanded) {
      return _Pose(far: far + _gap + own.height, scale: 1, size: own);
    }
    return _Pose(
      far: far + (data.evicting ? 0 : data.peek),
      scale: 1 - _scalePerDepth * data.depth,
      size: front,
    );
  }

  /// Where a leaving card's exit ends: the front one of a collapsed corner
  /// past the screen edge, any other where it is.
  _Pose _exitOf(_CardParentData data) {
    final start = data.from ?? data.now;
    if (data.depth > 0 || data.expanded) return start;
    return _Pose(far: 0, scale: start.scale, size: start.size);
  }

  /// Where a card that has just joined starts: the front one past the
  /// screen edge, to slide in, any other at its rest.
  _Pose _entryOf(RenderBox card, _Pose rest) => identical(card, _front)
      ? _Pose(far: 0, scale: rest.scale, size: rest.size)
      : rest;

  /// The corner's height: the farthest card edge of every start and rest
  /// while the timeline runs, else of every rest, or the outermost older
  /// card's tap band past it.
  double _heightOf(List<RenderBox> cards, double t) {
    var height = 0.0;
    _bandCard = null;
    for (final card in cards) {
      final data = _dataOf(card);
      final rest = data.rest!;
      final far = t < 1 ? math.max(data.from!.far, rest.far) : rest.far;
      height = math.max(height, far);
      final band = _leastTapTarget - data.peek;
      if (!data.outermost || data.expanded || data.leaving || band <= 0) {
        continue;
      }
      _bandCard = card;
      height = math.max(height, far + band);
    }
    return height;
  }

  /// Sets every card's pose and transform for [t] of the ease, and the tap
  /// band.
  void _settle(double t) {
    _settledAt = _progress.value;
    for (final card in _cards) {
      final data = _dataOf(card);
      final pose = data.now = data.from!.lerpTo(data.rest!, t);
      final width = pose.size.width;
      final left =
          (size.width - width) * (_side + 1) / 2 + width * (1 - pose.scale) / 2;
      final top = _atTop ? pose.near : size.height - pose.far;
      data.transform = Matrix4.diagonal3Values(pose.scale, pose.scale, 1)
        ..setTranslationRaw(left, top, 0);
      if (!identical(card, _bandCard)) continue;
      final band = _leastTapTarget - data.peek;
      final right = left + width * pose.scale;
      _band = _atTop
          ? Rect.fromLTRB(left, pose.far, right, pose.far + band)
          : Rect.fromLTRB(left, top - band, right, top);
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final progress = _progress.value;
    if (progress != _settledAt) _settle(_ease.advance(progress));
    for (final card in _backToFront) {
      final data = _dataOf(card);
      data.layer.layer = context.pushTransform(
        needsCompositing,
        offset,
        data.transform,
        (context, offset) => context.paintChild(card, offset),
        oldLayer: data.layer.layer,
      );
    }
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) =>
      transform.multiply(_dataOf(child).transform);

  /// Takes the pointer's hover across an open stack's whole area, and a tap on
  /// its cards alone: beside them it passes on.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTest(result, position: position)) return true;
    if (_openArea.contains(position)) {
      result.add(BoxHitTestEntry(this, position));
    }
    return false;
  }

  /// The box around the drawn cards of an open stack; empty while collapsed.
  Rect get _openArea {
    Rect? area;
    for (final card in _cards) {
      final data = _dataOf(card);
      if (data.leaving || !data.expanded) continue;
      final drawn = MatrixUtils.transformRect(
        data.transform,
        Offset.zero & data.now.size,
      );
      area = area?.expandToInclude(drawn) ?? drawn;
    }
    return area ?? Rect.zero;
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final card in _backToFront.reversed) {
      if (_hitCard(result, card, position, inBand: false)) return true;
    }
    final band = _bandCard;
    if (band == null || !_band.contains(position)) return false;
    return _hitCard(result, band, position, inBand: true);
  }

  /// Hits [card] through its transform; [inBand] takes a hit on its tap
  /// band as one on its edge.
  bool _hitCard(
    BoxHitTestResult result,
    RenderBox card,
    Offset position, {
    required bool inBand,
  }) => result.addWithPaintTransform(
    transform: _dataOf(card).transform,
    position: position,
    hitTest: (result, local) => card.hitTest(
      result,
      position: inBand
          ? Offset(local.dx, local.dy.clamp(0, card.size.height - 1))
          : local,
    ),
  );

  @override
  void dispose() {
    for (final card in _cards) {
      _dataOf(card).layer.layer = null;
    }
    super.dispose();
  }
}

/// Fades [child] by [opacity], painting it straight through, with no layer
/// of its own, while fully opaque, so a notice at rest costs no layer.
///
/// Its child stays in the semantics tree whatever the opacity.
class ToastFade extends SingleChildRenderObjectWidget {
  const new({super.key, required this.opacity, required Widget super.child});

  final Animation<double> opacity;

  @override
  RenderToastFade createRenderObject(BuildContext context) =>
      RenderToastFade(opacity);

  @override
  void updateRenderObject(BuildContext context, RenderToastFade renderObject) =>
      renderObject.opacity = opacity;
}

/// The render object of [ToastFade].
class RenderToastFade extends RenderProxyBox {
  new(this._opacity) : _alpha = _alphaOf(_opacity);

  Animation<double> _opacity;
  set opacity(Animation<double> value) {
    if (identical(value, _opacity)) return;
    if (attached) {
      _opacity.removeListener(_follow);
      value.addListener(_follow);
    }
    _opacity = value;
    _follow();
  }

  /// The opacity as a paint alpha, 0 to 255.
  int _alpha;

  final LayerHandle<OpacityLayer> _layer = LayerHandle<OpacityLayer>();

  static int _alphaOf(Animation<double> opacity) =>
      Color.getAlphaFromOpacity(opacity.value.clamp(0, 1));

  /// Composites only while it pushes its own layer, partly transparent, so
  /// a clip above it becomes a layer that clips that layer too.
  @override
  bool get alwaysNeedsCompositing =>
      child != null && _alpha > 0 && _alpha < 255;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _opacity.addListener(_follow);
    _follow();
  }

  @override
  void detach() {
    _opacity.removeListener(_follow);
    super.detach();
  }

  void _follow() {
    final composited = alwaysNeedsCompositing;
    final alpha = _alphaOf(_opacity);
    if (alpha == _alpha) return;
    _alpha = alpha;
    if (composited != alwaysNeedsCompositing) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_alpha == 0 || _alpha == 255) {
      _layer.layer = null;
      if (_alpha == 255) super.paint(context, offset);
      return;
    }
    _layer.layer = context.pushOpacity(
      offset,
      _alpha,
      super.paint,
      oldLayer: _layer.layer,
    );
  }

  @override
  void dispose() {
    _layer.layer = null;
    super.dispose();
  }
}

/// The product of two opacities, one fade from both.
class _Product extends CompoundAnimation<double> {
  new(Animation<double> first, Animation<double> next)
    : super(first: first, next: next);

  @override
  double get value => first.value * next.value;
}

/// Takes a pointer on its whole card so the stack keeps hover and holds a
/// tap as inside; while [backOnly], it never passes one to its child.
class _SlotHit extends SingleChildRenderObjectWidget {
  const new({required this.backOnly, required Widget super.child});

  final bool backOnly;

  @override
  _RenderSlotHit createRenderObject(BuildContext context) =>
      _RenderSlotHit(backOnly: backOnly);

  @override
  void updateRenderObject(BuildContext context, _RenderSlotHit renderObject) =>
      renderObject.backOnly = backOnly;
}

class _RenderSlotHit extends RenderProxyBox {
  new({required this.backOnly});

  bool backOnly;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    if (!backOnly) hitTestChildren(result, position: position);
    result.add(BoxHitTestEntry(this, position));
    return true;
  }
}
