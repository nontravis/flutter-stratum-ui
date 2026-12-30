import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/foundation.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/stratum_video_player_style.dart';
import 'package:flutter_stratum_ui/src/components/common/tap_target_padding.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_scrubber_reach.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/media_playback/fake_playback_controller.dart';
import 'media_player_host.dart';
import 'video_player_host.dart';

Future<void> _pump(
  WidgetTester tester,
  FakeVideoPlaybackController controller, {
  required WidgetSize size,
  StratumVideoPlayerStyle style = StratumVideoPlayerStyle.faded,
  bool disabled = false,
}) => tester.pumpWidget(
  playerHost(
    video(controller, size: size, style: style, disabled: disabled),
    // Room for every button in the test font, whose digits are wide.
    width: size == WidgetSize.large ? 540 : 360,
  ),
);

List<String> _seeks(FakeVideoPlaybackController controller) => [
  for (final command in controller.commands)
    if (command.startsWith('seek')) command,
];

Rect _rail(WidgetTester tester) => tester.getRect(find.byKey(railKey));

Future<void> _click(WidgetTester tester, Offset at) async {
  await tester.tapAt(at, kind: PointerDeviceKind.mouse);
  await tester.pumpAndSettle();
}

/// The point [above] the middle of the rail, halfway along it, clear of the
/// handle at the start and of the buttons at both ends.
Offset _point(WidgetTester tester, double above) {
  final rail = _rail(tester);
  return Offset(rail.left + rail.width / 2, rail.center.dy - above);
}

double _target() => switch (defaultTargetPlatform) {
  TargetPlatform.iOS => 44,
  TargetPlatform.android => 48,
  _ => 24,
};

void main() {
  const phones = TargetPlatformVariant({
    TargetPlatform.iOS,
    TargetPlatform.android,
  });

  for (final size in [WidgetSize.small, WidgetSize.large]) {
    for (final style in [
      StratumVideoPlayerStyle.faded,
      StratumVideoPlayerStyle.float,
    ]) {
      testWidgets('$size $style: a press as far above the scrubber as the '
          'target asks seeks', (tester) async {
        final controller = readyVideo();
        await _pump(tester, controller, size: size, style: style);
        // Half the target, the least that reaches up.
        await _click(tester, _point(tester, _target() / 2 - 1));

        expect(_seeks(controller), isNotEmpty);
        expect(controller.commands, isNot(contains('play')));
      }, variant: phones);
    }

    testWidgets(
      '$size: the area under the finger is the whole target, from '
      'the buttons up',
      (tester) async {
        final controller = readyVideo();
        await _pump(tester, controller, size: size);
        final rail = _rail(tester);
        final area = <double>[];
        for (var above = -30.0; above <= 60; above++) {
          // Back to the start, as a press at the position asks for no seek.
          controller.value = controller.value.copyWith(position: Duration.zero);
          await tester.pump();
          controller.commands.clear();
          await _click(tester, _point(tester, above));
          if (_seeks(controller).isNotEmpty) area.add(rail.center.dy - above);
        }

        expect(area.length, greaterThanOrEqualTo(_target().floor()));
        expect(area.length, lessThanOrEqualTo(_target().ceil() + 1));
      },
      variant: TargetPlatformVariant({...phones.values, TargetPlatform.macOS}),
    );

    testWidgets('$size: a press on each button still presses the button', (
      tester,
    ) async {
      final controller = readyVideo();
      await _pump(tester, controller, size: size);
      for (final label in ['Play', 'Mute']) {
        final box = tester.getRect(button(label));
        for (final at in [box.center, box.topCenter + const Offset(0, 1)]) {
          controller.commands.clear();
          await _click(tester, at);
          expect(_seeks(controller), isEmpty, reason: '$label $at');
          expect(controller.commands, isNotEmpty, reason: '$label $at');
          await controller.pause();
          await controller.setMuted(false);
          await tester.pumpAndSettle();
        }
      }
    }, variant: phones);

    testWidgets('$size: the settings button keeps its press over the '
        'scrubber’s target', (tester) async {
      final controller = readyVideo();
      await _pump(tester, controller, size: size);
      final box = tester.getRect(button('Settings'));

      await _click(tester, box.topCenter + const Offset(0, 1));

      expect(_seeks(controller), isEmpty);
      expect(find.byType(MenuList), findsOneWidget);
    }, variant: phones);
  }

  testWidgets('a button takes the target it grows over the gap', (
    tester,
  ) async {
    final controller = readyVideo();
    await _pump(tester, controller, size: WidgetSize.small);
    final box = tester.getRect(button('Play'));

    // By finger, which the picture would read as hiding the controls.
    await tester.tapAt(box.topCenter - const Offset(0, 3));
    await tester.pumpAndSettle();

    expect(controller.commands, ['play']);
    expect(_seeks(controller), isEmpty);
  }, variant: phones);

  testWidgets('macOS: the picture keeps a press outside the 24 px', (
    tester,
  ) async {
    final controller = readyVideo();
    await _pump(tester, controller, size: WidgetSize.large);

    await _click(tester, _point(tester, 2));
    expect(_seeks(controller), hasLength(1));

    await _click(tester, _point(tester, 40));
    expect(controller.commands.last, 'play');
    expect(_seeks(controller), hasLength(1));
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('a press on the rail above a button seeks', (tester) async {
    final controller = readyVideo();
    await _pump(tester, controller, size: WidgetSize.small);
    final rail = _rail(tester);
    final play = tester.getRect(button('Play'));

    await _click(tester, Offset(play.right - 4, rail.center.dy));

    expect(_seeks(controller), hasLength(1));
    expect(controller.commands, isNot(contains('play')));
  }, variant: phones);

  testWidgets('between two grown buttons the nearer takes the press', (
    tester,
  ) async {
    final pressed = <String>[];
    Widget surface(String name) => TapTargetPadding(
      minSize: const Size(44, 44),
      hitOnly: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => pressed.add(name),
        child: const SizedBox.square(dimension: 32),
      ),
    );
    final controller = readyVideo();
    await tester.pumpWidget(
      playerHost(
        VideoScrubberReach(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              VideoScrubberMark(
                controller: controller,
                child: surface('track'),
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  surface('first'),
                  const SizedBox(width: 2),
                  surface('second'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    final first = tester.getRect(find.byType(GestureDetector).at(1));
    final second = tester.getRect(find.byType(GestureDetector).at(2));

    await tester.tapAt(Offset(second.left + 2, second.center.dy));
    await tester.tapAt(Offset(first.right - 2, first.center.dy));
    await tester.pumpAndSettle();

    expect(pressed, ['second', 'first']);
  });

  testWidgets('a drag that starts over the picture seeks at the lift', (
    tester,
  ) async {
    final controller = readyVideo();
    await _pump(tester, controller, size: WidgetSize.large);
    final from = _point(tester, 20);

    await tester.dragFrom(from, const Offset(100, 0));
    await tester.pumpAndSettle();

    expect(_seeks(controller), hasLength(1));
  }, variant: phones);

  testWidgets('beside the scrubber the picture keeps the press', (
    tester,
  ) async {
    final controller = readyVideo();
    await _pump(tester, controller, size: WidgetSize.large);
    final rail = _rail(tester);

    await _click(tester, Offset(rail.left - 4, rail.center.dy - 15));

    expect(controller.commands, ['play']);
  }, variant: phones);

  testWidgets('a scrubber that takes no seek leaves the picture its press', (
    tester,
  ) async {
    for (final controller in [
      readyVideo(duration: null),
      readyVideo(duration: Duration.zero),
    ]) {
      await _pump(tester, controller, size: WidgetSize.large);

      await _click(tester, _point(tester, 15));

      expect(controller.commands, ['play']);
      await tester.pumpWidget(const SizedBox());
    }
  }, variant: phones);

  testWidgets('hidden controls take no press in the reach either', (
    tester,
  ) async {
    final controller = readyVideo();
    controller.value = controller.value.copyWith(isPlaying: true);
    await _pump(tester, controller, size: WidgetSize.large);
    final at = _point(tester, 15);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await _click(tester, at);

    expect(_seeks(controller), isEmpty);
    expect(controller.commands, ['pause']);
    expect(find.byType(MediaScrubber), findsOneWidget);
  }, variant: phones);
}
