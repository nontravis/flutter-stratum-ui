import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_checkbox_metrics.freezed.dart';

/// The lengths of one checkbox step, in logical px.
///
/// [StratumCheckboxMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one checkbox's `metrics` retunes that checkbox
/// alone. The corner radius and the border widths are not here: they follow
/// the theme's radius and border tokens.
@valueModel
abstract class StratumCheckboxMetrics with _$StratumCheckboxMetrics {
  const factory({
    /// The side of the square box.
    required double side,

    /// The width of the checkmark.
    required double markWidth,

    /// The height of the checkmark.
    required double markHeight,

    /// The length of the dash a mixed box draws.
    required double mixedLength,
  }) = _StratumCheckboxMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn step.
  static StratumCheckboxMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _large,
    WidgetSize.extraHuge => _large,
  };

  static const _small = StratumCheckboxMetrics(
    side: 12,
    markWidth: 8,
    markHeight: 6,
    mixedLength: 6,
  );

  static const _medium = StratumCheckboxMetrics(
    side: 16,
    markWidth: 10,
    markHeight: 7,
    mixedLength: 8,
  );

  static const _large = StratumCheckboxMetrics(
    side: 20,
    markWidth: 12,
    markHeight: 9,
    mixedLength: 10,
  );
}
