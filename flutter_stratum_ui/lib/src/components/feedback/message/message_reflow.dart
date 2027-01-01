import 'dart:math' as math;

import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        BoxParentData,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        PaintingContext,
        RenderBoxContainerDefaultsMixin;
import 'package:material_ui/material_ui.dart' hide Badge;

/// A tolerance for the fit check, so a row that fills the width to the last
/// fraction of a pixel stays one row.
const double _kFitSlack = 0.01;

/// The row of one inline message widget: the message, then the actions and
/// the close button at the end.
///
/// The actions stay beside the message while they fit, and otherwise move
/// alone under the text, as [actionsWrap] sets; the close button keeps the
/// end of the first row. It measures the children themselves, so the tap
/// target, the text scale, and bold text count, and it answers every
/// intrinsic and dry layout query, so it sits in an `IntrinsicHeight`.
///
/// The message must lay out inside a bounded width, since it holds the
/// flexible text, and the row needs a bounded width too.
class MessageReflow extends StatelessWidget {
  const new({
    super.key,
    required this.message,
    this.actions,
    this.close,
    required this.gap,
    this.minHeight = 0,
    required this.actionsWrap,
    this.hugsWidth = false,
  });

  /// Whether the row is as wide as its parts, within the width it gets,
  /// rather than filling it.
  final bool hugsWidth;

  /// The icon and the text.
  final Widget message;

  /// The buttons and the link; null draws none.
  final Widget? actions;

  /// The close button; null draws none.
  final Widget? close;

  /// The space between the message and the actions, and between the actions
  /// or the message and the close button.
  final double gap;

  /// The least height of the row; the parts sit at its top.
  final double minHeight;

  /// How the actions move under the text once they do not fit beside it.
  final MessageActionsWrap actionsWrap;

  @override
  Widget build(BuildContext context) => _ReflowRow(
    hasActions: actions != null,
    hasClose: close != null,
    gap: gap,
    minHeight: minHeight,
    actionsWrap: actionsWrap,
    hugsWidth: hugsWidth,
    textDirection: Directionality.of(context),
    children: [message, ?actions, ?close],
  );
}

/// How a [MessageReflow] moves its actions under the text, while the close
/// button keeps the end of the first row.
///
/// The actions stay beside the text while the text keeps [textLeastWidth], or
/// its one line when that is narrower; otherwise they move [runGap] under the
/// text, from its start edge. The message's first [lineHeight] and the close
/// button share one center line, at the top, and actions beside the text center
/// on the whole message; a taller tap target lowers that line to keep them
/// aligned.
@immutable
class MessageActionsWrap {
  const new({
    required this.inset,
    required this.textLeastWidth,
    required this.lineHeight,
    required this.runGap,
    required this.stackedBottomSpace,
  });

  /// The distance from the row's start edge to the text's, where the actions
  /// start once they move under the text.
  final double inset;

  /// The least width the text keeps beside the actions; a text whose one line
  /// is narrower keeps that line.
  final double textLeastWidth;

  /// The height of the message's first line box, which its icon box fills.
  final double lineHeight;

  /// The space between the text and the actions under it.
  final double runGap;

  /// The extra height under the actions once they sit under the text; 0
  /// while they sit beside it.
  final double stackedBottomSpace;

  @override
  bool operator ==(Object other) =>
      other is MessageActionsWrap &&
      other.inset == inset &&
      other.textLeastWidth == textLeastWidth &&
      other.lineHeight == lineHeight &&
      other.runGap == runGap &&
      other.stackedBottomSpace == stackedBottomSpace;

  @override
  int get hashCode => Object.hash(
    inset,
    textLeastWidth,
    lineHeight,
    runGap,
    stackedBottomSpace,
  );
}

class _ReflowRow extends MultiChildRenderObjectWidget {
  const new({
    required this.hasActions,
    required this.hasClose,
    required this.gap,
    required this.minHeight,
    required this.actionsWrap,
    required this.hugsWidth,
    required this.textDirection,
    required super.children,
  });

  final bool hugsWidth;

  final bool hasActions;
  final bool hasClose;
  final double gap;
  final double minHeight;
  final MessageActionsWrap actionsWrap;
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderReflow(
    hasActions: hasActions,
    hasClose: hasClose,
    gap: gap,
    minHeight: minHeight,
    actionsWrap: actionsWrap,
    hugsWidth: hugsWidth,
    textDirection: textDirection,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderReflow renderObject) {
    renderObject
      ..hasActions = hasActions
      ..hasClose = hasClose
      ..gap = gap
      ..minHeight = minHeight
      ..actionsWrap = actionsWrap
      ..hugsWidth = hugsWidth
      ..textDirection = textDirection;
  }
}

/// How a [_RenderReflow] sizes and places its children for one constraint.
class _Fit {
  const new({
    required this.size,
    required this.constraints,
    required this.offsets,
  });

  final Size size;

  /// Per child, the constraints it was last measured with.
  final List<BoxConstraints> constraints;

  /// Per child, its distance from the start edge and the top.
  final List<Offset> offsets;
}

/// The parent data of each child of a [_RenderReflow].
class _PartParentData extends ContainerBoxParentData<RenderBox>;

/// The render object of [MessageReflow].
class _RenderReflow extends RenderBox
    with
        ContainerRenderObjectMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        >,
        RenderBoxContainerDefaultsMixin<
          RenderBox,
          ContainerBoxParentData<RenderBox>
        > {
  new({
    required bool hasActions,
    required bool hasClose,
    required double gap,
    required double minHeight,
    required MessageActionsWrap actionsWrap,
    required bool hugsWidth,
    required TextDirection textDirection,
  }) : _hugsWidth = hugsWidth,
       _hasActions = hasActions,
       _hasClose = hasClose,
       _gap = gap,
       _minHeight = minHeight,
       _actionsWrap = actionsWrap,
       _textDirection = textDirection;

  bool _hasActions;
  set hasActions(bool value) {
    if (_hasActions == value) return;
    _hasActions = value;
    markNeedsLayout();
  }

  bool _hasClose;
  set hasClose(bool value) {
    if (_hasClose == value) return;
    _hasClose = value;
    markNeedsLayout();
  }

  double _gap;
  set gap(double value) {
    if (_gap == value) return;
    _gap = value;
    markNeedsLayout();
  }

  double _minHeight;
  set minHeight(double value) {
    if (_minHeight == value) return;
    _minHeight = value;
    markNeedsLayout();
  }

  MessageActionsWrap _actionsWrap;
  set actionsWrap(MessageActionsWrap value) {
    if (_actionsWrap == value) return;
    _actionsWrap = value;
    markNeedsLayout();
  }

  bool _hugsWidth;
  set hugsWidth(bool value) {
    if (_hugsWidth == value) return;
    _hugsWidth = value;
    markNeedsLayout();
  }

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

  /// The actions move under the text from its start edge once they do not
  /// fit beside it; the icon and the close button stay at the top, and
  /// actions beside the text center on it.
  _Fit _fit(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) measure,
  ) {
    final wrap = _actionsWrap;
    final parts = _parts;
    final message = parts.first;
    final actions = _hasActions ? parts[1] : null;
    final close = _hasClose ? parts.last : null;
    final width = _hugsWidth
        ? constraints.constrainWidth(computeMaxIntrinsicWidth(double.infinity))
        : constraints.maxWidth;
    final natural = BoxConstraints(maxHeight: constraints.maxHeight);
    final closeSize = close == null ? null : measure(close, natural);
    final closeSlot = closeSize == null ? 0.0 : _gap + closeSize.width;
    var actionsConstraints = natural;
    var actionsSize = actions == null ? null : measure(actions, natural);
    final besideWidth = actionsSize == null ? 0.0 : _gap + actionsSize.width;
    // A message shorter than the floor asks only for its one line.
    final messageFloor = math.min(
      wrap.inset + wrap.textLeastWidth,
      message.getMaxIntrinsicWidth(constraints.maxHeight),
    );
    final messageLeast = math.max(
      message.getMinIntrinsicWidth(constraints.maxHeight),
      messageFloor,
    );
    final stacked =
        actions != null &&
        messageLeast + besideWidth + closeSlot > width + _kFitSlack;
    final messageWidth = math.max(
      0.0,
      width - closeSlot - (stacked ? 0 : besideWidth),
    );
    final messageConstraints = BoxConstraints.tightFor(width: messageWidth)
        .enforce(BoxConstraints(maxHeight: constraints.maxHeight));
    final messageSize = measure(message, messageConstraints);
    if (stacked) {
      actionsConstraints = BoxConstraints(
        maxWidth: math.max(0, width - wrap.inset - closeSlot),
        maxHeight: constraints.maxHeight,
      );
      actionsSize = measure(actions, actionsConstraints);
    }
    final firstRow = [
      wrap.lineHeight,
      ?closeSize?.height,
      if (!stacked) ?actionsSize?.height,
    ].reduce(math.max);
    double centered(Size part) => (firstRow - part.height) / 2;
    // The message's first line box, not the message, centers on the first
    // row, so a message shorter than that box keeps its top.
    final messageTop = (firstRow - wrap.lineHeight) / 2;
    final textBottom = messageTop + messageSize.height;
    final actionsHeight = actionsSize?.height ?? 0;
    final actionsTop = stacked
        ? textBottom + wrap.runGap
        : math.max(0.0, messageTop + (messageSize.height - actionsHeight) / 2);
    final contentHeight = [
      firstRow,
      textBottom,
      actionsTop + actionsHeight + (stacked ? wrap.stackedBottomSpace : 0),
    ].reduce(math.max);
    final size = constraints.constrain(
      Size(width, math.max(contentHeight, _minHeight)),
    );
    return _Fit(
      size: size,
      constraints: [
        messageConstraints,
        if (actions != null) actionsConstraints,
        if (close != null) natural,
      ],
      offsets: [
        Offset(0, messageTop),
        if (actionsSize != null)
          Offset(stacked ? wrap.inset : messageWidth + _gap, actionsTop),
        if (closeSize != null)
          Offset(width - closeSize.width, centered(closeSize)),
      ],
    );
  }

  @override
  void performLayout() {
    final fit = _fit(constraints, (child, childConstraints) {
      child.layout(childConstraints, parentUsesSize: true);
      return child.size;
    });
    size = fit.size;
    for (final (index, child) in _parts.indexed) {
      final offset = fit.offsets[index];
      final dx = switch (_textDirection) {
        TextDirection.ltr => offset.dx,
        TextDirection.rtl => size.width - offset.dx - child.size.width,
      };
      (child.parentData! as BoxParentData).offset = Offset(dx, offset.dy);
    }
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) => _fit(
    constraints,
    (child, childConstraints) => child.getDryLayout(childConstraints),
  ).size;

  double _heightAt(double width) =>
      computeDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMinIntrinsicHeight(double width) => _heightAt(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightAt(width);

  /// The message or the actions under the text, whichever is wider, then the
  /// close button.
  @override
  double computeMinIntrinsicWidth(double height) {
    final parts = _parts;
    final actionsLeast = _hasActions
        ? _actionsWrap.inset + parts[1].getMinIntrinsicWidth(height)
        : 0.0;
    final closeSlot = _hasClose
        ? _gap + parts.last.getMinIntrinsicWidth(height)
        : 0.0;
    return math.max(parts.first.getMinIntrinsicWidth(height), actionsLeast) +
        closeSlot;
  }

  @override
  double computeMaxIntrinsicWidth(double height) => _parts.indexed.fold(
    0.0,
    (sum, entry) =>
        sum +
        (entry.$1 == 0 ? 0 : _gap) +
        entry.$2.getMaxIntrinsicWidth(height),
  );

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final fit = _fit(constraints, (child, c) => child.getDryLayout(c));
    double? highest;
    for (final (index, child) in _parts.indexed) {
      final distance = child.getDryBaseline(fit.constraints[index], baseline);
      if (distance == null) continue;
      highest = math.min(
        highest ?? double.infinity,
        distance + fit.offsets[index].dy,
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
