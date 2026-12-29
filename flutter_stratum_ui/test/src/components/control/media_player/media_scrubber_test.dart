import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/media_player_words.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'media_player_host.dart';

/// A drag from the middle of the track to far past its right end.
Future<TestGesture> _dragToEnd(WidgetTester tester) async {
  final gesture = await tester.startGesture(
    tester.getCenter(find.byKey(railKey)),
  );
  await gesture.moveBy(const Offset(30, 0));
  await gesture.moveBy(const Offset(400, 0));
  await tester.pumpAndSettle();
  return gesture;
}

double _share(WidgetTester tester) =>
    tester.getSize(find.byKey(fillKey)).width /
    tester.getSize(find.byKey(railKey)).width;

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

Future<void> _tabToScrubber(WidgetTester tester) async {
  for (var i = 0; i < 2; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
  }
}

void main() {
  testWidgets('a drag seeks once, at the lift, and playback goes on until '
      'then', (tester) async {
    final controller = readyController();
    await controller.play();
    await tester.pumpWidget(playerHost(player(controller)));

    final gesture = await _dragToEnd(tester);
    controller.value = controller.value.copyWith(
      position: const Duration(seconds: 3),
    );
    await tester.pump();

    expect(seeksOf(controller), isEmpty);
    expect(controller.value.isPlaying, isTrue);

    await gesture.up();
    await tester.pumpAndSettle();

    expect(seeksOf(controller), ['seek 0:01:40.000000']);
  });

  testWidgets('the time under the pointer shows in the tooltip while '
      'dragging', (tester) async {
    await tester.pumpWidget(playerHost(player(readyController())));

    final gesture = await _dragToEnd(tester);

    expect(
      find.descendant(
        of: find.byType(StratumSimpleTooltip),
        matching: find.text('01:40'),
      ),
      findsOneWidget,
    );
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('pointer and drag: a tap on the track seeks there', (
    tester,
  ) async {
    final controller = readyController();
    await tester.pumpWidget(playerHost(player(controller)));

    await tester.tap(find.byKey(railKey));
    await tester.pumpAndSettle();

    expect(seeksOf(controller), hasLength(1));
    expect(controller.value.position.inSeconds, closeTo(50, 2));
  });

  testWidgets('a press, a key, a drag, and a new position put the handle in '
      'its place at once', (tester) async {
    final controller = readyController(position: const Duration(seconds: 20));
    await tester.pumpWidget(playerHost(player(controller)));
    final rail = tester.getRect(find.byKey(railKey));

    /// Where the handle stands in the first frame, and once all has settled.
    Future<void> expectNoGlide(String reason) async {
      await tester.pump();
      final first = tester.getCenter(find.byKey(handleKey)).dx;
      await tester.pumpAndSettle();
      final last = tester.getCenter(find.byKey(handleKey)).dx;
      expect(first, last, reason: reason);
    }

    await tester.tapAt(rail.centerLeft + Offset(rail.width * 0.8, 0));
    await expectNoGlide('a press');
    expect(controller.value.position.inSeconds, closeTo(80, 2));

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await expectNoGlide('a key');
    expect(controller.value.position.inSeconds, closeTo(75, 2));

    final drag = await tester.startGesture(rail.center);
    await drag.moveBy(const Offset(-30, 0));
    await drag.moveBy(const Offset(-30, 0));
    await drag.up();
    await expectNoGlide('the end of a drag');
    await tester.pump(const Duration(seconds: 1));

    controller.value = controller.value.copyWith(
      position: const Duration(seconds: 90),
    );
    await expectNoGlide('a new position');
  });

  testWidgets('a key seeks 5 s', (tester) async {
    final controller = readyController(position: const Duration(seconds: 20));
    await tester.pumpWidget(playerHost(player(controller)));
    await _tabToScrubber(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();

    expect(seeksOf(controller), ['seek 0:00:25.000000']);
  });

  testWidgets('a failure in the middle of a drag drops it, on a scrubber that '
      'stays', (tester) async {
    final controller = readyController(position: const Duration(seconds: 10));
    await tester.pumpWidget(
      playerHost(
        Builder(
          builder: (context) => MediaScrubber(
            controller: controller,
            words: MediaPlayerWords.of(context, null),
            size: WidgetSize.small,
          ),
        ),
      ),
    );
    final ready = controller.value;
    final rest = _share(tester);
    final gesture = await _dragToEnd(tester);

    controller.value = ready.copyWith(
      phase: MediaPlaybackPhase.failed,
      failure: const MediaPlaybackFailure(canRetry: true),
    );
    await tester.pumpAndSettle();
    controller.value = ready;
    await tester.pumpAndSettle();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(seeksOf(controller), isEmpty);
    expect(_share(tester), closeTo(rest, 0.001));
  });

  testWidgets('a player disabled in the middle of a drag drops it', (
    tester,
  ) async {
    final controller = readyController();
    Widget host({required bool disabled}) => playerHost(
      StratumInlineAudioPlayer(
        controller: controller,
        semanticLabel: 'Article audio',
        disabled: disabled,
      ),
    );
    await tester.pumpWidget(host(disabled: false));
    controller.value = controller.value.copyWith(
      position: const Duration(seconds: 10),
    );
    await tester.pumpAndSettle();
    final rest = _share(tester);
    controller.value = controller.value.copyWith(position: Duration.zero);
    await tester.pumpAndSettle();
    final gesture = await _dragToEnd(tester);

    await tester.pumpWidget(host(disabled: true));
    await tester.pumpAndSettle();
    await gesture.up();
    await tester.pumpWidget(host(disabled: false));
    controller.value = controller.value.copyWith(
      position: const Duration(seconds: 10),
    );
    await tester.pumpAndSettle();

    expect(seeksOf(controller), isEmpty);
    expect(_share(tester), closeTo(rest, 0.001));
  });

  testWidgets('with an engine that reports late, the fill does not jump back '
      'at the lift', (tester) async {
    final controller = readyController(position: const Duration(seconds: 10))
      ..seekGate = Completer<void>();
    await tester.pumpWidget(playerHost(player(controller)));
    final gesture = await _dragToEnd(tester);

    await gesture.up();
    controller.reportPosition(const Duration(seconds: 10));
    await tester.pump();

    expect(_share(tester), greaterThan(0.9));
    controller.seekGate!.complete();
    await tester.pumpAndSettle();
    expect(_share(tester), greaterThan(0.9));
  });

  testWidgets('with an engine that reports late, two quick arrow keys add up', (
    tester,
  ) async {
    final controller = readyController(position: const Duration(seconds: 20))
      ..seekGate = Completer<void>();
    await tester.pumpWidget(playerHost(player(controller)));
    await _tabToScrubber(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    controller.reportPosition(const Duration(seconds: 20));
    await tester.pump(const Duration(milliseconds: 20));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    controller.seekGate!.complete();
    await tester.pumpAndSettle();

    expect(seeksOf(controller), ['seek 0:00:25.000000', 'seek 0:00:30.000000']);
  });

  testWidgets('with no length the slider reads the past time in words', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      playerHost(
        player(
          readyController(
            position: const Duration(seconds: 25),
            duration: null,
          ),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('Playback position')).value,
      '25 seconds',
    );
    semantics.dispose();
  });

  testWidgets('a swapped controller in the middle of a drag drops it', (
    tester,
  ) async {
    final first = readyController();
    final second = readyController(position: const Duration(seconds: 10));
    await tester.pumpWidget(playerHost(player(first)));
    final gesture = await _dragToEnd(tester);

    await tester.pumpWidget(playerHost(player(second)));
    await tester.pumpAndSettle();
    await gesture.moveBy(const Offset(-40, 0));
    await gesture.up();
    await tester.pumpAndSettle();

    expect(seeksOf(first), isEmpty);
    expect(seeksOf(second), isEmpty);
    expect(find.text('00:10'), findsOneWidget);
  });

  testWidgets('a controller disposed of in the middle of a drag drops it', (
    tester,
  ) async {
    final controller = readyController();
    await tester.pumpWidget(playerHost(player(controller)));
    final gesture = await _dragToEnd(tester);

    controller.dispose();
    await tester.pumpAndSettle();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(seeksOf(controller), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a position past the length fills the track and throws '
      'nothing', (tester) async {
    await tester.pumpWidget(
      playerHost(
        player(readyController(position: const Duration(seconds: 200))),
      ),
    );

    final rail = tester.getRect(find.byKey(railKey));
    final fill = tester.getRect(find.byKey(fillKey));
    expect(fill.right, lessThanOrEqualTo(rail.right));
    expect(fill.width, greaterThan(rail.width * 0.9));
    expect(find.text('01:40'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a length of zero throws nothing, at rest and on a tap', (
    tester,
  ) async {
    await tester.pumpWidget(
      playerHost(player(readyController(duration: Duration.zero))),
    );
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(railKey), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('with no length the scrubber takes no tap, drag, or key, and no '
      'Tab stop', (tester) async {
    final controller = readyController(duration: null);
    await tester.pumpWidget(playerHost(player(controller)));

    await tester.tap(find.byKey(railKey), warnIfMissed: false);
    final gesture = await _dragToEnd(tester);
    await gesture.up();
    await _tabToScrubber(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();

    expect(seeksOf(controller), isEmpty);
    expect(
      FocusManager.instance.primaryFocus?.debugLabel,
      isNot('SliderTrack.end'),
    );
  });

  testWidgets('the handle is hidden at rest and shows in a drag', (
    tester,
  ) async {
    await tester.pumpWidget(playerHost(player(readyController())));
    expect(_handleOpacity(tester), 0);

    final gesture = await _dragToEnd(tester);

    expect(_handleOpacity(tester), 1);
    await gesture.up();
    await tester.pumpAndSettle();
  });

  testWidgets('right-to-left text mirrors the row and leaves the scrubber as '
      'it is', (tester) async {
    final controller = readyController(position: const Duration(seconds: 20));
    await tester.pumpWidget(
      playerHost(player(controller), textDirection: TextDirection.rtl),
    );
    final rail = tester.getRect(find.byKey(railKey));

    expect(tester.getCenter(button('Play')).dx, greaterThan(rail.right));
    expect(tester.getRect(find.byKey(fillKey)).left, rail.left);

    await _tabToScrubber(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();

    expect(controller.value.position, const Duration(seconds: 25));
  });
}
