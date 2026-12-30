import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_floated_audio_player_platform.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each floated player layout draws its own lengths', () {
    expect(
      StratumFloatedAudioPlayerMetrics.of(
        StratumFloatedAudioPlayerPlatform.desktop,
      ),
      const StratumFloatedAudioPlayerMetrics(
        minHeight: 80,
        coverSide: 80,
        descriptionGap: 16,
        navigationGap: null,
        timelineGap: null,
        titleInset: 20,
        titleMaxWidth: 180,
        volumeTrackWidth: 100,
        playButtonSize: WidgetSize.large,
        sideButtonSize: WidgetSize.medium,
        trackSize: WidgetSize.medium,
        width: 1366,
      ),
    );
    expect(
      StratumFloatedAudioPlayerMetrics.of(
        StratumFloatedAudioPlayerPlatform.mobile,
      ),
      const StratumFloatedAudioPlayerMetrics(
        minHeight: null,
        coverSide: 80,
        descriptionGap: null,
        navigationGap: 8,
        timelineGap: 12,
        titleInset: 0,
        titleMaxWidth: double.infinity,
        volumeTrackWidth: 100,
        playButtonSize: WidgetSize.large,
        sideButtonSize: WidgetSize.large,
        trackSize: WidgetSize.medium,
        width: 320,
      ),
    );
  });

  test('the cover side of the desktop layout equals its height', () {
    final metrics = StratumFloatedAudioPlayerMetrics.of(
      StratumFloatedAudioPlayerPlatform.desktop,
    );

    expect(metrics.coverSide, metrics.minHeight);
  });
}
