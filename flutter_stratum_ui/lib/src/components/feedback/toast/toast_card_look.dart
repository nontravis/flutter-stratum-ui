import 'dart:math' as math;

import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        BoxParentData,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        PaintingContext,
        RenderBoxContainerDefaultsMixin;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_line_row.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// A tolerance for the fit check, so a text column of exactly its least width
/// stays beside the icon.
const double _kFitSlack = 0.01;

/// The key of the text and actions, so they keep their element and State
/// when the icon comes or goes.
const Key _bodyKey = ValueKey('body');

/// The Figma Toast card of one notice: the icon beside the title above the
/// message, the buttons and the link under the text, and the close button at
/// the end of the first row.
///
/// The parts come built; this only places them. The text wraps and the card
/// grows taller, and the buttons wrap onto more runs when they do not fit.
/// The icon moves above the text once the text column would be narrower than
/// [textLeastWidth] beside it. With no title and no actions, a message of one
/// line beside its icon sits on one middle with the icon and the close button.
class ToastCardLook extends StatelessWidget {
  const new({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    required this.actions,
    required this.close,
    required this.closeGap,
    required this.iconGap,
    required this.contentGap,
    required this.textGap,
    required this.textLeastWidth,
    this.iconLineHeight,
    this.lineSlack = 0,
  });

  /// Null draws no icon and no gap for one.
  final Widget? icon;

  /// Null draws no title.
  final Widget? title;
  final Widget message;

  /// The buttons and the link; null draws none.
  final Widget? actions;

  /// Null draws no close button and no gap for one.
  final Widget? close;

  /// The space between the content and the close button.
  final double closeGap;

  /// The space between the icon and the text, beside it or above it.
  final double iconGap;

  /// The space between the text and the actions.
  final double contentGap;

  /// The space between the title and the message.
  final double textGap;

  /// The least width the text and actions keep beside the icon.
  final double textLeastWidth;

  /// The first line's height, on which an icon beside the text centers; null
  /// keeps the icon at the top.
  final double? iconLineHeight;

  /// The height a card of a message alone adds under its parts, shared by the
  /// two sides of one line.
  final double lineSlack;

  @override
  Widget build(BuildContext context) {
    final actions = this.actions;
    final icon = this.icon;
    final close = this.close;
    final text = ColumnLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      gap: textGap,
      children: [?title, message],
    );
    // One row for every content, so an update keeps each part's element.
    return ToastLineRow(
      slack: lineSlack,
      gap: closeGap,
      children: [
        Expanded(
          child: _IconAndBody(
            hasIcon: icon != null,
            gap: iconGap,
            bodyLeastWidth: textLeastWidth,
            iconLineHeight: iconLineHeight,
            isMessageAlone: title == null && actions == null,
            textDirection: Directionality.of(context),
            children: [
              ?icon,
              KeyedSubtree(
                key: _bodyKey,
                child: actions == null
                    ? text
                    : ColumnLayout(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        gap: contentGap,
                        children: [text, actions],
                      ),
              ),
            ],
          ),
        ),
        ?close,
      ],
    );
  }
}

/// The icon at the start of the body, or above it once the body would be
/// narrower than [bodyLeastWidth] beside it.
///
/// A message alone of one line beside the icon centers with it on one middle.
///
/// One render object places both, so the switch moves no element, and it
/// answers every intrinsic and dry layout query.
class _IconAndBody extends MultiChildRenderObjectWidget {
  const new({
    required this.hasIcon,
    required this.gap,
    required this.bodyLeastWidth,
    required this.iconLineHeight,
    required this.isMessageAlone,
    required this.textDirection,
    required super.children,
  });

  final bool hasIcon;
  final double gap;
  final double bodyLeastWidth;
  final double? iconLineHeight;
  final bool isMessageAlone;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderIconAndBody(
    hasIcon: hasIcon,
    gap: gap,
    bodyLeastWidth: bodyLeastWidth,
    iconLineHeight: iconLineHeight,
    isMessageAlone: isMessageAlone,
    textDirection: textDirection,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderIconAndBody renderObject,
  ) {
    renderObject
      ..hasIcon = hasIcon
      ..gap = gap
      ..bodyLeastWidth = bodyLeastWidth
      ..iconLineHeight = iconLineHeight
      ..isMessageAlone = isMessageAlone
      ..textDirection = textDirection;
  }
}

/// How a [_RenderIconAndBody] sizes and places its children for one
/// constraint.
class _Placing {
  const new({
    required this.size,
    required this.constraints,
    required this.offsets,
  });

  final Size size;

  /// Per child, the constraints it was measured with.
  final List<BoxConstraints> constraints;

  /// Per child, its distance from the start edge and the top.
  final List<Offset> offsets;
}

/// The parent data of each child of a [_RenderIconAndBody].
class _PartParentData extends ContainerBoxParentData<RenderBox>;

class _RenderIconAndBody extends RenderBox
    with
        ContainerRenderObjectMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        >,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        >
    implements ToastLineHolder {
  new({
    required bool hasIcon,
    required double gap,
    required double bodyLeastWidth,
    required double? iconLineHeight,
    required bool isMessageAlone,
    required TextDirection textDirection,
  }) : _hasIcon = hasIcon,
       _gap = gap,
       _bodyLeastWidth = bodyLeastWidth,
       _iconLineHeight = iconLineHeight,
       _isMessageAlone = isMessageAlone,
       _textDirection = textDirection;

  bool _hasIcon;
  set hasIcon(bool value) {
    if (_hasIcon == value) return;
    _hasIcon = value;
    markNeedsLayout();
  }

  double _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  double _bodyLeastWidth;
  set bodyLeastWidth(double value) {
    if (_bodyLeastWidth == value) return;
    _bodyLeastWidth = value;
    markNeedsLayout();
  }

  double? _iconLineHeight;
  set iconLineHeight(double? value) {
    if (_iconLineHeight == value) return;
    _iconLineHeight = value;
    markNeedsLayout();
  }

  bool _isMessageAlone;
  set isMessageAlone(bool value) {
    if (_isMessageAlone == value) return;
    _isMessageAlone = value;
    markNeedsLayout();
  }

  @override
  bool get isOneLine => _isOneLine;
  bool _isOneLine = false;

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (_textDirection == value) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! ContainerBoxParentData<RenderBox>) {
      child.parentData = _PartParentData();
    }
  }

  List<RenderBox> get _parts {
    final parts = <RenderBox>[];
    for (var child = firstChild; child != null; child = childAfter(child)) {
      parts.add(child);
    }
    return parts;
  }

  _Placing _place(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) measure,
  ) {
    final parts = _parts;
    final width = constraints.maxWidth;
    final natural = BoxConstraints(maxHeight: constraints.maxHeight);
    final iconSize = _hasIcon ? measure(parts.first, natural) : null;
    final besideInset = iconSize == null ? 0.0 : iconSize.width + _gap;
    final stacked =
        iconSize != null && width - besideInset + _kFitSlack < _bodyLeastWidth;
    final inset = stacked ? 0.0 : besideInset;
    final top = stacked ? iconSize.height + _gap : 0.0;
    final bodyConstraints = BoxConstraints.tightFor(
      width: math.max(0, width - inset),
    ).enforce(natural);
    final bodySize = measure(parts.last, bodyConstraints);
    final line = _iconLineHeight;
    // A stacked icon sits above the first line, not on it.
    final iconTop = iconSize == null || line == null || stacked
        ? 0.0
        : math.max(0.0, (line - iconSize.height) / 2);
    return _Placing(
      size: constraints.constrain(
        Size(
          width,
          math.max(top + bodySize.height, iconTop + (iconSize?.height ?? 0)),
        ),
      ),
      constraints: [if (iconSize != null) natural, bodyConstraints],
      offsets: [if (iconSize != null) Offset(0, iconTop), Offset(inset, top)],
    );
  }

  @override
  void performLayout() {
    final placing = _place(constraints, (child, childConstraints) {
      child.layout(childConstraints, parentUsesSize: true);
      return child.size;
    });
    size = placing.size;
    final parts = _parts;
    final isStacked = _hasIcon && placing.offsets.last.dy > 0;
    _isOneLine = _isMessageAlone && !isStacked && isOneLineOfText(parts.last);
    for (final (index, child) in parts.indexed) {
      final placed = placing.offsets[index];
      final offset = _isOneLine
          ? Offset(placed.dx, (size.height - child.size.height) / 2)
          : placed;
      final dx = switch (_textDirection) {
        TextDirection.ltr => offset.dx,
        TextDirection.rtl => size.width - offset.dx - child.size.width,
      };
      (child.parentData! as BoxParentData).offset = Offset(dx, offset.dy);
    }
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) => _place(
    constraints,
    (child, childConstraints) => child.getDryLayout(childConstraints),
  ).size;

  double _heightAt(double width) =>
      computeDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMinIntrinsicHeight(double width) => _heightAt(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightAt(width);

  /// The icon or the body, whichever is wider, as they stack.
  @override
  double computeMinIntrinsicWidth(double height) => _parts.fold(
    0.0,
    (widest, part) => math.max(widest, part.getMinIntrinsicWidth(height)),
  );

  @override
  double computeMaxIntrinsicWidth(double height) {
    final parts = _parts;
    final body = parts.last.getMaxIntrinsicWidth(height);
    if (!_hasIcon) return body;
    return parts.first.getMaxIntrinsicWidth(height) +
        _gap +
        math.max(body, _bodyLeastWidth);
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final placing = _place(constraints, (child, c) => child.getDryLayout(c));
    double? highest;
    for (final (index, child) in _parts.indexed) {
      final distance = child.getDryBaseline(
        placing.constraints[index],
        baseline,
      );
      if (distance == null) continue;
      highest = math.min(
        highest ?? double.infinity,
        distance + placing.offsets[index].dy,
      );
    }
    return highest;
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
