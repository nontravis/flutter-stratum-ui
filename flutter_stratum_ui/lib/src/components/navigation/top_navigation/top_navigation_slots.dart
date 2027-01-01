import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_clip_focus.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_end.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_title_split.dart';
import 'package:material_ui/material_ui.dart';

/// Below this much, a width is zero.
const double _tolerance = 0.5;

/// What a row gives up, in the order a look's [TopNavigationSlots] lists it.
enum TopNavigationYield {
  /// The trail of breadcrumbs shrinks from its own width to its least.
  breadcrumbs,

  /// The center shrinks from its floor to 0.
  center,

  /// The right slot shrinks from its own width to its content's least width,
  /// with nothing clipped.
  rightSlot,

  /// The title shrinks from its own width to its floor.
  title,

  /// The end cell clips: the right slot first, then the controls off the row's
  /// end edge.
  endCell,

  /// The start cell narrows below its floor: the trail scrolls.
  scroll,

  /// The right slot shrinks to nothing, clipping its content, with the end
  /// cell's controls whole.
  endSlot,

  /// The start cell's slot, such as the left or brand part, shrinks to nothing,
  /// clipping its content, with the cell's fixed parts whole.
  startSlot,
}

/// The order a row that shows a title gives up room in: each part goes to its
/// own floor before the next moves, and the end cell clips only when the row
/// is under the sum of every floor.
const List<TopNavigationYield> topNavigationTitleGiveWay = [
  TopNavigationYield.breadcrumbs,
  TopNavigationYield.center,
  TopNavigationYield.rightSlot,
  TopNavigationYield.title,
  TopNavigationYield.endCell,
  TopNavigationYield.scroll,
];

/// The order the brand and menu bar gives up room in: the center, then the left
/// or brand part, then the right slot, each down to nothing; the end cell's
/// controls clip last.
const List<TopNavigationYield> topNavigationBarGiveWay = [
  TopNavigationYield.center,
  TopNavigationYield.startSlot,
  TopNavigationYield.endSlot,
  TopNavigationYield.endCell,
];

/// The order a centered title row gives up room in: the order of
/// [topNavigationTitleGiveWay], where the title is in the center cell, which
/// only its title entry narrows.
const List<TopNavigationYield> topNavigationCenteredTitleGiveWay = [
  TopNavigationYield.rightSlot,
  TopNavigationYield.title,
  TopNavigationYield.endCell,
];

/// The order a search row gives up room in: the right slot down to nothing,
/// then the end cell's controls clip. The search field, which sits in the
/// center cell, holds its least intrinsic width until then, so the row sets
/// `centerHoldsLeast`.
const List<TopNavigationYield> topNavigationSearchGiveWay = [
  TopNavigationYield.endSlot,
  TopNavigationYield.endCell,
];

/// The cell [box] is, or the one its chain of proxy boxes holds: a Stratum
/// widget used as a cell sits below the boxes its base wraps it in.
TopNavigationStagedCell topNavigationStagedCellOf(RenderBox box) =>
    _stagedCellIn(box)!;

/// [topNavigationStagedCellOf], or null for a cell that is not staged.
TopNavigationStagedCell? _stagedCellIn(RenderBox box) {
  var cell = box;
  while (cell is! TopNavigationStagedCell && cell is RenderProxyBox) {
    final child = cell.child;
    if (child == null) break;
    cell = child;
  }
  return cell is TopNavigationStagedCell
      ? cell as TopNavigationStagedCell
      : null;
}

/// Lays out the start, center, and end cells of a bar row.
///
/// Without a [giveWay] it works the way Flutter's navigation toolbar does: the
/// end cell at its own width, the start cell at its own width in the room the
/// end leaves less the [centerFloor], then the center in the room left, on the
/// row's middle when it fits between the two, else right after the start cell.
///
/// With a [giveWay] the start cell must be a [TopNavigationStart] or a
/// [TopNavigationLead] and the end cell a [TopNavigationEnd]. Every cell keeps
/// its own width while the row holds them, and the center takes the rest. A
/// row narrower than that takes room from the cells in the order [giveWay]
/// lists, each to its floor before the next moves, and the center holds
/// [centerFloor] until its turn comes.
///
/// With a [giveWay], a center holding a row wider than its cell is clipped to
/// the cell. A center squeezed or clipped to nothing takes no focus and no
/// screen reader node.
///
/// Needs a bounded width; the row is as high as its highest cell.
class TopNavigationSlots extends MultiChildRenderObjectWidget {
  /// Creates the row of [start], [center], and [end], [gap] px apart.
  new({
    super.key,
    required this.gap,
    this.centerFloor = 0,
    this.centerHoldsLeast = false,
    this.giveWay,
    this.hasCenter = true,
    this.centerHugs = false,
    required Widget start,
    required Widget center,
    required Widget end,
  }) : super(
         children: [
           start,
           TopNavigationClipFocus(child: center),
           end,
         ],
       );

  /// The least space in px between two neighbor cells.
  final double gap;

  /// The width in px the start cell leaves the center, or all the room the end
  /// cell leaves when that is less; with a [giveWay], the width the center
  /// holds until its entry comes.
  final double centerFloor;

  /// Whether the center holds its least intrinsic width, not [centerFloor],
  /// until its entry comes.
  final bool centerHoldsLeast;

  /// The order the cells give up room in, or null for the plain order above.
  final List<TopNavigationYield>? giveWay;

  /// Whether the center cell shows; a row without one has a single gap.
  final bool hasCenter;

  /// Whether the center keeps its own width, on the row's middle when it fits
  /// between the two sides, in place of filling the room they leave. With a
  /// [giveWay], its center entry then narrows the center to nothing, and its
  /// title entry to the floor of a [TopNavigationStagedCell].
  final bool centerHugs;

  @override
  RenderTopNavigationSlots createRenderObject(BuildContext context) =>
      RenderTopNavigationSlots(
        gap: gap,
        centerFloor: centerFloor,
        centerHoldsLeast: centerHoldsLeast,
        giveWay: giveWay,
        hasCenter: hasCenter,
        centerHugs: centerHugs,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTopNavigationSlots renderObject,
  ) {
    renderObject
      ..gap = gap
      ..centerFloor = centerFloor
      ..centerHoldsLeast = centerHoldsLeast
      ..giveWay = giveWay
      ..hasCenter = hasCenter
      ..centerHugs = centerHugs
      ..textDirection = Directionality.of(context);
  }
}

class _SlotParentData extends ContainerBoxParentData<RenderBox>;

/// The sizes of the three cells of a [RenderTopNavigationSlots].
class _SlotSizes {
  const new({required this.start, required this.center, required this.end});

  final Size start;
  final Size center;
  final Size end;

  double get height =>
      math.max(start.height, math.max(center.height, end.height));
}

/// The widths a row gives its three cells.
class _SlotWidths {
  const new({required this.start, required this.center, required this.end});

  final double start;
  final double center;
  final double end;
}

/// The render object of [TopNavigationSlots]: its children are the start,
/// center, and end cells in that order. Each [TopNavigationClipFocus] below
/// it hears each of its layouts.
class RenderTopNavigationSlots extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SlotParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SlotParentData>,
        TopNavigationClipper {
  new({
    required double gap,
    required double centerFloor,
    required bool centerHoldsLeast,
    required List<TopNavigationYield>? giveWay,
    required bool hasCenter,
    required bool centerHugs,
    required TextDirection textDirection,
  }) : _gap = gap,
       _centerFloor = centerFloor,
       _centerHoldsLeast = centerHoldsLeast,
       _giveWay = giveWay,
       _hasCenter = hasCenter,
       _centerHugs = centerHugs,
       _textDirection = textDirection;

  double _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  double _centerFloor;
  set centerFloor(double value) {
    if (_centerFloor == value) return;
    _centerFloor = value;
    markNeedsLayout();
  }

  bool _centerHoldsLeast;
  set centerHoldsLeast(bool value) {
    if (_centerHoldsLeast == value) return;
    _centerHoldsLeast = value;
    markNeedsLayout();
  }

  List<TopNavigationYield>? _giveWay;
  set giveWay(List<TopNavigationYield>? value) {
    if (listEquals(_giveWay, value)) return;
    _giveWay = value;
    markNeedsLayout();
  }

  bool _hasCenter;
  set hasCenter(bool value) {
    if (_hasCenter == value) return;
    _hasCenter = value;
    markNeedsLayout();
  }

  bool _centerHugs;
  set centerHugs(bool value) {
    if (_centerHugs == value) return;
    _centerHugs = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _start => firstChild!;
  RenderBox get _center => childAfter(_start)!;
  RenderBox get _end => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SlotParentData) {
      child.parentData = _SlotParentData();
    }
  }

  _SlotSizes _plan(
    BoxConstraints constraints,
    ChildLayouter layoutChild, {
    required bool dry,
  }) {
    final loose = BoxConstraints(
      maxWidth: constraints.maxWidth,
      maxHeight: constraints.maxHeight,
    );
    if (_giveWay != null) return _giveWayPlan(loose, layoutChild, dry: dry);
    return _plainPlan(loose, layoutChild);
  }

  /// Lays out the end cell at its own width, then the start cell in the room
  /// the end leaves less the center floor, then the center in the room both
  /// leave; no cell is asked for an intrinsic size, so a cell may hold a layout
  /// builder or a viewport.
  _SlotSizes _plainPlan(BoxConstraints loose, ChildLayouter layoutChild) {
    final end = layoutChild(_end, loose);
    final room = math.max(0.0, _within(loose, end.width).maxWidth);
    final start = layoutChild(
      _start,
      loose.copyWith(maxWidth: room - math.min(_centerFloor, room)),
    );
    final center = layoutChild(
      _center,
      _within(loose, end.width + start.width),
    );
    return _SlotSizes(start: start, center: center, end: end);
  }

  /// Measures the start and end cells in full, hands each the room [_allocate]
  /// leaves it, and lays the center out in the rest.
  _SlotSizes _giveWayPlan(
    BoxConstraints loose,
    ChildLayouter layoutChild, {
    required bool dry,
  }) {
    final start = topNavigationStagedCellOf(_start);
    final end = topNavigationStagedCellOf(_end);
    if (!dry) _setShort(start: false, end: false);
    final TopNavigationCellWidths endWidths;
    final TopNavigationCellWidths startWidths;
    if (dry) {
      startWidths = start.dryWidths(loose);
      endWidths = end.dryWidths(loose);
    } else {
      layoutChild(_start, loose);
      layoutChild(_end, loose);
      startWidths = start.widths;
      endWidths = end.widths;
    }
    final widths = _allocate(
      loose.maxWidth,
      startWidths,
      endWidths,
      hugging: _centerHugs ? _huggingWidths(loose, layoutChild, dry) : null,
      centerFloor: _centerHugs || !_hasCenter
          ? 0
          : _centerHoldsLeast
          ? _center.getMinIntrinsicWidth(loose.maxHeight)
          : _centerFloor,
    );
    if (!dry) {
      _setShort(
        start: widths.start < startWidths.natural - _tolerance,
        end: widths.end < endWidths.natural - _tolerance,
      );
    }
    return _SlotSizes(
      start: layoutChild(_start, loose.copyWith(maxWidth: widths.start)),
      center: layoutChild(_center, loose.copyWith(maxWidth: widths.center)),
      end: layoutChild(_end, loose.copyWith(maxWidth: widths.end)),
    );
  }

  /// The widths of a center that keeps its own width: a staged cell's, else
  /// its width in the whole row, which it gives up down to nothing.
  TopNavigationCellWidths _huggingWidths(
    BoxConstraints loose,
    ChildLayouter layoutChild,
    bool dry,
  ) {
    final center = _center;
    final staged = _stagedCellIn(center);
    if (staged != null) {
      if (dry) return staged.dryWidths(loose);
      layoutChild(center, loose);
      return staged.widths;
    }
    final width = layoutChild(center, loose).width;
    return TopNavigationCellWidths(
      natural: width,
      floor: 0,
      scrolled: 0,
      relaxedOf: () => width,
    );
  }

  /// Tells the start and end cells, the ones that clip, whether the row holds
  /// them narrower than their own width. A change marks the cell for layout,
  /// which a parent may do to its children only inside a layout callback.
  void _setShort({required bool start, required bool end}) {
    invokeLayoutCallback<BoxConstraints>((_) {
      final startCell = topNavigationStagedCellOf(_start);
      final endCell = topNavigationStagedCellOf(_end);
      if (startCell is RenderTopNavigationEnd) startCell.isShort = start;
      if (endCell is RenderTopNavigationEnd) endCell.isShort = end;
    });
  }

  /// The gaps between the cells that show.
  double get _gaps => (_hasCenter ? 2 : 1) * _gap;

  /// Splits [rowWidth] among the cells: each at its own width while the row
  /// holds them all and the center at [_centerFloor], the center taking the
  /// rest, or at its own width when [hugging] gives it; else each entry of the
  /// give-way list in turn takes what the row lacks from its part, down to that
  /// part's floor.
  _SlotWidths _allocate(
    double rowWidth,
    TopNavigationCellWidths start,
    TopNavigationCellWidths end, {
    required double centerFloor,
    TopNavigationCellWidths? hugging,
  }) {
    final room = math.max(0.0, rowWidth - _gaps);
    var startWidth = start.natural;
    var endWidth = end.natural;
    var centerWidth = hugging?.natural ?? centerFloor;
    var lacking = startWidth + centerWidth + endWidth - room;
    if (lacking <= 0) {
      return _SlotWidths(
        start: startWidth,
        center: hugging != null
            ? centerWidth
            : _hasCenter
            ? room - startWidth - endWidth
            : 0,
        end: endWidth,
      );
    }
    for (final entry in _giveWay!) {
      if (lacking <= 0) break;
      switch (entry) {
        case TopNavigationYield.breadcrumbs:
          final taken = math.min(lacking, startWidth - start.relaxed);
          startWidth -= taken;
          lacking -= taken;
        case TopNavigationYield.center:
          final taken = math.min(lacking, centerWidth);
          centerWidth -= taken;
          lacking -= taken;
        case TopNavigationYield.rightSlot:
          final taken = math.min(lacking, endWidth - end.relaxed);
          endWidth -= taken;
          lacking -= taken;
        case TopNavigationYield.title when hugging != null:
          final taken = math.min(lacking, centerWidth - hugging.floor);
          centerWidth -= taken;
          lacking -= taken;
        case TopNavigationYield.title:
          final taken = math.min(lacking, startWidth - start.floor);
          startWidth -= taken;
          lacking -= taken;
        case TopNavigationYield.endCell:
          final taken = math.min(lacking, endWidth);
          endWidth -= taken;
          lacking -= taken;
        case TopNavigationYield.scroll:
          final taken = math.min(lacking, startWidth - start.scrolled);
          startWidth -= taken;
          lacking -= taken;
        case TopNavigationYield.endSlot:
          final taken = math.min(lacking, endWidth - end.floor);
          endWidth -= taken;
          lacking -= taken;
        case TopNavigationYield.startSlot:
          final taken = math.min(lacking, startWidth - start.floor);
          startWidth -= taken;
          lacking -= taken;
      }
    }
    return _SlotWidths(start: startWidth, center: centerWidth, end: endWidth);
  }

  /// [loose] narrowed to the room [taken] px of cells and both gaps leave.
  BoxConstraints _within(BoxConstraints loose, double taken) =>
      loose.copyWith(maxWidth: math.max(0, loose.maxWidth - taken - 2 * _gap));

  Size _sizeOf(_SlotSizes sizes, BoxConstraints constraints) {
    final width = constraints.hasBoundedWidth
        ? constraints.maxWidth
        : sizes.start.width + sizes.center.width + sizes.end.width + 2 * _gap;
    return constraints.constrain(Size(width, sizes.height));
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => _sizeOf(
    _plan(constraints, ChildLayoutHelper.dryLayoutChild, dry: true),
    constraints,
  );

  @override
  void performLayout() {
    final sizes = _plan(constraints, ChildLayoutHelper.layoutChild, dry: false);
    size = _sizeOf(sizes, constraints);
    final centerWidth = sizes.center.width;
    final latestCenter = size.width - sizes.end.width - _gap - centerWidth;
    final earliestCenter = sizes.start.width + _gap;
    final centerStart = math.max(
      earliestCenter,
      math.min((size.width - centerWidth) / 2, latestCenter),
    );
    final endStart = _giveWay == null
        ? size.width - sizes.end.width
        : math.max(
            size.width - sizes.end.width,
            sizes.start.width + sizes.center.width + _gaps,
          );
    _place(_start, sizes.start, 0);
    _place(_center, sizes.center, centerStart);
    _place(_end, sizes.end, endStart);
    _clipsOverflow =
        _giveWay != null &&
        (sizes.start.width > size.width + _tolerance ||
            centerStart + centerWidth > size.width + _tolerance ||
            endStart + sizes.end.width > size.width + _tolerance);
    reportLaidOut();
  }

  bool _clipsOverflow = false;

  /// Whether a part reaches past the row, so the row clips at its own bounds:
  /// only a row narrower than its start cell's floor does.
  bool get clipsOverflow => _clipsOverflow;

  /// The part of the row the center paints in, in the row's coordinates, or
  /// null when it fits its cell; a fitting center keeps the ring or shadow it
  /// paints past its box.
  Rect? get centerClipRect {
    final center = _center;
    if (_giveWay == null || !_hasOverflowingFlex(center)) return null;
    final left = (center.parentData! as _SlotParentData).offset.dx;
    return Rect.fromLTWH(left, 0, center.size.width, size.height);
  }

  /// Whether a horizontal flex at or under [node] lays a child past its own
  /// sides, as a row of fixed-size controls does in too little room; a mark
  /// that overhangs the center on purpose is no such child. Read from the
  /// laid-out boxes, since a center may hold a layout builder or a viewport,
  /// which answer no intrinsic width query. A box that clips its own child
  /// hides what is under it.
  bool _hasOverflowingFlex(RenderObject node) {
    var isOverflowing = false;
    node.visitChildren((child) {
      if (isOverflowing ||
          !node.paintsChild(child) ||
          node.describeApproximatePaintClip(child) != null) {
        return;
      }
      if (node is RenderFlex &&
          node.direction == Axis.horizontal &&
          child is RenderBox) {
        final start = (child.parentData! as FlexParentData).offset.dx;
        isOverflowing =
            start < -_tolerance ||
            start + child.size.width > node.size.width + _tolerance;
      }
      isOverflowing = isOverflowing || _hasOverflowingFlex(child);
    });
    return isOverflowing;
  }

  Rect? _clipOf(RenderObject? child) {
    final rowClip = _clipsOverflow ? Offset.zero & size : null;
    if (!identical(child, _center)) return rowClip;
    final centerClip = centerClipRect;
    if (centerClip == null) return rowClip;
    return rowClip?.intersect(centerClip) ?? centerClip;
  }

  @override
  Rect? clipOnScreenOf(RenderBox child) {
    final clip = _clipOf(child);
    return clip == null ? null : onScreen(clip);
  }

  @override
  Rect? describeSemanticsClip(RenderObject? child) => _clipOf(child);

  /// Leaves out a center laid out to no width: its box may still report nodes.
  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    visitor(_start);
    if (_center.size.width > _tolerance) visitor(_center);
    visitor(_end);
  }

  /// Sets [child]'s offset from its [start] edge in the row's direction,
  /// centered on the row's height.
  void _place(RenderBox child, Size childSize, double start) {
    final x = _textDirection == TextDirection.ltr
        ? start
        : size.width - start - childSize.width;
    (child.parentData! as _SlotParentData).offset = Offset(
      x,
      (size.height - childSize.height) / 2,
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _start.getMinIntrinsicWidth(height) +
      _center.getMinIntrinsicWidth(height) +
      _end.getMinIntrinsicWidth(height) +
      2 * _gap;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _start.getMaxIntrinsicWidth(height) +
      _center.getMaxIntrinsicWidth(height) +
      _end.getMaxIntrinsicWidth(height) +
      2 * _gap;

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
    if (!_clipsOverflow) {
      _paintCells(context, offset);
      return;
    }
    context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      _paintCells,
    );
  }

  void _paintCells(PaintingContext context, Offset offset) {
    final centerClip = centerClipRect;
    for (final child in [_start, _center, _end]) {
      final childOffset = (child.parentData! as _SlotParentData).offset;
      if (centerClip == null || !identical(child, _center)) {
        context.paintChild(child, offset + childOffset);
        continue;
      }
      context.pushClipRect(
        needsCompositing,
        offset,
        centerClip,
        (inner, innerOffset) =>
            inner.paintChild(child, innerOffset + childOffset),
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
