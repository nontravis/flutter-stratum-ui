import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_progress_bar_metrics.freezed.dart';

/// The lengths of one progress bar step, in logical px.
///
/// [StratumProgressBarMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one bar's `metrics` retunes that bar alone. The
/// track's corner radius is not here: it follows the theme's radius tokens.
@valueModel
abstract class StratumProgressBarMetrics with _$StratumProgressBarMetrics {
  const factory({
    /// The height of the track, and of each segment of a segmented bar.
    required double thickness,
  }) = _StratumProgressBarMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn step.
  static StratumProgressBarMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _large,
    WidgetSize.extraHuge => _large,
  };

  static const _small = StratumProgressBarMetrics(thickness: 2);

  static const _medium = StratumProgressBarMetrics(thickness: 8);

  static const _large = StratumProgressBarMetrics(thickness: 24);
}
