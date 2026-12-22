import 'package:material_ui/material_ui.dart' hide Badge;

/// The height of [text] in [style] at [maxWidth] and at most [maxLines] lines,
/// as a [Text] at this place in the tree draws it.
///
/// It merges the ambient default text style, the bold text and text spacing
/// settings, the locale, and the text scale the way [Text] does, so a layout
/// can decide from it before the text is laid out. A null [maxLines] takes
/// every line.
///
/// Internal: no barrel exports this file.
double chartTextHeight(
  BuildContext context, {
  required String text,
  required TextStyle style,
  required double maxWidth,
  int? maxLines,
}) {
  final defaults = DefaultTextStyle.of(context);
  var effective = style.inherit ? defaults.style.merge(style) : style;
  if (MediaQuery.boldTextOf(context)) {
    effective = effective.merge(const TextStyle(fontWeight: FontWeight.bold));
  }
  effective = effective.merge(
    TextStyle(
      height: MediaQuery.maybeLineHeightScaleFactorOverrideOf(context),
      letterSpacing: MediaQuery.maybeLetterSpacingOverrideOf(context),
      wordSpacing: MediaQuery.maybeWordSpacingOverrideOf(context),
    ),
  );
  final painter = TextPainter(
    text: TextSpan(text: text, style: effective),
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
  final height = painter.height;
  painter.dispose();
  return height;
}
