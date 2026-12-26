import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_callout_metrics.freezed.dart';

/// The lengths of one callout step that Figma leaves unbound to a token, in
/// logical px.
///
/// [StratumCalloutMetrics.of] gives the Figma step of a size. The spaces and
/// radii Figma binds to a token follow the theme and are not here.
@valueModel
abstract class StratumCalloutMetrics with _$StratumCalloutMetrics {
  const factory({
    /// The least width of the callout.
    required double minWidth,
  }) = _StratumCalloutMetrics;

  const new _();

  /// The step of [size]: [WidgetSize.medium] and below take the medium step,
  /// every other size the large one.
  static StratumCalloutMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small ||
    WidgetSize.medium => const StratumCalloutMetrics(minWidth: 180),
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => const StratumCalloutMetrics(minWidth: 280),
  };
}
