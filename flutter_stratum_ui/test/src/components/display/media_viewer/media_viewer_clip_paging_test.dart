import 'package:flutter/gestures.dart'
    show
        PointerDeviceKind,
        PointerPanZoomEndEvent,
        PointerPanZoomStartEvent,
        PointerPanZoomUpdateEvent,
        PointerScrollEvent;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_volume_slider.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_controls.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_clip_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/media_playback/fake_playback_controller.dart';
import '../media/fake_picture.dart';
import 'media_viewer_clip_host.dart';

/// A point of the clip under no control.
const _onClip = Offset(400, 250);
const _frame = Duration(milliseconds: 16);

const _sound = MediaViewerItem.file(
  MediaViewerFile.path('/files/a.mp3', name: 'a.mp3'),
);

MediaViewerItem _video(ReadyPicture poster) =>
    MediaViewerItem.video(poster, source: clipSource);

/// One quick flick of a finger to the next item, or back.
Future<void> _flick(WidgetTester tester, {bool isBack = false}) async {
  final finger = await tester.startGesture(_onClip);
  for (var i = 0; i < 6; i++) {
    await finger.moveBy(Offset(isBack ? 50 : -50, 0));
    await tester.pump(_frame);
  }
  await finger.up();
  await tester.pump(_frame);
}

Iterable<String> _named(List<String> commands, String command) =>
    commands.where((it) => it.startsWith(command));

/// The node that takes the focus in [control].
FocusNode _focusNodeOf(WidgetTester tester, Finder control) {
  final box = tester.element(control);
  return FocusManager.instance.rootScope.descendants.firstWhere((node) {
    if (!node.canRequestFocus || node is FocusScopeNode) return false;
    var isInside = node.context == box;
    node.context?.visitAncestorElements((element) {
      isInside = isInside || element == box;
      return !isInside;
    });
    return isInside;
  });
}

void main() {
  late FakePlaybackFactory factory;
  setUp(() => factory = FakePlaybackFactory());

  group('the item at rest owns the clip', () {
    testWidgets('a page the finger only passes neither stops the clip nor '
        'takes its bar', (tester) async {
      final poster = await readyPicture(tester);
      final video = await openPlaying(tester, factory, [
        _video(poster),
        _video(poster),
      ]);
      video.commands.clear();

      final finger = await tester.startGesture(_onClip);
      for (final dx in const [-50.0, 50.0]) {
        for (var i = 0; i < 10; i++) {
          await finger.moveBy(Offset(dx, 0));
          await tester.pump(_frame);
        }
      }
      await tester.pump(const Duration(milliseconds: 300));
      await finger.up();
      await settleClips(tester);

      expect(viewerOf(tester).index, 0);
      expect(video.commands, isEmpty);
      expect(video.value.isPlaying, isTrue);
      expect(find.byType(VideoPlayerControls), findsOneWidget);
    });

    testWidgets('a swipe stops the clip as the finger lifts, its bar goes as '
        'the counter names the next item, and the rest disposes of it', (
      tester,
    ) async {
      final poster = await readyPicture(tester);
      final video = await openPlaying(tester, factory, [
        _video(poster),
        MediaViewerItem.image(poster),
        MediaViewerItem.image(poster),
      ]);

      await _flick(tester);

      expect(viewerOf(tester).index, 0, reason: 'the pager still moves');
      expect(find.text('2 of 3'), findsOneWidget);
      expect(video.value.isPlaying, isFalse);
      expect(video.isDisposed, isFalse);
      expect(find.byType(VideoPlayerControls), findsNothing);

      await settleClips(tester);
      expect(viewerOf(tester).index, 1);
      expect(video.isDisposed, isTrue);
    });

    testWidgets('quick flicks over three clips make one controller, which '
        'stays silent', (tester) async {
      final poster = await readyPicture(tester);
      final video = await openPlaying(tester, factory, [
        _video(poster),
        _video(poster),
        _sound,
        _video(poster),
      ]);
      final plays = _named(video.commands, 'play').length;

      for (var i = 0; i < 3; i++) {
        await _flick(tester);
        expect(video.value.isPlaying, isFalse, reason: 'after flick $i');
      }
      await settleClips(tester);

      expect(viewerOf(tester).index, 3);
      expect(factory.all, [video]);
      expect(_named(video.commands, 'play'), hasLength(plays));
      expect(video.isDisposed, isTrue);
    });

    testWidgets('a flick back before the pager rests keeps the clip where it '
        'stopped, with its bar', (tester) async {
      final poster = await readyPicture(tester);
      final video = await openPlaying(tester, factory, [
        _video(poster),
        MediaViewerItem.image(poster),
      ]);

      await _flick(tester);
      await _flick(tester, isBack: true);
      await settleClips(tester);

      expect(viewerOf(tester).index, 0);
      expect(factory.all, [video]);
      expect(video.isDisposed, isFalse);
      expect(video.value.isPlaying, isFalse);
      expect(find.byType(VideoPlayerControls), findsOneWidget);
    });

    for (final hasPlayed in [true, false]) {
      testWidgets('keyboard and focus: K, pressed while the counter names the '
          'next item, starts no clip that '
          '${hasPlayed ? 'played' : 'never played'}', (tester) async {
        final poster = await readyPicture(tester);
        await openClips(tester, [
          _video(poster),
          MediaViewerItem.image(poster),
        ], factory: factory);
        if (hasPlayed) {
          await pressBadge(tester);
          await moveOn(tester, factory.videos.single);
        }
        final plays = [
          for (final it in factory.videos) ..._named(it.commands, 'play'),
        ];

        await _flick(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
        await settleClips(tester);

        expect(viewerOf(tester).index, 1);
        expect([
          for (final it in factory.videos) ..._named(it.commands, 'play'),
        ], plays);
      });
    }

    testWidgets('keyboard and focus: the focus on the bar goes to the item as '
        'its page starts to leave', (tester) async {
      final poster = await readyPicture(tester);
      await openPlaying(tester, factory, [
        _video(poster),
        MediaViewerItem.image(poster),
      ]);
      final pause = _focusNodeOf(tester, iconButton('Pause'))..requestFocus();
      await tester.pump();
      expect(pause.hasPrimaryFocus, isTrue);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.pump(_frame);

      expectItemFocused();
      await settleClips(tester);
      expect(viewerOf(tester).index, 1);
      expectItemFocused();
    });
  });

  for (final (isVideo, by) in const [
    (true, Offset(-50, 0)),
    (false, Offset(-50, 0)),
    (true, Offset(0, 50)),
    (false, Offset(0, 50)),
  ]) {
    testWidgets('pointer and drag: a finger that drags the page by $by while '
        'another holds the scrubber of a ${isVideo ? 'video' : 'sound'} '
        'neither pages nor closes', (tester) async {
      final poster = await readyPicture(tester);
      final items = [
        if (isVideo) _video(poster) else _sound,
        MediaViewerItem.image(poster),
      ];
      if (isVideo) {
        await openPlaying(tester, factory, items);
      } else {
        await openClips(tester, items, factory: factory);
        await tester.tap(iconButton('Play'));
        await settleClips(tester);
        final sound = factory.sounds.single;
        sound.value = sound.value.copyWith(
          duration: const Duration(seconds: 60),
        );
        await settleClips(tester);
      }
      final holding = await tester.startGesture(
        tester.getCenter(find.byType(MediaScrubber)),
      );
      for (var i = 0; i < 3; i++) {
        await holding.moveBy(const Offset(12, 0));
        await tester.pump(_frame);
      }
      final swiping = await tester.startGesture(_onClip);
      for (var i = 0; i < 6; i++) {
        await swiping.moveBy(by);
        await tester.pump(_frame);
      }
      await swiping.up();
      await holding.up();
      await settleClips(tester);

      expect(find.byType(MediaViewer), findsOneWidget);
      expect(viewerOf(tester).index, 0);
      expect(factory.all.single.isDisposed, isFalse);
    });
  }

  group('while a finger drags the scrubber of a video', () {
    Future<void> move(
      WidgetTester tester,
      TestGesture finger,
      Offset by,
    ) async {
      for (var i = 0; i < 6; i++) {
        await finger.moveBy(by);
        await tester.pump(_frame);
      }
    }

    Future<TestGesture> land(WidgetTester tester, Offset? at) =>
        tester.startGesture(at ?? tester.getCenter(find.byType(MediaScrubber)));

    Future<void> open(WidgetTester tester) async {
      final poster = await readyPicture(tester);
      await openPlaying(tester, factory, [
        _video(poster),
        MediaViewerItem.image(poster),
      ]);
    }

    void expectKept(WidgetTester tester) {
      expect(find.byType(MediaViewer), findsOneWidget);
      expect(viewerOf(tester).index, 0);
      expect(factory.all.single.isDisposed, isFalse);
    }

    testWidgets('pointer and drag: another one pans a zoomed picture, and '
        'pages nothing past its edge', (tester) async {
      await open(tester);
      viewerOf(tester).zoom.zoomIn();
      await settleClips(tester);
      final scrubbing = await land(tester, null);
      await move(tester, scrubbing, const Offset(6, 0));
      final panning = await land(tester, const Offset(700, 250));
      await move(tester, panning, const Offset(-110, 0));
      await panning.up();
      await settleClips(tester);

      expectKept(tester);
      await scrubbing.up();
    });

    for (final by in const [Offset(-60, 0), Offset(0, 60)]) {
      testWidgets('pointer and drag: one that landed before and drags by $by '
          'neither pages nor closes', (tester) async {
        await open(tester);
        final other = await land(tester, _onClip);
        final scrubbing = await land(tester, null);
        await move(tester, scrubbing, const Offset(6, 0));
        await move(tester, other, by);
        await other.up();
        await settleClips(tester);

        expectKept(tester);
        await scrubbing.up();
      });

      testWidgets('pointer and drag: a drag by $by that runs as the scrubber '
          'is taken goes back', (tester) async {
        await open(tester);
        final other = await land(tester, _onClip);
        await move(tester, other, by);
        final scrubbing = await land(tester, null);
        await move(tester, scrubbing, const Offset(6, 0));
        await other.up();
        await settleClips(tester);

        expectKept(tester);
        await scrubbing.up();
      });
    }

    testWidgets('a sideways wheel pages nothing, and pages again once the '
        'finger is up', (tester) async {
      await open(tester);
      final scrubbing = await land(tester, null);
      await move(tester, scrubbing, const Offset(6, 0));
      void turn(int second) => tester.binding.handlePointerEvent(
        PointerScrollEvent(
          timeStamp: Duration(seconds: second),
          position: _onClip,
          scrollDelta: const Offset(40, 0),
        ),
      );
      turn(100);
      await settleClips(tester);
      expectKept(tester);

      await scrubbing.up();
      await settleClips(tester);
      turn(110);
      await settleClips(tester);
      expect(viewerOf(tester).index, 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  });

  for (final by in const [Offset(-50, 0), Offset(0, 50)]) {
    testWidgets('pointer and drag: a thumb that rests on the strip leaves a '
        'drag by $by to another finger', (tester) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [
        for (var i = 0; i < 4; i++) MediaViewerItem.image(poster),
      ]);
      final thumb = await tester.startGesture(
        tester.getCenter(find.byType(MediaViewerStrip)) + const Offset(300, 0),
      );
      final finger = await tester.startGesture(_onClip);
      for (var i = 0; i < 6; i++) {
        await finger.moveBy(by);
        await tester.pump(_frame);
      }
      await finger.up();
      await settleClips(tester);

      if (by.dy == 0) {
        expect(viewerOf(tester).index, 1);
      } else {
        expect(find.byType(MediaViewer), findsNothing);
      }
      await thumb.up();
      await settleClips(tester);
    });
  }

  for (final isVideo in [true, false]) {
    testWidgets('keyboard and focus: Enter on the play control of a '
        '${isVideo ? 'video' : 'sound'}, pressed while the counter names the '
        'next item, starts nothing', (tester) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [
        if (isVideo) _video(poster) else _sound,
        MediaViewerItem.image(poster),
      ], factory: factory);
      final play =
          isVideo
                ? tester
                      .widgetList<MediaViewerClipPage>(
                        find.byType(MediaViewerClipPage),
                      )
                      .first
                      .session!
                      .playNode
                : _focusNodeOf(tester, iconButton('Play'))
            ..requestFocus();
      await tester.pump();
      expect(play.hasFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.pump(_frame);
      expect(find.text('2 of 2'), findsOneWidget);
      expect(viewerOf(tester).index, 0);
      expectItemFocused();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      // Tab reaches no control of the page that leaves either.
      play.requestFocus();
      await tester.pump(_frame);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settleClips(tester);

      expect(viewerOf(tester).index, 1);
      expect(factory.calls, 0);
      expectItemFocused();
    });
  }

  group('over the open volume slider', () {
    Future<FakeVideoPlaybackController> openVolume(WidgetTester tester) async {
      final poster = await readyPicture(tester);
      final video = await openPlaying(tester, factory, [
        _video(poster),
        MediaViewerItem.image(poster),
      ]);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: tester.getCenter(iconButton('Mute')));
      await settleClips(tester);
      expect(find.byType(MediaVolumeSlider), findsOneWidget);
      return video;
    }

    for (final by in const [Offset(-40, 0), Offset(0, 40)]) {
      testWidgets(
        'pointer and drag: a second finger that drags by $by neither pages '
        'nor closes',
        (tester) async {
          final video = await openVolume(tester);
          final middle = tester.getCenter(find.byType(MediaVolumeSlider));
          final first = await tester.startGesture(middle);
          for (var i = 0; i < 6; i++) {
            await first.moveBy(const Offset(0, 5));
            await tester.pump(_frame);
          }
          final volume = video.value.volume;
          expect(volume, lessThan(0.5));
          final second = await tester.startGesture(
            middle - const Offset(0, 10),
          );
          for (var i = 0; i < 8; i++) {
            await second.moveBy(by);
            await tester.pump(_frame);
          }
          await second.up();
          await first.up();
          await settleClips(tester);

          expect(find.byType(MediaViewer), findsOneWidget);
          expect(viewerOf(tester).index, 0);
          expect(video.value.volume, volume);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.macOS),
      );
    }

    for (final delta in const [Offset(40, 0), Offset(0, 40)]) {
      testWidgets('a wheel turned by $delta leaves the item and the volume', (
        tester,
      ) async {
        final video = await openVolume(tester);
        final volume = video.value.volume;
        tester.binding.handlePointerEvent(
          PointerScrollEvent(
            timeStamp: const Duration(seconds: 100),
            position: tester.getCenter(find.byType(MediaVolumeSlider)),
            scrollDelta: delta,
          ),
        );
        await settleClips(tester);

        expect(viewerOf(tester).index, 0);
        expect(video.value.volume, volume);
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }
  });

  group('a sideways', () {
    Future<void> wheel(WidgetTester tester, Offset over) async {
      tester.binding.handlePointerEvent(
        PointerScrollEvent(
          timeStamp: const Duration(seconds: 100),
          position: over,
          scrollDelta: const Offset(40, 0),
        ),
      );
    }

    Future<void> pan(WidgetTester tester, Offset over) async {
      const start = Duration(seconds: 100);
      tester.binding.handlePointerEvent(
        PointerPanZoomStartEvent(
          timeStamp: start,
          pointer: 90,
          device: 7,
          position: over,
        ),
      );
      for (var i = 1; i <= 6; i++) {
        tester.binding.handlePointerEvent(
          PointerPanZoomUpdateEvent(
            timeStamp: start + _frame * i,
            pointer: 90,
            device: 7,
            position: over,
            pan: Offset(-40.0 * i, 0),
            panDelta: const Offset(-40, 0),
          ),
        );
        await tester.pump(_frame);
      }
      tester.binding.handlePointerEvent(
        PointerPanZoomEndEvent(
          timeStamp: start + _frame * 6,
          pointer: 90,
          device: 7,
          position: over,
        ),
      );
    }

    for (final (gesture, run) in [
      ('mouse wheel', wheel),
      ('trackpad pan', pan),
    ]) {
      for (final isVideo in [true, false]) {
        for (final (where, placeOf)
            in <(String, Offset Function(WidgetTester))>[
              ('the picture', (_) => _onClip),
              (
                'the scrubber',
                (tester) => tester.getCenter(find.byType(MediaScrubber)),
              ),
              (
                'the play button',
                (tester) => tester.getCenter(iconButton('Pause')),
              ),
            ]) {
          testWidgets('$gesture over $where of a '
              '${isVideo ? 'video' : 'sound'} pages once and seeks nothing', (
            tester,
          ) async {
            final poster = await readyPicture(tester);
            final items = [
              if (isVideo) _video(poster) else _sound,
              for (var i = 0; i < 3; i++) MediaViewerItem.image(poster),
            ];
            final MediaPlaybackController clip;
            final List<String> commands;
            if (isVideo) {
              final video = await openPlaying(tester, factory, items);
              (clip, commands) = (video, video.commands);
            } else {
              await openClips(tester, items, factory: factory);
              await tester.tap(iconButton('Play'));
              await settleClips(tester);
              final sound = factory.sounds.single;
              sound.value = sound.value.copyWith(
                duration: const Duration(seconds: 60),
              );
              (clip, commands) = (sound, sound.commands);
              await settleClips(tester);
            }

            await run(tester, placeOf(tester));
            await settleClips(tester);

            expect(viewerOf(tester).index, 1);
            expect(_named(commands, 'seek'), isEmpty);
            expect(clip.isDisposed, isTrue);
          }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
        }
      }
    }
  });

  group('in full screen over the viewer', () {
    Future<FakeVideoPlaybackController> openFull(WidgetTester tester) async {
      final poster = await readyPicture(tester);
      final video = await openPlaying(tester, factory, [
        MediaViewerItem.image(poster),
        _video(poster),
        MediaViewerItem.image(poster),
      ], initialIndex: 1);
      await tester.tap(iconButton('Full screen'));
      await settleClips(tester);
      expect(iconButton('Exit full screen'), findsOneWidget);
      video.commands.clear();
      return video;
    }

    Future<void> dragBy(
      WidgetTester tester,
      TestGesture gesture,
      Offset by,
    ) async {
      for (var i = 0; i < 6; i++) {
        await gesture.moveBy(by);
        await tester.pump(_frame);
      }
    }

    void expectKept(WidgetTester tester) {
      expect(iconButton('Exit full screen'), findsOneWidget);
      expect(
        tester
            .state<MediaViewerState>(
              find.byType(MediaViewer, skipOffstage: false),
            )
            .index,
        1,
      );
    }

    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      testWidgets('pointer and drag: a drag on the scrubber seeks, and neither '
          'pages nor closes: ${kind.name}', (tester) async {
        final video = await openFull(tester);
        for (final by in const [Offset(-20, 3), Offset(3, 20)]) {
          video.commands.clear();
          final gesture = await tester.startGesture(
            tester.getCenter(find.byType(MediaScrubber)),
            kind: kind,
          );
          await dragBy(tester, gesture, by);
          await gesture.up();
          await settleClips(tester);
          expect(_named(video.commands, 'seek'), hasLength(1), reason: '$by');
          expectKept(tester);
        }
      });

      testWidgets('pointer and drag: a drag on the volume slider sets the '
          'volume, and neither pages nor closes: ${kind.name}', (tester) async {
        final video = await openFull(tester);
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: tester.getCenter(iconButton('Mute')));
        await settleClips(tester);
        final gesture = await tester.startGesture(
          tester.getCenter(find.byType(MediaVolumeSlider)),
          kind: kind,
        );
        await dragBy(tester, gesture, const Offset(-3, 20));
        await gesture.up();
        await settleClips(tester);

        expect(video.value.volume, lessThan(0.3));
        expectKept(tester);
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }

    testWidgets('pointer and drag: a second finger on the scrubber neither '
        'pages nor closes', (tester) async {
      await openFull(tester);
      final middle = tester.getCenter(find.byType(MediaScrubber));
      final first = await tester.startGesture(middle);
      await dragBy(tester, first, const Offset(8, 0));
      final second = await tester.startGesture(middle - const Offset(40, 0));
      await dragBy(tester, second, const Offset(-40, 10));
      await second.up();
      await first.up();
      await settleClips(tester);

      expectKept(tester);
    });

    testWidgets('pointer and drag: a finger that drags the picture while '
        'another holds the scrubber neither pages nor closes', (tester) async {
      await openFull(tester);
      final first = await tester.startGesture(
        tester.getCenter(find.byType(MediaScrubber)),
      );
      await dragBy(tester, first, const Offset(8, 0));
      for (final by in const [Offset(-50, 0), Offset(0, 50)]) {
        final second = await tester.startGesture(_onClip);
        await dragBy(tester, second, by);
        await second.up();
        await settleClips(tester);
        expectKept(tester);
      }
      await first.up();
    });

    testWidgets('a sideways wheel and a trackpad pan leave the viewer on its '
        'item', (tester) async {
      final video = await openFull(tester);
      ValueGetter<Offset> placeOf(Finder finder) =>
          () => tester.getCenter(finder);
      for (final place in [
        () => _onClip,
        placeOf(find.byType(MediaScrubber)),
      ]) {
        tester.binding.handlePointerEvent(
          PointerScrollEvent(
            position: place(),
            scrollDelta: const Offset(40, 0),
          ),
        );
        final pan = await tester.createGesture(
          kind: PointerDeviceKind.trackpad,
        );
        await pan.panZoomStart(place());
        await pan.panZoomUpdate(place(), pan: const Offset(-300, 0));
        await pan.panZoomEnd();
        await settleClips(tester);
        expectKept(tester);
      }
      expect(_named(video.commands, 'seek'), isEmpty);
      expect(video.isDisposed, isFalse);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  });
}
