import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_player_labels.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/floated_audio_player.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/inline_audio_player.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/announce_recorder.dart';
import '../../common/media_playback/fake_playback_controller.dart';
import 'floated_audio_player_host.dart';
import 'media_player_host.dart';

/// What a screen reader reads from the node named [group] on, in order.
List<String> _read(WidgetTester tester, String group) => [
  for (final node in tester.semantics.simulatedAccessibilityTraversal(
    startNode: find.semantics.byLabel(group),
  ))
    [node.label, node.value].where((text) => text.isNotEmpty).join(', '),
];

void _fail(FakePlaybackController controller) {
  controller.value = controller.value.copyWith(
    phase: MediaPlaybackPhase.failed,
    failure: const MediaPlaybackFailure(canRetry: true),
    isPlaying: false,
  );
}

/// The platforms a screen reader hears by an announcement.
const _announcing = TargetPlatformVariant({
  TargetPlatform.iOS,
  TargetPlatform.macOS,
});

void main() {
  testWidgets('screen reader: two players read as two named groups', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      playerHost(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            player(readyController()),
            StratumInlineAudioPlayer(
              controller: readyController(),
              semanticLabel: 'Voice note',
            ),
          ],
        ),
      ),
    );

    // The whole reading from the first player on.
    expect(_read(tester, 'Article audio'), [
      for (final group in ['Article audio', 'Voice note']) ...[
        group,
        'Play',
        'Playback position, 0 seconds of 1 minute 40 seconds',
        'Mute',
      ],
    ]);
    semantics.dispose();
  });

  testWidgets('screen reader: each state reads its own parts once, in order', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final playing = readyController(position: const Duration(seconds: 25));
    await playing.play();
    await tester.pumpWidget(playerHost(player(playing)));
    expect(_read(tester, 'Article audio'), [
      'Article audio',
      'Pause',
      'Playback position, 25 seconds of 1 minute 40 seconds',
      'Mute',
    ]);

    final unknown = readyController(
      position: const Duration(seconds: 25),
      duration: null,
    );
    await tester.pumpWidget(playerHost(player(unknown)));
    await tester.pumpAndSettle();
    expect(_read(tester, 'Article audio'), [
      'Article audio',
      'Play',
      'Playback position, 25 seconds',
      'Mute',
    ]);

    _fail(unknown);
    await tester.pumpAndSettle();
    expect(_read(tester, 'Article audio'), [
      'Article audio',
      'Audio unavailable',
      'Retry',
    ]);
    semantics.dispose();
  });

  testWidgets('an empty name stops a debug build', (tester) async {
    expect(
      () => StratumInlineAudioPlayer(
        controller: readyController(),
        semanticLabel: '',
      ),
      throwsAssertionError,
    );
  });

  testWidgets('the play button is named by what a press does', (tester) async {
    final semantics = tester.ensureSemantics();
    final controller = readyController();
    await tester.pumpWidget(playerHost(player(controller)));
    expect(find.bySemanticsLabel('Play'), findsOneWidget);

    await controller.play();
    await tester.pump();
    expect(find.bySemanticsLabel('Pause'), findsOneWidget);

    controller.value = controller.value.copyWith(
      isPlaying: false,
      isEnded: true,
    );
    await tester.pump();
    expect(find.bySemanticsLabel('Replay'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the volume button follows the mute', (tester) async {
    final semantics = tester.ensureSemantics();
    final controller = readyController();
    await tester.pumpWidget(playerHost(player(controller)));
    expect(find.bySemanticsLabel('Mute'), findsOneWidget);

    await controller.setMuted(true);
    await tester.pump();
    expect(find.bySemanticsLabel('Unmute'), findsOneWidget);
    expect(find.bySemanticsLabel('Mute'), findsNothing);
    semantics.dispose();
  });

  testWidgets('screen reader: the scrubber is one slider with its name, '
      'reading, and step', (tester) async {
    final semantics = tester.ensureSemantics();
    final controller = readyController(
      position: const Duration(seconds: 25),
      duration: const Duration(seconds: 51),
    );
    await tester.pumpWidget(playerHost(player(controller)));

    expect(
      tester.getSemantics(find.bySemanticsLabel('Playback position')),
      isSemantics(
        label: 'Playback position',
        value: '25 seconds of 51 seconds',
        increasedValue: '30 seconds of 51 seconds',
        decreasedValue: '20 seconds of 51 seconds',
        isSlider: true,
      ),
    );
    semantics.dispose();
  });

  testWidgets(
    'loading and a failure are each told once, also over ten rebuilds',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final announced = announceRecorder(tester);
      final controller = FakePlaybackController()..loadGate = Completer<void>();
      addTearDown(controller.dispose);
      await tester.pumpWidget(playerHost(player(controller)));
      expect(announced, isEmpty);

      unawaited(controller.load());
      await tester.pump();
      for (var build = 0; build < 10; build++) {
        await tester.pumpWidget(playerHost(player(controller)));
      }
      await tester.pump();
      expect(announced, ['Loading']);

      _fail(controller);
      await tester.pump();
      for (var build = 0; build < 10; build++) {
        await tester.pumpWidget(playerHost(player(controller)));
      }
      await tester.pump();
      expect(announced, ['Loading', 'Audio unavailable']);
      controller.loadGate!.complete();
      semantics.dispose();
    },
    variant: _announcing,
  );

  testWidgets('loading and a failure are each a live region on Android', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final controller = readyController();
    await tester.pumpWidget(playerHost(player(controller)));

    controller.value = controller.value.copyWith(
      phase: MediaPlaybackPhase.loading,
    );
    await tester.pump();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Loading')),
      isSemantics(isLiveRegion: true),
    );

    _fail(controller);
    await tester.pump();
    expect(find.bySemanticsLabel('Loading'), findsNothing);
    expect(find.semantics.byFlag(SemanticsFlag.isLiveRegion), findsOne);
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Audio unavailable'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a new position tells nothing', (tester) async {
    final semantics = tester.ensureSemantics();
    final announced = announceRecorder(tester);
    final controller = readyController();
    await controller.play();
    await tester.pumpWidget(playerHost(player(controller)));

    for (var second = 1; second <= 5; second++) {
      controller.value = controller.value.copyWith(
        position: Duration(seconds: second),
      );
      await tester.pump();
    }

    expect(announced, isEmpty);
    expect(find.semantics.byFlag(SemanticsFlag.isLiveRegion), findsNothing);
    semantics.dispose();
  }, variant: _announcing);

  testWidgets(
    'a word the app passes replaces the built-in one on screen and in the '
    'reading',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final announced = announceRecorder(tester);
      final controller = readyController();
      await tester.pumpWidget(
        playerHost(
          StratumInlineAudioPlayer(
            controller: controller,
            semanticLabel: 'Article audio',
            labels: const MediaPlayerLabels(
              mute: 'Silence',
              loading: 'Fetching',
              audioUnavailable: 'No sound',
            ),
          ),
        ),
      );
      expect(find.bySemanticsLabel('Silence'), findsOneWidget);

      controller.value = controller.value.copyWith(
        phase: MediaPlaybackPhase.loading,
      );
      await tester.pump();
      _fail(controller);
      await tester.pump();

      expect(announced, ['Fetching', 'No sound']);
      expect(find.text('No sound'), findsOneWidget);
      semantics.dispose();
    },
    variant: _announcing,
  );

  Widget both(FakePlaybackController controller) => playerHost(
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [player(controller), floated(controller)],
    ),
  );

  testWidgets(
    'screen reader: two players on one controller tell a load and a failure '
    'once',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final announced = announceRecorder(tester);
      final controller = FakePlaybackController()..loadGate = Completer<void>();
      addTearDown(controller.dispose);
      await tester.pumpWidget(both(controller));

      unawaited(controller.load());
      await tester.pump();
      _fail(controller);
      await tester.pump();

      expect(announced, ['Loading', 'Audio unavailable']);
      controller.loadGate!.complete();
      semantics.dispose();
    },
    variant: _announcing,
  );

  testWidgets(
    'screen reader: a player that comes back tells a failure it told no more',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final announced = announceRecorder(tester);
      final controller = readyController();
      await tester.pumpWidget(playerHost(player(controller)));
      _fail(controller);
      await tester.pump();

      for (var mount = 0; mount < 2; mount++) {
        await tester.pumpWidget(playerHost(const SizedBox()));
        await tester.pumpWidget(playerHost(player(controller)));
        await tester.pump();
      }

      expect(announced, ['Audio unavailable']);
      semantics.dispose();
    },
    variant: _announcing,
  );

  testWidgets(
    'screen reader: a failure after a new try is told again, also with no '
    'player mounted through the try',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final announced = announceRecorder(tester);
      final controller = readyController();
      await tester.pumpWidget(playerHost(player(controller)));
      _fail(controller);
      await tester.pump();
      await tester.pumpWidget(playerHost(const SizedBox()));

      await controller.load();
      _fail(controller);
      await tester.pumpWidget(playerHost(player(controller)));
      await tester.pump();

      expect(announced, ['Audio unavailable', 'Audio unavailable']);
      semantics.dispose();
    },
    variant: _announcing,
  );

  testWidgets(
    'screen reader: an audio player on a video controller tells the words it '
    'draws',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final announced = announceRecorder(tester);
      final controller = FakeVideoPlaybackController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        playerHost(
          StratumInlineAudioPlayer(
            controller: controller,
            semanticLabel: 'Article audio',
          ),
        ),
      );

      controller.value = controller.value.copyWith(
        phase: MediaPlaybackPhase.failed,
      );
      await tester.pump();

      expect(find.text('Audio unavailable'), findsOneWidget);
      expect(announced, ['Audio unavailable']);
      semantics.dispose();
    },
    variant: _announcing,
  );

  // A player no person can reach must not take what one that is reached
  // would tell. The one out of reach stands shallower, so it builds first.
  Widget deep(Widget child) => List.generate(
    60,
    (_) => 0,
  ).fold(child, (inner, _) => Center(child: inner));

  Future<void> expectHeardFromTheOneInReach(
    WidgetTester tester,
    FakePlaybackController controller,
  ) async {
    final live = find.semantics.byFlag(SemanticsFlag.isLiveRegion);

    controller.value = controller.value.copyWith(
      phase: MediaPlaybackPhase.loading,
    );
    await tester.pump();
    expect(live, findsOne, reason: 'the load');
    // Not to the end, as the spinner of a load has none.
    await tester.pump(const Duration(seconds: 1));

    _fail(controller);
    await tester.pump();
    expect(live, findsOne, reason: 'the failure');
  }

  for (final opaque in [true, false]) {
    testWidgets('screen reader: on Android the player of the page on top tells '
        'over one on a covered page, opaque $opaque', (tester) async {
      final semantics = tester.ensureSemantics();
      final controller = readyController();
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        playerHost(
          Navigator(
            key: navigator,
            onGenerateRoute: (_) => PageRouteBuilder<void>(
              pageBuilder: (_, _, _) => Center(child: player(controller)),
            ),
          ),
        ),
      );
      navigator.currentState!.push(
        PageRouteBuilder<void>(
          opaque: opaque,
          pageBuilder: (_, _, _) => Material(child: deep(floated(controller))),
        ),
      );
      await tester.pumpAndSettle();

      await expectHeardFromTheOneInReach(tester, controller);
      semantics.dispose();
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));
  }

  testWidgets('screen reader: on Android the player of the tab in view tells '
      'over one of a tab out of view', (tester) async {
    final semantics = tester.ensureSemantics();
    final controller = readyController();
    await tester.pumpWidget(
      playerHost(
        IndexedStack(
          index: 1,
          children: [player(controller), deep(floated(controller))],
        ),
      ),
    );

    await expectHeardFromTheOneInReach(tester, controller);
    semantics.dispose();
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets(
    'screen reader: a floated player on a video controller tells the words it '
    'draws',
    (tester) async {
      final semantics = tester.ensureSemantics();
      final announced = announceRecorder(tester);
      final controller = FakeVideoPlaybackController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        playerHost(
          StratumFloatedAudioPlayer(
            controller: controller,
            semanticLabel: 'Podcast player',
          ),
        ),
      );

      controller.value = controller.value.copyWith(
        phase: MediaPlaybackPhase.failed,
      );
      await tester.pump();

      expect(announced, ['Audio unavailable']);
      semantics.dispose();
    },
    variant: _announcing,
  );
}
