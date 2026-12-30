import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_inline_audio_player_metrics.freezed.dart';

/// The lengths and text style of one inline audio player step, lengths in
/// logical px; padding, the other gaps, and the radius come from the theme.
///
/// [StratumInlineAudioPlayerMetrics.of] gives the step of a widget size.
@valueModel
abstract class StratumInlineAudioPlayerMetrics
    with _$StratumInlineAudioPlayerMetrics {
  const factory({
    /// The height of the player's box.
    required double height,

    /// The least height of the row that holds the scrubber and the time.
    required double timelineHeight,

    /// The space between the scrubber and the time.
    required double timelineGap,

    /// The size of the play and volume icon buttons.
    required WidgetSize buttonSize,

    /// The size of the bare track of the scrubber.
    required WidgetSize trackSize,

    /// The style of the time, before its color.
    required StratumTextStyle timeStyle,

    /// The width of the player under a parent that sets none.
    required double width,

    /// The design step the other values belong to: small, medium, or large.
    required WidgetSize step,
  }) = _StratumInlineAudioPlayerMetrics;

  /// The steps an inline audio player draws, ascending, for `resolveBoxSize`.
  static const List<WidgetSize> steps = [
    WidgetSize.small,
    WidgetSize.medium,
    WidgetSize.large,
  ];

  /// The height of the player's box at [size]'s step.
  static double heightOf(WidgetSize size) => switch (_stepOf(size)) {
    WidgetSize.small => 40,
    WidgetSize.medium => 56,
    _ => 64,
  };

  /// The metrics of [size]'s step; a size the design lacks takes the nearest.
  static StratumInlineAudioPlayerMetrics of(WidgetSize size) {
    final step = _stepOf(size);
    final isSmall = step == WidgetSize.small;
    return StratumInlineAudioPlayerMetrics(
      height: heightOf(step),
      timelineHeight: isSmall ? 16 : 24,
      timelineGap: 12,
      buttonSize: step,
      trackSize: WidgetSize.small,
      timeStyle: isSmall
          ? StratumTextStyle.table.s12.regular
          : StratumTextStyle.table.s14.regular,
      width: 280,
      step: step,
    );
  }

  static WidgetSize _stepOf(WidgetSize size) => switch (size) {
    WidgetSize.extraTiny || WidgetSize.tiny || WidgetSize.small => .small,
    WidgetSize.medium => .medium,
    WidgetSize.large || WidgetSize.huge || WidgetSize.extraHuge => .large,
  };
}
