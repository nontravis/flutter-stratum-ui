import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_text_input_metrics.freezed.dart';

/// The text input's own values for one size, as its Figma set draws them, in
/// logical px.
///
/// [StratumTextInputMetrics.of] gives the step of a widget size. The radius,
/// border, and colors are not here: they follow the theme's tokens.
@valueModel
abstract class StratumTextInputMetrics with _$StratumTextInputMetrics {
  const factory({
    /// The least height of the input box; large text grows it.
    required double height,

    /// The value's and the placeholder's text style, before its color.
    required StratumTextStyle textStyle,

    /// The space between the box edge and the text, at the start and end.
    required double horizontalPadding,

    /// The space between the end of the value and the part after it.
    required double itemGap,

    /// The space between the clear button and the box's end edge.
    required double clearInset,

    /// The side of the clear button's drawn square.
    required double clearSide,

    /// The side of the clear button's glyph.
    required double clearGlyphSize,

    /// The side of the spinner shown while the field loads.
    required double spinnerSize,

    /// The space between the spinner and the box's end edge.
    required double spinnerEndPadding,

    /// The side of an item's icon.
    required double iconSize,

    /// The required mark's text style, before its color.
    required StratumTextStyle requiredMarkStyle,

    /// The space between the required mark and the box's end edge.
    required double requiredMarkEndPadding,

    /// The space around a left icon item's icon.
    required EdgeInsetsDirectional leftIconPadding,

    /// The space around a right icon item's icon.
    required EdgeInsetsDirectional rightIconPadding,

    /// A prefix item's text style, before its color.
    required StratumTextStyle prefixTextStyle,

    /// A suffix item's text style, before its color.
    required StratumTextStyle suffixTextStyle,

    /// The space on each side of a prefix or suffix text inside its surface,
    /// and between a prefix's surface and the value.
    required double affixPadding,

    /// The width of the line between a prefix or suffix and the value.
    required double dividerWidth,

    /// The space between a button item and the box edges.
    required double buttonPadding,

    /// The size step a button item takes.
    required WidgetSize buttonSize,

    /// The height of a button item's drawn box at unscaled text.
    required double buttonHeight,

    /// The space between the shortcut hint and what follows it, the box's end
    /// edge or the right item.
    required double shortcutEndPadding,

    /// The space inside a button item's box; null takes its step's own.
    EdgeInsetsGeometry? buttonContentPadding,
  }) = _StratumTextInputMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn one.
  static StratumTextInputMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => _large,
  };

  static final _small = StratumTextInputMetrics(
    height: 32,
    itemGap: 8,
    clearInset: 4,
    textStyle: StratumTextStyle.body.s12.regular,
    horizontalPadding: 8,
    clearSide: 24,
    clearGlyphSize: 16,
    spinnerSize: 16,
    spinnerEndPadding: 2,
    iconSize: 16,
    requiredMarkStyle: StratumTextStyle.body.s12.regular,
    requiredMarkEndPadding: 8,
    leftIconPadding: const EdgeInsetsDirectional.all(8),
    rightIconPadding: const EdgeInsetsDirectional.fromSTEB(6, 8, 8, 8),
    prefixTextStyle: StratumTextStyle.body.s12.regular,
    suffixTextStyle: StratumTextStyle.body.s12.regular,
    affixPadding: 8,
    dividerWidth: 1,
    buttonPadding: 2,
    buttonSize: WidgetSize.small,
    buttonHeight: 28,
    shortcutEndPadding: 8,
    buttonContentPadding: const EdgeInsets.symmetric(
      vertical: 6,
      horizontal: 8,
    ),
  );

  static final _medium = StratumTextInputMetrics(
    height: 40,
    itemGap: 10,
    clearInset: 4,
    textStyle: StratumTextStyle.body.s14.regular,
    horizontalPadding: 12,
    clearSide: 32,
    clearGlyphSize: 20,
    spinnerSize: 20,
    spinnerEndPadding: 4,
    iconSize: 20,
    requiredMarkStyle: StratumTextStyle.body.s14.regular,
    requiredMarkEndPadding: 12,
    leftIconPadding: const EdgeInsetsDirectional.fromSTEB(10, 10, 6, 10),
    rightIconPadding: const EdgeInsetsDirectional.fromSTEB(6, 10, 10, 10),
    prefixTextStyle: StratumTextStyle.body.s14.regular,
    suffixTextStyle: StratumTextStyle.body.s14.regular,
    affixPadding: 12,
    dividerWidth: 1,
    buttonPadding: 4,
    buttonSize: WidgetSize.small,
    buttonHeight: 32,
    shortcutEndPadding: 8,
  );

  static final _large = StratumTextInputMetrics(
    height: 48,
    itemGap: 12,
    clearInset: 4,
    textStyle: StratumTextStyle.body.s16.regular,
    horizontalPadding: 16,
    clearSide: 36,
    clearGlyphSize: 24,
    spinnerSize: 20,
    spinnerEndPadding: 8,
    iconSize: 24,
    requiredMarkStyle: StratumTextStyle.body.s14.regular,
    requiredMarkEndPadding: 12,
    leftIconPadding: const EdgeInsetsDirectional.fromSTEB(12, 12, 8, 12),
    rightIconPadding: const EdgeInsetsDirectional.fromSTEB(8, 12, 12, 12),
    prefixTextStyle: StratumTextStyle.body.s14.regular,
    suffixTextStyle: StratumTextStyle.body.s16.regular,
    affixPadding: 16,
    dividerWidth: 1,
    buttonPadding: 4,
    buttonSize: WidgetSize.medium,
    buttonHeight: 40,
    shortcutEndPadding: 12,
  );
}
