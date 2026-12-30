import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'generated/stratum_video_player_metrics.freezed.dart';

/// The lengths and text style of one video player step, lengths in logical
/// px; the lengths bound to a theme token come from the theme.
///
/// [StratumVideoPlayerMetrics.of] gives the step of a widget size.
@valueModel
abstract class StratumVideoPlayerMetrics with _$StratumVideoPlayerMetrics {
  const factory({
    /// The size of the icon buttons.
    required WidgetSize buttonSize,

    /// The width and height of the play badge.
    required double badgeSide,

    /// The corner radius of the play badge.
    required double badgeRadius,

    /// The width and height of the play badge's glyph.
    required double badgeGlyphSide,

    /// The space between the scrubber row and the buttons of the faded style,
    /// or null where the theme sets it: `space.sm` at the large step, and
    /// `space.2xs` at the small one.
    required double? controlsGap,

    /// The space beside the scrubber of the faded style, or null where the
    /// theme sets it: `space.md` at the large step, and `space.xs` at the small
    /// one.
    required double? fadedTimelineInset,

    /// The space beside the scrubber row of the floating style.
    required double floatTimelineInset,

    /// The space between the past time, the scrubber, and the duration of the
    /// floating style.
    required double timelineGap,

    /// The size of the scrubber's track in the faded style.
    required WidgetSize fadedTrackSize,

    /// The size of the scrubber's track in the floating style.
    required WidgetSize floatTrackSize,

    /// The thickness of the scrubber's rail, whatever the track size.
    required double trackThickness,

    /// The space around the controls of the faded style, on its gradient.
    required EdgeInsets fadedBarPadding,

    /// The space around the controls of the floating bar.
    required double floatBarPadding,

    /// The space between the floating bar and each side of the picture.
    required double floatBarMargin,

    /// The blur of the picture behind the floating bar.
    required double floatBarBlur,

    /// The least space between the two button groups of the faded style, whose
    /// row spreads them apart.
    required double fadedRowGap,

    /// The space between the parts of the floating bar's row.
    required double floatRowGap,

    /// The space between the buttons and the time of the left group.
    required double leftControlsGap,

    /// The space between the past time, the separator, and the duration.
    required double timeGap,

    /// The space between the buttons of the right group.
    required double rightControlsGap,

    /// The width of the player under a parent that sets none.
    required double width,

    /// The style of the time, before its color.
    required StratumTextStyle timeStyle,

    /// The design step the other values belong to: small or large.
    required WidgetSize step,
  }) = _StratumVideoPlayerMetrics;

  /// The steps a video player draws, ascending.
  static const List<WidgetSize> steps = [WidgetSize.small, WidgetSize.large];

  /// The metrics of [size]'s step; a size the design lacks takes the nearest,
  /// the smaller on a tie.
  static StratumVideoPlayerMetrics of(WidgetSize size) {
    final isLarge = size >= WidgetSize.large;
    final step = isLarge ? WidgetSize.large : WidgetSize.small;
    return StratumVideoPlayerMetrics(
      buttonSize: step,
      badgeSide: isLarge ? 40 : 24,
      badgeRadius: isLarge ? 20 : 12,
      badgeGlyphSide: isLarge ? 24 : 16,
      controlsGap: null,
      fadedTimelineInset: null,
      floatTimelineInset: isLarge ? 8 : 0,
      timelineGap: isLarge ? 12 : 8,
      fadedTrackSize: WidgetSize.small,
      floatTrackSize: WidgetSize.large,
      trackThickness: 2,
      fadedBarPadding: const EdgeInsets.fromLTRB(8, 40, 8, 8),
      floatBarPadding: 4,
      floatBarMargin: 8,
      floatBarBlur: 24,
      fadedRowGap: 24,
      floatRowGap: 8,
      leftControlsGap: 8,
      timeGap: 4,
      rightControlsGap: 2,
      width: isLarge ? 480 : 280,
      timeStyle: isLarge
          ? StratumTextStyle.body.s14.medium
          : StratumTextStyle.body.s12.medium,
      step: step,
    );
  }
}
