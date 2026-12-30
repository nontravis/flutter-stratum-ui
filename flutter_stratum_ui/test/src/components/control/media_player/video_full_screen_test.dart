import 'dart:ui' show PointerDeviceKind, SemanticsFlag;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/rendering.dart' show RendererBinding, SemanticsNode;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/thumb_hash_image.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_time_text.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_volume_slider.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_caption_text.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_controls.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_picture.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/media_playback/fake_playback_controller.dart';
import '../../display/media/fake_picture.dart';
import 'media_player_host.dart';
import 'video_full_screen_host.dart';
import 'video_player_host.dart';

const Key _view = FakeVideoPlaybackController.viewKey;
const _rest = Duration(seconds: 3);
const _hash = '3OcRJYB4d3h/iIeHeEh3eIhw+j2w';

/// A clip that plays.
FakeVideoPlaybackController _playing() {
  final controller = readyVideo();
  controller.value = controller.value.copyWith(isPlaying: true);
  return controller;
}

Future<void> _pump(
  WidgetTester tester,
  Widget child, {
  GlobalKey<NavigatorState>? navigatorKey,
}) => tester.pumpWidget(fullScreenApp(child, navigatorKey: navigatorKey));

/// Sends Tab until the focus sits inside [target].
Future<void> _tabTo(WidgetTester tester, Finder target) async {
  for (var presses = 0; presses < 8; presses++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    if (_hasFocus(tester, target)) return;
  }
  fail('Tab never reached $target');
}

bool _hasFocus(WidgetTester tester, Finder target) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null || target.evaluate().isEmpty) return false;
  final element = tester.element(target);
  var isInside = focused == element;
  focused.visitAncestorElements((ancestor) {
    isInside = isInside || ancestor == element;
    return !isInside;
  });
  return isInside;
}

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('full screen fills the window and calls no command on the '
      'controller', (tester) async {
    final controller = _playing();
    await _pump(tester, video(controller));

    await enterFullScreen(tester);

    expect(
      tester.getRect(find.byType(VideoPlayerPicture)),
      const Rect.fromLTWH(0, 0, 800, 600),
    );
    expect(controller.commands, isEmpty);
  });

  testWidgets('the button, Escape, and the system’s back each leave it', (
    tester,
  ) async {
    final controller = _playing();
    await _pump(tester, video(controller));

    for (final leave in <Future<void> Function()>[
      () => tester.tap(exitButton),
      () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
      () async => tester.binding.handlePopRoute(),
    ]) {
      await enterFullScreen(tester);
      expect(exitButton, findsOneWidget);

      await leave();
      await tester.pumpAndSettle();

      expect(exitButton, findsNothing);
      expect(enterButton, findsOneWidget);
    }
    expect(controller.commands, isEmpty);
  });

  testWidgets('leaving returns the focus to the button', (tester) async {
    await _pump(tester, video(_playing()));
    await _tabTo(tester, enterButton);

    await _press(tester, LogicalKeyboardKey.enter);
    expect(exitButton, findsOneWidget);
    expect(_hasFocus(tester, enterButton), isFalse);
    await _press(tester, LogicalKeyboardKey.escape);

    expect(exitButton, findsNothing);
    expect(_hasFocus(tester, enterButton), isTrue);
  });

  testWidgets('color-only meaning: the button’s icon says what the next press '
      'does', (tester) async {
    await _pump(tester, video(_playing()));
    expect(find.byIcon(PhosphorIconsRegular.cornersOut), findsOneWidget);

    await enterFullScreen(tester);

    expect(find.byIcon(PhosphorIconsRegular.cornersIn), findsOneWidget);
    expect(find.byIcon(PhosphorIconsRegular.cornersOut), findsNothing);
  });

  testWidgets('the view is mounted once at any time', (tester) async {
    await _pump(tester, video(_playing()));
    final view = find.byKey(_view, skipOffstage: false);

    Future<void> watch() async {
      for (var frame = 0; frame < 20; frame++) {
        await tester.pump(const Duration(milliseconds: 40));
        expect(view, findsOneWidget, reason: 'frame $frame');
      }
    }

    expect(view, findsOneWidget);
    await tester.tap(enterButton);
    await watch();
    await tester.tap(exitButton);
    await watch();
  });

  testWidgets('the page shows black while full screen holds the view', (
    tester,
  ) async {
    await _pump(tester, video(_playing()));

    await enterFullScreen(tester);

    final pictures = find.byType(VideoPlayerPicture, skipOffstage: false);
    expect(pictures, findsNWidgets(2));
    expect(
      find.descendant(
        of: pictures.first,
        matching: find.byKey(_view, skipOffstage: false),
        skipOffstage: false,
      ),
      findsNothing,
    );
  });

  testWidgets('a clip paused at its start after a play keeps its frame back '
      'on the page', (tester) async {
    final controller = _playing();
    final image = await pictureOf(tester);
    await _pump(tester, video(controller, poster: ReadyPicture(image)));
    await enterFullScreen(tester);
    await controller.pause();

    await tester.tap(exitButton);
    await tester.pumpAndSettle();

    expect(find.byKey(_view), findsOneWidget);
  });

  testWidgets('the caption, the speed, and the hidden controls carry over', (
    tester,
  ) async {
    final controller = _playing()..setCaption(englishTrack);
    await controller.setSpeed(1.5);
    await _pump(tester, video(controller, captionTracks: [englishTrack]));

    await enterFullScreen(tester);

    expect(find.byType(VideoCaptionText), findsOneWidget);
    expect(find.text('Hello'), findsOneWidget);
    expect(controller.value.speed, 1.5);
    // The controls hide after their rest, in full screen as on the page.
    await tester.pump(_rest);
    await tester.pumpAndSettle();
    final opacity = tester.widget<AnimatedOpacity>(
      find
          .ancestor(
            of: find.byType(VideoPlayerControls),
            matching: find.byType(AnimatedOpacity),
          )
          .first,
    );
    expect(opacity.opacity, 0);
    // A move brings them back, and the menu marks the speed.
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: const Offset(400, 100));
    await mouse.moveTo(const Offset(420, 100));
    await tester.pumpAndSettle();
    await tester.tap(button('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('1.5'), findsOneWidget);
  });

  testWidgets('a video that has not played keeps its clear poster in full '
      'screen, with no second blur or fade', (tester) async {
    final image = await pictureOf(tester);
    final poster = ReadyPicture(image);
    await _pump(tester, video(idleVideo(), poster: poster, thumbHash: _hash));
    await tester.pumpAndSettle();

    // No bar before the first play, so the F key opens it.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    // The route's picture, over the page's.
    final picture = find.byType(VideoPlayerPicture).last;
    expect(
      find.descendant(
        of: picture,
        matching: find.byWidgetPredicate(
          (widget) => widget is Image && widget.image is ThumbHashImage,
        ),
      ),
      findsNothing,
    );
    final drawn = tester.widget<RawImage>(
      find.descendant(of: picture, matching: find.byType(RawImage)),
    );
    expect(drawn.image!.isCloneOf(image), isTrue);
    expect(drawn.opacity?.value ?? 1, 1);
  });

  testWidgets('a poster that still loads keeps its blur in full screen', (
    tester,
  ) async {
    await _pump(
      tester,
      video(idleVideo(), poster: PendingPicture(), thumbHash: _hash),
    );

    // No bar before the first play, so the F key opens it.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (widget) => widget is Image && widget.image is ThumbHashImage,
      ),
      findsOneWidget,
    );
  });

  testWidgets('keyboard and focus: Tab goes to the full screen button after '
      'the settings button', (tester) async {
    await _pump(tester, video(_playing()));

    await _tabTo(tester, button('Settings'));
    await _press(tester, LogicalKeyboardKey.tab);

    expect(_hasFocus(tester, enterButton), isTrue);
  });

  testWidgets('F enters and leaves', (tester) async {
    await _pump(tester, video(_playing()));
    await _tabTo(tester, button('Pause'));

    await _press(tester, LogicalKeyboardKey.keyF);
    expect(exitButton, findsOneWidget);
    await _press(tester, LogicalKeyboardKey.keyF);

    expect(exitButton, findsNothing);
    expect(_hasFocus(tester, button('Pause')), isTrue);
  });

  testWidgets('with no controls there is no button, and F does nothing', (
    tester,
  ) async {
    await _pump(
      tester,
      video(_playing(), style: StratumVideoPlayerStyle.noControl),
    );
    expect(enterButton, findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);

    await _press(tester, LogicalKeyboardKey.keyF);

    expect(
      find.byType(VideoPlayerPicture, skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('a swapped controller closes it', (tester) async {
    await _pump(tester, video(_playing()));
    await enterFullScreen(tester);

    await _pump(tester, video(_playing()));
    await tester.pumpAndSettle();

    expect(exitButton, findsNothing);
    expect(enterButton, findsOneWidget);
    expect(find.byKey(_view), findsOneWidget);
  });

  testWidgets('a disposed controller closes it', (tester) async {
    final controller = FakeVideoPlaybackController()..wasPlayedBefore = true;
    controller.value = controller.value.copyWith(
      phase: MediaPlaybackPhase.ready,
      isPlaying: true,
    );
    await _pump(tester, video(controller));
    await enterFullScreen(tester);

    controller.dispose();
    await tester.pumpAndSettle();

    expect(exitButton, findsNothing);
    expect(enterButton, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a disposed controller opens nothing', (tester) async {
    final controller = readyVideo();
    await _pump(tester, video(controller));
    controller.dispose();
    await tester.pumpAndSettle();

    await tester.tap(enterButton);
    await tester.pumpAndSettle();

    expect(exitButton, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a player removed from its page closes it', (tester) async {
    final controller = _playing();
    await _pump(tester, video(controller));
    await enterFullScreen(tester);

    await _pump(tester, const SizedBox());
    await tester.pumpAndSettle();

    expect(exitButton, findsNothing);
    expect(find.byKey(_view, skipOffstage: false), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a page popped under it closes it', (tester) async {
    final navigator = GlobalKey<NavigatorState>();
    await _pump(tester, const SizedBox(), navigatorKey: navigator);
    final page = MaterialPageRoute<void>(
      builder: (_) => Material(
        child: HitOnlyRegion(child: Center(child: video(_playing()))),
      ),
    );
    navigator.currentState!.push(page);
    await tester.pumpAndSettle();
    await enterFullScreen(tester);

    navigator.currentState!.removeRoute(page);
    await tester.pumpAndSettle();

    expect(exitButton, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a player that becomes disabled leaves full screen', (
    tester,
  ) async {
    final controller = _playing();
    await _pump(tester, video(controller));
    await enterFullScreen(tester);

    await _pump(tester, video(controller, disabled: true));
    await tester.pumpAndSettle();

    expect(exitButton, findsNothing);
  });

  testWidgets('a player whose controls go leaves full screen', (tester) async {
    final controller = _playing();
    await _pump(tester, video(controller));
    await enterFullScreen(tester);

    await _pump(
      tester,
      video(controller, style: StratumVideoPlayerStyle.noControl),
    );
    await tester.pumpAndSettle();

    expect(
      find.byType(VideoPlayerPicture, skipOffstage: false),
      findsOneWidget,
    );
  });

  testWidgets('a disabled player opens nothing', (tester) async {
    await _pump(tester, video(_playing(), disabled: true));

    await tester.tap(enterButton, warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(exitButton, findsNothing);
  });

  testWidgets('a change to the player shows in full screen', (tester) async {
    final controller = _playing();
    final speeds = ValueNotifier<List<double>>(const [1, 2]);
    addTearDown(speeds.dispose);
    // Rebuilds the player alone, with no change to the app above the route.
    await _pump(
      tester,
      ValueListenableBuilder(
        valueListenable: speeds,
        builder: (_, value, _) => video(controller, speeds: value),
      ),
    );
    await enterFullScreen(tester);
    expect(button('Settings'), findsOneWidget);

    speeds.value = const [1];
    await tester.pumpAndSettle();

    expect(button('Settings'), findsNothing);
    expect(exitButton, findsOneWidget);
  });

  testWidgets('two quick presses open one', (tester) async {
    final navigator = GlobalKey<NavigatorState>();
    await _pump(tester, video(_playing()), navigatorKey: navigator);
    final onPressed =
        (tester.widget(enterButton) as dynamic).onPressed as VoidCallback;

    onPressed();
    onPressed();
    await tester.pumpAndSettle();
    navigator.currentState!.pop();
    await tester.pumpAndSettle();

    expect(exitButton, findsNothing);
    expect(navigator.currentState!.canPop(), isFalse);
  });

  testWidgets('reduced motion: it comes and goes at once', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await _pump(tester, video(_playing()));

    await tester.tap(enterButton);
    await tester.pump();
    expect(tester.hasRunningAnimations, isFalse);
    expect(exitButton, findsOneWidget);
    await tester.tap(exitButton);
    await tester.pump();
    await tester.pump();

    expect(exitButton, findsNothing);
    expect(enterButton, findsOneWidget);
  });

  testWidgets('with motion it fades in', (tester) async {
    await _pump(tester, video(_playing()));

    await tester.tap(enterButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 20));

    final fades = tester.widgetList<FadeTransition>(
      find.ancestor(of: exitButton, matching: find.byType(FadeTransition)),
    );
    expect(fades.map((fade) => fade.opacity.value), anyElement(lessThan(1)));
  });

  testWidgets('the cursor hides with the controls and comes back with a move', (
    tester,
  ) async {
    await _pump(tester, video(_playing()));
    await enterFullScreen(tester);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: const Offset(400, 100));
    await tester.pump();
    MouseCursor? cursor() =>
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1);
    expect(cursor(), isNot(SystemMouseCursors.none));

    await tester.pump(_rest);
    await tester.pumpAndSettle();
    expect(cursor(), SystemMouseCursors.none);

    await mouse.moveTo(const Offset(410, 100));
    await tester.pumpAndSettle();
    expect(cursor(), isNot(SystemMouseCursors.none));
  });

  testWidgets('an open settings menu goes before full screen does', (
    tester,
  ) async {
    await _pump(tester, video(_playing()));
    await enterFullScreen(tester);
    await tester.tap(button('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Normal'), findsOneWidget);

    await _press(tester, LogicalKeyboardKey.escape);

    expect(find.text('Normal'), findsNothing);
    expect(exitButton, findsOneWidget);
  });

  testWidgets('after Escape closes the menu by key, the button’s name takes '
      'the next one, and the third leaves', (tester) async {
    await _pump(tester, video(_playing()));
    await enterFullScreen(tester);
    await _tabTo(tester, button('Settings'));
    await _press(tester, LogicalKeyboardKey.enter);
    expect(find.text('Normal'), findsOneWidget);

    await _press(tester, LogicalKeyboardKey.escape);
    expect(find.text('Normal'), findsNothing);
    await _press(tester, LogicalKeyboardKey.escape);
    expect(exitButton, findsOneWidget);
    await _press(tester, LogicalKeyboardKey.escape);

    expect(exitButton, findsNothing);
  });

  testWidgets('a second press on the way out leaves the page where it is', (
    tester,
  ) async {
    final navigator = GlobalKey<NavigatorState>();
    await _pump(tester, const SizedBox(), navigatorKey: navigator);
    navigator.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => Material(
          child: HitOnlyRegion(child: Center(child: video(_playing()))),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await enterFullScreen(tester);
    final onPressed =
        (tester.widget(exitButton) as dynamic).onPressed as VoidCallback;

    onPressed();
    await tester.pump();
    onPressed();
    await tester.pumpAndSettle();

    expect(enterButton, findsOneWidget);
    expect(navigator.currentState!.canPop(), isTrue);
  });

  testWidgets('C turns the captions on in full screen', (tester) async {
    final controller = _playing();
    await _pump(tester, video(controller, captionTracks: [englishTrack]));
    await enterFullScreen(tester);

    await _press(tester, LogicalKeyboardKey.keyC);

    expect(controller.value.captionTrack, englishTrack);
  });

  testWidgets('the keys work at once, with no control focused', (tester) async {
    final controller = _playing();
    await _pump(tester, video(controller));
    await enterFullScreen(tester);

    await _press(tester, LogicalKeyboardKey.keyM);
    expect(controller.commands, ['setMuted true']);
    await _press(tester, LogicalKeyboardKey.escape);

    expect(exitButton, findsNothing);
  });

  testWidgets('the controls stay clear of what the screen cuts off', (
    tester,
  ) async {
    tester.view.padding = const FakeViewPadding(bottom: 90);
    addTearDown(tester.view.reset);
    await _pump(tester, video(_playing()));

    await enterFullScreen(tester);

    expect(tester.getRect(exitButton).bottom, lessThanOrEqualTo(600 - 30 - 8));
  });

  testWidgets('full screen draws no frame around the picture', (tester) async {
    Finder framed() => find.byWidgetPredicate(
      (widget) => widget is ContainerLayout && widget.style?.border is Border,
    );
    await _pump(tester, video(_playing()));
    final onPage = framed().evaluate().length;

    await enterFullScreen(tester);

    final picture = find.byType(VideoPlayerPicture).last;
    final clip = tester.widget<ClipRRect>(
      find.ancestor(of: picture, matching: find.byType(ClipRRect)).first,
    );
    expect(clip.borderRadius, BorderRadius.zero);
    // The page is offstage under the route, so this counts the route's alone.
    expect(framed().evaluate().length, onPage - 1);
  });

  testWidgets('it keeps the direction and the theme of the player’s place', (
    tester,
  ) async {
    const local = Color(0xFF123456);
    await _pump(
      tester,
      Theme(
        data: ThemeData(primaryColor: local),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: video(_playing()),
        ),
      ),
    );

    await enterFullScreen(tester);

    // Below the captured themes, and above the dark theme of the bar.
    final context = tester.element(find.byType(VideoPlayerPicture).last);
    expect(Directionality.of(context), TextDirection.rtl);
    expect(Theme.of(context).primaryColor, local);
  });

  testWidgets('a page key in full screen leaves a scroll view around the app '
      'still', (tester) async {
    final scroll = ScrollController();
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: SingleChildScrollView(
          controller: scroll,
          child: Column(
            children: [
              SizedBox(
                width: 800,
                height: 600,
                child: fullScreenApp(video(_playing())),
              ),
              const SizedBox(height: 600),
            ],
          ),
        ),
      ),
    );
    await enterFullScreen(tester);

    await _press(tester, LogicalKeyboardKey.pageDown);

    expect(scroll.offset, 0);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('screen reader: the button reads as a button named by what the '
      'next press does', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, video(_playing()));
    Matcher named(String name) => isSemantics(
      label: name,
      isButton: true,
      isEnabled: true,
      hasTapAction: true,
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Full screen')),
      named('Full screen'),
    );

    await enterFullScreen(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel('Exit full screen')),
      named('Exit full screen'),
    );
    semantics.dispose();
  });

  testWidgets(
    'target size: the button meets the platform’s size, on the page and in '
    'full screen',
    (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(tester, video(_playing(), size: WidgetSize.small));
      final guideline = switch (defaultTargetPlatform) {
        TargetPlatform.iOS => iOSTapTargetGuideline,
        TargetPlatform.android => androidTapTargetGuideline,
        _ => const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
      };
      await expectLater(tester, meetsGuideline(guideline));

      await enterFullScreen(tester);

      await expectLater(tester, meetsGuideline(guideline));
      semantics.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
      TargetPlatform.macOS,
    }),
  );

  testWidgets('contrast and labels: every button in full screen has a name', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, video(_playing()));
    await enterFullScreen(tester);

    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });

  testWidgets('text scale: full screen at twice the text size overflows '
      'nothing', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await _pump(tester, video(_playing(), captionTracks: [englishTrack]));

    await enterFullScreen(tester);

    expect(tester.takeException(), isNull);
    expect(exitButton, findsOneWidget);
  });

  // A known limit: the route takes the player's themes and direction, and no
  // media query set around the player.
  testWidgets('text scale: a text size set around one player is not taken by '
      'full screen', (tester) async {
    await tester.pumpWidget(
      fullScreenApp(
        width: 600,
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: video(_playing()),
          ),
        ),
      ),
    );
    double scaledTen() => tester
        .widget<RichText>(
          find
              .descendant(
                of: find.byType(MediaTimeText),
                matching: find.byType(RichText),
              )
              .first,
        )
        .textScaler
        .scale(10);
    expect(scaledTen(), 20);

    await enterFullScreen(tester);

    expect(scaledTen(), 10);
  });

  testWidgets('mouse cursor: a hand over the full screen button on the web, '
      'on the page and in full screen', (tester) async {
    await _pump(tester, video(_playing()));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    Future<void> expectHandOver(Finder target) async {
      await mouse.moveTo(tester.getCenter(target));
      await tester.pumpAndSettle();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        WidgetStateMouseCursor.adaptiveClickable.resolve({}),
      );
    }

    await expectHandOver(enterButton);
    await enterFullScreen(tester);
    await expectHandOver(exitButton);
  });

  testWidgets('from inside a tab’s own navigator it covers the whole window', (
    tester,
  ) async {
    final controller = _playing();
    await _pump(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 300,
            child: Navigator(
              onGenerateRoute: (_) => MaterialPageRoute<void>(
                builder: (_) => Material(
                  child: HitOnlyRegion(child: Center(child: video(controller))),
                ),
              ),
            ),
          ),
          const Text('Tab bar'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await enterFullScreen(tester);

    expect(
      tester.getRect(find.byType(VideoPlayerPicture).last),
      const Rect.fromLTWH(0, 0, 800, 600),
    );
  });

  testWidgets('a controller swapped in closes it when it is disposed of', (
    tester,
  ) async {
    await _pump(tester, video(_playing()));
    final next = readyVideo();
    await _pump(tester, video(next));
    await tester.pumpAndSettle();
    await enterFullScreen(tester);

    next.dispose();
    await tester.pumpAndSettle();

    expect(exitButton, findsNothing);
  });

  testWidgets('the app’s own words name the button, on the page and in full '
      'screen', (tester) async {
    await _pump(
      tester,
      StratumVideoPlayer(
        controller: _playing(),
        semanticLabel: 'Lesson 1',
        labels: const MediaPlayerLabels(
          fullScreen: 'Grow',
          exitFullScreen: 'Shrink',
        ),
      ),
    );

    await tester.tap(button('Grow'));
    await tester.pumpAndSettle();

    expect(button('Shrink'), findsOneWidget);
  });

  testWidgets('the button takes the player’s own foreground', (tester) async {
    const own = Color(0xFF00FF00);
    await _pump(
      tester,
      video(
        _playing(),
        customStyle: const StratumVideoPlayerCustomStyle(foreground: own),
      ),
    );
    Color? colorOf(IconData icon) =>
        tester.widget<Icon>(find.byIcon(icon).last).color;
    expect(colorOf(PhosphorIconsRegular.cornersOut), own);

    await enterFullScreen(tester);

    expect(colorOf(PhosphorIconsRegular.cornersIn), own);
  });

  testWidgets('the button reads the dark theme, as the other buttons do', (
    tester,
  ) async {
    await _pump(tester, video(_playing()));
    Color? colorOf(IconData icon) =>
        tester.widget<Icon>(find.byIcon(icon).last).color;

    expect(
      colorOf(PhosphorIconsRegular.cornersOut),
      colorOf(PhosphorIconsFill.gear),
    );
  });

  testWidgets('screen reader: full screen reads as a page of its own', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, video(_playing()));
    await enterFullScreen(tester);

    SemanticsNode? node = tester.getSemantics(
      find.bySemanticsLabel('Exit full screen'),
    );
    while (node != null && !node.flagsCollection.scopesRoute) {
      node = node.parent;
    }

    // The root's own page is not an ancestor of the route's nodes.
    expect(node, isNotNull);
    semantics.dispose();
  });

  testWidgets(
    'keyboard and focus: from the volume button, Escape takes the slider, '
    'then the name, then full screen',
    (tester) async {
      await _pump(tester, video(_playing()));
      await enterFullScreen(tester);
      await _tabTo(tester, button('Mute'));
      await tester.pumpAndSettle();
      expect(find.byType(MediaVolumeSlider), findsOneWidget);

      await _press(tester, LogicalKeyboardKey.escape);
      expect(find.byType(MediaVolumeSlider), findsNothing);
      expect(exitButton, findsOneWidget);
      await _press(tester, LogicalKeyboardKey.escape);
      expect(exitButton, findsOneWidget);
      await _press(tester, LogicalKeyboardKey.escape);

      expect(exitButton, findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.macOS),
  );

  testWidgets('a failure in full screen keeps a way out', (tester) async {
    final controller = _playing();
    await _pump(tester, video(controller));
    await enterFullScreen(tester);

    controller.value = controller.value.copyWith(
      phase: MediaPlaybackPhase.failed,
      failure: const MediaPlaybackFailure(canRetry: true),
      isPlaying: false,
    );
    await tester.pumpAndSettle();
    await tester.tap(exitButton);
    await tester.pumpAndSettle();

    expect(exitButton, findsNothing);
    expect(enterButton, findsNothing);
  });

  testWidgets(
    'screen reader: a failure in full screen is announced once',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final controller = _playing();
      await _pump(tester, video(controller));
      await enterFullScreen(tester);
      tester.takeAnnouncements();

      controller.value = controller.value.copyWith(
        phase: MediaPlaybackPhase.failed,
        failure: const MediaPlaybackFailure(canRetry: true),
        isPlaying: false,
      );
      await tester.pumpAndSettle();

      expect(tester.takeAnnouncements(), hasLength(1));
      semantics.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets(
    'screen reader: on Android a failure in full screen is one live region, '
    'and entering tells nothing again',
    (tester) async {
      // At once, so a live region of the first frame would be heard.
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final semantics = tester.ensureSemantics();
      // Part way, so the bar is there through the load.
      final controller = readyVideo(position: const Duration(seconds: 1));
      controller.value = controller.value.copyWith(
        phase: MediaPlaybackPhase.loading,
      );
      await _pump(tester, video(controller));
      final live = find.semantics.byFlag(SemanticsFlag.isLiveRegion);
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(enterButton);
      await tester.pump();
      expect(live, findsNothing);
      await tester.pump(const Duration(seconds: 1));
      controller.value = controller.value.copyWith(
        phase: MediaPlaybackPhase.failed,
        failure: const MediaPlaybackFailure(canRetry: true),
      );
      await tester.pump();

      expect(live, findsOne);
      semantics.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'screen reader: on Android a failure from before full screen is there to '
    'read, and no live region',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final controller = readyVideo(position: const Duration(seconds: 1));
      controller.value = controller.value.copyWith(
        phase: MediaPlaybackPhase.failed,
        failure: const MediaPlaybackFailure(canRetry: true),
      );
      await _pump(tester, video(controller));
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
      await tester.pumpAndSettle();

      expect(exitButton, findsOneWidget);
      expect(find.semantics.byLabel('Video unavailable'), findsOne);
      expect(find.semantics.byFlag(SemanticsFlag.isLiveRegion), findsNothing);
      semantics.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets('a held F opens full screen once', (tester) async {
    await _pump(tester, video(_playing()));
    await _tabTo(tester, button('Pause'));

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyF);
    await tester.pumpAndSettle();
    await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyF);
    await tester.pumpAndSettle();
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyF);
    await tester.pumpAndSettle();

    expect(exitButton, findsOneWidget);
  });
}
