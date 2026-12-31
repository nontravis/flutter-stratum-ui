import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/built_in_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_mark.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chart/stratum_trend_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign_display.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_text_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_skeleton/stratum_text_skeleton_length.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/chart_graph/sparkline.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text_format.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text_selection.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text_spans.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text_steps.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/shrink_to_width.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:meta/meta.dart';

/// Says how far a number moved, which way, and since when: a mark, a signed
/// number, and a [note] such as "vs last month", on one line.
///
/// Also called: Delta, Badge Delta, Trend.
///
/// [number] gives the value or the ready text, its unit, and its words. Its
/// size, color, mono font, sign display, and arrow are not read, as the trend
/// sets them, nor are its `isRolling`, `isSelectable`, `themeMode`, and
/// `customStyle`.
///
/// [mark] is a line through [values], an arrow that follows the number's sign,
/// or nothing. [trendColor] says whether the move is good and colors the mark
/// and the number together; a number that shows as zero is neutral and has no
/// sign or arrow. [style] puts the number and an arrow in a badge, and leaves a
/// line outside. A missing number shows "--" and the [note] alone, and
/// [loading] shows one skeleton bar. The [note] takes the next line when there
/// is no room; a number wider than its place shrinks to fit.
///
/// ## Use when
///
/// - A main number needs a quiet line that says whether it is better than
///   before
///
/// ## Don't use when
///
/// - Only the shape of the move matters, such as in a table column; use the
///   sparkline
/// - The number has no earlier period to compare with; use the number text
///
/// ## Accessibility
///
/// - Reads as one phrase, such as "Up 10 percent, vs last month"; the mark and
///   the badge are silent
/// - A positive or negative color needs a sign: a debug build stops on a
///   number written with none
/// - Takes no focus, pointer, or key; the loading shimmer stops while motion is
///   reduced
class StratumTrendText extends StratumStatelessWidget {
  const new({
    super.key,
    required this.number,
    this.values = const [],
    this.mark = StratumTrendMark.line,
    this.note,
    this.semanticsLabel,
    this.trendColor = StratumTrendColor.neutral,
    this.fontSize = FontSize.s14,
    this.style = StratumTrendTextStyle.ghost,
    super.loading,
    super.themeMode,
    this.customStyle,
  }) : assert(
         note != '',
         'StratumTrendText.note must not be empty; leave it null for no note.',
       ),
       assert(
         semanticsLabel != '',
         'StratumTrendText.semanticsLabel must not be empty; leave it null to '
         'read the number and the note.',
       ),
       assert(
         fontSize == FontSize.s14 ||
             fontSize == FontSize.s12 ||
             fontSize == FontSize.s10,
         'StratumTrendText.fontSize must be s14, s12, or s10.',
       );

  /// The change: a value to write, or ready text parts whose sign sets the
  /// arrow; no value shows no data.
  ///
  /// A range has no one direction, so it stops a debug build. A hidden number
  /// shows its dots with no mark, sign, or color that could tell its value.
  final StratumNumberText number;

  /// The real values the line draws, first to last; none draws no line.
  final List<num> values;

  final StratumTrendMark mark;

  /// The words after the number, such as "vs last month".
  final String? note;

  /// What a screen reader reads in place of the whole phrase; never read while
  /// the number is hidden or [loading], as it may hold the value.
  final String? semanticsLabel;

  /// Whether the move is good, bad, or neither.
  final StratumTrendColor trendColor;

  /// One of `s14`, `s12`, and `s10`.
  final FontSize fontSize;

  final StratumTrendTextStyle style;

  /// The trend's own box style over the theme's, field by field.
  final WidgetStyle? customStyle;

  @override
  Widget build(BuildContext context) {
    assert(
      !number.isRange,
      'StratumTrendText.number must not be a range, which has no one '
      'direction.',
    );
    final locale = builtInLocaleOf(context);
    if (loading || number.loading) {
      return _box(
        context,
        label: number.loadingLabel ?? builtInLabelsFor(locale).loadingLabel,
        builder: _skeleton,
      );
    }
    final ends = shownEnds(locale);
    assert(
      ends.isEmpty ||
          _shownColor(ends) == StratumTrendColor.neutral ||
          ends.any((end) => end.sign.isNotEmpty),
      'StratumTrendText shows the ${trendColor.name} color with no sign, so '
      'color is the only cue. Give the written number its sign, or use the '
      'neutral color.',
    );
    return _box(
      context,
      label: _reading(locale, ends),
      builder: (context) => _line(context, ends),
    );
  }

  /// The one or two numbers drawn; empty for a missing number.
  ///
  /// A hidden number, a range too, is one group of dots. Only a release build
  /// draws a range, so a test asks here for what one shows.
  @internal
  List<NumberTextParts> shownEnds(Locale locale) {
    if (number.isHidden) return const [numberTextHiddenParts];
    final from = _startParts(locale);
    final to = number.isRange
        ? _valueParts(number.rangeEnd, locale, isCompact: number.isCompact)
        : null;
    final isMissing = from == null || (number.isRange && to == null);
    return isMissing ? const [] : [from, ?to];
  }

  /// The one node of the trend, in its own box style.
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
    final side = _step.value;
    final scale = MediaQuery.textScalerOf(context).scale(side) / side;
    final width = switch (_step) {
      FontSize.s10 => 113.0,
      FontSize.s12 => 134.0,
      _ => 166.0,
    };
    return Align(
      alignment: AlignmentDirectional.topStart,
      widthFactor: 1,
      heightFactor: 1,
      child: SizedBox(
        width: width * scale,
        child: StratumTextSkeleton(
          fontSize: _step,
          length: StratumTextSkeletonLength.full,
        ),
      ),
    );
  }

  /// The value and the note; empty [ends] show no data.
  Widget _line(BuildContext context, List<NumberTextParts> ends) {
    final space = StratumTheme.of(context).space;
    final note = this.note;
    return WrapLayout(
      crossAxisAlignment: WrapCrossAlignment.center,
      gap: _step == FontSize.s14 ? space.xs3 : space.xs4,
      runGap: 0,
      children: [
        _value(context, ends),
        if (note != null) Text(note, style: _noteStyle.build(context)),
      ],
    );
  }

  Widget _value(BuildContext context, List<NumberTextParts> ends) {
    final space = StratumTheme.of(context).space;
    final variant = ends.isEmpty ? null : _badgeVariant;
    final color = _shownColor(ends);
    final hidesMark = ends.isEmpty || number.isHidden || number.isRange;
    final arrow = hidesMark || mark != StratumTrendMark.arrow
        ? null
        : _arrowOf(ends.first.direction);
    late final badgeLabel = _badgeLabel(context, ends);
    return RowLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: variant == null || _step == FontSize.s10 ? space.xs4 : space.xs3,
      children: [
        if (!hidesMark &&
            mark == StratumTrendMark.line &&
            values.any((value) => value.isFinite))
          StratumSparkline(
            values: values,
            trendColor: color,
            size: _step == FontSize.s14 ? WidgetSize.medium : WidgetSize.small,
          ),
        Flexible(
          child: ShrinkToWidth(
            child: variant == null
                ? _plainNumber(context, ends, color: color, arrow: arrow)
                : NumberTextSelection(
                    text: badgeLabel,
                    child: _NumberBadge(
                      label: badgeLabel,
                      icon: arrow == null ? null : Icon(arrow),
                      variant: variant,
                      color: switch (color) {
                        StratumTrendColor.positive => StratumBadgeColor.green,
                        StratumTrendColor.negative => StratumBadgeColor.red,
                        StratumTrendColor.neutral => StratumBadgeColor.gray,
                      },
                      size: _step == FontSize.s10
                          ? WidgetSize.small
                          : WidgetSize.medium,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  /// The number as text, after its arrow.
  ///
  /// The arrow stands outside the text, which always runs left to right, so it
  /// keeps the start side in right-to-left text.
  Widget _plainNumber(
    BuildContext context,
    List<NumberTextParts> ends, {
    required StratumTrendColor color,
    required IconData? arrow,
  }) {
    final textColor = switch (color) {
      StratumTrendColor.positive => StratumNumberTextColor.positive,
      StratumTrendColor.negative => StratumNumberTextColor.negative,
      StratumTrendColor.neutral => StratumNumberTextColor.secondary,
    };
    final isMono = ends.isNotEmpty;
    final span = numberTextSpan(
      context,
      from: ends.firstOrNull,
      to: ends.elementAtOrNull(1),
      fontSize: _step,
      textColor: textColor,
      prefix: number.prefix,
      suffix: number.suffix,
      showSuffixSpace: number.showSuffixSpace,
      isApproximate: number.isApproximate && !number.isHidden,
      isMono: isMono,
      isCompact: number.isCompact,
    );
    final text = NumberTextSelection(
      text: span.toPlainText(),
      child: Text.rich(
        span,
        strutStyle: numberTextStrutOf(context, fontSize: _step, isMono: isMono),
        textDirection: TextDirection.ltr,
        softWrap: false,
        maxLines: 1,
      ),
    );
    if (arrow == null) return text;
    final steps = numberTextStepsOf(_step, StratumTheme.of(context));
    final side = _step.value;
    final scale = MediaQuery.textScalerOf(context).scale(side) / side;
    return RowLayout(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      gap: steps.arrowGap * scale,
      children: [
        Icon(
          arrow,
          size: steps.arrowSide * scale,
          color: numberTextStyleOf(
            context,
            fontSize: _step,
            textColor: textColor,
          ).color,
        ),
        text,
      ],
    );
  }

  /// The number as the plain text of a badge.
  ///
  /// A badge's text runs with the app, so in right-to-left text the number
  /// runs left to right on its own.
  String _badgeLabel(BuildContext context, List<NumberTextParts> ends) {
    final shown = _phrase(builtInLocaleOf(context), ends).shown;
    return Directionality.of(context) == TextDirection.ltr
        ? shown
        : '$numberTextLeftToRightIsolate$shown$numberTextPopIsolate';
  }

  String _reading(Locale locale, List<NumberTextParts> ends) {
    if (!number.isHidden && semanticsLabel != null) return semanticsLabel!;
    final read = number.isHidden
        ? number.hiddenLabel ?? builtInLabelsFor(locale).amountHiddenLabel
        : number.semanticsLabel ?? _phrase(locale, ends).read;
    return [read, ?note].join(', ');
  }

  NumberTextPhrase _phrase(Locale locale, List<NumberTextParts> ends) {
    final isCompact = number.isCompact && !number.isHidden;
    return numberTextOf(
      from: ends.firstOrNull,
      to: ends.elementAtOrNull(1),
      fullFrom: isCompact ? _valueParts(number.value, locale) : null,
      fullTo: isCompact ? _valueParts(number.rangeEnd, locale) : null,
      words: numberTextWordsOf(
        locale,
        minus: number.minusLabel,
        plus: number.plusLabel,
        up: number.upLabel,
        down: number.downLabel,
        about: number.aboutLabel,
        percent: number.percentLabel,
        range: number.rangeLabel,
        noData: number.noDataLabel,
      ),
      isApproximate: number.isApproximate && !number.isHidden,
      readsTrend: true,
      prefix: number.prefix,
      suffix: number.suffix,
      showSuffixSpace: number.showSuffixSpace,
      unitLabel: number.unitLabel,
    );
  }

  NumberTextParts? _startParts(Locale locale) {
    if (number.number == null) {
      return _valueParts(number.value, locale, isCompact: number.isCompact);
    }
    NumberTextParts? written(StratumNumberSign? sign) => writtenNumberTextParts(
      number: number.number,
      locale: locale,
      decimal: number.decimal,
      sign: sign,
    );
    final parts = written(number.sign);
    return parts != null && parts.isZero ? written(null) : parts;
  }

  NumberTextParts? _valueParts(
    num? value,
    Locale locale, {
    bool isCompact = false,
  }) => numberTextPartsOf(
    value,
    locale: locale,
    decimals: number.decimals,
    signDisplay: StratumNumberSignDisplay.always,
    isCompact: isCompact,
  );

  /// Neutral for a zero, which has no sign to go with a color, and for a
  /// hidden number, whose color would tell its direction.
  StratumTrendColor _shownColor(List<NumberTextParts> ends) =>
      number.isHidden || ends.every((end) => end.isZero)
      ? StratumTrendColor.neutral
      : trendColor;

  /// [fontSize], or `s14` for a size the trend does not draw.
  FontSize get _step => switch (fontSize) {
    FontSize.s10 || FontSize.s12 => fontSize,
    _ => FontSize.s14,
  };

  StratumTextStyle get _noteStyle => switch (_step) {
    FontSize.s10 => StratumTextStyle.body.s10.medium,
    FontSize.s12 => StratumTextStyle.body.s12,
    _ => StratumTextStyle.body.s14,
  }.colorSecondary;

  StratumBadgeVariant? get _badgeVariant => switch (style) {
    StratumTrendTextStyle.ghost => null,
    StratumTrendTextStyle.subtle => StratumBadgeVariant.subtle,
    StratumTrendTextStyle.filled => StratumBadgeVariant.filled,
  };

  static IconData? _arrowOf(int direction) => switch (direction) {
    > 0 => PhosphorIconsBold.arrowUp,
    < 0 => PhosphorIconsBold.arrowDown,
    _ => null,
  };
}

/// A badge whose label is a number, in the mono number type.
class _NumberBadge extends StratumBadge {
  const new({
    required super.label,
    super.icon,
    super.variant,
    super.color,
    super.size,
  }) : super(maxLines: 1);

  @override
  StratumTextStyle labelStyleOf(WidgetSize size) =>
      StratumTextStyle.number.s12.mono;
}
