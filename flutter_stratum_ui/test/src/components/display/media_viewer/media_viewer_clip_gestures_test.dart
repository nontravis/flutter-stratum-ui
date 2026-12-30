import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_source.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_time_text.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_volume_slider.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_controls.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../media/fake_picture.dart';
import 'media_viewer_clip_host.dart';

/// A point of the clip under no control.
const _onClip = Offset(400, 250);

void main() {
  late FakePlaybackFactory factory;
  setUp(() => factory = FakePlaybackFactory());

  List<MediaViewerItem> clipFirst(ReadyPicture poster) => [
    MediaViewerItem.video(poster, source: clipSource),
    MediaViewerItem.image(poster),
  ];

  testWidgets('a finger tap turns the chrome and the controls as one, and '
      'playback goes on', (tester) async {
    final video = await openPlaying(
      tester,
      factory,
      clipFirst(await readyPicture(tester)),
    );
    video.commands.clear();
    expectBoth(tester, shown: true);

    for (final shown in [false, true, false]) {
      await tester.tapAt(_onClip);
      await settleClips(tester);
      expectBoth(tester, shown: shown);
    }
    expect(video.commands, isEmpty);
    expect(video.value.isPlaying, isTrue);
  });

  testWidgets('a click pauses and plays the clip at once, and shows the chrome '
      'with the controls', (tester) async {
    final video = await openPlaying(
      tester,
      factory,
      clipFirst(await readyPicture(tester)),
    );
    video.commands.clear();
    await tester.tapAt(_onClip);
    await settleClips(tester);
    expectBoth(tester, shown: false);

    for (final isPlaying in [false, true]) {
      await tester.tapAt(_onClip, kind: PointerDeviceKind.mouse);
      expect(video.value.isPlaying, isPlaying);
      await settleClips(tester);
      expectBoth(tester, shown: true);
    }
    expect(video.commands, ['pause', 'play']);
  });

  testWidgets('a click brings back a chrome that a tap hid on a paused clip', (
    tester,
  ) async {
    final video = await openPlaying(
      tester,
      factory,
      clipFirst(await readyPicture(tester)),
    );
    await video.pause();
    await tester.pump();
    await tester.tapAt(_onClip);
    await settleClips(tester);
    expect(isChromeShown(tester), isFalse);

    await tester.tapAt(_onClip, kind: PointerDeviceKind.mouse);
    await settleClips(tester);
    expect(video.value.isPlaying, isTrue);
    expectBoth(tester, shown: true);
  });

  testWidgets('a click beside the badge starts the clip', (tester) async {
    await openClips(
      tester,
      clipFirst(await readyPicture(tester)),
      factory: factory,
    );

    await tester.tapAt(_onClip, kind: PointerDeviceKind.mouse);
    await settleClips(tester);

    expect(factory.videos.single.value.isPlaying, isTrue);
    expect(isChromeShown(tester), isTrue);
  });

  testWidgets('a click on a clip that failed does nothing to it', (
    tester,
  ) async {
    final video = await openPlaying(
      tester,
      factory,
      clipFirst(await readyPicture(tester)),
    );
    video.value = video.value.copyWith(
      phase: MediaPlaybackPhase.failed,
      failure: const MediaPlaybackFailure(canRetry: true),
      isPlaying: false,
    );
    await settleClips(tester);
    video.commands.clear();

    await tester.tapAt(_onClip, kind: PointerDeviceKind.mouse);
    await settleClips(tester);

    expect(video.commands, isEmpty);
    expectBoth(tester, shown: true);
  });

  testWidgets('a click on a clip that failed shows a chrome that was '
      'hidden', (tester) async {
    final video = await openPlaying(
      tester,
      factory,
      clipFirst(await readyPicture(tester)),
    );
    video.value = video.value.copyWith(
      phase: MediaPlaybackPhase.failed,
      failure: const MediaPlaybackFailure(canRetry: true),
      isPlaying: false,
    );
    await settleClips(tester);
    await tester.tapAt(_onClip);
    await settleClips(tester);
    expect(isChromeShown(tester), isFalse);

    await tester.tapAt(_onClip, kind: PointerDeviceKind.mouse);
    await settleClips(tester);

    expect(isChromeShown(tester), isTrue);
  });

  testWidgets('a double click zooms the clip, which goes on as it was', (
    tester,
  ) async {
    final video = await openPlaying(
      tester,
      factory,
      clipFirst(await readyPicture(tester)),
    );
    for (final value in [
      video.value,
      video.value.copyWith(isPlaying: false),
      video.value.copyWith(
        isPlaying: false,
        isEnded: true,
        position: video.value.duration!,
      ),
    ]) {
      video.value = value;
      await settleClips(tester);
      viewerOf(tester).zoom.reset(animate: false);
      for (var click = 0; click < 2; click++) {
        await tester.tapAt(_onClip, kind: PointerDeviceKind.mouse);
        await tester.pump(const Duration(milliseconds: 60));
      }
      await settleClips(tester);

      expect(viewerOf(tester).zoom.scale, 3, reason: '$value');
      expect(video.value.isPlaying, value.isPlaying, reason: '$value');
      expect(video.value.position, value.position, reason: '$value');
      expectBoth(tester, shown: true, reason: '$value');
    }
  });

  testWidgets('a click on a picture or a sound turns the chrome', (
    tester,
  ) async {
    await openClips(tester, [
      MediaViewerItem.image(await readyPicture(tester)),
      const MediaViewerItem.file(
        MediaViewerFile.path('/files/a.mp3', name: 'a.mp3'),
      ),
    ], factory: factory);
    for (final item in ['picture', 'sound']) {
      for (final shown in [false, true]) {
        await tester.tapAt(
          const Offset(100, 250),
          kind: PointerDeviceKind.mouse,
        );
        await settleClips(tester);
        expect(isChromeShown(tester), shown, reason: item);
      }
      if (item == 'picture') await pageBy(tester, 'Next');
    }
    expect(factory.calls, 0);
  });

  for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
    testWidgets('pointer and drag: a drag on the scrubber seeks and never '
        'pages or closes: ${kind.name}', (tester) async {
      for (final by in const [Offset(-12, 5), Offset(-120, 0)]) {
        final poster = await readyPicture(tester);
        final video = await openPlaying(
          tester,
          factory = FakePlaybackFactory(),
          clipFirst(poster),
        );
        final start = tester.getCenter(find.byType(MediaScrubber));
        final gesture = await tester.startGesture(start, kind: kind);
        for (var i = 0; i < 12; i++) {
          await gesture.moveBy(by);
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(viewerOf(tester).index, 0, reason: '$by');
        await gesture.up();
        await settleClips(tester);

        expect(
          video.commands.where((command) => command.startsWith('seek')),
          hasLength(1),
          reason: '$by',
        );
        expect(viewerOf(tester).index, 0, reason: '$by');
        expect(video.value.isPlaying, isTrue, reason: '$by');
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('pointer and drag: a drag on the clip pages, and a drag down '
        'closes: ${kind.name}', (tester) async {
      final poster = await readyPicture(tester);
      final video = await openPlaying(tester, factory, clipFirst(poster));

      Future<void> drag(Offset by) async {
        final gesture = await tester.startGesture(_onClip, kind: kind);
        for (var i = 0; i < 10; i++) {
          await gesture.moveBy(by);
          await tester.pump(const Duration(milliseconds: 16));
        }
        await gesture.up();
        await settleClips(tester);
      }

      await drag(const Offset(-40, 0));
      expect(viewerOf(tester).index, 1);
      expect(video.isDisposed, isTrue);

      await drag(const Offset(40, 0));
      expect(viewerOf(tester).index, 0);
      await drag(const Offset(0, 40));
      expect(find.byType(MediaViewer), findsNothing);
    });
  }

  for (final kind in [
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.stylus,
  ]) {
    /// Drags by [by] from the middle of [track], far enough for any slop.
    Future<void> dragTrack(WidgetTester tester, Finder track, Offset by) async {
      final gesture = await tester.startGesture(
        tester.getCenter(track),
        kind: kind,
      );
      final steps = (150 / by.distance).ceil();
      for (var i = 0; i < steps; i++) {
        await gesture.moveBy(by);
        await tester.pump(const Duration(milliseconds: 16));
      }
      await gesture.up();
      await settleClips(tester);
    }

    for (final by in const [
      Offset(0, 3),
      Offset(1, 6),
      Offset(0, 40),
      Offset(0, -40),
      Offset(5, 5),
    ]) {
      testWidgets('pointer and drag: a drag across the scrubber seeks by its '
          'way along it, and closes nothing: ${kind.name}, $by', (
        tester,
      ) async {
        final poster = await readyPicture(tester);
        final video = await openPlaying(tester, factory, clipFirst(poster));
        final track = find.byType(MediaScrubber);
        final width = tester.getSize(track).width;
        await dragTrack(tester, track, by);

        expect(viewerOf(tester).index, 0);
        final seeks = video.commands.where((it) => it.startsWith('seek'));
        expect(seeks, hasLength(1));
        final way = by.dx * (150 / by.distance).ceil();
        expect(
          video.value.position.inMilliseconds,
          moreOrLessEquals(60000 * (0.5 + way / width), epsilon: 1200),
        );
      });

      testWidgets("pointer and drag: a drag across a sound's scrubber closes "
          'nothing: ${kind.name}, $by', (tester) async {
        await openClips(tester, const [
          MediaViewerItem.file(
            MediaViewerFile.path('/files/a.mp3', name: 'a.mp3'),
          ),
        ], factory: factory);
        await tester.tap(iconButton('Play'));
        await settleClips(tester);
        final sound = factory.sounds.single;
        sound.value = sound.value.copyWith(
          duration: const Duration(seconds: 60),
        );
        await tester.pump();
        await dragTrack(tester, find.byType(MediaScrubber), by);

        expect(find.byType(MediaViewer), findsOneWidget);
        expect(
          sound.commands.where((it) => it.startsWith('seek')),
          hasLength(1),
        );
      });
    }

    for (final by in const [Offset(3, 0), Offset(-40, 0), Offset(5, 5)]) {
      testWidgets(
        'pointer and drag: a drag across the volume slider sets the volume, '
        'and pages or closes nothing: ${kind.name}, $by',
        (tester) async {
          final poster = await readyPicture(tester);
          final video = await openPlaying(tester, factory, clipFirst(poster));
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          addTearDown(mouse.removePointer);
          await mouse.addPointer(
            location: tester.getCenter(iconButton('Mute')),
          );
          await settleClips(tester);
          final track = find.byType(MediaVolumeSlider);
          expect(track, findsOneWidget);
          await dragTrack(tester, track, by);

          expect(viewerOf(tester).index, 0);
          expect(
            video.value.volume,
            by.dy == 0 ? moreOrLessEquals(0.5, epsilon: 0.03) : lessThan(0.3),
          );
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    }
  }

  final liveSource = MediaSource.network(
    Uri.parse('https://a.test/live.m3u8'),
    isLive: true,
  );

  // A scrubber that takes no input still keeps the drags that start on it.
  for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
    /// Drags from the middle of the scrubber, down and then to the left, and
    /// expects the viewer to stay on its first item.
    Future<void> expectKept(WidgetTester tester, String reason) async {
      for (final by in const [Offset(0, 40), Offset(-40, 0)]) {
        final gesture = await tester.startGesture(
          tester.getCenter(find.byType(MediaScrubber)),
          kind: kind,
        );
        for (var i = 0; i < 10; i++) {
          await gesture.moveBy(by);
          await tester.pump(const Duration(milliseconds: 16));
        }
        await gesture.up();
        await settleClips(tester);

        expect(find.byType(MediaViewer), findsOneWidget, reason: '$reason $by');
        expect(viewerOf(tester).index, 0, reason: '$reason $by');
      }
    }

    for (final isLive in [true, false]) {
      final name = isLive ? 'a live' : 'a no-length';

      testWidgets('pointer and drag: a drag from the empty rail of $name video '
          'pages and closes nothing: ${kind.name}', (tester) async {
        final poster = await readyPicture(tester);
        final video = await openPlaying(tester, factory, [
          MediaViewerItem.video(
            poster,
            source: isLive ? liveSource : clipSource,
          ),
          MediaViewerItem.image(poster),
        ]);
        video.value = video.value.copyWith(duration: null);
        await settleClips(tester);

        await expectKept(tester, name);

        expect(video.commands.where((it) => it.startsWith('seek')), isEmpty);
      });

      testWidgets('pointer and drag: a drag from the empty rail of $name sound '
          'pages and closes nothing: ${kind.name}', (tester) async {
        final poster = await readyPicture(tester);
        await openClips(tester, [
          MediaViewerItem.file(
            const MediaViewerFile.path('/files/a.mp3', name: 'a.mp3'),
            source: isLive ? liveSource : null,
          ),
          MediaViewerItem.image(poster),
        ], factory: factory);
        // Not loaded yet: it has no length before its first play.
        await expectKept(tester, '$name, not loaded');
        await tester.tap(iconButton('Play'));
        await settleClips(tester);

        await expectKept(tester, '$name, loaded');

        expect(
          factory.sounds.single.commands.where((it) => it.startsWith('seek')),
          isEmpty,
        );
      });
    }
  }

  testWidgets('screen reader: a live sound reads as live before its first '
      'play, and its rail does not move as it starts', (tester) async {
    final semantics = tester.ensureSemantics();
    final poster = await readyPicture(tester);
    await openClips(tester, [
      MediaViewerItem.image(poster),
      MediaViewerItem.file(
        const MediaViewerFile.path('/files/a.mp3', name: 'a.mp3'),
        source: liveSource,
      ),
    ], factory: factory);

    void expectLive(String reason) {
      expect(find.byType(MediaTimeText), findsNothing, reason: reason);
      expect(nodesNamed(tester, 'Playback position'), isEmpty, reason: reason);
    }

    // While it is swiped in, before the viewer takes it for the one in view.
    final swipe = await tester.startGesture(_onClip);
    for (var i = 0; i < 5; i++) {
      await swipe.moveBy(const Offset(-40, 0));
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(find.byType(MediaScrubber), findsOneWidget);
    expectLive('on the way in');
    await swipe.moveBy(const Offset(-400, 0));
    await swipe.up();
    await settleClips(tester);
    expectLive('before the first play');
    final rail = tester.getRect(find.byType(MediaScrubber));

    await tester.tap(iconButton('Play'));
    await settleClips(tester);

    expectLive('playing');
    expect(tester.getRect(find.byType(MediaScrubber)), rail);
    semantics.dispose();
  });

  // A second finger that lands on the scrubber is the scrubber's too.
  for (final isVideo in [true, false]) {
    for (final firstDrags in [false, true]) {
      for (final by in const [Offset(0, 40), Offset(-40, 0)]) {
        testWidgets('pointer and drag: a later finger on the scrubber neither '
            'closes nor pages: ${isVideo ? 'video' : 'sound'}, $by, '
            '${firstDrags ? 'during' : 'before'} the first drag', (
          tester,
        ) async {
          final poster = await readyPicture(tester);
          if (isVideo) {
            await openPlaying(tester, factory, clipFirst(poster));
          } else {
            await openClips(tester, [
              const MediaViewerItem.file(
                MediaViewerFile.path('/files/a.mp3', name: 'a.mp3'),
              ),
              MediaViewerItem.image(poster),
            ], factory: factory);
            await tester.tap(iconButton('Play'));
            await settleClips(tester);
          }
          final middle = tester.getCenter(find.byType(MediaScrubber));
          final first = await tester.startGesture(middle);
          if (firstDrags) {
            for (var i = 0; i < 3; i++) {
              await first.moveBy(const Offset(12, 0));
              await tester.pump(const Duration(milliseconds: 16));
            }
          }
          final second = await tester.startGesture(
            middle - const Offset(30, 0),
          );
          for (var i = 0; i < 10; i++) {
            await second.moveBy(by);
            await tester.pump(const Duration(milliseconds: 16));
          }
          await second.up();
          await first.up();
          await settleClips(tester);

          expect(find.byType(MediaViewer), findsOneWidget);
          expect(viewerOf(tester).index, 0);
        });
      }
    }
  }

  testWidgets('a double tap and a pinch zoom the picture and leave the '
      'controls their size', (tester) async {
    final poster = await readyPicture(tester);
    await openPlaying(tester, factory, clipFirst(poster));
    final bar = tester.getRect(find.byType(VideoPlayerControls));
    final zoom = viewerOf(tester).zoom;

    await tester.tapAt(_onClip);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tapAt(_onClip);
    await settleClips(tester);
    expect(zoom.scale, 3);
    expect(tester.getRect(find.byType(VideoPlayerControls)), bar);
    expectBoth(tester, shown: true);

    zoom.reset(animate: false);
    await tester.pump();
    final left = await tester.startGesture(_onClip - const Offset(40, 0));
    final right = await tester.startGesture(_onClip + const Offset(40, 0));
    for (var i = 0; i < 5; i++) {
      await left.moveBy(const Offset(-10, 0));
      await right.moveBy(const Offset(10, 0));
      await tester.pump();
    }
    await left.up();
    await right.up();
    await settleClips(tester);
    expect(zoom.scale, greaterThan(1));
    expect(tester.getRect(find.byType(VideoPlayerControls)), bar);
  });
}
