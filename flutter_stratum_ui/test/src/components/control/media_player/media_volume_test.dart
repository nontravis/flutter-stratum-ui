import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/anchored_overlay.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_registry.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_volume_slider.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_parts.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_vertical.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/explore_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/media_playback/fake_playback_controller.dart';
import 'floated_audio_player_host.dart';
import 'media_player_host.dart';
import 'video_player_host.dart';

final Finder _slider = find.byType(StratumTrackVertical);

final Finder _handle = find.descendant(
  of: find.byType(MediaVolumeSlider),
  matching: find.byKey(handleKey),
);

final Finder _name = find.byType(StratumSimpleTooltip);

const TargetPlatform _desktop = TargetPlatform.macOS;

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

/// Moves the focus to the volume button: play, the track, the volume.
Future<void> _tabToVolume(WidgetTester tester) async {
  for (var stop = 0; stop < 3; stop++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
  }
}

Future<void> _press(WidgetTester tester, String label) async {
  await tester.tap(button(label));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a press mutes, and the next brings the last volume back', (
    tester,
  ) async {
    final controller = readyController();
    await controller.setVolume(0.6);
    await tester.pumpWidget(playerHost(player(controller)));

    await _press(tester, 'Mute');
    expect(controller.value.isMuted, isTrue);
    await _press(tester, 'Unmute');
    expect(controller.value.isMuted, isFalse);
    expect(controller.value.volume, 0.6);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await _press(tester, 'Mute');
    await _press(tester, 'Unmute');
    expect(controller.value.volume, 0.55);

    await controller.setVolume(0);
    await tester.pumpAndSettle();
    await _press(tester, 'Unmute');
    expect(controller.value.isMuted, isFalse);
    expect(controller.value.volume, 0.55);
  });

  testWidgets(
    "hover and the keyboard's focus each open the slider above the button",
    (tester) async {
      final controller = readyController();
      await tester.pumpWidget(playerHost(player(controller)));
      final mouse = await _mouse(tester);

      await mouse.moveTo(tester.getCenter(button('Mute')));
      await tester.pumpAndSettle();
      expect(
        tester.getRect(_slider).bottom,
        lessThanOrEqualTo(tester.getRect(button('Mute')).top),
      );
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(_slider, findsNothing);

      await _tabToVolume(tester);
      expect(
        tester.getRect(_slider).bottom,
        lessThanOrEqualTo(tester.getRect(button('Mute')).top),
      );
    },
    variant: TargetPlatformVariant.only(_desktop),
  );

  testWidgets('the mouse can cross to the slider without closing it', (
    tester,
  ) async {
    final controller = readyController();
    await tester.pumpWidget(playerHost(player(controller)));
    final mouse = await _mouse(tester);
    final from = tester.getCenter(button('Mute'));
    await mouse.moveTo(from);
    await tester.pumpAndSettle();
    final to = tester.getCenter(_slider);

    for (var step = 1; step <= 20; step++) {
      await mouse.moveTo(Offset.lerp(from, to, step / 20)!);
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(_slider, findsOneWidget);

    await mouse.down(to);
    await mouse.moveTo(Offset(to.dx + 200, to.dy + 30));
    await tester.pump(const Duration(seconds: 1));
    expect(_slider, findsOneWidget, reason: 'a drag holds it open');
    await mouse.up();
    await tester.pumpAndSettle();
    expect(_slider, findsNothing);
    expect(controller.value.volume, lessThan(1));
  }, variant: TargetPlatformVariant.only(_desktop));

  testWidgets(
    'the slider closes after the mouse leaves while the clip plays on',
    (tester) async {
      final controller = readyController();
      await controller.play();
      await tester.pumpWidget(playerHost(player(controller)));
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(button('Mute')));
      await tester.pumpAndSettle();
      await mouse.moveTo(Offset.zero);

      for (var tick = 1; tick <= 20; tick++) {
        controller.value = controller.value.copyWith(
          position: Duration(milliseconds: 50 * tick),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }

      expect(_slider, findsNothing);
    },
    variant: TargetPlatformVariant.only(_desktop),
  );

  testWidgets(
    'Escape with the mouse on the slider lets a later hover open it again',
    (tester) async {
      final controller = readyController();
      await tester.pumpWidget(playerHost(player(controller)));
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(button('Mute')));
      await tester.pumpAndSettle();
      await mouse.moveTo(tester.getCenter(_slider));
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_slider, findsNothing);

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      await mouse.moveTo(tester.getCenter(button('Mute')));
      await tester.pumpAndSettle();
      expect(_slider, findsOneWidget);
      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      expect(_slider, findsNothing);
    },
    variant: TargetPlatformVariant.only(_desktop),
  );

  testWidgets(
    'pointer and drag: a tap on the volume track sets the volume with no drag',
    (tester) async {
      final controller = readyController();
      await tester.pumpWidget(playerHost(player(controller)));
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(button('Mute')));
      await tester.pumpAndSettle();

      await tester.tapAt(tester.getCenter(_slider));
      await tester.pumpAndSettle();

      expect(controller.value.volume, closeTo(0.5, 0.05));
    },
    variant: TargetPlatformVariant.only(_desktop),
  );

  group('pointer and drag: on the open volume panel', () {
    /// Opens the panel of a video player at a volume of a half.
    Future<(FakeVideoPlaybackController, TestGesture)> open(
      WidgetTester tester, {
      StratumVideoPlayerStyle style = StratumVideoPlayerStyle.faded,
    }) async {
      final controller = readyVideo();
      await controller.setVolume(0.5);
      await tester.pumpWidget(
        playerHost(video(controller, style: style), width: 480),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(button('Mute')));
      await tester.pumpAndSettle();
      return (controller, mouse);
    }

    for (final style in [
      StratumVideoPlayerStyle.faded,
      StratumVideoPlayerStyle.float,
    ]) {
      testWidgets('a mouse sets the level on the whole drawn panel, and a '
          'finger from 22 px beside the track: ${style.name}', (tester) async {
        final (controller, _) = await open(tester, style: style);
        final track = tester.getRect(_slider);
        final handle = tester.getSize(_handle).height;
        final travel = track.height - handle;

        for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
          for (final across in [
            for (final side in [
              0.0,
              4.0,
              11.5,
              if (kind == PointerDeviceKind.touch) 21.5,
            ]) ...[-side, side],
          ]) {
            for (final (along, level) in [
              (track.top - 6, 1.0),
              (track.top + handle / 2 + travel * 0.25, 0.75),
              // The time track of the faded style lies beside the panel's foot.
              if (across.abs() < 12) (track.bottom + 6, 0.0),
            ]) {
              final from = Offset(track.center.dx + across, along);
              await controller.setVolume(0.5);
              await tester.pumpAndSettle();

              await tester.tapAt(from, kind: kind);
              await tester.pumpAndSettle();
              expect(
                controller.value.volume,
                closeTo(level, 0.01),
                reason: 'a tap at $across, $level by $kind',
              );

              await controller.setVolume(0.5);
              await tester.pumpAndSettle();
              final drag = await tester.startGesture(from, kind: kind);
              final inward = level < 0.5 ? -1.0 : 1.0;
              await drag.moveBy(Offset(0, 25 * inward));
              await drag.moveBy(Offset(0, 5 * inward));
              await tester.pumpAndSettle();
              expect(
                controller.value.volume,
                isNot(closeTo(0.5, 0.001)),
                reason: 'a drag from $across, $level by $kind',
              );
              await drag.up();
              await tester.pumpAndSettle();
            }
          }
        }
        expect(_slider, findsOneWidget);
      }, variant: TargetPlatformVariant.only(_desktop));

      testWidgets('a mouse press beside the drawn panel leaves the level: '
          '${style.name}', (tester) async {
        final (controller, _) = await open(tester, style: style);
        final track = tester.getRect(_slider);
        controller.commands.clear();

        for (final across in [-21.5, -12.5, 12.5, 21.5]) {
          for (final along in [track.top, track.center.dy, track.bottom + 6]) {
            await tester.tapAt(
              Offset(track.center.dx + across, along),
              kind: PointerDeviceKind.mouse,
            );
            await tester.pump();
          }
        }

        expect(
          controller.commands.where((it) => it.startsWith('setVolume')),
          isEmpty,
        );
      }, variant: TargetPlatformVariant.only(_desktop));
    }

    testWidgets('beside the drawn panel a mouse click leaves the picture '
        'alone, and a pen sets the level', (tester) async {
      final (controller, mouse) = await open(tester);
      final track = tester.getRect(_slider);

      for (final across in [-21.5, -12.5, 12.5, 21.5]) {
        await mouse.moveTo(tester.getCenter(button('Mute')));
        await tester.pumpAndSettle();
        final at = Offset(track.center.dx + across, track.center.dy);
        controller.commands.clear();

        await mouse.moveTo(at);
        await mouse.down(at);
        await mouse.up();
        await tester.pump();

        expect(controller.commands, isEmpty, reason: '$across');
      }

      for (final across in [-21.5, 21.5]) {
        await mouse.moveTo(tester.getCenter(button('Mute')));
        await controller.setVolume(0.5);
        await tester.pumpAndSettle();
        await tester.tapAt(
          Offset(track.center.dx + across, track.top - 6),
          kind: PointerDeviceKind.stylus,
        );
        await tester.pumpAndSettle();
        expect(controller.value.volume, 1, reason: 'a pen at $across');
      }
    }, variant: TargetPlatformVariant.only(_desktop));

    testWidgets('a press on the time track beside the panel seeks', (
      tester,
    ) async {
      final (controller, mouse) = await open(tester);
      final volume = tester.getCenter(button('Mute'));
      final panel = tester.getCenter(_slider).dx;
      final rail = tester.getRect(find.byType(MediaScrubber)).center.dy;

      for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.touch]) {
        for (final across in [-21.0, -13.0, 13.0, 21.0]) {
          await mouse.moveTo(volume);
          await tester.pumpAndSettle();
          expect(_slider, findsOneWidget);
          controller.commands.clear();

          await tester.tapAt(Offset(panel + across, rail), kind: kind);
          await tester.pumpAndSettle();

          expect(controller.commands, [
            startsWith('seek'),
          ], reason: '${kind.name} at $across');
        }
      }
    }, variant: TargetPlatformVariant.only(_desktop));

    testWidgets('a press on the knob off its middle does not move it, and a '
        'drag from there moves it by as much as the pointer', (tester) async {
      final (controller, _) = await open(tester);
      final knob = tester.getRect(_handle);
      final travel = tester.getSize(_slider).height - knob.height;

      for (final off in [-7.0, 7.0]) {
        final from = knob.center + Offset(0, off);
        await tester.tapAt(from, kind: PointerDeviceKind.mouse);
        await tester.pumpAndSettle();
        expect(controller.value.volume, 0.5, reason: '$off');

        final drag = await tester.startGesture(
          from,
          kind: PointerDeviceKind.mouse,
        );
        await drag.moveBy(const Offset(0, -10));
        await drag.moveBy(const Offset(0, -10));
        await tester.pumpAndSettle();
        expect(
          controller.value.volume,
          closeTo(0.5 + 20 / travel, 0.01),
          reason: '$off',
        );
        await drag.up();
        await controller.setVolume(0.5);
        await tester.pumpAndSettle();
      }
    }, variant: TargetPlatformVariant.only(_desktop));

    testWidgets('a second finger that lifts does not close it under the first '
        'one', (tester) async {
      final (_, mouse) = await open(tester);
      final track = tester.getCenter(_slider);
      final first = await tester.startGesture(track);
      final second = await tester.startGesture(track + const Offset(0, 20));
      await mouse.moveTo(Offset.zero);

      await second.up();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(_slider, findsOneWidget);

      await first.up();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(_slider, findsNothing);
    }, variant: TargetPlatformVariant.only(_desktop));
  });

  testWidgets('pointer and drag: on the floated player a press on the volume '
      'knob off its middle does not move it, and one 11 px beside the track '
      'sets the level', (tester) async {
    await wideScreen(tester);
    final controller = readyController();
    await controller.setVolume(0.5);
    await tester.pumpWidget(
      playerHost(floated(controller, platform: desktop), width: 1000),
    );
    await tester.pumpAndSettle();
    final volume = find.byType(MediaVolumeSlider);
    final track = tester.getRect(
      find.descendant(of: volume, matching: find.byKey(railKey)),
    );

    await tester.tapAt(
      tester.getCenter(_handle) + const Offset(5, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(controller.value.volume, 0.5);

    for (final across in [-11.0, 11.0]) {
      await controller.setVolume(0.5);
      await tester.pumpAndSettle();
      await tester.tapAt(
        track.centerRight + Offset(-20, across),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(controller.value.volume, greaterThan(0.6), reason: '$across');
    }
  }, variant: TargetPlatformVariant.only(_desktop));

  testWidgets('a slider that a click left the focus under closes once the '
      'mouse is gone, also after a key', (tester) async {
    final controller = readyController();
    await tester.pumpWidget(playerHost(player(controller)));
    final mouse = await _mouse(tester);
    await mouse.moveTo(tester.getCenter(button('Mute')));
    await tester.pumpAndSettle();
    await tester.tapAt(
      tester.getCenter(_slider),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(controller.value.volume, closeTo(0.55, 0.01));

    await mouse.moveTo(Offset.zero);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(_slider, findsNothing);
  }, variant: TargetPlatformVariant.only(_desktop));

  testWidgets(
    'after a drag down to 0, Unmute brings back the volume from before it',
    (tester) async {
      final controller = readyController();
      await controller.setVolume(0.8);
      await tester.pumpWidget(playerHost(player(controller)));
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(button('Mute')));
      await tester.pumpAndSettle();
      final track = tester.getRect(_slider);
      final from = Offset(track.center.dx, track.top + track.height * 0.2);

      await mouse.moveTo(from);
      await mouse.down(from);
      for (var step = 0; step < 100; step++) {
        await mouse.moveBy(const Offset(0, 1));
        await tester.pump(const Duration(milliseconds: 8));
      }
      await mouse.up();
      await tester.pumpAndSettle();
      expect(controller.value.volume, 0);
      await _press(tester, 'Unmute');

      expect(controller.value.volume, 0.8);
    },
    variant: TargetPlatformVariant.only(_desktop),
  );

  testWidgets(
    'after a held Down to 0, Unmute brings back the volume from before it',
    (tester) async {
      // In the player, and on the slider, which is the fourth stop.
      for (final stops in [1, 4]) {
        final controller = readyController();
        await controller.setVolume(0.8);
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(playerHost(player(controller)));
        for (var stop = 0; stop < stops; stop++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
        }

        await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
        for (var repeat = 0; repeat < 20; repeat++) {
          await tester.sendKeyRepeatEvent(LogicalKeyboardKey.arrowDown);
          await tester.pump();
        }
        await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(controller.value.volume, 0, reason: '$stops');
        await tester.sendKeyEvent(LogicalKeyboardKey.keyM);
        await tester.pumpAndSettle();

        expect(controller.value.volume, 0.8, reason: '$stops');
      }
    },
    variant: TargetPlatformVariant.only(_desktop),
  );

  testWidgets('a clip that never sounded louder than 0 unmutes at full', (
    tester,
  ) async {
    final controller = FakePlaybackController();
    addTearDown(controller.dispose);
    await controller.setVolume(0);
    await tester.pumpWidget(playerHost(player(controller)));

    await _press(tester, 'Unmute');

    expect(controller.value.volume, 1);
  });

  testWidgets(
    'a slider that an opening menu closed stays closed until the mouse comes '
    'again',
    (tester) async {
      final controller = readyController();
      await controller.play();
      final menu = StratumOverlayController();
      addTearDown(menu.dispose);
      await tester.pumpWidget(
        playerHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              player(controller),
              AnchoredOverlay(
                controller: menu,
                kind: OverlayKind.menu,
                side: StratumOverlaySide.bottom,
                overlayBuilder: (_, _, _) =>
                    const SizedBox.square(dimension: 50),
                child: const Text('trigger'),
              ),
            ],
          ),
        ),
      );
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(button('Mute')));
      await tester.pumpAndSettle();

      menu.open();
      await tester.pumpAndSettle();
      controller.value = controller.value.copyWith(
        position: const Duration(seconds: 3),
      );
      await tester.pumpAndSettle();
      expect(menu.isOpen, isTrue);
      expect(_slider, findsNothing);

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      await mouse.moveTo(tester.getCenter(button('Mute')));
      await tester.pumpAndSettle();
      expect(_slider, findsOneWidget);
    },
    variant: TargetPlatformVariant.only(_desktop),
  );

  testWidgets('the slider of a second player is the one open while both play', (
    tester,
  ) async {
    final first = FakePlaybackController(pausesOthers: false);
    final second = FakePlaybackController(pausesOthers: false);
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    await first.play();
    await second.play();
    await tester.pumpWidget(
      playerHost(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            player(first),
            const SizedBox(height: 150),
            player(second),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _tabToVolume(tester);
    final mouse = await _mouse(tester);
    await mouse.moveTo(tester.getCenter(button('Mute').last));
    await tester.pumpAndSettle();
    final open = tester.getCenter(_slider);

    for (var tick = 1; tick < 4; tick++) {
      for (final controller in [first, second]) {
        controller.value = controller.value.copyWith(
          position: Duration(seconds: tick),
        );
        await tester.pumpAndSettle();
        expect(tester.getCenter(_slider), open, reason: '$tick');
      }
    }
  }, variant: TargetPlatformVariant.only(_desktop));

  testWidgets(
    'one Escape closes the slider under a rested mouse and by keyboard focus',
    (tester) async {
      for (final byKey in [false, true]) {
        final controller = readyController();
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(playerHost(player(controller)));
        if (byKey) {
          await _tabToVolume(tester);
        } else {
          final mouse = await _mouse(tester);
          await mouse.moveTo(tester.getCenter(button('Mute')));
          await tester.pump(const Duration(seconds: 1));
          await tester.pumpAndSettle();
        }
        expect(_slider, findsOneWidget);
        expect(_name, findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();

        expect(_slider, findsNothing, reason: 'by key: $byKey');
      }
    },
    variant: TargetPlatformVariant.only(_desktop),
  );

  testWidgets(
    'near the top of the window the name of the button stays off the slider',
    (tester) async {
      for (final top in [10.0, 60.0]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          playerHost(
            SizedBox(
              height: 600 - 2 * top,
              child: Align(
                alignment: Alignment.topCenter,
                child: player(readyController()),
              ),
            ),
          ),
        );
        final mouse = await _mouse(tester);
        await mouse.moveTo(tester.getCenter(button('Mute')));
        await tester.pump(const Duration(seconds: 1));
        await tester.pumpAndSettle();

        expect(
          tester.getRect(_slider).top,
          greaterThan(tester.getRect(button('Mute')).bottom),
          reason: 'the slider flipped below at $top',
        );
        expect(
          tester.getRect(_name).overlaps(tester.getRect(_slider)),
          isFalse,
          reason: '$top',
        );
        await mouse.removePointer();
      }
    },
    variant: TargetPlatformVariant.only(_desktop),
  );

  testWidgets(
    'on a phone the button only mutes',
    (tester) async {
      final controller = readyController();
      await tester.pumpWidget(playerHost(player(controller)));
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(button('Mute')));
      await tester.pumpAndSettle();
      expect(_slider, findsNothing);
      await mouse.moveTo(Offset.zero);

      await _tabToVolume(tester);
      expect(_slider, findsNothing);
      await _press(tester, 'Mute');
      expect(controller.value.isMuted, isTrue);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('where the volume cannot be set, the button only mutes', (
    tester,
  ) async {
    final controller = FakePlaybackController(canSetVolume: false);
    addTearDown(controller.dispose);
    await tester.pumpWidget(playerHost(player(controller)));
    final mouse = await _mouse(tester);
    await mouse.moveTo(tester.getCenter(button('Mute')));
    await tester.pumpAndSettle();
    await _tabToVolume(tester);

    expect(_slider, findsNothing);
    await _press(tester, 'Mute');
    expect(controller.value.isMuted, isTrue);
  }, variant: TargetPlatformVariant.only(_desktop));

  testWidgets('Escape closes the slider first', (tester) async {
    final controller = readyController();
    await tester.pumpWidget(playerHost(const SizedBox()));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    showDialog<void>(
      context: navigator.context,
      builder: (context) =>
          Dialog(child: themedHost(HitOnlyRegion(child: player(controller)))),
    );
    await tester.pumpAndSettle();
    final mouse = await _mouse(tester);
    // At rest, so the name of the button is open over the slider.
    await mouse.moveTo(tester.getCenter(button('Mute')));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(_slider, findsOneWidget);
    expect(_name, findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(_slider, findsNothing);
    expect(find.byType(StratumInlineAudioPlayer), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byType(StratumInlineAudioPlayer), findsNothing);
  }, variant: TargetPlatformVariant.only(_desktop));

  testWidgets('Escape on the slider puts the focus back on its button', (
    tester,
  ) async {
    final controller = readyController();
    await tester.pumpWidget(playerHost(player(controller)));
    await _tabToVolume(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(controller.value.volume, 0.95);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();

    expect(_slider, findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(controller.value.isMuted, isTrue);
  }, variant: TargetPlatformVariant.only(_desktop));

  testWidgets(
    'the slider closes when the controller is swapped or disposed of',
    (tester) async {
      final first = readyController();
      await tester.pumpWidget(playerHost(player(first)));
      final mouse = await _mouse(tester);
      await mouse.moveTo(tester.getCenter(button('Mute')));
      await tester.pumpAndSettle();
      expect(_slider, findsOneWidget);

      final second = readyController();
      await tester.pumpWidget(playerHost(player(second)));
      await tester.pumpAndSettle();
      expect(_slider, findsNothing);

      await mouse.moveTo(Offset.zero);
      await tester.pumpAndSettle();
      await mouse.moveTo(tester.getCenter(button('Mute')));
      await tester.pumpAndSettle();
      expect(_slider, findsOneWidget);
      second.dispose();
      await tester.pumpAndSettle();
      expect(_slider, findsNothing);
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant.only(_desktop),
  );

  testWidgets('the slider reads as the volume and follows the mute', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final controller = readyController();
    await controller.setVolume(0.4);
    await tester.pumpWidget(playerHost(player(controller)));
    await _tabToVolume(tester);

    expect(
      tester.getSemantics(find.bySemanticsLabel('Volume')),
      isSemantics(
        value: '40%',
        increasedValue: '45%',
        decreasedValue: '35%',
        isSlider: true,
      ),
    );

    await controller.setMuted(true);
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Volume')),
      isSemantics(value: '0%'),
    );
    final read = [
      for (final node in tester.semantics.simulatedAccessibilityTraversal(
        startNode: find.semantics.byLabel('Article audio'),
      ))
        node.label,
    ];
    expect(read, containsAll(['Unmute', 'Volume']));
    semantics.dispose();
  }, variant: TargetPlatformVariant.only(_desktop));

  testWidgets('a finger meets the scrubber and the volume slider of each '
      'player over their whole nodes', (tester) async {
    final semantics = tester.ensureSemantics();
    await wideScreen(tester);
    final mouse = await _mouse(tester);
    for (final (name, subject) in <(String, Widget)>[
      ('inline', player(readyController())),
      ('video faded', video(readyVideo())),
      (
        'video float',
        video(readyVideo(), style: StratumVideoPlayerStyle.float),
      ),
      ('floated', floated(readyController(), platform: desktop)),
      ('floated mobile', floated(readyController(), platform: mobile)),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await mouse.moveTo(Offset.zero);
      await tester.pumpWidget(
        playerHost(subject, width: name == 'floated' ? 1000 : 480),
      );
      await tester.pumpAndSettle();
      // The floated player draws its volume track itself.
      final isFloated = name.startsWith('floated');
      if (!isFloated) {
        await mouse.moveTo(tester.getCenter(button('Mute')));
        await tester.pumpAndSettle();
        expect(_slider, findsOneWidget, reason: name);
      }
      final handles = find.byType(SliderHandleNode);
      // The floated mobile layout has no volume track.
      final count = name == 'floated mobile' ? 1 : 2;
      expect(handles, findsNWidgets(count), reason: name);
      final buttons = buttonNodesOf(tester);

      for (var i = 0; i < count; i++) {
        expectFingerMeets(
          tester,
          tester.getSemantics(handles.at(i)),
          // The open volume slider is over the scrubber where they meet.
          neighbours: [
            ...buttons,
            if (count == 2) tester.getSemantics(handles.at(1 - i)),
          ],
          reason: '$name $i',
        );
      }
    }
    semantics.dispose();
  }, variant: TargetPlatformVariant.only(_desktop));
}
