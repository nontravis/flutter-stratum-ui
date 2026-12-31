import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_flight.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_play_badge.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_audio_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_visibility.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_mark.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/cover_picture.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/explore_probe.dart';
import '../media/fake_picture.dart';
import 'media_viewer_clip_host.dart';

const _sound = MediaViewerFile.path('/files/a.mp3', name: 'a.mp3');

void main() {
  late FakePlaybackFactory factory;
  setUp(() => factory = FakePlaybackFactory());

  final player = find.byType(StratumInlineAudioPlayer);
  final page = find.byType(MediaViewerAudioPage);
  Finder onPage(Type type) =>
      find.descendant(of: page, matching: find.byType(type));

  testWidgets('an audio item shows its cover over the inline player', (
    tester,
  ) async {
    final cover = await readyPicture(tester);
    await openClips(tester, [
      MediaViewerItem.file(_sound, cover: cover),
    ], factory: factory);

    final picture = tester.getRect(onPage(RawImage));
    expect(picture.size, const Size.square(200));
    expect(picture.bottom, lessThan(tester.getRect(player).top));
    expect(picture.center.dx, tester.getCenter(player).dx);
    expect(onPage(MediaViewerFileMark), findsNothing);
  });

  testWidgets('with no cover, or one that fails, the file mark takes its '
      'place', (tester) async {
    for (final cover in [null, const BrokenPicture()]) {
      await openClips(tester, [
        MediaViewerItem.file(_sound, cover: cover),
      ], factory: factory);

      final mark = tester.getRect(onPage(MediaViewerFileMark));
      expect(mark.height, 200, reason: '$cover');
      expect(mark.bottom, lessThan(tester.getRect(player).top));
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets("a cover still loading shows the item's preview with no "
      'spinner', (tester) async {
    final preview = await readyPicture(tester);
    await openClips(tester, [
      MediaViewerItem.file(_sound, cover: PendingPicture(), preview: preview),
    ], factory: factory);

    expect(
      tester.widget<RawImage>(onPage(RawImage)).image!.isCloneOf(preview.image),
      isTrue,
    );
    expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
  });

  testWidgets('no badge shows, nothing starts on arrival, and its play button '
      'starts it', (tester) async {
    await openClips(tester, const [
      MediaViewerItem.file(_sound),
    ], factory: factory);
    expect(find.byType(VideoPlayBadge), findsNothing);
    expect(factory.all, isEmpty);

    await tester.tap(iconButton('Play'));
    await settleClips(tester);

    expect(factory.sounds.single.value.isPlaying, isTrue);
    expect(factory.videos, isEmpty);
    expect(iconButton('Pause'), findsOneWidget);
  });

  testWidgets("the player's style and size are outline and small, on the dark "
      'theme', (tester) async {
    await openClips(tester, const [
      MediaViewerItem.file(_sound),
    ], factory: factory);

    final widget = tester.widget<StratumInlineAudioPlayer>(player);
    expect(widget.style, StratumFieldStyle.outline);
    expect(widget.size, WidgetSize.small);
    expect(widget.themeMode, ThemeMode.dark);
    expect(tester.getSize(player).width, 280);
  });

  testWidgets('a tap hides the chrome and leaves the cover and the player', (
    tester,
  ) async {
    await openClips(tester, const [
      MediaViewerItem.file(_sound),
    ], factory: factory);
    await tester.tapAt(
      tester.getTopLeft(find.byType(MediaViewer)) + const Offset(100, 200),
    );
    await settleClips(tester);

    expect(
      tester
          .widget<MediaViewerChromeFade>(find.byType(MediaViewerChromeFade))
          .visibility
          .isShown,
      isFalse,
    );
    await tester.tap(iconButton('Play'));
    await settleClips(tester);
    expect(factory.sounds.single.value.isPlaying, isTrue);
  });

  testWidgets('pointer and drag: an audio item takes no zoom by double tap, '
      'double click, or pinch', (tester) async {
    await openClips(tester, [
      MediaViewerItem.file(_sound, cover: await readyPicture(tester)),
    ], factory: factory);
    final cover = tester.getRect(onPage(RawImage));
    final at = cover.center;

    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      await tester.tapAt(at, kind: kind);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(at, kind: kind);
      await settleClips(tester);
      expect(tester.getRect(onPage(RawImage)), cover, reason: kind.name);
    }

    final left = await tester.startGesture(at - const Offset(40, 0));
    final right = await tester.startGesture(at + const Offset(40, 0));
    for (var i = 0; i < 5; i++) {
      await left.moveBy(const Offset(-10, 0));
      await right.moveBy(const Offset(10, 0));
      await tester.pump();
    }
    expect(tester.getRect(onPage(RawImage)), cover, reason: 'during a pinch');
    await left.up();
    await right.up();
    await settleClips(tester);
    expect(tester.getRect(onPage(RawImage)), cover, reason: 'after a pinch');
  });

  testWidgets('text scale: at twice the text size on a small phone the player '
      'scrolls clear of the bars with no overflow', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openClips(
      tester,
      const [MediaViewerItem.file(_sound), MediaViewerItem.file(_sound)],
      factory: factory,
      window: const Size(320, 480),
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(player).width, lessThanOrEqualTo(320));
  });

  group('in a short window', () {
    const notched = EdgeInsets.only(left: 59, right: 59, bottom: 21);
    final cover = find.descendant(
      of: page,
      matching: find.byType(CoverPicture),
    );

    /// The room the viewer's bands leave.
    Rect roomOf(WidgetTester tester, Size window) {
      final bands = viewerOf(tester).chromeExtents.value;
      return Rect.fromLTRB(
        0,
        bands.top,
        window.width,
        window.height - bands.bottom,
      );
    }

    /// Whether every render object above [finder] paints it.
    bool isPainted(WidgetTester tester, Finder finder) {
      var node = tester.renderObject(finder);
      while (node.parent != null) {
        if (!node.parent!.paintsChild(node)) return false;
        node = node.parent!;
      }
      return true;
    }

    Future<void> open(
      WidgetTester tester,
      Size window, {
      EdgeInsets insets = EdgeInsets.zero,
      double textScale = 1,
      String? caption,
      bool hasCover = true,
      TextDirection? direction,
    }) async {
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final picture = hasCover ? await readyPicture(tester) : null;
      await openClips(
        tester,
        [
          for (var i = 0; i < 3; i++)
            MediaViewerItem.file(
              _sound,
              cover: picture,
              caption: caption,
              semanticLabel: 'Song',
            ),
        ],
        factory: factory,
        initialIndex: 1,
        window: window,
        insets: insets,
        direction: direction ?? TextDirection.ltr,
      );
    }

    /// Expects the whole player in the room, clear of the previous and next
    /// buttons, with nothing to scroll.
    Rect expectWholePlayer(WidgetTester tester, Size window) {
      expect(tester.takeException(), isNull);
      final room = roomOf(tester, window);
      final at = tester.getRect(player);
      expect(at.top, greaterThanOrEqualTo(room.top), reason: '$at in $room');
      expect(at.bottom, lessThanOrEqualTo(room.bottom), reason: '$at in $room');
      final scroll = tester.state<ScrollableState>(
        find.descendant(of: page, matching: find.byType(Scrollable)).first,
      );
      expect(scroll.position.maxScrollExtent, 0);
      for (final name in const ['Previous', 'Next']) {
        final button = tester.getRect(iconButton(name));
        expect(at.overlaps(button), isFalse, reason: '$at under $button');
      }
      expect(iconButton('Play').hitTestable(), findsOneWidget);
      expect(iconButton('Mute').hitTestable(), findsOneWidget);
      return at;
    }

    for (final (window, insets) in const [
      (Size(844, 390), notched),
      (Size(667, 375), EdgeInsets.zero),
      (Size(568, 320), EdgeInsets.zero),
      (Size(320, 568), EdgeInsets.zero),
    ]) {
      for (final caption in const [null, 'Waves at dawn']) {
        for (final textScale in const [1.0, 2.0]) {
          testWidgets('the whole player shows with nothing to scroll: '
              '${window.width} x ${window.height}, '
              '${caption == null ? 'no' : 'a'} caption, $textScale text', (
            tester,
          ) async {
            await open(
              tester,
              window,
              insets: insets,
              textScale: textScale,
              caption: caption,
            );
            final at = expectWholePlayer(tester, window);
            final room = roomOf(tester, window);
            expect(isPainted(tester, cover), isTrue);
            final picture = tester.getRect(cover);
            expect(picture.width, picture.height);
            expect(picture.top, greaterThanOrEqualTo(room.top));
            expect(picture.bottom, lessThanOrEqualTo(room.bottom));

            expect(at.width, 280);

            if (room.height >= 96 + 16 + at.height) {
              expect(
                picture.height,
                moreOrLessEquals(
                  (room.height - 2 * 12 - 16 - at.height).clamp(96, 200),
                ),
              );
              expect(at.top - picture.bottom, 16);
              expect(picture.center.dx, at.center.dx);
            } else {
              expect(
                picture.height,
                moreOrLessEquals(room.height < 96 ? room.height : 96),
              );
              expect(at.left - picture.right, 16);
              expect(picture.center.dy, moreOrLessEquals(at.center.dy));
              expect(
                (picture.left + at.right) / 2,
                moreOrLessEquals(window.width / 2),
              );
            }
          });
        }
      }
    }

    testWidgets('a file mark follows the same rule', (tester) async {
      const window = Size(568, 320);
      await open(tester, window, caption: 'Waves at dawn', hasCover: false);

      final at = expectWholePlayer(tester, window);
      final mark = tester.getRect(onPage(MediaViewerFileMark));
      final box = roomOf(tester, window).height;
      expect(at.left - mark.right, greaterThanOrEqualTo(16));
      expect(tester.getRect(onPage(FittedBox).first).height, box);
    });

    // The wider one has the width for both, but not between the previous and
    // next buttons.
    for (final width in const [320.0, 470.0]) {
      testWidgets('where neither place has the room, the player stands alone '
          'in the middle: $width wide', (tester) async {
        final window = Size(width, 320);
        await open(tester, window, caption: 'Waves at dawn');

        final at = expectWholePlayer(tester, window);
        expect(isPainted(tester, cover), isFalse);
        expect(at.center.dx, width / 2);
        expect(at.center.dy, roomOf(tester, window).center.dy);
      });
    }

    for (final (what, window, flies) in const [
      ('a cover with no place never flies in from the opener', 320.0, false),
      ('a cover with a place flies in', 844.0, true),
    ]) {
      testWidgets(what, (tester) async {
        final picture = await readyPicture(tester);
        await openClips(
          tester,
          [
            MediaViewerItem.file(
              _sound,
              cover: picture,
              caption: 'Waves at dawn',
              tag: 'song',
            ),
            const MediaViewerItem.file(_sound),
          ],
          factory: factory,
          openerTag: 'song',
          openerPicture: picture,
          window: Size(320, window),
          settle: false,
        );
        final opener = tester.getRect(find.byType(SharedElement).first);
        final flight = find.byType(SharedElementFlightView);
        final flown = <Rect>[];
        for (var i = 0; i < 12; i++) {
          await tester.pump(const Duration(milliseconds: 16));
          if (flight.evaluate().isEmpty) continue;
          flown.add(
            tester.getRect(
              find.descendant(of: flight, matching: find.byType(ClipRRect)),
            ),
          );
        }

        expect(flown.any((at) => at != opener), flies, reason: '$flown');
        await settleClips(tester);
        expect(isPainted(tester, cover), flies);
        expect(player.hitTestable(), findsOneWidget);
      });
    }

    testWidgets('a player under a cover stays clear of the previous and next '
        'buttons', (tester) async {
      const window = Size(320, 500);
      await open(tester, window, caption: 'Waves at dawn', textScale: 2);

      expectWholePlayer(tester, window);
      expect(isPainted(tester, cover), isTrue);
    });

    testWidgets('right to left: the cover stands at the right of the player', (
      tester,
    ) async {
      const window = Size(568, 320);
      await open(
        tester,
        window,
        caption: 'Waves at dawn',
        direction: TextDirection.rtl,
      );

      final at = expectWholePlayer(tester, window);
      expect(tester.getRect(cover).left - at.right, 16);
    });

    testWidgets('screen reader: the item reads the same in each place', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final reads = <List<String>>[];
      for (final window in const [
        Size(390, 844),
        Size(568, 320),
        Size(320, 320),
      ]) {
        await open(tester, window, caption: 'Waves at dawn');
        final labels = [
          for (final node in nodesOf(tester))
            if (node.label.isNotEmpty) node.label,
        ];
        reads.add(labels.sublist(labels.indexOf('Song')).take(4).toList());
        await tester.pumpWidget(const SizedBox());
      }

      expect(reads.first, ['Song', 'Play', 'Playback position', 'Mute']);
      expect(reads, everyElement(reads.first));
      semantics.dispose();
    });
  });

  testWidgets('screen reader: a finger meets each whole button of the player '
      'and of the bar', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final semantics = tester.ensureSemantics();
    final poster = await readyPicture(tester);
    await openClips(tester, [
      const MediaViewerItem.file(_sound),
      MediaViewerItem.video(poster, source: clipSource),
    ], factory: factory);
    void expectWhole(List<String> names) {
      final buttons = buttonNodesOf(tester);
      for (final name in names) {
        final node = buttons.singleWhere(
          (node) => node.getSemanticsData().label == name,
        );
        expect(screenRectOf(tester, node).height, greaterThanOrEqualTo(48));
        expectFingerMeets(
          tester,
          node,
          neighbours: buttons.where((other) => other != node),
        );
      }
    }

    expectWhole(['Play', 'Mute']);
    await pageBy(tester, 'Next');
    await pressBadge(tester);
    await moveOn(tester, factory.videos.single);
    expectWhole(['Pause', 'Mute', 'Settings']);
    semantics.dispose();
    debugDefaultTargetPlatformOverride = null;
  });
}
