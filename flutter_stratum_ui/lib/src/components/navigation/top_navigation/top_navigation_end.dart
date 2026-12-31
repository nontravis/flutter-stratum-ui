import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/button_bar_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_clip_focus.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_title_split.dart';
import 'package:material_ui/material_ui.dart';

/// Below this much, a width is zero.
const double _tolerance = 0.5;

/// Runs the control below it in hit-only mode: it keeps its drawn size and
/// grows its tap area and screen-reader node to the platform minimum, which
/// the bar's own `HitOnlyRegion` reaches.
class TopNavigationHitOnlyControl extends StatelessWidget {
  /// Creates a scope that sets [child]'s tap area to hit-only.
  const new({super.key, this.iconForeground, required this.child});

  /// The glyph color the control draws in every state; null keeps its look.
  final Color? iconForeground;

  /// The control kept at its drawn size.
  final Widget child;

  @override
  Widget build(BuildContext context) => ButtonBarScope(
    tapTargetSize: TapTargetSize.hitOnly,
    ghostBlurs: ButtonBarScope.ghostBlursOf(context),
    iconForeground: iconForeground,
    child: child,
  );
}

/// The key of the slot's guard, a type no entry can have, so entries that come
/// and go around the slot never move its state.
enum _SlotKey { slot }

/// The end cell of a row: the [leading] parts, the right [slot], then the
/// [trailing] parts, each at its own width while the row holds them.
///
/// A narrower cell clips the slot to the room the other parts leave, at its
/// least width, then the trailing parts off the cell's end edge, then the
/// leading ones from the last back to the first. Each part is a unit of its
/// own: one clipped to nothing leaves the semantics tree, and one whose focus
/// stops the cell or the row shows none of leaves the focus paths; one clipped
/// in part keeps its semantics node, cut to what shows. Asks the slot for its
/// least intrinsic width only when the row is too short for the slot at its
/// own width. Library-internal: the barrel never exports it.
class TopNavigationEnd extends StatelessWidget {
  /// Creates the cell of [leading], [slot], and [trailing]; with
  /// [isFixedWhole] only the slot ever clips.
  const new({
    super.key,
    this.leading = const [],
    this.slot = const SizedBox.shrink(),
    this.trailing = const [],
    this.isFixedWhole = false,
  });

  /// The parts at the cell's start edge; a key on one keeps its state while
  /// its neighbors come and go.
  final List<Widget> leading;

  /// The part that shrinks and clips first.
  final Widget slot;

  /// The parts after the slot, keyed as [leading].
  final List<Widget> trailing;

  /// Whether [leading] and [trailing] keep their width.
  final bool isFixedWhole;

  @override
  Widget build(BuildContext context) => _TopNavigationEndCell(
    isFixedWhole: isFixedWhole,
    slotIndex: leading.length,
    children: [
      for (final part in leading) _guard(part),
      TopNavigationClipFocus(key: const ValueKey(_SlotKey.slot), child: slot),
      for (final part in trailing) _guard(part),
    ],
  );

  // The guard never takes the part's key itself: a global key may sit on one
  // widget only.
  Widget _guard(Widget part) => TopNavigationClipFocus(
    key: part.key == null ? null : ValueKey(part.key),
    child: part,
  );
}

/// The start cell of a row with no title: the parts that keep their size, the
/// start-edge controls, the brand, and the minimize button, then the left slot,
/// which shrinks and clips its content when the row is too narrow.
///
/// Asks the slot for its least intrinsic width only when the row is too short
/// for it at its own width. Library-internal: the barrel never exports it.
class TopNavigationLead extends StatelessWidget {
  /// Creates the cell of [fixed] and [slot].
  const new({super.key, required this.fixed, required this.slot});

  /// The parts that keep their size.
  final Widget fixed;

  /// The left slot, or the title-less cluster.
  final Widget slot;

  @override
  Widget build(BuildContext context) =>
      TopNavigationEnd(leading: [fixed], slot: slot, isFixedWhole: true);
}

class _TopNavigationEndCell extends MultiChildRenderObjectWidget {
  const new({
    required this.isFixedWhole,
    required this.slotIndex,
    required super.children,
  });

  final bool isFixedWhole;
  final int slotIndex;

  @override
  RenderTopNavigationEnd createRenderObject(BuildContext context) =>
      RenderTopNavigationEnd(
        isFixedWhole: isFixedWhole,
        slotIndex: slotIndex,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTopNavigationEnd renderObject,
  ) {
    renderObject
      ..isFixedWhole = isFixedWhole
      ..slotIndex = slotIndex
      ..textDirection = Directionality.of(context);
  }
}

/// Where a layout puts one part: its [size], its [start] from the cell's start
/// edge, and the width of it that shows.
class _EndPart {
  const new({required this.size, required this.start, required this.shown});

  final Size size;
  final double start;
  final double shown;
}

class _EndParentData extends ContainerBoxParentData<RenderBox> {
  late _EndPart part;
}

/// What a layout pass of the end cell decides.
class _EndPlan {
  const new({
    required this.parts,
    required this.slot,
    required this.fixedWidth,
    required this.size,
  });

  /// One entry per child, in child order.
  final List<_EndPart> parts;

  /// The slot's laid-out size.
  final Size slot;

  /// The width of every part but the slot.
  final double fixedWidth;

  final Size size;
}

/// The render object of [TopNavigationEnd] and [TopNavigationLead]: its
/// children are the parts before the slot, the slot, and the parts after it, in
/// the order the cell draws them.
class RenderTopNavigationEnd extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _EndParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _EndParentData>,
        TopNavigationClipper
    implements TopNavigationStagedCell {
  new({
    required bool isFixedWhole,
    required int slotIndex,
    required TextDirection textDirection,
  }) : _isFixedWhole = isFixedWhole,
       _slotIndex = slotIndex,
       _textDirection = textDirection;

  bool _isFixedWhole;
  set isFixedWhole(bool value) {
    if (_isFixedWhole == value) return;
    _isFixedWhole = value;
    markNeedsLayout();
  }

  int _slotIndex;

  /// The index of the slot among the children.
  int get slotIndex => _slotIndex;
  set slotIndex(int value) {
    if (_slotIndex == value) return;
    _slotIndex = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  bool _isShort = false;

  /// Whether the row holds the cell narrower than its own width; only then may
  /// the cell ask the slot for its least intrinsic width. The row sets it
  /// before every layout of the cell, never in a dry layout; a change marks the
  /// cell for layout, so the row's next layout of it never reuses a pass made
  /// with the old value.
  bool get isShort => _isShort;
  set isShort(bool value) {
    if (_isShort == value) return;
    _isShort = value;
    markNeedsLayout();
  }

  TopNavigationCellWidths? _widths;

  @override
  TopNavigationCellWidths get widths => _widths!;

  RenderBox get _slot => getChildrenAsList()[_slotIndex];

  /// Every child but the slot.
  Iterable<RenderBox> get _fixed {
    final slot = _slot;
    return getChildrenAsList().where((child) => !identical(child, slot));
  }

  _EndPart _partOf(RenderBox child) =>
      (child.parentData! as _EndParentData).part;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _EndParentData) {
      child.parentData = _EndParentData();
    }
  }

  TopNavigationCellWidths _widthsOf(
    Size slot,
    double fixedWidth,
    double maxHeight,
  ) => TopNavigationCellWidths(
    natural: slot.width + fixedWidth,
    floor: fixedWidth,
    scrolled: fixedWidth,
    relaxedOf: () =>
        math.min(slot.width, _slot.getMinIntrinsicWidth(maxHeight)) +
        fixedWidth,
  );

  @override
  TopNavigationCellWidths dryWidths(BoxConstraints constraints) {
    final loose = BoxConstraints(maxHeight: constraints.maxHeight);
    final fixedWidth = _fixed.fold(
      0.0,
      (width, child) => width + child.getDryLayout(loose).width,
    );
    final slot = _slot.getDryLayout(
      loose.copyWith(
        maxWidth: math.max(0.0, constraints.maxWidth - fixedWidth),
      ),
    );
    return _widthsOf(slot, fixedWidth, constraints.maxHeight);
  }

  /// The fixed parts at their own width, the slot in the room they leave, held
  /// at its least width when it has less, and what of each shows.
  _EndPlan _plan(BoxConstraints constraints, ChildLayouter layoutChild) {
    final loose = constraints.loosen();
    final fixedConstraints = BoxConstraints(maxHeight: loose.maxHeight);
    final slotChild = _slot;
    final sizes = [
      for (final child in getChildrenAsList())
        if (identical(child, slotChild))
          Size.zero
        else
          layoutChild(child, fixedConstraints),
    ];
    final fixedWidth = sizes.fold(0.0, (width, size) => width + size.width);
    final room = math.max(0.0, loose.maxWidth - fixedWidth);
    var slot = layoutChild(slotChild, loose.copyWith(maxWidth: room));
    if (isShort && slot.width >= room) {
      final least = slotChild.getMinIntrinsicWidth(loose.maxHeight);
      if (least > room) {
        slot = layoutChild(slotChild, loose.copyWith(maxWidth: least));
      }
    }
    sizes[_slotIndex] = slot;
    final visibleSlot = math.min(slot.width, room);
    final parts = <_EndPart>[];
    var start = 0.0;
    var width = 0.0;
    var height = 0.0;
    for (final (index, size) in sizes.indexed) {
      final isSlot = index == _slotIndex;
      final shown = isSlot
          ? visibleSlot
          : _isFixedWhole
          ? size.width
          : (loose.maxWidth - start).clamp(0.0, size.width);
      parts.add(_EndPart(size: size, start: start, shown: shown));
      start += isSlot ? visibleSlot : size.width;
      width += shown;
      height = math.max(height, size.height);
    }
    return _EndPlan(
      parts: parts,
      slot: slot,
      fixedWidth: fixedWidth,
      size: constraints.constrain(Size(width, height)),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _plan(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  void performLayout() {
    final plan = _plan(constraints, ChildLayoutHelper.layoutChild);
    size = plan.size;
    _widths = _widthsOf(plan.slot, plan.fixedWidth, constraints.maxHeight);
    for (final (index, child) in getChildrenAsList().indexed) {
      final part = plan.parts[index];
      (child.parentData! as _EndParentData).part = part;
      _place(child, part.size, part.start);
    }
    reportLaidOut();
  }

  bool _isShown(RenderBox child) {
    final part = _partOf(child);
    return part.size.width <= _tolerance || part.shown > _tolerance;
  }

  @override
  Rect? clipOnScreenOf(RenderBox child) {
    final clip = clipRectOf(child);
    return clip == null ? null : onScreen(clip);
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (_isShown(child)) visitor(child);
    }
  }

  @override
  Rect? describeSemanticsClip(RenderObject? child) =>
      child is RenderBox ? clipRectOf(child) : null;

  /// Sets [child]'s offset [start] from the cell's start edge, centered on its
  /// height.
  void _place(RenderBox child, Size childSize, double start) {
    final x = _textDirection == TextDirection.ltr
        ? start
        : size.width - start - childSize.width;
    (child.parentData! as _EndParentData).offset = Offset(
      x,
      (size.height - childSize.height) / 2,
    );
  }

  /// The part of the cell [child] paints in, in the cell's own coordinates, or
  /// null when it fits whole.
  Rect? clipRectOf(RenderBox child) {
    final _EndPart(size: childSize, :start, :shown) = _partOf(child);
    if (childSize.width <= shown) return null;
    final left = _textDirection == TextDirection.ltr
        ? start
        : size.width - start - shown;
    return Rect.fromLTWH(left, 0, shown, size.height);
  }

  @override
  double computeMinIntrinsicWidth(double height) => getChildrenAsList().fold(
    0,
    (width, child) => width + child.getMinIntrinsicWidth(height),
  );

  @override
  double computeMaxIntrinsicWidth(double height) => getChildrenAsList().fold(
    0,
    (width, child) => width + child.getMaxIntrinsicWidth(height),
  );

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in [_slot, ..._fixed]) {
      final clip = clipRectOf(child);
      final childOffset = (child.parentData! as _EndParentData).offset;
      if (clip == null) {
        context.paintChild(child, offset + childOffset);
        continue;
      }
      context.pushClipRect(
        needsCompositing,
        offset,
        clip,
        (inner, innerOffset) =>
            inner.paintChild(child, innerOffset + childOffset),
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in [..._fixed.toList().reversed, _slot]) {
      if (!(clipRectOf(child)?.contains(position) ?? true)) continue;
      final hit = result.addWithPaintOffset(
        offset: (child.parentData! as _EndParentData).offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (hit) return true;
    }
    return false;
  }
}
