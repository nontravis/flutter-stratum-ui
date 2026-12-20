import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_combobox_metrics.freezed.dart';

/// The combobox's own values for one size, as its Figma set draws them, in
/// logical px.
///
/// [StratumComboboxMetrics.of] gives the step of a widget size. The clear
/// button draws a [clearSide] square and grows only its hit box to the
/// platform minimum.
@valueModel
abstract class StratumComboboxMetrics with _$StratumComboboxMetrics {
  const factory({
    /// The height of the input box.
    required double height,

    /// The width of the arrow button at the end of the box.
    required double buttonWidth,

    /// The side of the arrow and the sheet's search glyph.
    required double iconSize,

    /// The side of the spinner shown while options load.
    required double spinnerSize,

    /// The side of the clear button's drawn square.
    required double clearSide,

    /// The side of the clear button's glyph.
    required double clearGlyphSize,

    /// The thickness of the line before the arrow button.
    @Default(1.0) double dividerThickness,

    /// The space between the box edge and the text, at the start.
    @Default(12.0) double horizontalPadding,

    /// The space after the text, and after the spinner, before the next part.
    required double gap,

    /// The space between the clear button and the line before the arrow
    /// button.
    @Default(4.0) double clearInset,

    /// The space between the leading icon and the text.
    required double iconGap,

    /// The space at the box's start, before the lead;
    /// with no lead, the value starts after it plus the lead's end gap.
    required double leadingSpacer,

    /// The space between the box and its popup.
    @Default(4.0) double popupOffset,

    /// The tallest the popup grows before its rows scroll.
    @Default(240.0) double popupMaxHeight,
  }) = _StratumComboboxMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn one.
  static StratumComboboxMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => _large,
  };

  static const _small = StratumComboboxMetrics(
    height: 32,
    buttonWidth: 28,
    iconSize: 16,
    iconGap: 4,
    leadingSpacer: 6,
    spinnerSize: 16,
    clearSide: 24,
    clearGlyphSize: 16,
    gap: 8,
  );

  static const _medium = StratumComboboxMetrics(
    height: 40,
    buttonWidth: 36,
    iconSize: 20,
    iconGap: 6,
    leadingSpacer: 8,
    spinnerSize: 20,
    clearSide: 32,
    clearGlyphSize: 20,
    gap: 10,
  );

  static const _large = StratumComboboxMetrics(
    height: 48,
    buttonWidth: 44,
    iconSize: 24,
    iconGap: 8,
    leadingSpacer: 10,
    spinnerSize: 20,
    clearSide: 36,
    clearGlyphSize: 24,
    gap: 12,
  );
}
