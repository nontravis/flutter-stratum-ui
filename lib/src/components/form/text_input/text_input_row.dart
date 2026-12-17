part of 'text_input.dart';

/// How a part of the box row takes width.
enum _RowPart {
  /// Keeps its natural width.
  fixed,

  /// Takes the width the other parts leave.
  value,

  /// Keeps its natural width until the value has none left, then shrinks.
  shrinkable,

  /// Keeps its natural width until the value has only its reserve left, then
  /// shrinks, so the value keeps room to type.
  bounded,

  /// Keeps its natural width and draws nothing the value must stay off, so
  /// the value paints under it.
  space,
}

/// Marks one child of [_BoxRow] with its [_RowPart].
class _RowSlot extends ParentDataWidget<_BoxRowParentData> {
  const new({required this.part, required super.child});

  final _RowPart part;

  @override
  void applyParentData(RenderObject renderObject) {
    final data = renderObject.parentData! as _BoxRowParentData;
    if (data.part == part) return;
    data.part = part;
    renderObject.parent?.markNeedsLayout();
  }

  @override
  Type get debugTypicalAncestorWidgetClass => _BoxRow;
}

class _BoxRowParentData extends ContainerBoxParentData<RenderBox> {
  _RowPart part = _RowPart.fixed;
}

/// The box row: its parts in reading order, each stretched to the row
/// height. The value narrows first, down to [valueReserve]; the bounded parts
/// give up width beyond that, the start one first, down to the least each
/// reports; once the value has no width
/// left, the shrinkable parts give up width, the start one first. Parts that
/// still do not fit clip at the row edge, marked in debug as a flex row marks
/// them.
/// The value paints under the space beside it and clips at the near edge of
/// the nearest part, or [borderInset] in from the row edge with no part.
class _BoxRow extends MultiChildRenderObjectWidget {
  const new({
    required this.borderInset,
    required this.valueReserve,
    required super.children,
  });

  /// How far the box border reaches into the row on each side.
  final double borderInset;

  /// The width the bounded parts leave the value.
  final double valueReserve;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderBoxRow(Directionality.of(context), borderInset, valueReserve);

  @override
  void updateRenderObject(BuildContext context, _RenderBoxRow renderObject) {
    renderObject
      ..textDirection = Directionality.of(context)
      ..borderInset = borderInset
      ..valueReserve = valueReserve;
  }
}

class _RenderBoxRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BoxRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BoxRowParentData>,
        DebugOverflowIndicatorMixin {
  new(this._textDirection, this._borderInset, this._valueReserve);

  final _clipRectLayer = LayerHandle<ClipRectLayer>();
  final _valueClipLayer = LayerHandle<ClipRectLayer>();

  /// How far the parts that cannot shrink reach past the row width.
  double _overflow = 0;

  bool get _hasOverflow => _overflow > precisionErrorTolerance;

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  double _borderInset;
  set borderInset(double value) {
    if (_borderInset == value) return;
    _borderInset = value;
    markNeedsPaint();
  }

  double _valueReserve;
  set valueReserve(double value) {
    if (_valueReserve == value) return;
    _valueReserve = value;
    markNeedsLayout();
  }

  // MARK: - Intrinsics

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BoxRowParentData) {
      child.parentData = _BoxRowParentData();
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _sum((child) => child.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _sum((child) => child.getMaxIntrinsicWidth(height));

  /// The tallest part at the width the row gives it, so a value that wraps at
  /// this width asks for its wrapped height.
  @override
  double computeMinIntrinsicHeight(double width) => _tallestAt(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _tallestAt(width);

  // MARK: - Layout

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final widths = _widths(constraints.maxWidth);
    return Size(
      _rowWidth(constraints, widths),
      _rowHeight(constraints, widths),
    );
  }

  @override
  void performLayout() {
    assert(() {
      if (!constraints.hasBoundedWidth) _reportUnboundedWidth();
      return true;
    }(), 'reports a parent of unbounded width in debug builds');
    final widths = _widths(constraints.maxWidth);
    final height = _rowHeight(constraints, widths);
    final width = _rowWidth(constraints, widths);
    var offset = 0.0;
    var index = 0;
    var child = firstChild;
    while (child != null) {
      final childWidth = widths[index];
      child.layout(
        BoxConstraints.tightFor(width: childWidth, height: height),
        parentUsesSize: true,
      );
      final x = _textDirection == TextDirection.ltr
          ? offset
          : width - offset - childWidth;
      (child.parentData! as _BoxRowParentData).offset = Offset(x, 0);
      offset += childWidth;
      index++;
      child = childAfter(child);
    }
    _overflow = max(0, offset - width);
    size = Size(width, height);
  }

  /// The value's baseline: every part sits at the row top.
  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (_partOf(child) == _RowPart.value) {
        return child.getDistanceToActualBaseline(baseline);
      }
    }
    return null;
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final widths = _widths(constraints.maxWidth);
    final height = _rowHeight(constraints, widths);
    var index = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (_partOf(child) == _RowPart.value) {
        return child.getDryBaseline(
          BoxConstraints.tightFor(width: widths[index], height: height),
          baseline,
        );
      }
      index++;
    }
    return null;
  }

  /// The width of each child in reading order.
  List<double> _widths(double available) {
    final widths = <double>[];
    final parts = <_RowPart>[];
    final floors = <double>[];
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final part = _partOf(child);
      parts.add(part);
      floors.add(
        part == _RowPart.bounded
            ? child.getMinIntrinsicWidth(double.infinity)
            : 0,
      );
      widths.add(
        part == _RowPart.value
            ? 0
            : child.getMaxIntrinsicWidth(double.infinity),
      );
    }
    if (!available.isFinite) return widths;
    var taken = widths.fold<double>(0, (sum, width) => sum + width);
    final valueIndex = parts.indexOf(_RowPart.value);
    var squeeze = taken - (available - _valueReserve);
    for (var i = 0; i < widths.length && squeeze > 0; i++) {
      if (parts[i] != _RowPart.bounded) continue;
      final cut = min(squeeze, max(0, widths[i] - floors[i]));
      widths[i] -= cut;
      squeeze -= cut;
      taken -= cut;
    }
    if (taken <= available) {
      if (valueIndex >= 0) widths[valueIndex] = available - taken;
      return widths;
    }
    var excess = taken - available;
    for (var i = 0; i < widths.length && excess > 0; i++) {
      if (parts[i] != _RowPart.shrinkable) continue;
      final cut = min(excess, widths[i]);
      widths[i] -= cut;
      excess -= cut;
    }
    return widths;
  }

  double _rowWidth(BoxConstraints constraints, List<double> widths) =>
      constraints.maxWidth.isFinite
      ? constraints.maxWidth
      : constraints.constrainWidth(
          widths.fold<double>(0, (sum, width) => sum + width),
        );

  /// The tight height, or else the tallest part at its width, so the dry
  /// layout and the layout agree.
  double _rowHeight(BoxConstraints constraints, List<double> widths) {
    if (constraints.hasTightHeight) return constraints.maxHeight;
    return constraints.constrainHeight(_tallest(widths));
  }

  /// The tallest part, each measured at its width in [widths].
  double _tallest(List<double> widths) {
    var tallest = 0.0;
    var index = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      tallest = max(tallest, child.getMaxIntrinsicHeight(widths[index]));
      index++;
    }
    return tallest;
  }

  double _sum(double Function(RenderBox child) measure) {
    var total = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      total += measure(child);
    }
    return total;
  }

  /// The tallest part at [width]; at an unbounded width every part sits on
  /// one line.
  double _tallestAt(double width) => _tallest(
    width.isFinite ? _widths(width) : List.filled(childCount, double.infinity),
  );

  _RowPart _partOf(RenderBox child) =>
      (child.parentData! as _BoxRowParentData).part;

  /// Reports a parent that gives the row no finite width; the value then
  /// lays out at width 0.
  void _reportUnboundedWidth() => FlutterError.reportError(
    FlutterErrorDetails(
      exception: FlutterError.fromParts([
        ErrorSummary('A StratumTextInput was given an unbounded width.'),
        ErrorDescription(
          'Its value takes the width its items leave, so the field needs a '
          'finite width from its parent. A Row or a horizontal scroll view '
          'gives none, and the value gets no width.',
        ),
        ErrorHint(
          'Wrap the field in an Expanded or a SizedBox, or give it a '
          'customWidth.',
        ),
      ]),
      library: 'stratum_ui',
    ),
  );

  // MARK: - Paint and hit test

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_hasOverflow) {
      _paintParts(context, offset);
      return;
    }
    if (size.isEmpty) return;
    _clipRectLayer.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      _paintParts,
      oldLayer: _clipRectLayer.layer,
    );
    assert(() {
      paintOverflowIndicator(
        context,
        offset,
        Offset.zero & size,
        _textDirection == TextDirection.ltr
            ? Rect.fromLTWH(0, 0, size.width + _overflow, 0)
            : Rect.fromLTWH(-_overflow, 0, size.width + _overflow, 0),
        overflowHints: [
          ErrorDescription(
            'The items of this StratumTextInput that cannot shrink are wider '
            'than the field, so the field clips them at its end edge.',
          ),
          ErrorHint(
            'Give the field more width, a smaller size, or fewer acting '
            'items.',
          ),
        ],
      );
      return true;
    }(), 'marks an overflow in debug builds');
  }

  /// Paints every part in reading order, the value inside its own clip.
  void _paintParts(PaintingContext context, Offset offset) {
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final part = child;
      final partOffset = _rectOf(part).topLeft;
      if (_partOf(part) != _RowPart.value) {
        context.paintChild(part, offset + partOffset);
        continue;
      }
      _valueClipLayer.layer = context.pushClipRect(
        needsCompositing,
        offset,
        _valueClip(part),
        (context, offset) => context.paintChild(part, offset + partOffset),
        oldLayer: _valueClipLayer.layer,
      );
    }
  }

  /// The rect [value] paints in: the row height, between the near edges of
  /// the parts beside it, or [_borderInset] in from a row edge with no part.
  Rect _valueClip(RenderBox value) {
    final before = _partBeside(value, after: false);
    final after = _partBeside(value, after: true);
    final isLeftToRight = _textDirection == TextDirection.ltr;
    final leftPart = isLeftToRight ? before : after;
    final rightPart = isLeftToRight ? after : before;
    return Rect.fromLTRB(
      leftPart == null ? _borderInset : _rectOf(leftPart).right,
      0,
      rightPart == null ? size.width - _borderInset : _rectOf(rightPart).left,
      size.height,
    );
  }

  /// The nearest child that is not space, after or before [value] in
  /// reading order.
  RenderBox? _partBeside(RenderBox value, {required bool after}) {
    var child = after ? childAfter(value) : childBefore(value);
    while (child != null && _partOf(child) == _RowPart.space) {
      child = after ? childAfter(child) : childBefore(child);
    }
    return child;
  }

  Rect _rectOf(RenderBox child) =>
      (child.parentData! as _BoxRowParentData).offset & child.size;

  @override
  Rect? describeApproximatePaintClip(RenderObject child) {
    final row = _hasOverflow ? Offset.zero & size : null;
    if (child is! RenderBox || _partOf(child) != _RowPart.value) return row;
    final value = _valueClip(child);
    return row == null ? value : value.intersect(row);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void dispose() {
    _clipRectLayer.layer = null;
    _valueClipLayer.layer = null;
    super.dispose();
  }
}
