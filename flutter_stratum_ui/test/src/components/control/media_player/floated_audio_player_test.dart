import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/thumb_hash_image.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_play_button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_player_sizing.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_time_text.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_vertical.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/announce_recorder.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/media_playback/fake_playback_controller.dart';
import '../../display/media/fake_picture.dart';
import 'floated_audio_player_host.dart';
import 'media_player_host.dart';

const _hash = '3OcRJYB4d3h/iIeHeEh3eIhw+j2w';

/// Whether the desktop layout is the one drawn: it alone draws the volume.
bool _isDesktop() => button('Mute').evaluate().isNotEmpty;

/// The name of the control that has the focus.
String? _focused(WidgetTester tester) {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  final frame = context.findAncestorWidgetOfExactType<IconButtonFrame>();
  if (frame != null) return frame.semanticLabel;
  final track = context.findAncestorWidgetOfExactType<StratumTrackHorizontal>();
  if (track != null) return track.semanticLabel;
  return context.findAncestorWidgetOfExactType<TextField>() == null
      ? 'Retry'
      : 'field';
}

/// The names the focus takes, Tab by Tab, from the first control on.
Future<List<String?>> _tabOrder(WidgetTester tester, int stops) async {
  final names = <String?>[];
  for (var stop = 0; stop < stops; stop++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    names.add(_focused(tester));
  }
  return names;
}

void main() {
  testWidgets("both tracks of the floated player take the bare slider's "
      'colors', (tester) async {
    await wideScreen(tester);
    for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
      await tester.pumpWidget(
        playerHost(
          theme: theme,
          width: null,
          floated(readyController(), platform: desktop, customWidth: 1366),
        ),
      );
      await tester.pumpAndSettle();
      expect(tracks, findsNWidgets(2));

      for (var track = 0; track < 2; track++) {
        Color? layer(Key key) => tester
            .widget<ContainerLayout>(
              find.descendant(of: tracks.at(track), matching: find.byKey(key)),
            )
            .style
            ?.backgroundColor;
        expect(
          (layer(railKey), layer(fillKey)),
          (
            theme.color.background.defaults.surfaceStrong,
            theme.color.button.filled.normal,
          ),
          reason: 'track $track',
        );
      }
    }
  });

  testWidgets('the player takes the box its parent gives and makes no '
      'overlay', (tester) async {
    await tester.pumpWidget(
      playerHost(
        width: null,
        SizedBox(
          width: 400,
          height: 300,
          child: Align(
            alignment: Alignment.bottomLeft,
            child: floated(readyController()),
          ),
        ),
      ),
    );

    final box = tester.getRect(floatedPlayer);
    final parent = tester.getRect(
      find.ancestor(of: floatedPlayer, matching: find.byType(SizedBox)).first,
    );
    expect(box.bottomLeft, parent.bottomLeft);
    expect(box.width, 400);
    expect(box.height, lessThan(200));
    expect(find.byType(CompositedTransformFollower), findsNothing);

    await wideScreen(tester);
    await tester.pumpWidget(playerHost(width: 900, floated(readyController())));
    expect(tester.getSize(floatedPlayer).height, 80);
  });

  testWidgets('close shows only with its callback, and runs it once', (
    tester,
  ) async {
    await tester.pumpWidget(playerHost(floated(readyController())));
    expect(button('Close'), findsNothing);

    var closes = 0;
    await tester.pumpWidget(
      playerHost(floated(readyController(), onClose: () => closes++)),
    );
    await tester.tap(button('Close'));

    expect(closes, 1);
  });

  testWidgets('the layout turns at its own width', (tester) async {
    await wideScreen(tester);
    for (final (width, isDesktop) in [(839.0, false), (840.0, true)]) {
      await tester.pumpWidget(
        playerHost(width: width, floated(readyController())),
      );

      expect(_isDesktop(), isDesktop, reason: '$width');
    }
  });

  testWidgets('a forced layout ignores the width', (tester) async {
    await wideScreen(tester);
    await tester.pumpWidget(
      playerHost(width: 1000, floated(readyController(), platform: mobile)),
    );
    expect(_isDesktop(), isFalse);

    await tester.pumpWidget(
      playerHost(width: 700, floated(readyController(), platform: desktop)),
    );
    expect(_isDesktop(), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a custom width between the two layouts draws the player at '
      'that width, with the layout that width picks', (tester) async {
    await wideScreen(tester);
    for (final (width, isDesktop) in [(500.0, false), (900.0, true)]) {
      await tester.pumpWidget(
        playerHost(
          width: null,
          floated(
            readyController(),
            customWidth: width,
            onClose: noop,
            track: longTitle,
          ),
        ),
      );

      expect(tester.getSize(floatedPlayer).width, width);
      expect(_isDesktop(), isDesktop);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('it fits a small phone with margins, at twice the text size '
      'too', (tester) async {
    for (final scale in [1.0, 2.0]) {
      await tester.pumpWidget(
        playerHost(
          width: 288,
          textScale: scale,
          floated(
            readyController(duration: const Duration(hours: 2)),
            onClose: noop,
            track: longTitle,
          ),
        ),
      );

      expect(tester.takeException(), isNull, reason: '$scale');
      expect(tester.getSize(floatedPlayer).width, 288);
    }
  });

  testWidgets('under a parent with no set width it takes its drawn width, and '
      'a parent that asks for its size gets a true answer', (tester) async {
    await wideScreen(tester);
    await tester.pumpWidget(
      playerHost(
        width: null,
        UnconstrainedBox(child: floated(readyController())),
      ),
    );
    expect(tester.getSize(floatedPlayer).width, 320);

    await tester.pumpWidget(
      playerHost(width: null, AlertDialog(content: floated(readyController()))),
    );
    expect(tester.takeException(), isNull);

    for (final (width, scale, failed) in [
      (320.0, 1.0, false),
      (320.0, 2.0, false),
      (900.0, 1.0, false),
      (900.0, 2.0, false),
      (320.0, 1.0, true),
      (288.0, 2.0, true),
      (900.0, 1.0, true),
    ]) {
      final controller = readyController();
      if (failed) {
        controller.value = controller.value.copyWith(
          phase: MediaPlaybackPhase.failed,
        );
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        playerHost(width: width, textScale: scale, floated(controller)),
      );
      final natural = tester.getSize(floatedPlayer).height;

      await tester.pumpWidget(
        playerHost(
          width: width,
          textScale: scale,
          IntrinsicHeight(child: floated(controller)),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(floatedPlayer).height,
        moreOrLessEquals(natural, epsilon: 1),
        reason: '$width $scale $failed',
      );
    }
  });

  testWidgets('with one of back and next the other is disabled; with neither '
      'both are gone', (tester) async {
    final semantics = tester.ensureSemantics();
    var backs = 0;
    await tester.pumpWidget(
      playerHost(
        floated(readyController(), onBack: () => backs++, onNext: null),
      ),
    );
    await tester.tap(button('Previous'));
    expect(backs, 1);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Next')),
      isSemantics(label: 'Next', isButton: true, isEnabled: false),
    );

    await tester.pumpWidget(
      playerHost(floated(readyController(), onBack: null, onNext: null)),
    );
    expect(button('Previous'), findsNothing);
    expect(button('Next'), findsNothing);
    semantics.dispose();
  });

  testWidgets('back and next take the regular weight', (tester) async {
    await tester.pumpWidget(playerHost(floated(readyController())));

    expect(find.byIcon(PhosphorIconsRegular.skipBack), findsOneWidget);
    expect(find.byIcon(PhosphorIconsRegular.skipForward), findsOneWidget);
  });

  testWidgets('the cover shows on the desktop layout alone, and none without '
      'one', (tester) async {
    await wideScreen(tester);
    final picture = ReadyPicture(await pictureOf(tester));
    await tester.pumpWidget(playerHost(width: 900, floated(readyController())));
    expect(find.byType(StratumImage), findsNothing);

    await tester.pumpWidget(
      playerHost(width: 900, floated(readyController(), cover: picture)),
    );
    expect(tester.getSize(find.byType(StratumImage)), const Size(80, 80));

    await tester.pumpWidget(
      playerHost(floated(readyController(), cover: picture)),
    );
    expect(find.byType(StratumImage), findsNothing);
  });

  testWidgets('with the volume flag off no volume shows', (tester) async {
    await wideScreen(tester);
    await tester.pumpWidget(
      playerHost(width: 900, floated(readyController(), showVolume: false)),
    );

    expect(button('Mute'), findsNothing);
    expect(tracks, findsOneWidget);
  });

  testWidgets('the volume track stays beside the button, and drags the '
      'volume', (tester) async {
    await wideScreen(tester);
    final controller = readyController();
    await tester.pumpWidget(playerHost(width: 900, floated(controller)));

    expect(tracks, findsNWidgets(2));
    final track = tester.getRect(tracks.last);
    expect(track.width, 100);
    await tester.tapAt(Offset(track.left + track.width / 4, track.center.dy));
    await tester.pumpAndSettle();

    expect(controller.value.volume, moreOrLessEquals(0.25, epsilon: 0.1));
  });

  testWidgets('a volume dragged to zero unmutes at the volume from before', (
    tester,
  ) async {
    await wideScreen(tester);
    final controller = readyController();
    await tester.pumpWidget(playerHost(width: 900, floated(controller)));
    final track = tester.getRect(tracks.last);

    await tester.dragFrom(track.center, Offset(-track.width, 0));
    await tester.pumpAndSettle();
    expect(controller.value.volume, 0);
    await tester.tap(button('Unmute'));
    await tester.pumpAndSettle();

    expect(controller.value.volume, 1);
  });

  testWidgets('where the volume cannot be set the track goes and the button '
      'stays', (tester) async {
    await wideScreen(tester);
    final controller = FakePlaybackController(canSetVolume: false)
      ..value = const MediaPlaybackValue(
        phase: MediaPlaybackPhase.ready,
        duration: Duration(seconds: 100),
      );
    addTearDown(controller.dispose);
    await tester.pumpWidget(playerHost(width: 900, floated(controller)));

    expect(button('Mute'), findsOneWidget);
    expect(tracks, findsOneWidget);
  });

  testWidgets('hover and focus open no slider', (tester) async {
    await wideScreen(tester);
    await tester.pumpWidget(
      playerHost(
        width: 900,
        FocusScope(autofocus: true, child: floated(readyController())),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    await mouse.moveTo(tester.getCenter(button('Mute')));
    await tester.pumpAndSettle();
    expect(find.byType(StratumTrackVertical), findsNothing);
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();

    expect((await _tabOrder(tester, 5)).last, 'Mute');
    expect(find.byType(StratumTrackVertical), findsNothing);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a hash with no cover draws what no hash does', (tester) async {
    await wideScreen(tester);
    await tester.pumpWidget(playerHost(width: 900, floated(readyController())));
    final bare = tester.getRect(find.text('The story behind Inter'));

    await tester.pumpWidget(
      playerHost(width: 900, floated(readyController(), thumbHash: _hash)),
    );

    expect(find.byType(StratumImage), findsNothing);
    expect(tester.getRect(find.text('The story behind Inter')), bare);
  });

  testWidgets("a cover's hash shows its blur, and no spinner, while the cover "
      'loads, on the desktop layout', (tester) async {
    await wideScreen(tester);
    final picture = PendingPicture();
    await tester.pumpWidget(
      playerHost(
        width: 900,
        floated(readyController(), cover: picture, thumbHash: _hash),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();

    final image = tester.widget<StratumImage>(find.byType(StratumImage));
    expect(image.thumbHash, _hash);
    expect(
      find.descendant(
        of: find.byType(StratumImage),
        matching: find.byType(CircularProgressIndicator),
      ),
      findsNothing,
    );
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Image && widget.image is ThumbHashImage,
      ),
      findsOneWidget,
    );

    picture.arrive(await pictureOf(tester));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a new title is told once; the same title again is not; the '
      'first title is not', (tester) async {
    final announced = announceRecorder(tester);
    final controller = readyController();
    for (final title in ['First', 'First', 'Second', 'Second']) {
      await tester.pumpWidget(playerHost(floated(controller, track: title)));
      await tester.pumpAndSettle();
    }

    expect(announced, ['Second']);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('a long title stays on one line and is read whole, on both '
      'layouts and at twice the text size', (tester) async {
    await wideScreen(tester);
    final semantics = tester.ensureSemantics();
    for (final (width, scale) in [
      (320.0, 1.0),
      (320.0, 2.0),
      (900.0, 1.0),
      (900.0, 2.0),
    ]) {
      await tester.pumpWidget(
        playerHost(
          width: width,
          textScale: scale,
          floated(readyController(), track: longTitle),
        ),
      );
      final title = tester.renderObject<RenderParagraph>(find.text(longTitle));

      expect(tester.takeException(), isNull, reason: '$width $scale');
      expect(title.didExceedMaxLines, isTrue, reason: '$width $scale');
      expect(find.bySemanticsLabel(RegExp(longTitle)), findsOneWidget);
    }
    semantics.dispose();
  });

  testWidgets('a floated and an inline player on one controller both follow '
      'it and throw nothing', (tester) async {
    await wideScreen(tester);
    final controller = readyController();
    await tester.pumpWidget(
      playerHost(
        width: 320,
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            floated(controller),
            StratumInlineAudioPlayer(
              controller: controller,
              semanticLabel: 'Article audio',
            ),
          ],
        ),
      ),
    );

    await tester.tap(button('Play').first);
    await tester.pumpAndSettle();

    expect(button('Pause'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Tab follows the drawn order of the desktop layout', (
    tester,
  ) async {
    await wideScreen(tester);
    for (final scale in [1.0, 2.0]) {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        playerHost(
          width: 900,
          textScale: scale,
          FocusScope(
            autofocus: true,
            child: floated(readyController(), onClose: noop),
          ),
        ),
      );

      expect(await _tabOrder(tester, 7), [
        'Previous',
        'Play',
        'Next',
        'Playback position',
        'Mute',
        'Volume',
        'Close',
      ], reason: '$scale');
    }
  });

  testWidgets('Tab follows the drawn order of the mobile layout', (
    tester,
  ) async {
    await tester.pumpWidget(
      playerHost(
        FocusScope(
          autofocus: true,
          child: floated(readyController(), onClose: noop),
        ),
      ),
    );

    expect(await _tabOrder(tester, 5), [
      'Previous',
      'Next',
      'Play',
      'Close',
      'Playback position',
    ]);
  });

  testWidgets('a Retry button takes the place of play in the Tab order, and '
      'back, next, and close stay', (tester) async {
    await wideScreen(tester);
    for (final (width, order) in [
      (320.0, ['Previous', 'Next', 'Retry', 'Close']),
      (900.0, ['Previous', 'Retry', 'Next', 'Close']),
    ]) {
      final controller = readyController()
        ..value = const MediaPlaybackValue(phase: MediaPlaybackPhase.failed);
      controller.value = controller.value.copyWith(
        failure: const MediaPlaybackFailure(canRetry: true),
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        playerHost(
          width: width,
          FocusScope(
            autofocus: true,
            child: floated(controller, onClose: noop),
          ),
        ),
      );

      expect(find.text('Audio unavailable'), findsOneWidget);
      expect(tracks, findsNothing);
      expect(await _tabOrder(tester, 4), order, reason: '$width');

      await tester.tap(retry);
      await tester.pumpAndSettle();
      expect(controller.commands, contains('load'));
    }
  });

  testWidgets('a new position rebuilds the time and the scrubber alone', (
    tester,
  ) async {
    final controller = readyController();
    await tester.pumpWidget(playerHost(floated(controller)));
    final builds = <Type, int>{};
    debugOnRebuildDirtyWidget = (element, _) => builds.update(
      element.widget.runtimeType,
      (count) => count + 1,
      ifAbsent: () => 1,
    );
    addTearDown(() => debugOnRebuildDirtyWidget = null);

    for (var second = 1; second <= 10; second++) {
      controller.value = controller.value.copyWith(
        position: Duration(seconds: second),
      );
      await tester.pump();
    }
    debugOnRebuildDirtyWidget = null;

    expect(builds[MediaPlayButton], isNull);
    expect(builds[IconButtonFrame], isNull);
    expect(builds[MediaTimeText], 10);
  });

  testWidgets('each layout draws the design lengths', (tester) async {
    await wideScreen(tester);
    final picture = ReadyPicture(await pictureOf(tester));
    await tester.pumpWidget(playerHost(floated(readyController())));
    var box = tester.getRect(floatedPlayer);

    expect(box.height, 112);
    expect(tester.getRect(find.text('Changelog')).left - box.left, 16);
    expect(box.right - tester.getRect(button('Play')).right, 12);

    await tester.pumpWidget(
      playerHost(
        width: 1366,
        floated(readyController(), cover: picture, onClose: noop),
      ),
    );
    box = tester.getRect(floatedPlayer);

    expect(box.height, 80);
    expect(tester.getRect(find.text('Changelog')).left - box.left, 100);
    expect(tester.getSize(button('Play')), const Size(48, 48));
    expect(tester.getSize(button('Mute')), const Size(40, 40));
    expect(box.right - tester.getRect(button('Close')).right, 24);
  });

  testWidgets('a press on the spinner of a load pauses it', (tester) async {
    final controller = readyController()
      ..value = const MediaPlaybackValue(
        phase: MediaPlaybackPhase.loading,
        isPlaying: true,
      );
    await tester.pumpWidget(playerHost(floated(controller)));

    await tester.tap(button('Pause'));

    expect(controller.commands, ['pause']);
  });

  testWidgets('a failure with no retry shows the message and no Retry', (
    tester,
  ) async {
    await wideScreen(tester);
    for (final width in [320.0, 900.0]) {
      final controller = readyController()
        ..value = const MediaPlaybackValue(phase: MediaPlaybackPhase.failed);
      await tester.pumpWidget(playerHost(width: width, floated(controller)));

      expect(find.text('Audio unavailable'), findsOneWidget);
      expect(retry, findsNothing);
      expect(button('Next'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a right-to-left app mirrors the bar and leaves both tracks as '
      'they are', (tester) async {
    await wideScreen(tester);
    final controller = readyController();
    await tester.pumpWidget(
      playerHost(
        width: 900,
        textDirection: TextDirection.rtl,
        floated(controller),
      ),
    );

    expect(
      tester.getCenter(button('Mute')).dx,
      lessThan(tester.getCenter(button('Play')).dx),
    );
    final volume = tester.getRect(tracks.last);
    await tester.tapAt(volume.centerRight - const Offset(20, 0));
    await tester.pumpAndSettle();
    expect(controller.value.volume, greaterThan(0.5));
  });

  testWidgets('a desktop layout with little room drops the volume track, the '
      "title's floor, the cover, then the volume button, and keeps the rest", (
    tester,
  ) async {
    await wideScreen(tester);
    final picture = ReadyPicture(await pictureOf(tester));
    for (final scale in [1.0, 2.0]) {
      var had = <bool>[false, false, false];
      var narrowedUnderCover = false;
      for (var width = 288.0; width <= 1200; width += 4) {
        final controller = readyController(duration: const Duration(hours: 2));
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          playerHost(
            width: width,
            textScale: scale,
            floated(
              controller,
              platform: desktop,
              cover: picture,
              track: longTitle,
              onClose: noop,
            ),
          ),
        );
        final reason = '$width x$scale';
        expect(tester.takeException(), isNull, reason: reason);
        final box = tester.getRect(floatedPlayer);
        expect(
          tester
              .renderObject<RenderBox>(floatedPlayer)
              .getMinIntrinsicHeight(width),
          moreOrLessEquals(box.height, epsilon: 0.5),
          reason: reason,
        );
        for (final kept in [
          button('Previous'),
          button('Play'),
          button('Next'),
          button('Close'),
          find.text('0:00:00'),
          find.text('2:00:00'),
          tracks.first,
        ]) {
          final drawn = tester.getRect(kept);
          expect(box.expandToInclude(drawn), box, reason: reason);
        }
        expect(
          tester.getSize(tracks.first).width,
          greaterThanOrEqualTo(48),
          reason: reason,
        );
        final has = [
          button('Mute').evaluate().isNotEmpty,
          find.byType(StratumImage).evaluate().isNotEmpty,
          tracks.evaluate().length == 2,
        ];
        // Each part comes back after the one before it, and stays.
        expect(has[1] && !has[0], isFalse, reason: reason);
        expect(has[2] && !has[1], isFalse, reason: reason);
        for (var part = 0; part < 3; part++) {
          expect(had[part] && !has[part], isFalse, reason: reason);
        }
        had = has;
        final title = find.text(longTitle);
        if (has[1] && !has[2] && title.evaluate().isNotEmpty) {
          narrowedUnderCover |= tester.getSize(title).width < 96;
        }
      }
      expect(had, [true, true, true], reason: '$scale');
      expect(narrowedUnderCover, isTrue, reason: '$scale');
    }
  });

  testWidgets('a narrow desktop layout draws whole after a failure, and its '
      'keys still work the volume', (tester) async {
    await wideScreen(tester);
    final picture = ReadyPicture(await pictureOf(tester));
    for (final width in [700.0, 600.0, 500.0, 320.0, 288.0]) {
      for (final scale in [1.0, 2.0]) {
        final controller = readyController();
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          playerHost(
            width: width,
            textScale: scale,
            FocusScope(
              autofocus: true,
              child: floated(
                controller,
                platform: desktop,
                cover: picture,
                track: longTitle,
                onClose: noop,
              ),
            ),
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyM);
        await tester.pumpAndSettle();
        expect(controller.value.isMuted, isTrue);

        controller.value = controller.value.copyWith(
          phase: MediaPlaybackPhase.failed,
          failure: const MediaPlaybackFailure(canRetry: true),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull, reason: '$width x$scale');
        final box = tester.getRect(floatedPlayer);
        for (final kept in [retry, button('Next'), button('Close')]) {
          expect(box.expandToInclude(tester.getRect(kept)), box);
        }
      }
    }
  });

  testWidgets('a parent that asks for the height of a failed player gets the '
      'drawn one', (tester) async {
    await wideScreen(tester);
    for (final (width, scale) in [
      for (final scale in [1.5, 2.0])
        for (var width = 840.0; width <= 1100; width += 20) (width, scale),
      (288.0, 3.0),
    ]) {
      final controller = readyController()
        ..value = const MediaPlaybackValue(
          phase: MediaPlaybackPhase.failed,
          failure: MediaPlaybackFailure(canRetry: true),
        );
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        playerHost(
          width: width,
          textScale: scale,
          floated(controller, track: longTitle, onClose: noop),
        ),
      );

      expect(
        tester
            .renderObject<RenderBox>(floatedPlayer)
            .getMinIntrinsicHeight(width),
        moreOrLessEquals(tester.getSize(floatedPlayer).height, epsilon: 0.5),
        reason: '$width x$scale',
      );
    }
  });

  testWidgets('the focus stays on play through a failure and a Retry', (
    tester,
  ) async {
    await wideScreen(tester);
    for (final width in [320.0, 900.0]) {
      final controller = readyController();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        playerHost(
          width: width,
          FocusScope(autofocus: true, child: floated(controller)),
        ),
      );
      for (var stop = 0; _focused(tester) != 'Play' && stop < 5; stop++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }

      controller.value = controller.value.copyWith(
        phase: MediaPlaybackPhase.failed,
        failure: const MediaPlaybackFailure(canRetry: true),
      );
      await tester.pumpAndSettle();
      expect(_focused(tester), 'Retry', reason: '$width');
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      controller.value = controller.value.copyWith(
        phase: MediaPlaybackPhase.ready,
        duration: const Duration(seconds: 100),
        failure: null,
      );
      await tester.pumpAndSettle();

      expect(_focused(tester), anyOf('Play', 'Pause'), reason: '$width');
    }
  });

  testWidgets('a scrubber drag held while the layout turns seeks once', (
    tester,
  ) async {
    await wideScreen(tester);
    final controller = readyController();
    Widget host(double width) => playerHost(width: width, floated(controller));
    await tester.pumpWidget(host(500));
    final drag = await tester.startGesture(tester.getCenter(tracks.first));
    await drag.moveBy(const Offset(30, 0));
    await tester.pump();

    await tester.pumpWidget(host(900));
    await drag.moveBy(const Offset(30, 0));
    await drag.up();
    await tester.pumpAndSettle();

    expect(seeksOf(controller), hasLength(1));
  });

  testWidgets('a forced desktop layout under a parent with no set width takes '
      'its drawn width', (tester) async {
    await wideScreen(tester);
    await tester.pumpWidget(
      playerHost(
        width: null,
        UnconstrainedBox(child: floated(readyController(), platform: desktop)),
      ),
    );

    expect(tester.getSize(floatedPlayer).width, 1366);
  });

  testWidgets('a position past the length reads as the length', (tester) async {
    await tester.pumpWidget(
      playerHost(
        floated(readyController(position: const Duration(seconds: 150))),
      ),
    );

    expect(find.text('01:40'), findsNWidgets(2));
    expect(find.text('02:30'), findsNothing);
  });

  testWidgets('a title that arrives after none is told once; the first one '
      'the player mounts with is not', (tester) async {
    final announced = announceRecorder(tester);
    final controller = readyController();
    for (final title in [null, 'Late', 'Late']) {
      await tester.pumpWidget(playerHost(floated(controller, track: title)));
      await tester.pumpAndSettle();
    }
    expect(announced, ['Late']);

    announced.clear();
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(playerHost(floated(controller, track: 'First')));
    await tester.pumpAndSettle();
    expect(announced, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('two volume drags that end at zero unmute at the volume between '
      'them', (tester) async {
    await wideScreen(tester);
    final controller = readyController();
    await tester.pumpWidget(playerHost(width: 900, floated(controller)));
    final track = tester.getRect(tracks.last);

    await tester.dragFrom(
      track.centerRight - const Offset(1, 0),
      Offset(1 - track.width / 2, 0),
    );
    await tester.pumpAndSettle();
    final between = controller.value.volume;
    expect(between, moreOrLessEquals(0.5, epsilon: 0.1));
    await tester.dragFrom(track.center, Offset(-track.width, 0));
    await tester.pumpAndSettle();
    expect(controller.value.volume, 0);
    await tester.tap(button('Unmute'));
    await tester.pumpAndSettle();

    expect(controller.value.volume, between);
  });

  testWidgets('a screen reader reads the title apart from a failure', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final controller = readyController()
      ..value = const MediaPlaybackValue(phase: MediaPlaybackPhase.failed);
    await tester.pumpWidget(playerHost(floated(controller)));

    expect(
      find.bySemanticsLabel('The story behind Inter\nChangelog'),
      findsOneWidget,
    );
    semantics.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets("the cover's height follows the bar's", (tester) async {
    await wideScreen(tester);
    final picture = ReadyPicture(await pictureOf(tester));
    await tester.pumpWidget(
      playerHost(
        width: 840,
        textScale: 2,
        floated(
          readyController(duration: const Duration(hours: 2)),
          cover: picture,
        ),
      ),
    );
    final box = tester.getRect(floatedPlayer);
    final cover = tester.getRect(find.byType(StratumImage));

    expect(box.height, greaterThan(80));
    expect(cover.width, 80);
    expect(cover.top, box.top);
    expect(cover.bottom, box.bottom);
  });

  testWidgets('a rebuild that changes no length keeps equal lengths', (
    tester,
  ) async {
    await wideScreen(tester);
    final controller = readyController();
    Object? lengths() => tester
        .widget<MediaSizedForParent>(find.byType(MediaSizedForParent).first)
        .heights;
    for (final width in [320.0, 900.0]) {
      for (final failed in [false, true]) {
        controller.value = controller.value.copyWith(
          phase: failed ? MediaPlaybackPhase.failed : MediaPlaybackPhase.ready,
          failure: failed ? const MediaPlaybackFailure(canRetry: true) : null,
        );
        await tester.pumpWidget(playerHost(width: width, floated(controller)));
        await tester.pumpAndSettle();
        final before = lengths();

        await tester.pumpWidget(playerHost(width: width, floated(controller)));

        expect(identical(lengths(), before), isFalse);
        expect(lengths(), before, reason: '$width $failed');
      }
    }
  });

  testWidgets('Tab follows the drawn order of a desktop layout on two lines', (
    tester,
  ) async {
    await tester.pumpWidget(
      playerHost(
        width: 320,
        FocusScope(
          autofocus: true,
          child: floated(readyController(), platform: desktop, onClose: noop),
        ),
      ),
    );

    expect(await _tabOrder(tester, 5), [
      'Previous',
      'Play',
      'Next',
      'Close',
      'Playback position',
    ]);
  });

  testWidgets('Retry keeps its place between back and next in the Tab order of '
      'a desktop layout on two lines', (tester) async {
    final controller = readyController()
      ..value = const MediaPlaybackValue(
        phase: MediaPlaybackPhase.failed,
        failure: MediaPlaybackFailure(canRetry: true),
      );
    await tester.pumpWidget(
      playerHost(
        width: 288,
        FocusScope(
          autofocus: true,
          child: floated(controller, platform: desktop, onClose: noop),
        ),
      ),
    );

    // The message stands under the buttons: the bar is on two lines.
    expect(
      tester.getTopLeft(find.text('Audio unavailable')).dy,
      greaterThanOrEqualTo(tester.getRect(button('Close')).bottom),
    );
    expect(await _tabOrder(tester, 4), ['Previous', 'Retry', 'Next', 'Close']);
  });

  testWidgets('at 840 px the title gives up width before the times drop under '
      'the scrubber', (tester) async {
    await wideScreen(tester);
    final picture = ReadyPicture(await pictureOf(tester));
    await tester.pumpWidget(
      playerHost(
        width: 840,
        floated(readyController(), cover: picture, track: longTitle),
      ),
    );

    final scrubber = tester.getRect(tracks.first);
    for (final time in ['00:00', '01:40']) {
      expect(
        tester.getCenter(find.text(time)).dy,
        moreOrLessEquals(scrubber.center.dy, epsilon: 1),
        reason: time,
      );
    }
    expect(tester.getSize(find.text(longTitle)).width, lessThan(180));
  });

  testWidgets('with the times under the scrubber a screen reader reads the '
      'title before the scrubber', (tester) async {
    await wideScreen(tester);
    final semantics = tester.ensureSemantics();
    final controller = readyController(duration: const Duration(hours: 2));
    for (final (platform, width) in [
      for (var width = 300.0; width <= 860; width += 20) (desktop, width),
      (mobile, 288.0),
    ]) {
      await tester.pumpWidget(
        playerHost(
          width: width,
          floated(controller, platform: platform, onClose: noop),
        ),
      );
      await tester.pumpAndSettle();
      final labels = [
        for (final node in tester.semantics.simulatedAccessibilityTraversal(
          startNode: find.semantics.byLabel('Podcast player'),
        ))
          node.getSemanticsData().label,
      ];
      final title = labels.indexOf('The story behind Inter\nChangelog');
      expect(title, isNonNegative, reason: '$platform $width: $labels');
      expect(
        title,
        lessThan(labels.indexOf('Playback position')),
        reason: '$platform $width: $labels',
      );
    }
    semantics.dispose();
  }, variant: TargetPlatformVariant.all());

  testWidgets('a title with no room to draw is still read whole', (
    tester,
  ) async {
    await wideScreen(tester);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      playerHost(
        width: 288,
        floated(
          readyController(),
          platform: desktop,
          track: longTitle,
          onClose: noop,
        ),
      ),
    );

    expect(find.text(longTitle), findsNothing);
    expect(find.bySemanticsLabel('$longTitle\nChangelog'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a screen reader takes the parts of the player in the order '
      'Tab does', (tester) async {
    await wideScreen(tester);
    final semantics = tester.ensureSemantics();
    final controller = readyController(duration: const Duration(hours: 2));
    for (final platform in [desktop, mobile]) {
      for (var width = 288.0; width <= 900; width += 12) {
        for (final artist in ['Changelog', null]) {
          await tester.pumpWidget(
            playerHost(
              width: width,
              floated(
                controller,
                platform: platform,
                artist: artist,
                onClose: noop,
              ),
            ),
          );
          await tester.pumpAndSettle();
          final labels = [
            for (final node in tester.semantics.simulatedAccessibilityTraversal(
              startNode: find.semantics.byLabel('Podcast player'),
            ))
              if (node.getSemanticsData().label case final label
                  when label.isNotEmpty)
                label,
          ];
          final names = [
            ['The story behind Inter', ?artist].join('\n'),
            'Previous',
            if (platform == desktop) ...[
              'Play',
              'Next',
              'Playback position',
              'Mute',
              'Volume',
              'Close',
            ] else ...[
              'Next',
              'Play',
              'Close',
              'Playback position',
            ],
          ];
          // A narrow desktop bar drops the volume, and then puts the scrubber
          // under close.
          final drawn = [
            for (final name in names)
              // Only the volume goes where the bar is narrow.
              if ((name != 'Mute' && name != 'Volume') || labels.contains(name))
                name,
          ];
          if (platform == desktop &&
              tester.getRect(tracks.first).top >=
                  tester.getRect(button('Close')).bottom) {
            drawn
              ..remove('Playback position')
              ..add('Playback position');
          }
          expect(
            labels.where(names.contains),
            drawn,
            reason: '$platform $width $artist',
          );
        }
      }
    }
    semantics.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('after a failure a screen reader reads Retry where Tab takes '
      'it', (tester) async {
    await wideScreen(tester);
    final semantics = tester.ensureSemantics();
    final controller = readyController()
      ..value = const MediaPlaybackValue(
        phase: MediaPlaybackPhase.failed,
        failure: MediaPlaybackFailure(canRetry: true),
      );
    for (final platform in [desktop, mobile]) {
      for (var width = 288.0; width <= 900; width += 12) {
        await tester.pumpWidget(
          playerHost(
            width: width,
            floated(controller, platform: platform, onClose: noop),
          ),
        );
        await tester.pumpAndSettle();
        final names = [
          'Previous',
          if (platform == desktop) ...[
            'Retry',
            'Next',
          ] else ...[
            'Next',
            'Retry',
          ],
          'Close',
        ];

        expect(
          [
            for (final node in tester.semantics.simulatedAccessibilityTraversal(
              startNode: find.semantics.byLabel('Podcast player'),
            ))
              node.getSemanticsData().label,
          ].where(names.contains),
          names,
          reason: '$platform $width',
        );
      }
    }
    semantics.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
