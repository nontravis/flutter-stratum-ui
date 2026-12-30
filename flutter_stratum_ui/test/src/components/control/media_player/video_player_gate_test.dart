import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_play_badge.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_controls.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_picture.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_vertical.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../themes/system/system_style_fakes.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/focus_ring_probe.dart';
import '../../common/media_playback/fake_playback_controller.dart';
import 'media_player_host.dart';
import 'video_full_screen_host.dart';
import 'video_player_host.dart';

const List<StratumVideoPlayerStyle> _styles = [
  StratumVideoPlayerStyle.faded,
  StratumVideoPlayerStyle.float,
];

final TargetPlatformVariant _desktop = TargetPlatformVariant.only(
  TargetPlatform.macOS,
);

// One value each, so a comparison finds them.
final Finder _scrubber = find.byType(MediaScrubber);
final Finder _volumeSlider = find.byType(StratumTrackVertical);
Finder get _retry => find.widgetWithText(StratumButton, 'Retry');
Finder get _picture => find.byType(VideoPlayerPicture);
Finder get _pictureSurface =>
    find.ancestor(of: _picture, matching: find.byType(ContainerLayout));

/// A video on the default theme in an app, so full screen can open over it.
/// Without [play] nobody has played the clip.
Future<FakeVideoPlaybackController> _pump(
  WidgetTester tester,
  StratumVideoPlayerStyle style, {
  bool play = true,
  bool disabled = false,
  double width = 480,
  WidgetSize size = WidgetSize.large,
  TextDirection direction = TextDirection.ltr,
  StratumHighContrastMode highContrast = StratumHighContrastMode.off,
  Duration duration = const Duration(seconds: 100),
  Duration position = Duration.zero,
}) async {
  final controller = readyVideo(
    wasPlayed: play,
    duration: duration,
    position: position,
  );
  // The player of the pass before goes, with its full screen route.
  await tester.pumpWidget(const SizedBox());
  await tester.pumpWidget(
    systemStyleApp(
      highContrast: highContrast,
      home: Directionality(
        textDirection: direction,
        child: Material(
          child: HitOnlyRegion(
            child: Center(
              child: SizedBox(
                width: width,
                child: video(
                  controller,
                  style: style,
                  size: size,
                  disabled: disabled,
                  captionTracks: const [englishTrack],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return controller;
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

/// Opens full screen: by its button where the page has a bar, else by the F
/// key from the picture.
Future<void> _openFullScreen(WidgetTester tester) async {
  if (enterButton.evaluate().isNotEmpty) {
    await tester.tap(enterButton);
    await tester.pumpAndSettle();
  } else {
    await _key(tester, LogicalKeyboardKey.tab);
    await _key(tester, LogicalKeyboardKey.keyF);
  }
  expect(exitButton, findsOneWidget);
}

void _fail(FakeVideoPlaybackController controller) =>
    controller.value = controller.value.copyWith(
      phase: MediaPlaybackPhase.failed,
      failure: const MediaPlaybackFailure(canRetry: true),
      isPlaying: false,
    );

/// Where a player stands: on its page after a play, and in full screen after
/// and before the first play. Before it, the page has no bar.
const List<({bool fullScreen, bool play})> _places = [
  (fullScreen: false, play: true),
  (fullScreen: true, play: true),
  (fullScreen: true, play: false),
];

Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(button('Settings'));
  await tester.pumpAndSettle();
  expect(find.text('Normal'), findsOneWidget);
}

bool _hasFocus(Finder target) {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return false;
  final targets = target.evaluate().toSet();
  var found = targets.contains(context);
  context.visitAncestorElements((ancestor) {
    found = found || targets.contains(ancestor);
    return !found;
  });
  return found;
}

/// The mouse rests on [at] long enough for whatever opens on a hover.
Future<TestGesture> _hover(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(at);
  await tester.pumpAndSettle();
  return mouse;
}

double _handleOpacity(WidgetTester tester) => tester
    .widget<AnimatedOpacity>(
      find
          .ancestor(
            of: find.byKey(handleKey),
            matching: find.byType(AnimatedOpacity),
          )
          .first,
    )
    .opacity;

/// Tabs through [stops] in turn and reads a focused look on each.
Future<void> _expectTabOrder(
  WidgetTester tester,
  List<Finder> stops, {
  required String reason,
}) async {
  for (final stop in stops) {
    // The slider is in the tree only once the volume button has the focus.
    final idle = focusRingAlpha(tester, stop);
    await _key(tester, LogicalKeyboardKey.tab);

    expect(_hasFocus(stop), isTrue, reason: '$reason $stop');
    expect(idle, 0, reason: '$reason $stop idle');
    expect(
      focusRingAlpha(tester, stop),
      greaterThan(0),
      reason: '$reason $stop focused',
    );
    if (stop == _scrubber) {
      expect(_handleOpacity(tester), 1, reason: '$reason handle');
    }
  }
}

List<Finder> _barStops(Finder fullScreenButton) => [
  button('Play'),
  _scrubber,
  button('Mute'),
  _volumeSlider,
  button('Settings'),
  fullScreenButton,
];

void main() {
  testWidgets('contrast and labels: the texts read and each tap target is '
      'named, before and after the first play, in a failure, and in full '
      'screen', (tester) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final semantics = tester.ensureSemantics();
    Future<void> check(String reason, {bool failed = false}) async {
      // Figma look: Retry is the page's primary button, whose white word reads
      // 3.76:1 on the light theme's blue.
      for (final guideline in [
        if (failed) ...[
          CustomMinimumContrastGuideline(
            finder: find.text('Video unavailable'),
          ),
          CustomMinimumContrastGuideline(
            finder: find.text('Retry'),
            minimumRatio: 3.7,
          ),
        ] else
          textContrastGuideline,
      ]) {
        await expectLater(tester, meetsGuideline(guideline), reason: reason);
      }
      await expectLater(
        tester,
        meetsGuideline(labeledTapTargetGuideline),
        reason: reason,
      );
    }

    for (final style in _styles) {
      await _pump(tester, style, play: false);
      await check('$style before play');

      final controller = await _pump(tester, style);
      await check('$style played');
      await _openFullScreen(tester);
      await check('$style full screen');
      _fail(controller);
      await tester.pumpAndSettle();
      await check('$style full screen failed', failed: true);

      _fail(await _pump(tester, style));
      await tester.pumpAndSettle();
      await check('$style failed', failed: true);

      await _pump(tester, style, play: false);
      await _openFullScreen(tester);
      await check('$style full screen before play');

      for (final scale in [1.0, 2.0]) {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        await _pump(tester, style, size: WidgetSize.small);
        await _openMenu(tester);
        await check('$style menu open at $scale');
      }
      tester.platformDispatcher.clearTextScaleFactorTestValue();
    }
    semantics.dispose();
  });

  testWidgets('keyboard and focus: Tab goes through every control, each with a '
      'focused look, on the page', (tester) async {
    for (final style in _styles) {
      await _pump(tester, style);
      expect(_handleOpacity(tester), 0, reason: '$style');

      await _expectTabOrder(tester, _barStops(enterButton), reason: '$style');

      await _pump(tester, style, play: false);
      await _expectTabOrder(tester, [
        _pictureSurface.first,
      ], reason: '$style before play');
    }
  }, variant: _desktop);

  testWidgets('keyboard and focus: Tab goes through every control, each with a '
      'focused look, in full screen', (tester) async {
    for (final style in _styles) {
      for (final play in [true, false]) {
        await _pump(tester, style, play: play);
        await _openFullScreen(tester);
        // The focus may rest where the page left it; start from none.
        FocusManager.instance.primaryFocus?.unfocus(
          disposition: UnfocusDisposition.scope,
        );
        await tester.pumpAndSettle();
        final reason = '$style played $play';

        await _expectTabOrder(tester, _barStops(exitButton), reason: reason);

        await _key(tester, LogicalKeyboardKey.tab);
        expect(_hasFocus(button('Play')), isTrue, reason: '$reason wraps');
      }
    }
  }, variant: _desktop);

  testWidgets('keyboard and focus: Tab reaches Retry of a failed clip and '
      'Enter tries again, on the page and in full screen', (tester) async {
    for (final style in _styles) {
      for (final fullScreen in [false, true]) {
        for (final play in [true, false]) {
          final reason = '$style full screen $fullScreen played $play';
          final controller = await _pump(tester, style, play: play);
          if (fullScreen) await _openFullScreen(tester);
          _fail(controller);
          await tester.pumpAndSettle();
          FocusManager.instance.primaryFocus?.unfocus(
            disposition: UnfocusDisposition.scope,
          );
          await tester.pumpAndSettle();
          expect(focusRingAlpha(tester, _retry), 0, reason: reason);

          await _key(tester, LogicalKeyboardKey.tab);
          expect(_hasFocus(_retry), isTrue, reason: reason);
          expect(
            focusRingAlpha(tester, _retry),
            greaterThan(0),
            reason: reason,
          );
          await _key(tester, LogicalKeyboardKey.enter);
          expect(controller.commands, ['load'], reason: reason);
        }
      }
    }
  }, variant: _desktop);

  testWidgets('pointer and drag: a click on the empty space of the bar sends '
      'no command, on the page and in full screen', (tester) async {
    for (final style in _styles) {
      for (final fullScreen in [false, true]) {
        final reason = '$style full screen $fullScreen';
        final controller = await _pump(tester, style);
        if (fullScreen) await _openFullScreen(tester);
        final bar = tester.getRect(find.byType(VideoPlayerControls));
        final play = tester.getRect(button('Play'));
        // Beside play, inside the panel; in the faded style, between the
        // times and the buttons of the other end.
        final empty = style == StratumVideoPlayerStyle.float
            ? Offset((bar.left + play.left) / 2 + 2, play.center.dy)
            : Offset(bar.center.dx, play.center.dy);

        await tester.tapAt(empty, kind: PointerDeviceKind.mouse);
        await tester.pumpAndSettle();

        expect(controller.commands, isEmpty, reason: reason);
      }
    }
  }, variant: _desktop);

  testWidgets('reduced motion: under the platform’s reduceMotion one frame '
      'settles the bar, the caption, and full screen', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(reduceMotion: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    Future<void> expectSettled(Finder target, String reason) async {
      final first = tester.getRect(target);
      await tester.pumpAndSettle();
      expect(tester.getRect(target), first, reason: reason);
    }

    for (final style in _styles) {
      final controller = await _pump(tester, style);
      controller.setCaption(englishTrack);
      controller.value = controller.value.copyWith(isPlaying: true);
      await tester.pumpAndSettle();
      final caption = find.text('Hello');
      final above = tester.getRect(caption);
      // A finger hides the bar, and the caption goes down with it.
      await tester.tapAt(tester.getCenter(_picture) - const Offset(0, 60));
      await tester.pump();
      expect(tester.getRect(caption).top, greaterThan(above.top));
      await expectSettled(caption, '$style hides');
      // The next tap is no second one of a double tap.
      await tester.pump(kDoubleTapTimeout);

      await tester.tapAt(tester.getCenter(_picture) - const Offset(0, 60));
      await tester.pump();
      expect(tester.getRect(caption), above, reason: '$style shows');

      await tester.tap(enterButton);
      await tester.pump();
      await expectSettled(_picture.last, '$style opens');
      await tester.tap(exitButton);
      await tester.pump();
      await tester.pump();
      expect(exitButton, findsNothing, reason: '$style leaves');

      final fresh = await _pump(tester, style, play: false);
      await fresh.play();
      fresh.reportPosition(const Duration(seconds: 1));
      await tester.pump();
      await expectSettled(button('Pause'), '$style bar comes');

      final unplayed = await _pump(tester, style, play: false);
      await _key(tester, LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.pump();
      await expectSettled(_picture.last, '$style opens before play');
      await unplayed.play();
      unplayed.reportPosition(const Duration(seconds: 1));
      await tester.pump();
      await expectSettled(button('Pause'), '$style full screen plays');
    }
  });

  testWidgets('text scale: at twice the text size on a phone nothing '
      'overflows, before and after the first play, in a failure, and in full '
      'screen held both ways', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    const long = Duration(hours: 2);
    // A time with room is drawn whole; one with none is left out, never cut.
    void expectTimes(
      String reason,
      StratumVideoPlayerStyle style, {
      required bool isWide,
      required bool isTall,
    }) {
      final past = isWide || (isTall && style == StratumVideoPlayerStyle.faded);
      final box = tester.getRect(_picture.last);
      for (final (time, drawn) in [('0:00:00', past), ('2:00:00', isWide)]) {
        expect(
          find.text(time),
          drawn ? findsOneWidget : findsNothing,
          reason: '$reason $time',
        );
        if (!drawn) continue;
        final rect = tester.getRect(find.text(time));
        expect(box.expandToInclude(rect), box, reason: '$reason $time');
      }
    }

    for (final style in _styles) {
      for (final phone in const [Size(360, 640), Size(640, 360)]) {
        tester.view.physicalSize = phone;
        final isWide = phone.width > phone.height;
        final reason = '$style $phone';

        await _pump(tester, style, play: false, width: 320);
        expect(tester.takeException(), isNull, reason: '$reason before play');

        // Narrower than the screen, the page has no room for a time.
        await _pump(tester, style, width: 320, duration: long);
        expect(tester.takeException(), isNull, reason: '$reason narrow');
        expectTimes('$reason narrow', style, isWide: false, isTall: false);

        for (final play in [true, false]) {
          final controller = await _pump(
            tester,
            style,
            play: play,
            width: phone.width,
            duration: long,
          );
          expect(tester.takeException(), isNull, reason: '$reason $play');
          if (play) {
            expectTimes(reason, style, isWide: isWide, isTall: !isWide);
          }

          await _openFullScreen(tester);
          final full = '$reason full screen played $play';
          expect(tester.takeException(), isNull, reason: full);
          expectTimes(full, style, isWide: isWide, isTall: !isWide);
          _fail(controller);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$full failed');
          expect(exitButton, findsOneWidget);
        }

        _fail(await _pump(tester, style, width: 320));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$reason failed');

        // Held upright, the settings button is dropped at this text size.
        await _pump(tester, style, size: WidgetSize.small, width: phone.width);
        for (final fullScreen in [false, true]) {
          if (fullScreen) await _openFullScreen(tester);
          final menu = '$reason menu full screen $fullScreen';
          expect(
            button('Settings'),
            isWide ? findsOneWidget : findsNothing,
            reason: menu,
          );
          if (!isWide) continue;
          await _openMenu(tester);
          expect(tester.takeException(), isNull, reason: menu);
          await _key(tester, LogicalKeyboardKey.escape);
        }
      }
    }
  });

  testWidgets(
    'target size: every target meets the platform size, before and after the '
    'first play, in a failure, and in full screen',
    (tester) async {
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final semantics = tester.ensureSemantics();
      final guideline = switch (defaultTargetPlatform) {
        TargetPlatform.iOS => iOSTapTargetGuideline,
        TargetPlatform.android => androidTapTargetGuideline,
        _ => const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
      };
      Future<void> check(String reason) =>
          expectLater(tester, meetsGuideline(guideline), reason: reason);

      for (final style in _styles) {
        for (final size in [WidgetSize.small, WidgetSize.large]) {
          final reason = '$style $size';
          await _pump(tester, style, play: false, size: size);
          await check('$reason before play');

          var controller = await _pump(tester, style, size: size);
          await check('$reason played');
          await _openFullScreen(tester);
          await check('$reason full screen');
          _fail(controller);
          await tester.pumpAndSettle();
          await check('$reason full screen failed');

          controller = await _pump(tester, style, size: size);
          _fail(controller);
          await tester.pumpAndSettle();
          await check('$reason failed');

          await _pump(tester, style, play: false, size: size);
          await _openFullScreen(tester);
          await check('$reason full screen before play');
        }
        for (final scale in [1.0, 2.0]) {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          await _pump(tester, style, size: WidgetSize.small);
          await _openMenu(tester);
          await check('$style menu open at $scale');
        }
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      }
      semantics.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('screen reader: the group named for the player holds each '
      'control, before and after the first play and in full screen', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    FinderBase<SemanticsNode> inGroup(Pattern label) =>
        find.semantics.descendant(
          of: find.semantics.byLabel('Lesson 1'),
          matching: find.semantics.byLabel(label),
        );
    void expectBar(String fullScreen, String reason) {
      for (final name in ['Play', 'Mute', 'Settings', fullScreen]) {
        expect(inGroup(name), findsOne, reason: '$reason $name');
        expect(
          tester.getSemantics(find.bySemanticsLabel(name)),
          isSemantics(label: name, isButton: true, hasTapAction: true),
          reason: '$reason $name',
        );
      }
      expect(inGroup('Playback position'), findsOne, reason: reason);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Playback position')),
        isSemantics(isSlider: true),
        reason: reason,
      );
    }

    for (final style in _styles) {
      await _pump(tester, style, play: false);
      expect(inGroup('Play, Lesson 1'), findsOne, reason: '$style');
      expect(find.semantics.byLabel('Playback position'), findsNothing);
      await _openFullScreen(tester);
      expectBar('Exit full screen', '$style not played, full screen');

      await _pump(tester, style);
      expectBar('Full screen', '$style page');
      await _openFullScreen(tester);
      expectBar('Exit full screen', '$style full screen');
    }
    semantics.dispose();
  });

  testWidgets('color-only meaning: each state changes a glyph or shows words, '
      'under high contrast', (tester) async {
    Finder badge(Finder matching) =>
        find.descendant(of: find.byType(VideoPlayBadge), matching: matching);
    Finder inButton(String name, IconData icon) =>
        find.descendant(of: button(name), matching: find.byIcon(icon));

    for (final style in _styles) {
      final fresh = await _pump(
        tester,
        style,
        play: false,
        highContrast: StratumHighContrastMode.on,
      );
      expect(badge(find.byIcon(PhosphorIconsFill.play)), findsOneWidget);
      fresh.value = fresh.value.copyWith(
        phase: MediaPlaybackPhase.loading,
        isPlaying: true,
      );
      await tester.pump();
      expect(badge(find.byType(StratumSpinnerIndeterminate)), findsOneWidget);

      late FakeVideoPlaybackController controller;
      for (final (:fullScreen, :play) in _places) {
        final reason = '$style full screen $fullScreen played $play';
        controller = await _pump(
          tester,
          style,
          play: play,
          highContrast: StratumHighContrastMode.on,
        );
        if (fullScreen) await _openFullScreen(tester);
        expect(
          inButton(
            fullScreen ? 'Exit full screen' : 'Full screen',
            fullScreen
                ? PhosphorIconsRegular.cornersIn
                : PhosphorIconsRegular.cornersOut,
          ),
          findsOneWidget,
          reason: reason,
        );
        expect(inButton('Play', PhosphorIconsFill.play), findsOneWidget);
        expect(
          inButton('Mute', PhosphorIconsFill.speakerSimpleHigh),
          findsOneWidget,
        );

        controller.value = controller.value.copyWith(
          isPlaying: true,
          isMuted: true,
        );
        await tester.pump();
        expect(
          inButton('Pause', PhosphorIconsFill.pause),
          findsOneWidget,
          reason: reason,
        );
        expect(
          inButton('Unmute', PhosphorIconsFill.speakerSimpleSlash),
          findsOneWidget,
          reason: reason,
        );

        controller.value = controller.value.copyWith(
          isPlaying: false,
          isEnded: true,
        );
        await tester.pump();
        expect(
          inButton('Replay', PhosphorIconsFill.arrowCounterClockwise),
          findsOneWidget,
          reason: reason,
        );
      }

      _fail(controller);
      await tester.pumpAndSettle();
      expect(find.text('Video unavailable'), findsOneWidget);
      expect(_retry, findsOneWidget);

      // Disabled reads by its fade, not by a color.
      for (final play in [true, false]) {
        await _pump(
          tester,
          style,
          play: play,
          disabled: true,
          highContrast: StratumHighContrastMode.on,
        );
        expect(
          find.ancestor(
            of: play ? button('Play') : find.byType(VideoPlayBadge),
            matching: find.byWidgetPredicate(
              (widget) => widget is AnimatedOpacity && widget.opacity == 0.5,
            ),
          ),
          findsOneWidget,
          reason: '$style disabled played $play',
        );
      }
    }
  });

  testWidgets('pointer and drag: a tap on the scrubber seeks and one on the '
      'volume slider sets the volume, on the page and in full screen', (
    tester,
  ) async {
    for (final style in _styles) {
      for (final (:fullScreen, :play) in _places) {
        final reason = '$style full screen $fullScreen played $play';
        final controller = await _pump(tester, style, play: play);
        if (fullScreen) await _openFullScreen(tester);

        await tester.tap(_scrubber);
        await tester.pumpAndSettle();
        expect(
          controller.commands.where((c) => c.startsWith('seek')),
          hasLength(1),
          reason: reason,
        );

        final mouse = await _hover(tester, tester.getCenter(button('Mute')));
        final slider = tester.getRect(_volumeSlider);
        await tester.tapAt(slider.bottomCenter - const Offset(0, 8));
        await tester.pumpAndSettle();
        expect(controller.value.volume, lessThan(0.5), reason: reason);
        await mouse.removePointer();
        await tester.pumpAndSettle();
      }
    }
  }, variant: _desktop);

  testWidgets('mouse cursor: the picture, the buttons, the tracks, and Retry '
      'show the tap cursor, and a disabled player does not', (tester) async {
    Future<void> expectTap(Offset at, String reason) async =>
        expect(await cursorAt(tester, at), enabledTapCursor, reason: reason);
    // Above the bar and the badge.
    Offset onPicture() =>
        tester.getRect(_picture.last).topCenter + const Offset(0, 24);

    for (final style in _styles) {
      await _pump(tester, style, play: false);
      await expectTap(onPicture(), '$style picture before play');
      await expectTap(tester.getCenter(_picture), '$style badge');

      for (final (:fullScreen, :play) in _places) {
        final controller = await _pump(tester, style, play: play);
        if (fullScreen) await _openFullScreen(tester);
        final reason = '$style full screen $fullScreen played $play';
        await expectTap(onPicture(), '$reason picture');
        for (final name in [
          'Play',
          'Mute',
          'Settings',
          if (fullScreen) 'Exit full screen' else 'Full screen',
        ]) {
          await expectTap(tester.getCenter(button(name)), '$reason $name');
          await tester.pumpAndSettle();
        }
        await expectTap(tester.getCenter(_scrubber), '$reason scrubber');
        final mouse = await _hover(tester, tester.getCenter(button('Mute')));
        await mouse.moveTo(tester.getCenter(_volumeSlider));
        await tester.pump();
        expect(
          tester.binding.mouseTracker.debugDeviceActiveCursor(1),
          enabledTapCursor,
          reason: '$reason volume slider',
        );
        await mouse.removePointer();
        await tester.pumpAndSettle();

        _fail(controller);
        await tester.pumpAndSettle();
        await expectTap(tester.getCenter(_retry), '$reason Retry');
      }

      await _pump(tester, style, disabled: true);
      for (final (name, target) in [
        for (final name in ['Play', 'Mute', 'Settings', 'Full screen'])
          (name, button(name)),
        ('scrubber', _scrubber),
      ]) {
        expect(
          await cursorAt(tester, tester.getCenter(target)),
          SystemMouseCursors.forbidden,
          reason: '$style disabled $name',
        );
        await tester.pumpAndSettle();
      }
      // No volume slider opens, so no cursor over one can ask for a tap.
      final mouse = await _hover(tester, tester.getCenter(button('Mute')));
      expect(_volumeSlider, findsNothing, reason: '$style disabled slider');
      await mouse.moveTo(
        tester.getRect(button('Mute')).topCenter - const Offset(0, 40),
      );
      await tester.pump();
      expect(
        tester.binding.mouseTracker.debugDeviceActiveCursor(1),
        isNot(SystemMouseCursors.click),
        reason: '$style disabled above Mute',
      );
      await mouse.removePointer();
      await tester.pumpAndSettle();
      expect(
        await cursorAt(tester, onPicture()),
        isNot(SystemMouseCursors.click),
        reason: '$style disabled picture',
      );
    }
  }, variant: _desktop);

  testWidgets('right-to-left text mirrors the row and leaves both tracks as '
      'they are', (tester) async {
    for (final style in _styles) {
      for (final (:fullScreen, :play) in _places) {
        final reason = '$style full screen $fullScreen played $play';
        final controller = await _pump(
          tester,
          style,
          play: play,
          direction: TextDirection.rtl,
          position: play ? const Duration(seconds: 25) : Duration.zero,
        );
        if (fullScreen) await _openFullScreen(tester);
        double middleOf(Finder target) => tester.getCenter(target).dx;
        expect(
          middleOf(button('Play')),
          greaterThan(middleOf(button('Mute'))),
          reason: reason,
        );
        expect(
          middleOf(button('Mute')),
          greaterThan(middleOf(fullScreen ? exitButton : enterButton)),
          reason: reason,
        );

        final rail = tester.getRect(
          find.descendant(of: _scrubber, matching: find.byKey(railKey)),
        );
        final fill = tester.getRect(
          find.descendant(of: _scrubber, matching: find.byKey(fillKey)),
        );
        expect(fill.left, moreOrLessEquals(rail.left), reason: reason);
        expect(fill.width, lessThan(rail.width / 2), reason: reason);
        await tester.tapAt(Offset(rail.left + 8, rail.center.dy));
        await tester.pumpAndSettle();
        expect(
          controller.value.position,
          lessThan(const Duration(seconds: 20)),
          reason: reason,
        );

        final mouse = await _hover(tester, tester.getCenter(button('Mute')));
        final slider = tester.getRect(_volumeSlider);
        await tester.tapAt(slider.topCenter + const Offset(0, 8));
        await tester.pumpAndSettle();
        final high = controller.value.volume;
        await tester.tapAt(slider.bottomCenter - const Offset(0, 8));
        await tester.pumpAndSettle();
        expect(controller.value.volume, lessThan(high), reason: reason);
        await mouse.removePointer();
        await tester.pumpAndSettle();
      }
    }
  }, variant: _desktop);
}
