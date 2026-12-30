import 'dart:async' show Completer;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderAnimatedOpacity;
import 'package:flutter/services.dart' show LogicalKeyboardKey, SystemChannels;
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_cue.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_track.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_controls.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_top_bar.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/media_playback/fake_playback_controller.dart';
import 'media_viewer_clip_host.dart';

const _sound = MediaViewerFile.path('/files/a.mp3', name: 'a.mp3');
const _rest = Duration(seconds: 3);
const _onClip = Offset(400, 250);

void main() {
  late FakePlaybackFactory factory;
  setUp(() => factory = FakePlaybackFactory());

  /// A clip, then a picture, with the clip playing.
  Future<FakeVideoPlaybackController> play(
    WidgetTester tester, {
    Size window = const Size(800, 844),
  }) async {
    final poster = await readyPicture(tester);
    return openPlaying(tester, factory, [
      MediaViewerItem.video(poster, source: clipSource),
      MediaViewerItem.image(poster),
    ], window: window);
  }

  /// How strong the part of [type] paints, through every fade around it.
  double opacityOf(WidgetTester tester, Type type) {
    var opacity = 1.0;
    for (
      RenderObject? node = tester.renderObject(find.byType(type));
      node != null;
      node = node.parent
    ) {
      if (node is RenderAnimatedOpacity) opacity *= node.opacity.value;
    }
    return opacity;
  }

  Future<void> rest(WidgetTester tester) async {
    await tester.pump(_rest);
    await settleClips(tester);
  }

  /// Rests longer than any timer, and expects neither to hide.
  Future<void> expectHeld(WidgetTester tester, {String? reason}) async {
    for (var i = 0; i < 4; i++) {
      await rest(tester);
      expectBoth(tester, shown: true, reason: reason);
    }
  }

  testWidgets('the chrome and the controls go together after 3 s, and a move, '
      'a key, or a tap brings both back', (tester) async {
    await play(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: _onClip);
    var x = 0.0;
    for (final (what, use) in <(String, Future<void> Function())>[
      ('a move', () => mouse.moveTo(_onClip + Offset(x += 5, 0))),
      ('a key', () => tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft)),
      ('a tap', () => tester.tapAt(_onClip)),
    ]) {
      await rest(tester);
      expectBoth(tester, shown: false, reason: what);

      await use();
      await settleClips(tester);
      expectBoth(tester, shown: true, reason: what);
      await tester.pump(const Duration(seconds: 2));
      expectBoth(tester, shown: true, reason: what);
    }
  });

  testWidgets('a mouse that leaves the window hides both at once', (
    tester,
  ) async {
    await play(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: _onClip);
    await mouse.moveTo(const Offset(410, 250));
    await tester.pump();
    // The top bar is part of the viewer, whose page fills the window.
    await mouse.moveTo(tester.getCenter(find.byType(MediaViewerTopBar)));
    await tester.pump();
    expectBoth(tester, shown: true);

    await mouse.moveTo(const Offset(-10, -10));
    await tester.pump();
    expectBoth(tester, shown: false);
  });

  testWidgets('focus that Escape gives back to a clicked button holds neither '
      'once the mouse is gone', (tester) async {
    await play(tester, window: const Size(390, 844));
    final more = tester.getCenter(iconButton('More'));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: more);
    await mouse.down(more);
    await mouse.up();
    await settleClips(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await settleClips(tester);
    expect(
      FocusManager.instance.primaryFocus!.context!
          .findAncestorWidgetOfExactType<MediaViewerTopBar>(),
      isNotNull,
    );
    expectBoth(tester, shown: true);

    await mouse.moveTo(const Offset(-10, -10));
    await tester.pump();
    expectBoth(tester, shown: false);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  for (final onTrack in [true, false]) {
    testWidgets('no label stays over the clip once the mouse is gone: '
        '${onTrack ? 'the time track' : 'the More button'}', (tester) async {
      await play(tester, window: const Size(390, 844));
      final label = find.byType(StratumSimpleTooltip);
      final control = tester.getCenter(
        onTrack ? find.byType(MediaScrubber) : iconButton('More'),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: control);
      await mouse.down(control);
      await mouse.up();
      await settleClips(tester);
      await tester.sendKeyEvent(
        onTrack ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.escape,
      );
      await settleClips(tester);
      expect(label, findsOneWidget);

      await mouse.moveTo(const Offset(-10, -10));
      await settleClips(tester);

      expectBoth(tester, shown: false);
      expect(label, findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  testWidgets('a finger that drags over the clip is a use, and a tap late in '
      'the rest hides both', (tester) async {
    await play(tester);
    viewerOf(tester).zoom.zoomBy(3, _onClip);
    await rest(tester);
    final finger = await tester.startGesture(_onClip);
    await finger.moveBy(const Offset(10, 0));
    await tester.pump();
    expectBoth(tester, shown: false);
    await finger.moveBy(const Offset(30, 0));
    await tester.pump();
    expectBoth(tester, shown: true);
    await finger.up();

    await finger.removePointer();
    await tester.pump(const Duration(milliseconds: 2900));
    expectBoth(tester, shown: true);
    await tester.tapAt(_onClip);
    await settleClips(tester);
    expectBoth(tester, shown: false);
  });

  testWidgets('a press that stays down on the chrome holds both', (
    tester,
  ) async {
    await play(tester);
    final finger = await tester.startGesture(
      tester.getCenter(iconButton('Zoom in')),
    );
    await expectHeld(tester);
    await finger.up();
    await rest(tester);
    expectBoth(tester, shown: false);
  });

  group('holds both:', () {
    testWidgets('keyboard and focus: focus on a chrome button', (tester) async {
      await play(tester);
      await rest(tester);
      // The first stop is the back button.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      while (FocusManager.instance.primaryFocus!.context!
              .findAncestorWidgetOfExactType<MediaViewerTopBar>() ==
          null) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      await expectHeld(tester);

      // A tap leaves the focus no ring, so it moves to the item and lets go.
      await tester.tapAt(_onClip);
      await settleClips(tester);
      expectBoth(tester, shown: false);
      expectItemFocused();
    });

    testWidgets('a mouse that rests on a side button', (tester) async {
      await play(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: _onClip);
      await mouse.moveTo(_onClip + const Offset(5, 0));
      await settleClips(tester);
      await mouse.moveTo(tester.getCenter(iconButton('Next')));
      await expectHeld(tester);

      await mouse.moveTo(_onClip);
      await settleClips(tester);
      await rest(tester);
      expectBoth(tester, shown: false, reason: 'off the button');
    });

    testWidgets('a mouse that rested on a side button before the clip began '
        'to play', (tester) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [
        MediaViewerItem.video(poster, source: clipSource),
        MediaViewerItem.image(poster),
      ], factory: factory);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: _onClip);
      await mouse.moveTo(_onClip + const Offset(5, 0));
      await settleClips(tester);
      await mouse.moveTo(tester.getCenter(iconButton('Next')));
      await settleClips(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await settleClips(tester);
      await moveOn(tester, factory.videos.single);

      await expectHeld(tester);
    });

    testWidgets('an open settings menu and an open More menu', (tester) async {
      await play(tester, window: const Size(390, 844));
      for (final menu in ['Settings', 'More']) {
        await tester.tap(iconButton(menu));
        await settleClips(tester);
        await expectHeld(tester, reason: menu);

        await tester.tapAt(const Offset(20, 300));
        await settleClips(tester);
        await rest(tester);
        expectBoth(tester, shown: false, reason: menu);
        await tester.tapAt(const Offset(200, 300));
        await settleClips(tester);
      }
    });

    testWidgets('a More menu that was open as the clip began to move', (
      tester,
    ) async {
      final poster = await readyPicture(tester);
      await openClips(
        tester,
        [MediaViewerItem.video(poster, source: clipSource)],
        factory: factory,
        actions: [
          for (final name in ['A', 'B', 'C'])
            MediaViewerAction(
              icon: PhosphorIconsRegular.heart,
              label: name,
              onPressed: (_) {},
            ),
        ],
      );
      await pressBadge(tester);
      await tester.tap(iconButton('More'));
      await settleClips(tester);
      await moveOn(tester, factory.videos.single);
      await expectHeld(tester);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('a paused, loading, failed, or ended clip, which brings a '
        'hidden pair back', (tester) async {
      final video = await play(tester);
      final playing = video.value;
      for (final (what, value) in [
        ('paused', playing.copyWith(isPlaying: false)),
        (
          'loading',
          playing.copyWith(phase: MediaPlaybackPhase.loading, isPlaying: false),
        ),
        (
          'failed',
          playing.copyWith(
            phase: MediaPlaybackPhase.failed,
            failure: const MediaPlaybackFailure(canRetry: true),
            isPlaying: false,
          ),
        ),
        ('ended', playing.copyWith(isPlaying: false, isEnded: true)),
      ]) {
        await rest(tester);
        expectBoth(tester, shown: false, reason: what);
        video.value = value;
        await settleClips(tester);
        await expectHeld(tester, reason: what);
        video.value = playing;
        await settleClips(tester);
      }
    });

    testWidgets('a stall that shows its spinner', (tester) async {
      final video = await play(tester);
      video.value = video.value.copyWith(isBuffering: true);
      await settleClips(tester);
      await expectHeld(tester);
    });

    testWidgets('screen reader: one that runs', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(accessibleNavigation: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await play(tester);
      await expectHeld(tester);
      await tester.tapAt(_onClip);
      await settleClips(tester);
      expectBoth(tester, shown: true);
    });
  });

  testWidgets('a tap on a paused clip hides the chrome and the bar, and play '
      'brings both back', (tester) async {
    final video = await play(tester);
    await video.pause();
    await tester.pump();
    await tester.tapAt(_onClip);
    await settleClips(tester);
    expect(isChromeShown(tester), isFalse);
    expect(iconButton('Play').hitTestable(), findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await settleClips(tester);
    expect(video.value.isPlaying, isTrue);
    expectBoth(tester, shown: true);
    await rest(tester);
    expectBoth(tester, shown: false);
  });

  testWidgets('a tap that hides the bar of a paused clip brings its caption '
      'down', (tester) async {
    final video = await play(tester);
    video.setCaption(
      const MediaCaptionTrack(
        language: Locale('en'),
        label: 'English',
        cues: [
          MediaCaptionCue(
            start: Duration.zero,
            end: Duration(seconds: 60),
            text: 'Waves',
          ),
        ],
      ),
    );
    await video.pause();
    await settleClips(tester);
    final caption = find.text('Waves');
    final over = tester.getRect(caption).bottom;
    final bar = tester.getRect(find.byType(VideoPlayerControls));
    expect(over, lessThanOrEqualTo(bar.top));

    await tester.tapAt(_onClip);
    await settleClips(tester);
    expect(tester.getRect(caption).bottom - over, moreOrLessEquals(bar.height));
    await tester.tapAt(_onClip);
    await settleClips(tester);
    expect(tester.getRect(caption).bottom, over);
  });

  testWidgets('the bar fades in step with the chrome', (tester) async {
    await play(tester);
    await tester.tapAt(_onClip);
    var between = 0;
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      final chrome = opacityOf(tester, MediaViewerTopBar);
      final bar = opacityOf(tester, VideoPlayerControls);
      expect(bar, moreOrLessEquals(chrome, epsilon: 0.001));
      if (bar > 0 && bar < 1) between++;
    }
    expect(between, greaterThan(3));
    expectBoth(tester, shown: false);
  });

  testWidgets('focus that code moves onto a chrome button brings both back', (
    tester,
  ) async {
    await play(tester);
    await rest(tester);
    expectBoth(tester, shown: false);
    Focus.of(
      tester.element(
        find.descendant(of: iconButton('Zoom in'), matching: find.byType(Icon)),
      ),
    ).requestFocus();
    await tester.pump();
    expectBoth(tester, shown: true);
  });

  testWidgets('a key in a route over the viewer brings nothing back', (
    tester,
  ) async {
    await play(tester);
    Navigator.of(tester.element(find.byType(MediaViewer))).push(
      PageRouteBuilder<void>(
        opaque: false,
        pageBuilder: (_, _, _) =>
            const Focus(autofocus: true, child: SizedBox.expand()),
      ),
    );
    await settleClips(tester);
    await rest(tester);
    expectBoth(tester, shown: false);

    await tester.sendKeyEvent(LogicalKeyboardKey.shiftLeft);
    await settleClips(tester);
    expectBoth(tester, shown: false);
  });

  testWidgets('an audio item starts no timer, and a hidden chrome leaves its '
      'own parts in place', (tester) async {
    await openClips(tester, const [
      MediaViewerItem.file(_sound),
    ], factory: factory);
    await tester.tap(iconButton('Play'));
    await settleClips(tester);
    expect(factory.sounds.single.value.isPlaying, isTrue);
    for (var i = 0; i < 4; i++) {
      await rest(tester);
    }
    expect(isChromeShown(tester), isTrue);

    final player = find.byType(StratumInlineAudioPlayer);
    final places = [
      tester.getRect(player),
      tester.getRect(find.byType(MediaViewerFileMark).first),
    ];
    await tester.tapAt(const Offset(100, 250));
    await settleClips(tester);
    expect(isChromeShown(tester), isFalse);
    expect([
      tester.getRect(player),
      tester.getRect(find.byType(MediaViewerFileMark).first),
    ], places);
    expect(iconButton('Pause').hitTestable(), findsOneWidget);
  });

  testWidgets('a picture beside a playing clip starts no timer after paging', (
    tester,
  ) async {
    await play(tester);
    await tester.pump(const Duration(seconds: 2));
    await pageBy(tester, 'Next');
    expect(viewerOf(tester).index, 1);
    for (var i = 0; i < 4; i++) {
      await rest(tester);
      expect(isChromeShown(tester), isTrue);
    }
  });

  testWidgets('a picture jumped to from a playing clip starts no timer, and a '
      'tap turns its chrome', (tester) async {
    await play(tester);
    viewerOf(tester).showItem(1);
    await settleClips(tester);
    for (var i = 0; i < 4; i++) {
      await rest(tester);
      expect(isChromeShown(tester), isTrue);
    }
    await tester.tapAt(_onClip);
    await settleClips(tester);
    expect(isChromeShown(tester), isFalse);
  });

  testWidgets('a close with the chrome hidden does not bring it back', (
    tester,
  ) async {
    await play(tester);
    await rest(tester);
    Navigator.of(tester.element(find.byType(MediaViewer))).pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));

    expect(isChromeShown(tester), isFalse);
    await settleClips(tester);
    expect(tester.takeException(), isNull);
  });

  for (final isReduced in [false, true]) {
    testWidgets('reduced motion: both go at once, and fade without it: '
        '${isReduced ? 'reduced' : 'full'}', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: isReduced);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await play(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: _onClip);
      await tester.pump();
      await mouse.moveTo(const Offset(-10, -10));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 1));

      for (final part in [MediaViewerTopBar, VideoPlayerControls]) {
        expect(
          opacityOf(tester, part),
          isReduced ? 0 : greaterThan(0.9),
          reason: '$part',
        );
      }
    });
  }

  testWidgets('on a phone the status bar goes and comes with them', (
    tester,
  ) async {
    final overlays = <List<Object?>>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemChrome.setEnabledSystemUIOverlays') {
          overlays.add(call.arguments as List<Object?>);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await play(tester, window: const Size(390, 844));
    await rest(tester);
    expect(overlays.last, ['SystemUiOverlay.bottom']);

    await tester.tapAt(const Offset(200, 300));
    await settleClips(tester);
    expect(overlays.last, contains('SystemUiOverlay.top'));
  });

  testWidgets('a load part way with the play still asked holds both', (
    tester,
  ) async {
    final video = await play(tester);
    video.loadGate = Completer<void>();
    video.value = video.value.copyWith(phase: MediaPlaybackPhase.loading);
    await settleClips(tester);
    await expectHeld(tester);
  });
}
