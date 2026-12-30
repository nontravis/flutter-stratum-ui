import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/media_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_caption_track.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_playback_controller.dart';

const _english = MediaCaptionTrack(
  label: 'English',
  language: Locale('en'),
  cues: [],
);
const _thai = MediaCaptionTrack(label: 'ไทย', language: Locale('th'), cues: []);

FakePlaybackController _controller({
  MediaCaptionTrack? captionTrack,
  ValueChanged<MediaCaptionTrack?>? onCaptionChanged,
}) {
  final controller = FakePlaybackController(
    captionTrack: captionTrack,
    onCaptionChanged: onCaptionChanged,
  );
  addTearDown(controller.dispose);
  return controller;
}

void main() {
  test('a new controller is idle and has opened nothing', () {
    final controller = _controller();

    expect(controller.value, const MediaPlaybackValue());
    expect(controller.value.phase, MediaPlaybackPhase.idle);
    expect(controller.openCount, 0);
  });

  test('the first play loads, then plays', () async {
    final controller = _controller();
    final seen = <(MediaPlaybackPhase, bool)>[];
    controller.addListener(() {
      seen.add((controller.value.phase, controller.value.isPlaying));
    });

    await controller.play();

    expect(controller.openCount, 1);
    expect(seen, [
      (MediaPlaybackPhase.loading, true),
      (MediaPlaybackPhase.ready, true),
    ]);
  });

  test('a pause during a load cancels the play that waits for it', () async {
    final controller = _controller()..loadGate = Completer<void>();
    final playing = controller.play();

    await controller.pause();
    controller.loadGate!.complete();
    await playing;

    expect(controller.value.phase, MediaPlaybackPhase.ready);
    expect(controller.value.isPlaying, isFalse);
  });

  test('a refused play ends ready and not playing', () async {
    final controller = _controller()..refusesPlay = true;

    await controller.play();

    expect(controller.value.phase, MediaPlaybackPhase.ready);
    expect(controller.value.isPlaying, isFalse);
  });

  test('a clip that failed or ended cannot be playing', () {
    final controller = _controller();

    for (final impossible in const [
      MediaPlaybackValue(isPlaying: true, isEnded: true),
      MediaPlaybackValue(isPlaying: true, phase: MediaPlaybackPhase.failed),
    ]) {
      expect(() => controller.value = impossible, throwsAssertionError);
    }
  });

  test('a load after a failure tries again', () async {
    final controller = _controller()
      ..nextLoadFailure = const MediaPlaybackFailure(canRetry: true);

    await controller.load();
    expect(controller.value.phase, MediaPlaybackPhase.failed);

    await controller.load();
    expect(controller.openCount, 2);
    expect(controller.value.phase, MediaPlaybackPhase.ready);
    expect(controller.value.failure, isNull);
  });

  test('a caption change reaches the callback once, and the same track again '
      'does not', () {
    final changes = <MediaCaptionTrack?>[];
    final controller = _controller(onCaptionChanged: changes.add)
      ..setCaption(_english)
      ..setCaption(_english);

    expect(controller.value.captionTrack, _english);
    expect(changes, [_english]);

    controller
      ..setCaption(_thai)
      ..setCaption(null)
      ..setCaption(null);

    expect(controller.value.captionTrack, isNull);
    expect(changes, [_english, _thai, null]);
  });

  test('it remembers that a play was asked, past a pause', () async {
    final controller = _controller();
    await controller.load();
    expect(controller.wasPlayAsked, isFalse);

    await controller.play();
    await controller.pause();

    expect(controller.wasPlayAsked, isTrue);
  });

  test('a clip has played once it moves past its start or ends, not at a '
      'play that stays there', () async {
    final controller = _controller();
    await controller.play();
    await controller.pause();
    expect(controller.hasPlayed, isFalse);

    await controller.seek(const Duration(seconds: 1));
    await controller.seek(Duration.zero);
    await controller.load();

    expect(controller.hasPlayed, isTrue);
  });

  test('it remembers the caption track that was on last', () {
    final controller = _controller(captionTrack: _english)..setCaption(null);
    expect(controller.lastCaptionTrack, _english);

    controller
      ..setCaption(_thai)
      ..setCaption(null);

    expect(controller.lastCaptionTrack, _thai);
    expect(_controller().lastCaptionTrack, isNull);
  });

  test('a value the engine sets keeps the caption choice', () {
    final changes = <MediaCaptionTrack?>[];
    final controller = _controller(
      captionTrack: _english,
      onCaptionChanged: changes.add,
    )..value = const MediaPlaybackValue(phase: MediaPlaybackPhase.ready);

    expect(controller.value.phase, MediaPlaybackPhase.ready);
    expect(controller.value.captionTrack, _english);

    controller.value = const MediaPlaybackValue(captionTrack: _thai);

    expect(controller.value.captionTrack, _english);
    expect(changes, isEmpty);
  });

  test('captions start off, or on the track the app named', () {
    final changes = <MediaCaptionTrack?>[];

    expect(_controller().value.captionTrack, isNull);
    expect(
      _controller(
        captionTrack: _thai,
        onCaptionChanged: changes.add,
      ).value.captionTrack,
      _thai,
    );
    expect(changes, isEmpty);
  });

  test('a value equal to the last one tells nobody', () {
    var calls = 0;

    _controller()
      ..addListener(() => calls++)
      ..value = const MediaPlaybackValue(isBuffering: true)
      ..value = const MediaPlaybackValue(isBuffering: true);

    expect(calls, 1);
  });

  test('a disposed controller tells its listeners once', () {
    final seen = <bool>[];
    final controller = _controller();
    controller
      ..addListener(() => seen.add(controller.isDisposed))
      ..dispose();

    expect(seen, [true]);
  });

  test('a disposed controller no longer says it plays', () async {
    final controller = _controller();
    await controller.play();
    controller.value = controller.value.copyWith(isBuffering: true);

    controller.dispose();

    expect(controller.value.isPlaying, isFalse);
    expect(controller.value.isBuffering, isFalse);
  });

  test('a listener that disposes the controller gets one Flutter error', () {
    final errors = <String>[];
    final reportError = FlutterError.onError;
    addTearDown(() => FlutterError.onError = reportError);
    FlutterError.onError = (details) {
      errors.add(details.exceptionAsString());
    };
    final controller = _controller();
    var calls = 0;

    controller
      ..addListener(() {
        // The limit ends the recursion this test guards against.
        if (calls++ < 10) controller.dispose();
      })
      ..value = const MediaPlaybackValue(isEnded: true);

    expect(calls, 2);
    expect(errors, [contains('during the call to "notifyListeners()"')]);
  });

  testWidgets('a page that disposes its controller as it goes tells a '
      'listener outside it at the end of the frame', (tester) async {
    final controller = FakePlaybackController();
    final other = _controller();
    await controller.play();
    var calls = 0;
    controller.addListener(() => calls++);

    Widget app({required bool hasPage}) {
      return Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            ValueListenableBuilder(
              valueListenable: controller,
              builder: (_, _, _) {
                return Text(controller.isDisposed ? 'gone' : 'here');
              },
            ),
            if (hasPage) _Page(controller, onDisposed: other.play),
          ],
        ),
      );
    }

    await tester.pumpWidget(app(hasPage: true));
    final page = tester.state<_PageState>(find.byType(_Page));
    await tester.pumpWidget(app(hasPage: false));

    expect(tester.takeException(), isNull);
    expect(page.sawDisposed, isTrue);
    expect(controller.commands, ['play']);
    expect(calls, 1);

    await tester.pump();

    expect(find.text('gone'), findsOneWidget);
    expect(() => controller.addListener(() {}), throwsFlutterError);
  });

  test('what an engine reports after the dispose changes nothing', () async {
    final changes = <MediaCaptionTrack?>[];
    final controller = _controller(onCaptionChanged: changes.add);
    final loading = controller.load();
    controller.dispose();

    await loading;
    controller.setCaption(_english);

    expect(controller.value.phase, MediaPlaybackPhase.loading);
    expect(controller.value.captionTrack, isNull);
    expect(changes, isEmpty);
  });
}

/// Owns [controller], and disposes of it twice as it leaves the tree.
class _Page extends StatefulWidget {
  const new(this.controller, {required this.onDisposed});

  final MediaPlaybackController controller;
  final VoidCallback onDisposed;

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  bool sawDisposed = false;

  @override
  void dispose() {
    widget.controller
      ..dispose()
      ..dispose();
    sawDisposed = widget.controller.isDisposed;
    widget.onDisposed();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
