import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:meta/meta.dart';

/// The sizes of the small parts around a number of one size.
@internal
class NumberTextSteps {
  const new({
    required this.decimal,
    required this.part,
    required this.arrowSide,
    required this.arrowGap,
    required this.suffixGap,
  });

  final FontSize decimal;

  /// The size of the sign, prefix, suffix, compact unit, and about mark.
  final FontSize part;

  /// At text scale 1.
  final double arrowSide;

  final double arrowGap;

  final double suffixGap;
}

@internal
NumberTextSteps numberTextStepsOf(FontSize size, StratumTheme theme) {
  final space = theme.space;
  return switch (size) {
    FontSize.s56 => NumberTextSteps(
      decimal: FontSize.s36,
      part: FontSize.s24,
      arrowSide: 40,
      arrowGap: space.xs4,
      suffixGap: space.xs2,
    ),
    FontSize.s48 => NumberTextSteps(
      decimal: FontSize.s36,
      part: FontSize.s24,
      arrowSide: 32,
      arrowGap: space.xs4,
      suffixGap: space.xs2,
    ),
    FontSize.s36 => NumberTextSteps(
      decimal: FontSize.s18,
      part: FontSize.s18,
      arrowSide: 24,
      arrowGap: space.xs4,
      suffixGap: space.xs3,
    ),
    FontSize.s24 => NumberTextSteps(
      decimal: FontSize.s16,
      part: FontSize.s16,
      arrowSide: 18,
      arrowGap: space.xs5,
      suffixGap: space.xs3,
    ),
    FontSize.s20 || FontSize.s18 => NumberTextSteps(
      decimal: FontSize.s14,
      part: FontSize.s14,
      arrowSide: 14,
      arrowGap: space.xs5,
      suffixGap: space.xs4,
    ),
    FontSize.s16 || FontSize.s14 || FontSize.s12 => NumberTextSteps(
      decimal: FontSize.s12,
      part: FontSize.s12,
      arrowSide: 12,
      arrowGap: space.xs5,
      suffixGap: space.xs4,
    ),
    FontSize.s10 => NumberTextSteps(
      decimal: FontSize.s10,
      part: FontSize.s10,
      arrowSide: 10,
      arrowGap: space.xs5,
      suffixGap: space.xs4,
    ),
  };
}
