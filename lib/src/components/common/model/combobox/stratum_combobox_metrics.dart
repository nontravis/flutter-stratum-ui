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
    /// The width of the whole field when the app sets none.
    @Default(280.0) double width,

    /// The height of the input box.
    required double height,

    /// The width of the arrow button at the end of the box.
    required double buttonWidth,

    /// The side of the leading icon.
    required double iconSize,

    /// The side of the spinner shown while options load.
    required double spinnerSize,

    /// The side of the clear button's drawn square.
    required double clearSide,

    /// The side of the clear button's glyph.
    required double clearGlyphSize,

    /// The least height of one popup row.
    required double optionHeight,

    /// The side of the check mark a picked row shows.
    required double checkSize,

    /// The thickness of the line before the arrow button.
    @Default(1.0) double dividerThickness,

    /// The space between the box edge and the text, at the start and end.
    @Default(12.0) double horizontalPadding,

    /// The space between the parts of the box, and between a row's check mark
    /// and its text.
    @Default(4.0) double gap,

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
    spinnerSize: 16,
    clearSide: 24,
    clearGlyphSize: 16,
    optionHeight: 32,
    checkSize: 16,
  );

  static const _medium = StratumComboboxMetrics(
    height: 40,
    buttonWidth: 36,
    iconSize: 20,
    spinnerSize: 20,
    clearSide: 32,
    clearGlyphSize: 20,
    optionHeight: 36,
    checkSize: 16,
  );

  static const _large = StratumComboboxMetrics(
    height: 48,
    buttonWidth: 44,
    iconSize: 24,
    spinnerSize: 20,
    clearSide: 36,
    clearGlyphSize: 24,
    optionHeight: 40,
    checkSize: 20,
  );
}
