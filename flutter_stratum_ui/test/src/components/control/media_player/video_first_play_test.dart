import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_play_badge.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_player_controls.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/media_playback/fake_playback_controller.dart';
import 'media_player_host.dart';
import 'video_full_screen_host.dart';
import 'video_player_host.dart';

/// A clip that is ready and that nobody has played.
FakeVideoPlaybackController _fresh() => idleVideo()
  ..value = const MediaPlaybackValue(
    phase: MediaPlaybackPhase.ready,
    duration: Duration(seconds: 100),
  );

Widget _player(
  FakeVideoPlaybackController controller, {
  StratumVideoPlayerStyle style = StratumVideoPlayerStyle.faded,
  bool reducesMotion = false,
  double width = 480,
  WidgetSize size = WidgetSize.large,
  bool disabled = false,
}) => playerHost(
  Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: reducesMotion),
      child: video(
        controller,
        style: style,
        size: size,
        disabled: disabled,
        captionTracks: const [englishTrack],
      ),
    ),
  ),
  width: width,
);

final Finder _bar = find.byType(VideoPlayerControls);

/// Whether the badge draws its play glyph or spinner.
bool _showsBadge(WidgetTester tester) => find
    .descendant(of: find.byType(VideoPlayBadge), matching: find.byType(Center))
    .evaluate()
    .isNotEmpty;

AnimatedOpacity _fade(WidgetTester tester) => tester.widget<AnimatedOpacity>(
  find.ancestor(of: _bar, matching: find.byType(AnimatedOpacity)).first,
);

double _painted(WidgetTester tester) => tester
    .widget<FadeTransition>(
      find.ancestor(of: _bar, matching: find.byType(FadeTransition)).first,
    )
    .opacity
    .value;

/// The play button of the bar holds the focus.
bool _barPlayHasFocus() {
  final node = FocusManager.instance.primaryFocus;
  return node?.debugLabel == 'MediaPlayFocus' &&
      node!.context!.findAncestorWidgetOfExactType<VideoPlayerControls>() !=
          null;
}

/// Lets the clip of [controller] move past its start, and settles.
Future<void> _move(
  WidgetTester tester,
  FakeVideoPlaybackController controller,
) async {
  controller.reportPosition(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

/// Plays [controller] until its clip moves.
Future<void> _play(
  WidgetTester tester,
  FakeVideoPlaybackController controller,
) async {
  await controller.play();
  await _move(tester, controller);
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

Future<void> _wait(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 3));
  await tester.pumpAndSettle();
}

void main() {
  setUp(FocusVisibility.resetForTesting);

  for (final style in [
    StratumVideoPlayerStyle.faded,
    StratumVideoPlayerStyle.float,
  ]) {
    group('$style', () {
      testWidgets('before the first play: the badge and no bar', (
        tester,
      ) async {
        final controller = _fresh();
        await tester.pumpWidget(_player(controller, style: style));
        await _wait(tester);

        expect(_bar, findsNothing);
        expect(_showsBadge(tester), isTrue);
        expect(find.byIcon(PhosphorIconsFill.play), findsOneWidget);
      });

      testWidgets('the first load after the press: the spinner in the badge, '
          'no bar, then the bar with playback', (tester) async {
        final gate = Completer<void>();
        final controller = idleVideo()..loadGate = gate;
        await tester.pumpWidget(_player(controller, style: style));

        await tester.tap(find.byType(VideoPlayBadge));
        await tester.pump();
        await tester.pump(const Duration(seconds: 4));
        expect(_bar, findsNothing);
        expect(_showsBadge(tester), isTrue);
        expect(find.byIcon(PhosphorIconsFill.play), findsNothing);
        expect(find.byIcon(PhosphorIconsFill.pause), findsNothing);

        gate.complete();
        // Playing, still at its start: the spinner stays, and no bar yet.
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(_bar, findsNothing);
        expect(_showsBadge(tester), isTrue);
        expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);

        await _move(tester, controller);
        expect(_bar, findsOneWidget);
        expect(_fade(tester).opacity, 1);
        expect(find.byType(VideoPlayBadge), findsNothing);
        await _wait(tester);
        expect(_fade(tester).opacity, 0);
      });

      testWidgets('paused part way and ended: the bar stays with no badge', (
        tester,
      ) async {
        final controller = _fresh();
        await tester.pumpWidget(_player(controller, style: style));
        await _play(tester, controller);

        await controller.pause();
        await _wait(tester);
        expect(_fade(tester).opacity, 1);
        expect(find.byType(VideoPlayBadge), findsNothing);

        controller.value = controller.value.copyWith(isEnded: true);
        await _wait(tester);
        expect(_fade(tester).opacity, 1);
        expect(find.byType(VideoPlayBadge), findsNothing);
      });

      testWidgets('a stall part way keeps the bar and no badge', (
        tester,
      ) async {
        final controller = _fresh();
        await tester.pumpWidget(_player(controller, style: style));
        await _play(tester, controller);

        controller.value = controller.value.copyWith(
          phase: MediaPlaybackPhase.loading,
        );
        await tester.pump();

        expect(_bar, findsOneWidget);
        expect(find.byType(VideoPlayBadge), findsNothing);
      });

      testWidgets('a failed first load shows the failure in the bar, and its '
          'Retry goes back to the spinner in the badge', (tester) async {
        final controller = idleVideo()
          ..nextLoadFailure = const MediaPlaybackFailure(canRetry: true);
        await tester.pumpWidget(_player(controller, style: style));
        await tester.tap(find.byType(VideoPlayBadge));
        await tester.pumpAndSettle();
        expect(_bar, findsOneWidget);
        expect(find.text('Video unavailable'), findsOneWidget);
        expect(find.byType(VideoPlayBadge), findsNothing);

        controller.loadGate = Completer<void>();
        await tester.tap(find.text('Retry'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        expect(_bar, findsNothing);
        expect(_showsBadge(tester), isTrue);
        controller.loadGate!.complete();
      });

      testWidgets('a Retry after a failure part way keeps the bar', (
        tester,
      ) async {
        final controller = _fresh();
        await tester.pumpWidget(_player(controller, style: style));
        await _play(tester, controller);
        controller.value = controller.value.copyWith(
          phase: MediaPlaybackPhase.failed,
          isPlaying: false,
          failure: const MediaPlaybackFailure(canRetry: true),
        );
        await tester.pumpAndSettle();

        controller.loadGate = Completer<void>();
        await tester.tap(find.text('Retry'));
        await tester.pump();

        expect(_bar, findsOneWidget);
        expect(find.byType(VideoPlayBadge), findsNothing);
        controller.loadGate!.complete();
      });

      for (final key in [LogicalKeyboardKey.space, LogicalKeyboardKey.enter]) {
        testWidgets('${key.debugName} on the badge plays once, and the focus '
            'goes to the play button of the bar', (tester) async {
          final controller = _fresh();
          await tester.pumpWidget(_player(controller, style: style));
          await _key(tester, LogicalKeyboardKey.tab);
          expect(
            FocusManager.instance.primaryFocus?.debugLabel,
            'MediaPlayFocus',
          );

          await tester.sendKeyEvent(key);
          await tester.pump();
          await _move(tester, controller);

          expect(controller.commands, ['play']);
          expect(_bar, findsOneWidget);
          expect(_barPlayHasFocus(), isTrue);
          // The keyboard's focus keeps the bar.
          await _wait(tester);
          expect(_fade(tester).opacity, 1);
        });
      }

      for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
        testWidgets('a ${kind.name} press anywhere on the picture plays', (
          tester,
        ) async {
          final controller = _fresh();
          await tester.pumpWidget(_player(controller, style: style));

          await tester.tapAt(
            tester.getTopLeft(find.byType(VideoPlayBadge)) +
                const Offset(20, 20),
            kind: kind,
          );
          await tester.pump();

          expect(controller.commands, ['play']);
        });
      }

      testWidgets('a screen reader meets one play button, and the settings, '
          'volume, and full screen once it plays', (tester) async {
        final semantics = tester.ensureSemantics();
        final controller = _fresh();
        await tester.pumpWidget(_player(controller, style: style));
        await tester.pumpAndSettle();

        expect(find.bySemanticsLabel(RegExp('^Play')), findsOneWidget);
        expect(
          tester.getSemantics(find.bySemanticsLabel('Play, Lesson 1')),
          isSemantics(isButton: true, hasTapAction: true),
        );
        for (final name in ['Settings', 'Mute', 'Full screen']) {
          expect(find.bySemanticsLabel(name), findsNothing, reason: name);
        }

        await _play(tester, controller);

        for (final name in ['Settings', 'Mute', 'Full screen', 'Pause']) {
          expect(find.bySemanticsLabel(name), findsOneWidget, reason: name);
        }
        expect(find.bySemanticsLabel('Pause, Lesson 1'), findsNothing);
        semantics.dispose();
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

      testWidgets('the narrowest player still shows the badge', (tester) async {
        await tester.pumpWidget(
          _player(_fresh(), style: style, width: 60, size: WidgetSize.small),
        );
        await tester.pumpAndSettle();

        expect(_showsBadge(tester), isTrue);
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('the bar fades in as playback starts', (tester) async {
    final controller = _fresh();
    await tester.pumpWidget(_player(controller));
    await controller.play();
    controller.reportPosition(const Duration(seconds: 1));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));

    expect(_painted(tester), inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(_painted(tester), 1);
  });

  testWidgets('a failure before the first play brings its bar with the same '
      'fade', (tester) async {
    final controller = _fresh();
    await tester.pumpWidget(_player(controller));
    controller.value = controller.value.copyWith(
      phase: MediaPlaybackPhase.failed,
      failure: const MediaPlaybackFailure(canRetry: true),
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));

    expect(_painted(tester), inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(_painted(tester), 1);
  });

  testWidgets('reduced motion: the bar is there at once', (tester) async {
    final controller = _fresh();
    await tester.pumpWidget(_player(controller, reducesMotion: true));
    await controller.play();
    controller.reportPosition(const Duration(seconds: 1));
    await tester.pump();

    expect(_painted(tester), 1);
  });

  testWidgets('a bar that comes after a long wait starts shown, with a whole '
      'rest', (tester) async {
    final controller = _fresh();
    await tester.pumpWidget(_player(controller));
    await tester.pump(const Duration(seconds: 10));

    await _play(tester, controller);
    await tester.pump(const Duration(seconds: 2));
    expect(_fade(tester).opacity, 1);
    await _wait(tester);
    expect(_fade(tester).opacity, 0);
  });

  testWidgets('a clip that a controller already played mounts with its bar, '
      'at once', (tester) async {
    final controller = _fresh();
    await controller.play();
    controller.reportPosition(const Duration(seconds: 1));
    await controller.pause();

    await tester.pumpWidget(_player(controller));

    expect(_bar, findsOneWidget);
    expect(_painted(tester), 1);
    expect(find.byType(VideoPlayBadge), findsNothing);
  });

  testWidgets('a clip that stands past zero mounts with its bar', (
    tester,
  ) async {
    final controller = idleVideo()
      ..value = const MediaPlaybackValue(position: Duration(seconds: 5));

    await tester.pumpWidget(_player(controller));

    expect(_bar, findsOneWidget);
  });

  testWidgets('a clip that only loaded has no bar', (tester) async {
    final controller = idleVideo();
    await controller.load();

    await tester.pumpWidget(_player(controller));

    expect(_bar, findsNothing);
  });

  testWidgets('a new clip in the same player starts over', (tester) async {
    final first = _fresh();
    await tester.pumpWidget(_player(first));
    await _play(tester, first);

    final next = _fresh();
    await tester.pumpWidget(_player(next));
    await tester.pumpAndSettle();

    expect(_bar, findsNothing);
    expect(_showsBadge(tester), isTrue);
    await _play(tester, next);
    expect(_bar, findsOneWidget);
  });

  testWidgets('a new clip takes the focus back to the badge', (tester) async {
    final first = _fresh();
    await tester.pumpWidget(_player(first));
    await _key(tester, LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await _move(tester, first);

    await tester.pumpWidget(_player(_fresh()));
    await tester.pumpAndSettle();

    expect(_bar, findsNothing);
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'MediaPlayFocus');
  });

  testWidgets("a failed first load and its Retry keep the focus in play's "
      'place', (tester) async {
    final controller = idleVideo()
      ..nextLoadFailure = const MediaPlaybackFailure(canRetry: true);
    await tester.pumpWidget(_player(controller));
    await _key(tester, LogicalKeyboardKey.tab);
    await _key(tester, LogicalKeyboardKey.enter);
    expect(_barPlayHasFocus(), isTrue);

    controller.loadGate = Completer<void>();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.pump();

    expect(_bar, findsNothing);
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'MediaPlayFocus');
    controller.loadGate!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('a start that finds the focus elsewhere leaves it there', (
    tester,
  ) async {
    final other = FocusNode();
    addTearDown(other.dispose);
    final controller = _fresh();
    await tester.pumpWidget(
      playerHost(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            video(controller),
            TextButton(
              focusNode: other,
              onPressed: () {},
              child: const Text('Next'),
            ),
          ],
        ),
      ),
    );
    other.requestFocus();
    await tester.pump();

    await _play(tester, controller);

    expect(other.hasPrimaryFocus, isTrue);
  });

  testWidgets('a disabled player shows the badge and takes no press', (
    tester,
  ) async {
    final controller = _fresh();
    await tester.pumpWidget(_player(controller, disabled: true));

    await tester.tap(find.byType(VideoPlayBadge), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(controller.commands, isEmpty);
    expect(_bar, findsNothing);
  });

  testWidgets('a refused first play leaves the badge, also in a player built '
      'again', (tester) async {
    final controller = _fresh()..refusesPlay = true;
    await tester.pumpWidget(_player(controller));

    await tester.tap(find.byType(VideoPlayBadge));
    await tester.pumpAndSettle();
    expect(_bar, findsNothing);
    expect(find.byIcon(PhosphorIconsFill.play), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_player(controller));
    expect(_bar, findsNothing);
  });

  testWidgets('a browser that reloads a clip to refuse an autoplay leaves the '
      'badge', (tester) async {
    final controller = idleVideo();
    await tester.pumpWidget(_player(controller));
    const loading = MediaPlaybackValue(
      phase: MediaPlaybackPhase.loading,
      isPlaying: true,
    );
    controller.value = loading;
    await tester.pump();
    controller.value = loading.copyWith(phase: MediaPlaybackPhase.ready);
    await tester.pump(const Duration(milliseconds: 50));
    expect(_bar, findsNothing);
    expect(_showsBadge(tester), isTrue);

    controller.value = loading.copyWith(isPlaying: false);
    await tester.pump(const Duration(milliseconds: 50));
    controller.value = const MediaPlaybackValue(
      phase: MediaPlaybackPhase.ready,
    );
    await tester.pumpAndSettle();

    expect(_bar, findsNothing);
    expect(find.byIcon(PhosphorIconsFill.play), findsOneWidget);
  });

  testWidgets('a cancelled first load leaves the badge, also in a player built '
      'again', (tester) async {
    final controller = idleVideo()..loadGate = Completer<void>();
    await tester.pumpWidget(_player(controller));
    unawaited(controller.play());
    await tester.pump();
    await controller.pause();
    controller.loadGate!.complete();
    await tester.pumpAndSettle();
    expect(_bar, findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_player(controller));

    expect(_bar, findsNothing);
    expect(_showsBadge(tester), isTrue);
  });

  testWidgets('a clip that ended at its start has its bar', (tester) async {
    final controller = idleVideo()
      ..value = const MediaPlaybackValue(
        phase: MediaPlaybackPhase.ready,
        isEnded: true,
      );

    await tester.pumpWidget(_player(controller));

    expect(_bar, findsOneWidget);
  });

  testWidgets('a seek before the first play brings the bar', (tester) async {
    final controller = _fresh();
    await tester.pumpWidget(_player(controller));

    await controller.seek(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    expect(_bar, findsOneWidget);
  });

  testWidgets('a clip that starts after its player left says nothing to it', (
    tester,
  ) async {
    final controller = _fresh();
    await tester.pumpWidget(_player(controller));
    await tester.pumpWidget(const SizedBox());

    await controller.play();
    controller.reportPosition(const Duration(seconds: 1));
    await tester.pump();

    expect(tester.takeException(), isNull);
  });

  for (final style in [
    StratumVideoPlayerStyle.faded,
    StratumVideoPlayerStyle.float,
  ]) {
    testWidgets("$style: the badge before the first play keeps the player's "
        'size and color, with the caption under it', (tester) async {
      const red = Color(0xFFFF0000);
      final controller = _fresh()..setCaption(englishTrack);
      await tester.pumpWidget(
        playerHost(
          video(
            controller,
            style: style,
            size: WidgetSize.small,
            captionTracks: const [englishTrack],
            customStyle: const StratumVideoPlayerCustomStyle(foreground: red),
          ),
          width: 480,
        ),
      );
      final badge = find.byType(VideoPlayBadge);

      expect(
        tester.getSize(
          find.descendant(of: badge, matching: find.byType(ContainerLayout)),
        ),
        const Size(24, 24),
      );
      expect(
        tester.widget<Icon>(find.byIcon(PhosphorIconsFill.play)).color,
        red,
      );

      await tester.tap(badge);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(_bar, findsNothing);
      expect(find.text('Hello'), findsOneWidget);
    });
  }

  group('full screen', () {
    final ios = TargetPlatformVariant.only(TargetPlatform.iOS);

    /// A player on a page, opened full screen by the F key.
    Future<void> open(
      WidgetTester tester,
      FakeVideoPlaybackController controller,
    ) async {
      await tester.pumpWidget(fullScreenApp(video(controller)));
      await _key(tester, LogicalKeyboardKey.tab);
      await _key(tester, LogicalKeyboardKey.keyF);
    }

    /// The bar stands with no badge, and a finger leaves by its button.
    Future<void> leaveByFinger(WidgetTester tester) async {
      expect(exitButton, findsOneWidget);
      expect(find.byType(VideoPlayBadge), findsNothing);
      await tester.tap(exitButton);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(exitButton, findsNothing);
    }

    testWidgets('before the first play: the bar, one play button, and the '
        'way out', (tester) async {
      await open(tester, _fresh());

      expect(button('Play'), findsOneWidget);
      await leaveByFinger(tester);
    }, variant: ios);

    testWidgets("during the first load: the spinner in the bar's play button, "
        'and the way out', (tester) async {
      final controller = idleVideo()..loadGate = Completer<void>();
      await open(tester, controller);
      await tester.tap(button('Play'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      expect(
        find.descendant(
          of: _bar.last,
          matching: find.byType(StratumSpinnerIndeterminate),
        ),
        findsOneWidget,
      );
      await leaveByFinger(tester);
      controller.loadGate!.complete();
    }, variant: ios);

    testWidgets('a failed first load, its Retry, and that Retry loaded and '
        'not playing keep the way out', (tester) async {
      final controller = idleVideo()
        ..nextLoadFailure = const MediaPlaybackFailure(canRetry: true);
      await open(tester, controller);
      await tester.tap(button('Play'));
      await tester.pumpAndSettle();
      expect(find.text('Video unavailable'), findsWidgets);
      expect(exitButton, findsOneWidget);

      controller.loadGate = Completer<void>();
      await tester.tap(find.text('Retry').last);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(exitButton, findsOneWidget);
      expect(find.byType(VideoPlayBadge), findsNothing);

      controller.loadGate!.complete();
      await tester.pumpAndSettle();
      expect(controller.value.isPlaying, isFalse);
      await leaveByFinger(tester);
    }, variant: ios);

    testWidgets('a failure at the start keeps the way out', (tester) async {
      final controller = _fresh();
      await open(tester, controller);

      controller.value = controller.value.copyWith(
        phase: MediaPlaybackPhase.failed,
        failure: const MediaPlaybackFailure(canRetry: false),
      );
      await tester.pumpAndSettle();

      await leaveByFinger(tester);
    }, variant: ios);

    testWidgets('a finger alone: a live clip that ended, replayed, then '
        'opened', (tester) async {
      final controller = _fresh();
      await tester.pumpWidget(fullScreenApp(video(controller)));
      await tester.tap(find.byType(VideoPlayBadge));
      await _move(tester, controller);
      // What a controller sets as a live clip replays after its end.
      controller.value = const MediaPlaybackValue(
        phase: MediaPlaybackPhase.loading,
        isPlaying: true,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(_bar, findsOneWidget);

      await tester.tap(enterButton);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      await leaveByFinger(tester);
    }, variant: ios);

    testWidgets('the bar hides while the clip plays', (tester) async {
      final controller = _fresh();
      await open(tester, controller);
      await tester.tap(button('Play'));
      await tester.pumpAndSettle();
      await _wait(tester);

      expect(_fade(tester).opacity, 0);
    }, variant: ios);

    testWidgets('a mouse that leaves it hides the bar of a playing clip', (
      tester,
    ) async {
      final controller = _fresh();
      await open(tester, controller);
      await _play(tester, controller);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(400, 300));
      addTearDown(mouse.removePointer);
      await mouse.moveTo(const Offset(400, 200));
      await tester.pumpAndSettle();

      await mouse.moveTo(const Offset(-10, -10));
      await tester.pumpAndSettle();

      expect(_fade(tester).opacity, 0);
    }, variant: ios);
  });
}
