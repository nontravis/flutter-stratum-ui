import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The row of a card's content and its close button: while the content is one
/// line of text, every part centers on the row's middle; else each keeps the
/// top.
///
/// The [Expanded] child is the content, whose render object is a
/// [ToastLineHolder].
class ToastLineRow extends Flex {
  /// Lays [children] out from the start edge, [gap] apart.
  const new({
    super.key,
    required this.slack,
    required double gap,
    required super.children,
  }) : super(
         direction: Axis.horizontal,
         crossAxisAlignment: CrossAxisAlignment.start,
         spacing: gap,
       );

  /// The height the row adds to its parts: all of it below them, or half on
  /// each side of one line.
  final double slack;

  @override
  RenderFlex createRenderObject(BuildContext context) => _RenderLineRow(
    slack: slack,
    crossAxisAlignment: crossAxisAlignment,
    textDirection: getEffectiveTextDirection(context),
    spacing: spacing,
  );

  @override
  void updateRenderObject(BuildContext context, RenderFlex renderObject) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderLineRow).slack = slack;
  }
}

/// The content of a [ToastLineRow].
abstract interface class ToastLineHolder {
  /// Whether the content laid out as one line of text and nothing more.
  bool get isOneLine;
}

/// A text shorter than this many of its lines is one line.
const double _oneLineLimit = 1.5;

/// Whether [root], laid out by the caller around one text, is one line high.
bool isOneLineOfText(RenderBox root) {
  final paragraph = _paragraphIn(root);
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
  return root.size.height < lineHeight * _oneLineLimit;
}

RenderParagraph? _paragraphIn(RenderObject root) {
  if (root is RenderParagraph) return root;
  RenderParagraph? found;
  root.visitChildren((child) => found ??= _paragraphIn(child));
  return found;
}

class _RenderLineRow extends RenderFlex {
  new({
    required double slack,
    required super.crossAxisAlignment,
    required super.textDirection,
    required super.spacing,
  }) : _slack = slack;

  double _slack;
  set slack(double value) {
    if (value == _slack) return;
    _slack = value;
    markNeedsLayout();
  }

  /// The row's size around a tallest part of [height]; a least height in
  /// [constraints] holds the slack too.
  Size _sizeOf(double width, double height, BoxConstraints constraints) =>
      constraints.constrain(Size(width, height + _slack));

  @override
  double computeMinIntrinsicHeight(double width) =>
      super.computeMinIntrinsicHeight(width) + _slack;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      super.computeMaxIntrinsicHeight(width) + _slack;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final parts = super.computeDryLayout(constraints.copyWith(minHeight: 0));
    return _sizeOf(parts.width, parts.height, constraints);
  }

  @override
  void performLayout() {
    super.performLayout();
    var tallest = 0.0;
    var isOneLine = false;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      tallest = math.max(tallest, child.size.height);
      if (child case final ToastLineHolder content) {
        isOneLine = content.isOneLine;
      }
    }
    size = _sizeOf(size.width, tallest, constraints);
    if (!isOneLine) return;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final place = child.parentData! as FlexParentData;
      place.offset = Offset(
        place.offset.dx,
        math.max(0, (size.height - child.size.height) / 2),
      );
    }
  }
}
