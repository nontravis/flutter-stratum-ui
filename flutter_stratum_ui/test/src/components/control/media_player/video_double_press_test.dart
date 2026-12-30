import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_controls_overlay.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/media_playback/fake_playback_controller.dart';
import 'media_player_host.dart';
import 'video_full_screen_host.dart';
import 'video_player_host.dart';

const PointerDeviceKind _mouse = PointerDeviceKind.mouse;
const PointerDeviceKind _finger = PointerDeviceKind.touch;
const StratumVideoPlayerStyle _bare = StratumVideoPlayerStyle.noControl;
const double _left = 0.15;
const double _middle = 0.5;
const double _right = 0.85;

/// A clip that plays, at 50 s of 100 s.
FakeVideoPlaybackController _playing() {
  final controller = readyVideo(position: const Duration(seconds: 50));
  controller.value = controller.value.copyWith(isPlaying: true);
  return controller;
}

Future<void> _pump(WidgetTester tester, Widget player) =>
    tester.pumpWidget(fullScreenApp(player, width: 480));

/// Presses the picture once, [across] its width and clear of the bar.
Future<void> _press(
  WidgetTester tester,
  PointerDeviceKind kind, {
  double across = _middle,
}) async {
  final box = tester.getRect(find.byType(StratumVideoPlayer));
  await tester.tapAt(
    Offset(box.left + box.width * across, box.top + box.height * 0.3),
    kind: kind,
  );
  await tester.pump();
}

/// Presses it twice, [apart] from each other.
Future<void> _pressTwice(
  WidgetTester tester,
  PointerDeviceKind kind, {
  double across = _middle,
  Duration apart = const Duration(milliseconds: 100),
}) async {
  await _press(tester, kind, across: across);
  await tester.pump(apart);
  await _press(tester, kind, across: across);
  await tester.pump(const Duration(milliseconds: 500));
}

Iterable<String> _seeksOf(FakeVideoPlaybackController controller) =>
    controller.commands.where((command) => command.startsWith('seek'));

bool _isBarShown(WidgetTester tester) => tester
    .widget<VideoControlsOverlay>(find.byType(VideoControlsOverlay))
    .visibility
    .isShown;

void main() {
  for (final across in [_left, _middle]) {
    testWidgets('a double click opens full screen, and the clip goes on as it '
        'was: $across', (tester) async {
      final controller = _playing();
      await _pump(tester, video(controller));

      await _press(tester, _mouse, across: across);
      expect(controller.commands, ['pause'], reason: 'at once');
      await tester.pump(const Duration(milliseconds: 100));
      await _press(tester, _mouse, across: across);
      await tester.pumpAndSettle();

      expect(exitButton, findsOneWidget);
      expect(controller.commands, ['pause', 'play']);
      expect(controller.value.isPlaying, isTrue);
    });
  }

  testWidgets('a double click on a clip that ended leaves it at its end', (
    tester,
  ) async {
    final controller = readyVideo(position: const Duration(seconds: 100));
    controller.value = controller.value.copyWith(isEnded: true);
    await _pump(tester, video(controller));

    await _pressTwice(tester, _mouse);

    expect(exitButton, findsOneWidget);
    expect(controller.value.isPlaying, isFalse);
    expect(controller.value.position, const Duration(seconds: 100));
    expect(button('Replay'), findsWidgets);
    expect(button('Play'), findsNothing);
  });

  testWidgets('a double click on a clip that ended with no length leaves it '
      'ended', (tester) async {
    final controller = readyVideo(duration: null);
    controller.value = controller.value.copyWith(isEnded: true);
    await _pump(tester, video(controller));

    await _pressTwice(tester, _mouse);

    expect(controller.value.isEnded, isTrue);
    expect(_seeksOf(controller), isEmpty);
  });

  testWidgets('a click on a clip that took the place of a clicked one is the '
      'first', (tester) async {
    final next = readyVideo();
    await _pump(tester, video(_playing()));
    await _press(tester, _mouse);
    await _pump(tester, video(next));

    await _press(tester, _mouse);
    await tester.pumpAndSettle();

    expect(next.commands, ['play']);
    expect(exitButton, findsNothing);
  });

  testWidgets('a double click in full screen leaves it', (tester) async {
    final controller = _playing();
    await _pump(tester, video(controller));
    await enterFullScreen(tester);

    final box = tester.getRect(find.byType(VideoControlsOverlay).last);
    for (var click = 0; click < 2; click++) {
      await tester.tapAt(box.topLeft + const Offset(400, 200), kind: _mouse);
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();

    expect(exitButton, findsNothing);
    expect(controller.value.isPlaying, isTrue);
  });

  testWidgets('two clicks further apart than a double click are two', (
    tester,
  ) async {
    final controller = _playing();
    await _pump(tester, video(controller));

    await _pressTwice(tester, _mouse, apart: const Duration(milliseconds: 350));

    expect(controller.commands, ['pause', 'play']);
    expect(exitButton, findsNothing);
  });

  testWidgets('two clicks far from each other are two', (tester) async {
    final controller = _playing();
    await _pump(tester, video(controller));

    await _press(tester, _mouse, across: _left);
    await _press(tester, _mouse, across: _right);
    await tester.pumpAndSettle();

    expect(exitButton, findsNothing);
  });

  testWidgets('a third tap after a double tap is a tap of its own', (
    tester,
  ) async {
    final controller = _playing();
    await _pump(tester, video(controller));

    for (var tap = 0; tap < 3; tap++) {
      await _press(tester, _finger, across: _left);
    }

    expect(_seeksOf(controller), hasLength(1));
    expect(_isBarShown(tester), isFalse);
  });

  for (final kind in [_finger, PointerDeviceKind.stylus]) {
    testWidgets('a double tap in the middle opens full screen, and plays on: '
        '${kind.name}', (tester) async {
      final controller = _playing();
      await _pump(tester, video(controller));

      await _press(tester, kind);
      expect(_isBarShown(tester), isFalse, reason: 'at once');
      await _press(tester, kind);
      await tester.pumpAndSettle();

      expect(exitButton, findsOneWidget);
      expect(controller.commands, isEmpty);
    });
  }

  for (final direction in TextDirection.values) {
    testWidgets('a double tap on the left third seeks 10 s back, and on the '
        'right third 10 s on: ${direction.name}', (tester) async {
      final controller = _playing();
      await _pump(
        tester,
        Directionality(textDirection: direction, child: video(controller)),
      );

      await _pressTwice(tester, _finger, across: _left);
      expect(controller.value.position, const Duration(seconds: 40));
      await _pressTwice(tester, _finger, across: _right);
      expect(controller.value.position, const Duration(seconds: 50));

      expect(_seeksOf(controller), hasLength(2));
      expect(exitButton, findsNothing);
      expect(controller.value.isPlaying, isTrue);
    });
  }

  testWidgets('a double tap seeks no further than the ends of the clip', (
    tester,
  ) async {
    final controller = _playing();
    await _pump(tester, video(controller));

    for (final (at, across, to) in [(4, _left, 0), (97, _right, 100)]) {
      controller.value = controller.value.copyWith(
        position: Duration(seconds: at),
      );
      await _pressTwice(tester, _finger, across: across);
      expect(controller.value.position, Duration(seconds: to));
    }
  });

  for (final isShown in [true, false]) {
    testWidgets('the bar shows after a double tap that seeks, and rests: '
        '${isShown ? 'shown' : 'hidden'} before', (tester) async {
      await _pump(tester, video(_playing()));
      if (!isShown) await _press(tester, _finger);
      await tester.pump(const Duration(seconds: 1));
      expect(_isBarShown(tester), isShown);

      await _pressTwice(tester, _finger, across: _right);
      expect(_isBarShown(tester), isTrue);

      await tester.pump(const Duration(seconds: 2));
      expect(_isBarShown(tester), isTrue);
      await tester.pump(const Duration(seconds: 1));
      expect(_isBarShown(tester), isFalse);
    });
  }

  testWidgets('a double tap on a side of a clip with no length seeks nothing', (
    tester,
  ) async {
    final controller = readyVideo(duration: null);
    await _pump(tester, video(controller));

    await _pressTwice(tester, _finger, across: _left);

    expect(controller.commands, isEmpty);
    expect(exitButton, findsNothing);
  });

  testWidgets('on a player with no controls two presses are two', (
    tester,
  ) async {
    for (final kind in [_mouse, _finger]) {
      for (final across in [_left, _middle, _right]) {
        final controller = _playing();
        await _pump(tester, video(controller, style: _bare));

        await _pressTwice(tester, kind, across: across);

        expect(controller.commands, [
          'pause',
          'play',
        ], reason: '${kind.name} at $across');
        expect(find.byType(StratumVideoPlayer), findsOneWidget);
      }
    }
  });

  for (final kind in [_mouse, _finger]) {
    testWidgets('a disabled or a failed player takes no double press: '
        '${kind.name}', (tester) async {
      final failed = _playing();
      failed.value = failed.value.copyWith(
        phase: MediaPlaybackPhase.failed,
        failure: const MediaPlaybackFailure(canRetry: true),
        isPlaying: false,
      );
      for (final (controller, isDisabled) in [
        (_playing(), true),
        (failed, false),
      ]) {
        await _pump(tester, video(controller, disabled: isDisabled));
        for (final across in [_left, _middle]) {
          await _pressTwice(tester, kind, across: across);
        }

        expect(controller.commands, isEmpty);
        expect(exitButton, findsNothing);
      }
    });

    testWidgets('before the first play two presses are two: ${kind.name}', (
      tester,
    ) async {
      final controller = readyVideo(wasPlayed: false);
      await _pump(tester, video(controller));

      for (final across in [_left, _middle]) {
        await _pressTwice(tester, kind, across: across);
      }

      expect(controller.commands, ['play', 'pause', 'play', 'pause']);
      expect(exitButton, findsNothing);
    });
  }

  testWidgets('a double click on a control is the control’s own', (
    tester,
  ) async {
    final controller = _playing();
    await _pump(tester, video(controller));

    final mute = tester.getCenter(button('Mute'));
    for (var click = 0; click < 2; click++) {
      await tester.tapAt(mute, kind: _mouse);
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();

    expect(controller.commands, ['setMuted true', 'setMuted false']);
    expect(exitButton, findsNothing);
  });
}
