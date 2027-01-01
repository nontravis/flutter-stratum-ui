import 'dart:math' as math;

import 'package:flutter/foundation.dart' show precisionErrorTolerance;
import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        BoxParentData,
        ClipRectLayer,
        LayerHandle,
        PipelineOwner,
        RenderProxyBox;
import 'package:material_ui/material_ui.dart' hide Badge;

/// The most of its row a text badge takes, the least an end part that has to be
/// cut keeps, and the least a cut label keeps beside an end part that hides.
const double _maxRowShare = 0.5;

/// Wraps a whole menu row, padding included, and hands the row's max width to
/// the [MenuRowBadgeLine] below it, so the line caps its badge by the row.
///
/// A menu that hugs its rows sizes them by intrinsic width, which a
/// [LayoutBuilder] has none of; this box answers with its child's.
class MenuRowWidth extends SingleChildRenderObjectWidget {
  const new({super.key, required Widget super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMenuRowWidth();
}

class _RenderMenuRowWidth extends RenderProxyBox {
  RenderMenuRowBadgeLine? _line;

  /// The row's max width at the last layout; infinite when unbounded.
  double _rowWidth = double.infinity;

  @override
  void performLayout() {
    final rowWidth = constraints.maxWidth;
    if (_rowWidth != rowWidth) {
      _rowWidth = rowWidth;
      // The line sits below this box, so only a layout callback may dirty it.
      invokeLayoutCallback<BoxConstraints>((_) => _line?.markNeedsLayout());
    }
    super.performLayout();
  }
}

/// What the last layout of a [MenuRowBadgeLine] did with its end part, for the
/// build above to read; layout writes it and notifies nothing.
class MenuRowEndFit {
  /// Whether the line holds an end part and had no room to show it.
  bool isEndHidden = false;
}

/// The [label] of a menu row, the [badge] [gap] after it, and the [end] part
/// [gap] after that, all centered on the cross axis.
///
/// The badge keeps its own width while the line has room, and the label takes
/// what is left. With [capsBadge] the badge also takes at most half the width
/// of the [MenuRowWidth] above.
///
/// With [hidesEnd] the end part keeps its own width or takes none: it hides
/// while the label would be cut and get less than half the width of the
/// [MenuRowWidth] above beside it. The intrinsic width counts it either way.
///
/// Else the end part keeps its own width while the label and the badge fit
/// beside it. Past that it keeps half the width of the [MenuRowWidth] above, or
/// the room the other two leave when that is more, and the rest is clipped. It
/// gets less than half beside a badge without [capsBadge], which keeps its
/// width, or when the line has less, as beside a heading's lead and padding.
class MenuRowBadgeLine
    extends SlottedMultiChildRenderObjectWidget<MenuRowLineSlot, RenderBox> {
  const new({
    super.key,
    required this.label,
    this.badge,
    this.end,
    required this.capsBadge,
    required this.gap,
    this.badgeOverhangs = false,
    this.hidesEnd = false,
    this.endFit,
  });

  final Widget label;
  final Widget? badge;
  final Widget? end;

  /// Whether the badge stops at half the row and shrinks, as a text does; a
  /// count does neither, and the end part gives way to it.
  final bool capsBadge;

  /// The space between two parts of the line, in logical px.
  final double gap;

  /// Whether a badge taller than the label paints past the line, centered on
  /// it, in place of making the line taller.
  final bool badgeOverhangs;

  /// Whether the end part gives up its whole place, unpainted and unpressable,
  /// where it would otherwise leave the label too little room.
  final bool hidesEnd;

  /// Takes what each layout did with the end part; null tells no one.
  final MenuRowEndFit? endFit;

  @override
  Iterable<MenuRowLineSlot> get slots => MenuRowLineSlot.values;

  @override
  Widget? childForSlot(MenuRowLineSlot slot) => switch (slot) {
    MenuRowLineSlot.label => label,
    MenuRowLineSlot.badge => badge,
    MenuRowLineSlot.end => end,
  };

  @override
  SlottedContainerRenderObjectMixin<MenuRowLineSlot, RenderBox>
  createRenderObject(BuildContext context) => RenderMenuRowBadgeLine(
    capsBadge: capsBadge,
    gap: gap,
    badgeOverhangs: badgeOverhangs,
    hidesEnd: hidesEnd,
    endFit: endFit,
    textDirection: Directionality.of(context),
  );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderMenuRowBadgeLine renderObject,
  ) {
    renderObject
      ..capsBadge = capsBadge
      ..gap = gap
      ..badgeOverhangs = badgeOverhangs
      ..hidesEnd = hidesEnd
      ..endFit = endFit
      ..textDirection = Directionality.of(context);
  }
}

enum MenuRowLineSlot { label, badge, end }

/// The size of each part of a line for one constraint.
class _LineFit {
  const new({
    required this.labelConstraints,
    required this.label,
    required this.badge,
    required this.end,
    required this.endWidth,
    required this.size,
  });

  final BoxConstraints labelConstraints;
  final Size label;

  /// Null while the line has no badge.
  final Size? badge;

  /// The end part's own size; null while the line has none.
  final Size? end;

  /// The width the line gives the end part, which clips what passes it.
  final double endWidth;

  /// The size of the whole line.
  final Size size;
}

class RenderMenuRowBadgeLine extends RenderBox
    with SlottedContainerRenderObjectMixin<MenuRowLineSlot, RenderBox> {
  new({
    required bool capsBadge,
    required double gap,
    required TextDirection textDirection,
    required bool badgeOverhangs,
    required bool hidesEnd,
    MenuRowEndFit? endFit,
  }) : _capsBadge = capsBadge,
       _hidesEnd = hidesEnd,
       _endFit = endFit,
       _gap = gap,
       _badgeOverhangs = badgeOverhangs,
       _textDirection = textDirection;

  bool _capsBadge;
  set capsBadge(bool value) {
    if (_capsBadge == value) return;
    _capsBadge = value;
    markNeedsLayout();
  }

  double _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  bool _badgeOverhangs;
  set badgeOverhangs(bool value) {
    if (_badgeOverhangs == value) return;
    _badgeOverhangs = value;
    markNeedsLayout();
  }

  bool _hidesEnd;
  set hidesEnd(bool value) {
    if (_hidesEnd == value) return;
    _hidesEnd = value;
    markNeedsLayout();
  }

  MenuRowEndFit? _endFit;
  set endFit(MenuRowEndFit? value) {
    if (_endFit == value) return;
    _endFit = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  _RenderMenuRowWidth? _row;

  RenderBox get _label => childForSlot(MenuRowLineSlot.label)!;

  RenderBox? get _badge => childForSlot(MenuRowLineSlot.badge);

  RenderBox? get _end => childForSlot(MenuRowLineSlot.end);

  final LayerHandle<ClipRectLayer> _endClip = LayerHandle<ClipRectLayer>();

  /// The box the end part paints in; null while the end part fits its box.
  Rect? _endCut;

  bool _isEndHidden = false;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    var above = parent;
    while (above != null && above is! _RenderMenuRowWidth) {
      above = above.parent;
    }
    _row = above as _RenderMenuRowWidth?;
    _row?._line = this;
  }

  @override
  void detach() {
    if (_row?._line == this) _row!._line = null;
    _row = null;
    super.detach();
  }

  @override
  void dispose() {
    _endClip.layer = null;
    super.dispose();
  }

  /// The widest the badge may be in a line of [lineWidth].
  double _badgeLimit(double lineWidth) {
    if (!lineWidth.isFinite) return double.infinity;
    final room = math.max(0.0, lineWidth - _gap);
    final rowWidth = _row?._rowWidth ?? double.infinity;
    return _capsBadge ? math.min(rowWidth * _maxRowShare, room) : room;
  }

  double get _halfRow => (_row?._rowWidth ?? double.infinity) * _maxRowShare;

  /// Whether an end part of [endWidth] in a line of [lineWidth] would cut the
  /// label and leave it less than half the row.
  bool _crowdsLabel(double lineWidth, double endWidth) {
    final textWidth = math.max(0.0, lineWidth - _endSpace(endWidth));
    var room = textWidth;
    if (_badge case final badge?) {
      final badgeWidth = math.min(
        badge.getMaxIntrinsicWidth(double.infinity),
        _badgeLimit(textWidth),
      );
      room = _roomBeside(textWidth, badgeWidth);
    }
    final natural = _label.getMaxIntrinsicWidth(double.infinity);
    // A hugging line sums its parts and takes them apart again, which may
    // leave the label a rounding error short.
    return natural - room > precisionErrorTolerance &&
        _halfRow - room > precisionErrorTolerance;
  }

  /// The width a line of [lineWidth] gives an end part that is [endOwn] wide.
  double _endWidth(double lineWidth, double endOwn) {
    if (!lineWidth.isFinite) return endOwn;
    if (_hidesEnd) return _crowdsLabel(lineWidth, endOwn) ? 0 : endOwn;
    final badge = _badge;
    final badgeShown = badge == null
        ? null
        : math.min(
            badge.getMaxIntrinsicWidth(double.infinity),
            _badgeLimit(lineWidth),
          );
    var others = _label.getMaxIntrinsicWidth(double.infinity);
    var most = lineWidth - _gap;
    if (badgeShown != null) {
      others += _gap + badgeShown;
      if (!_capsBadge) most -= _gap + badgeShown;
    }
    final left = lineWidth - _gap - others;
    final room = math.max(0.0, math.min(math.max(_halfRow, left), most));
    // A hugging line sums its parts and takes them apart again, which may
    // leave the end part a rounding error short.
    return endOwn - room > precisionErrorTolerance ? room : endOwn;
  }

  /// What an end part of [endWidth] takes of the line, its gap included.
  double _endSpace(double endWidth) => endWidth > 0 ? _gap + endWidth : 0;

  /// The height an end part of [endWidth] and [endHeight] gives the line: none
  /// while it has no width, as it then draws nothing.
  double _endHeight(double endWidth, double endHeight) =>
      endWidth > 0 ? endHeight : 0;

  /// What a part of [partWidth] and its gap leave of a line of [lineWidth].
  double _roomBeside(double lineWidth, double partWidth) =>
      math.max(0, lineWidth - _gap - partWidth);

  _LineFit _fit(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) measure,
  ) {
    final lineWidth = constraints.maxWidth;
    final maxHeight = constraints.maxHeight;
    final end = _end;
    final endSize = end == null
        ? null
        : measure(end, BoxConstraints(maxHeight: maxHeight));
    final endWidth = endSize == null
        ? 0.0
        : _endWidth(lineWidth, endSize.width);
    final textWidth = math.max(0.0, lineWidth - _endSpace(endWidth));
    final badge = _badge;
    final badgeSize = badge == null
        ? null
        : measure(
            badge,
            BoxConstraints(
              maxWidth: _badgeLimit(textWidth),
              maxHeight: maxHeight,
            ),
          );
    final labelWidth = badgeSize == null
        ? textWidth
        : _roomBeside(textWidth, badgeSize.width);
    final labelConstraints = BoxConstraints(
      minWidth: labelWidth.isFinite ? labelWidth : 0,
      maxWidth: labelWidth,
      maxHeight: maxHeight,
    );
    final labelSize = measure(_label, labelConstraints);
    final natural =
        labelSize.width +
        (badgeSize == null ? 0 : _gap + badgeSize.width) +
        _endSpace(endWidth);
    return _LineFit(
      labelConstraints: labelConstraints,
      label: labelSize,
      badge: badgeSize,
      end: endSize,
      endWidth: endWidth,
      size: constraints.constrain(
        Size(
          lineWidth.isFinite ? lineWidth : natural,
          [
            labelSize.height,
            if (!_badgeOverhangs) badgeSize?.height ?? 0,
            _endHeight(endWidth, endSize?.height ?? 0),
          ].reduce(math.max),
        ),
      ),
    );
  }

  @override
  void performLayout() {
    final fit = _fit(constraints, (child, childConstraints) {
      child.layout(childConstraints, parentUsesSize: true);
      return child.size;
    });
    size = fit.size;
    final isLeftToRight = _textDirection == TextDirection.ltr;
    _place(_label, fit.label, atLeft: isLeftToRight);
    var badgeInset = 0.0;
    _endCut = null;
    _isEndHidden = _hidesEnd && fit.endWidth == 0;
    _endFit?.isEndHidden = _isEndHidden && _end != null;
    if ((_end, fit.end) case (final end?, final endSize?) when !_isEndHidden) {
      badgeInset = _endSpace(fit.endWidth);
      // The end part starts where its box does, so a cut takes its tail.
      _place(
        end,
        endSize,
        atLeft: !isLeftToRight,
        inset: fit.endWidth - endSize.width,
      );
      if (endSize.width > fit.endWidth) {
        _endCut = Rect.fromLTWH(
          isLeftToRight ? size.width - fit.endWidth : 0,
          _centeredTop(size, endSize),
          fit.endWidth,
          endSize.height,
        );
      }
    }
    if ((_badge, fit.badge) case (final badge?, final badgeSize?)) {
      _place(badge, badgeSize, atLeft: !isLeftToRight, inset: badgeInset);
    }
  }

  /// Sets [child] [inset] px in from the left or right edge, centered on the
  /// cross axis.
  void _place(
    RenderBox child,
    Size childSize, {
    required bool atLeft,
    double inset = 0,
  }) {
    (child.parentData! as BoxParentData).offset = Offset(
      atLeft ? inset : size.width - inset - childSize.width,
      _centeredTop(size, childSize),
    );
  }

  double _centeredTop(Size line, Size child) =>
      (line.height - child.height) / 2;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) => _fit(
    constraints,
    (child, childConstraints) => child.getDryLayout(childConstraints),
  ).size;

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final distance = _label.getDistanceToActualBaseline(baseline);
    if (distance == null) return null;
    return distance + (_label.parentData! as BoxParentData).offset.dy;
  }

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final fit = _fit(
      constraints,
      (child, childConstraints) => child.getDryLayout(childConstraints),
    );
    final distance = _label.getDryBaseline(fit.labelConstraints, baseline);
    if (distance == null) return null;
    return distance + _centeredTop(fit.size, fit.label);
  }

  double _intrinsicWidth(double Function(RenderBox child) widthOf) {
    final badge = _badge;
    final end = _end;
    return widthOf(_label) +
        (badge == null ? 0 : _gap + widthOf(badge)) +
        (end == null ? 0 : _endSpace(widthOf(end)));
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _intrinsicWidth((child) => child.getMinIntrinsicWidth(height));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _intrinsicWidth((child) => child.getMaxIntrinsicWidth(height));

  double _intrinsicHeight(
    double width,
    double Function(RenderBox child, double width) heightOf,
  ) {
    var textWidth = width;
    var endHeight = 0.0;
    if (_end case final end?) {
      final endWidth = _endWidth(
        width,
        end.getMaxIntrinsicWidth(double.infinity),
      );
      textWidth = math.max(0, width - _endSpace(endWidth));
      endHeight = _endHeight(endWidth, heightOf(end, double.infinity));
    }
    final badge = _badge;
    if (badge == null) {
      return math.max(endHeight, heightOf(_label, textWidth));
    }
    final badgeWidth = math.min(
      badge.getMaxIntrinsicWidth(double.infinity),
      _badgeLimit(textWidth),
    );
    return [
      endHeight,
      heightOf(_label, _roomBeside(textWidth, badgeWidth)),
      if (!_badgeOverhangs) heightOf(badge, badgeWidth),
    ].reduce(math.max);
  }

  @override
  double computeMinIntrinsicHeight(double width) => _intrinsicHeight(
    width,
    (child, width) => child.getMinIntrinsicHeight(width),
  );

  @override
  double computeMaxIntrinsicHeight(double width) => _intrinsicHeight(
    width,
    (child, width) => child.getMaxIntrinsicHeight(width),
  );

  @override
  bool paintsChild(RenderBox child) => !(_isEndHidden && child == _end);

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    if (!paintsChild(child)) {
      transform.setZero();
      return;
    }
    super.applyPaintTransform(child, transform);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final child in [_label, ?_badge]) {
      _paintChild(context, offset, child);
    }
    final end = _isEndHidden ? null : _end;
    final cut = _endCut;
    if (end == null || cut == null) {
      _endClip.layer = null;
      if (end != null) _paintChild(context, offset, end);
      return;
    }
    _endClip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      cut,
      (context, offset) => _paintChild(context, offset, end),
      oldLayer: _endClip.layer,
    );
  }

  void _paintChild(PaintingContext context, Offset offset, RenderBox child) {
    context.paintChild(
      child,
      offset + (child.parentData! as BoxParentData).offset,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final child in children) {
      if (!paintsChild(child)) continue;
      if (child == _end && !(_endCut?.contains(position) ?? true)) continue;
      final isHit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, transformed) =>
            child.hitTest(result, position: transformed),
      );
      if (isHit) return true;
    }
    return false;
  }
}
