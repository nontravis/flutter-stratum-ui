import 'dart:ui' show PointerDeviceKind, SemanticsAction;

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_volume_slider.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_controls_overlay.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_controls_visibility.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_controls.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/media_playback/fake_playback_controller.dart';
import 'media_player_host.dart';
import 'video_full_screen_host.dart';
import 'video_player_host.dart';

const _rest = Duration(seconds: 3);
const _barKey = Key('bar');

/// A clip that plays.
FakeVideoPlaybackController _playing() {
  final controller = readyVideo();
  controller.value = controller.value.copyWith(isPlaying: true);
  return controller;
}

Widget _player(
  FakeVideoPlaybackController controller, {
  bool disabled = false,
}) => playerHost(
  video(controller, size: WidgetSize.large, disabled: disabled),
  width: 480,
);

Future<void> _pumpPlayer(
  WidgetTester tester,
  FakeVideoPlaybackController controller, {
  bool disabled = false,
}) => tester.pumpWidget(_player(controller, disabled: disabled));

AnimatedOpacity _fade(WidgetTester tester) => tester.widget<AnimatedOpacity>(
  find
      .ancestor(
        of: find.byType(VideoPlayerControls),
        matching: find.byType(AnimatedOpacity),
      )
      .first,
);

bool _isShown(WidgetTester tester) => _fade(tester).opacity == 1;

/// Lets the rest run out, and the fade with it.
Future<void> _wait(WidgetTester tester) async {
  // The frame that tells of a change comes first, then the rest.
  await tester.pump();
  await tester.pump(_rest);
  await tester.pumpAndSettle();
}

Offset _picture(WidgetTester tester) =>
    tester.getRect(find.byType(VideoPlayerControls)).topCenter -
    const Offset(0, 100);

Future<void> _tapPicture(
  WidgetTester tester, {
  PointerDeviceKind kind = PointerDeviceKind.touch,
}) async {
  await tester.tapAt(_picture(tester), kind: kind);
  await tester.pumpAndSettle();
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  setUp(FocusVisibility.resetForTesting);

  testWidgets('a playing clip hides its controls after 3 s, not sooner', (
    tester,
  ) async {
    await _pumpPlayer(tester, _playing());

    await tester.pump(const Duration(milliseconds: 2900));
    expect(_isShown(tester), isTrue);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();
    expect(_isShown(tester), isFalse);
  });

  testWidgets('a mouse move brings them back and starts the rest again', (
    tester,
  ) async {
    await _pumpPlayer(tester, _playing());
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await _wait(tester);

    await mouse.moveTo(_picture(tester));
    await tester.pumpAndSettle();
    expect(_isShown(tester), isTrue);
    await tester.pump(const Duration(seconds: 2));
    await mouse.moveBy(const Offset(10, 0));
    await tester.pump(const Duration(seconds: 2));
    expect(_isShown(tester), isTrue);
    await _wait(tester);
    expect(_isShown(tester), isFalse);
  });

  testWidgets('a finger tap brings them back and starts the rest again', (
    tester,
  ) async {
    await _pumpPlayer(tester, _playing());
    await _wait(tester);

    await _tapPicture(tester);
    expect(_isShown(tester), isTrue);
    await _wait(tester);
    expect(_isShown(tester), isFalse);
  });

  testWidgets('a click that plays on is a use', (tester) async {
    final controller = readyVideo();
    await _pumpPlayer(tester, controller);
    await _tapPicture(tester, kind: PointerDeviceKind.mouse);
    await tester.pump(const Duration(seconds: 2));
    expect(_isShown(tester), isTrue);
    await _wait(tester);
    expect(_isShown(tester), isFalse);
  });

  testWidgets('a press held on the controls keeps them until the lift', (
    tester,
  ) async {
    await _pumpPlayer(tester, _playing());
    final press = await tester.startGesture(
      tester.getCenter(find.byType(MediaScrubber)),
    );
    await _wait(tester);
    expect(_isShown(tester), isTrue);

    await press.up();
    await tester.pump(const Duration(seconds: 2));
    expect(_isShown(tester), isTrue);
    await _wait(tester);
    expect(_isShown(tester), isFalse);
  });

  testWidgets('a press that is cancelled lets them go', (tester) async {
    await _pumpPlayer(tester, _playing());
    final press = await tester.startGesture(
      tester.getCenter(find.byType(MediaScrubber)),
    );
    await press.cancel();
    await _wait(tester);

    expect(_isShown(tester), isFalse);
  });

  testWidgets('paused, loading, failed, and ended keep them', (tester) async {
    final controller = _playing();
    await _pumpPlayer(tester, controller);
    final playing = controller.value;
    final staying = {
      'paused': playing.copyWith(isPlaying: false),
      'loading': playing.copyWith(phase: MediaPlaybackPhase.loading),
      'failed': playing.copyWith(
        phase: MediaPlaybackPhase.failed,
        failure: const MediaPlaybackFailure(canRetry: true),
        isPlaying: false,
      ),
      'ended': playing.copyWith(isEnded: true, isPlaying: false),
    };
    for (final MapEntry(:key, :value) in staying.entries) {
      controller.value = playing;
      await _wait(tester);
      expect(_isShown(tester), isFalse, reason: 'playing before $key');

      controller.value = value;
      await tester.pump();
      // A spinner never settles.
      await tester.pump(_rest);
      await tester.pump(const Duration(seconds: 1));
      expect(_isShown(tester), isTrue, reason: key);
    }
  });

  testWidgets('a finger tap hides nothing while the clip does not play', (
    tester,
  ) async {
    await _pumpPlayer(tester, readyVideo());
    await _tapPicture(tester);

    expect(_isShown(tester), isTrue);
  });

  testWidgets('a key brings them back also where no focus ring shows', (
    tester,
  ) async {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    await _pumpPlayer(tester, _playing());
    await _key(tester, LogicalKeyboardKey.tab);
    await _wait(tester);
    expect(_isShown(tester), isFalse);

    await _key(tester, LogicalKeyboardKey.keyM);

    expect(_isShown(tester), isTrue);
  });

  testWidgets('a key while the focus is elsewhere brings nothing back', (
    tester,
  ) async {
    await _pumpPlayer(tester, _playing());
    await _wait(tester);

    await _key(tester, LogicalKeyboardKey.keyA);

    expect(_isShown(tester), isFalse);
  });

  testWidgets('a disabled player keeps them', (tester) async {
    await _pumpPlayer(tester, _playing(), disabled: true);
    await _wait(tester);

    expect(_isShown(tester), isTrue);
  });

  testWidgets('a stall past 300 ms shows them, and its end lets them go', (
    tester,
  ) async {
    final controller = _playing();
    await _pumpPlayer(tester, controller);
    await _wait(tester);

    controller.value = controller.value.copyWith(isBuffering: true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(_isShown(tester), isFalse);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();
    await tester.pump(const Duration(seconds: 4));
    expect(_isShown(tester), isTrue);

    controller.value = controller.value.copyWith(isBuffering: false);
    await tester.pumpAndSettle();
    await _wait(tester);
    expect(_isShown(tester), isFalse);
  });

  testWidgets('the open volume slider keeps them', (tester) async {
    await _pumpPlayer(tester, _playing());
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(button('Mute')));
    await tester.pumpAndSettle();
    await mouse.moveTo(tester.getCenter(find.byType(MediaVolumeSlider)));
    await _wait(tester);
    expect(find.byType(MediaVolumeSlider), findsOneWidget);
    expect(_isShown(tester), isTrue);

    await mouse.moveTo(Offset.zero);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(MediaVolumeSlider), findsNothing);
    await _wait(tester);
    expect(_isShown(tester), isFalse);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a volume button that a narrow player drops with its slider '
      'open holds nothing', (tester) async {
    final controller = _playing();
    await _pumpPlayer(tester, controller);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(button('Mute')));
    await tester.pumpAndSettle();
    expect(find.byType(MediaVolumeSlider), findsOneWidget);

    await tester.pumpWidget(
      playerHost(video(controller, size: WidgetSize.large), width: 200),
    );
    await tester.pumpAndSettle();
    await _wait(tester);

    expect(_isShown(tester), isFalse);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('keyboard focus on a control keeps them', (tester) async {
    await _pumpPlayer(tester, _playing());
    await _key(tester, LogicalKeyboardKey.tab);
    await _wait(tester);

    expect(_isShown(tester), isTrue);
  });

  testWidgets('keyboard focus that comes back from the settings menu keeps '
      'them', (tester) async {
    await _pumpPlayer(tester, _playing());
    for (var stop = 0; stop < 4; stop++) {
      await _key(tester, LogicalKeyboardKey.tab);
    }
    await _key(tester, LogicalKeyboardKey.enter);
    expect(find.text('1.5'), findsOneWidget);

    await _key(tester, LogicalKeyboardKey.escape);
    expect(find.text('1.5'), findsNothing);
    await _wait(tester);

    expect(_isShown(tester), isTrue);
  }, variant: const TargetPlatformVariant({TargetPlatform.android}));

  testWidgets('keyboard focus that the bar came under keeps them until a '
      'press', (tester) async {
    final controller = readyVideo(wasPlayed: false);
    await _pumpPlayer(tester, controller);
    await _key(tester, LogicalKeyboardKey.tab);
    // The button spins until the clip moves, so nothing settles.
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    controller.reportPosition(const Duration(seconds: 1));
    await _wait(tester);
    expect(controller.value.isPlaying, isTrue);
    expect(_isShown(tester), isTrue);

    await tester.tap(find.byType(MediaScrubber), kind: PointerDeviceKind.mouse);
    await _wait(tester);

    expect(_isShown(tester), isFalse);
  });

  testWidgets('focus that a tap left behind does not keep them', (
    tester,
  ) async {
    await _pumpPlayer(tester, _playing());
    await _key(tester, LogicalKeyboardKey.tab);
    await tester.tap(button('Mute'));
    await tester.pumpAndSettle();
    await _wait(tester);

    expect(_isShown(tester), isFalse);
  });

  testWidgets('Tab onto a hidden control shows them with no more presses, and '
      'they stay while it has focus', (tester) async {
    await _pumpPlayer(tester, _playing());
    await _wait(tester);
    expect(_isShown(tester), isFalse);

    await _key(tester, LogicalKeyboardKey.tab);
    expect(_isShown(tester), isTrue);
    await _wait(tester);
    expect(_isShown(tester), isTrue);
  });

  testWidgets('focus that leaves the player lets them go', (tester) async {
    await _pumpPlayer(tester, _playing());
    await _key(tester, LogicalKeyboardKey.tab);
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pumpAndSettle();
    await _wait(tester);

    expect(_isShown(tester), isFalse);
  });

  testWidgets('a bar that a tap hid comes back under the focus that Tab moves '
      'onto it', (tester) async {
    await _pumpPlayer(tester, _playing());
    await _tapPicture(tester);
    expect(_isShown(tester), isFalse);

    await _key(tester, LogicalKeyboardKey.tab);

    expect(_isShown(tester), isTrue);
  });

  testWidgets('a bar that a tap hid comes back on a pause', (tester) async {
    final controller = _playing();
    await _pumpPlayer(tester, controller);
    await _tapPicture(tester);

    await controller.pause();
    await tester.pumpAndSettle();

    expect(_isShown(tester), isTrue);
  });

  testWidgets('a bar that a tap hid comes back with a new controller, playing '
      'or not', (tester) async {
    for (final playsOn in [true, false]) {
      final controller = _playing();
      await _pumpPlayer(tester, controller);
      await _tapPicture(tester);
      expect(_isShown(tester), isFalse);

      // A clip that starts would pause the one on screen, and show the bar.
      final next = FakeVideoPlaybackController(pausesOthers: false)
        ..wasPlayedBefore = true
        ..value = controller.value.copyWith(isPlaying: playsOn);
      addTearDown(next.dispose);
      await _pumpPlayer(tester, next);
      await tester.pumpAndSettle();

      expect(_isShown(tester), isTrue);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('a new controller keeps them by its own state, not the old one', (
    tester,
  ) async {
    final paused = readyVideo();
    await _pumpPlayer(tester, paused);
    final playing = _playing();
    await _pumpPlayer(tester, playing);
    await _wait(tester);
    expect(_isShown(tester), isFalse);

    paused.value = paused.value.copyWith(position: const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(_isShown(tester), isFalse);
  });

  testWidgets('a pause of a new controller brings them back', (tester) async {
    await _pumpPlayer(tester, _playing());
    final next = FakeVideoPlaybackController(pausesOthers: false)
      ..wasPlayedBefore = true
      ..value = readyVideo().value.copyWith(isPlaying: true);
    addTearDown(next.dispose);
    await _pumpPlayer(tester, next);
    await _wait(tester);
    expect(_isShown(tester), isFalse);

    await next.pause();
    await tester.pumpAndSettle();

    expect(_isShown(tester), isTrue);
  });

  testWidgets('one finger of two that lifts lets the other keep them', (
    tester,
  ) async {
    await _pumpPlayer(tester, _playing());
    final track = tester.getCenter(find.byType(MediaScrubber));
    final first = await tester.startGesture(track);
    final second = await tester.startGesture(track + const Offset(20, 0));
    await first.up();
    await _wait(tester);
    expect(_isShown(tester), isTrue);

    await second.up();
    await _wait(tester);
    expect(_isShown(tester), isFalse);
  });

  testWidgets('a mouse that drags over the picture keeps them', (tester) async {
    await _pumpPlayer(tester, _playing());
    final mouse = await tester.startGesture(
      _picture(tester),
      kind: PointerDeviceKind.mouse,
    );
    for (var second = 0; second < 5; second++) {
      await tester.pump(const Duration(seconds: 1));
      // To and fro, never as far as a finger's slop.
      await mouse.moveBy(Offset(second.isEven ? 5 : -5, 0));
    }
    await tester.pumpAndSettle();

    expect(_isShown(tester), isTrue);
    await mouse.cancel();
  });

  testWidgets('a finger that drags over the picture brings them back', (
    tester,
  ) async {
    await _pumpPlayer(tester, _playing());
    await _wait(tester);

    final finger = await tester.startGesture(_picture(tester));
    await finger.moveBy(const Offset(60, 0));
    await finger.up();
    await tester.pumpAndSettle();

    expect(_isShown(tester), isTrue);
  });

  testWidgets('a finger tap that shakes still brings them back', (
    tester,
  ) async {
    await _pumpPlayer(tester, _playing());
    await _wait(tester);

    final finger = await tester.startGesture(_picture(tester));
    await finger.moveBy(const Offset(4, 0));
    await finger.up();
    await tester.pumpAndSettle();

    expect(_isShown(tester), isTrue);
  });

  testWidgets('a pen that hovers brings nothing back, and its tap does', (
    tester,
  ) async {
    await _pumpPlayer(tester, _playing());
    await _wait(tester);
    final pen = await tester.createGesture(kind: PointerDeviceKind.stylus);
    await pen.addPointer(location: Offset.zero);
    addTearDown(pen.removePointer);

    await pen.moveTo(_picture(tester));
    await tester.pumpAndSettle();
    expect(_isShown(tester), isFalse);

    await _tapPicture(tester, kind: PointerDeviceKind.stylus);
    expect(_isShown(tester), isTrue);
  });

  testWidgets('a change from no controls starts with the bar shown', (
    tester,
  ) async {
    final controller = _playing();
    await _pumpPlayer(tester, controller);
    await _wait(tester);
    await tester.pumpWidget(
      playerHost(
        video(controller, style: StratumVideoPlayerStyle.noControl),
        width: 480,
      ),
    );
    await _wait(tester);

    await _pumpPlayer(tester, controller);
    await tester.pumpAndSettle();

    expect(_isShown(tester), isTrue);
    await _wait(tester);
    expect(_isShown(tester), isFalse);
  });

  testWidgets('a screen reader keeps them', (tester) async {
    final controller = _playing();
    Widget app({required bool isOn}) => playerHost(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(accessibleNavigation: isOn),
          child: video(controller, size: WidgetSize.large),
        ),
      ),
      width: 480,
    );
    await tester.pumpWidget(app(isOn: false));
    await _wait(tester);
    expect(_isShown(tester), isFalse);

    await tester.pumpWidget(app(isOn: true));
    await tester.pumpAndSettle();
    expect(_isShown(tester), isTrue);
    await _wait(tester);
    expect(_isShown(tester), isTrue);
  });

  testWidgets('the fade runs on the theme motion', (tester) async {
    await _pumpPlayer(tester, _playing());

    expect(_fade(tester).duration, greaterThan(Duration.zero));
  });

  testWidgets('reduced motion: they come and go at once', (tester) async {
    final controller = _playing();
    await tester.pumpWidget(
      playerHost(
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: video(controller, size: WidgetSize.large),
          ),
        ),
        width: 480,
      ),
    );

    expect(_fade(tester).duration, Duration.zero);
  });

  testWidgets('hidden controls take no press, and stay in the Tab order and '
      'the semantics tree', (tester) async {
    final semantics = tester.ensureSemantics();
    final controller = _playing();
    await _pumpPlayer(tester, controller);
    final mute = tester.getCenter(button('Mute'));
    await _wait(tester);

    await tester.tapAt(mute, kind: PointerDeviceKind.mouse);
    await tester.pumpAndSettle();
    // The press went to the picture.
    expect(controller.commands, ['pause']);

    controller.value = controller.value.copyWith(isPlaying: true);
    await tester.pumpAndSettle();
    await _wait(tester);
    expect(_isShown(tester), isFalse);
    final node = tester.getSemantics(find.bySemanticsLabel('Pause').first);
    expect(node, isSemantics(isButton: true, hasTapAction: true));

    node.owner!.performAction(node.id, SemanticsAction.tap);
    await tester.pumpAndSettle();
    expect(controller.commands, ['pause', 'pause']);

    await _key(tester, LogicalKeyboardKey.tab);
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'MediaPlayFocus');
    semantics.dispose();
  });

  group('a mouse that leaves the player', () {
    Future<TestGesture> mouseOver(WidgetTester tester, Offset at) async {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(at);
      await tester.pumpAndSettle();
      return mouse;
    }

    testWidgets('hides the bar of a playing clip at once', (tester) async {
      await _pumpPlayer(tester, _playing());
      final mouse = await mouseOver(tester, _picture(tester));

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();

      expect(_isShown(tester), isFalse);
    });

    testWidgets('keeps the bar of a paused clip', (tester) async {
      await _pumpPlayer(tester, readyVideo());
      final mouse = await mouseOver(tester, _picture(tester));

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();

      expect(_isShown(tester), isTrue);
    });

    testWidgets('keeps it while a drag on the scrubber is held', (
      tester,
    ) async {
      await _pumpPlayer(tester, _playing());
      final mouse = await mouseOver(
        tester,
        tester.getCenter(find.byType(MediaScrubber)),
      );
      await mouse.down(tester.getCenter(find.byType(MediaScrubber)));

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();

      expect(_isShown(tester), isTrue);
      await mouse.up();
    });

    testWidgets('keeps it while a drag from the picture is held', (
      tester,
    ) async {
      await _pumpPlayer(tester, _playing());
      final mouse = await mouseOver(tester, _picture(tester));
      await mouse.down(_picture(tester));

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();

      expect(_isShown(tester), isTrue);
      await mouse.up();
    });

    testWidgets('keeps it while a drag from outside the player is held', (
      tester,
    ) async {
      await _pumpPlayer(tester, _playing());
      final mouse = await tester.startGesture(
        Offset.zero,
        kind: PointerDeviceKind.mouse,
      );
      await mouse.moveTo(_picture(tester));
      await tester.pump();

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();

      expect(_isShown(tester), isTrue);
      await mouse.up();
    });

    testWidgets('onto the open settings menu keeps it', (tester) async {
      await _pumpPlayer(tester, _playing());
      final mouse = await mouseOver(
        tester,
        tester.getCenter(button('Settings')),
      );
      await tester.tap(button('Settings'), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();

      await mouse.moveTo(tester.getCenter(find.text('1.5')));
      await _wait(tester);
      expect(_isShown(tester), isTrue);

      await mouse.moveTo(Offset.zero);
      await _wait(tester);
      expect(_isShown(tester), isTrue);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets("keeps it while the keyboard's focus is on a control", (
      tester,
    ) async {
      await _pumpPlayer(tester, _playing());
      final mouse = await mouseOver(tester, _picture(tester));
      await _key(tester, LogicalKeyboardKey.tab);

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();

      expect(_isShown(tester), isTrue);
    });

    testWidgets('hides the bar after Escape closed the settings menu that a '
        'click opened', (tester) async {
      await _pumpPlayer(tester, _playing());
      final settings = tester.getCenter(button('Settings'));
      final mouse = await mouseOver(tester, settings);
      await tester.tapAt(settings, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      expect(find.text('1.5'), findsOneWidget);

      await _key(tester, LogicalKeyboardKey.escape);
      expect(find.text('1.5'), findsNothing);
      await mouse.moveTo(Offset.zero);
      await _wait(tester);

      expect(_isShown(tester), isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('hides the bar after a click on the scrubber and an arrow key '
        'on it', (tester) async {
      await _pumpPlayer(tester, _playing());
      final track = tester.getCenter(find.byType(MediaScrubber));
      final mouse = await mouseOver(tester, track);
      await tester.tapAt(track, kind: PointerDeviceKind.mouse);
      await _key(tester, LogicalKeyboardKey.arrowRight);

      await mouse.moveTo(Offset.zero);
      await _wait(tester);

      expect(_isShown(tester), isFalse);
    });

    testWidgets('hides the time label with the bar, and the next arrow key '
        'seeks on and brings both back', (tester) async {
      final controller = _playing();
      await _pumpPlayer(tester, controller);
      final label = find.byType(StratumSimpleTooltip);
      final track = tester.getCenter(find.byType(MediaScrubber));
      final mouse = await mouseOver(tester, track);
      await tester.tapAt(track, kind: PointerDeviceKind.mouse);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(label, findsOneWidget);

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(_isShown(tester), isFalse);
      expect(label, findsNothing);

      final before = controller.value.position;
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(controller.value.position - before, const Duration(seconds: 5));
      expect(_isShown(tester), isTrue);
      expect(label, findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('hides the name of a button that Escape gave the focus back '
        'to', (tester) async {
      await _pumpPlayer(tester, _playing());
      final name = find.byType(StratumSimpleTooltip);
      final settings = tester.getCenter(button('Settings'));
      final mouse = await mouseOver(tester, settings);
      await tester.tapAt(settings, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.escape);
      expect(name, findsOneWidget);

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();

      expect(_isShown(tester), isFalse);
      expect(name, findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('keeps the time label of a track that Tab moved the focus to', (
      tester,
    ) async {
      await _pumpPlayer(tester, _playing());
      final mouse = await mouseOver(tester, _picture(tester));
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.tab);

      await mouse.moveTo(Offset.zero);
      await _wait(tester);

      expect(_isShown(tester), isTrue);
      expect(find.byType(StratumSimpleTooltip), findsOneWidget);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('hides the bar after an arrow key in full screen that the '
        'browser then left', (tester) async {
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        fullScreenApp(video(_playing()), navigatorKey: navigator, width: 480),
      );
      final track = tester.getCenter(find.byType(MediaScrubber));
      final mouse = await mouseOver(tester, track);
      await tester.tapAt(track, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      await tester.tap(enterButton, kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.arrowRight);

      // The browser's own key reaches no handler, and pops the route.
      navigator.currentState!.pop();
      await tester.pumpAndSettle();
      await mouse.moveTo(Offset.zero);
      await _wait(tester);

      expect(_isShown(tester), isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('keeps it while an arrow key moved the focus to a control', (
      tester,
    ) async {
      final outside = FocusNode();
      addTearDown(outside.dispose);
      await tester.pumpWidget(
        playerHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              video(_playing(), size: WidgetSize.large),
              TextButton(
                focusNode: outside,
                onPressed: () {},
                child: const Text('Below'),
              ),
            ],
          ),
          width: 480,
        ),
      );
      final mouse = await mouseOver(tester, _picture(tester));
      outside.requestFocus();
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(outside.hasFocus, isFalse);

      await mouse.moveTo(Offset.zero);
      await _wait(tester);

      expect(_isShown(tester), isTrue);
    });

    testWidgets('a finger that lifts hides nothing', (tester) async {
      await _pumpPlayer(tester, _playing());

      await tester.tap(button('Mute'));
      await tester.pumpAndSettle();

      expect(_isShown(tester), isTrue);
    });

    testWidgets('a pen that leaves hides nothing', (tester) async {
      await _pumpPlayer(tester, _playing());
      final pen = await tester.createGesture(kind: PointerDeviceKind.stylus);
      await pen.addPointer(location: Offset.zero);
      addTearDown(pen.removePointer);
      await pen.moveTo(_picture(tester));
      await tester.pumpAndSettle();

      await pen.moveTo(Offset.zero);
      await tester.pumpAndSettle();

      expect(_isShown(tester), isTrue);
    });
  });

  group('the bar on its own', () {
    late VideoControlsVisibility visibility;

    setUp(() => visibility = VideoControlsVisibility());

    /// The bar under a listener of the state, as a viewer's chrome is.
    Widget bar(
      FakeVideoPlaybackController controller, {
      bool isReaderOn = false,
      bool isThere = true,
    }) => playerHost(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(accessibleNavigation: isReaderOn),
          child: ListenableBuilder(
            listenable: visibility,
            builder: (context, _) => SizedBox(
              height: 300,
              child: isThere
                  ? VideoControlsOverlay(
                      controller: controller,
                      visibility: visibility,
                      child: const ColoredBox(
                        key: _barKey,
                        color: Color(0xFF000000),
                        child: SizedBox(height: 50),
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );

    /// Lets the state go, and its timer with it.
    Future<void> leave(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      visibility.dispose();
    }

    testWidgets('a mount on a paused clip tells a listener above after the '
        'frame', (tester) async {
      visibility.toggle();
      await tester.pumpWidget(bar(readyVideo()));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(visibility.isShown, isTrue);
      await leave(tester);
    });

    testWidgets('a paused new controller tells a listener above after the '
        'frame', (tester) async {
      await tester.pumpWidget(bar(_playing()));
      visibility.toggle();
      await tester.pump();

      await tester.pumpWidget(bar(readyVideo()));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(visibility.isShown, isTrue);
      await leave(tester);
    });

    testWidgets('a screen reader that starts tells a listener above after '
        'the frame', (tester) async {
      final controller = _playing();
      await tester.pumpWidget(bar(controller));
      visibility.toggle();
      await tester.pump();

      await tester.pumpWidget(bar(controller, isReaderOn: true));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(visibility.isShown, isTrue);
      await leave(tester);
    });

    testWidgets('a bar that leaves lets go of all it held', (tester) async {
      final controller = readyVideo();
      await tester.pumpWidget(bar(controller));
      final press = await tester.startGesture(
        tester.getCenter(find.byKey(_barKey)),
      );
      await tester.pumpWidget(bar(controller, isThere: false));
      await tester.pump(_rest);

      expect(visibility.isShown, isFalse);
      await press.up();
      await leave(tester);
    });

    testWidgets('a bar that left hears no key', (tester) async {
      final controller = readyVideo();
      await tester.pumpWidget(bar(controller));
      await tester.pumpWidget(bar(controller, isThere: false));

      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);

      expect(tester.takeException(), isNull);
      await leave(tester);
    });
  });
}
