import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_inline_callout_metrics.freezed.dart';

/// The lengths of one inline callout step that Figma leaves unbound to a
/// token, in logical px.
///
/// [StratumInlineCalloutMetrics.of] gives the Figma step of a size. The
/// spaces and radii Figma binds to a token follow the theme and are not here.
@valueModel
abstract class StratumInlineCalloutMetrics with _$StratumInlineCalloutMetrics {
  const factory({
    /// The least width of the inline callout.
    required double minWidth,
  }) = _StratumInlineCalloutMetrics;

  const new _();

  /// The step of [size]: [WidgetSize.medium] and below take the medium step,
  /// every other size the large one.
  static StratumInlineCalloutMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny ||
    WidgetSize.tiny ||
    WidgetSize.small ||
    WidgetSize.medium => const StratumInlineCalloutMetrics(minWidth: 220),
    WidgetSize.large ||
    WidgetSize.huge ||
    WidgetSize.extraHuge => const StratumInlineCalloutMetrics(minWidth: 280),
  };
}
