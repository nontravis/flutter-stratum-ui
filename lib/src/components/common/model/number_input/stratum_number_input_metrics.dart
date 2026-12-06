import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_number_input_metrics.freezed.dart';

/// The number input's own values for one size, as its Figma set draws them,
/// in logical px.
///
/// [StratumNumberInputMetrics.of] gives the step of a widget size. The step
/// chips keep [chipWidth] by [chipHeight] at every size, under the 24 px
/// target bar; the typed field is the equivalent control.
@valueModel
abstract class StratumNumberInputMetrics with _$StratumNumberInputMetrics {
  const factory({
    /// The width of the whole field when the app sets none.
    @Default(280.0) double width,

    /// The height of the input box.
    required double height,

    /// The width of each step chip, and so of the button column.
    required double chipWidth,

    /// The height of each step chip.
    required double chipHeight,

    /// The side of the caret glyph a chip shows.
    @Default(12.0) double glyphSize,

    /// The thickness of the line between the chips and the line before them.
    @Default(1.0) double dividerThickness,

    /// The side of the spinner shown while the field loads.
    required double spinnerSize,

    /// The space between the box edge and the text, at the start and end.
    @Default(12.0) double horizontalPadding,
  }) = _StratumNumberInputMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn one.
  static StratumNumberInputMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => _large,
  };

  static const _small = StratumNumberInputMetrics(
    height: 32,
    chipWidth: 20,
    chipHeight: 15.5,
    spinnerSize: 16,
  );

  static const _medium = StratumNumberInputMetrics(
    height: 40,
    chipWidth: 28,
    chipHeight: 19.5,
    spinnerSize: 20,
  );

  static const _large = StratumNumberInputMetrics(
    height: 48,
    chipWidth: 32,
    chipHeight: 23.5,
    spinnerSize: 20,
  );
}
