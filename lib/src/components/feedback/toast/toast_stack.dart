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
        PaintingContext,
        PipelineOwner,
        RenderProxyBox,
        RenderShiftedBox;
import 'package:flutter/scheduler.dart' show SchedulerBinding;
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
  bool _pinned = false;
  bool _expanded = false;
  bool _disposed = false;

  /// Whether every notice shows whole.
  bool get expanded => _expanded;

  /// Whether focus sits inside one of its notices.
  bool get holdsFocus => _focused.isNotEmpty;

  /// How many notices it holds.
  int get length => _notices.length;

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
  /// notice now under it.
  void remove(ToastificationItem notice) {
    if (_disposed || !_notices.remove(notice)) return;
    if (_hovered.remove(notice)) _holdHoverPastFrame(notice);
    _focused.remove(notice);
    if (_notices.isEmpty) {
      _pinned = false;
      _hoverLeft.clear();
    }
    _update();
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

/// One float notice in its corner's peek stack: whole when it is the
/// newest or the stack is expanded, else a sliver on the side away from
/// the screen edge, its look kept mounted but hidden under it.
///
/// Hover and focus inside it expand the stack, a tap on its sliver pins the
/// stack expanded, and a tap outside an expanded stack runs [onTapOutside].
/// The expand and collapse run on `Curves.easeInOutSine` over [duration].
class ToastStackSlot extends StatefulWidget {
  const new({
    super.key,
    required this.stack,
    required this.item,
    required this.kind,
    required this.accent,
    required this.layout,
    required this.duration,
    required this.child,
    required this.size,
    required this.onTapOutside,
  });

  final ToastFloatStack stack;
  final ToastificationItem item;

  /// The notice's kind, accent, layout, and size, which pick its sliver's
  /// fill, stroke, and radius whatever look draws the notice.
  final FeedbackState? kind;
  final StratumFeedbackAccent accent;
  final StratumToastLayout layout;
  final WidgetSize size;

  /// The expand and collapse time, zero under reduced motion.
  final Duration duration;

  /// Runs on a tap outside every notice of [stack] while it is expanded.
  final VoidCallback onTapOutside;

  /// The notice's view.
  final Widget child;

  @override
  State<ToastStackSlot> createState() => _ToastStackSlotState();
}

class _ToastStackSlotState extends State<ToastStackSlot>
    with SingleTickerProviderStateMixin {
  /// How much narrower each sliver is per side than the one in front of
  /// it, in logical px: Figma draws the second toast 20 px in on each side
  /// and the third 40 px, binding no token.
  static const double _insetPerDepth = 20;

  /// The least height the slivers take a tap across, in logical px, the
  /// WCAG 2.5.8 minimum target; the outermost sliver reaches it by a clear
  /// band on its side away from the screen edge.
  static const double _leastTapTarget = 24;

  late final AnimationController _motion = AnimationController(
    vsync: this,
    value: 1,
  );
  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _motion,
    curve: Curves.easeInOutSine,
  );

  /// How whole the notice shows, 0 a sliver and 1 whole, and how far it
  /// spaces from the newer notice, 0 flush and 1 one gap; both run on
  /// [_motion] from where the last change left them.
  late Animation<double> _whole;
  late Animation<double> _spaced;
  late Animation<double> _sliverOpacity;

  /// The stack state of the last sync that found the notice in its stack,
  /// kept while it leaves so its exit runs in the shape it had.
  int _depth = 0;
  bool _expanded = false;
  bool _outermost = false;

  /// Whether the notice has left its stack.
  bool _left = false;

  bool get _atTop => widget.item.alignment.y < 0;

  bool get _isSliver => _depth > 0 && !_expanded;

  @override
  void initState() {
    super.initState();
    _readStack();
    _setPose(
      AlwaysStoppedAnimation(_wholeEnd),
      AlwaysStoppedAnimation(_spacedEnd),
    );
    widget.stack.addListener(_sync);
  }

  @override
  void didUpdateWidget(ToastStackSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (identical(oldWidget.stack, widget.stack)) return;
    oldWidget.stack.removeListener(_sync);
    widget.stack.addListener(_sync);
  }

  @override
  void dispose() {
    widget.stack.removeListener(_sync);
    _curve.dispose();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_left && _isSliver) return const SizedBox.shrink();
    final isSliver = _isSliver;
    return MouseRegion(
      cursor: isSliver ? SystemMouseCursors.click : MouseCursor.defer,
      hitTestBehavior: HitTestBehavior.deferToChild,
      onEnter: (_) => widget.stack.hover(widget.item, inside: true),
      onExit: (_) => widget.stack.hover(widget.item, inside: false),
      child: TapRegion(
        groupId: widget.stack,
        enabled: _expanded,
        onTapOutside: (_) => widget.onTapOutside(),
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          onFocusChange: (inside) =>
              widget.stack.focus(widget.item, inside: inside),
          child: GestureDetector(
            behavior: HitTestBehavior.deferToChild,
            excludeFromSemantics: true,
            onTap: isSliver ? widget.stack.pin : null,
            child: _pose(context, isSliver: isSliver),
          ),
        ),
      ),
    );
  }

  /// The pose the notice eases to: whole when it is the newest or the stack
  /// is expanded, else a sliver.
  double get _wholeEnd => _isSliver ? 0 : 1;

  /// The spacing the notice eases to: one gap from the newer notice unless
  /// it is the newest.
  double get _spacedEnd => _depth > 0 ? 1 : 0;

  /// Reads the notice's place in its stack, or marks it left.
  void _readStack() {
    final depth = widget.stack.depthOf(widget.item);
    if (depth == null) {
      _left = true;
      return;
    }
    _depth = depth;
    _expanded = widget.stack.expanded;
    _outermost = depth > 0 && depth == widget.stack.length - 1;
  }

  /// Follows a stack change: rebuilds only when the notice's place changed,
  /// and eases to a new pose from wherever the last one left it.
  void _sync() {
    final before = (_depth, _expanded, _outermost, _left);
    final wholeEnd = _wholeEnd;
    final spacedEnd = _spacedEnd;
    _readStack();
    if (before == (_depth, _expanded, _outermost, _left)) return;
    if (wholeEnd != _wholeEnd || spacedEnd != _spacedEnd) {
      _setPose(
        _curve.drive(Tween(begin: _whole.value, end: _wholeEnd)),
        _curve.drive(Tween(begin: _spaced.value, end: _spacedEnd)),
      );
      _motion
        ..duration = widget.duration
        ..forward(from: 0);
    }
    setState(() {});
  }

  void _setPose(Animation<double> whole, Animation<double> spaced) {
    _whole = whole;
    _spaced = spaced;
    _sliverOpacity = whole.drive(Tween(begin: 1, end: 0));
  }

  /// The look under its sliver, the look fading in as the sliver fades
  /// out; [_motion] drives both with no rebuild.
  ///
  /// A collapsed slot takes a pointer only on its inset sliver and the
  /// clear band beyond it, never on the hidden look, which keeps its
  /// semantics actions for a screen reader.
  Widget _pose(BuildContext context, {required bool isSliver}) {
    final space = context.theme.space;
    final peek = StratumToastMetrics.isSmallStep(widget.size)
        ? space.xs2
        : space.sm;
    final band = isSliver && _outermost
        ? math.max(0.0, _leastTapTarget - peek)
        : 0.0;
    final inset = _insetPerDepth * _depth;
    return _SlotHit(
      sliverOnly: isSliver,
      inset: inset,
      child: StackLayout(
        clipBehavior: Clip.none,
        children: [
          _PeekBox(
            whole: _whole,
            spaced: _spaced,
            peek: peek,
            gap: space.xs2,
            band: band,
            atTop: _atTop,
            child: FadeTransition(
              opacity: _whole,
              alwaysIncludeSemantics: true,
              child: widget.child,
            ),
          ),
          if (_depth > 0)
            Positioned(
              top: _atTop ? null : band,
              bottom: _atTop ? band : null,
              left: inset,
              right: inset,
              height: peek,
              child: IgnorePointer(
                child: FadeTransition(
                  opacity: _sliverOpacity,
                  child: ToastSliver(
                    kind: widget.kind,
                    accent: widget.accent,
                    layout: widget.layout,
                    size: widget.size,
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

/// The sliver of an older notice: the second or third toast of its
/// layout's Figma design, in its kind, accent, and size, rounded on the side
/// away from the newest notice and square against it.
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

/// Lays out its child at its own height and takes a height between [peek]
/// and the child's height plus [gap], by [whole] and [spaced], plus [band]
/// on the side away from the screen edge, clipping the child to it.
///
/// The child keeps its top edge at a bottom corner and its bottom edge at a
/// top one, so the gap opens toward the newer notice. The clip is paint
/// only: every node of a collapsed notice stays in the semantics tree, and
/// a reader's focus inside it expands the stack.
class _PeekBox extends SingleChildRenderObjectWidget {
  const new({
    required this.whole,
    required this.spaced,
    required this.peek,
    required this.gap,
    required this.band,
    required this.atTop,
    required Widget super.child,
  });

  final Animation<double> whole;
  final Animation<double> spaced;
  final double peek;
  final double gap;
  final double band;
  final bool atTop;

  @override
  _RenderPeekBox createRenderObject(BuildContext context) => _RenderPeekBox(
    whole: whole,
    spaced: spaced,
    peek: peek,
    gap: gap,
    band: band,
    atTop: atTop,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderPeekBox renderObject) {
    renderObject
      ..whole = whole
      ..spaced = spaced
      ..peek = peek
      ..gap = gap
      ..band = band
      ..atTop = atTop;
  }
}

class _RenderPeekBox extends RenderShiftedBox {
  new({
    required Animation<double> whole,
    required Animation<double> spaced,
    required double peek,
    required double gap,
    required double band,
    required bool atTop,
  }) : _whole = whole,
       _spaced = spaced,
       _peek = peek,
       _gap = gap,
       _band = band,
       _atTop = atTop,
       super(null);

  Animation<double> _whole;
  set whole(Animation<double> value) {
    if (identical(value, _whole)) return;
    if (attached) {
      _whole.removeListener(markNeedsLayout);
      value.addListener(markNeedsLayout);
    }
    _whole = value;
    markNeedsLayout();
  }

  Animation<double> _spaced;
  set spaced(Animation<double> value) {
    if (identical(value, _spaced)) return;
    if (attached) {
      _spaced.removeListener(markNeedsLayout);
      value.addListener(markNeedsLayout);
    }
    _spaced = value;
    markNeedsLayout();
  }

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

  final LayerHandle<ClipRectLayer> _clip = LayerHandle<ClipRectLayer>();

  /// The slot's own rect while the child spills past it, else null.
  Rect? _clipRect;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _whole.addListener(markNeedsLayout);
    _spaced.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _whole.removeListener(markNeedsLayout);
    _spaced.removeListener(markNeedsLayout);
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
    final full = child.size.height + _gap * _spaced.value;
    final shown = lerpDouble(_peek, full, _whole.value)!;
    size = constraints.constrain(Size(child.size.width, shown + _band));
    final offset = Offset(
      0,
      _atTop ? size.height - _band - child.size.height : _band,
    );
    (child.parentData! as BoxParentData).offset = offset;
    final bounds = Offset.zero & size;
    final clip =
        bounds.contains(offset) &&
            bounds.contains(offset + child.size.bottomRight(Offset.zero))
        ? null
        : bounds;
    _clipRect = clip;
  }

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
