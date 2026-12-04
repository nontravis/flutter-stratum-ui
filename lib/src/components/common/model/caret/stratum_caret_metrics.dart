import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_caret_metrics.freezed.dart';

/// The caret's own values for one widget size, as its Figma set draws them.
///
/// [StratumCaretMetrics.of] gives the step of a widget size; a `copyWith` of
/// it passed as one caret's `metrics` retunes that caret alone.
@valueModel
abstract class StratumCaretMetrics with _$StratumCaretMetrics {
  const factory({
    /// The side in logical px of the caret's square box.
    required double side,
  }) = _StratumCaretMetrics;

  const new _();

  /// The step of [size].
  static StratumCaretMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _extraTiny,
    WidgetSize.tiny => _tiny,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _huge,
    WidgetSize.extraHuge => _extraHuge,
  };

  static const _extraTiny = StratumCaretMetrics(side: 8);
  static const _tiny = StratumCaretMetrics(side: 10);
  static const _small = StratumCaretMetrics(side: 14);
  static const _medium = StratumCaretMetrics(side: 16);
  static const _large = StratumCaretMetrics(side: 20);
  static const _huge = StratumCaretMetrics(side: 24);
  static const _extraHuge = StratumCaretMetrics(side: 32);
}
