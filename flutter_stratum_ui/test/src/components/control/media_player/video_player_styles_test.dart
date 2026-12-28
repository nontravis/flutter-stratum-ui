import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/backdrop_root.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_play_badge.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_controls.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_horizontal.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/announce_recorder.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/media_playback/fake_playback_controller.dart';
import '../../display/media/fake_picture.dart';
import 'media_player_host.dart';
import 'video_player_host.dart';

/// The large player at its drawn width, where every control of today fits.
Widget _large(
  FakeVideoPlaybackController controller, {
  StratumVideoPlayerStyle style = StratumVideoPlayerStyle.faded,
  bool disabled = false,
}) => playerHost(
  video(controller, style: style, size: WidgetSize.large, disabled: disabled),
  width: 480,
);

Finder _surface(String name) => find.bySemanticsLabel(name);

Finder _badgeIcon(IconData icon) => find.descendant(
  of: find.byType(VideoPlayBadge),
  matching: find.byIcon(icon),
);

bool _areControlsShown(WidgetTester tester) =>
    tester
        .widget<AnimatedOpacity>(
          find
              .ancestor(
                of: find.byType(VideoPlayerControls),
                matching: find.byType(AnimatedOpacity),
              )
              .first,
        )
        .opacity ==
    1;

/// A clip that plays, whose controls a finger tap can hide.
FakeVideoPlaybackController _playing() {
  final controller = readyVideo();
  controller.value = controller.value.copyWith(isPlaying: true);
  return controller;
}

Offset _centre(WidgetTester tester) => tester.getCenter(
  find.byWidgetPredicate(
    (widget) => widget.runtimeType.toString() == 'VideoPlayerPicture',
  ),
);

Future<void> _tapPicture(WidgetTester tester, PointerDeviceKind kind) async {
  await tester.tapAt(_centre(tester), kind: kind);
  await tester.pumpAndSettle();
}

void _fail(FakeVideoPlaybackController controller, {required bool canRetry}) {
  controller.value = controller.value.copyWith(
    phase: MediaPlaybackPhase.failed,
    failure: MediaPlaybackFailure(canRetry: canRetry),
    isPlaying: false,
  );
}

void main() {
  testWidgets('the faded style draws play, volume, the scrubber, and both '
      'times in one label', (tester) async {
    await tester.pumpWidget(_large(readyVideo()));

    expect(button('Play'), findsOneWidget);
    expect(button('Mute'), findsOneWidget);
    expect(find.byType(MediaScrubber), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('/'), findsOneWidget);
    expect(find.text('01:40'), findsOneWidget);
    expect(find.byType(VideoPlayBadge), findsNothing);
  });

  testWidgets('the floating style draws the times beside the scrubber, the '
      'length at 60% of the time', (tester) async {
    await tester.pumpWidget(
      _large(readyVideo(), style: StratumVideoPlayerStyle.float),
    );

    expect(button('Play'), findsOneWidget);
    expect(button('Mute'), findsOneWidget);
    expect(find.text('/'), findsNothing);
    final past = tester.getRect(find.text('00:00'));
    final track = tester.getRect(find.byType(MediaScrubber));
    final length = tester.getRect(find.text('01:40'));
    expect(past.right, lessThanOrEqualTo(track.left));
    expect(track.right, lessThanOrEqualTo(length.left));
    final drawn = tester.widget<Text>(find.text('00:00')).style!.color!;
    expect(
      tester.widget<Text>(find.text('01:40')).style!.color,
      drawn.withValues(alpha: drawn.a * 0.6),
    );
  });

  testWidgets('the floating style keeps the form of the past time when it '
      'drops the length', (tester) async {
    await tester.pumpWidget(
      playerHost(
        video(
          readyVideo(duration: const Duration(hours: 2)),
          style: StratumVideoPlayerStyle.float,
        ),
        width: 260,
      ),
    );

    expect(find.text('0:00:00'), findsOneWidget);
    expect(find.text('2:00:00'), findsNothing);
    expect(button('Mute'), findsNothing);
  });

  testWidgets('an unknown length shows the past time alone', (tester) async {
    await tester.pumpWidget(_large(readyVideo(duration: null)));

    expect(find.text('00:00'), findsOneWidget);
    expect(find.text('/'), findsNothing);
  });

  testWidgets('the bars read the dark theme', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: StratumThemeApplication(
          themes: StratumThemeSet(light: fakeTheme, dark: defaultThemeSet.dark),
          themeMode: ThemeMode.light,
          child: Material(
            child: HitOnlyRegion(
              child: Center(
                child: SizedBox(
                  width: 480,
                  child: video(readyVideo(), size: WidgetSize.large),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    expect(
      tester.widget<Text>(find.text('00:00')).style!.color,
      defaultThemeSet.dark!.color.text.defaults.primaryOnColor,
    );
  });

  testWidgets('a position update moves the time', (tester) async {
    final controller = readyVideo();
    await tester.pumpWidget(_large(controller));

    controller.reportPosition(const Duration(seconds: 7));
    await tester.pump();

    expect(find.text('00:07'), findsOneWidget);
  });

  testWidgets('touch turns the controls, a mouse turns playback', (
    tester,
  ) async {
    final controller = _playing();
    await tester.pumpWidget(_large(controller));
    expect(_areControlsShown(tester), isTrue);

    await _tapPicture(tester, PointerDeviceKind.touch);
    expect(_areControlsShown(tester), isFalse);
    expect(controller.commands, isEmpty);

    await _tapPicture(tester, PointerDeviceKind.touch);
    expect(_areControlsShown(tester), isTrue);

    await _tapPicture(tester, PointerDeviceKind.mouse);
    await _tapPicture(tester, PointerDeviceKind.mouse);
    expect(controller.commands, ['pause', 'play']);
    expect(_areControlsShown(tester), isTrue);
  });

  testWidgets('hidden controls take no press: the press goes to the picture', (
    tester,
  ) async {
    final controller = _playing();
    await tester.pumpWidget(_large(controller));
    final play = tester.getCenter(button('Pause'));
    await _tapPicture(tester, PointerDeviceKind.touch);

    await tester.tapAt(play);
    await tester.pumpAndSettle();

    expect(controller.commands, isEmpty);
    expect(_areControlsShown(tester), isTrue);
  });

  testWidgets('a failure shows the controls again', (tester) async {
    final controller = _playing();
    await tester.pumpWidget(_large(controller));
    await _tapPicture(tester, PointerDeviceKind.touch);

    _fail(controller, canRetry: true);
    await tester.pumpAndSettle();

    expect(_areControlsShown(tester), isTrue);
    expect(find.text('Video unavailable'), findsOneWidget);
  });

  testWidgets('a finger tap on a failed player hides nothing from the clip '
      'that loads again', (tester) async {
    final controller = readyVideo();
    await tester.pumpWidget(_large(controller));
    _fail(controller, canRetry: true);
    await tester.pumpAndSettle();
    await _tapPicture(tester, PointerDeviceKind.touch);

    await controller.load();
    await tester.pumpAndSettle();

    expect(_areControlsShown(tester), isTrue);
  });

  testWidgets('a failure shows Retry where the controls were, which loads '
      'again and holds the focus of play', (tester) async {
    final controller = readyVideo();
    await tester.pumpWidget(_large(controller));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    _fail(controller, canRetry: true);
    await tester.pumpAndSettle();

    expect(find.byType(MediaScrubber), findsNothing);
    final retry = find.widgetWithText(StratumButton, 'Retry');
    expect(retry, findsOneWidget);
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'MediaPlayFocus');
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(controller.openCount, 1);
    expect(find.byType(MediaScrubber), findsOneWidget);
  });

  testWidgets('a stylus tap acts as a finger tap', (tester) async {
    final controller = _playing();
    await tester.pumpWidget(_large(controller));

    await _tapPicture(tester, PointerDeviceKind.stylus);

    expect(_areControlsShown(tester), isFalse);
    expect(controller.commands, isEmpty);
  });

  testWidgets('a clip that starts part way shows its frame, not its poster', (
    tester,
  ) async {
    final poster = ReadyPicture(await pictureOf(tester));
    final controller = readyVideo(position: const Duration(seconds: 5));
    await tester.pumpWidget(
      playerHost(video(controller, poster: poster), width: 480),
    );

    expect(find.byKey(FakeVideoPlaybackController.viewKey), findsOneWidget);
  });

  testWidgets('a stall keeps the clip on screen', (tester) async {
    final controller = readyVideo();
    await tester.pumpWidget(_large(controller));
    await controller.play();
    controller.value = controller.value.copyWith(isBuffering: true);
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(FakeVideoPlaybackController.viewKey), findsOneWidget);
  });

  testWidgets('a drag held while the bar drops its times seeks once', (
    tester,
  ) async {
    final controller = readyVideo();
    Widget at(double width) => playerHost(
      video(
        controller,
        style: StratumVideoPlayerStyle.float,
        size: WidgetSize.large,
      ),
      width: width,
    );
    await tester.pumpWidget(at(480));
    final drag = await tester.startGesture(
      tester.getCenter(find.byType(MediaScrubber)),
    );
    await drag.moveBy(const Offset(20, 0));
    await tester.pump();

    await tester.pumpWidget(at(180));
    expect(find.text('00:00'), findsNothing);
    await drag.moveBy(const Offset(10, 0));
    await drag.up();
    await tester.pumpAndSettle();

    expect(
      controller.commands.where((c) => c.startsWith('seek')),
      hasLength(1),
    );
  });

  testWidgets('a change of style during a stall keeps the spinner', (
    tester,
  ) async {
    final controller = readyVideo();
    await tester.pumpWidget(_large(controller));
    await controller.play();
    controller.value = controller.value.copyWith(isBuffering: true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tester.pumpWidget(
      _large(controller, style: StratumVideoPlayerStyle.float),
    );

    expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
  });

  testWidgets('screen reader: the picture under a bar is no button', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(_large(readyVideo()));

    final taps = tester.semantics.simulatedAccessibilityTraversal().where(
      (node) =>
          node.getSemanticsData().hasAction(SemanticsAction.tap) &&
          node.rect.height >= 300,
    );

    expect(taps, isEmpty);
    semantics.dispose();
  });

  testWidgets("the app's border color and radius draw the player", (
    tester,
  ) async {
    const color = Color(0xFFFF0000);
    const radius = BorderRadius.all(Radius.circular(3));
    await tester.pumpWidget(
      playerHost(
        StratumVideoPlayer(
          controller: readyVideo(),
          semanticLabel: 'Lesson 1',
          customStyle: const StratumVideoPlayerCustomStyle(
            border: color,
            borderRadius: radius,
          ),
        ),
        width: 280,
      ),
    );

    final border = tester.widgetList<ContainerLayout>(
      find.byWidgetPredicate(
        (widget) => widget is ContainerLayout && widget.style?.border != null,
      ),
    );
    expect(
      border.map((layout) => layout.style!.borderRadius),
      contains(radius),
    );
    expect(
      border.map((layout) => layout.style!.border!.top.color),
      contains(color),
    );
    final clips = tester.widgetList<ClipRRect>(
      find.descendant(
        of: find.byType(StratumVideoPlayer),
        matching: find.byType(ClipRRect),
      ),
    );
    expect(clips.map((clip) => clip.borderRadius), everyElement(radius));
  });

  testWidgets('the floating scrubber keeps 24 px while a time shows beside '
      'it', (tester) async {
    final controller = readyVideo();
    var hasShownPast = false;
    for (var width = 150.0; width <= 480; width++) {
      await tester.pumpWidget(
        playerHost(
          video(
            controller,
            style: StratumVideoPlayerStyle.float,
            size: WidgetSize.large,
          ),
          width: width,
        ),
      );
      final showsPast = find.text('00:00').evaluate().isNotEmpty;
      // A wider player never loses the time a narrower one shows.
      expect(showsPast || !hasShownPast, isTrue, reason: '$width px');
      hasShownPast = showsPast;
      if (!showsPast) continue;
      expect(
        tester.getSize(find.byType(MediaScrubber)).width,
        greaterThanOrEqualTo(24),
        reason: '$width px',
      );
    }
  });

  testWidgets('the least custom height keeps the faded scrubber in the box', (
    tester,
  ) async {
    for (final (size, height) in [
      (WidgetSize.small, 50.0),
      (WidgetSize.large, 70.0),
    ]) {
      final player = video(readyVideo(), size: size, customHeight: height);
      await tester.pumpWidget(playerHost(player, width: 480));

      expect(
        tester.getRect(find.byType(MediaScrubber)).top,
        greaterThanOrEqualTo(tester.getRect(find.byWidget(player)).top),
        reason: '$size',
      );
    }
  });

  testWidgets('a disabled player takes no press', (tester) async {
    final controller = readyVideo();
    await tester.pumpWidget(_large(controller, disabled: true));

    await _tapPicture(tester, PointerDeviceKind.mouse);
    await tester.tap(button('Play'), warnIfMissed: false);
    await _tapPicture(tester, PointerDeviceKind.touch);

    expect(controller.commands, isEmpty);
    expect(_areControlsShown(tester), isTrue);
  });

  for (final style in [
    StratumVideoPlayerStyle.faded,
    StratumVideoPlayerStyle.float,
  ]) {
    testWidgets('keyboard: $style Tab goes to play, the scrubber, then the '
        'volume button', (tester) async {
      await tester.pumpWidget(_large(readyVideo(), style: style));
      final visited = <String>[];
      for (var stop = 0; stop < 3; stop++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        final focused = FocusManager.instance.primaryFocus!.context!;
        final onScrubber =
            focused.findAncestorWidgetOfExactType<MediaScrubber>() != null;
        visited.add(
          onScrubber
              ? 'scrubber'
              : focused
                    .findAncestorWidgetOfExactType<IconButtonFrame>()!
                    .semanticLabel,
        );
      }

      expect(visited, ['Play', 'scrubber', 'Mute']);
    });

    testWidgets('$style: the scrubber is a thin rail, white at 40% where '
        'unplayed', (tester) async {
      await tester.pumpWidget(_large(readyVideo(), style: style));

      expect(tester.getSize(find.byKey(railKey)).height, 2);
      final track = tester.widget<StratumTrackHorizontal>(
        find.byType(StratumTrackHorizontal),
      );
      expect(track.colored, isFalse);
      expect(track.customStyle!.rail, fakeTheme.transparent.white.p40);
      expect(
        track.size,
        style == StratumVideoPlayerStyle.faded
            ? WidgetSize.small
            : WidgetSize.large,
      );
    });

    testWidgets('$style: a narrower player drops the volume button, then the '
        'length, then the past time', (tester) async {
      final controller = readyVideo();
      final widths = style == StratumVideoPlayerStyle.faded
          ? [480.0, 350.0, 250.0, 180.0]
          : [480.0, 350.0, 300.0, 230.0];
      final seen = <List<int>>[];
      for (final width in widths) {
        await tester.pumpWidget(
          playerHost(
            video(controller, style: style, size: WidgetSize.large),
            width: width,
          ),
        );
        seen.add([
          button('Mute').evaluate().length,
          find.text('01:40').evaluate().length,
          find.text('00:00').evaluate().length,
        ]);
        expect(button('Full screen'), findsOneWidget);
        expect(button('Play'), findsOneWidget);
        expect(find.byType(MediaScrubber), findsOneWidget);
      }

      expect(seen, [
        [1, 1, 1],
        [0, 1, 1],
        [0, 0, 1],
        [0, 0, 0],
      ]);
    });
  }

  testWidgets('the floating bar alone blurs the picture behind it', (
    tester,
  ) async {
    await tester.pumpWidget(
      _large(readyVideo(), style: StratumVideoPlayerStyle.float),
    );
    expect(find.byType(BackdropFilter), findsOneWidget);
    expect(
      find.ancestor(
        of: find.byType(BackdropFilter),
        matching: find.byType(BackdropRoot),
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(_large(readyVideo()));
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets("the app's colors and lengths win over the theme's", (
    tester,
  ) async {
    const red = Color(0xFFFF0000);
    const green = Color(0xFF00FF00);
    await tester.pumpWidget(
      playerHost(
        StratumVideoPlayer(
          controller: readyVideo(),
          semanticLabel: 'Lesson 1',
          style: StratumVideoPlayerStyle.float,
          size: WidgetSize.large,
          customStyle: const StratumVideoPlayerCustomStyle(
            controlsBackground: red,
            foreground: green,
          ),
        ),
        width: 480,
      ),
    );

    expect(tester.widget<Text>(find.text('00:00')).style!.color, green);
    expect(
      tester.widget<Icon>(find.byIcon(PhosphorIconsFill.play)).color,
      green,
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is ContainerLayout && widget.style?.backgroundColor == red,
      ),
      findsOneWidget,
    );

    final badge = StratumVideoPlayerMetrics.of(WidgetSize.large)
        .copyWith(badgeSide: 64);
    await tester.pumpWidget(
      playerHost(
        StratumVideoPlayer(
          controller: readyVideo(),
          semanticLabel: 'Lesson 1',
          style: StratumVideoPlayerStyle.noControl,
          metrics: badge,
        ),
        width: 480,
      ),
    );
    expect(
      tester.getSize(
        find.descendant(
          of: find.byType(VideoPlayBadge),
          matching: find.byType(ContainerLayout),
        ),
      ),
      const Size(64, 64),
    );
  });

  testWidgets('screen reader: the player is one group by its name, and a '
      'failure is announced', (tester) async {
    final semantics = tester.ensureSemantics();
    final announced = announceRecorder(tester);
    final controller = readyVideo();
    await tester.pumpWidget(_large(controller));
    expect(find.bySemanticsLabel('Lesson 1'), findsOneWidget);

    _fail(controller, canRetry: true);
    await tester.pumpAndSettle();

    expect(announced, contains('Video unavailable'));
    semantics.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets('the floating bar cuts no button’s target', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      playerHost(
        video(
          readyVideo(),
          style: StratumVideoPlayerStyle.float,
          size: WidgetSize.small,
        ),
      ),
    );

    for (final name in ['Play', 'Full screen']) {
      final node = tester.getSemantics(find.bySemanticsLabel(name));
      expect(node.rect.height, 48, reason: name);
    }
    semantics.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('the gradient of the faded style lets a press through above the '
      'controls', (tester) async {
    final controller = readyVideo();
    await tester.pumpWidget(_large(controller));
    final track = tester.getRect(find.byType(MediaScrubber));

    await tester.tapAt(
      Offset(track.center.dx, track.top - 30),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();

    expect(controller.commands, ['play']);
  });

  group('with no controls', () {
    Widget bare(FakeVideoPlaybackController controller) =>
        _large(controller, style: StratumVideoPlayerStyle.noControl);

    testWidgets('the whole picture is one button named by what a press does', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final controller = readyVideo();
      await tester.pumpWidget(bare(controller));

      expect(find.byType(VideoPlayerControls), findsNothing);
      expect(
        tester.getSemantics(_surface('Play, Lesson 1')),
        isSemantics(isButton: true, hasTapAction: true),
      );
      expect(tester.getSize(_surface('Play, Lesson 1')), const Size(480, 360));
      semantics.dispose();
    });

    testWidgets('draws no placeholder icon under the badge', (tester) async {
      await tester.pumpWidget(bare(idleVideo()));

      expect(find.byIcon(PhosphorIconsFill.filmStrip), findsNothing);
    });

    testWidgets('the badge goes on play and comes back on a pause', (
      tester,
    ) async {
      final controller = readyVideo();
      await tester.pumpWidget(bare(controller));
      expect(_badgeIcon(PhosphorIconsFill.play), findsOneWidget);

      await _tapPicture(tester, PointerDeviceKind.touch);
      expect(controller.commands, ['play']);
      expect(_badgeIcon(PhosphorIconsFill.play), findsNothing);
      expect(_badgeIcon(PhosphorIconsFill.pause), findsNothing);
      expect(_surface('Pause, Lesson 1'), findsOneWidget);

      await _tapPicture(tester, PointerDeviceKind.mouse);
      expect(controller.commands, ['play', 'pause']);
      expect(_badgeIcon(PhosphorIconsFill.play), findsOneWidget);
    });

    testWidgets('a load shows the spinner in the badge, and a press cancels '
        'it', (tester) async {
      final controller = idleVideo()..loadGate = Completer<void>();
      await tester.pumpWidget(bare(controller));

      await tester.tapAt(_centre(tester));
      await tester.pump();

      expect(
        find.descendant(
          of: find.byType(VideoPlayBadge),
          matching: find.byType(StratumSpinnerIndeterminate),
        ),
        findsOneWidget,
      );
      await tester.tapAt(_centre(tester));
      await tester.pump(const Duration(milliseconds: 400));
      expect(controller.commands, ['play', 'pause']);
      controller.loadGate!.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('a stall shows the spinner after 300 ms', (tester) async {
      final controller = readyVideo();
      await tester.pumpWidget(bare(controller));
      await controller.play();

      controller.value = controller.value.copyWith(isBuffering: true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 299));
      expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
      await tester.pump(const Duration(milliseconds: 2));
      expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
    });

    testWidgets('the end shows the replay glyph, named Replay', (tester) async {
      final controller = readyVideo();
      await tester.pumpWidget(bare(controller));

      controller.value = controller.value.copyWith(isEnded: true);
      await tester.pumpAndSettle();

      expect(
        _badgeIcon(PhosphorIconsFill.arrowCounterClockwise),
        findsOneWidget,
      );
      expect(_surface('Replay, Lesson 1'), findsOneWidget);
    });

    testWidgets('a failure takes the badge and the button, with Retry where a '
        'try can help', (tester) async {
      final controller = idleVideo();
      await tester.pumpWidget(bare(controller));

      _fail(controller, canRetry: true);
      await tester.pumpAndSettle();

      expect(find.byType(VideoPlayBadge), findsNothing);
      expect(_surface('Play, Lesson 1'), findsNothing);
      await tester.tap(find.widgetWithText(StratumButton, 'Retry'));
      await tester.pumpAndSettle();
      expect(controller.commands, ['load']);
    });

    testWidgets('keyboard: the focus on the picture goes to Retry, and back '
        'after a new try', (tester) async {
      final controller = idleVideo();
      await tester.pumpWidget(bare(controller));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      _fail(controller, canRetry: true);
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'MediaPlayFocus');

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(controller.openCount, 1);
      expect(FocusManager.instance.primaryFocus?.debugLabel, 'MediaPlayFocus');
    });

    testWidgets('a failure with no retry shows the message alone', (
      tester,
    ) async {
      final controller = idleVideo();
      await tester.pumpWidget(bare(controller));

      _fail(controller, canRetry: false);
      await tester.pumpAndSettle();

      expect(find.text('Video unavailable'), findsOneWidget);
      expect(find.byType(StratumButton), findsNothing);
      await _tapPicture(tester, PointerDeviceKind.mouse);
      expect(controller.commands, isEmpty);
    });

    testWidgets('keyboard: Tab reaches the picture, Space presses it once, and '
        'the media keys work', (tester) async {
      final controller = readyVideo(position: const Duration(seconds: 10));
      await tester.pumpWidget(bare(controller));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyM);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();

      expect(controller.commands, [
        'play',
        'pause',
        'setMuted true',
        'seek 0:00:15.000000',
        'setVolume 0.0',
      ]);
    });

    testWidgets('with no controls both play and pause', (tester) async {
      final controller = readyVideo();
      await tester.pumpWidget(bare(controller));

      await _tapPicture(tester, PointerDeviceKind.touch);
      await _tapPicture(tester, PointerDeviceKind.mouse);

      expect(controller.commands, ['play', 'pause']);
    });
  });

  group('sizing', () {
    for (final style in StratumVideoPlayerStyle.values) {
      for (final isFailed in [false, true]) {
        testWidgets('no width from 100 px up overflows: $style, '
            '${isFailed ? 'failed' : 'ready'}', (tester) async {
          final controller = readyVideo(duration: const Duration(hours: 2));
          if (isFailed) _fail(controller, canRetry: true);
          for (final size in [WidgetSize.small, WidgetSize.large]) {
            for (final textScale in [1.0, 2.0]) {
              for (var width = 100.0; width <= 480; width += 7) {
                await tester.pumpWidget(
                  playerHost(
                    video(controller, style: style, size: size),
                    width: width,
                    textScale: textScale,
                  ),
                );
                expect(
                  tester.takeException(),
                  isNull,
                  reason: '$width px at $textScale, $size',
                );
              }
            }
          }
        });
      }
    }

    testWidgets('a parent that asks for its size gets the drawn one', (
      tester,
    ) async {
      final player = video(readyVideo());
      await tester.pumpWidget(
        playerHost(
          IntrinsicWidth(child: IntrinsicHeight(child: player)),
          width: null,
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byWidget(player)), const Size(280, 210));

      await tester.pumpWidget(
        playerHost(AlertDialog(content: player), width: null),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byWidget(player)), const Size(280, 210));
    });

    testWidgets('a parent that asks for the size before layout gets it, with '
        'a custom height too', (tester) async {
      for (final height in [null, 250.0]) {
        final player = video(readyVideo(), customHeight: height);
        await tester.pumpWidget(playerHost(player, width: 280));

        final box = tester.renderObject<RenderBox>(find.byWidget(player));
        expect(
          box.getDryLayout(const BoxConstraints(maxWidth: 280)),
          Size(280, height ?? 210),
        );
        expect(tester.takeException(), isNull);
      }
    });

    testWidgets('an unbounded width gives the drawn width', (tester) async {
      final player = video(readyVideo());
      await tester.pumpWidget(
        playerHost(
          Row(mainAxisSize: MainAxisSize.min, children: [player]),
          width: null,
        ),
      );

      expect(tester.getSize(find.byWidget(player)), const Size(280, 210));
    });
  });
}
