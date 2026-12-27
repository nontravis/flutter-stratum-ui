import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_play_button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_controls.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/media_playback/fake_playback_controller.dart';
import 'media_player_host.dart';
import 'video_player_host.dart';

const _message = 'Video unavailable';

FakeVideoPlaybackController _failed({bool canRetry = true}) =>
    readyVideo()
      ..value = readyVideo().value.copyWith(
        phase: MediaPlaybackPhase.failed,
        failure: MediaPlaybackFailure(canRetry: canRetry),
      );

Future<void> _pump(
  WidgetTester tester,
  FakeVideoPlaybackController controller, {
  required WidgetSize size,
  StratumVideoPlayerStyle style = StratumVideoPlayerStyle.faded,
  double width = 480,
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) async {
  await tester.pumpWidget(
    playerHost(
      video(controller, style: style, size: size),
      width: width,
      theme: theme,
      textDirection: textDirection,
    ),
  );
  await tester.pumpAndSettle();
}

Rect _rect(WidgetTester tester, Finder finder) => tester.getRect(finder);

/// The space tokens at values no default holds.
StratumThemeData _oddSpaces() {
  StratumByWindowSize<StratumDimension> dimension(double value) =>
      StratumByWindowSize.all(StratumDimension.fixed(value));
  return fakeTheme.copyWith(
    space: {
      ...fakeTheme.space,
      'sm': dimension(21),
      'md': dimension(23),
      '2xs': dimension(17),
      'xs': dimension(19),
    },
  );
}

void main() {
  for (final (size, gap, inset) in [
    (WidgetSize.large, 12.0, 16.0),
    (WidgetSize.small, 8.0, 10.0),
  ]) {
    testWidgets('the faded bar at $size: $gap px under the scrubber and '
        '$inset px beside it', (tester) async {
      await _pump(tester, readyVideo(), size: size);
      final bar = _rect(tester, find.byType(VideoPlayerControls));
      final scrubber = _rect(tester, find.byType(MediaScrubber));
      final play = _rect(tester, find.byType(MediaPlayButton));

      expect(play.top - scrubber.bottom, gap);
      // The bar keeps 8 px of its own at each side.
      expect(scrubber.left - bar.left, 8 + inset);
      expect(bar.right - scrubber.right, 8 + inset);
    });

    for (final style in [
      StratumVideoPlayerStyle.faded,
      StratumVideoPlayerStyle.float,
    ]) {
      testWidgets('$style at $size: the failure message starts the line $gap '
          'px in, and Retry ends it', (tester) async {
        await _pump(tester, _failed(), size: size, style: style);
        final bar = _rect(tester, find.byType(VideoPlayerControls));
        final message = _rect(tester, find.text(_message));
        final retry = _rect(tester, find.byType(StratumButton));
        final edge = style == StratumVideoPlayerStyle.faded ? 8.0 : 12.0;

        expect(message.left - bar.left, edge + gap);
        expect(bar.right - retry.right, edge);
        expect(retry.center.dy, closeTo(message.center.dy, 1));
      });
    }

    testWidgets('a failure with no Retry at $size: $gap px before the '
        'message', (tester) async {
      await _pump(tester, _failed(canRetry: false), size: size);
      final mark = _rect(
        tester,
        find
            .ancestor(
              of: find.byIcon(PhosphorIconsFill.warningCircle),
              matching: find.byType(ContainerLayout),
            )
            .first,
      );

      expect(_rect(tester, find.text(_message)).left - mark.right, gap);
    });
  }

  testWidgets('right to left, the message starts at the right and Retry ends '
      'at the left', (tester) async {
    await _pump(
      tester,
      _failed(),
      size: WidgetSize.large,
      textDirection: TextDirection.rtl,
    );
    final bar = _rect(tester, find.byType(VideoPlayerControls));

    expect(bar.right - _rect(tester, find.text(_message)).right, 8 + 12);
    expect(_rect(tester, find.byType(StratumButton)).left - bar.left, 8);
  });

  testWidgets('where both do not fit one line, Retry goes under the message', (
    tester,
  ) async {
    await _pump(tester, _failed(), size: WidgetSize.large, width: 200);
    final message = _rect(tester, find.text(_message));
    final retry = _rect(tester, find.byType(StratumButton));
    final bar = _rect(tester, find.byType(VideoPlayerControls));

    expect(retry.top, greaterThan(message.bottom));
    expect(retry.left - bar.left, 8);
  });

  testWidgets('the panel of a player with no controls still hugs both', (
    tester,
  ) async {
    await _pump(
      tester,
      _failed(),
      size: WidgetSize.large,
      style: StratumVideoPlayerStyle.noControl,
    );
    final message = _rect(tester, find.text(_message));
    final retry = _rect(tester, find.byType(StratumButton));

    expect(retry.left - message.right, 8);
  });

  testWidgets('the spaces are those of the theme', (tester) async {
    final theme = _oddSpaces();
    await _pump(tester, readyVideo(), size: WidgetSize.large, theme: theme);
    var bar = _rect(tester, find.byType(VideoPlayerControls));
    var scrubber = _rect(tester, find.byType(MediaScrubber));
    expect(
      _rect(tester, find.byType(MediaPlayButton)).top - scrubber.bottom,
      21,
    );
    expect(scrubber.left - bar.left, 8 + 23);

    await _pump(tester, readyVideo(), size: WidgetSize.small, theme: theme);
    bar = _rect(tester, find.byType(VideoPlayerControls));
    scrubber = _rect(tester, find.byType(MediaScrubber));
    expect(
      _rect(tester, find.byType(MediaPlayButton)).top - scrubber.bottom,
      17,
    );
    expect(scrubber.left - bar.left, 8 + 19);
  });

  testWidgets("the space before a failure's message is the theme's", (
    tester,
  ) async {
    final theme = _oddSpaces();
    for (final (size, gap) in [
      (WidgetSize.large, 21.0),
      (WidgetSize.small, 17.0),
    ]) {
      await _pump(tester, _failed(), size: size, theme: theme);
      final bar = _rect(tester, find.byType(VideoPlayerControls));

      expect(_rect(tester, find.text(_message)).left - bar.left, 8 + gap);
    }
  });

  testWidgets("the app's own faded spaces win over the theme's", (
    tester,
  ) async {
    await tester.pumpWidget(
      playerHost(
        StratumVideoPlayer(
          controller: readyVideo(),
          semanticLabel: 'Lesson 1',
          metrics: StratumVideoPlayerMetrics.of(WidgetSize.large)
              .copyWith(controlsGap: 3, fadedTimelineInset: 30),
        ),
        width: 480,
      ),
    );
    final bar = _rect(tester, find.byType(VideoPlayerControls));
    final scrubber = _rect(tester, find.byType(MediaScrubber));

    expect(
      _rect(tester, find.byType(MediaPlayButton)).top - scrubber.bottom,
      3,
    );
    expect(scrubber.left - bar.left, 8 + 30);
  });
}
