import 'dart:math' as math;

import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_corner_bend.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_direction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tabs/stratum_tabs_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tabs/tab_part.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The mark of the selected tab: the underline, or the selected fill and
/// border, drawn as its own layer under the tabs by [TabsStrip].
///
/// Library-internal: the barrel never exports it; tests read it.
class TabsIndicator extends StatelessWidget {
  const new({
    super.key,
    required this.tabsStyle,
    required this.step,
    required this.position,
    required this.count,
    this.direction = StratumTabsDirection.horizontal,
    required this.metrics,
  });

  /// The style of the bar.
  final StratumTabsStyle tabsStyle;

  /// The size step whose radius the mark takes.
  final WidgetSize step;

  /// The lengths of [step], unless the bar overrides them.
  final StratumTabsMetrics metrics;

  /// The place of the mark in tab indexes: a whole number sits it on that
  /// tab, a fraction part of the way to the next.
  final double position;

  /// The number of tabs in the bar.
  final int count;

  /// The axis of the bar, which sets the corners an outline mark takes.
  final StratumTabsDirection direction;

  /// The look of the mark of a selected tab at [step]: a line along the
  /// bottom edge for underline, else the style's fill and border over the
  /// corners of the tab.
  static WidgetStyle styleOf(
    StratumTheme theme, {
    required StratumTabsStyle tabsStyle,
    required WidgetSize step,
    required StratumTabsMetrics metrics,
    required int index,
    required int count,
    StratumTabsDirection direction = StratumTabsDirection.horizontal,
  }) {
    final border = theme.color.border;
    final tab = theme.color.background.control.tab;
    final press = theme.color.state.pressLight;
    final radius = TabPart.radiusOf(
      theme,
      tabsStyle: tabsStyle,
      step: step,
      index: index,
      count: count,
      direction: direction,
    );
    return switch (tabsStyle) {
      StratumTabsStyle.underline => WidgetStyle(
        border: Border(
          bottom: BorderSide(
            color: theme.color.text.defaults.primary,
            width: metrics.underlineThickness,
          ),
        ),
      ),
      StratumTabsStyle.filled => WidgetStyle(
        backgroundColor: tab,
        border: Border.all(color: border.defaults.normal),
        borderRadius: radius,
      ),
      StratumTabsStyle.shaded => WidgetStyle(
        backgroundColor: press,
        border: Border.all(color: border.control.shaded),
        borderRadius: radius,
      ),
      StratumTabsStyle.outline => WidgetStyle(
        backgroundColor: Color.alphaBlend(press, tab),
        border: TabPart.outsideBorder(border.defaults.hover),
        borderRadius: radius,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    // Only outline corners differ by tab, and an outline mark jumps, so no
    // corner ever lies between two tabs.
    return IgnorePointer(
      child: ContainerLayout(
        style: styleOf(
          StratumTheme.of(context),
          tabsStyle: tabsStyle,
          step: step,
          metrics: metrics,
          index: position.round(),
          count: count,
          direction: direction,
        ),
      ),
    );
  }
}

/// Marks the box a tab paints, so a [TabsStrip] and a [TabsTrack] size the
/// bar's paint to it and not to the larger footprint the tab's tap surface
/// pads the tab to.
///
/// Library-internal: the barrel never exports it; tests read it.
class TabPainted extends SingleChildRenderObjectWidget {
  const new({super.key, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => RenderTabPainted();
}

/// The render object of [TabPainted].
class RenderTabPainted extends RenderProxyBox {
  /// The size the box took in its last layout, readable by a box far above it,
  /// which [RenderBox.size] refuses.
  Size paintedSize = Size.zero;

  @override
  void performLayout() {
    super.performLayout();
    paintedSize = size;
  }
}

/// Holds the indicator of a [TabsStrip] and slides it between the boxes the
/// tabs paint as `position` moves, without the strip laying out again.
///
/// The slot is a layout boundary the size of the strip: each frame of the
/// slide lays out only the indicator, from the boxes the strip recorded at
/// its last layout.
///
/// Library-internal: the barrel never exports it; tests read it.
class TabsIndicatorSlot extends SingleChildRenderObjectWidget {
  const new({super.key, required this.position, required super.child});

  /// The place of the indicator, in tab indexes.
  final Animation<double> position;

  @override
  RenderTabsIndicatorSlot createRenderObject(BuildContext context) =>
      RenderTabsIndicatorSlot(position: position);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTabsIndicatorSlot renderObject,
  ) {
    renderObject.position = position;
  }
}

/// The render object of [TabsIndicatorSlot].
class RenderTabsIndicatorSlot extends RenderShiftedBox {
  new({required Animation<double> position})
    : _position = position,
      super(null);

  Animation<double> _position;
  set position(Animation<double> value) {
    if (_position == value) return;
    if (attached) _position.removeListener(markNeedsLayout);
    _position = value;
    if (attached) _position.addListener(markNeedsLayout);
    markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _position.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _position.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    final child = this.child;
    final strip = parent;
    if (child == null || strip is! RenderTabsStrip) return;
    final rects = strip.paintedRects;
    if (rects.isEmpty) return;
    final place = _position.value.clamp(0, rects.length - 1).toDouble();
    final rect = Rect.lerp(
      rects[place.floor()],
      rects[place.ceil()],
      place - place.floor(),
    )!;
    child.layout(BoxConstraints.tight(rect.size));
    (child.parentData! as BoxParentData).offset = rect.topLeft;
  }
}

/// Records the width its bar has, for the [TabsStrip] below a scroll view,
/// whose own width is unbounded, to share among its tabs.
///
/// Library-internal: the barrel never exports it.
class TabsRoom extends SingleChildRenderObjectWidget {
  const new({super.key, required this.shared, required super.child});

  /// Whether the tabs share this box's width.
  final bool shared;

  @override
  RenderTabsRoom createRenderObject(BuildContext context) =>
      RenderTabsRoom(shared: shared);

  @override
  void updateRenderObject(BuildContext context, RenderTabsRoom renderObject) {
    renderObject.shared = shared;
  }
}

/// The render object of [TabsRoom].
class RenderTabsRoom extends RenderProxyBox {
  new({required bool shared}) : _shared = shared;

  bool _shared;
  set shared(bool value) {
    if (_shared == value) return;
    _shared = value;
    markNeedsLayout();
  }

  /// The width the tabs share as of the last layout, or null for none.
  double? width;

  @override
  void performLayout() {
    final next = _shared && constraints.hasBoundedWidth
        ? constraints.maxWidth
        : null;
    if (next != width) {
      width = next;
      // The strip's own constraints do not change with this width.
      final strip = _stripBelow(this);
      if (strip != null) {
        invokeLayoutCallback<BoxConstraints>((_) => strip.markNeedsLayout());
      }
    }
    super.performLayout();
  }
}

/// The first [RenderTabsStrip] under [box], or null when none is.
RenderTabsStrip? _stripBelow(RenderObject box) {
  RenderTabsStrip? found;
  void visit(RenderObject object) {
    if (found != null) return;
    if (object is RenderTabsStrip) {
      found = object;
      return;
    }
    object.visitChildren(visit);
  }

  box.visitChildren(visit);
  return found;
}

/// Lays out an indicator and a line of tabs along `axis`: side by side in a
/// row, or stacked in a column whose tabs all take the width of the widest.
/// The tabs sit `gap` apart, centered on the cross axis of a row, and the
/// indicator sits between the tabs `position` falls between, at their size:
/// a whole `position` puts it under that tab, a fraction part of the way to
/// the next. The indicator takes the box each tab paints, never the larger
/// footprint its tap surface pads it to.
///
/// With `equalWidth`, every tab of a row is as wide as the widest one, or an
/// equal share of the width a [TabsRoom] above records, when that is wider.
///
/// A tap inside a tab's own footprint reaches that tab before the hit area a
/// neighbor's close button spills into it.
///
/// Library-internal: the barrel never exports it; tests read it.
class TabsStrip extends MultiChildRenderObjectWidget {
  new({
    super.key,
    this.axis = Axis.horizontal,
    this.equalWidth = false,
    required this.gap,
    required this.position,
    required Widget indicator,
    required List<Widget> tabs,
  }) : super(
         children: [
           TabsIndicatorSlot(position: position, child: indicator),
           ...tabs,
         ],
       );

  /// The axis the tabs lie along.
  final Axis axis;

  /// Whether the tabs of a row take one width; a column's tabs always do.
  final bool equalWidth;

  /// The space between two tabs in px.
  final double gap;

  /// The place of the indicator, in tab indexes.
  final Animation<double> position;

  @override
  RenderTabsStrip createRenderObject(BuildContext context) => RenderTabsStrip(
    axis: axis,
    equalWidth: equalWidth,
    gap: gap,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderTabsStrip renderObject) {
    renderObject
      ..axis = axis
      ..equalWidth = equalWidth
      ..gap = gap
      ..textDirection = Directionality.of(context);
  }
}

class _TabsStripParentData extends ContainerBoxParentData<RenderBox>;

/// The render object of [TabsStrip]: its first child is the indicator and
/// the rest are the tabs.
class RenderTabsStrip extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _TabsStripParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _TabsStripParentData> {
  new({
    required Axis axis,
    required bool equalWidth,
    required double gap,
    required TextDirection textDirection,
  }) : _axis = axis,
       _equalWidth = equalWidth,
       _gap = gap,
       _textDirection = textDirection;

  Axis _axis;
  Axis get axis => _axis;
  set axis(Axis value) {
    if (_axis == value) return;
    _axis = value;
    markNeedsLayout();
  }

  bool get _isVertical => axis == Axis.vertical;

  bool _equalWidth;
  set equalWidth(bool value) {
    if (_equalWidth == value) return;
    _equalWidth = value;
    markNeedsLayout();
  }

  bool get _isEqualRow => _equalWidth && !_isVertical;

  double _gap;
  double get gap => _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  TextDirection get textDirection => _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _TabsStripParentData) {
      child.parentData = _TabsStripParentData();
    }
  }

  List<RenderBox> get _tabs {
    final tabs = <RenderBox>[];
    var child = childAfter(firstChild!);
    while (child != null) {
      tabs.add(child);
      child = childAfter(child);
    }
    return tabs;
  }

  /// The constraints for measuring a tab before the bar knows its width: a
  /// row's tabs share its height limit; a column's tabs measure unbounded, so
  /// the widest sets the bar's width.
  BoxConstraints _measureConstraints(BoxConstraints constraints) => _isVertical
      ? const BoxConstraints()
      : BoxConstraints(maxHeight: constraints.maxHeight);

  /// The constraints for a tab of a column, or of a row of equal tabs: [width],
  /// tight.
  BoxConstraints _fixedWidthConstraints(
    double width,
    BoxConstraints constraints,
  ) =>
      _measureConstraints(constraints)
          .copyWith(minWidth: width, maxWidth: width);

  /// The width a [TabsRoom] above records for the tabs to share, or null.
  double? get _room {
    for (var up = parent; up != null; up = up.parent) {
      if (up is RenderTabsRoom) return up.width;
    }
    return null;
  }

  /// The width of each tab of a row of equal tabs: the widest one's, or an
  /// equal share of [_room] when that is wider; null when each tab keeps its
  /// own.
  double? _equalWidthOf(List<RenderBox> tabs, BoxConstraints constraints) {
    if (!_isEqualRow || tabs.isEmpty) return null;
    final measure = _measureConstraints(constraints);
    final widest = tabs.fold<double>(
      0,
      (widest, tab) => math.max(widest, tab.getDryLayout(measure).width),
    );
    final room = _room;
    if (room == null) return widest;
    return math.max(widest, (room - gap * (tabs.length - 1)) / tabs.length);
  }

  double _widestOf(List<Size> tabs, BoxConstraints constraints) =>
      constraints.constrainWidth(
        tabs.fold<double>(0, (widest, size) => math.max(widest, size.width)),
      );

  Size _sizeOf(List<Size> tabs, BoxConstraints constraints) {
    var main = gap * (tabs.length - 1);
    var cross = 0.0;
    for (final size in tabs) {
      main += _isVertical ? size.height : size.width;
      cross = math.max(cross, _isVertical ? size.width : size.height);
    }
    // Shares that add up to the room must not outgrow it by a rounding error,
    // which would leave the bar a hair to scroll.
    final room = _isEqualRow ? _room : null;
    if (room != null && (main - room).abs() < precisionErrorTolerance) {
      main = room;
    }
    return constraints.constrain(
      _isVertical ? Size(cross, main) : Size(main, cross),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final tabs = _tabs;
    final equal = _equalWidthOf(tabs, constraints);
    final measured = [
      for (final tab in tabs)
        tab.getDryLayout(
          equal == null
              ? _measureConstraints(constraints)
              : _fixedWidthConstraints(equal, constraints),
        ),
    ];
    if (!_isVertical) return _sizeOf(measured, constraints);
    final width = _widestOf(measured, constraints);
    return _sizeOf([
      for (final tab in tabs)
        tab.getDryLayout(_fixedWidthConstraints(width, constraints)),
    ], constraints);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      computeMaxIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) {
    final tabs = _tabs;
    if (_isVertical) {
      return tabs.fold<double>(
        0,
        (width, tab) =>
            math.max(width, tab.getMaxIntrinsicWidth(double.infinity)),
      );
    }
    final widths = [for (final tab in tabs) tab.getMaxIntrinsicWidth(height)];
    final widest = widths.fold<double>(0, math.max);
    return widths.fold<double>(
      gap * (tabs.length - 1),
      (sum, width) => sum + (_equalWidth ? widest : width),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      computeMaxIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) {
    final tabs = _tabs;
    if (_isVertical) {
      return tabs.fold<double>(
        gap * (tabs.length - 1),
        (sum, tab) => sum + tab.getMaxIntrinsicHeight(width),
      );
    }
    return tabs.fold<double>(
      0,
      (height, tab) =>
          math.max(height, tab.getMaxIntrinsicHeight(double.infinity)),
    );
  }

  /// How many times this box has laid out, counted in debug builds only.
  @visibleForTesting
  int layoutCount = 0;

  @override
  void performLayout() {
    assert(() {
      layoutCount++;
      return true;
    }(), 'counts layouts for tests in debug builds');
    final tabs = _tabs;
    final equal = _equalWidthOf(tabs, constraints);
    for (final tab in tabs) {
      tab.layout(
        equal == null
            ? _measureConstraints(constraints)
            : _fixedWidthConstraints(equal, constraints),
        parentUsesSize: true,
      );
    }
    if (_isVertical) {
      final width = _widestOf([for (final tab in tabs) tab.size], constraints);
      for (final tab in tabs) {
        tab.layout(
          _fixedWidthConstraints(width, constraints),
          parentUsesSize: true,
        );
      }
    }
    size = _sizeOf([for (final tab in tabs) tab.size], constraints);
    var cursor = 0.0;
    for (final tab in tabs) {
      (tab.parentData! as _TabsStripParentData).offset = _isVertical
          ? Offset(0, cursor)
          : Offset(
              textDirection == TextDirection.ltr
                  ? cursor
                  : size.width - cursor - tab.size.width,
              (size.height - tab.size.height) / 2,
            );
      cursor += (_isVertical ? tab.size.height : tab.size.width) + gap;
    }
    laidOutSize = size;
    final slot = firstChild!;
    if (tabs.isEmpty) {
      _paintedRects = const [];
      _paintedBounds = Rect.zero;
    } else {
      final painted = [for (final tab in tabs) _paintedRectOf(tab)];
      final bounds = painted
          .skip(1)
          .fold(painted.first, (a, b) => a.expandToInclude(b));
      if (!listEquals(painted, _paintedRects)) {
        _paintedRects = painted;
        invokeLayoutCallback<BoxConstraints>((_) => slot.markNeedsLayout());
      }
      // The track paints from these bounds and may sit above a boundary that
      // skips its layout, so it repaints when they change.
      if (bounds != _paintedBounds) {
        _paintedBounds = bounds;
        for (var up = parent; up != null; up = up.parent) {
          if (up is RenderTabsTrack) {
            up.markNeedsPaint();
            break;
          }
        }
      }
    }
    slot.layout(BoxConstraints.tight(size));
  }

  List<Rect> _paintedRects = const [];

  /// The size this box took in its last layout, readable by a box far above
  /// it, which [RenderBox.size] refuses.
  Size laidOutSize = Size.zero;

  /// The box each tab paints, in this box's coordinates, as of the last layout.
  List<Rect> get paintedRects => _paintedRects;

  Rect _paintedBounds = Rect.zero;

  /// The union of the boxes the tabs paint, in this box's coordinates, as of
  /// the last layout; empty with no tabs.
  Rect get paintedBounds => _paintedBounds;

  /// The box [tab] paints, in this box's coordinates: its [TabPainted] box,
  /// else the whole tab.
  Rect _paintedRectOf(RenderBox tab) {
    RenderTabPainted? found;
    void visit(RenderObject object) {
      if (found != null) return;
      if (object is RenderTabPainted) {
        found = object;
        return;
      }
      object.visitChildren(visit);
    }

    visit(tab);
    final painted = found;
    if (painted == null) {
      return (tab.parentData! as _TabsStripParentData).offset & tab.size;
    }
    return MatrixUtils.transformRect(
      painted.getTransformTo(this),
      Offset.zero & painted.paintedSize,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final tabs = _tabs.reversed.toList();
    final inside = [
      for (final tab in tabs)
        if (_boxOf(tab).contains(position)) tab,
    ];
    // A point inside a tab's own box is that tab's before it is a neighbor's
    // close button spill.
    for (final tab in inside) {
      if (_hitTab(result, tab, position)) return true;
    }
    for (final tab in tabs.where((tab) => !inside.contains(tab))) {
      if (_hitTab(result, tab, position)) return true;
    }
    return false;
  }

  Rect _boxOf(RenderBox tab) =>
      (tab.parentData! as _TabsStripParentData).offset & tab.size;

  bool _hitTab(BoxHitTestResult result, RenderBox tab, Offset position) =>
      result.addWithPaintOffset(
        offset: (tab.parentData! as _TabsStripParentData).offset,
        position: position,
        hitTest: (result, transformed) =>
            tab.hitTest(result, position: transformed),
      );
}

/// Paints the track of a tab bar under its `child`: the box the bar's fill or
/// hairline paints in, `inset` larger on every side than the boxes the tabs
/// paint, and as long as the child along the bar.
///
/// The box takes the child's size plus the inset. The track is painted from
/// the boxes the tabs paint, never from the footprint a tab's tap surface pads
/// the tabs to, so that padding adds only unpainted space around it. It is
/// drawn when the box paints, from what the strip below laid out, so it stays
/// right when only the tabs change.
///
/// Library-internal: the barrel never exports it; tests read it.
class TabsTrack extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.inset,
    required this.axis,
    this.decoration,
    required super.child,
  });

  /// The space the track adds around the boxes the tabs paint.
  final EdgeInsets inset;

  /// The axis the tabs lie along.
  final Axis axis;

  /// What the track paints, or null for none.
  final BoxDecoration? decoration;

  @override
  RenderTabsTrack createRenderObject(BuildContext context) =>
      RenderTabsTrack(inset: inset, axis: axis, decoration: decoration);

  @override
  void updateRenderObject(BuildContext context, RenderTabsTrack renderObject) {
    renderObject
      ..inset = inset
      ..axis = axis
      ..decoration = decoration;
  }
}

/// The render object of [TabsTrack].
class RenderTabsTrack extends RenderShiftedBox {
  new({
    required EdgeInsets inset,
    required Axis axis,
    required BoxDecoration? decoration,
  }) : _inset = inset,
       _axis = axis,
       _decoration = decoration,
       super(null);

  EdgeInsets _inset;
  set inset(EdgeInsets value) {
    if (_inset == value) return;
    _inset = value;
    markNeedsLayout();
  }

  Axis _axis;
  set axis(Axis value) {
    if (_axis == value) return;
    _axis = value;
    markNeedsPaint();
  }

  BoxDecoration? _decoration;
  set decoration(BoxDecoration? value) {
    if (_decoration == value) return;
    _decoration = value;
    _dropPainter();
    markNeedsPaint();
  }

  /// The painter of the decoration with the radius it last painted.
  BoxPainter? _painter;
  BorderRadius? _paintedRadius;

  @override
  double computeMinIntrinsicWidth(double height) =>
      (child?.getMinIntrinsicWidth(math.max(0, height - _inset.vertical)) ??
          0) +
      _inset.horizontal;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      (child?.getMaxIntrinsicWidth(math.max(0, height - _inset.vertical)) ??
          0) +
      _inset.horizontal;

  @override
  double computeMinIntrinsicHeight(double width) =>
      (child?.getMinIntrinsicHeight(math.max(0, width - _inset.horizontal)) ??
          0) +
      _inset.vertical;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      (child?.getMaxIntrinsicHeight(math.max(0, width - _inset.horizontal)) ??
          0) +
      _inset.vertical;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) {
      return constraints.constrain(_inset.collapsedSize);
    }
    return constraints.constrain(
      _inset.inflateSize(child.getDryLayout(constraints.deflate(_inset))),
    );
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => null;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.constrain(Size(_inset.horizontal, _inset.vertical));
      return;
    }
    child.layout(constraints.deflate(_inset), parentUsesSize: true);
    size = constraints.constrain(_inset.inflateSize(child.size));
    (child.parentData! as BoxParentData).offset = _inset.topLeft;
  }

  /// The box the track paints in, in this box's coordinates, as of the last
  /// layout. A horizontal bar's track spans the whole box and ends across the
  /// bar with the boxes the tabs paint plus the inset. A vertical bar's track
  /// also ends with the first and last box the tabs paint, unless the bar
  /// scrolls, which fills its box.
  Rect get trackRect {
    final strip = _stripBelow(this);
    if (strip == null) return Offset.zero & size;
    final painted = strip.paintedBounds.shift(_offsetOf(strip));
    final horizontal = _axis == Axis.horizontal;
    if (horizontal) {
      return Rect.fromLTRB(
        0,
        painted.top - _inset.top,
        size.width,
        painted.bottom + _inset.bottom,
      );
    }
    final scrolls =
        strip.laidOutSize.height > size.height - _inset.vertical + 0.001;
    return Rect.fromLTRB(
      math.max(0.0, painted.left - _inset.left),
      scrolls ? 0.0 : math.max(0.0, painted.top - _inset.top),
      math.min(size.width, painted.right + _inset.right),
      scrolls
          ? size.height
          : math.min(size.height, painted.bottom + _inset.bottom),
    );
  }

  /// Where [descendant] sits in this box, summing the offsets each box above it
  /// gives it. A scroll view above it keeps its scroll position out of that
  /// sum, which is only the offset across the bar.
  Offset _offsetOf(RenderObject descendant) {
    var offset = Offset.zero;
    for (
      RenderObject? node = descendant;
      node != null && node != this;
      node = node.parent
    ) {
      final data = node.parentData;
      if (data is BoxParentData) offset += data.offset;
    }
    return offset;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final decoration = _decoration;
    if (decoration != null && child != null) {
      final rect = trackRect;
      _painterFor(decoration, rect).paint(
        context.canvas,
        offset + rect.topLeft,
        ImageConfiguration(size: rect.size),
      );
    }
    super.paint(context, offset);
  }

  /// The painter of [decoration] with its corners bent at [rect] by the
  /// proxy the tabs put right above the track inside a modal layout.
  BoxPainter _painterFor(BoxDecoration decoration, Rect rect) {
    final proxy = parent;
    final own = decoration.borderRadius?.resolve(null);
    final radius = proxy is RenderBentRadius && own != null
        ? proxy.resolve(own, within: rect)
        : own;
    if (radius != _paintedRadius) _dropPainter();
    _paintedRadius = radius;
    final painted = radius == own
        ? decoration
        : decoration.copyWith(borderRadius: radius);
    return _painter ??= painted.createBoxPainter(markNeedsPaint);
  }

  void _dropPainter() {
    _painter?.dispose();
    _painter = null;
    _paintedRadius = null;
  }

  @override
  void detach() {
    _dropPainter();
    super.detach();
  }
}
