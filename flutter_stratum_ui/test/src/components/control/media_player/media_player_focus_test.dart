import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/media_scrubber.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/track_vertical.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/focus_ring_probe.dart';
import 'media_player_host.dart';

final Finder _scrubber = find.byType(MediaScrubber);
final Finder _slider = find.byType(StratumTrackVertical);
final Finder _retry = find.widgetWithText(StratumButton, 'Retry');

/// Whether the focus sits inside what [finder] finds.
bool _hasFocus(Finder finder) {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return false;
  final targets = finder.evaluate().toSet();
  var found = targets.contains(context);
  context.visitAncestorElements((ancestor) {
    found = found || targets.contains(ancestor);
    return !found;
  });
  return found;
}

Future<void> _tab(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pumpAndSettle();
}

Future<void> _shiftTab(WidgetTester tester) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await _tab(tester);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
}

/// The player between two fields of the app.
Widget _page(Widget player, {double? width = 320, TextDirection? direction}) =>
    playerHost(
      width: width,
      textDirection: direction ?? TextDirection.ltr,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const TextField(key: Key('before')),
          player,
          const TextField(key: Key('after')),
        ],
      ),
    );

const TargetPlatform _desktop = TargetPlatform.macOS;

void main() {
  testWidgets(
    'keyboard and focus: Tab goes through the controls in the one order, each '
    'with a focused look',
    (tester) async {
      for (final (direction, width) in [
        (TextDirection.ltr, 320.0),
        (TextDirection.rtl, 320.0),
        (TextDirection.ltr, 150.0),
        (TextDirection.ltr, 110.0),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _page(player(readyController()), direction: direction, width: width),
        );
        await tester.tap(find.byKey(const Key('before')));
        await tester.pumpAndSettle();
        final order = [button('Play'), _scrubber, button('Mute'), _slider];
        final reason = '$direction $width';

        for (final stop in order) {
          // The slider is in the tree only once its button has the focus.
          final idle = focusRingAlpha(tester, stop);
          await _tab(tester);
          expect(_hasFocus(stop), isTrue, reason: '$reason $stop');
          expect(idle, 0, reason: '$reason $stop idle');
          expect(
            focusRingAlpha(tester, stop),
            greaterThan(0),
            reason: '$reason $stop focused',
          );
        }
        await _tab(tester);
        expect(_hasFocus(find.byKey(const Key('after'))), isTrue);
        expect(_slider, findsNothing);
      }
    },
    variant: TargetPlatformVariant.only(_desktop),
  );

  testWidgets('the slider that focus opened comes right after its button', (
    tester,
  ) async {
    await tester.pumpWidget(_page(player(readyController())));
    await tester.tap(find.byKey(const Key('before')));
    await tester.pumpAndSettle();
    for (var stop = 0; stop < 4; stop++) {
      await _tab(tester);
    }
    expect(_hasFocus(_slider), isTrue);

    await _shiftTab(tester);
    expect(_hasFocus(button('Mute')), isTrue);
    expect(_slider, findsOneWidget);
  }, variant: TargetPlatformVariant.only(_desktop));

  testWidgets("Retry takes the play button's place", (tester) async {
    final controller = readyController();
    await tester.pumpWidget(_page(player(controller)));
    await tester.tap(find.byKey(const Key('before')));
    await tester.pumpAndSettle();
    await _tab(tester);
    expect(_hasFocus(button('Play')), isTrue);

    controller.value = controller.value.copyWith(
      phase: MediaPlaybackPhase.failed,
      failure: const MediaPlaybackFailure(canRetry: true),
    );
    await tester.pumpAndSettle();
    expect(_hasFocus(_retry), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(controller.commands, ['load']);
    expect(_hasFocus(button('Play')), isTrue);
  });

  testWidgets(
    'target size: each button and the open slider take a whole '
    'target',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final controller = readyController();
      await tester.pumpWidget(playerHost(player(controller)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      await expectLater(
        tester,
        meetsGuideline(switch (defaultTargetPlatform) {
          TargetPlatform.android => androidTapTargetGuideline,
          TargetPlatform.iOS => iOSTapTargetGuideline,
          _ => const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        }),
      );
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );

  testWidgets(
    'mouse cursor: the buttons and the slider show the tap cursor, and a '
    'disabled player the forbidden one',
    (tester) async {
      final controller = readyController();
      await tester.pumpWidget(playerHost(player(controller)));
      for (final label in ['Play', 'Mute']) {
        expect(
          await cursorAt(tester, tester.getCenter(button(label))),
          enabledTapCursor,
          reason: label,
        );
        await tester.pumpAndSettle();
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        await cursorAt(tester, tester.getCenter(_slider)),
        enabledTapCursor,
      );

      await tester.pumpWidget(
        playerHost(
          StratumInlineAudioPlayer(
            controller: controller,
            semanticLabel: 'Article audio',
            disabled: true,
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final label in ['Play', 'Mute']) {
        expect(
          await cursorAt(tester, tester.getCenter(button(label))),
          SystemMouseCursors.forbidden,
          reason: label,
        );
      }
      expect(_slider, findsNothing);
    },
    variant: TargetPlatformVariant.only(_desktop),
  );

  testWidgets('hovering or focusing a button names it in a tooltip', (
    tester,
  ) async {
    Finder tooltip(String text) => find.descendant(
      of: find.byType(StratumSimpleTooltip),
      matching: find.text(text),
    );
    await tester.pumpWidget(playerHost(player(readyController())));
    for (final label in ['Play', 'Mute']) {
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(button(label)));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(tooltip(label), findsOneWidget, reason: 'hover $label');
      await mouse.removePointer();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }

    for (final (stops, label) in [(1, 'Play'), (2, 'Mute')]) {
      for (var stop = 0; stop < stops; stop++) {
        await _tab(tester);
      }
      expect(tooltip(label), findsOneWidget, reason: 'focus $label');
    }
    // The slider stays free of the name of its button.
    expect(
      tester.getRect(tooltip('Mute')).top,
      greaterThanOrEqualTo(tester.getRect(button('Mute')).bottom),
    );
  }, variant: TargetPlatformVariant.only(_desktop));

  for (final canRetry in [true, false]) {
    testWidgets('a failure that takes the focused scrubber away leaves the '
        'focus in the player, ${canRetry ? 'on Retry' : 'with no Retry'}', (
      tester,
    ) async {
      final controller = readyController(position: const Duration(seconds: 9));
      await tester.pumpWidget(_page(player(controller)));
      await tester.tap(find.byKey(const Key('before')));
      await tester.pumpAndSettle();
      await tester.tap(_scrubber);
      await tester.pumpAndSettle();
      expect(_hasFocus(_scrubber), isTrue);

      controller.value = controller.value.copyWith(
        phase: MediaPlaybackPhase.failed,
        failure: MediaPlaybackFailure(canRetry: canRetry),
      );
      await tester.pumpAndSettle();

      expect(_hasFocus(find.byType(StratumInlineAudioPlayer)), isTrue);
      expect(_hasFocus(_retry), canRetry);
    });
  }

  testWidgets('a failure of a controller that was swapped in leaves the focus '
      'in the player', (tester) async {
    final next = readyController(position: const Duration(seconds: 9));
    await tester.pumpWidget(_page(player(readyController())));
    await tester.pumpWidget(_page(player(next)));
    await tester.tap(_scrubber);
    await tester.pumpAndSettle();

    next.value = next.value.copyWith(
      phase: MediaPlaybackPhase.failed,
      failure: const MediaPlaybackFailure(canRetry: true),
    );
    await tester.pumpAndSettle();

    expect(_hasFocus(_retry), isTrue);
  });
}
