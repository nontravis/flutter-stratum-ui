import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_stepper_metrics.freezed.dart';

/// The stepper's own values for one size, as its Figma set draws them, in
/// logical px.
///
/// [StratumStepperMetrics.of] gives the step of a widget size. The buttons
/// keep [buttonWidth] at their size whatever the height of the box.
@valueModel
abstract class StratumStepperMetrics with _$StratumStepperMetrics {
  const factory({
    /// The least width of the whole stepper; a long number widens it.
    required double width,

    /// The height of the box and of each button.
    required double height,

    /// The width of each of the two buttons.
    required double buttonWidth,

    /// The side of the plus, minus, and trash glyphs.
    @Default(16.0) double glyphSize,

    /// The thickness of the line between a button and the number in the
    /// outline style.
    @Default(1.0) double dividerThickness,

    /// The space between a button and the number in the shaded style.
    @Default(4.0) double shadedGap,

    /// The space between the number and the edge of its cell, at the start
    /// and end.
    @Default(8.0) double numberPadding,
  }) = _StratumStepperMetrics;

  const new _();

  /// The least width of the number cell in a box [boxWidth] wide: what the
  /// two buttons and their gaps leave, never below 0.
  double numberMinWidth(double boxWidth, {required bool outline}) {
    final left =
        boxWidth -
        2 * buttonWidth -
        2 * (outline ? dividerThickness : shadedGap);
    return left < 0 ? 0 : left;
  }

  /// The step of [size]; the undrawn sizes take the nearest drawn one.
  static StratumStepperMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => _large,
  };

  static const _small = StratumStepperMetrics(
    width: 88,
    height: 32,
    buttonWidth: 24,
  );

  static const _medium = StratumStepperMetrics(
    width: 120,
    height: 40,
    buttonWidth: 32,
  );

  static const _large = StratumStepperMetrics(
    width: 150,
    height: 48,
    buttonWidth: 40,
  );
}
