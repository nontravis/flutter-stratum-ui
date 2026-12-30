import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/media_playback/fake_playback_controller.dart';
import 'media_player_host.dart';

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

/// Focus on the play button, the first stop of the player.
Future<FakePlaybackController> _focused(
  WidgetTester tester, {
  Duration position = const Duration(seconds: 50),
  Duration? duration = const Duration(seconds: 100),
}) async {
  final controller = readyController(position: position, duration: duration);
  await tester.pumpWidget(playerHost(player(controller)));
  await _key(tester, LogicalKeyboardKey.tab);
  return controller;
}

Duration _seconds(int seconds) => Duration(seconds: seconds);

void main() {
  testWidgets('K and Space play and pause, and M mutes and unmutes', (
    tester,
  ) async {
    final controller = await _focused(tester);

    await _key(tester, LogicalKeyboardKey.keyK);
    expect(controller.value.isPlaying, isTrue);
    await _key(tester, LogicalKeyboardKey.keyK);
    expect(controller.value.isPlaying, isFalse);
    await _key(tester, LogicalKeyboardKey.space);
    expect(controller.value.isPlaying, isTrue);
    await _key(tester, LogicalKeyboardKey.keyM);
    expect(controller.value.isMuted, isTrue);
    await _key(tester, LogicalKeyboardKey.keyM);
    expect(controller.value.isMuted, isFalse);
    expect(controller.commands.where((c) => c == 'play'), hasLength(2));
  });

  testWidgets('Left and Right seek 5 s and stop at both ends', (tester) async {
    final controller = await _focused(tester);

    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(controller.value.position, _seconds(55));
    await _key(tester, LogicalKeyboardKey.arrowLeft);
    await _key(tester, LogicalKeyboardKey.arrowLeft);
    expect(controller.value.position, _seconds(45));

    await controller.seek(_seconds(98));
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(controller.value.position, _seconds(100));
    await controller.seek(_seconds(2));
    await _key(tester, LogicalKeyboardKey.arrowLeft);
    expect(controller.value.position, Duration.zero);
  });

  testWidgets('Up and Down change the volume by 5% and stop at both ends', (
    tester,
  ) async {
    final controller = await _focused(tester);

    await _key(tester, LogicalKeyboardKey.arrowUp);
    expect(controller.value.volume, 1);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(controller.value.volume, 0.9);
    await controller.setVolume(0.02);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(controller.value.volume, 0);
    await _key(tester, LogicalKeyboardKey.arrowDown);
    expect(controller.value.volume, 0);

    await controller.setVolume(0.6);
    await controller.setMuted(true);
    await _key(tester, LogicalKeyboardKey.arrowUp);
    expect(controller.value.isMuted, isFalse);
    expect(controller.value.volume, 0.05);
  });

  testWidgets('Space on the mute button presses that button', (tester) async {
    final controller = await _focused(tester);
    await _key(tester, LogicalKeyboardKey.tab);
    await _key(tester, LogicalKeyboardKey.tab);

    await _key(tester, LogicalKeyboardKey.space);

    expect(controller.value.isMuted, isTrue);
    expect(controller.value.isPlaying, isFalse);
  });

  testWidgets('on the scrubber every arrow, Home, End, and the Page keys '
      'seek, and Space, K, and M still work', (tester) async {
    final controller = await _focused(tester);
    await _key(tester, LogicalKeyboardKey.tab);

    for (final (key, seconds) in [
      (LogicalKeyboardKey.arrowRight, 55),
      (LogicalKeyboardKey.arrowUp, 60),
      (LogicalKeyboardKey.arrowLeft, 55),
      (LogicalKeyboardKey.arrowDown, 50),
      (LogicalKeyboardKey.pageUp, 100),
      (LogicalKeyboardKey.pageDown, 50),
      (LogicalKeyboardKey.home, 0),
      (LogicalKeyboardKey.end, 100),
    ]) {
      await _key(tester, key);
      expect(controller.value.position, _seconds(seconds), reason: '$key');
    }
    expect(controller.value.volume, 1);

    await _key(tester, LogicalKeyboardKey.space);
    expect(controller.value.isPlaying, isTrue);
    await _key(tester, LogicalKeyboardKey.keyK);
    expect(controller.value.isPlaying, isFalse);
    await _key(tester, LogicalKeyboardKey.keyM);
    expect(controller.value.isMuted, isTrue);
  });

  testWidgets('inside a pressable parent, Space on the scrubber plays', (
    tester,
  ) async {
    final controller = readyController();
    var presses = 0;
    await tester.pumpWidget(
      playerHost(
        InkWell(
          onTap: () => presses++,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: player(controller),
          ),
        ),
      ),
    );
    // The card, the play button, then the scrubber.
    for (var stop = 0; stop < 3; stop++) {
      await _key(tester, LogicalKeyboardKey.tab);
    }

    await _key(tester, LogicalKeyboardKey.space);

    expect(presses, 0);
    expect(controller.commands, ['play']);
  });

  testWidgets('where the volume cannot be set, Up and Down keep the focus', (
    tester,
  ) async {
    final controller = FakePlaybackController(canSetVolume: false);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      playerHost(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [const TextField(), player(controller), const TextField()],
        ),
      ),
    );
    await tester.tap(find.byType(TextField).first);
    await _key(tester, LogicalKeyboardKey.tab);

    await _key(tester, LogicalKeyboardKey.arrowDown);
    await _key(tester, LogicalKeyboardKey.arrowUp);
    await _key(tester, LogicalKeyboardKey.space);

    expect(controller.commands, ['play']);
  });

  testWidgets('a text field beside the player keeps every key', (tester) async {
    final controller = readyController(position: _seconds(50));
    final field = TextEditingController(text: 'ab');
    addTearDown(field.dispose);
    await tester.pumpWidget(
      playerHost(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: field),
            player(controller),
          ],
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();

    for (final key in [
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.keyK,
      LogicalKeyboardKey.keyM,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowDown,
    ]) {
      await _key(tester, key);
    }

    expect(controller.commands, isEmpty);
  });

  testWidgets('with no length the seek keys do nothing', (tester) async {
    final controller = await _focused(tester, duration: null);

    await _key(tester, LogicalKeyboardKey.arrowLeft);
    await _key(tester, LogicalKeyboardKey.arrowRight);

    expect(seeksOf(controller), isEmpty);
    await _key(tester, LogicalKeyboardKey.space);
    expect(controller.value.isPlaying, isTrue, reason: 'the focus stayed');
    expect(controller.commands, ['play']);
  });

  testWidgets('a held modifier leaves the key alone', (tester) async {
    final controller = await _focused(tester);

    for (final modifier in [
      LogicalKeyboardKey.shiftLeft,
      LogicalKeyboardKey.controlLeft,
      LogicalKeyboardKey.altLeft,
      LogicalKeyboardKey.metaLeft,
    ]) {
      await tester.sendKeyDownEvent(modifier);
      await _key(tester, LogicalKeyboardKey.keyK);
      await _key(tester, LogicalKeyboardKey.keyM);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(modifier);
    }

    expect(controller.commands, isEmpty);
  });

  testWidgets('a disabled player takes no key', (tester) async {
    final controller = readyController(position: _seconds(50));
    Widget built({required bool disabled}) => playerHost(
      StratumInlineAudioPlayer(
        controller: controller,
        semanticLabel: 'Article audio',
        disabled: disabled,
      ),
    );
    await tester.pumpWidget(built(disabled: false));
    await _key(tester, LogicalKeyboardKey.tab);
    await tester.pumpWidget(built(disabled: true));
    await tester.pumpAndSettle();

    for (final key in [
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.keyK,
      LogicalKeyboardKey.keyM,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowDown,
    ]) {
      await _key(tester, key);
    }

    expect(controller.commands, isEmpty);
  });

  testWidgets('a key on a failed player seeks nowhere', (tester) async {
    final controller = await _focused(tester);
    controller.value = const MediaPlaybackValue(
      phase: MediaPlaybackPhase.failed,
      duration: Duration(seconds: 100),
    );
    await tester.pumpAndSettle();

    await _key(tester, LogicalKeyboardKey.arrowRight);

    expect(seeksOf(controller), isEmpty);
  });

  testWidgets('a position past the length steps back from the length', (
    tester,
  ) async {
    final controller = await _focused(
      tester,
      position: _seconds(60),
      duration: _seconds(51),
    );

    await _key(tester, LogicalKeyboardKey.arrowLeft);

    expect(controller.value.position, _seconds(46));
  });

  testWidgets('a held Space, K, or M acts once', (tester) async {
    final controller = await _focused(tester);
    // Off the play button, whose own Space is its press.
    await _key(tester, LogicalKeyboardKey.tab);

    for (final key in [
      LogicalKeyboardKey.space,
      LogicalKeyboardKey.keyK,
      LogicalKeyboardKey.keyM,
    ]) {
      controller.commands.clear();
      await tester.sendKeyDownEvent(key);
      await tester.sendKeyRepeatEvent(key);
      await tester.sendKeyRepeatEvent(key);
      await tester.sendKeyUpEvent(key);
      await tester.pumpAndSettle();

      expect(controller.commands, hasLength(1), reason: key.keyLabel);
    }
  });
}
