import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_media_metrics.freezed.dart';

/// The lengths of the Image and Video frame, in logical px.
///
/// The frame draws one step, so [StratumMediaMetrics.of] gives it for every
/// widget size; a `copyWith` of it passed as one picture's `metrics` retunes
/// that picture alone, and a custom style's own length still wins field by
/// field.
@valueModel
abstract class StratumMediaMetrics with _$StratumMediaMetrics {
  const factory({
    /// The side of the placeholder icon.
    required double iconSize,

    /// The space between the placeholder icon and its label.
    required double gap,

    /// The space from the top-end corner to the close button.
    required double closeInset,
  }) = _StratumMediaMetrics;

  const new _();

  /// The step of [size]; the frame draws one step, so every size takes it.
  static StratumMediaMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _medium,
    WidgetSize.tiny => _medium,
    WidgetSize.small => _medium,
    WidgetSize.medium => _medium,
    WidgetSize.large => _medium,
    WidgetSize.huge => _medium,
    WidgetSize.extraHuge => _medium,
  };

  static const _medium = StratumMediaMetrics(
    iconSize: 32,
    gap: 4,
    closeInset: 8,
  );
}
