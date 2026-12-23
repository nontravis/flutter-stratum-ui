import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_dropdown_metrics.freezed.dart';

/// The dropdown field's own values for one size, as its Figma set draws them,
/// in logical px.
///
/// [StratumDropdownMetrics.of] gives the step of a widget size. The radius,
/// border, and colors are not here: they follow the theme's tokens.
@valueModel
abstract class StratumDropdownMetrics with _$StratumDropdownMetrics {
  const factory({
    /// The least height of the box; large text grows it.
    required double height,

    /// The picked label's and the placeholder's text style, before its color.
    required StratumTextStyle textStyle,

    /// The space between the box edge and its content, at the start.
    required double horizontalPadding,

    /// The space between the end of the value and the part after it.
    required double itemGap,

    /// The space between the caret and the box's end edge.
    required double endPadding,

    /// The space between the clear button and the caret.
    required double clearInset,

    /// The side of an icon dropdown's glyph, and the content-height floor of a
    /// text input's dropdown item; a lead takes its side from its icon step.
    required double iconSize,

    /// The space between the leading icon and the text.
    required double iconEndPadding,

    /// The space at the box's start, before the lead;
    /// with no lead, the value starts after it plus the lead's end gap.
    required double leadingSpacer,

    /// The required mark's text style, before its color.
    required StratumTextStyle requiredMarkStyle,

    /// The space between the required mark and the caret.
    required double requiredMarkEndPadding,

    /// The side of the spinner shown while the field loads.
    required double spinnerSize,

    /// The space between the spinner and the caret.
    required double spinnerEndPadding,

    /// The side of the clear button's drawn square.
    required double clearSide,

    /// The side of the clear button's glyph.
    required double clearGlyphSize,

    /// The space between the shortcut hint and the caret.
    required double shortcutEndPadding,
  }) = _StratumDropdownMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn one.
  static StratumDropdownMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => _large,
  };

  static final _small = StratumDropdownMetrics(
    height: 32,
    textStyle: StratumTextStyle.body.s12.regular,
    horizontalPadding: 8,
    itemGap: 8,
    endPadding: 6,
    clearInset: 4,
    iconSize: 16,
    iconEndPadding: 4,
    leadingSpacer: 8,
    requiredMarkStyle: StratumTextStyle.body.s12.regular,
    requiredMarkEndPadding: 4,
    spinnerSize: 16,
    spinnerEndPadding: 2,
    clearSide: 24,
    clearGlyphSize: 16,
    shortcutEndPadding: 4,
  );

  static final _medium = StratumDropdownMetrics(
    height: 40,
    textStyle: StratumTextStyle.body.s14.regular,
    horizontalPadding: 12,
    itemGap: 10,
    endPadding: 6,
    clearInset: 4,
    iconSize: 20,
    iconEndPadding: 6,
    leadingSpacer: 6,
    requiredMarkStyle: StratumTextStyle.body.s14.regular,
    requiredMarkEndPadding: 6,
    spinnerSize: 20,
    spinnerEndPadding: 6,
    clearSide: 32,
    clearGlyphSize: 20,
    shortcutEndPadding: 6,
  );

  static final _large = StratumDropdownMetrics(
    height: 48,
    textStyle: StratumTextStyle.body.s16.regular,
    horizontalPadding: 16,
    itemGap: 12,
    endPadding: 12,
    clearInset: 4,
    iconSize: 24,
    iconEndPadding: 8,
    leadingSpacer: 10,
    requiredMarkStyle: StratumTextStyle.body.s14.regular,
    requiredMarkEndPadding: 6,
    spinnerSize: 20,
    spinnerEndPadding: 8,
    clearSide: 36,
    clearGlyphSize: 24,
    shortcutEndPadding: 8,
  );
}
