import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_inline_audio_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each inline player size draws its own lengths', () {
    final expected = {
      WidgetSize.small: (40.0, 16.0, StratumTextStyle.table.s12.regular),
      WidgetSize.medium: (56.0, 24.0, StratumTextStyle.table.s14.regular),
      WidgetSize.large: (64.0, 24.0, StratumTextStyle.table.s14.regular),
    };

    expect(StratumInlineAudioPlayerMetrics.steps, expected.keys);
    for (final MapEntry(key: size, value: (height, timelineHeight, timeStyle))
        in expected.entries) {
      expect(
        StratumInlineAudioPlayerMetrics.of(size),
        StratumInlineAudioPlayerMetrics(
          height: height,
          timelineHeight: timelineHeight,
          timelineGap: 12,
          buttonSize: size,
          trackSize: WidgetSize.small,
          timeStyle: timeStyle,
          width: 280,
          step: size,
        ),
      );
      expect(StratumInlineAudioPlayerMetrics.heightOf(size), height);
    }
  });

  test('a size the design lacks takes the nearest step', () {
    const nearest = {
      WidgetSize.extraTiny: WidgetSize.small,
      WidgetSize.tiny: WidgetSize.small,
      WidgetSize.huge: WidgetSize.large,
      WidgetSize.extraHuge: WidgetSize.large,
    };

    for (final MapEntry(key: size, value: step) in nearest.entries) {
      expect(
        StratumInlineAudioPlayerMetrics.of(size),
        StratumInlineAudioPlayerMetrics.of(step),
      );
      expect(
        StratumInlineAudioPlayerMetrics.heightOf(size),
        StratumInlineAudioPlayerMetrics.heightOf(step),
      );
    }
  });
}
