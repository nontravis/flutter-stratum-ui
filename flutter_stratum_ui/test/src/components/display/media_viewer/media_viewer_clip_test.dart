import 'dart:async';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderOpacity;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_flight.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_factory.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_controls_overlay.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_play_badge.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_controls.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_picture.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_settings_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_caption.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_visibility.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_delete_action.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_waiting_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/media_playback/fake_playback_controller.dart';
import '../../control/media_player/video_player_host.dart'
    show englishTrack, thaiTrack;
import '../media/fake_picture.dart';
import 'media_viewer_clip_host.dart';

const _sound = MediaViewerFile.path('/files/a.mp3', name: 'a.mp3');

void main() {
  late FakePlaybackFactory factory;
  setUp(() => factory = FakePlaybackFactory());

  MediaViewerItem clip(
    ImageProvider poster, {
    String? caption,
    ImageProvider? preview,
    Object? tag,
    String? label,
  }) => MediaViewerItem.video(
    poster,
    source: clipSource,
    caption: caption,
    preview: preview,
    tag: tag,
    semanticLabel: label,
  );

  /// Whether the poster of the page in view paints.
  Iterable<double> posterOpacities(WidgetTester tester, Finder poster) => [
    for (
      RenderObject? node = tester.renderObject(poster);
      node != null;
      node = node.parent
    )
      if (node is RenderOpacity) node.opacity,
  ];

  group('before the first play', () {
    testWidgets('arriving on a clip makes no engine and starts nothing: the '
        'poster and the play badge show', (tester) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [
        MediaViewerItem.image(poster),
        clip(poster),
      ], factory: factory);
      await pageBy(tester, 'Next');

      expect(factory.all, isEmpty);
      expect(find.byType(VideoPlayBadge), findsOneWidget);
      expect(find.byType(VideoPlayerControls), findsNothing);
      expect(find.byType(StratumBadge), findsNothing);
      expect(
        find.descendant(of: pageAt(2), matching: find.byType(RawImage)),
        findsOneWidget,
      );
    });

    testWidgets('a press on the badge starts it, and the badge goes', (
      tester,
    ) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [clip(poster)], factory: factory);
      await pressBadge(tester);

      final video = factory.videos.single;
      expect(video.source, clipSource);
      expect(video.value.isPlaying, isTrue);
      // It spins on until the clip moves.
      expect(find.byType(VideoPlayBadge), findsOneWidget);
      expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
      expect(find.byType(VideoPlayerControls), findsNothing);

      await moveOn(tester, video);

      expect(find.byType(VideoPlayBadge), findsNothing);
      expect(find.byType(VideoPlayerControls), findsOneWidget);
      expect(find.byKey(FakeVideoPlaybackController.viewKey), findsOneWidget);
    });

    testWidgets('a refused play leaves the badge', (tester) async {
      factory.onVideo = (video) => video.refusesPlay = true;
      final poster = await readyPicture(tester);
      await openClips(tester, [clip(poster)], factory: factory);
      await pressBadge(tester);

      expect(factory.videos.single.value.isPlaying, isFalse);
      expect(find.byType(VideoPlayBadge), findsOneWidget);
      expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
      expect(find.byType(VideoPlayerControls), findsNothing);
    });

    testWidgets('a drag that starts on the badge still pages', (tester) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [clip(poster), clip(poster)], factory: factory);
      await tester.drag(
        find.byType(MediaViewer),
        const Offset(-500, 0),
        warnIfMissed: false,
      );
      await settleClips(tester);

      expect(viewerOf(tester).index, 1);
      expect(factory.all, isEmpty);
    });

    testWidgets('the badge keeps its size and its place over a zoomed '
        'poster', (tester) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [clip(poster)], factory: factory);
      final before = tester.getRect(find.byType(VideoPlayBadge));
      viewerOf(tester).zoom.zoomIn();
      await settleClips(tester);

      expect(viewerOf(tester).zoom.isZoomed, isTrue);
      final after = tester.getRect(find.byType(VideoPlayBadge));
      expect(after.left, moreOrLessEquals(before.left, epsilon: 0.01));
      expect(after.width, moreOrLessEquals(before.width, epsilon: 0.01));
      await pressBadge(tester);
      expect(factory.videos.single.value.isPlaying, isTrue);
    });
  });

  group('the poster', () {
    testWidgets("a poster still loading shows the item's preview with no "
        "spinner, and the player's picture draws no second blur or fade over a "
        'poster already shown', (tester) async {
      // The clip still loads, so its player shows the poster.
      final gate = Completer<void>();
      factory.onVideo = (video) => video.loadGate = gate;
      final preview = await readyPicture(tester);
      final poster = PendingPicture();
      await openClips(tester, [
        clip(poster, preview: preview),
      ], factory: factory);

      final previewShown = find.descendant(
        of: pageAt(1),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is RawImage &&
              (widget.image?.isCloneOf(preview.image) ?? false),
        ),
      );
      expect(previewShown, findsOneWidget);
      expect(find.byType(StratumSpinnerIndeterminate), findsNothing);

      poster.arrive(await pictureOf(tester, width: 40, height: 30));
      await settleClips(tester);
      expect(previewShown, findsNothing);

      await tester.tapAt(tester.getCenter(find.byType(MediaViewer)));
      await tester.pump();
      final picture = find.byType(VideoPlayerPicture);
      expect(picture, findsOneWidget);
      expect(previewShown, findsNothing);
      expect(
        find.descendant(of: picture, matching: find.byType(RawImage)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: picture, matching: find.byType(FadeTransition)),
        findsNothing,
      );
    });

    testWidgets('a clip that loads after a press shows a clear poster under '
        'the spinner', (tester) async {
      final poster = await readyPicture(tester);
      final loader = ClipLoader();
      await openClips(tester, [
        MediaViewerItem.video(poster, file: loader.file()),
      ], factory: factory);
      await pressBadge(tester);

      final shown = find.descendant(
        of: pageAt(1),
        matching: find.byType(RawImage),
      );
      expect(loader.runs, hasLength(1));
      expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
      expect(shown, findsOneWidget);
      expect(posterOpacities(tester, shown), everyElement(1));
    });

    testWidgets('a poster that fails shows black under the badge, never the '
        'failed look of a picture', (tester) async {
      await openClips(tester, [clip(const BrokenPicture())], factory: factory);

      expect(find.byType(VideoPlayBadge), findsOneWidget);
      expect(find.text('Video unavailable'), findsNothing);
    });

    testWidgets('a drag to close shows the opener beside the clip, under no '
        'black sheet of the player', (tester) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [clip(poster)], factory: factory);
      await pressBadge(tester);
      await moveOn(tester, factory.videos.single);

      final grounds = tester.widgetList<ColoredBox>(
        find.descendant(
          of: find.byType(VideoPlayerPicture),
          matching: find.byType(ColoredBox),
        ),
      );
      expect([for (final box in grounds) box.color.a], everyElement(0));
    });

    testWidgets('a close while the clip plays flies the poster back', (
      tester,
    ) async {
      final poster = await readyPicture(tester);
      await openClips(
        tester,
        [clip(poster, tag: 'clip')],
        factory: factory,
        openerTag: 'clip',
        openerPicture: poster,
      );
      await pressBadge(tester);
      await moveOn(tester, factory.videos.single);
      expect(find.byType(VideoPlayerPicture), findsOneWidget);

      Navigator.of(tester.element(find.byType(MediaViewer))).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));

      expect(find.byType(VideoPlayerPicture), findsNothing);
      expect(find.byType(SharedElementFlightView), findsOneWidget);
      await settleClips(tester);
      expect(tester.takeException(), isNull);
    });
  });

  group('the first clip', () {
    testWidgets('the first clip starts with the viewer when the app asks, and '
        'no other does', (tester) async {
      final poster = await readyPicture(tester);
      await openClips(
        tester,
        [clip(poster), clip(poster)],
        factory: factory,
        startFirstClip: true,
      );
      expect(factory.videos.single.value.isPlaying, isTrue);

      await pageBy(tester, 'Next');
      expect(factory.videos, hasLength(1));
    });

    testWidgets('a first item that is a picture starts nothing later', (
      tester,
    ) async {
      final poster = await readyPicture(tester);
      await openClips(
        tester,
        [MediaViewerItem.image(poster), clip(poster)],
        factory: factory,
        startFirstClip: true,
      );
      await pageBy(tester, 'Next');

      expect(factory.all, isEmpty);
    });
  });

  group('one controller', () {
    testWidgets('paging away pauses it, and its controller is disposed of with '
        'the page', (tester) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [
        clip(poster),
        MediaViewerItem.image(poster),
      ], factory: factory);
      await pressBadge(tester);
      final video = factory.videos.single;
      await moveOn(tester, video);

      await tester.tap(iconButton('Next'));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      expect(video.commands.last, 'pause', reason: 'as the page leaves');
      expect(video.isDisposed, isFalse);

      await settleClips(tester);
      expect(video.isDisposed, isTrue);

      await pageBy(tester, 'Previous');
      expect(factory.videos, hasLength(1));
      expect(find.byType(VideoPlayBadge), findsOneWidget);
    });

    testWidgets('a fast page through five clips leaves no controller alive', (
      tester,
    ) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [
        for (var i = 0; i < 5; i++) clip(poster),
        MediaViewerItem.image(poster),
      ], factory: factory);
      for (var i = 0; i < 5; i++) {
        await tester.tapAt(tester.getCenter(find.byType(MediaViewer)));
        await tester.pump();
        viewerOf(tester).showItem(i + 1);
        await tester.pump();
      }
      await settleClips(tester);

      expect(factory.videos, hasLength(5));
      expect([
        for (final video in factory.videos) video.isDisposed,
      ], everyElement(isTrue));
    });

    testWidgets('a deleted clip stops', (tester) async {
      final poster = await readyPicture(tester);
      await openClips(
        tester,
        [clip(poster), MediaViewerItem.image(poster)],
        factory: factory,
        actions: [
          MediaViewerAction.ready(
            MediaViewerDeleteAction(
              onDelete: (_) async => true,
              confirm: false,
            ),
          ),
        ],
      );
      await pressBadge(tester);
      final video = factory.videos.single;
      await moveOn(tester, video);

      await tester.tap(iconButton('Delete'));
      await settleClips(tester);

      expect(video.commands, contains('pause'));
      expect(video.isDisposed, isTrue);
      expect(find.byType(VideoPlayerControls), findsNothing);
    });

    testWidgets('another item deleted leaves the clip playing', (tester) async {
      final poster = await readyPicture(tester);
      final first = MediaViewerItem.image(poster);
      await openClips(
        tester,
        [first, clip(poster)],
        factory: factory,
        initialIndex: 1,
      );
      await pressBadge(tester);
      final video = factory.videos.single;
      final viewer = viewerOf(tester);
      await viewer.runReady(
        MediaViewerDeleteAction(onDelete: (_) async => true, confirm: false),
        first,
        Rect.zero,
      );
      await settleClips(tester);

      expect(viewer.index, 0);
      expect(video.isDisposed, isFalse);
      expect(video.value.isPlaying, isTrue);
    });

    testWidgets('closing the viewer stops it', (tester) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [clip(poster)], factory: factory);
      await pressBadge(tester);
      final video = factory.videos.single;
      await moveOn(tester, video);

      Navigator.of(tester.element(find.byType(MediaViewer))).pop();
      await tester.pump();
      expect(video.value.isPlaying, isFalse, reason: 'as the close begins');

      await settleClips(tester);
      expect(find.byType(MediaViewer), findsNothing);
      expect(video.isDisposed, isTrue);
    });
  });

  group('the bar', () {
    for (final (what, caption, count) in const [
      ('a caption and siblings', 'Waves at dawn', 3),
      ('a caption alone', 'Waves at dawn', 1),
      ('siblings alone', null, 3),
      ('neither', null, 1),
    ]) {
      testWidgets("the bottom band never covers the player's bar: $what", (
        tester,
      ) async {
        const insets = EdgeInsets.only(top: 44, bottom: 34);
        final poster = await readyPicture(tester);
        await openClips(
          tester,
          [for (var i = 0; i < count; i++) clip(poster, caption: caption)],
          factory: factory,
          window: const Size(390, 844),
          insets: insets,
        );
        await pressBadge(tester);
        await moveOn(tester, factory.videos.single);

        final bar = tester.getRect(find.byType(VideoPlayerControls));
        final band = [
          for (final finder in [
            find.byType(MediaViewerCaption),
            find.byType(MediaViewerStrip),
          ])
            if (finder.evaluate().isNotEmpty) tester.getRect(finder).top,
          844 - insets.bottom,
        ].reduce((a, b) => a < b ? a : b);
        expect(bar.bottom, moreOrLessEquals(band, epsilon: 6.01));
        expect(bar.bottom, lessThanOrEqualTo(band));
      });
    }

    testWidgets('in a low window no side button lies on a control of the bar', (
      tester,
    ) async {
      final poster = await readyPicture(tester);
      await openClips(
        tester,
        [for (var i = 0; i < 3; i++) clip(poster, caption: 'Waves at dawn')],
        initialIndex: 1,
        factory: factory,
        window: const Size(844, 390),
      );
      await pressBadge(tester);
      await moveOn(tester, factory.videos.single);

      for (final side in ['Previous', 'Next']) {
        for (final control in ['Pause', 'Mute', 'Settings']) {
          expect(
            tester
                .getRect(iconButton(side))
                .overlaps(tester.getRect(iconButton(control))),
            isFalse,
            reason: '$side over $control',
          );
        }
      }
    });

    testWidgets('a mouse that leaves the viewer hides the bar of a clip that '
        'plays, and a move brings it back', (tester) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [clip(poster)], factory: factory);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(400, 300));
      await pressBadge(tester);
      await moveOn(tester, factory.videos.single);
      bool isShown() => tester
          .widget<VideoControlsOverlay>(find.byType(VideoControlsOverlay))
          .visibility
          .isShown;
      await mouse.moveTo(const Offset(410, 300));
      await tester.pump();
      expect(isShown(), isTrue);

      await mouse.moveTo(const Offset(-10, -10));
      await tester.pump();
      expect(isShown(), isFalse);

      await mouse.moveTo(const Offset(400, 300));
      await tester.pump();
      expect(isShown(), isTrue);
    });

    testWidgets('a mouse that leaves in a drag keeps the bar', (tester) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [clip(poster)], factory: factory);
      await pressBadge(tester);
      await moveOn(tester, factory.videos.single);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: const Offset(400, 300));
      await tester.pump();
      await mouse.down(const Offset(400, 300));
      await mouse.moveTo(const Offset(-10, 300));
      await tester.pump();

      expect(
        tester
            .widget<VideoControlsOverlay>(find.byType(VideoControlsOverlay))
            .visibility
            .isShown,
        isTrue,
      );
      await mouse.up();
    });

    testWidgets('the controls keep clear of a notch at the sides', (
      tester,
    ) async {
      final poster = await readyPicture(tester);
      await openClips(
        tester,
        [clip(poster)],
        factory: factory,
        window: const Size(844, 390),
        insets: const EdgeInsets.only(left: 59, right: 47, bottom: 21),
      );
      await pressBadge(tester);
      await moveOn(tester, factory.videos.single);

      expect(
        tester.getRect(iconButton('Pause')).left,
        greaterThanOrEqualTo(59),
      );
      expect(
        tester.getRect(iconButton('Settings')).right,
        lessThanOrEqualTo(844 - 47),
      );
    });

    testWidgets('keyboard and focus: Enter on Retry takes the focus back to '
        'the badge', (tester) async {
      final semantics = tester.ensureSemantics();
      factory.onVideo = (video) =>
          video.nextLoadFailure = const MediaPlaybackFailure(canRetry: true);
      final poster = await readyPicture(tester);
      await openClips(tester, [clip(poster, label: 'Waves')], factory: factory);
      final node =
          tester
              .widgetList<Focus>(find.byType(Focus))
              .map((focus) => focus.focusNode)
              .nonNulls
              .firstWhere((node) => node.debugLabel == 'MediaViewerClipSession')
            ..requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settleClips(tester);
      expect(find.text('Retry'), findsOneWidget);
      expect(node.hasPrimaryFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settleClips(tester);
      expect(find.byType(VideoPlayBadge), findsOneWidget);
      expect(node.hasPrimaryFocus, isTrue);
      semantics.dispose();
    });

    testWidgets('a tap brings back a bar that hid by itself, and the next one '
        'hides the chrome with it', (tester) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [clip(poster)], factory: factory);
      await pressBadge(tester);
      await moveOn(tester, factory.videos.single);
      final visibility = tester
          .widget<VideoControlsOverlay>(find.byType(VideoControlsOverlay))
          .visibility;
      bool chromeShown() => tester
          .widget<MediaViewerChromeFade>(
            find.byType(MediaViewerChromeFade).first,
          )
          .visibility
          .isShown;
      await tester.pump(const Duration(seconds: 3));
      expect(visibility.isShown, isFalse);

      await tester.tapAt(const Offset(400, 250));
      await settleClips(tester);
      expect(visibility.isShown, isTrue);
      expect(chromeShown(), isTrue);

      await tester.tapAt(const Offset(400, 250));
      await settleClips(tester);
      expect(chromeShown(), isFalse);
    });

    testWidgets('a failure shows in the bar, and Retry loads the clip again', (
      tester,
    ) async {
      factory.onVideo = (video) =>
          video.nextLoadFailure = const MediaPlaybackFailure(canRetry: true);
      final poster = await readyPicture(tester);
      await openClips(tester, [clip(poster)], factory: factory);
      await pressBadge(tester);

      expect(find.text('Video unavailable'), findsOneWidget);
      expect(find.byType(VideoPlayBadge), findsNothing);
      await tester.tap(find.text('Retry'));
      await settleClips(tester);

      expect(factory.videos.single.commands, ['play', 'load']);
      expect(find.byType(VideoPlayBadge), findsOneWidget);
    });
  });

  group('a viewer whose app rebuilds it with another factory', () {
    testWidgets('keeps the clip that plays', (tester) async {
      final poster = await readyPicture(tester);
      final shown = ValueNotifier<MediaPlaybackFactory?>(factory);
      addTearDown(shown.dispose);
      await embedClips(tester, [clip(poster)], shown);
      await pressBadge(tester);
      final video = factory.videos.single;
      await moveOn(tester, video);

      final other = FakePlaybackFactory();
      shown.value = other;
      await settleClips(tester);

      expect(video.isDisposed, isFalse);
      expect(video.value.isPlaying, isTrue);
      expect(find.byType(VideoPlayerControls), findsOneWidget);
      expect(other.calls, 0);
    });

    testWidgets('plays a clip not yet played from the newest one', (
      tester,
    ) async {
      final poster = await readyPicture(tester);
      final shown = ValueNotifier<MediaPlaybackFactory?>(factory);
      addTearDown(shown.dispose);
      await embedClips(tester, [clip(poster)], shown);
      final other = FakePlaybackFactory();
      shown.value = other;
      await settleClips(tester);
      await pressBadge(tester);

      expect(factory.calls, 0);
      expect(other.videos.single.value.isPlaying, isTrue);
    });

    testWidgets('lets go of the clip when there is none any more', (
      tester,
    ) async {
      final poster = await readyPicture(tester);
      final shown = ValueNotifier<MediaPlaybackFactory?>(factory);
      addTearDown(shown.dispose);
      await embedClips(tester, [clip(poster)], shown);
      await pressBadge(tester);
      await moveOn(tester, factory.videos.single);
      shown.value = null;
      await settleClips(tester);

      expect(factory.videos.single.isDisposed, isTrue);
      expect(find.byType(VideoPlayerControls), findsNothing);
      expect(find.byType(StratumBadge), findsOneWidget);
    });
  });

  group("the player's inputs", () {
    testWidgets("the item's tracks and starting track reach the player", (
      tester,
    ) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [
        MediaViewerItem.video(
          poster,
          source: clipSource,
          captionTracks: const [englishTrack, thaiTrack],
          initialCaptionTrack: thaiTrack,
        ),
      ], factory: factory);
      await pressBadge(tester);
      final video = factory.videos.single;
      await moveOn(tester, video);

      expect(video.value.captionTrack, thaiTrack);
      expect(find.text('สวัสดี'), findsOneWidget);
      expect(
        tester
            .widget<VideoPlayerControls>(find.byType(VideoPlayerControls))
            .captionTracks,
        [englishTrack, thaiTrack],
      );
    });

    testWidgets('an audio item offers no speed', (tester) async {
      await openClips(tester, const [
        MediaViewerItem.file(_sound),
      ], factory: factory);

      expect(find.byType(StratumInlineAudioPlayer), findsOneWidget);
      expect(find.byType(VideoSettingsButton), findsNothing);
      expect(iconButton('Settings'), findsNothing);
    });

    testWidgets("the player's words come from the app's one value", (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      const words = MediaPlayerLabels(play: 'Start', pause: 'Hold');
      final poster = await readyPicture(tester);
      await openClips(
        tester,
        [clip(poster, label: 'Waves'), const MediaViewerItem.file(_sound)],
        factory: factory,
        playerLabels: words,
      );
      expect(nodeOf(tester, 'Start, Waves'), isNotNull);

      await pressBadge(tester);
      await moveOn(tester, factory.videos.single);
      expect(iconButton('Hold'), findsOneWidget);

      await pageBy(tester, 'Next');
      expect(iconButton('Start'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('a volume set before the first play holds once it plays', (
      tester,
    ) async {
      await openClips(tester, const [
        MediaViewerItem.file(_sound),
      ], factory: factory);
      await tester
          .widget<StratumInlineAudioPlayer>(
            find.byType(StratumInlineAudioPlayer),
          )
          .controller
          .setVolume(0.4);
      await tester.tap(iconButton('Play'));
      await settleClips(tester);

      expect(factory.sounds.single.value.volume, 0.4);
    });

    testWidgets('a mute set before the first play holds once it plays', (
      tester,
    ) async {
      await openClips(tester, const [
        MediaViewerItem.file(_sound),
      ], factory: factory);
      await tester.tap(iconButton('Mute'));
      await tester.pump();
      await tester.tap(iconButton('Play'));
      await settleClips(tester);

      expect(factory.sounds.single.value.isMuted, isTrue);
      expect(iconButton('Unmute'), findsOneWidget);
    });
  });

  group('screen reader', () {
    testWidgets("screen reader: the clip is one group with the item's name, "
        'else its place, and its controls follow it', (tester) async {
      final semantics = tester.ensureSemantics();
      final poster = await readyPicture(tester);
      await openClips(tester, [
        clip(poster, label: 'Waves'),
        clip(poster),
      ], factory: factory);
      List<String> labels() => [
        for (final node in nodesOf(tester))
          if (node.label.isNotEmpty) node.label,
      ];

      expect(nodesNamed(tester, 'Waves'), hasLength(1));
      expect(labels().indexOf('Play, Waves'), labels().indexOf('Waves') + 1);

      await pressBadge(tester);
      await moveOn(tester, factory.videos.single);
      expect(nodesNamed(tester, 'Waves'), hasLength(1));
      final group = labels().indexOf('Waves');
      expect(labels().sublist(group + 1, group + 5), [
        'Playback position',
        'Pause',
        'Mute',
        'Settings',
      ]);

      await pageBy(tester, 'Next');
      expect(labels(), contains('Video 2 of 2'));
      expect(labels(), contains('Play, Video 2 of 2'));
      semantics.dispose();
    });

    for (final (what, item) in [
      ('a video', (ImageProvider poster) => clip(poster, label: 'Clip')),
      (
        'an audio item',
        (ImageProvider _) =>
            const MediaViewerItem.file(_sound, semanticLabel: 'Clip'),
      ),
    ]) {
      testWidgets("screen reader: a clip's group offers the same actions as a "
          'picture, each gone where the button is: $what', (tester) async {
        final semantics = tester.ensureSemantics();
        final poster = await readyPicture(tester);
        await openClips(
          tester,
          [
            MediaViewerItem.image(poster),
            item(poster),
            MediaViewerItem.image(poster),
          ],
          initialIndex: 1,
          factory: factory,
        );
        final zooms = what == 'a video';

        expect(nodesNamed(tester, 'Clip'), hasLength(1));
        expect(actionsOf(tester, 'Clip'), [
          'Next',
          'Previous',
          if (zooms) 'Zoom in',
          'Close',
        ]);

        viewerOf(tester).zoom.zoomIn();
        await settleClips(tester);
        expect(
          actionsOf(tester, 'Clip'),
          unorderedEquals([
            'Next',
            'Previous',
            if (zooms) ...['Zoom in', 'Zoom out'],
            'Close',
          ]),
        );
        semantics.dispose();
      });
    }
  });

  group('keyboard and focus', () {
    String focused() {
      String? name;
      void read(Element element) {
        final widget = element.widget;
        if (name != null) return;
        if (widget is Semantics && (widget.properties.label ?? '').isNotEmpty) {
          name = widget.properties.label;
        }
      }

      final context = FocusManager.instance.primaryFocus!.context! as Element;
      if (context.findAncestorWidgetOfExactType<MediaViewerStrip>() != null) {
        return 'strip';
      }
      if (context.findAncestorWidgetOfExactType<MediaScrubber>() != null) {
        return 'Playback position';
      }
      read(context);
      context.visitAncestorElements((element) {
        read(element);
        return name == null;
      });
      return name ?? '$context';
    }

    Future<List<String>> tabThrough(WidgetTester tester, int stops) async {
      final names = <String>[];
      for (var i = 0; i < stops; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        names.add(focused());
      }
      return names;
    }

    testWidgets('keyboard and focus: Tab goes top bar, clip controls, '
        'previous, next, thumbnails, for a video', (tester) async {
      final poster = await readyPicture(tester);
      final picture = MediaViewerItem.image(poster);
      await openClips(
        tester,
        [picture, clip(poster, label: 'Waves'), picture],
        initialIndex: 1,
        factory: factory,
      );
      // Zoom out is off at 1x.
      final before = await tabThrough(tester, 6);
      expect(before.sublist(1), [
        'Zoom in',
        'Play, Waves',
        'Previous',
        'Next',
        'strip',
      ]);

      await pressBadge(tester);
      await moveOn(tester, factory.videos.single);
      viewerOf(tester).keepFocusFromPage();
      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pump();
      final names = await tabThrough(tester, 14);
      final start = names.indexOf('Pause');
      expect(start, greaterThan(0));
      expect(names[start - 1], 'Zoom in');
      expect(names[start + 1], 'Playback position');
      expect(names.sublist(names.indexOf('Settings')).take(4), [
        'Settings',
        'Previous',
        'Next',
        'strip',
      ]);
    });

    testWidgets('keyboard and focus: Tab goes top bar, clip controls, '
        'previous, next, thumbnails, for an audio item', (tester) async {
      final poster = await readyPicture(tester);
      final picture = MediaViewerItem.image(poster);
      await openClips(
        tester,
        [picture, const MediaViewerItem.file(_sound), picture],
        initialIndex: 1,
        factory: factory,
      );
      final names = await tabThrough(tester, 8);
      final play = names.indexOf('Play');
      expect(play, greaterThan(0));
      expect(names.sublist(0, play), isNot(contains('Previous')));
      expect(
        names.indexOf('Previous'),
        greaterThan(names.lastIndexWhere((name) => name == 'Mute')),
      );
      expect(names.indexOf('Next'), names.indexOf('Previous') + 1);
      expect(names.indexOf('strip'), names.indexOf('Next') + 1);
    });

    testWidgets('keyboard and focus: Enter on the badge plays, the focus goes '
        "on to the bar's play button, and stays on the item after paging", (
      tester,
    ) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [
        clip(poster, label: 'Waves'),
        MediaViewerItem.image(poster),
      ], factory: factory);
      for (var i = 0; i < 10 && focused() != 'Play, Waves'; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(focused(), 'Play, Waves');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settleClips(tester);
      await moveOn(tester, factory.videos.single);
      expect(focused(), 'Pause');

      viewerOf(tester).showItem(1);
      await settleClips(tester);
      expect(factory.videos.single.isDisposed, isTrue);
      expectItemFocused();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await settleClips(tester);
      expect(viewerOf(tester).index, 0);
    });
  });

  testWidgets('the controller that waited is disposed of as the clip gets its '
      'own', (tester) async {
    final poster = await readyPicture(tester);
    await openClips(tester, [clip(poster)], factory: factory);
    final waiting = tester
        .widget<VideoPlayBadge>(find.byType(VideoPlayBadge))
        .controller;
    expect(waiting, isA<MediaViewerWaiting>());
    await pressBadge(tester);

    expect(waiting.isDisposed, isTrue);
  });

  testWidgets('a clip that starts pauses the one the app plays, and leaves no '
      'waiting controller in its place', (tester) async {
    final playing = FakePlaybackController();
    addTearDown(playing.dispose);
    await playing.play();
    final poster = await readyPicture(tester);
    await openClips(
      tester,
      [clip(poster)],
      factory: factory,
      startFirstClip: true,
    );

    expect(playing.value.isPlaying, isFalse);
    expect(factory.videos.single.value.isPlaying, isTrue);
    final shown = tester
        .widget<VideoPlayBadge>(find.byType(VideoPlayBadge))
        .controller;
    expect(shown, isNot(isA<MediaViewerWaiting>()));
    expect(shown, isA<MediaPlaybackController>());
  });
}
