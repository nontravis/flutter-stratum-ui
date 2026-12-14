import 'dart:async' show scheduleMicrotask;
import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/rendering.dart'
    show
        BoxHitTestEntry,
        BoxHitTestResult,
        BoxParentData,
        ClipRectLayer,
        LayerHandle,
        OpacityLayer,
        PaintingContext,
        PipelineOwner,
        RenderProxyBox,
        RenderShiftedBox;
import 'package:flutter/scheduler.dart' show SchedulerBinding;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/stack_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/feedback_accent/stratum_feedback_accent.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_surface_colors.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:toastification/toastification.dart' show ToastificationItem;

/// One float corner's peek stack: its open notices in show order, and why
/// it shows every notice whole.
///
/// The stack expands while the pointer rests on a notice of it, while focus
/// sits inside one, or after a tap on a sliver pins it; a pinned stack stays
/// expanded until [collapse], and a stack that empties never stays expanded.
/// Public for the host, but no barrel exports it.
final class ToastFloatStack extends ChangeNotifier {
  new({required this.onExpandedChanged});

  /// Runs each time [expanded] flips, so the host pauses or resumes every
  /// notice's close timer.
  final ValueChanged<bool> onExpandedChanged;

  final List<ToastificationItem> _notices = [];
  final Set<ToastificationItem> _hovered = {};
  final Set<ToastificationItem> _focused = {};

  /// Notices that left while the pointer rested on them: each holds the
  /// stack expanded until the pointer reaches the notice now under it, so a
  /// mouse close never collapses a stack the pointer still rests on.
  final Set<ToastificationItem> _hoverLeft = {};

  /// The notices of the close being notified that run no exit motion.
  final Set<ToastificationItem> _closedAtOnce = {};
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

  /// How far [notice] sits from the newest, 0 for the newest; null once it
  /// left the stack.
  int? depthOf(ToastificationItem notice) {
    final index = _notices.indexOf(notice);
    return index < 0 ? null : _notices.length - 1 - index;
  }

  /// Adds [notice] as the newest.
  void add(ToastificationItem notice) {
    _notices.add(notice);
    notifyListeners();
  }

  /// Drops [notice] and every reason it held the stack expanded; a hover
  /// it held lasts until the frame after, once the pointer has entered the
  /// notice now under it. [atOnce] closes it with no exit motion.
  void remove(ToastificationItem notice, {bool atOnce = false}) {
    if (_disposed || !_notices.remove(notice)) return;
    if (_hovered.remove(notice)) _holdHoverPastFrame(notice);
    _focused.remove(notice);
    if (_notices.isEmpty) {
      _pinned = false;
      _hoverLeft.clear();
    }
    if (atOnce) _closedAtOnce.add(notice);
    _update();
    _closedAtOnce.remove(notice);
  }

  /// Records whether the pointer rests on [notice].
  void hover(ToastificationItem notice, {required bool inside}) =>
      _mark(_hovered, notice, inside: inside);

  /// Records whether focus sits inside [notice].
  void focus(ToastificationItem notice, {required bool inside}) =>
      _mark(_focused, notice, inside: inside);

  /// Expands the stack until [collapse], whatever the pointer and focus do.
  void pin() {
    if (_disposed) return;
    _pinned = true;
    _update();
  }

  /// Collapses the stack and forgets every reason it was expanded.
  void collapse() {
    if (_disposed) return;
    _pinned = false;
    _hovered.clear();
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

  /// Keeps [notice]'s hover past the next frame's pointer update, which
  /// runs in a post-frame callback and enters whatever now lies under the
  /// pointer, then drops it.
  void _holdHoverPastFrame(ToastificationItem notice) {
    _hoverLeft.add(notice);
    SchedulerBinding.instance
      ..addPostFrameCallback(
        (_) => scheduleMicrotask(() {
          if (_disposed || !_hoverLeft.remove(notice)) return;
          _update();
        }),
      )
      ..ensureVisualUpdate();
  }

  void _mark(
    Set<ToastificationItem> reasons,
    ToastificationItem notice, {
    required bool inside,
  }) {
    if (_disposed || !_notices.contains(notice)) return;
    if (inside) {
      reasons.add(notice);
    } else {
      reasons.remove(notice);
    }
    _update();
  }

  void _update() {
    final expanded =
        _pinned ||
        _hovered.isNotEmpty ||
        _focused.isNotEmpty ||
        _hoverLeft.isNotEmpty;
    if (expanded != _expanded) {
      _expanded = expanded;
      onExpandedChanged(expanded);
    }
    notifyListeners();
  }
}

/// One float corner's notices, laid out by this one widget on one timeline:
/// each change of [stack] eases every notice from where it is to its new
/// place together, on `Curves.easeInOutSine` over [duration].
///
/// A notice enters by growing from nothing and fading in at the screen
/// edge, and leaves by the reverse, while its slot stays mounted; a notice
/// that leaves as a sliver, or closes at once, drops at once.
class ToastFloatCorner extends StatefulWidget {
  const new({
    super.key,
    required this.stack,
    required this.atTop,
    required this.duration,
    required this.viewOf,
    required this.onEmptied,
  });

  final ToastFloatStack stack;

  /// Whether the corner anchors to the top screen edge.
  final bool atTop;

  /// The time of each change, zero under reduced motion.
  final Duration duration;

  /// The view of a notice of [stack], built once when it joins the corner
  /// and kept until it has left.
  final Widget Function(ToastificationItem notice) viewOf;

  /// Runs after the frame in which the corner's last notice has left.
  final VoidCallback onEmptied;

  @override
  State<ToastFloatCorner> createState() => _ToastFloatCornerState();
}

class _ToastFloatCornerState extends State<ToastFloatCorner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(
    vsync: this,
    value: 1,
  )..addStatusListener(_settled);
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _motion,
    curve: Curves.easeInOutSine,
  );

  /// Every notice the corner draws, oldest first, leaving ones included.
  final List<_CornerEntry> _entries = [];

  /// Counts the timeline's starts: each slot's extent eases from where a
  /// start finds it.
  int _generation = 0;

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
    if (identical(oldWidget.stack, widget.stack)) return;
    oldWidget.stack.removeListener(_follow);
    widget.stack.addListener(_follow);
  }

  @override
  void dispose() {
    widget.stack.removeListener(_follow);
    _curve.dispose();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ToastStackColumn(
    atTop: widget.atTop,
    children: [
      for (final entry in _entries)
        _SlotPose(
          key: ObjectKey(entry.item),
          whole: entry.whole,
          present: entry.present,
          progress: _curve,
          generation: _generation,
          depth: entry.depth,
          expanded: entry.expanded,
          outermost: entry.outermost,
          leaving: entry.leaving,
          child: entry.view,
        ),
    ],
  );

  void _follow() {
    _resync();
    setState(() {});
  }

  /// Reads [ToastFloatCorner.stack] and eases every notice from where it
  /// is to where its place puts it, restarting the one timeline.
  void _resync() {
    final stack = widget.stack;
    final live = stack.notices;
    for (final entry in _entries) {
      if (entry.leaving || live.contains(entry.item)) continue;
      entry.leave(atOnce: entry.isSliver || stack.closesAtOnce(entry.item));
    }
    _entries.removeWhere((entry) => entry.gone);
    for (final item in live) {
      if (_entries.any((entry) => identical(entry.item, item))) continue;
      _entries.add(_CornerEntry(item, widget.viewOf(item)));
    }
    var moves = false;
    for (final entry in _entries) {
      if (!entry.leaving) entry.place(stack);
      moves = entry.aim(_curve) || moves;
    }
    if (moves) {
      _generation++;
      _motion
        ..duration = widget.duration
        ..forward(from: 0);
    }
    if (_entries.isEmpty) _reportEmpty();
  }

  /// Drops the notices that have left once the timeline settles.
  void _settled(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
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

/// One notice of a [ToastFloatCorner]: its place in the stack and its three
/// poses, each easing on the corner's timeline from where the last change
/// left it.
final class _CornerEntry {
  new(this.item, this.view);

  final ToastificationItem item;
  final Widget view;

  int depth = 0;
  bool expanded = false;
  bool outermost = false;

  /// Whether the notice has left its stack and runs its exit.
  bool leaving = false;

  /// Whether the notice has left with no exit to run.
  bool gone = false;

  /// Whether the notice has taken its first place.
  bool _placed = false;

  /// How whole the notice shows: 0 a sliver, 1 whole.
  Animation<double> whole = const AlwaysStoppedAnimation(1);

  /// How much of one gap it keeps from the newer notice: 0 flush, 1 a gap.
  Animation<double> spacing = const AlwaysStoppedAnimation(0);

  /// How far it has entered: 0 absent, 1 in place.
  Animation<double> present = const AlwaysStoppedAnimation(0);

  bool get isSliver => depth > 0 && !expanded;

  double get _wholeEnd => isSliver ? 0 : 1;
  double get _spacingEnd => depth > 0 && expanded ? 1 : 0;
  double get _presentEnd => leaving ? 0 : 1;

  /// Takes the notice's place from [stack], which still holds it; on its
  /// first place it takes that pose at once and only enters.
  void place(ToastFloatStack stack) {
    depth = stack.depthOf(item)!;
    expanded = stack.expanded;
    outermost = depth > 0 && depth == stack.length - 1;
    if (_placed) return;
    _placed = true;
    whole = AlwaysStoppedAnimation(_wholeEnd);
    spacing = AlwaysStoppedAnimation(_spacingEnd);
  }

  /// Marks the notice left: it runs its exit, or drops at once.
  void leave({required bool atOnce}) {
    leaving = true;
    gone = atOnce;
  }

  /// Eases every pose from its value now to its end, on [curve], and
  /// returns whether any pose moves.
  bool aim(Animation<double> curve) {
    final moves =
        whole.value != _wholeEnd ||
        spacing.value != _spacingEnd ||
        present.value != _presentEnd;
    whole = _ease(curve, whole.value, _wholeEnd);
    spacing = _ease(curve, spacing.value, _spacingEnd);
    present = _ease(curve, present.value, _presentEnd);
    return moves;
  }

  static Animation<double> _ease(
    Animation<double> curve,
    double from,
    double to,
  ) => from == to
      ? AlwaysStoppedAnimation(to)
      : curve.drive(Tween(begin: from, end: to));
}

/// Hands one notice's place and poses to its [ToastStackSlot].
class _SlotPose extends InheritedWidget {
  const new({
    super.key,
    required this.whole,
    required this.present,
    required this.progress,
    required this.generation,
    required this.depth,
    required this.expanded,
    required this.outermost,
    required this.leaving,
    required super.child,
  });

  /// How whole the look shows, which fades it against its sliver.
  final Animation<double> whole;

  /// How far the notice has entered, which fades it in and out.
  final Animation<double> present;

  /// The corner's timeline, 0 at a start and 1 at rest.
  final Animation<double> progress;
  final int generation;
  final int depth;
  final bool expanded;
  final bool outermost;
  final bool leaving;

  bool get isSliver => depth > 0 && !expanded;

  static _SlotPose of(BuildContext context) {
    final pose = context.dependOnInheritedWidgetOfExactType<_SlotPose>();
    assert(pose != null, 'a ToastStackSlot builds only in a ToastFloatCorner');
    return pose!;
  }

  @override
  bool updateShouldNotify(_SlotPose oldWidget) =>
      whole != oldWidget.whole ||
      present != oldWidget.present ||
      generation != oldWidget.generation ||
      depth != oldWidget.depth ||
      expanded != oldWidget.expanded ||
      outermost != oldWidget.outermost ||
      leaving != oldWidget.leaving;
}

/// Lays a corner's notices flush from the screen edge, oldest first in
/// [children], the newest nearest the edge and painted last, over the
/// shadows of the older ones.
class ToastStackColumn extends StatelessWidget {
  const new({super.key, required this.atTop, required this.children});

  /// Whether the stack anchors to the top screen edge.
  final bool atTop;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ColumnLayout(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    verticalDirection: atTop ? VerticalDirection.up : VerticalDirection.down,
    children: children,
  );
}

/// One float notice in its corner's peek stack: whole when it is the
/// newest or the stack is expanded, else a sliver on the side away from
/// the screen edge, its look kept mounted but hidden under it.
///
/// Hover and focus inside it expand the stack, a tap on its sliver pins the
/// stack expanded, and a tap outside an expanded stack runs [onTapOutside].
/// Its place and motion come from the [ToastFloatCorner] above it.
class ToastStackSlot extends StatelessWidget {
  const new({
    super.key,
    required this.stack,
    required this.item,
    required this.kind,
    required this.accent,
    required this.layout,
    required this.size,
    required this.onTapOutside,
    required this.child,
  });

  final ToastFloatStack stack;
  final ToastificationItem item;

  /// The notice's kind, accent, layout, and size, which pick its sliver's
  /// fill, stroke, and radius whatever look draws the notice.
  final FeedbackState? kind;
  final StratumFeedbackAccent accent;
  final StratumToastLayout layout;
  final WidgetSize size;

  /// Runs on a tap outside every notice of [stack] while it is expanded.
  final VoidCallback onTapOutside;

  /// The notice's view.
  final Widget child;

  /// The least height the slivers take a tap across, in logical px, the
  /// WCAG 2.5.8 minimum target; the outermost sliver reaches it by a clear
  /// band on its side away from the screen edge.
  static const double _leastTapTarget = 24;

  bool get _atTop => item.alignment.y < 0;

  @override
  Widget build(BuildContext context) {
    final pose = _SlotPose.of(context);
    final isSliver = pose.isSliver;
    return IgnorePointer(
      ignoring: pose.leaving,
      child: MouseRegion(
        cursor: isSliver ? SystemMouseCursors.click : MouseCursor.defer,
        hitTestBehavior: HitTestBehavior.deferToChild,
        onEnter: (_) => stack.hover(item, inside: true),
        onExit: (_) => stack.hover(item, inside: false),
        child: TapRegion(
          groupId: stack,
          enabled: pose.expanded,
          onTapOutside: (_) => onTapOutside(),
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            includeSemantics: false,
            onFocusChange: (inside) => stack.focus(item, inside: inside),
            child: GestureDetector(
              behavior: HitTestBehavior.deferToChild,
              excludeFromSemantics: true,
              onTap: isSliver ? stack.pin : null,
              child: _pose(context, pose),
            ),
          ),
        ),
      ),
    );
  }

  /// The look under its sliver, the look fading in as the sliver fades
  /// out; the corner's timeline drives both with no rebuild.
  ///
  /// A collapsed slot takes a pointer only on its inset sliver and the
  /// clear band beyond it, never on the hidden look, which keeps its
  /// semantics actions for a screen reader.
  Widget _pose(BuildContext context, _SlotPose pose) {
    final space = context.theme.space;
    final peek = ToastSliverBar.extentOf(context.theme, size);
    final band = pose.isSliver && pose.outermost
        ? math.max(0.0, _leastTapTarget - peek)
        : 0.0;
    final inset = ToastSliverBar.insetOf(pose.depth);
    return _SlotHit(
      sliverOnly: pose.isSliver,
      inset: inset,
      child: StackLayout(
        clipBehavior: Clip.none,
        children: [
          _PeekBox(
            progress: pose.progress,
            generation: pose.generation,
            whole: pose.isSliver ? 0 : 1,
            spacing: pose.depth > 0 && pose.expanded ? 1 : 0,
            present: pose.leaving ? 0 : 1,
            peek: peek,
            gap: space.xs2,
            band: band,
            atTop: _atTop,
            cutsTowardNewer: pose.depth > 0,
            child: ToastFade(
              opacity: _Product(pose.present, pose.whole),
              child: child,
            ),
          ),
          if (pose.depth > 0)
            Positioned(
              top: _atTop ? null : band,
              bottom: _atTop ? band : null,
              left: 0,
              right: 0,
              child: IgnorePointer(
                child: ToastFade(
                  opacity: pose.whole.drive(Tween(begin: 1, end: 0)),
                  child: ToastSliverBar(
                    depth: pose.depth,
                    kind: kind,
                    accent: accent,
                    layout: layout,
                    size: size,
                    atTop: _atTop,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// An older notice's sliver at [depth] behind the newest, inset on each
/// side by its depth and as tall as its size's peek: one piece both a
/// float corner and the catalog's stacked look build on.
class ToastSliverBar extends StatelessWidget {
  const new({
    super.key,
    required this.depth,
    required this.kind,
    required this.accent,
    required this.layout,
    required this.size,
    required this.atTop,
  });

  /// How far the notice sits from the newest, 1 for the one behind it.
  final int depth;
  final FeedbackState? kind;
  final StratumFeedbackAccent accent;
  final StratumToastLayout layout;
  final WidgetSize size;

  /// Whether the stack anchors to the top edge.
  final bool atTop;

  /// How much narrower each sliver is per side than the one in front of
  /// it, in logical px: Figma draws the second toast 20 px in on each side
  /// and the third 40 px, binding no token.
  static const double _insetPerDepth = 20;

  /// The inset on each side of the sliver at [depth].
  static double insetOf(int depth) => _insetPerDepth * depth;

  /// How much of an older notice of [size] shows as its sliver.
  static double extentOf(StratumTheme theme, WidgetSize size) =>
      StratumToastMetrics.isSmallStep(size) ? theme.space.xs2 : theme.space.sm;

  @override
  Widget build(BuildContext context) => ContainerLayout(
    style: WidgetStyle(
      height: extentOf(context.theme, size),
      padding: EdgeInsets.symmetric(horizontal: insetOf(depth)),
    ),
    child: ToastSliver(
      kind: kind,
      accent: accent,
      layout: layout,
      size: size,
      atTop: atTop,
    ),
  );
}

/// The sliver of an older notice: the second or third toast of its
/// layout's Figma design, in its kind, accent, and size, rounded on the side
/// away from the newest notice and square against it, casting the toast's
/// shadow.
class ToastSliver extends StatelessWidget {
  const new({
    super.key,
    required this.kind,
    required this.accent,
    required this.layout,
    required this.atTop,
    required this.size,
  });

  final FeedbackState? kind;
  final StratumFeedbackAccent accent;
  final StratumToastLayout layout;
  final WidgetSize size;

  /// Whether the stack anchors to the top edge, so the sliver sits below
  /// the newest notice and rounds its bottom corners.
  final bool atTop;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final metrics = StratumToastMetrics.of(layout, size);
    final radius = Radius.circular(
      StratumToastMetrics.radiusOf(theme, layout, size),
    );
    return ContainerLayout(
      style: WidgetStyle(
        width: double.infinity,
        backgroundColor: toastFillOf(theme, kind, accent),
        border: _stroke(context, theme, metrics),
        borderRadius: atTop
            ? BorderRadius.vertical(bottom: radius)
            : BorderRadius.vertical(top: radius),
        dropShadow: theme.shadow.level4,
      ),
    );
  }

  /// The Figma stroke: the light accent's thin ring; the medium accent's bar
  /// in the kind's icon color, on a card's outer side and an inline row's
  /// start; none on the strong accent.
  Border? _stroke(
    BuildContext context,
    StratumTheme theme,
    StratumToastMetrics metrics,
  ) {
    final color = theme.color;
    switch (accent) {
      case StratumFeedbackAccent.light:
        return Border.all(
          color: color.border.defaults.normal,
          width: metrics.ringWidth,
        );
      case StratumFeedbackAccent.medium:
        final bar = BorderSide(
          color: toastSoftIconOf(theme, kind),
          width: metrics.barWidth,
        );
        final isRtl = Directionality.of(context) == TextDirection.rtl;
        return switch (layout) {
          StratumToastLayout.card =>
            atTop ? Border(bottom: bar) : Border(top: bar),
          StratumToastLayout.inline =>
            isRtl ? Border(right: bar) : Border(left: bar),
        };
      case StratumFeedbackAccent.strong:
        return null;
    }
  }
}

/// Lays out its child at its own height and takes, scaled by [present],
/// a height between [peek] and the child's by [whole] plus one [gap] by
/// [spacing], and [band] on the side away from the screen edge; on each
/// new [generation] it eases there on [progress] from the height it had.
///
/// The child keeps its top edge at a bottom corner and its bottom edge at a
/// top one, so the gap opens toward the newer notice; while it spills past
/// the box, [cutsTowardNewer] cuts it along the edge toward the newer
/// notice only. The cut is paint only: every node of a collapsed notice
/// stays in the semantics tree, and a reader's focus inside it expands the
/// stack.
class _PeekBox extends SingleChildRenderObjectWidget {
  const new({
    required this.progress,
    required this.generation,
    required this.whole,
    required this.spacing,
    required this.present,
    required this.peek,
    required this.gap,
    required this.band,
    required this.atTop,
    required this.cutsTowardNewer,
    required Widget super.child,
  });

  final Animation<double> progress;
  final int generation;
  final double whole;
  final double spacing;
  final double present;
  final double peek;
  final double gap;
  final double band;
  final bool atTop;
  final bool cutsTowardNewer;

  @override
  _RenderPeekBox createRenderObject(BuildContext context) => _RenderPeekBox(
    progress: progress,
    generation: generation,
    whole: whole,
    spacing: spacing,
    present: present,
    peek: peek,
    gap: gap,
    band: band,
    atTop: atTop,
    cutsTowardNewer: cutsTowardNewer,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderPeekBox renderObject) {
    renderObject
      ..generation = generation
      ..progress = progress
      ..whole = whole
      ..spacing = spacing
      ..present = present
      ..peek = peek
      ..gap = gap
      ..band = band
      ..atTop = atTop
      ..cutsTowardNewer = cutsTowardNewer;
  }
}

class _RenderPeekBox extends RenderShiftedBox {
  new({
    required Animation<double> progress,
    required int generation,
    required double whole,
    required double spacing,
    required double present,
    required double peek,
    required double gap,
    required double band,
    required bool atTop,
    required bool cutsTowardNewer,
  }) : _progress = progress,
       _generation = generation,
       _whole = whole,
       _spacing = spacing,
       _present = present,
       _peek = peek,
       _gap = gap,
       _band = band,
       _atTop = atTop,
       _cutsTowardNewer = cutsTowardNewer,
       super(null);

  Animation<double> _progress;
  set progress(Animation<double> value) {
    if (identical(value, _progress)) return;
    if (attached) {
      _progress.removeListener(markNeedsLayout);
      value.addListener(markNeedsLayout);
    }
    _progress = value;
    markNeedsLayout();
  }

  int _generation;

  /// Starts a new ease from the height the box has now, which a new box,
  /// one that enters, takes as zero.
  set generation(int value) {
    if (value == _generation) return;
    _generation = value;
    _from = hasSize ? size.height - _band : 0;
    markNeedsLayout();
  }

  double _whole;
  set whole(double value) {
    if (value == _whole) return;
    _whole = value;
    markNeedsLayout();
  }

  double _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  double _present;
  set present(double value) {
    if (value == _present) return;
    _present = value;
    markNeedsLayout();
  }

  /// The height, band aside, the current ease starts from.
  double _from = 0;

  double _peek;
  set peek(double value) {
    if (value == _peek) return;
    _peek = value;
    markNeedsLayout();
  }

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _band;
  set band(double value) {
    if (value == _band) return;
    _band = value;
    markNeedsLayout();
  }

  bool _atTop;
  set atTop(bool value) {
    if (value == _atTop) return;
    _atTop = value;
    markNeedsLayout();
  }

  bool _cutsTowardNewer;
  set cutsTowardNewer(bool value) {
    if (value == _cutsTowardNewer) return;
    _cutsTowardNewer = value;
    markNeedsLayout();
  }

  /// How far the clip reaches past each open side, in logical px: past
  /// any shadow a look casts.
  static const double _open = 1e4;

  final LayerHandle<ClipRectLayer> _clip = LayerHandle<ClipRectLayer>();

  /// The slot cut toward the newer notice while the child spills past it,
  /// else null.
  Rect? _clipRect;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _progress.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _progress.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(
      constraints.copyWith(minHeight: 0, maxHeight: double.infinity),
      parentUsesSize: true,
    );
    final rest =
        (lerpDouble(_peek, child.size.height, _whole)! + _gap * _spacing) *
        _present;
    final shown = lerpDouble(_from, rest, _progress.value)!;
    size = constraints.constrain(Size(child.size.width, shown + _band));
    final offset = Offset(
      0,
      _atTop ? size.height - _band - child.size.height : _band,
    );
    (child.parentData! as BoxParentData).offset = offset;
    final fits = offset.dy >= 0 && offset.dy + child.size.height <= size.height;
    _clipRect = fits || !_cutsTowardNewer ? null : _towardNewer(size);
  }

  /// The slot cut along its edge toward the newer notice only, open on the
  /// other three sides so the look's shadow still paints there.
  Rect _towardNewer(Size size) => Rect.fromLTRB(
    -_open,
    _atTop ? 0 : -_open,
    size.width + _open,
    _atTop ? size.height + _open : size.height,
  );

  @override
  void paint(PaintingContext context, Offset offset) {
    final clip = _clipRect;
    if (clip == null) {
      _clip.layer = null;
      super.paint(context, offset);
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      clip,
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

/// Takes a pointer on its whole box, the gap between notices included, so
/// the stack keeps hover and holds a tap as inside; while [sliverOnly], it
/// takes one only between [inset] and the far side less [inset], and never
/// passes it to its child.
class _SlotHit extends SingleChildRenderObjectWidget {
  const new({
    required this.sliverOnly,
    required this.inset,
    required Widget super.child,
  });

  final bool sliverOnly;
  final double inset;

  @override
  _RenderSlotHit createRenderObject(BuildContext context) =>
      _RenderSlotHit(sliverOnly: sliverOnly, inset: inset);

  @override
  void updateRenderObject(BuildContext context, _RenderSlotHit renderObject) {
    renderObject
      ..sliverOnly = sliverOnly
      ..inset = inset;
  }
}

class _RenderSlotHit extends RenderProxyBox {
  new({required this.sliverOnly, required this.inset});

  bool sliverOnly;
  double inset;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    if (sliverOnly) {
      if (position.dx < inset || position.dx > size.width - inset) {
        return false;
      }
    } else {
      hitTestChildren(result, position: position);
    }
    result.add(BoxHitTestEntry(this, position));
    return true;
  }
}
