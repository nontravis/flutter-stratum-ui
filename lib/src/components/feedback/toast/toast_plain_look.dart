import 'dart:math' as math;

import 'package:flutter/rendering.dart'
    show
        BoxHitTestResult,
        BoxParentData,
        ContainerBoxParentData,
        ContainerRenderObjectMixin,
        PaintingContext,
        RenderBoxContainerDefaultsMixin;
import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/solid_fill.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_notice.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toast/stratum_toast_placement.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bar_fill.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The close time of a notice: 4 s with no action, 8 s with one, and none
/// while a screen reader runs for a notice with an action.
Duration? toastCloseTime({
  required bool hasAction,
  required bool screenReader,
}) {
  if (hasAction && screenReader) return null;
  return Duration(seconds: hasAction ? 8 : 4);
}

/// The share of the row's width the action may take beside the message; a
/// wider action, or one that leaves the message less than its longest word,
/// moves under the message.
const double _kInlineActionShare = 1 / 3;

// The reading order of the row's parts, each a semantics sort key.
const double _kIconOrder = 0;
const double _kMessageOrder = 1;
const double _kActionOrder = 2;
const double _kCloseOrder = 3;

/// The plain look of one notice: the kind's icon, the wrapping message, the
/// action, and the close button, every visual value from theme tokens.
///
/// The host builds it unless an app `builder` replaces it; an app also draws
/// it on its own, outside any host, or inside its own look. Drawn alone it
/// starts no timer and makes no announcement: the close button and the
/// action both run the notice's `close`, which is the one way it leaves.
/// Give it a bounded width, as a child of a `Column` or a box with a
/// width: it fills the width it gets, so an unbounded width, as in a `Row`
/// or a horizontal list, throws a layout error.
class StratumToastPlainLook extends StatelessWidget {
  const new({super.key, required this.notice, this.corners});

  final StratumToastNotice notice;

  /// The surface's corners at the theme-token layer, null keeping
  /// `radius.lg` on all four; the host passes a float notice's, curved
  /// next to a screen corner.
  final BorderRadius? corners;

  @override
  Widget build(BuildContext context) {
    final style = _style(context);
    final surface = _surface(context, style);
    // A solid notice's surface declares the one solid color it paints,
    // opacity folded, on both edges.
    // The host sizes and places every look, so a float one is the surface
    // alone.
    return notice.placement is StratumToastSolid
        ? SystemBarFill(color: solidFillColor(style), child: surface)
        : surface;
  }

  /// The notice's surface style, each later source winning: theme tokens,
  /// the app-wide notice defaults, the page's `snack` layer, then the
  /// call's `customStyle`, resolved for the window size.
  ///
  /// Resolved before the surface declares its fill to the system bars and
  /// sets its width: an `.at()` override replaces the whole field.
  WidgetStyle _style(BuildContext context) {
    final theme = context.theme;
    return WidgetStyle(
          backgroundColor: theme.color.background.defaults.normal,
          border: Border.all(color: _kindBorder(theme, notice.kind)),
          borderRadius: corners ?? BorderRadius.circular(theme.radius.lg),
          dropShadow: theme.shadow.level4,
          padding: EdgeInsets.all(theme.space.md),
        )
        .merge(
          StratumComponentDefaults.partsOf<WidgetStyle>(
            context,
            StratumToastHost,
          ),
        )
        .merge(notice.pageSnack)
        .merge(notice.customStyle)
        .resolvedIn(context);
  }

  /// The kind's border color, `info` reading brand.
  static Color _kindBorder(StratumTheme theme, FeedbackState kind) =>
      switch (kind) {
        FeedbackState.positive => theme.color.border.color.positive,
        FeedbackState.negative => theme.color.border.color.negative,
        FeedbackState.warning => theme.color.border.color.warning,
        FeedbackState.info => theme.color.border.color.brand,
      };

  /// The kind's icon color, `info` reading brand.
  static Color _kindIcon(StratumTheme theme, FeedbackState kind) =>
      switch (kind) {
        FeedbackState.positive => theme.color.icon.color.positive,
        FeedbackState.negative => theme.color.icon.color.negative,
        FeedbackState.warning => theme.color.icon.color.warning,
        FeedbackState.info => theme.color.icon.color.brand,
      };

  /// The kind's icon: every kind differs by icon as well as color.
  static IconData _iconOf(FeedbackState kind) => switch (kind) {
    FeedbackState.positive => PhosphorIconsRegular.checkCircle,
    FeedbackState.info => PhosphorIconsRegular.info,
    FeedbackState.warning => PhosphorIconsRegular.warning,
    FeedbackState.negative => PhosphorIconsRegular.warningCircle,
  };

  /// The row: the kind icon, the message, the action, and the close button.
  ///
  /// Focus and reading order follow the widget order, icon, message,
  /// action, close, in both layouts: the stacked one puts the close button
  /// beside the message, so geometry alone would sort it before the action.
  Widget _row(BuildContext context, StratumTheme theme) {
    final action = notice.action;
    return FocusTraversalGroup(
      policy: WidgetOrderTraversalPolicy(),
      child: _ToastRow(
        hasAction: action != null,
        stackedGap: theme.space.xs2,
        textDirection: Directionality.of(context),
        children: [
          // `container: true` gives the icon its own semantics node;
          // a bare `Icon.semanticLabel` has no boundary of its own
          // and merges into the row's nearest one, combining with
          // the message text instead of staying its own node.
          Semantics(
            container: true,
            label: notice.kindLabel,
            sortKey: const OrdinalSortKey(_kIconOrder),
            child: ExcludeSemantics(
              child: Icon(
                _iconOf(notice.kind),
                color: _kindIcon(theme, notice.kind),
              ),
            ),
          ),
          _ordered(
            _kMessageOrder,
            Text(
              notice.message,
              softWrap: true,
              style: TextStyle(color: theme.color.text.defaults.primary),
            ),
          ),
          if (action != null)
            _ordered(
              _kActionOrder,
              StratumInkWell(
                onTap: () {
                  action.onPressed();
                  notice.close();
                },
                child: Text(
                  action.label,
                  style: TextStyle(color: theme.color.text.color.brand),
                ),
              ),
            ),
          _ordered(
            _kCloseOrder,
            StratumInkWell(
              onTap: notice.close,
              semantics: SemanticsProperties(label: notice.closeLabel),
              child: const Icon(PhosphorIconsRegular.x),
            ),
          ),
        ],
      ),
    );
  }

  /// [child] on its own semantics node, sorted at [order] among its
  /// siblings so a screen reader keeps the widget order.
  static Widget _ordered(double order, Widget child) =>
      Semantics(container: true, sortKey: OrdinalSortKey(order), child: child);

  /// The notice's content: the kind icon, the wrapping message, the action,
  /// and the close button, the message and icon on the theme's body
  /// typography and primary text and icon colors.
  Widget _surface(BuildContext context, WidgetStyle style) {
    final theme = context.theme;
    return ContainerLayout(
      style: style.copyWith(width: double.infinity),
      child: Padding(
        padding: notice.insets,
        child: DefaultTextStyle(
          style: StratumTextStyle.body.s14.build(context),
          child: IconTheme.merge(
            data: IconThemeData(
              color: theme.color.icon.defaults.primary,
              size: theme.space.xl,
            ),
            child: _row(context, theme),
          ),
        ),
      ),
    );
  }
}

/// Lays the notice's parts out in one row, [children] in the order icon,
/// message, action (only with [hasAction]), close button.
///
/// The message takes the width the icon and close button leave, the action at
/// the end of that width. The action moves under the message, at its start,
/// when it is wider than [_kInlineActionShare] of the row or leaves the message
/// less than its longest word. It measures the children themselves, so the
/// tap target, text scale, and bold text count, and it answers every intrinsic
/// and dry layout query, so it sits in an `IntrinsicHeight` or a `Table`.
class _ToastRow extends MultiChildRenderObjectWidget {
  const new({
    required this.hasAction,
    required this.stackedGap,
    required this.textDirection,
    required super.children,
  });

  final bool hasAction;

  /// The space between the message and the action once it stacks.
  final double stackedGap;

  /// The side the icon sits on.
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderToastRow(
    hasAction: hasAction,
    stackedGap: stackedGap,
    textDirection: textDirection,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderToastRow renderObject) {
    renderObject
      ..hasAction = hasAction
      ..stackedGap = stackedGap
      ..textDirection = textDirection;
  }
}

/// How a [_RenderToastRow] sizes and places its children for one constraint.
class _ToastFit {
  const new({
    required this.icon,
    required this.message,
    required this.action,
    required this.close,
    required this.stacked,
    required this.contentHeight,
    required this.constraints,
    required this.tops,
    required this.size,
  });

  final Size icon;
  final Size message;

  /// Null without an action.
  final Size? action;
  final Size close;

  /// Whether the action sits under the message.
  final bool stacked;

  /// The height of the message with the action, beside or under it.
  final double contentHeight;

  /// Per child, the constraints it was measured with.
  final List<BoxConstraints> constraints;

  /// Per child, its distance from the top of the row.
  final List<double> tops;
  final Size size;
}

/// The parent data of each child of a [_RenderToastRow].
class _PartParentData extends ContainerBoxParentData<RenderBox>;

/// The render object of [_ToastRow].
class _RenderToastRow extends RenderBox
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
    required bool hasAction,
    required double stackedGap,
    required TextDirection textDirection,
  }) : _hasAction = hasAction,
       _stackedGap = stackedGap,
       _textDirection = textDirection;

  bool _hasAction;
  set hasAction(bool value) {
    if (_hasAction == value) return;
    _hasAction = value;
    markNeedsLayout();
  }

  double _stackedGap;
  set stackedGap(double value) {
    if (_stackedGap == value) return;
    _stackedGap = value;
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

  _ToastFit _fit(
    BoxConstraints constraints,
    Size Function(RenderBox child, BoxConstraints constraints) measure,
  ) {
    final parts = _parts;
    final messagePart = parts[1];
    final width = constraints.maxWidth;
    final loose = BoxConstraints(
      maxWidth: width,
      maxHeight: constraints.maxHeight,
    );
    final icon = measure(parts.first, loose);
    final close = measure(parts.last, loose);
    var actionConstraints = loose;
    var action = _hasAction ? measure(parts[2], loose) : null;
    final slot = math.max(0.0, width - icon.width - close.width);
    final actionWidth = action?.width ?? 0;
    final stacked =
        action != null &&
        !(actionWidth <= width * _kInlineActionShare &&
            slot - actionWidth >=
                messagePart.getMinIntrinsicWidth(double.infinity));
    // A stacked action may be wider than the slot; its label wraps inside it.
    if (stacked && actionWidth > slot) {
      actionConstraints = BoxConstraints(
        maxWidth: slot,
        maxHeight: constraints.maxHeight,
      );
      action = measure(parts[2], actionConstraints);
    }
    final messageWidth = math.max(0.0, stacked ? slot : slot - actionWidth);
    final messageConstraints = BoxConstraints(
      minWidth: stacked || !messageWidth.isFinite ? 0 : messageWidth,
      maxWidth: messageWidth,
      maxHeight: constraints.maxHeight,
    );
    final message = measure(messagePart, messageConstraints);
    final contentHeight = switch (action) {
      null => message.height,
      _ when stacked => message.height + _stackedGap + action.height,
      _ => math.max(message.height, action.height),
    };
    final height = math.max(math.max(icon.height, close.height), contentHeight);
    final size = constraints.constrain(Size(width, height));
    double centered(Size part) => (size.height - part.height) / 2;
    final contentTop = (size.height - contentHeight) / 2;
    final messageTop = stacked ? contentTop : centered(message);
    final actionTop = switch (action) {
      null => null,
      _ when stacked => contentTop + message.height + _stackedGap,
      _ => centered(action),
    };
    return _ToastFit(
      icon: icon,
      message: message,
      action: action,
      close: close,
      stacked: stacked,
      contentHeight: contentHeight,
      constraints: [
        loose,
        messageConstraints,
        if (action != null) actionConstraints,
        loose,
      ],
      tops: [centered(icon), messageTop, ?actionTop, centered(close)],
      size: size,
    );
  }

  @override
  void performLayout() {
    final fit = _fit(constraints, (child, childConstraints) {
      child.layout(childConstraints, parentUsesSize: true);
      return child.size;
    });
    size = fit.size;
    final parts = _parts;
    final slotStart = fit.icon.width;
    final slotEnd = size.width - fit.close.width;
    final action = fit.action;
    _place(parts.first, 0, fit.tops.first);
    _place(parts[1], slotStart, fit.tops[1]);
    if (action != null) {
      final start = fit.stacked ? slotStart : slotEnd - action.width;
      _place(parts[2], start, fit.tops[2]);
    }
    _place(parts.last, slotEnd, fit.tops.last);
  }

  /// Puts [child] [start] from the icon's side, [top] from the top.
  void _place(RenderBox child, double start, double top) {
    final dx = switch (_textDirection) {
      TextDirection.ltr => start,
      TextDirection.rtl => size.width - start - child.size.width,
    };
    (child.parentData! as BoxParentData).offset = Offset(dx, top);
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

  @override
  double computeMinIntrinsicWidth(double height) {
    final parts = _parts;
    final beside = parts.sublist(1, parts.length - 1);
    return parts.first.getMinIntrinsicWidth(height) +
        parts.last.getMinIntrinsicWidth(height) +
        beside.fold(
          0.0,
          (widest, child) =>
              math.max(widest, child.getMinIntrinsicWidth(height)),
        );
  }

  @override
  double computeMaxIntrinsicWidth(double height) => _parts.fold(
    0.0,
    (sum, child) => sum + child.getMaxIntrinsicWidth(height),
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
        distance + fit.tops[index],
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
