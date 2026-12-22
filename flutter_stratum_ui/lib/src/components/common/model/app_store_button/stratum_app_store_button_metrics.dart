import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_app_store_button_metrics.freezed.dart';

/// The lengths of one store badge step, in logical px.
///
/// [StratumAppStoreButtonMetrics.of] gives the Figma step of a widget size; a
/// `copyWith` of it passed as one badge's `metrics` retunes that badge alone.
/// The width is not here: it follows the artwork's aspect at the height.
@valueModel
abstract class StratumAppStoreButtonMetrics
    with _$StratumAppStoreButtonMetrics {
  const factory({
    /// The height of the badge; its width follows the artwork's aspect.
    required double height,
  }) = _StratumAppStoreButtonMetrics;

  const new _();

  /// The step of [size]: medium, large, or huge; every other size takes the
  /// nearest, the smaller on a tie.
  static StratumAppStoreButtonMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _medium,
    WidgetSize.tiny => _medium,
    WidgetSize.small => _medium,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _huge,
    WidgetSize.extraHuge => _huge,
  };

  static const _medium = StratumAppStoreButtonMetrics(height: 40);

  static const _large = StratumAppStoreButtonMetrics(height: 48);

  static const _huge = StratumAppStoreButtonMetrics(height: 56);
}
