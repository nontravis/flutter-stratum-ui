import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_playback_controller.dart';

Future<T> _loaded<T extends MediaPlaybackController>(T controller) async {
  addTearDown(controller.dispose);
  await controller.load();
  return controller;
}

/// Runs [onInit] as it first builds, as a page that starts a clip does.
class _Starter extends StatefulWidget {
  const new(this.onInit);

  final VoidCallback onInit;

  @override
  State<_Starter> createState() => _StarterState();
}

class _StarterState extends State<_Starter> {
  @override
  void initState() {
    super.initState();
    widget.onInit();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// Draws whether [controller] plays, as a player's button does.
Widget _button(MediaPlaybackController controller) => ValueListenableBuilder(
  valueListenable: controller,
  builder: (context, value, _) => Text(
    value.isPlaying ? 'Pause' : 'Play',
    textDirection: TextDirection.ltr,
  ),
);

void main() {
  test('starting one pauses the one that plays', () async {
    final first = await _loaded(FakePlaybackController());
    final second = await _loaded(FakeVideoPlaybackController());

    await first.play();
    await second.play();

    expect(first.value.isPlaying, isFalse);
    expect(second.value.isPlaying, isTrue);

    await first.play();

    expect(first.value.isPlaying, isTrue);
    expect(second.value.isPlaying, isFalse);
  });

  test('a muted audio player still pauses the others', () async {
    final first = await _loaded(FakePlaybackController());
    final muted = await _loaded(FakePlaybackController());
    await muted.setMuted(true);

    await first.play();
    await muted.play();

    expect(first.value.isPlaying, isFalse);
  });

  test('a controller that opted out neither pauses nor is paused', () async {
    final other = await _loaded(FakePlaybackController());
    final optedOut = await _loaded(FakePlaybackController(pausesOthers: false));

    await other.play();
    await optedOut.play();
    expect(other.value.isPlaying, isTrue);

    await other.pause();
    await other.play();
    expect(optedOut.value.isPlaying, isTrue);
  });

  test('a muted video leaves the others playing', () async {
    final audio = await _loaded(FakePlaybackController());
    final video = await _loaded(FakeVideoPlaybackController());
    await video.setMuted(true);

    await audio.play();
    await video.play();
    expect(audio.value.isPlaying, isTrue);

    await audio.pause();
    await audio.play();
    expect(video.value.isPlaying, isTrue);
  });

  test('unmuting a playing video pauses the others', () async {
    final audio = await _loaded(FakePlaybackController());
    final video = await _loaded(FakeVideoPlaybackController());
    await video.setMuted(true);
    await audio.play();
    await video.play();

    await video.setMuted(false);

    expect(audio.value.isPlaying, isFalse);
    expect(video.value.isPlaying, isTrue);
  });

  test('a disposed controller leaves the turn', () async {
    final gone = await _loaded(FakePlaybackController());
    final next = await _loaded(FakePlaybackController());
    await gone.play();
    gone.dispose();

    await next.play();

    expect(gone.commands, isNot(contains('pause')));
    expect(next.value.isPlaying, isTrue);
  });

  test('two starts in one frame leave one playing', () async {
    final first = await _loaded(FakePlaybackController());
    final second = await _loaded(FakePlaybackController());

    await Future.wait([first.play(), second.play()]);

    expect(first.value.isPlaying, isFalse);
    expect(second.value.isPlaying, isTrue);
  });

  for (final firstLoadsFirst in [true, false]) {
    test('of two clips that load, the one asked last plays when the '
        '${firstLoadsFirst ? 'first' : 'last'} one is ready first', () async {
      final first = FakePlaybackController()..loadGate = Completer<void>();
      final last = FakePlaybackController()..loadGate = Completer<void>();
      addTearDown(first.dispose);
      addTearDown(last.dispose);
      unawaited(first.play());
      unawaited(last.play());

      for (final clip in firstLoadsFirst ? [first, last] : [last, first]) {
        clip.loadGate!.complete();
        await pumpEventQueue();
      }

      expect(first.value.isPlaying, isFalse);
      expect(last.value.isPlaying, isTrue);
    });
  }

  test('a pause that throws is reported, and the other clip starts', () async {
    final errors = <FlutterErrorDetails>[];
    final reportError = FlutterError.onError;
    addTearDown(() => FlutterError.onError = reportError);
    FlutterError.onError = errors.add;
    final broken = await _loaded(_BrokenPauseController());
    final next = await _loaded(FakePlaybackController());
    await broken.play();
    var calls = 0;
    next.addListener(() => calls++);

    await next.play();

    expect(next.value.isPlaying, isTrue);
    expect(calls, 1);
    expect(errors.map((details) => details.exception), [isStateError]);
    expect(broken.pause, throwsStateError);
    expect(errors, hasLength(1));
  });

  test('a clip disposed by the listener of the one it pauses ends '
      'quietly', () async {
    final playing = await _loaded(FakePlaybackController());
    final starting = await _loaded(FakePlaybackController());
    await playing.play();
    playing.addListener(starting.dispose);

    await starting.play();

    expect(starting.isDisposed, isTrue);
    expect(starting.value.isPlaying, isFalse);
  });

  test('a paused player that still reports its position does not take the turn '
      'back', () async {
    final slow = await _loaded(_SlowPauseController());
    final next = await _loaded(FakePlaybackController());
    await slow.play();
    await next.play();

    slow.value = slow.value.copyWith(position: const Duration(seconds: 3));

    expect(slow.commands, contains('pause'));
    expect(next.value.isPlaying, isTrue);
  });

  for (final (name, isOtherPlaying) in [
    ('another player that is mounted', true),
    ('its own mounted player alone', false),
  ]) {
    testWidgets('a play during a build, with $name, raises nothing and each '
        'button follows', (tester) async {
      final playing = await _loaded(FakePlaybackController());
      final started = await _loaded(FakePlaybackController());
      if (isOtherPlaying) await playing.play();
      final isOpen = ValueNotifier(false);
      addTearDown(isOpen.dispose);
      // The starter builds in a part of its own, as a page that opens does, so
      // the buttons are no children of what is building.
      await tester.pumpWidget(
        Column(
          children: [
            _button(playing),
            _button(started),
            ValueListenableBuilder(
              valueListenable: isOpen,
              builder: (context, open, _) => open
                  ? _Starter(() => unawaited(started.play()))
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );

      isOpen.value = true;
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.pump();

      expect(started.value.isPlaying, isTrue);
      expect(find.text('Pause'), findsOne);
      expect(find.text('Play'), findsOne);
      expect(playing.value.isPlaying, isFalse);
    });
  }

  testWidgets('a controller disposed in the build that played it is told of '
      'the end once, and of nothing after', (tester) async {
    final controller = FakePlaybackController();
    await controller.load();
    final told = <bool>[];
    controller.addListener(() => told.add(controller.isDisposed));

    await tester.pumpWidget(
      _Starter(() {
        unawaited(controller.play());
        controller.dispose();
      }),
    );
    await tester.pump();

    expect(told, [true]);
  });
}

/// Takes a pause, and goes on reporting that it plays, as an engine does
/// until it has stopped.
class _SlowPauseController extends FakePlaybackController {
  @override
  Future<void> pause() async => commands.add('pause');
}

class _BrokenPauseController extends FakePlaybackController {
  @override
  Future<void> pause() => throw StateError('The engine is gone.');
}
