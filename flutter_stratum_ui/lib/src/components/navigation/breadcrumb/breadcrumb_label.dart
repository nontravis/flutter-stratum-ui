import 'dart:math' as math;

import 'package:flutter/rendering.dart'
    show PaintingContext, RelayoutWhenSystemFontsChangeMixin, RenderProxyBox;
import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb_fit.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/stratum_text.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The text of one breadcrumb section: [label] on one line, cut with an
/// ellipsis where the section is narrower.
///
/// Library-internal: the barrel never exports it; tests read it.
///
/// The text engine keeps at least one character before an ellipsis and paints
/// an empty line where even that does not fit. Where the box is narrower than
/// [label]'s first character and an ellipsis, this paints a lone ellipsis in
/// the same style instead. The full text stays in the tooltip and the
/// semantics.
class BreadcrumbLabel extends StatelessWidget {
  const new({super.key, required this.label, required this.style});

  /// The text of the link.
  final String label;

  /// The style the label is painted in.
  final TextStyle style;

  @override
  Widget build(BuildContext context) => BreadcrumbEllipsisFloor(
    collapseBelow: math.min(
      breadcrumbClusterEllipsisWidth(context, label, style),
      breadcrumbLabelWidth(context, label, style),
    ),
    ellipsisStyle: breadcrumbPaintedStyle(context, style),
    textScaler: MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling,
    locale: Localizations.maybeLocaleOf(context),
    textDirection: Directionality.of(context),
    child: StratumText(
      label,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      tooltipOnOverflow: true,
      style: style,
    ),
  );
}

/// Sizes, reads, and answers touches as its label child, and paints a lone
/// ellipsis in the label's place while the label is narrower than
/// [collapseBelow].
class BreadcrumbEllipsisFloor extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required this.collapseBelow,
    required this.ellipsisStyle,
    required this.textScaler,
    required this.locale,
    required this.textDirection,
    required super.child,
  });

  /// The width in px below which the ellipsis replaces the label.
  final double collapseBelow;

  /// The whole style the ellipsis paints in, as the label's text paints.
  final TextStyle ellipsisStyle;

  /// The text scale the ellipsis paints at.
  final TextScaler textScaler;

  /// The locale the ellipsis is shaped in.
  final Locale? locale;

  /// The side the ellipsis sits on in the label's box.
  final TextDirection textDirection;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderBreadcrumbEllipsisFloor(
        collapseBelow: collapseBelow,
        ellipsisStyle: ellipsisStyle,
        textScaler: textScaler,
        locale: locale,
        textDirection: textDirection,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderBreadcrumbEllipsisFloor renderObject,
  ) {
    renderObject
      ..collapseBelow = collapseBelow
      ..ellipsisStyle = ellipsisStyle
      ..textScaler = textScaler
      ..locale = locale
      ..textDirection = textDirection;
  }
}

/// The render object of [BreadcrumbEllipsisFloor].
class RenderBreadcrumbEllipsisFloor extends RenderProxyBox
    with RelayoutWhenSystemFontsChangeMixin {
  new({
    required double collapseBelow,
    required TextStyle ellipsisStyle,
    required TextScaler textScaler,
    required Locale? locale,
    required TextDirection textDirection,
  }) : _collapseBelow = collapseBelow,
       _ellipsis = TextPainter(
         text: TextSpan(text: '…', style: ellipsisStyle),
         textScaler: textScaler,
         locale: locale,
         textDirection: textDirection,
         maxLines: 1,
       );

  final TextPainter _ellipsis;

  double _collapseBelow;
  set collapseBelow(double value) {
    if (_collapseBelow == value) return;
    _collapseBelow = value;
    markNeedsLayout();
  }

  set ellipsisStyle(TextStyle value) {
    if (_ellipsis.text!.style == value) return;
    _ellipsis.text = TextSpan(text: '…', style: value);
    markNeedsPaint();
  }

  set textScaler(TextScaler value) {
    if (_ellipsis.textScaler == value) return;
    _ellipsis.textScaler = value;
    markNeedsPaint();
  }

  set locale(Locale? value) {
    if (_ellipsis.locale == value) return;
    _ellipsis.locale = value;
    markNeedsPaint();
  }

  set textDirection(TextDirection value) {
    if (_ellipsis.textDirection == value) return;
    _ellipsis.textDirection = value;
    markNeedsPaint();
  }

  bool _isCollapsed = false;

  /// Whether the ellipsis is painted in the label's place, as of the last
  /// layout.
  bool get isCollapsed => _isCollapsed;

  @override
  void systemFontsDidChange() {
    super.systemFontsDidChange();
    _ellipsis.markNeedsLayout();
  }

  @override
  void performLayout() {
    super.performLayout();
    final isCollapsed = size.width < _collapseBelow;
    if (_isCollapsed == isCollapsed) return;
    _isCollapsed = isCollapsed;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_isCollapsed) return super.paint(context, offset);
    // Tight to the label's width, the ellipsis aligns to the text start.
    _ellipsis
      ..layout(minWidth: size.width, maxWidth: size.width)
      ..paint(context.canvas, offset);
  }

  @override
  void dispose() {
    _ellipsis.dispose();
    super.dispose();
  }
}
