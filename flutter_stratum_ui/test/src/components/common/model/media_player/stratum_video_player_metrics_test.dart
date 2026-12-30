import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each video player size draws its own lengths', () {
    expect(StratumVideoPlayerMetrics.steps, [
      WidgetSize.small,
      WidgetSize.large,
    ]);
    expect(
      StratumVideoPlayerMetrics.of(WidgetSize.small),
      StratumVideoPlayerMetrics(
        buttonSize: WidgetSize.small,
        badgeSide: 24,
        badgeRadius: 12,
        badgeGlyphSide: 16,
        controlsGap: null,
        fadedTimelineInset: null,
        floatTimelineInset: 0,
        timelineGap: 8,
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
        width: 280,
        timeStyle: StratumTextStyle.body.s12.medium,
        step: WidgetSize.small,
      ),
    );
    expect(
      StratumVideoPlayerMetrics.of(WidgetSize.large),
      StratumVideoPlayerMetrics(
        buttonSize: WidgetSize.large,
        badgeSide: 40,
        badgeRadius: 20,
        badgeGlyphSide: 24,
        controlsGap: null,
        fadedTimelineInset: null,
        floatTimelineInset: 8,
        timelineGap: 12,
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
        width: 480,
        timeStyle: StratumTextStyle.body.s14.medium,
        step: WidgetSize.large,
      ),
    );
  });

  test('a size the design lacks takes the nearest step, the smaller on a '
      'tie', () {
    const nearest = {
      WidgetSize.tiny: WidgetSize.small,
      WidgetSize.medium: WidgetSize.small,
      WidgetSize.huge: WidgetSize.large,
    };

    for (final MapEntry(key: size, value: step) in nearest.entries) {
      expect(
        StratumVideoPlayerMetrics.of(size),
        StratumVideoPlayerMetrics.of(step),
      );
    }
  });
}
