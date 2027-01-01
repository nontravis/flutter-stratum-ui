import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign_display.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_text_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_skeleton/stratum_text_skeleton_length.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_skeleton/stratum_text_skeleton_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text_format.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text_selection.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text_spans.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/rolling_number.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/shrink_to_width.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/overflow_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

const String _emptyTextMessage =
    'A text given to StratumNumberText must not be empty; pass null to leave '
    'it out.';

/// Shows one amount, percent, or quantity on one line, its digits large and
/// its sign, decimals, and unit small.
///
/// Also called: Amount, Statistic, Price.
///
/// The default constructor writes a value in the locale's digits and marks,
/// [StratumNumberText.formatted] shows a number the app wrote, and
/// [StratumNumberText.range] shows two ends with a dash. A missing value
/// shows "--". A number that shows as zero takes the primary color and no
/// arrow. A number wider than its place shrinks to fit. [loading] shows a
/// skeleton and wins over [isHidden], which wins over a missing value. A
/// compact number draws its decimals as large as its digits and in their
/// color; with a unit such as "K", or when it dropped a digit other than 0, it
/// shows its full form in a tooltip. [isRolling] rolls the changed digits
/// of a new value, or shows it at once while motion is reduced.
///
/// ## Use when
///
/// - A number is data the reader compares or acts on, such as a balance, a
///   price, or a daily change
///
/// ## Don't use when
///
/// - The number counts unread items on an icon or tab; use the counter
/// - The value is a wallet address, an account number, or a code
///
/// ## Accessibility
///
/// - Reads as one node in words, such as "Up 1.25 percent"; a compact number
///   reads in full, and a hidden one reads "Amount hidden" alone
/// - A positive or negative color needs a sign or an arrow beside it: a debug
///   build stops without one
/// - Takes no Tab stop; a mouse press selects unless [isSelectable] is false
/// - The full-number tooltip opens on a pointer rest, a long press, or the
///   focus of the control around the number
class StratumNumberText extends StratumStatelessWidget {
  /// Writes [value] for the locale; null, NaN, and infinity show no data.
  const new(
    this.value, {
    super.key,
    this.decimals = 2,
    this.signDisplay = StratumNumberSignDisplay.negativeOnly,
    this.isCompact = false,
    this.fontSize = FontSize.s16,
    this.textColor = StratumNumberTextColor.primary,
    this.prefix,
    this.suffix,
    this.showSuffixSpace = false,
    this.showTrend = false,
    this.isApproximate = false,
    this.isMono = false,
    this.isHidden = false,
    this.isRolling = false,
    this.isSelectable = true,
    this.unitLabel,
    this.semanticsLabel,
    this.hiddenLabel,
    this.noDataLabel,
    this.loadingLabel,
    this.minusLabel,
    this.plusLabel,
    this.upLabel,
    this.downLabel,
    this.aboutLabel,
    this.percentLabel,
    super.loading,
    super.themeMode,
    this.customStyle,
  }) : assert(prefix != '', _emptyTextMessage),
       assert(suffix != '', _emptyTextMessage),
       assert(unitLabel != '', _emptyTextMessage),
       assert(semanticsLabel != '', _emptyTextMessage),
       assert(hiddenLabel != '', _emptyTextMessage),
       assert(noDataLabel != '', _emptyTextMessage),
       assert(loadingLabel != '', _emptyTextMessage),
       assert(minusLabel != '', _emptyTextMessage),
       assert(plusLabel != '', _emptyTextMessage),
       assert(upLabel != '', _emptyTextMessage),
       assert(downLabel != '', _emptyTextMessage),
       assert(aboutLabel != '', _emptyTextMessage),
       assert(percentLabel != '', _emptyTextMessage),
       rangeEnd = null,
       number = null,
       decimal = null,
       sign = null,
       rangeLabel = null,
       _isRange = false;

  /// Shows a number the app already wrote, such as an exact amount a double
  /// cannot hold.
  const new formatted({
    super.key,
    required this.number,
    this.decimal,
    this.sign,
    this.fontSize = FontSize.s16,
    this.textColor = StratumNumberTextColor.primary,
    this.prefix,
    this.suffix,
    this.showSuffixSpace = false,
    this.showTrend = false,
    this.isApproximate = false,
    this.isMono = false,
    this.isHidden = false,
    this.isSelectable = true,
    this.unitLabel,
    this.semanticsLabel,
    this.hiddenLabel,
    this.noDataLabel,
    this.loadingLabel,
    this.minusLabel,
    this.plusLabel,
    this.upLabel,
    this.downLabel,
    this.aboutLabel,
    this.percentLabel,
    super.loading,
    super.themeMode,
    this.customStyle,
  }) : assert(number != '', _emptyTextMessage),
       assert(decimal != '', _emptyTextMessage),
       assert(prefix != '', _emptyTextMessage),
       assert(suffix != '', _emptyTextMessage),
       assert(unitLabel != '', _emptyTextMessage),
       assert(semanticsLabel != '', _emptyTextMessage),
       assert(hiddenLabel != '', _emptyTextMessage),
       assert(noDataLabel != '', _emptyTextMessage),
       assert(loadingLabel != '', _emptyTextMessage),
       assert(minusLabel != '', _emptyTextMessage),
       assert(plusLabel != '', _emptyTextMessage),
       assert(upLabel != '', _emptyTextMessage),
       assert(downLabel != '', _emptyTextMessage),
       assert(aboutLabel != '', _emptyTextMessage),
       assert(percentLabel != '', _emptyTextMessage),
       value = null,
       rangeEnd = null,
       decimals = 0,
       signDisplay = StratumNumberSignDisplay.negativeOnly,
       isCompact = false,
       isRolling = false,
       rangeLabel = null,
       _isRange = false;

  /// Shows [from] and [to] with a dash between, read as one phrase; no data
  /// when either is missing.
  ///
  /// Only an end below zero gives a positive or negative [textColor] its cue.
  const new range(
    num? from,
    num? to, {
    super.key,
    this.decimals = 2,
    this.isCompact = false,
    this.fontSize = FontSize.s16,
    this.textColor = StratumNumberTextColor.primary,
    this.prefix,
    this.suffix,
    this.showSuffixSpace = false,
    this.isApproximate = false,
    this.isMono = false,
    this.isHidden = false,
    this.isSelectable = true,
    this.unitLabel,
    this.semanticsLabel,
    this.hiddenLabel,
    this.noDataLabel,
    this.loadingLabel,
    this.minusLabel,
    this.aboutLabel,
    this.percentLabel,
    this.rangeLabel,
    super.loading,
    super.themeMode,
    this.customStyle,
  }) : assert(prefix != '', _emptyTextMessage),
       assert(suffix != '', _emptyTextMessage),
       assert(unitLabel != '', _emptyTextMessage),
       assert(semanticsLabel != '', _emptyTextMessage),
       assert(hiddenLabel != '', _emptyTextMessage),
       assert(noDataLabel != '', _emptyTextMessage),
       assert(loadingLabel != '', _emptyTextMessage),
       assert(minusLabel != '', _emptyTextMessage),
       assert(aboutLabel != '', _emptyTextMessage),
       assert(percentLabel != '', _emptyTextMessage),
       assert(rangeLabel != '', _emptyTextMessage),
       value = from,
       rangeEnd = to,
       number = null,
       decimal = null,
       sign = null,
       signDisplay = StratumNumberSignDisplay.negativeOnly,
       showTrend = false,
       isRolling = false,
       plusLabel = null,
       upLabel = null,
       downLabel = null,
       _isRange = true;

  /// The value to write, or the start of a range.
  final num? value;

  /// The end of a range.
  final num? rangeEnd;

  /// The digits the app wrote, such as "10,000"; null shows no data.
  final String? number;

  /// The decimals the app wrote, mark included, such as ".00".
  final String? decimal;

  /// The sign of [number]; null shows none and gives the trend no arrow.
  final StratumNumberSign? sign;

  /// How many decimals a value shows, zeros included; a compact number shows
  /// at most one and reads with this many.
  final int decimals;

  final StratumNumberSignDisplay signDisplay;

  /// Shows the locale's short form, such as "1.2K".
  final bool isCompact;

  /// The size of the digits; the small parts follow it.
  final FontSize fontSize;

  final StratumNumberTextColor textColor;

  /// Stands before the digits, such as "฿".
  final String? prefix;

  /// Stands after the digits, such as "%" or "BTC".
  final String? suffix;

  /// Puts a gap before [suffix]; meant for a unit in letters.
  final bool showSuffixSpace;

  /// Puts an arrow before the number, up above zero and down below, whatever
  /// [textColor] is.
  final bool showTrend;

  /// Puts "~" before every other part.
  final bool isApproximate;

  /// Draws every part in the number type's mono font.
  final bool isMono;

  /// Shows four dots in place of the digits, whatever the value; [prefix]
  /// and [suffix] stay.
  final bool isHidden;

  /// Rolls each changed digit to its new one when [value] changes: up as the
  /// number grows, down as it falls.
  ///
  /// The first value never rolls, nor does a number that becomes hidden,
  /// shown, loading, or missing.
  final bool isRolling;

  /// Lets a person select the number and copy the text shown: a mouse drag
  /// selects a part, and a double or triple click or a touch long press all.
  /// That long press selects nothing where it does something else: on a cut
  /// compact number, in a list item it moves, and in a tooltip container.
  ///
  /// Set it to false in a press handler of your own, whose mouse click and
  /// touch long press the number takes; inside a Stratum control, and in a
  /// page's [SelectionArea], which the number joins, it changes nothing.
  final bool isSelectable;

  /// The unit a screen reader says, such as "baht"; null reads "percent" for
  /// "%", else [suffix], else [prefix].
  final String? unitLabel;

  /// What a screen reader reads in place of the whole phrase; never read
  /// while [isHidden] or [loading], as it may hold the value.
  final String? semanticsLabel;

  /// Replaces "Amount hidden".
  final String? hiddenLabel;

  /// Replaces "No data".
  final String? noDataLabel;

  /// Replaces "Loading".
  final String? loadingLabel;

  /// Replaces "Minus".
  final String? minusLabel;

  /// Replaces "Plus".
  final String? plusLabel;

  /// Replaces "Up", read in place of a plus while the arrow shows.
  final String? upLabel;

  /// Replaces "Down", read in place of a minus while the arrow shows.
  final String? downLabel;

  /// Replaces "About".
  final String? aboutLabel;

  /// Replaces "percent".
  final String? percentLabel;

  /// Replaces "to", the word between the ends of a range.
  final String? rangeLabel;

  /// The number's own box style over the theme's, field by field.
  final WidgetStyle? customStyle;

  final bool _isRange;

  @internal
  bool get isRange => _isRange;

  @override
  Widget build(BuildContext context) {
    final locale = builtInLocaleOf(context);
    if (loading) {
      return _box(
        context,
        label: loadingLabel ?? builtInLabelsFor(locale).loadingLabel,
        builder: _skeleton,
      );
    }
    if (isHidden) {
      return _box(
        context,
        label: hiddenLabel ?? builtInLabelsFor(locale).amountHiddenLabel,
        builder: (context) => _line(context, const [
          numberTextHiddenParts,
        ], StratumNumberTextColor.primary),
      );
    }
    final from = _startParts(locale);
    final to = _valueParts(rangeEnd, locale, isCompact: isCompact);
    final ends = from == null || (_isRange && to == null)
        ? const <NumberTextParts>[]
        : [from, ?to];
    final shownColor = ends.every((end) => end.isZero)
        ? StratumNumberTextColor.primary
        : textColor;
    assert(
      _hasCueFor(shownColor, ends),
      'StratumNumberText shows the ${shownColor.name} color with neither a '
      'sign nor an arrow, so color is the only cue. '
      '${_isRange ? 'Use' : 'Show the sign (a written number needs its sign), '
                'turn showTrend on, or use'} another color.',
    );
    final fullFrom = _fullParts(value, locale);
    final fullTo = _fullParts(rangeEnd, locale);
    return _box(
      context,
      label: semanticsLabel ?? _reading(locale, from, to, fullFrom, fullTo),
      builder: (context) => _rolling(context, locale, ends, (context, roll) {
        if (!isCompact || ends.isEmpty || fullFrom == null) {
          return _line(context, ends, shownColor, roll: roll);
        }
        final full = numberTextFullShownOf(
          from: ends.first,
          fullFrom: fullFrom,
          to: ends.elementAtOrNull(1),
          fullTo: fullTo,
          locale: locale,
          isApproximate: isApproximate,
          prefix: prefix,
          suffix: suffix,
          showSuffixSpace: showSuffixSpace,
        );
        return OverflowTooltip(
          text: full ?? '',
          isCut: full != null,
          // A copy of the number takes the text it shows, not this one too.
          isSelectable: false,
          textDirection: TextDirection.ltr,
          child: _line(
            context,
            ends,
            shownColor,
            roll: roll,
            isCut: full != null,
          ),
        );
      }),
    );
  }

  /// What [builder] builds, over the roll of its digits while [isRolling].
  Widget _rolling(
    BuildContext context,
    Locale locale,
    List<NumberTextParts> ends,
    NumberRollBuilder builder,
  ) {
    final value = this.value;
    if (!isRolling || value == null || ends.isEmpty) {
      return builder(context, null);
    }
    return RollingNumber(
      value: value,
      partsOf: (value) => _valueParts(value, locale, isCompact: isCompact),
      builder: builder,
    );
  }

  /// The one node of the number, in its own box style.
  ///
  /// [builder] gets a context under the scope the base lays for a given
  /// [themeMode].
  Widget _box(
    BuildContext context, {
    required String label,
    required WidgetBuilder builder,
  }) => Semantics(
    container: true,
    label: label,
    excludeSemantics: true,
    child: ContainerLayout(
      style: resolveStyle(context, const WidgetStyle(), customStyle),
      child: Builder(builder: builder),
    ),
  );

  Widget _skeleton(BuildContext context) {
    final sample = numberTextLoadingSample(
      context,
      fontSize: fontSize,
      isMono: isMono,
    );
    final side = fontSize.value;
    // The skeleton scales its row by the text scale, which the sample has.
    final scale = MediaQuery.textScalerOf(context).scale(side) / side;
    return ShrinkToWidth(
      child: _SampleBaseline(
        baseline: sample.baseline,
        child: Align(
          alignment: AlignmentDirectional.topStart,
          widthFactor: 1,
          heightFactor: 1,
          child: SizedBox(
            width: sample.size.width,
            child: StratumTextSkeleton(
              fontSize: fontSize,
              length: StratumTextSkeletonLength.full,
              metrics: StratumTextSkeletonMetrics(
                rowHeight: sample.size.height / scale,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _line(
    BuildContext context,
    List<NumberTextParts> ends,
    StratumNumberTextColor shownColor, {
    NumberRoll? roll,
    bool isCut = false,
  }) {
    final isRightToLeft = Directionality.of(context) == TextDirection.rtl;
    final text = numberTextSpan(
      context,
      from: ends.firstOrNull,
      to: ends.elementAtOrNull(1),
      roll: roll,
      fontSize: fontSize,
      textColor: shownColor,
      prefix: prefix,
      suffix: suffix,
      showSuffixSpace: showSuffixSpace,
      showTrend: showTrend,
      isApproximate: isApproximate && !isHidden,
      isMono: isMono,
      isCompact: isCompact,
    );
    final line = ShrinkToWidth(
      child: Text.rich(
        text,
        strutStyle: numberTextStrutOf(
          context,
          fontSize: fontSize,
          isMono: isMono,
        ),
        textDirection: TextDirection.ltr,
        textAlign: isRightToLeft ? TextAlign.right : TextAlign.left,
        softWrap: false,
        maxLines: 1,
      ),
    );
    return NumberTextSelection(
      isSelectable: isSelectable,
      // The long press on a cut number opens the full one.
      selectsOnLongPress: !isCut,
      text: text.toPlainText(),
      child: line,
    );
  }

  NumberTextParts? _startParts(Locale locale) => number == null
      ? _valueParts(value, locale, isCompact: isCompact)
      : writtenNumberTextParts(
          number: number,
          locale: locale,
          decimal: decimal,
          sign: sign,
        );

  NumberTextParts? _valueParts(
    num? value,
    Locale locale, {
    required bool isCompact,
  }) => numberTextPartsOf(
    value,
    locale: locale,
    decimals: decimals,
    signDisplay: signDisplay,
    isCompact: isCompact,
  );

  bool _hasCueFor(StratumNumberTextColor color, List<NumberTextParts> ends) =>
      switch (color) {
        StratumNumberTextColor.primary ||
        StratumNumberTextColor.secondary ||
        StratumNumberTextColor.tertiary => true,
        StratumNumberTextColor.positive ||
        StratumNumberTextColor.negative => ends.any(
          (end) => end.sign.isNotEmpty || (showTrend && end.direction != 0),
        ),
      };

  /// What a compact number reads and shows in its tooltip.
  NumberTextParts? _fullParts(num? value, Locale locale) =>
      isCompact ? _valueParts(value, locale, isCompact: false) : null;

  String _reading(
    Locale locale,
    NumberTextParts? from,
    NumberTextParts? to,
    NumberTextParts? fullFrom,
    NumberTextParts? fullTo,
  ) => numberTextOf(
    from: from,
    to: to,
    isRange: _isRange,
    fullFrom: fullFrom,
    fullTo: fullTo,
    words: numberTextWordsOf(
      locale,
      minus: minusLabel,
      plus: plusLabel,
      up: upLabel,
      down: downLabel,
      about: aboutLabel,
      percent: percentLabel,
      range: rangeLabel,
      noData: noDataLabel,
    ),
    isApproximate: isApproximate,
    readsTrend: showTrend,
    prefix: prefix,
    suffix: suffix,
    showSuffixSpace: showSuffixSpace,
    unitLabel: unitLabel,
  ).read;
}

/// Gives [child], which draws no text, the baseline of the number it stands
/// in for, so the text beside it stays put.
class _SampleBaseline extends SingleChildRenderObjectWidget {
  const new({required this.baseline, super.child});

  final double baseline;

  @override
  _RenderSampleBaseline createRenderObject(BuildContext context) =>
      _RenderSampleBaseline(baseline);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSampleBaseline renderObject,
  ) {
    renderObject.baseline = baseline;
  }
}

class _RenderSampleBaseline extends RenderProxyBox {
  new(this._baseline);

  double _baseline;

  set baseline(double value) {
    if (_baseline == value) return;
    _baseline = value;
    markNeedsLayout();
  }

  @override
  double computeDistanceToActualBaseline(TextBaseline baseline) => _baseline;

  @override
  double computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _baseline;
}
