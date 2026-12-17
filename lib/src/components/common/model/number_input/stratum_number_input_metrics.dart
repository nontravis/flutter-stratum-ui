import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_number_input_metrics.freezed.dart';

/// The number input's own values for one size, as its Figma set draws them,
/// in logical px.
///
/// [StratumNumberInputMetrics.of] gives the step of a widget size. An outline
/// field's step chips fill the button column, [chipWidth] by [chipHeight]; a
/// shaded field's chips sit inset in it, [shadedChipHeight] tall. Both stay
/// under the 24 px target bar; the typed field is the equivalent control.
@valueModel
abstract class StratumNumberInputMetrics with _$StratumNumberInputMetrics {
  const factory({
    /// The width of the whole field when the app sets none.
    @Default(280.0) double width,

    /// The height of the input box.
    required double height,

    /// The width of each step chip, and so of the button column.
    required double chipWidth,

    /// The height of each step chip of an outline field.
    required double chipHeight,

    /// The height of each step chip of a shaded field.
    required double shadedChipHeight,

    /// The space a shaded field leaves around its chips, at the top, bottom,
    /// and box end.
    @Default(2.0) double shadedInset,

    /// The space between the two chips of a shaded field.
    @Default(2.0) double shadedGap,

    /// The side of the caret glyph a chip shows.
    @Default(12.0) double glyphSize,

    /// The thickness of the line between the chips and the line before them.
    @Default(1.0) double dividerThickness,

    /// The side of the spinner shown while the field loads.
    required double spinnerSize,

    /// The space between the box start and the text.
    required double startPadding,

    /// The space between the text and the spinner or the chips.
    required double endPadding,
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
    shadedChipHeight: 13,
    spinnerSize: 16,
    startPadding: 8,
    endPadding: 8,
  );

  static const _medium = StratumNumberInputMetrics(
    height: 40,
    chipWidth: 28,
    chipHeight: 19.5,
    shadedChipHeight: 17,
    spinnerSize: 20,
    startPadding: 12,
    endPadding: 10,
  );

  static const _large = StratumNumberInputMetrics(
    height: 48,
    chipWidth: 32,
    chipHeight: 23.5,
    shadedChipHeight: 21,
    spinnerSize: 20,
    startPadding: 16,
    endPadding: 12,
  );
}
