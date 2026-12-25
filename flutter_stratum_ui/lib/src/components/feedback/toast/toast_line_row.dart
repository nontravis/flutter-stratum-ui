import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The parts of a card that shows a message alone: while the message lays out
/// on one line, every part centers on the row's middle; once it wraps, each
/// keeps the top.
///
/// The [Expanded] child holds the message.
class ToastLineRow extends Flex {
  /// Lays [children] out from the start edge.
  const new({super.key, required this.slack, required super.children})
    : super(
        direction: Axis.horizontal,
        crossAxisAlignment: CrossAxisAlignment.start,
      );

  /// The height the row adds to its parts: all of it below them, or half on
  /// each side of one line.
  final double slack;

  @override
  RenderFlex createRenderObject(BuildContext context) => _RenderLineRow(
    slack: slack,
    crossAxisAlignment: crossAxisAlignment,
    textDirection: getEffectiveTextDirection(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderFlex renderObject) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderLineRow).slack = slack;
  }
}

/// A message shorter than this many of its lines is one line.
const double _oneLineLimit = 1.5;

class _RenderLineRow extends RenderFlex {
  new({
    required double slack,
    required super.crossAxisAlignment,
    required super.textDirection,
  }) : _slack = slack;

  double _slack;
  set slack(double value) {
    if (value == _slack) return;
    _slack = value;
    markNeedsLayout();
  }

  Size _withSlack(Size parts, BoxConstraints constraints) =>
      constraints.constrain(Size(parts.width, parts.height + _slack));

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(width) + _slack;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(width) + _slack;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _withSlack(super.computeDryLayout(constraints), constraints);

  @override
  void performLayout() {
    super.performLayout();
    size = _withSlack(size, constraints);
    if (!_isOneLine) return;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final place = child.parentData! as FlexParentData;
      place.offset = Offset(
        place.offset.dx,
        math.max(0, (size.height - child.size.height) / 2),
      );
    }
  }

  /// Whether the laid-out message is one line high.
  bool get _isOneLine {
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if ((child.parentData! as FlexParentData).flex == null) continue;
      final paragraph = _paragraphIn(child);
      if (paragraph == null) return false;
      final line = TextPainter(
        text: TextSpan(text: ' ', style: paragraph.text.style),
        textDirection: paragraph.textDirection,
        textScaler: paragraph.textScaler,
        strutStyle: paragraph.strutStyle,
        textHeightBehavior: paragraph.textHeightBehavior,
      );
      final lineHeight = line.preferredLineHeight;
      line.dispose();
      return child.size.height < lineHeight * _oneLineLimit;
    }
    return false;
  }

  static RenderParagraph? _paragraphIn(RenderObject root) {
    if (root is RenderParagraph) return root;
    RenderParagraph? found;
    root.visitChildren((child) => found ??= _paragraphIn(child));
    return found;
  }
}
