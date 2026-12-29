@TestOn('browser')
library;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_controls_overlay.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/media_playback/fake_playback_controller.dart';
import 'media_player_host.dart';
import 'video_full_screen_host.dart';
import 'video_player_host.dart';

/// A clip whose view is an element of the page, as a browser's video is.
class _ElementVideoController extends FakeVideoPlaybackController {
  @override
  Widget buildView(BuildContext context) =>
      HtmlElementView.fromTagName(tagName: 'div');
}

Future<_ElementVideoController> _pumpPlaying(WidgetTester tester) async {
  final controller = _ElementVideoController()
    ..wasPlayedBefore = true
    ..value = const MediaPlaybackValue(
      phase: MediaPlaybackPhase.ready,
      duration: Duration(seconds: 100),
      isPlaying: true,
    );
  addTearDown(controller.dispose);
  // Under test nothing answers that the element was made, and until then the
  // view is only a placeholder that takes no press.
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform_views,
    (_) async => null,
  );
  await tester.pumpWidget(playerHost(video(controller), width: 480));
  await tester.pumpAndSettle();
  expect(find.byType(PlatformViewSurface), findsOneWidget);
  return controller;
}

/// A point of the picture clear of its middle and of the bar.
Offset _picture(WidgetTester tester) =>
    tester.getRect(find.byType(HtmlElementView)).topLeft +
    const Offset(100, 80);

void main() {
  testWidgets('a click on the picture pauses the clip, and the next plays it', (
    tester,
  ) async {
    final controller = await _pumpPlaying(tester);

    await tester.tapAt(_picture(tester), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(controller.commands, ['pause']);

    // The next click is no second one of a double click.
    await tester.pump(kDoubleTapTimeout);
    await tester.tapAt(_picture(tester), kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    expect(controller.commands, ['pause', 'play']);
  });

  testWidgets('a double click on the picture opens full screen, and the clip '
      'goes on playing', (tester) async {
    final controller = await _pumpPlaying(tester);

    for (var click = 0; click < 2; click++) {
      await tester.tapAt(_picture(tester), kind: PointerDeviceKind.mouse);
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();

    expect(exitButton, findsOneWidget);
    expect(controller.value.isPlaying, isTrue);
  });

  testWidgets('a finger tap on the picture hides the bar and plays on', (
    tester,
  ) async {
    final controller = await _pumpPlaying(tester);
    final overlay = tester.widget<VideoControlsOverlay>(
      find.byType(VideoControlsOverlay),
    );

    await tester.tapAt(_picture(tester));
    await tester.pumpAndSettle();

    expect(overlay.visibility.isShown, isFalse);
    expect(controller.commands, isEmpty);
  });
}
