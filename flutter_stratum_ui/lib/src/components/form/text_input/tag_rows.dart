import 'dart:math';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart'
    show
        BoxConstraints,
        ClipRectLayer,
        LayerHandle,
        MatrixUtils,
        PaintingContext,
        RenderBox,
        RenderObject,
        RenderProxyBox,
        RenderWrap,
        WrapParentData;
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/form/common/box_row.dart'
    show FirstRowReporter;
import 'package:flutter_stratum_ui/src/components/form/common/field_bar_layer.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// Shows [child], a horizontal wrap, at most [maxLines] runs high and scrolls
/// the rest.
///
/// The height is the sum of the first [maxLines] runs and the gaps between
/// them, plus the vertical [padding], read from the wrap's children at the
/// width the box gets, so a run that grows with the text scale grows the cap
/// with it. A run counts at most one row tall: a child that wraps its text
/// onto many lines counts as one line, and the rest scrolls inside the rows.
/// The padding sits inside the scroll view, so it scrolls away with the rows,
/// the rows clip at the box edge, and a scrollbar at that edge crosses only
/// the padding. The rows are one focus traversal group, so Tab orders them by
/// the box on screen and never by a row scrolled out of it.
///
/// The rows always offer their scroll actions to a screen reader. While
/// [isDragEnabled] is false, only a trackpad pan drags them, so a touch or
/// mouse drag moves the page that holds the box; the wheel scrolls the rows at
/// any time.
///
/// A press on the scrollbar stops there; any other press also reaches what is
/// stacked behind the rows, where the field puts its selection gestures.
@internal
class TagRows extends StatelessWidget {
  const new({
    super.key,
    required this.maxLines,
    required this.controller,
    required this.isDragEnabled,
    required this.isDisabled,
    required this.padding,
    required this.child,
  }) : assert(maxLines >= 1, 'maxLines must be at least 1.');

  /// The most runs the box shows before it scrolls.
  final int maxLines;

  /// The scroll position of the rows.
  final ScrollController controller;

  /// Whether a touch, stylus, or mouse drag scrolls the rows; false leaves
  /// such a drag to the page.
  final bool isDragEnabled;

  /// Whether the field is disabled, which draws no scrollbar part.
  final bool isDisabled;

  /// The space around the rows inside the scroll view, its end at least the
  /// room the scrollbar takes; the box height is the rows' plus its vertical
  /// part.
  final EdgeInsetsGeometry padding;

  /// The wrap, or a widget holding one, whose runs set the height.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final behavior = ScrollConfiguration.of(context);
    return _RowCap(
      maxLines: maxLines,
      padding: padding.resolve(Directionality.of(context)),
      child: FocusTraversalGroup(
        child: ScrollConfiguration(
          behavior: isDragEnabled
              ? behavior
              : behavior.copyWith(dragDevices: {PointerDeviceKind.trackpad}),
          // The bar wraps the padded scroll view, so it draws at the box edge
          // and a tag stays clear of it by the padding. A scroll view is as
          // wide as its content, so the content takes the full width, and
          // the bar stays at the box edge when every run is short of it.
          child: FieldBarLayer(
            // A mouse press outside the input's tap region drops its focus.
            child: TextFieldTapRegion(
              child: StratumScrollbar(
                controller: controller,
                customStyle: isDisabled ? disabledScrollbarStyle : null,
                child: FieldBarContent(
                  child: SingleChildScrollView(
                    controller: controller,
                    padding: padding,
                    child: SizedBox(width: double.infinity, child: child),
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

class _RowCap extends SingleChildRenderObjectWidget {
  const new({
    required this.maxLines,
    required this.padding,
    required super.child,
  });

  final int maxLines;

  final EdgeInsets padding;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderRowCap(maxLines, padding);

  @override
  void updateRenderObject(BuildContext context, _RenderRowCap renderObject) {
    renderObject
      ..maxLines = maxLines
      ..padding = padding;
  }
}

/// Lays its scroll view out at full height, then again at the height of the
/// first [maxLines] runs of the wrap inside it plus the vertical padding, and
/// reports the height of the first run.
class _RenderRowCap extends RenderProxyBox implements FirstRowReporter {
  new(this._maxLines, this._padding);

  int _maxLines;

  /// The padding the scroll view holds around the wrap: the wrap lays out
  /// inside it, and the cap adds its vertical part.
  EdgeInsets _padding;

  /// The size of the wrap's first run at the last layout; the row reads it
  /// during its own layout, when this box's size is not open to it.
  Size _firstRowSize = Size.zero;

  int get maxLines => _maxLines;

  set maxLines(int value) {
    if (value == _maxLines) return;
    _maxLines = value;
    markNeedsLayout();
  }

  set padding(EdgeInsets value) {
    if (value == _padding) return;
    _padding = value;
    markNeedsLayout();
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      child?.getDryLayout(_capped(constraints)) ?? constraints.smallest;

  @override
  double computeMinIntrinsicHeight(double width) =>
      _intrinsic(width, super.computeMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _intrinsic(width, super.computeMaxIntrinsicHeight(width));

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_capped(constraints), parentUsesSize: true);
    size = constraints.constrain(child.size);
    final firstRun =
        _heightOfRuns(_contentWidth(constraints.maxWidth), 1) ??
        max(0.0, child.size.height - _padding.vertical);
    _firstRowSize = Size(
      size.width,
      min(firstRun, max(0.0, size.height - _padding.top)),
    );
  }

  /// The first run, which stays at the top of the scroll view, one padding
  /// below its edge, whatever its scroll position.
  @override
  Rect firstRowIn(RenderBox ancestor) => MatrixUtils.transformRect(
    getTransformTo(ancestor),
    Offset(0, _padding.top) & _firstRowSize,
  );

  double _intrinsic(double width, double height) {
    final cap = _capAt(width);
    return cap == null ? height : min(height, cap);
  }

  /// [constraints] with the height held to the cap, else left open.
  BoxConstraints _capped(BoxConstraints constraints) {
    final cap = _capAt(constraints.maxWidth);
    return constraints.copyWith(
      minHeight: 0,
      maxHeight: cap == null
          ? double.infinity
          : min(cap, constraints.maxHeight),
    );
  }

  /// The height of the first [_maxLines] runs of the wrap under the child at
  /// [width] and the vertical padding, or null when the wrap has no more runs
  /// than that.
  double? _capAt(double width) {
    final runs = _heightOfRuns(_contentWidth(width), _maxLines);
    return runs == null ? null : runs + _padding.vertical;
  }

  /// The width the wrap gets inside the padding of a scroll view [width] wide.
  double _contentWidth(double width) => max(0.0, width - _padding.horizontal);

  /// The height of the first [runs] runs of the wrap under the child at
  /// [width], each run at most one row tall, or null when the wrap has no more
  /// runs than that and none is taller.
  ///
  /// Breaks the runs as [RenderWrap] does, from each wrap child's dry size, so
  /// it reads no size a layout may not read and needs no layout of the wrap.
  /// It stops at the first child of the run after the limit.
  double? _heightOfRuns(double width, int runs) {
    final wrap = child == null ? null : _wrapUnder(child!);
    if (wrap == null || wrap.direction != Axis.horizontal) return null;
    final open = BoxConstraints(maxWidth: width);
    var run = 1;
    var runWidth = 0.0;
    var runHeight = 0.0;
    var height = 0.0;
    var count = 0;
    var isCut = false;
    for (
      var item = wrap.firstChild;
      item != null;
      item = (item.parentData! as WrapParentData).nextSibling
    ) {
      final size = item.getDryLayout(open);
      final fits = count == 0 || runWidth + wrap.spacing + size.width <= width;
      if (!fits) {
        if (run == runs) return height + runHeight;
        height += runHeight + wrap.runSpacing;
        run++;
        runWidth = 0;
        runHeight = 0;
        count = 0;
      }
      final rowHeight = _rowHeightOf(item, size, width);
      isCut = isCut || rowHeight < size.height;
      runWidth += (count == 0 ? 0 : wrap.spacing) + size.width;
      runHeight = max(runHeight, rowHeight);
      count++;
    }
    return isCut ? height + runHeight : null;
  }

  /// The height of [item] on one row: its [size] at [width], unless the item
  /// filled the width and wrapped its text, then its height with no width
  /// limit.
  double _rowHeightOf(RenderBox item, Size size, double width) {
    if (size.width < width) return size.height;
    return min(size.height, item.getDryLayout(const BoxConstraints()).height);
  }

  static RenderWrap? _wrapUnder(RenderObject root) {
    if (root is RenderWrap) return root;
    RenderWrap? found;
    root.visitChildren((child) => found ??= _wrapUnder(child));
    return found;
  }
}

/// The render box of the [index]th child of the wrap under [root], or null
/// when there is none.
@internal
RenderBox? tagRowChildAt(RenderObject root, int index) {
  final wrap = _RenderRowCap._wrapUnder(root);
  var child = wrap?.firstChild;
  for (var i = 0; child != null && i < index; i++) {
    child = (child.parentData! as WrapParentData).nextSibling;
  }
  return child;
}

/// Lays [child] out at no less than [leastWidth], so a tag has the room its
/// own row needs, and clips what passes the width it is given.
///
/// Internal: no barrel exports this file.
@internal
class ClipBelow extends SingleChildRenderObjectWidget {
  const new({super.key, required this.leastWidth, required super.child});

  final double leastWidth;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderClipBelow(leastWidth);

  @override
  void updateRenderObject(BuildContext context, RenderClipBelow renderObject) {
    renderObject.leastWidth = leastWidth;
  }
}

/// The render object of [ClipBelow].
@internal
class RenderClipBelow extends RenderProxyBox {
  new(this._leastWidth);

  final _clipLayer = LayerHandle<ClipRectLayer>();
  double _leastWidth;
  bool _isClipped = false;

  set leastWidth(double value) {
    if (_leastWidth == value) return;
    _leastWidth = value;
    markNeedsLayout();
  }

  BoxConstraints _roomed(BoxConstraints constraints) => constraints.copyWith(
    maxWidth: max(constraints.maxWidth, _leastWidth),
    minWidth: min(constraints.minWidth, max(constraints.maxWidth, _leastWidth)),
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.smallest;
    return constraints.constrain(child.getDryLayout(_roomed(constraints)));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(_roomed(constraints), parentUsesSize: true);
    size = constraints.constrain(child.size);
    _isClipped = child.size.width > size.width;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_isClipped) {
      super.paint(context, offset);
      return;
    }
    _clipLayer.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
      oldLayer: _clipLayer.layer,
    );
  }

  @override
  void dispose() {
    _clipLayer.layer = null;
    super.dispose();
  }
}
