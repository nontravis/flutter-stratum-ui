import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_tag_input_metrics.freezed.dart';

/// The tag input's own values for one size, as its Figma set draws them, in
/// logical px.
///
/// [StratumTagInputMetrics.of] gives the step of a widget size. The spaces
/// that follow the theme's tokens are not here.
@valueModel
abstract class StratumTagInputMetrics with _$StratumTagInputMetrics {
  const factory({
    /// The space above and below the loading arc.
    required double spinnerInset,

    /// The least width of the typed text's cell once the field holds a tag or
    /// typed text.
    required double inputWidth,

    /// The least width of the typed text's cell while the field holds no tag
    /// and no typed text.
    required double emptyInputWidth,
  }) = _StratumTagInputMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn one.
  static StratumTagInputMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => _large,
  };

  static const _small = StratumTagInputMetrics(
    spinnerInset: 4,
    inputWidth: 56,
    emptyInputWidth: 56,
  );

  static const _medium = StratumTagInputMetrics(
    spinnerInset: 8,
    inputWidth: 64,
    emptyInputWidth: 64,
  );

  static const _large = StratumTagInputMetrics(
    spinnerInset: 12,
    inputWidth: 64,
    emptyInputWidth: 72,
  );
}
