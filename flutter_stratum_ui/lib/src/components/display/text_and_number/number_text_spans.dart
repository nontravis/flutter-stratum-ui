import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_text_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text_format.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text_steps.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:intl/intl.dart' show Bidi;
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// How far down its box the arrow glyph ends, as a share of its side.
const double _arrowFoot = 57 / 64;

/// The number a loading one is as wide as.
const String _loadingPrefix = '\u0E3F';
const NumberTextParts _loadingParts = NumberTextParts(
  sign: '',
  number: '10,000',
  decimal: '.00',
  compactUnit: '',
  direction: 1,
  isZero: false,
);

/// Takes no width and draws nothing.
const String _leftToRightMark = '\u200E';

/// The number type at [fontSize], in the color of the digits, with every
/// digit as wide as the next.
@internal
TextStyle numberTextStyleOf(
  BuildContext context, {
  required FontSize fontSize,
  required StratumNumberTextColor textColor,
  bool isMono = false,
}) {
  final recipe = StratumTextStyle.number.copyWith(
    fontSize: fontSize,
    isMono: isMono,
  );
  final colored = switch (textColor) {
    StratumNumberTextColor.primary => recipe.colorPrimary,
    StratumNumberTextColor.secondary => recipe.colorSecondary,
    StratumNumberTextColor.tertiary => recipe.colorTertiary,
    StratumNumberTextColor.positive => recipe.color(
      StratumTheme.of(context).color.text.color.positive,
    ),
    StratumNumberTextColor.negative => recipe.color(
      StratumTheme.of(context).color.text.color.negative,
    ),
  };
  return colored
      .build(context)
      .copyWith(
        // Each part sets its own weight, which hides the one Text would give.
        fontWeight: MediaQuery.boldTextOf(context) ? FontWeight.bold : null,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}

/// Keeps the line of a number as high as the digits' own, whatever small
/// parts show.
@internal
StrutStyle numberTextStrutOf(
  BuildContext context, {
  required FontSize fontSize,
  required bool isMono,
}) => StrutStyle.fromTextStyle(
  numberTextStyleOf(
    context,
    fontSize: fontSize,
    textColor: StratumNumberTextColor.primary,
    isMono: isMono,
  ),
  forceStrutHeight: true,
);

/// The one line a number draws, its parts in reading order.
///
/// - [from]: null draws two dashes and no other part.
/// - [to]: the second end of a range, or null.
@internal
TextSpan numberTextSpan(
  BuildContext context, {
  required NumberTextParts? from,
  NumberTextParts? to,
  required FontSize fontSize,
  required StratumNumberTextColor textColor,
  String? prefix,
  String? suffix,
  bool showSuffixSpace = false,
  bool showTrend = false,
  bool isApproximate = false,
  bool isMono = false,
}) {
  TextStyle styleOf(FontSize size, StratumNumberTextColor color) =>
      numberTextStyleOf(
        context,
        fontSize: size,
        textColor: color,
        isMono: isMono,
      );
  if (from == null) {
    return TextSpan(
      text: numberTextMissing,
      style: styleOf(fontSize, StratumNumberTextColor.tertiary),
    );
  }

  final steps = numberTextStepsOf(fontSize, StratumTheme.of(context));
  final smallColor = textColor == StratumNumberTextColor.primary
      ? StratumNumberTextColor.secondary
      : textColor;
  final smallStyle = styleOf(steps.part, smallColor);
  final decimalStyle = styleOf(steps.decimal, smallColor);

  List<InlineSpan> endOf(NumberTextParts parts) => [
    if (parts.sign.isNotEmpty) TextSpan(text: parts.sign, style: smallStyle),
    if (prefix != null) TextSpan(text: prefix, style: smallStyle),
    TextSpan(text: parts.number),
    if (parts.decimal.isNotEmpty)
      TextSpan(text: parts.decimal, style: decimalStyle),
    if (parts.compactUnit.isNotEmpty)
      TextSpan(text: parts.compactUnit, style: smallStyle),
    if (suffix != null) ...[
      if (showSuffixSpace) _gap(steps.suffixGap),
      TextSpan(text: suffix, style: smallStyle),
    ],
  ];

  return TextSpan(
    style: styleOf(fontSize, textColor),
    children: _inReadingOrder([
      if (isApproximate) TextSpan(text: numberTextAbout, style: smallStyle),
      if (showTrend && from.direction != 0) ...[
        _arrow(
          isUp: from.direction > 0,
          side: steps.arrowSide,
          color: smallStyle.color,
        ),
        _gap(steps.arrowGap),
      ],
      ...endOf(from),
      if (to != null) ...[
        TextSpan(
          text: numberTextRangeDash,
          style: styleOf(fontSize, smallColor),
        ),
        ...endOf(to),
      ],
    ]),
  );
}

/// The room the sample of a loading number takes.
@internal
class NumberTextSample {
  const new({required this.size, required this.baseline});

  final Size size;

  /// From the top down to the alphabetic baseline.
  final double baseline;
}

/// The sample a loading number holds the place of, at the text scale.
@internal
NumberTextSample numberTextLoadingSample(
  BuildContext context, {
  required FontSize fontSize,
  required bool isMono,
}) {
  final painter = TextPainter(
    text: TextSpan(
      style: DefaultTextStyle.of(context).style,
      children: [
        numberTextSpan(
          context,
          from: _loadingParts,
          fontSize: fontSize,
          textColor: StratumNumberTextColor.primary,
          prefix: _loadingPrefix,
          isMono: isMono,
        ),
      ],
    ),
    strutStyle: numberTextStrutOf(context, fontSize: fontSize, isMono: isMono),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    locale: Localizations.maybeLocaleOf(context),
    maxLines: 1,
  )..layout();
  final sample = NumberTextSample(
    size: painter.size,
    baseline: painter.computeDistanceToActualBaseline(TextBaseline.alphabetic),
  );
  painter.dispose();
  return sample;
}

/// Keeps [parts] from trading places when one holds right-to-left letters or
/// digits; other parts stay free of marks, which a copy would carry along.
List<InlineSpan> _inReadingOrder(List<InlineSpan> parts) {
  if (!Bidi.hasAnyRtl(TextSpan(children: parts).toPlainText())) return parts;
  return [
    for (final part in parts) ...[part, const TextSpan(text: _leftToRightMark)],
  ];
}

WidgetSpan _gap(double width) => WidgetSpan(
  alignment: PlaceholderAlignment.aboveBaseline,
  baseline: TextBaseline.alphabetic,
  child: SizedBox(width: width),
);

/// The arrow with the end of its glyph, not of its box, on the baseline.
WidgetSpan _arrow({
  required bool isUp,
  required double side,
  required Color? color,
}) => WidgetSpan(
  alignment: PlaceholderAlignment.aboveBaseline,
  baseline: TextBaseline.alphabetic,
  child: SizedBox(
    width: side,
    height: side * _arrowFoot,
    child: OverflowBox(
      alignment: Alignment.topCenter,
      maxHeight: side,
      child: Icon(
        isUp ? PhosphorIconsBold.arrowUp : PhosphorIconsBold.arrowDown,
        size: side,
        color: color,
      ),
    ),
  ),
);
