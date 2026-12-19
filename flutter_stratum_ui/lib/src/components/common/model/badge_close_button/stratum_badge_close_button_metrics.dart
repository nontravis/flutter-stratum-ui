import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_badge_close_button_metrics.freezed.dart';

/// The lengths of a badge or tag close button, in logical px.
///
/// [StratumBadgeCloseButtonMetrics.of] gives the Figma step of a widget size;
/// a `copyWith` of it passed as one chip's `closeButtonMetrics` retunes that
/// chip's close button alone. The tap area is not here: it is 24 px square, or
/// the drawn [box] when that is larger.
@valueModel
abstract class StratumBadgeCloseButtonMetrics
    with _$StratumBadgeCloseButtonMetrics {
  const factory({
    /// The side of the crossed strokes' square.
    required double glyph,

    /// The side the button takes in its row, centered on the glyph; a tag's
    /// own `closeBox` wins over it.
    required double box,
  }) = _StratumBadgeCloseButtonMetrics;

  const new _();

  /// The step of [size]; Figma draws one step for every size.
  static StratumBadgeCloseButtonMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _step,
    WidgetSize.tiny => _step,
    WidgetSize.small => _step,
    WidgetSize.medium => _step,
    WidgetSize.large => _step,
    WidgetSize.huge => _step,
    WidgetSize.extraHuge => _step,
  };

  static const _step = StratumBadgeCloseButtonMetrics(glyph: 7, box: 16);
}
