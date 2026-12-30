import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media/stratum_media_ratio.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/thumb_hash_image.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_play_badge.dart';
import 'package:flutter_stratum_ui/src/themes/cover_picture.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/media_playback/fake_playback_controller.dart';
import '../../display/media/fake_picture.dart';
import 'media_player_host.dart';
import 'video_full_screen_host.dart';
import 'video_player_host.dart';

const _hash = '3OcRJYB4d3h/iIeHeEh3eIhw+j2w';

const Key _view = FakeVideoPlaybackController.viewKey;

Size _sizeOf(WidgetTester tester, Finder finder) => tester.getSize(finder);

Finder _player() => find.byWidgetPredicate(
  (widget) => widget.runtimeType.toString() == 'StratumVideoPlayer',
);

/// The pictures drawn: the poster, and the blur of its hash.
Finder _images(bool Function(ImageProvider image) test) =>
    find.byWidgetPredicate((widget) => widget is Image && test(widget.image));

Finder _blur() => _images((image) => image is ThumbHashImage);

Finder _poster() => find.byType(RawImage);

/// The poster's picture, once decoded.
Finder _drawnPoster(ui.Image image) => find.byWidgetPredicate(
  (widget) =>
      widget is RawImage &&
      widget.image != null &&
      widget.image!.isCloneOf(image),
);

Widget _still(Widget child, {double? width = 280, bool reduced = false}) =>
    playerHost(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
          child: child,
        ),
      ),
      width: width,
    );

void main() {
  testWidgets('the poster and the video sit whole inside the ratio on black', (
    tester,
  ) async {
    final image = await pictureOf(tester, width: 16, height: 9);
    final controller = idleVideo()..pictureSize = const Size(1600, 900);
    await tester.pumpWidget(
      _still(video(controller, poster: ReadyPicture(image))),
    );

    expect(_sizeOf(tester, _player()), const Size(280, 210));
    expect(
      tester.widget<CoverPicture>(find.byType(CoverPicture)).fit,
      BoxFit.contain,
    );
    expect(_sizeOf(tester, _poster()), const Size(280, 210));
    expect(
      find.byWidgetPredicate(
        (widget) => widget is ColoredBox && widget.color == Colors.black,
      ),
      findsOneWidget,
    );

    await controller.play();
    controller.reportPosition(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(_sizeOf(tester, find.byKey(_view)), const Size(280, 157.5));
    expect(tester.getCenter(find.byKey(_view)), tester.getCenter(_player()));
  });

  testWidgets('a clip loaded before any press keeps the poster, and a paused '
      'one keeps its frame', (tester) async {
    final image = await pictureOf(tester);
    final controller = idleVideo();
    await tester.pumpWidget(
      _still(video(controller, poster: ReadyPicture(image))),
    );

    await controller.load();
    await tester.pumpAndSettle();
    expect(find.byKey(_view), findsNothing);

    await controller.play();
    controller.reportPosition(const Duration(seconds: 1));
    await controller.pause();
    await tester.pumpAndSettle();
    expect(find.byKey(_view), findsOneWidget);
    expect(_poster(), findsNothing);
  });

  testWidgets('with no poster a loaded clip shows its first frame', (
    tester,
  ) async {
    final controller = idleVideo();
    await tester.pumpWidget(_still(video(controller)));
    expect(find.byKey(_view), findsNothing);

    await controller.load();
    await tester.pumpAndSettle();

    expect(find.byKey(_view), findsOneWidget);
  });

  testWidgets('a swapped controller shows the poster again', (tester) async {
    final image = await pictureOf(tester);
    final poster = ReadyPicture(image);
    final played = idleVideo();
    await tester.pumpWidget(_still(video(played, poster: poster)));
    await played.play();
    played.reportPosition(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    final next = readyVideo(wasPlayed: false);
    await tester.pumpWidget(_still(video(next, poster: poster)));

    expect(find.byKey(_view), findsNothing);
  });

  testWidgets('the box keeps its size at the first frame', (tester) async {
    final controller = idleVideo()..pictureSize = const Size(100, 300);
    await tester.pumpWidget(_still(video(controller)));
    final idle = _sizeOf(tester, _player());

    await controller.play();
    controller.reportPosition(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(_sizeOf(tester, _player()), idle);
  });

  testWidgets('each ratio has its portrait form', (tester) async {
    final controller = idleVideo();
    for (final ratio in StratumMediaRatio.values) {
      for (final portrait in [false, true]) {
        await tester.pumpWidget(
          _still(
            video(controller, ratio: ratio, portrait: portrait),
            width: 100,
          ),
        );
        expect(
          _sizeOf(tester, _player()).height,
          moreOrLessEquals(100 / ratio.aspectOf(portrait: portrait)),
          reason: '$ratio, portrait $portrait',
        );
      }
    }
  });

  testWidgets('a custom size between two steps draws the box at that size, '
      'with the picture whole on black', (tester) async {
    final controller = idleVideo()..pictureSize = const Size(1600, 900);
    await tester.pumpWidget(
      _still(
        video(controller, customWidth: 380, customHeight: 250),
        width: null,
      ),
    );
    await controller.play();
    controller.reportPosition(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(_sizeOf(tester, _player()), const Size(380, 250));
    expect(_sizeOf(tester, find.byKey(_view)), const Size(380, 213.75));
    final frame = find.byType(IconButtonFrame).first;
    expect(_sizeOf(tester, frame).height, 32);
  });

  testWidgets('a custom width alone keeps the ratio', (tester) async {
    await tester.pumpWidget(
      _still(video(idleVideo(), customWidth: 400), width: null),
    );

    expect(_sizeOf(tester, _player()), const Size(400, 300));
  });

  testWidgets('the placeholder icon leaves the middle to the play badge, and '
      'hides under a poster or a picture', (tester) async {
    final icon = find.byIcon(PhosphorIconsFill.filmStrip);
    final controller = idleVideo();
    await tester.pumpWidget(_still(video(controller)));
    expect(icon, findsNothing);
    // The press on the middle of the empty picture plays.
    await tester.tapAt(tester.getCenter(_player()));
    expect(controller.commands, ['play']);
    controller.value = controller.value.copyWith(
      phase: MediaPlaybackPhase.failed,
      failure: const MediaPlaybackFailure(canRetry: true),
      isPlaying: false,
    );
    await tester.pumpAndSettle();
    expect(icon, findsNothing);
    // A reload after a play draws it under the bar, where a press goes through.
    controller.value = const MediaPlaybackValue(
      phase: MediaPlaybackPhase.loading,
      position: Duration(seconds: 1),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(icon, findsOneWidget);
    expect(
      find.ancestor(of: icon, matching: find.byType(IconButtonFrame)),
      findsNothing,
    );

    final image = await pictureOf(tester);
    await tester.pumpWidget(
      _still(video(controller, poster: ReadyPicture(image))),
    );
    expect(icon, findsNothing);

    await tester.pumpWidget(_still(video(controller)));
    await controller.play();
    controller.reportPosition(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(icon, findsNothing);
  });

  testWidgets('under a bar with no failure an empty picture draws its icon: '
      'full screen before the first play, and a reload after it', (
    tester,
  ) async {
    final icon = find.byIcon(PhosphorIconsFill.filmStrip);
    final controller = idleVideo();
    await tester.pumpWidget(fullScreenApp(video(controller)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.pumpAndSettle();
    expect(exitButton, findsOneWidget);
    expect(icon, findsOneWidget);

    await tester.tap(exitButton);
    await tester.pumpAndSettle();
    await controller.play();
    controller.reportPosition(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(icon, findsNothing);
    controller.value = controller.value.copyWith(
      phase: MediaPlaybackPhase.loading,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(icon, findsOneWidget);
  });

  testWidgets('a failure draws no icon at any size, on the page and in full '
      'screen', (tester) async {
    final icon = find.byIcon(PhosphorIconsFill.filmStrip);
    for (final (width, height) in const [(200.0, 120.0), (640.0, 360.0)]) {
      final reason = '$width x $height';
      final controller = idleVideo()
        ..value = const MediaPlaybackValue(
          phase: MediaPlaybackPhase.failed,
          failure: MediaPlaybackFailure(canRetry: true),
        );
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        fullScreenApp(
          video(controller, customWidth: width, customHeight: height),
        ),
      );
      await tester.pumpAndSettle();
      expect(icon, findsNothing, reason: reason);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.pumpAndSettle();
      expect(exitButton, findsOneWidget, reason: reason);
      expect(icon, findsNothing, reason: reason);
      await tester.tap(exitButton);
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a video with no engine shows its message and no retry', (
    tester,
  ) async {
    final controller = idleVideo();
    controller.value = controller.value.copyWith(
      phase: MediaPlaybackPhase.failed,
      failure: const MediaPlaybackFailure(canRetry: false),
    );
    await tester.pumpWidget(_still(video(controller)));
    await tester.pumpAndSettle();

    expect(find.text('Video unavailable'), findsOneWidget);
    expect(find.byType(StratumButton), findsNothing);
    expect(controller.commands, isEmpty);
  });

  testWidgets("a poster's hash shows its blur on the first frame, whole "
      'inside the ratio, with no spinner', (tester) async {
    await tester.pumpWidget(
      _still(video(idleVideo(), poster: PendingPicture(), thumbHash: _hash)),
    );

    expect(tester.widget<Image>(_blur()).fit, BoxFit.contain);
    expect(_sizeOf(tester, _blur()), const Size(280, 210));
    expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
  });

  testWidgets('the poster fades in over the blur', (tester) async {
    final image = await pictureOf(tester);
    final poster = PendingPicture();
    await tester.pumpWidget(
      _still(video(idleVideo(), poster: poster, thumbHash: _hash)),
    );

    poster.arrive(image);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    expect(_blur(), findsOneWidget);
    expect(_drawnPoster(image), findsOneWidget);
    await tester.pumpAndSettle();
    expect(_blur(), findsNothing);
    expect(_drawnPoster(image), findsOneWidget);
  });

  testWidgets('reduced motion: the poster replaces the blur at once', (
    tester,
  ) async {
    final image = await pictureOf(tester);
    final poster = PendingPicture();
    await tester.pumpWidget(
      _still(
        video(idleVideo(), poster: poster, thumbHash: _hash),
        reduced: true,
      ),
    );

    poster.arrive(image);
    await tester.pump();

    expect(_drawnPoster(image), findsOneWidget);
    expect(_blur(), findsNothing);
  });

  testWidgets('a hash with no poster, and one that does not decode, leave the '
      'box black', (tester) async {
    await tester.pumpWidget(_still(video(idleVideo(), thumbHash: _hash)));
    expect(find.byType(Image), findsNothing);

    await tester.pumpWidget(
      _still(video(idleVideo(), poster: PendingPicture(), thumbHash: '!!')),
    );
    expect(_blur(), findsNothing);
    expect(find.byIcon(PhosphorIconsFill.filmStrip), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('with no hash the box stays black until the poster arrives, '
      'with no spinner', (tester) async {
    final image = await pictureOf(tester);
    final poster = PendingPicture();
    await tester.pumpWidget(_still(video(idleVideo(), poster: poster)));

    expect(_drawnPoster(image), findsNothing);
    expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
    expect(find.byIcon(PhosphorIconsFill.filmStrip), findsNothing);

    poster.arrive(image);
    await tester.pumpAndSettle();
    expect(_drawnPoster(image), findsOneWidget);
  });

  testWidgets('a poster that fails leaves the box black', (tester) async {
    for (final hash in [null, _hash]) {
      final poster = PendingPicture();
      await tester.pumpWidget(
        _still(video(idleVideo(), poster: poster, thumbHash: hash)),
      );

      poster.fail();
      await tester.pumpAndSettle();

      expect(_blur(), findsNothing);
      expect(find.byIcon(PhosphorIconsFill.filmStrip), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a clip that loads after a press shows a clear poster under the '
      'spinner', (tester) async {
    final image = await pictureOf(tester);
    final controller = idleVideo()..loadGate = Completer<void>();
    await tester.pumpWidget(
      _still(video(controller, poster: ReadyPicture(image), thumbHash: _hash)),
    );

    await tester.tap(
      find.byType(VideoPlayBadge),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump();

    expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
    expect(_drawnPoster(image), findsOneWidget);
    expect(_blur(), findsNothing);
    expect(find.byType(ImageFiltered), findsNothing);
    controller.loadGate!.complete();
    await tester.pump();
    controller.reportPosition(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  });

  testWidgets('screen reader: the wait for a poster adds nothing', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    Iterable<String> read() => tester.semantics
        .simulatedAccessibilityTraversal()
        .map((node) => '${node.label}|${node.value}');
    final controller = idleVideo();
    await tester.pumpWidget(_still(video(controller)));
    final bare = read().toList();

    await tester.pumpWidget(
      _still(video(controller, poster: PendingPicture(), thumbHash: _hash)),
    );

    expect(read(), bare);
    semantics.dispose();
  });

  testWidgets('a clip that has played and stands at its start keeps its frame '
      'on a player that comes', (tester) async {
    final image = await pictureOf(tester);
    final controller = readyVideo();
    final player = video(controller, poster: ReadyPicture(image));
    await controller.play();
    await controller.seek(const Duration(seconds: 1));
    await controller.pause();
    await controller.seek(Duration.zero);

    await tester.pumpWidget(_still(player));
    await tester.pump();

    expect(find.byKey(FakeVideoPlaybackController.viewKey), findsOneWidget);
    expect(_poster(), findsNothing);
  });
}
