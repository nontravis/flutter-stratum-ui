import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign_display.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_text_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../kit/preset.dart';

/// The constructor of `StratumNumberText` the Playground calls.
enum NumberTextForm { value, written, range }

/// One field per `StratumNumberText` constructor param, then the params only
/// its other constructors take, the `argsType` of its stories.
class NumberTextKnobs {
  const NumberTextKnobs({
    required this.value,
    this.decimals = 2,
    this.signDisplay = StratumNumberSignDisplay.negativeOnly,
    this.isCompact = false,
    this.fontSize = FontSize.s16,
    this.textColor = StratumNumberTextColor.primary,
    required this.prefix,
    required this.suffix,
    this.showSuffixSpace = false,
    this.showTrend = false,
    this.isApproximate = false,
    this.isMono = false,
    this.isHidden = false,
    this.isRolling = false,
    this.isSelectable = false,
    required this.unitLabel,
    required this.semanticsLabel,
    required this.hiddenLabel,
    required this.noDataLabel,
    required this.loadingLabel,
    required this.minusLabel,
    required this.plusLabel,
    required this.upLabel,
    required this.downLabel,
    required this.aboutLabel,
    required this.percentLabel,
    this.loading = false,
    this.themeMode,
    required this.customStyle,
    this.form = NumberTextForm.value,
    required this.rangeEnd,
    required this.number,
    required this.decimal,
    required this.sign,
    required this.rangeLabel,
  });

  final Preset<num> value;
  final int decimals;
  final StratumNumberSignDisplay signDisplay;
  final bool isCompact;
  final FontSize fontSize;
  final StratumNumberTextColor textColor;
  final Preset<String> prefix;
  final Preset<String> suffix;
  final bool showSuffixSpace;
  final bool showTrend;
  final bool isApproximate;
  final bool isMono;
  final bool isHidden;
  final bool isRolling;
  final bool isSelectable;
  final Preset<String> unitLabel;
  final Preset<String> semanticsLabel;
  final Preset<String> hiddenLabel;
  final Preset<String> noDataLabel;
  final Preset<String> loadingLabel;
  final Preset<String> minusLabel;
  final Preset<String> plusLabel;
  final Preset<String> upLabel;
  final Preset<String> downLabel;
  final Preset<String> aboutLabel;
  final Preset<String> percentLabel;
  final bool loading;
  final ThemeMode? themeMode;
  final Preset<WidgetStyle> customStyle;

  /// Which constructor the story calls.
  final NumberTextForm form;

  /// The end of a range, which starts at [value].
  final Preset<num> rangeEnd;

  /// The digits of a written number.
  final Preset<String> number;

  /// The decimals of a written number.
  final Preset<String> decimal;

  /// The sign of a written number.
  final Preset<StratumNumberSign> sign;

  /// The word between the ends of a range.
  final Preset<String> rangeLabel;
}
