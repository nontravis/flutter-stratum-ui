import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_fit.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Lays the breadcrumbs, one separator, and the title group out in one row,
/// start to end: the title group at its own width, less only what the
/// breadcrumbs' least width needs; the breadcrumbs in all the room the title
/// group leaves, up to their own width; the separator at its own width.
///
/// The title must be a [TopNavigationTitleGroup]. Library-internal: the barrel
/// never exports it; tests read it.
class TopNavigationTitleSplit extends MultiChildRenderObjectWidget {
  new({
    super.key,
    required this.gap,
    required this.fillsRow,
    required Widget breadcrumbs,
    required Widget separator,
    required Widget title,
  }) : super(children: [breadcrumbs, separator, title]);

  /// The space in px between each two of the three children.
  final double gap;

  /// Whether the breadcrumbs take all the room the title leaves; when false
  /// they stay at their least width and scroll, so a center slot keeps the
  /// rest of the row.
  final bool fillsRow;

  @override
  RenderTopNavigationTitleSplit createRenderObject(BuildContext context) =>
      RenderTopNavigationTitleSplit(
        gap: gap,
        fillsRow: fillsRow,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTopNavigationTitleSplit renderObject,
  ) {
    renderObject
      ..gap = gap
      ..fillsRow = fillsRow
      ..textDirection = Directionality.of(context);
  }
}

class _SplitParentData extends ContainerBoxParentData<RenderBox>;

/// What a layout pass decides: the widths each child gets, the sizes they take,
/// and the row's size.
class _SplitPlan {
  const new({
    required this.widths,
    required this.title,
    required this.crumbs,
    required this.separator,
    required this.extent,
    required this.size,
  });

  final ({double title, double crumbs}) widths;
  final Size title;
  final Size crumbs;
  final Size separator;
  final TopNavigationTitleExtent extent;
  final Size size;
}

/// The render object of [TopNavigationTitleSplit]: its first child is the
/// breadcrumbs, its second the separator, and its third the title group.
///
/// It sizes the title group between its floor and its own width, and gives
/// the breadcrumbs the rest, so the row is as wide as the three together and
/// never wider than its constraints, unless the room is under the sum of their
/// floors: the title group then keeps its floor and the row is as wide as the
/// constraints allow.
class RenderTopNavigationTitleSplit extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SplitParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SplitParentData> {
  new({
    required double gap,
    required bool fillsRow,
    required TextDirection textDirection,
  }) : _gap = gap,
       _fillsRow = fillsRow,
       _textDirection = textDirection;

  double _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  bool _fillsRow;
  set fillsRow(bool value) {
    if (_fillsRow == value) return;
    _fillsRow = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  TopNavigationTitleExtent? _extent;

  /// The extent the latest layout found: the widths the split takes with the
  /// trail at its own width, at its least, and with the title group cut to its
  /// floor.
  TopNavigationTitleExtent get extent => _extent!;

  /// The extent a dry layout under a height of [maxHeight] finds.
  TopNavigationTitleExtent dryExtent(double maxHeight) => _plan(
    BoxConstraints(maxHeight: maxHeight),
    ChildLayoutHelper.dryLayoutChild,
    dry: true,
  ).extent;

  RenderBox get _crumbs => firstChild!;
  RenderBox get _separator => childAfter(firstChild!)!;
  RenderBox get _title => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SplitParentData) {
      child.parentData = _SplitParentData();
    }
  }

  RenderTopNavigationTitleGroup get _group =>
      _title as RenderTopNavigationTitleGroup;

  /// The least width the title group answers to an intrinsic query: its parts
  /// that do not shrink, and the title at an ellipsis.
  double _titleFloor(double height) => math.min(
    _title.getMaxIntrinsicWidth(height),
    _title.getMinIntrinsicWidth(height),
  );

  /// The widths the title group and the breadcrumbs take in [maxWidth], when
  /// the row is [height] high at most, the separator takes [separatorWidth],
  /// and the title group spans [extent].
  ({double title, double crumbs}) _widths(
    double maxWidth,
    double height,
    double separatorWidth,
    TopNavigationTitleExtent extent,
  ) {
    final room = math.max(0.0, maxWidth - 2 * _gap - separatorWidth);
    final crumbsLeast = _crumbs.getMinIntrinsicWidth(height);
    final title = math.max(
      extent.least,
      math.min(extent.natural, room - crumbsLeast),
    );
    return (
      title: title,
      crumbs: math.max(
        0.0,
        math.min(
          _fillsRow ? _crumbs.getMaxIntrinsicWidth(height) : crumbsLeast,
          room - title,
        ),
      ),
    );
  }

  /// The widths and sizes of the three children under [constraints];
  /// [layoutChild] measures a child, and [dry] tells whether that is a dry
  /// layout.
  ///
  /// The title group learns its extent from a layout, never from an intrinsic
  /// query, since it holds caller widgets that may answer none.
  _SplitPlan _plan(
    BoxConstraints constraints,
    ChildLayouter layoutChild, {
    required bool dry,
  }) {
    final loose = constraints.loosen();
    final TopNavigationTitleExtent extent;
    if (dry) {
      extent = _group.dryExtent(loose.maxHeight);
    } else {
      layoutChild(_title, loose);
      extent = _group.extent;
    }
    final separator = layoutChild(
      _separator,
      BoxConstraints(maxHeight: loose.maxHeight),
    );
    final widths = _widths(
      loose.maxWidth,
      loose.maxHeight,
      separator.width,
      extent,
    );
    final crumbsLeast = _crumbs.getMinIntrinsicWidth(loose.maxHeight);
    final beside = 2 * _gap + separator.width;
    final title = layoutChild(_title, loose.copyWith(maxWidth: widths.title));
    final crumbs = layoutChild(
      _crumbs,
      loose.copyWith(maxWidth: widths.crumbs),
    );
    return _SplitPlan(
      widths: widths,
      title: title,
      crumbs: crumbs,
      separator: separator,
      extent: TopNavigationTitleExtent(
        least: crumbsLeast + beside + extent.least,
        scrolled: beside + extent.least,
        relaxed: crumbsLeast + beside + extent.natural,
        natural:
            (_fillsRow
                ? _crumbs.getMaxIntrinsicWidth(loose.maxHeight)
                : crumbsLeast) +
            beside +
            extent.natural,
      ),
      size: constraints.constrain(
        Size(
          widths.crumbs + _gap + separator.width + _gap + widths.title,
          math.max(separator.height, math.max(title.height, crumbs.height)),
        ),
      ),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _plan(constraints, ChildLayoutHelper.dryLayoutChild, dry: true).size;

  @override
  void performLayout() {
    final plan = _plan(constraints, ChildLayoutHelper.layoutChild, dry: false);
    size = plan.size;
    _extent = plan.extent;
    final separatorStart = plan.widths.crumbs + _gap;
    _place(_crumbs, 0, plan.crumbs);
    _place(_separator, separatorStart, plan.separator);
    _place(_title, separatorStart + plan.separator.width + _gap, plan.title);
  }

  /// Puts [child] [start] from the row's start edge, centered on its height.
  void _place(RenderBox child, double start, Size childSize) {
    final x = _textDirection == TextDirection.ltr
        ? start
        : size.width - start - childSize.width;
    (child.parentData! as _SplitParentData).offset = Offset(
      x,
      (size.height - childSize.height) / 2,
    );
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _crumbs.getMinIntrinsicWidth(height) +
      _gap +
      _separator.getMaxIntrinsicWidth(height) +
      _gap +
      _titleFloor(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      (_fillsRow
          ? _crumbs.getMaxIntrinsicWidth(height)
          : _crumbs.getMinIntrinsicWidth(height)) +
      _gap +
      _separator.getMaxIntrinsicWidth(height) +
      _gap +
      _title.getMaxIntrinsicWidth(height);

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
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// The widths a row of title parts takes: at its least, with only the trail
/// cut, and at its own size.
class TopNavigationTitleExtent {
  const new({
    required this.least,
    double? relaxed,
    double? scrolled,
    required this.natural,
  }) : relaxed = relaxed ?? natural,
       scrolled = scrolled ?? least;

  /// The width with the title cut to its floor and the trail at its least.
  final double least;

  /// The width with the title at its floor and the trail scrolled out of
  /// sight; the same as [least] where there is no trail.
  final double scrolled;

  /// The width with the trail at its least and the title in full; the same as
  /// [natural] where nothing but the title gives way.
  final double relaxed;

  /// The width with the trail and the title in full.
  final double natural;
}

/// Lays the parts of the title group out in one row, each at its own width but
/// the title, which takes the room the rest leave.
///
/// It measures each part by laying it out, never by an intrinsic query, so a
/// part may hold a layout builder. Library-internal: the barrel never exports
/// it.
class TopNavigationTitleGroup extends MultiChildRenderObjectWidget {
  const new({
    super.key,
    required this.gaps,
    this.titleIndex,
    required super.children,
  });

  /// The space in px before each child, in step with the children; the first
  /// has none.
  final List<double> gaps;

  /// The index of the title among the children, or null when there is none.
  final int? titleIndex;

  @override
  RenderTopNavigationTitleGroup createRenderObject(BuildContext context) =>
      RenderTopNavigationTitleGroup(
        gaps: gaps,
        titleIndex: titleIndex,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTopNavigationTitleGroup renderObject,
  ) {
    renderObject
      ..gaps = gaps
      ..titleIndex = titleIndex
      ..textDirection = Directionality.of(context);
  }
}

class _GroupParentData extends ContainerBoxParentData<RenderBox>;

/// What a layout pass of the title group decides: the sizes of its children,
/// its extent, and its own size.
class _GroupPlan {
  const new({required this.sizes, required this.extent, required this.size});

  final List<Size> sizes;
  final TopNavigationTitleExtent extent;
  final Size size;
}

/// The render object of [TopNavigationTitleGroup].
///
/// It lays the parts that do not shrink out at their own width, then the title
/// in the room they leave, and keeps the group's [extent] for its parent.
class RenderTopNavigationTitleGroup extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _GroupParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _GroupParentData> {
  new({
    required List<double> gaps,
    required int? titleIndex,
    required TextDirection textDirection,
  }) : _gaps = gaps,
       _titleIndex = titleIndex,
       _textDirection = textDirection;

  List<double> _gaps;
  set gaps(List<double> value) {
    if (listEquals(_gaps, value)) return;
    _gaps = value;
    markNeedsLayout();
  }

  int? _titleIndex;
  set titleIndex(int? value) {
    if (_titleIndex == value) return;
    _titleIndex = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  TopNavigationTitleExtent? _extent;

  /// The extent the latest layout found; it holds whatever width the group
  /// was laid out in.
  TopNavigationTitleExtent get extent => _extent!;

  /// The extent a dry layout under a height of [maxHeight] finds.
  TopNavigationTitleExtent dryExtent(double maxHeight) => _plan(
    BoxConstraints(maxHeight: maxHeight),
    ChildLayoutHelper.dryLayoutChild,
  ).extent;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _GroupParentData) {
      child.parentData = _GroupParentData();
    }
  }

  /// The sizes, extent, and row size under [constraints]; [layoutChild]
  /// measures a child. No part is asked for an intrinsic size but the title.
  _GroupPlan _plan(BoxConstraints constraints, ChildLayouter layoutChild) {
    final loose = constraints.loosen();
    final ownWidth = BoxConstraints(maxHeight: loose.maxHeight);
    final sizes = List.filled(childCount, Size.zero);
    var fixed = 0.0;
    var index = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      fixed += index == 0 ? 0 : _gaps[index];
      if (index != _titleIndex) {
        sizes[index] = layoutChild(child, ownWidth);
        fixed += sizes[index].width;
      }
      index++;
    }
    var titleWidth = 0.0;
    var titleLeast = 0.0;
    var titleNatural = 0.0;
    final titleIndex = _titleIndex;
    if (titleIndex != null) {
      final title = _childAt(titleIndex);
      titleNatural = title.getMaxIntrinsicWidth(loose.maxHeight);
      titleLeast = math.min(
        titleNatural,
        title.getMinIntrinsicWidth(loose.maxHeight),
      );
      sizes[titleIndex] = layoutChild(
        title,
        loose.copyWith(maxWidth: math.max(titleLeast, loose.maxWidth - fixed)),
      );
      titleWidth = sizes[titleIndex].width;
    }
    return _GroupPlan(
      sizes: sizes,
      extent: TopNavigationTitleExtent(
        least: fixed + titleLeast,
        natural: fixed + titleNatural,
      ),
      size: constraints.constrain(
        Size(
          fixed + titleWidth,
          sizes.fold(0.0, (tallest, size) => math.max(tallest, size.height)),
        ),
      ),
    );
  }

  RenderBox _childAt(int index) {
    var child = firstChild!;
    for (var step = 0; step < index; step++) {
      child = childAfter(child)!;
    }
    return child;
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _plan(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  void performLayout() {
    final plan = _plan(constraints, ChildLayoutHelper.layoutChild);
    size = plan.size;
    _extent = plan.extent;
    var start = 0.0;
    var index = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      start += index == 0 ? 0 : _gaps[index];
      final childSize = plan.sizes[index];
      final x = _textDirection == TextDirection.ltr
          ? start
          : size.width - start - childSize.width;
      (child.parentData! as _GroupParentData).offset = Offset(
        x,
        (size.height - childSize.height) / 2,
      );
      start += childSize.width;
      index++;
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _intrinsicWidth((child) => child.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _intrinsicWidth((child) => child.getMaxIntrinsicWidth(height));

  double _intrinsicWidth(double Function(RenderBox child) widthOf) {
    var total = 0.0;
    var index = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      total += (index == 0 ? 0 : _gaps[index]) + widthOf(child);
      index++;
    }
    return total;
  }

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
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// The widths a cell of a staged row takes: in full, with its first give-way
/// done, and at its floor.
class TopNavigationCellWidths {
  const new({
    required this.natural,
    required this.floor,
    required this.scrolled,
    required double Function() relaxedOf,
  }) : _relaxedOf = relaxedOf;

  /// The width with every part of the cell in full.
  final double natural;

  /// The least width the cell takes before anything of it clips or scrolls.
  final double floor;

  /// The least width the cell takes at all, with the trail scrolled.
  final double scrolled;

  final double Function() _relaxedOf;

  /// The width with the cell's first-yielding part at its least; read only
  /// when the row is short enough to reach it, since measuring it may ask a
  /// caller widget for an intrinsic width.
  double get relaxed => _relaxedOf();
}

/// A cell of a title row's slots that reports the widths it takes, so
/// the row can set the order its cells give way in.
abstract interface class TopNavigationStagedCell {
  /// The widths the latest layout found; they hold at any width the cell was
  /// laid out in, up to its own.
  TopNavigationCellWidths get widths;

  /// The widths a dry layout under [constraints] finds.
  TopNavigationCellWidths dryWidths(BoxConstraints constraints);
}

/// Lays the start cell of a row that shows a title out: `lead` at its own
/// width, then `cluster`, the title split or the title group, in the room the
/// lead leaves, less `inset` on each side of it.
///
/// Reports its widths from the cluster's extent, so the row can hold the title
/// at its floor. Library-internal: the barrel never exports it.
class TopNavigationStart extends MultiChildRenderObjectWidget {
  new({
    super.key,
    required this.gap,
    required this.inset,
    Widget? lead,
    required Widget cluster,
  }) : hasLead = lead != null,
       super(children: [?lead, cluster]);

  /// The space in px between the lead and the cluster.
  final double gap;

  /// The space in px on each side of the cluster.
  final double inset;

  /// Whether the first child is the lead.
  final bool hasLead;

  @override
  RenderTopNavigationStart createRenderObject(BuildContext context) =>
      RenderTopNavigationStart(
        gap: gap,
        inset: inset,
        hasLead: hasLead,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTopNavigationStart renderObject,
  ) {
    renderObject
      ..gap = gap
      ..inset = inset
      ..hasLead = hasLead
      ..textDirection = Directionality.of(context);
  }
}

class _StartParentData extends ContainerBoxParentData<RenderBox>;

/// What a layout pass of the start cell decides.
class _StartPlan {
  const new({
    required this.lead,
    required this.cluster,
    required this.taken,
    required this.size,
  });

  final Size lead;
  final Size cluster;

  /// The width the lead, its gap, and both insets take.
  final double taken;
  final Size size;
}

/// The render object of [TopNavigationStart].
class RenderTopNavigationStart extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _StartParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _StartParentData>
    implements TopNavigationStagedCell {
  new({
    required double gap,
    required double inset,
    required bool hasLead,
    required TextDirection textDirection,
  }) : _gap = gap,
       _inset = inset,
       _hasLead = hasLead,
       _textDirection = textDirection;

  double _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  double _inset;
  set inset(double value) {
    if (_inset == value) return;
    _inset = value;
    markNeedsLayout();
  }

  bool _hasLead;
  set hasLead(bool value) {
    if (_hasLead == value) return;
    _hasLead = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  TopNavigationCellWidths? _widths;

  @override
  TopNavigationCellWidths get widths => _widths!;

  RenderBox? get _lead => _hasLead ? firstChild : null;
  RenderBox get _cluster => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _StartParentData) {
      child.parentData = _StartParentData();
    }
  }

  TopNavigationCellWidths _widthsOf(
    double taken,
    TopNavigationTitleExtent extent,
  ) => TopNavigationCellWidths(
    natural: taken + extent.natural,
    floor: taken + extent.least,
    scrolled: taken + extent.scrolled,
    relaxedOf: () => taken + extent.relaxed,
  );

  /// The lead's size, the cluster's size in the room the lead leaves, and the
  /// start cell's size under [constraints]; [layoutChild] measures a child.
  _StartPlan _plan(BoxConstraints constraints, ChildLayouter layoutChild) {
    final loose = constraints.loosen();
    final lead = _lead;
    final leadSize = lead == null
        ? Size.zero
        : layoutChild(lead, BoxConstraints(maxHeight: loose.maxHeight));
    final taken = leadSize.width + (lead == null ? 0 : _gap) + 2 * _inset;
    final cluster = layoutChild(
      _cluster,
      loose.copyWith(maxWidth: math.max(0.0, loose.maxWidth - taken)),
    );
    return _StartPlan(
      lead: leadSize,
      cluster: cluster,
      taken: taken,
      size: constraints.constrain(
        Size(taken + cluster.width, math.max(leadSize.height, cluster.height)),
      ),
    );
  }

  TopNavigationTitleExtent _extentOf(double width) => switch (_cluster) {
    final RenderTopNavigationTitleSplit split => split.extent,
    final RenderTopNavigationTitleGroup group => group.extent,
    _ => TopNavigationTitleExtent(least: width, natural: width),
  };

  @override
  TopNavigationCellWidths dryWidths(BoxConstraints constraints) {
    final loose = BoxConstraints(maxHeight: constraints.maxHeight);
    final lead = _lead;
    final leadWidth = lead == null
        ? 0.0
        : lead.getDryLayout(loose).width + _gap;
    final taken = leadWidth + 2 * _inset;
    final cluster = _cluster;
    final extent = switch (cluster) {
      final RenderTopNavigationTitleSplit split => split.dryExtent(
        loose.maxHeight,
      ),
      final RenderTopNavigationTitleGroup group => group.dryExtent(
        loose.maxHeight,
      ),
      _ => TopNavigationTitleExtent(
        least: cluster.getDryLayout(loose).width,
        natural: cluster.getDryLayout(loose).width,
      ),
    };
    return _widthsOf(taken, extent);
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _plan(constraints, ChildLayoutHelper.dryLayoutChild).size;

  @override
  void performLayout() {
    final plan = _plan(constraints, ChildLayoutHelper.layoutChild);
    size = plan.size;
    _widths = _widthsOf(plan.taken, _extentOf(plan.cluster.width));
    final lead = _lead;
    if (lead != null) _place(lead, 0, plan.lead);
    _place(
      _cluster,
      plan.lead.width + (lead == null ? 0 : _gap) + _inset,
      plan.cluster,
    );
  }

  /// Puts [child] [start] from the cell's start edge, centered on its height.
  void _place(RenderBox child, double start, Size childSize) {
    final x = _textDirection == TextDirection.ltr
        ? start
        : size.width - start - childSize.width;
    (child.parentData! as _StartParentData).offset = Offset(
      x,
      (size.height - childSize.height) / 2,
    );
  }

  double _intrinsicWidth(double Function(RenderBox child) widthOf) {
    final lead = _lead;
    return (lead == null ? 0 : widthOf(lead) + _gap) +
        2 * _inset +
        widthOf(_cluster);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _intrinsicWidth((child) => child.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _intrinsicWidth((child) => child.getMaxIntrinsicWidth(height));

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
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// How many characters of the title the floor keeps before the ellipsis.
const int _floorCharacters = 4;

/// Answers the least width of [child] as the width of the first four
/// characters of [text] and an ellipsis in [style], so a title group that holds
/// it can shrink the title down to that and no further.
///
/// [child] is the one-line title; its other sizes pass through, and a title
/// narrower than its floor keeps its own width. Library internal: the barrel
/// never exports it.
class TopNavigationTitleFloor extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.text,
    required this.style,
    required Widget child,
  }) : super(child: child);

  /// The title the child paints.
  final String text;

  /// The style the title paints in.
  final TextStyle style;

  double _floorIn(BuildContext context) => breadcrumbLabelWidth(
    context,
    '${text.characters.take(_floorCharacters)}…',
    style,
  ).ceilToDouble();

  @override
  RenderTopNavigationTitleFloor createRenderObject(BuildContext context) =>
      RenderTopNavigationTitleFloor(floor: _floorIn(context));

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTopNavigationTitleFloor renderObject,
  ) {
    renderObject.floor = _floorIn(context);
  }
}

/// The render object of [TopNavigationTitleFloor].
class RenderTopNavigationTitleFloor extends RenderProxyBox {
  new({required double floor}) : _floor = floor;

  double _floor;
  set floor(double value) {
    if (_floor == value) return;
    _floor = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      math.min(_floor, getMaxIntrinsicWidth(height));
}
