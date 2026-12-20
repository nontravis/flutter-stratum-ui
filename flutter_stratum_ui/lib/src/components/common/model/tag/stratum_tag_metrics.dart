import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_tag_metrics.freezed.dart';

/// The lengths of one tag step, in logical px.
///
/// [StratumTagMetrics.of] gives the Figma step of a widget size; a `copyWith`
/// of it passed as one tag's `metrics` retunes that tag alone. What Figma
/// binds to a theme token is not here: the padding follows the theme's space
/// tokens, and the label size its type scale.
@valueModel
abstract class StratumTagMetrics with _$StratumTagMetrics {
  const factory({
    /// The height of the box at the text scale of 1.
    required double height,

    /// The space between the lead and the label frame, before the label
    /// frame's own start inset.
    required double leadGap,

    /// The space between the label frame and the close button; negative pulls
    /// them together.
    required double closeGap,

    /// The label frame's inset at its start edge.
    required double labelPaddingStart,

    /// The label frame's inset at its end edge.
    required double labelPaddingEnd,

    /// The icon step the lead draws at; its side is the lead's side.
    required WidgetSize leadStep,

    /// The side of the close button's box, which wins over the box the
    /// forwarded close button metrics hold.
    required double closeBox,

    /// The close glyph's inset from the box's start edge.
    required double closePaddingStart,

    /// The close glyph's inset from the box's end edge.
    required double closePaddingEnd,
  }) = _StratumTagMetrics;

  const new _();

  /// The step of [size]; the undrawn sizes take the nearest drawn step.
  static StratumTagMetrics of(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny => _small,
    WidgetSize.tiny => _small,
    WidgetSize.small => _small,
    WidgetSize.medium => _medium,
    WidgetSize.large => _large,
    WidgetSize.huge => _large,
    WidgetSize.extraHuge => _large,
  };

  static const _small = StratumTagMetrics(
    height: 16,
    leadGap: 0,
    closeGap: 0,
    labelPaddingStart: 4,
    labelPaddingEnd: 0,
    leadStep: WidgetSize.tiny,
    closeBox: 16,
    closePaddingStart: 0,
    closePaddingEnd: 0,
  );

  static const _medium = StratumTagMetrics(
    height: 24,
    leadGap: 4,
    closeGap: 0,
    labelPaddingStart: 4,
    labelPaddingEnd: 4,
    leadStep: WidgetSize.tiny,
    closeBox: 20,
    closePaddingStart: 0,
    closePaddingEnd: 4,
  );

  static const _large = StratumTagMetrics(
    height: 32,
    leadGap: 0,
    closeGap: -4,
    labelPaddingStart: 8,
    labelPaddingEnd: 4,
    leadStep: WidgetSize.medium,
    closeBox: 24,
    closePaddingStart: 4,
    closePaddingEnd: 4,
  );
}
