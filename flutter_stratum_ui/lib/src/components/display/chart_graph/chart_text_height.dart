import 'package:material_ui/material_ui.dart' hide Badge;

/// Returns [style] as a [Text] at this place in the tree draws it, merged
/// with the ambient default text style and the bold text and text spacing
/// settings, for measuring text before it is laid out.
///
/// Internal: no barrel exports this file.
TextStyle chartDrawnStyle(BuildContext context, TextStyle style) {
  var effective = style.inherit
      ? DefaultTextStyle.of(context).style.merge(style)
      : style;
  if (MediaQuery.boldTextOf(context)) {
    effective = effective.merge(const TextStyle(fontWeight: FontWeight.bold));
  }
  return effective.merge(
    TextStyle(
      height: MediaQuery.maybeLineHeightScaleFactorOverrideOf(context),
      letterSpacing: MediaQuery.maybeLetterSpacingOverrideOf(context),
      wordSpacing: MediaQuery.maybeWordSpacingOverrideOf(context),
    ),
  );
}

/// The height of [text] in [style] at [maxWidth] and at most [maxLines] lines,
/// as a [Text] at this place in the tree draws it.
///
/// It takes [chartDrawnStyle], the locale, and the text scale the way [Text]
/// does, so a layout can decide from it before the text is laid out. A null
/// [maxLines] takes every line.
///
/// Internal: no barrel exports this file.
double chartTextHeight(
  BuildContext context, {
  required String text,
  required TextStyle style,
  required double maxWidth,
  int? maxLines,
}) => chartTextSize(
  context,
  text: text,
  style: style,
  maxWidth: maxWidth,
  maxLines: maxLines,
).height;

/// The size of [text] laid out as [chartTextHeight] measures it.
///
/// Internal: no barrel exports this file.
Size chartTextSize(
  BuildContext context, {
  required String text,
  required TextStyle style,
  required double maxWidth,
  int? maxLines,
}) {
  final defaults = DefaultTextStyle.of(context);
  final painter = TextPainter(
    text: TextSpan(text: text, style: chartDrawnStyle(context, style)),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
    maxLines: maxLines,
    ellipsis: maxLines == null ? null : '\u2026',
    textHeightBehavior:
        defaults.textHeightBehavior ??
        DefaultTextHeightBehavior.maybeOf(context),
    textWidthBasis: defaults.textWidthBasis,
  )..layout(maxWidth: maxWidth);
  final size = painter.size;
  painter.dispose();
  return size;
}
