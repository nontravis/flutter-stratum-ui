import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_inline_alert_metrics.freezed.dart';

/// The lengths of one inline alert step that Figma leaves unbound to a token,
/// in logical px.
///
/// [StratumInlineAlertMetrics.of] gives the Figma step of a size. The spaces
/// and radii Figma binds to a token follow the theme and are not here.
@valueModel
abstract class StratumInlineAlertMetrics with _$StratumInlineAlertMetrics {
  const factory({
    /// The least width of the inline alert.
    required double minWidth,
  }) = _StratumInlineAlertMetrics;

  const new _();

  /// The step of [size]: [WidgetSize.medium] and below take the medium step,
  /// every other size the large one.
  static StratumInlineAlertMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small ||
    WidgetSize.medium => const StratumInlineAlertMetrics(minWidth: 220),
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => const StratumInlineAlertMetrics(minWidth: 280),
  };
}
