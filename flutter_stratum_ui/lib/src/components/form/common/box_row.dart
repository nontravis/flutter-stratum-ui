import 'dart:collection';
import 'dart:math';

import 'package:flutter/foundation.dart' show precisionErrorTolerance;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';

/// How a part of the box row takes width.
///
/// Internal: no barrel exports this file.
@internal
enum RowPart {
  /// Keeps its natural width.
  fixed,

  /// Takes the width the other parts leave.
  value,

  /// Keeps its natural width until the value has none left, then shrinks.
  shrinkable,

  /// Keeps its natural width until the value has only its reserve left, then
  /// shrinks, so the value keeps room to type.
  bounded,

  /// Shrinks as a bounded part does, but before every bounded part, and
  /// shares the cut with the other yielding parts, the widest first.
  yielding,

  /// Keeps its natural width and draws nothing the value must stay off, so
  /// the value paints under it.
  space,
}

/// A render box inside the value of a [BoxRow] that reports where its first
/// row sits, so the row can center its other parts on that row.
@internal
abstract interface class FirstRowReporter {
  /// The first row's rect in [ancestor]'s coordinates.
  Rect firstRowIn(RenderBox ancestor);
}

/// Marks one child of [BoxRow] with its [RowPart].
@internal
class RowSlot extends ParentDataWidget<BoxRowParentData> {
  const new({super.key, required this.part, required super.child});

  final RowPart part;

  @override
  void applyParentData(RenderObject renderObject) {
    final data = renderObject.parentData! as BoxRowParentData;
    if (data.part == part) return;
    data.part = part;
    renderObject.parent?.markNeedsLayout();
  }

  @override
  Type get debugTypicalAncestorWidgetClass => BoxRow;
}

/// The parent data of a [BoxRow] child.
@internal
class BoxRowParentData extends ContainerBoxParentData<RenderBox> {
  RowPart part = RowPart.fixed;
}

/// The box row: its parts in reading order, each stretched to the row
/// height. The value narrows first, down to [valueReserve]; the yielding
/// parts give up width beyond that, the widest first, then the bounded parts,
/// the start one first, each down to the least it reports; once the value has
/// no width
/// left, the shrinkable parts give up width, the start one first. Parts that
/// still do not fit clip at the row edge, marked in debug as a flex row marks
/// them.
/// The value paints under the space beside it and clips at the near edge of
/// the nearest part, or [borderInset] in from the row edge with no part.
///
/// With [bandMinHeight] set, the row also measures a band at the top: the
/// height whose middle is the middle of the value's first row, at least
/// [bandMinHeight] and at most the row height. A [BandCenter] in a part
/// centers on the band instead of on the row, so a part stretched over many
/// rows keeps the content where a one-row box holds it.
///
/// Internal: no barrel exports this file.
@internal
class BoxRow extends MultiChildRenderObjectWidget {
  const new({
    super.key,
    required this.fieldName,
    required this.borderInset,
    required this.valueReserve,
    this.bandMinHeight,
    required super.children,
  });

  /// The name of the widget that draws the row, for its debug messages.
  final String fieldName;

  /// How far the box border reaches into the row on each side.
  final double borderInset;

  /// The width the bounded parts leave the value.
  final double valueReserve;

  /// The least band height; null measures no band.
  final double? bandMinHeight;

  @override
  RenderObject createRenderObject(BuildContext context) => RenderBoxRow(
    Directionality.of(context),
    fieldName,
    borderInset,
    valueReserve,
    bandMinHeight,
  );

  @override
  void updateRenderObject(BuildContext context, RenderBoxRow renderObject) {
    renderObject
      ..textDirection = Directionality.of(context)
      ..fieldName = fieldName
      ..borderInset = borderInset
      ..valueReserve = valueReserve
      ..bandMinHeight = bandMinHeight;
  }
}

/// The render object of [BoxRow].
@internal
class RenderBoxRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, BoxRowParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, BoxRowParentData>,
        DebugOverflowIndicatorMixin {
  new(
    this._textDirection,
    this._fieldName,
    this._borderInset,
    this._valueReserve,
    this._bandMinHeight,
  );

  final _clipRectLayer = LayerHandle<ClipRectLayer>();
  final _valueClipLayer = LayerHandle<ClipRectLayer>();

  /// The [RenderBandCenter]s below that registered with this row.
  final Set<RenderBandCenter> _bandBoxes = HashSet.identity();

  /// How far the parts that cannot shrink reach past the row width.
  double _overflow = 0;

  bool get _hasOverflow => _overflow > precisionErrorTolerance;

  /// The band height the last layout measured; null with no band.
  double? bandHeight;

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  String _fieldName;
  set fieldName(String value) => _fieldName = value;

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

  double? _bandMinHeight;
  set bandMinHeight(double? value) {
    if (_bandMinHeight == value) return;
    _bandMinHeight = value;
    markNeedsLayout();
  }

  // MARK: - Intrinsics

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! BoxRowParentData) {
      child.parentData = BoxRowParentData();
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

  /// Lays the value out first, so the band is known when the other parts
  /// lay out.
  @override
  void performLayout() {
    assert(() {
      if (!constraints.hasBoundedWidth) _reportUnboundedWidth();
      return true;
    }(), 'reports a parent of unbounded width in debug builds');
    final widths = _widths(constraints.maxWidth);
    final height = _rowHeight(constraints, widths);
    final width = _rowWidth(constraints, widths);
    final children = <RenderBox>[
      for (var child = firstChild; child != null; child = childAfter(child))
        child,
    ];
    final xs = <double>[];
    var offset = 0.0;
    for (final childWidth in widths) {
      xs.add(
        _textDirection == TextDirection.ltr
            ? offset
            : width - offset - childWidth,
      );
      offset += childWidth;
    }
    void place(int index) {
      children[index].layout(
        BoxConstraints.tightFor(width: widths[index], height: height),
        parentUsesSize: true,
      );
      (children[index].parentData! as BoxRowParentData).offset = Offset(
        xs[index],
        0,
      );
    }

    final valueIndex = children.indexWhere(
      (child) => _partOf(child) == RowPart.value,
    );
    if (valueIndex >= 0) place(valueIndex);
    size = Size(width, height);
    bandHeight = _measureBand(valueIndex < 0 ? null : children[valueIndex]);
    for (var index = 0; index < children.length; index++) {
      if (index != valueIndex) place(index);
    }
    for (final box in _bandBoxes) {
      if (box.hasSize) box.centerOnBand();
    }
    _overflow = max(0, offset - width);
  }

  /// The band: twice the distance from the row top to the middle of the
  /// value's first row, held between [_bandMinHeight] and the row height;
  /// null when the row measures none.
  double? _measureBand(RenderBox? value) {
    final least = _bandMinHeight;
    if (least == null) return null;
    final reporter = value == null ? null : _firstRowReporterUnder(value);
    final band = reporter == null
        ? least
        : max(least, 2 * reporter.firstRowIn(this).center.dy);
    return min(band, size.height);
  }

  static FirstRowReporter? _firstRowReporterUnder(RenderObject root) {
    if (root case final FirstRowReporter reporter) return reporter;
    FirstRowReporter? found;
    root.visitChildren((child) => found ??= _firstRowReporterUnder(child));
    return found;
  }

  /// The value's baseline: every part sits at the row top.
  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (_partOf(child) == RowPart.value) {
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
      if (_partOf(child) == RowPart.value) {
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
    final parts = <RowPart>[];
    final floors = <double>[];
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final part = _partOf(child);
      parts.add(part);
      floors.add(
        part == RowPart.bounded || part == RowPart.yielding
            ? child.getMinIntrinsicWidth(double.infinity)
            : 0,
      );
      widths.add(
        part == RowPart.value ? 0 : child.getMaxIntrinsicWidth(double.infinity),
      );
    }
    if (!available.isFinite) return widths;
    var taken = widths.fold<double>(0, (sum, width) => sum + width);
    final valueIndex = parts.indexOf(RowPart.value);
    var squeeze = taken - (available - _valueReserve);
    if (squeeze > 0) {
      final yielded = _cutWidestFirst(widths, parts, floors, squeeze);
      squeeze -= yielded;
      taken -= yielded;
    }
    for (var i = 0; i < widths.length && squeeze > 0; i++) {
      if (parts[i] != RowPart.bounded) continue;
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
      if (parts[i] != RowPart.shrinkable) continue;
      final cut = min(excess, widths[i]);
      widths[i] -= cut;
      excess -= cut;
    }
    return widths;
  }

  /// Cuts up to [squeeze] from the yielding parts down to one shared width,
  /// so the widest gives up width first, each kept at its floor; returns the
  /// width cut.
  static double _cutWidestFirst(
    List<double> widths,
    List<RowPart> parts,
    List<double> floors,
    double squeeze,
  ) {
    final yielding = [
      for (var i = 0; i < widths.length; i++)
        if (parts[i] == RowPart.yielding) i,
    ];
    if (yielding.isEmpty) return 0;
    final level = _sharedWidth(
      [for (final i in yielding) widths[i]],
      [for (final i in yielding) floors[i]],
      squeeze,
    );
    var cut = 0.0;
    for (final i in yielding) {
      final kept = max(floors[i], min(widths[i], level));
      cut += widths[i] - kept;
      widths[i] = kept;
    }
    return cut;
  }

  /// The width that cutting every one of [widths] down to, but no part below
  /// its floor, cuts [squeeze] in all; 0 when even every floor cuts less.
  ///
  /// The cut falls in straight lines between the widths and floors, so the
  /// width is found on the line that crosses [squeeze].
  static double _sharedWidth(
    List<double> widths,
    List<double> floors,
    double squeeze,
  ) {
    double cutAt(double level) {
      var cut = 0.0;
      for (var i = 0; i < widths.length; i++) {
        cut += max(0.0, widths[i] - max(level, floors[i]));
      }
      return cut;
    }

    final breaks = {...widths, ...floors, 0.0}.toList()
      ..sort((a, b) => b.compareTo(a));
    var upper = breaks.first;
    var upperCut = 0.0;
    for (final lower in breaks.skip(1)) {
      final lowerCut = cutAt(lower);
      if (lowerCut >= squeeze) {
        return upper -
            (squeeze - upperCut) * (upper - lower) / (lowerCut - upperCut);
      }
      upper = lower;
      upperCut = lowerCut;
    }
    return 0;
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

  RowPart _partOf(RenderBox child) =>
      (child.parentData! as BoxRowParentData).part;

  /// Reports a parent that gives the row no finite width; the value then
  /// lays out at width 0.
  void _reportUnboundedWidth() => FlutterError.reportError(
    FlutterErrorDetails(
      exception: FlutterError.fromParts([
        ErrorSummary('A $_fieldName was given an unbounded width.'),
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
            'The items of this $_fieldName that cannot shrink are wider '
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
      if (_partOf(part) != RowPart.value) {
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
    while (child != null && _partOf(child) == RowPart.space) {
      child = after ? childAfter(child) : childBefore(child);
    }
    return child;
  }

  Rect _rectOf(RenderBox child) =>
      (child.parentData! as BoxRowParentData).offset & child.size;

  @override
  Rect? describeApproximatePaintClip(RenderObject child) {
    final row = _hasOverflow ? Offset.zero & size : null;
    if (child is! RenderBox || _partOf(child) != RowPart.value) return row;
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

/// Centers [child] on the band of the [BoxRow] above it, else on its own
/// height.
///
/// The child takes its own width when [shrinksWidth] is set, else the width
/// it is given, and sits in the middle of that width. A row that measures a
/// new band moves the child without laying it out again.
///
/// Internal: no barrel exports this file.
@internal
class BandCenter extends SingleChildRenderObjectWidget {
  const new({super.key, this.shrinksWidth = true, required Widget super.child});

  /// Whether the box takes the child's width instead of the width it is
  /// given.
  final bool shrinksWidth;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderBandCenter(shrinksWidth);

  @override
  void updateRenderObject(BuildContext context, RenderBandCenter renderObject) {
    renderObject.shrinksWidth = shrinksWidth;
  }
}

/// The render object of [BandCenter].
@internal
class RenderBandCenter extends RenderShiftedBox {
  new(this._shrinksWidth) : super(null);

  RenderBoxRow? _row;

  /// This box's size and the child's at the last layout; the row moves the
  /// child during its own layout, when neither size is open to it.
  Size _boxSize = Size.zero;
  Size _childSize = Size.zero;

  bool _shrinksWidth;
  set shrinksWidth(bool value) {
    if (_shrinksWidth == value) return;
    _shrinksWidth = value;
    markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var node = parent;
    while (node != null && node is! RenderBoxRow) {
      node = node.parent;
    }
    _row = node as RenderBoxRow?;
    _row?._bandBoxes.add(this);
  }

  @override
  void detach() {
    _row?._bandBoxes.remove(this);
    _row = null;
    super.detach();
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _sizeFor(constraints, child?.getDryLayout(constraints.loosen()));

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = _boxSize = constraints.smallest;
      return;
    }
    child.layout(constraints.loosen(), parentUsesSize: true);
    _childSize = child.size;
    size = _boxSize = _sizeFor(constraints, _childSize);
    centerOnBand();
  }

  Size _sizeFor(BoxConstraints constraints, Size? childSize) {
    final width = _shrinksWidth || !constraints.hasBoundedWidth
        ? childSize?.width ?? 0
        : constraints.maxWidth;
    final height = constraints.hasBoundedHeight
        ? constraints.maxHeight
        : childSize?.height ?? 0;
    return constraints.constrain(Size(width, height));
  }

  /// Puts the child in the middle of the width and of the row's band, or of
  /// the height when the row measures none; a child taller than the band
  /// sits at the top, so it never paints above the box.
  void centerOnBand() {
    final child = this.child;
    if (child == null) return;
    final band = min(_row?.bandHeight ?? _boxSize.height, _boxSize.height);
    final offset = Offset(
      (_boxSize.width - _childSize.width) / 2,
      max(0, (band - _childSize.height) / 2),
    );
    final data = child.parentData! as BoxParentData;
    if (data.offset == offset) return;
    data.offset = offset;
    markNeedsPaint();
    markNeedsSemanticsUpdate();
  }
}
