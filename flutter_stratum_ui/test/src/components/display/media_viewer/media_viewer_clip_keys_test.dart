import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart' show LogicalKeyboardKey, SystemChannels;
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_picture.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/media_playback/fake_playback_controller.dart';
import '../../control/media_player/video_player_host.dart'
    show englishTrack, thaiTrack;
import 'media_viewer_clip_host.dart';

const _sound = MediaViewerFile.path('/files/a.mp3', name: 'a.mp3');
const Key _view = FakeVideoPlaybackController.viewKey;

void main() {
  late FakePlaybackFactory factory;
  setUp(() => factory = FakePlaybackFactory());

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await settleClips(tester);
  }

  /// A clip between two pictures.
  Future<List<MediaViewerItem>> amid(WidgetTester tester) async {
    final poster = await readyPicture(tester);
    return [
      MediaViewerItem.image(poster),
      MediaViewerItem.video(
        poster,
        source: clipSource,
        captionTracks: const [englishTrack, thaiTrack],
      ),
      MediaViewerItem.image(poster),
    ];
  }

  /// The open menu that holds the focus; null for none.
  MenuList? focusedMenu() => FocusManager.instance.primaryFocus?.context
      ?.findAncestorWidgetOfExactType<MenuList>();

  /// Sends Tab until the focus sits inside [target].
  Future<void> tabTo(WidgetTester tester, Finder target) async {
    for (var presses = 0; presses < 16; presses++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus!.context! as Element;
      final wanted = target.evaluate().single;
      var isInside = focused == wanted;
      focused.visitAncestorElements((ancestor) {
        isInside = isInside || ancestor == wanted;
        return !isInside;
      });
      if (isInside) return;
    }
    fail('Tab never reached $target');
  }

  testWidgets('keyboard and focus: Space, K, M, and C work with the focus on '
      'the item', (tester) async {
    await openClips(
      tester,
      await amid(tester),
      initialIndex: 1,
      factory: factory,
    );
    await press(tester, LogicalKeyboardKey.space);
    final video = factory.videos.single;
    await moveOn(tester, video);
    expect(video.value.isPlaying, isTrue);

    await press(tester, LogicalKeyboardKey.keyK);
    expect(video.value.isPlaying, isFalse);
    await press(tester, LogicalKeyboardKey.space);
    expect(video.value.isPlaying, isTrue);
    await press(tester, LogicalKeyboardKey.keyM);
    expect(video.value.isMuted, isTrue);
    await press(tester, LogicalKeyboardKey.keyC);
    expect(video.value.captionTrack, englishTrack);
    await press(tester, LogicalKeyboardKey.keyC);
    expect(video.value.captionTrack, isNull);
  });

  testWidgets('captions turned on before the first play hold once it plays', (
    tester,
  ) async {
    await openClips(
      tester,
      await amid(tester),
      initialIndex: 1,
      factory: factory,
    );
    await press(tester, LogicalKeyboardKey.keyC);
    await press(tester, LogicalKeyboardKey.keyK);

    expect(factory.videos.single.value.captionTrack, englishTrack);
  });

  for (final direction in TextDirection.values) {
    testWidgets('keyboard and focus: Left and Right page at 1x and seek '
        'nothing: ${direction.name}', (tester) async {
      final video = await openPlaying(
        tester,
        factory,
        await amid(tester),
        initialIndex: 1,
        direction: direction,
      );
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(video.commands.last, startsWith('setVolume'));

      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(viewerOf(tester).index, direction == TextDirection.ltr ? 2 : 0);
      expect(video.commands.join(), isNot(contains('seek')));
    });

    testWidgets('keyboard and focus: Left and Right seek on the scrubber: '
        '${direction.name}', (tester) async {
      final video = await openPlaying(
        tester,
        factory,
        await amid(tester),
        initialIndex: 1,
        direction: direction,
      );
      await tabTo(tester, find.byType(MediaScrubber));
      await press(tester, LogicalKeyboardKey.arrowRight);

      expect(viewerOf(tester).index, 1);
      expect(video.value.position, const Duration(seconds: 6));
    });
  }

  testWidgets('keyboard and focus: Up and Down change the volume at 1x and '
      'pan a zoomed clip, as Left and Right do', (tester) async {
    final video = await openPlaying(
      tester,
      factory,
      await amid(tester),
      initialIndex: 1,
    );
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(video.value.volume, moreOrLessEquals(0.95));
    await press(tester, LogicalKeyboardKey.arrowUp);
    expect(video.value.volume, moreOrLessEquals(1));

    video.commands.clear();
    final zoom = viewerOf(tester).zoom..zoomBy(3, const Offset(400, 400));
    await tester.pump();
    for (final key in [
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowRight,
    ]) {
      final before = zoom.transformation.value.clone();
      await press(tester, key);
      expect(zoom.transformation.value, isNot(before), reason: '$key');
    }
    expect(video.commands, isEmpty);
    expect(viewerOf(tester).index, 1);
  });

  testWidgets('keyboard and focus: in an audio item the arrows page from its '
      'play button and seek on its scrubber', (tester) async {
    final poster = await readyPicture(tester);
    await openClips(tester, [
      const MediaViewerItem.file(_sound),
      MediaViewerItem.image(poster),
    ], factory: factory);
    await press(tester, LogicalKeyboardKey.keyK);
    final sound = factory.sounds.single;
    sound.value = sound.value.copyWith(duration: const Duration(seconds: 60));
    await tester.pump();
    await press(tester, LogicalKeyboardKey.arrowDown);
    expect(sound.value.volume, moreOrLessEquals(0.95));

    await tabTo(tester, find.byType(MediaScrubber));
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(sound.commands.last, 'seek 0:00:05.000000');

    await tabTo(tester, iconButton('Pause'));
    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(sound.commands.where((it) => it.startsWith('seek')), hasLength(1));
    expect(viewerOf(tester).index, 1);
  });

  testWidgets('keyboard and focus: Space on a chrome button presses that '
      'button', (tester) async {
    final pressed = <MediaViewerItem>[];
    await openClips(
      tester,
      await amid(tester),
      initialIndex: 1,
      factory: factory,
      actions: [
        MediaViewerAction(
          icon: PhosphorIconsRegular.heart,
          label: 'Like',
          onPressed: pressed.add,
        ),
      ],
    );
    await pressBadge(tester);
    final video = factory.videos.single;
    await moveOn(tester, video);
    await tabTo(tester, iconButton('Like'));
    await press(tester, LogicalKeyboardKey.space);

    expect(pressed, hasLength(1));
    expect(video.value.isPlaying, isTrue);
  });

  group('in an open menu', () {
    /// Opens [menu] over the item at [index], and returns the clip, if any.
    Future<FakeVideoPlaybackController?> openMenu(
      WidgetTester tester,
      String menu, {
      required int index,
      TextDirection direction = TextDirection.ltr,
    }) async {
      await openClips(
        tester,
        [...await amid(tester), ...await amid(tester)],
        initialIndex: index,
        factory: factory,
        direction: direction,
        actions: [
          for (final name in ['A', 'B', 'C', 'D'])
            MediaViewerAction(
              icon: PhosphorIconsRegular.heart,
              label: name,
              onPressed: (_) {},
            ),
        ],
      );
      if (index == 1) {
        await pressBadge(tester);
        await moveOn(tester, factory.videos.single);
      }
      await tester.tap(iconButton(menu));
      await settleClips(tester);
      expect(focusedMenu(), isNotNull);
      return factory.videos.firstOrNull;
    }

    for (final direction in TextDirection.values) {
      for (final (menu, index, item) in const [
        ('Settings', 1, 'a clip'),
        ('More', 1, 'a clip'),
        ('More', 2, 'a picture'),
      ]) {
        testWidgets(
          'keyboard and focus: no key pages, pans, or zooms: $menu, on $item, '
          '${direction.name}',
          (tester) async {
            final video = await openMenu(
              tester,
              menu,
              index: index,
              direction: direction,
            );
            for (final key in [
              LogicalKeyboardKey.arrowLeft,
              LogicalKeyboardKey.arrowRight,
            ]) {
              if (focusedMenu() == null) {
                await tester.tap(iconButton(menu));
                await settleClips(tester);
              }
              await press(tester, key);
              expect(viewerOf(tester).index, index, reason: '$key');
            }
            expect(video?.isDisposed, index == 1 ? isFalse : isNull);

            if (focusedMenu() == null) {
              await tester.tap(iconButton(menu));
              await settleClips(tester);
            }
            final zoom = viewerOf(tester).zoom;
            await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
            await press(tester, LogicalKeyboardKey.equal);
            await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
            expect(zoom.scale, 1);

            zoom.zoomBy(3, const Offset(400, 400));
            await tester.pump();
            final before = zoom.transformation.value.clone();
            for (final key in [
              LogicalKeyboardKey.arrowDown,
              LogicalKeyboardKey.arrowUp,
              LogicalKeyboardKey.arrowRight,
            ]) {
              await press(tester, key);
              expect(zoom.transformation.value, before, reason: '$key');
            }
          },
          variant: TargetPlatformVariant.only(TargetPlatform.macOS),
        );
      }
    }

    testWidgets(
      'keyboard and focus: Down still moves in it, and Escape closes it alone',
      (tester) async {
        await openMenu(tester, 'More', index: 1);
        final first = FocusManager.instance.primaryFocus;
        await press(tester, LogicalKeyboardKey.arrowDown);
        expect(focusedMenu(), isNotNull);
        expect(FocusManager.instance.primaryFocus, isNot(first));

        await press(tester, LogicalKeyboardKey.escape);
        expect(focusedMenu(), isNull);
        expect(find.byType(MediaViewer), findsOneWidget);
        await press(tester, LogicalKeyboardKey.arrowRight);
        expect(viewerOf(tester).index, 2);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.macOS),
    );
  });

  testWidgets('on a picture the media keys do nothing', (tester) async {
    await openClips(tester, await amid(tester), factory: factory);
    for (final key in [
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.keyK,
      LogicalKeyboardKey.keyM,
      LogicalKeyboardKey.keyF,
      LogicalKeyboardKey.keyC,
      LogicalKeyboardKey.arrowUp,
    ]) {
      await press(tester, key);
    }
    expect(factory.calls, 0);
    expect(iconButton('Exit full screen'), findsNothing);
    expect(viewerOf(tester).index, 0);

    await press(tester, LogicalKeyboardKey.arrowRight);
    expect(viewerOf(tester).index, 1);
  });

  testWidgets('a closing viewer takes its full screen button away', (
    tester,
  ) async {
    await openPlaying(tester, factory, await amid(tester), initialIndex: 1);
    expect(iconButton('Full screen'), findsOneWidget);

    Navigator.of(tester.element(find.byType(MediaViewer))).pop();
    await tester.pump();

    expect(find.byType(MediaViewer), findsOneWidget);
    expect(iconButton('Full screen'), findsNothing);
    await settleClips(tester);
  });

  group('full screen', () {
    testWidgets('keyboard and focus: Escape leaves full screen, and the next '
        'one closes the viewer', (tester) async {
      final video = await openPlaying(
        tester,
        factory,
        await amid(tester),
        initialIndex: 1,
      );
      video.commands.clear();
      await press(tester, LogicalKeyboardKey.keyF);
      expect(iconButton('Exit full screen'), findsOneWidget);
      // The page stays mounted under full screen, and one place draws the view.
      expect(find.byKey(_view, skipOffstage: false), findsOneWidget);
      expect(tester.getSize(find.byKey(_view)).width, 800);

      await press(tester, LogicalKeyboardKey.escape);
      expect(iconButton('Exit full screen'), findsNothing);
      expect(viewerOf(tester).index, 1);
      expect(find.byKey(_view), findsOneWidget);
      expect(video.commands, isEmpty);
      expect(video.value.isPlaying, isTrue);

      await press(tester, LogicalKeyboardKey.escape);
      expect(find.byType(MediaViewer), findsNothing);
    });

    testWidgets('the button and F each open it, and its button lands on the '
        'same page', (tester) async {
      final video = await openPlaying(
        tester,
        factory,
        await amid(tester),
        initialIndex: 1,
      );
      for (final open in [
        () => tester.tap(iconButton('Full screen')),
        () => tester.sendKeyEvent(LogicalKeyboardKey.keyF),
      ]) {
        await open();
        await settleClips(tester);
        await tester.tap(iconButton('Exit full screen'));
        await settleClips(tester);
        expect(viewerOf(tester).index, 1);
        expect(iconButton('Full screen'), findsOneWidget);
      }
      expect(video.isDisposed, isFalse);
      expect(video.value.isPlaying, isTrue);
    });

    testWidgets("it has the item's name and poster, the app's words, and the "
        'dark theme', (tester) async {
      final semantics = tester.ensureSemantics();
      final poster = await readyPicture(tester);
      await openClips(
        tester,
        [
          MediaViewerItem.video(
            poster,
            source: clipSource,
            semanticLabel: 'Waves',
          ),
        ],
        factory: factory,
        playerLabels: const MediaPlayerLabels(
          pause: 'Hold',
          exitFullScreen: 'Leave',
        ),
      );
      await pressBadge(tester);
      final video = factory.videos.single;
      await moveOn(tester, video);
      await press(tester, LogicalKeyboardKey.keyF);

      expect(iconButton('Leave'), findsOneWidget);
      expect(iconButton('Hold'), findsOneWidget);
      expect(nodesNamed(tester, 'Waves'), hasLength(1));
      final picture = tester.widget<VideoPlayerPicture>(
        find.byType(VideoPlayerPicture),
      );
      expect(picture.themeMode, ThemeMode.dark);

      // A clip that loads anew shows its poster.
      video.value = video.value.copyWith(
        phase: MediaPlaybackPhase.loading,
        isPlaying: false,
      );
      await settleClips(tester);
      final drawn = find.descendant(
        of: find.byType(VideoPlayerPicture),
        matching: find.byType(RawImage),
      );
      expect(
        tester.widget<RawImage>(drawn).image!.isCloneOf(poster.image),
        isTrue,
      );
      semantics.dispose();
    });

    testWidgets('a wide clip turns a phone, and the way back gives the turn '
        'up', (tester) async {
      expect(defaultTargetPlatform, TargetPlatform.android);
      final turns = <List<Object?>>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemChrome.setPreferredOrientations') {
            turns.add(call.arguments as List<Object?>);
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
      factory.onVideo = (video) => video.pictureSize = const Size(160, 90);
      await openPlaying(
        tester,
        factory,
        await amid(tester),
        initialIndex: 1,
        window: const Size(390, 844),
      );
      await tester.tap(iconButton('Full screen'));
      await settleClips(tester);
      expect(turns.last, [
        'DeviceOrientation.landscapeLeft',
        'DeviceOrientation.landscapeRight',
      ]);

      tester.view.physicalSize = const Size(844, 390);
      await tester.pump();
      await tester.binding.handlePopRoute();
      await settleClips(tester);
      tester.view.physicalSize = const Size(390, 844);
      await settleClips(tester);
      expect(turns.last, isEmpty);
      expect(viewerOf(tester).index, 1);
    });

    testWidgets(
      'F does nothing before the clip has an engine, nor on a sound',
      (tester) async {
        final items = [
          ...await amid(tester),
          const MediaViewerItem.file(_sound),
        ];
        await openClips(tester, items, initialIndex: 1, factory: factory);
        for (final index in [1, 3]) {
          viewerOf(tester).showItem(index);
          await settleClips(tester);
          await press(tester, LogicalKeyboardKey.keyF);
          expect(iconButton('Exit full screen'), findsNothing);
        }
      },
    );
  });
}
