// Proves, in code, on a real engine of every target, that the file controllers
// of the opt-in package and the players on them play the app's two assets:
//
// - the clip and the tone each load, move on from a press on the player's own
//   play button, seek, and end;
// - full screen and back leaves a playing clip where it was, and on Android and
//   iOS a wide clip turns the window to landscape and back;
// - two players leave one playing, and the engine of the other one stands
//   still.
//
// Code cannot judge whether sound or picture reaches the person; the loaded
// length, the picture's size, and a position that moves on stand for them.
//
//   flutter test integration_test/control/media_player_test.dart -d <device>
//   tools/e2e/round --target chrome    (from the repository root)
//
// A web run roots its imports at the target's own folder, so `flutter drive`
// does not compile this file alone: the round writes an entry above it.

import 'dart:async';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:stratum_ui_test_app/fixtures/control/media_player.dart';

import '../common/support/pump_until.dart';

/// The length of the clip and of the tone.
const _length = Duration(seconds: 10);

/// How far a loaded length may lie from [_length]: an mp3 states it by its
/// frames.
const _lengthSlack = Duration(milliseconds: 200);

/// How long an engine may take to answer a command.
const _answerBudget = Duration(seconds: 60);

/// Fails by name when the engine never answers [command].
Future<void> _answered(Future<void> command, String name) => command.timeout(
  _answerBudget,
  onTimeout: () => fail('the engine never answered $name'),
);

/// [asset] as a source every target can seek in. Flutter's own web server
/// answers no range request, so a browser cannot seek an asset it serves; in
/// memory it can.
Future<MediaSource> _seekable(MediaSource asset, String mimeType) async {
  if (!kIsWeb) return asset;
  final data = await rootBundle.load((asset as MediaAssetSource).name);
  return MediaSource.bytes(data.buffer.asUint8List(), mimeType: mimeType);
}

Widget _app(StratumThemeController theme, Widget child) => MaterialApp(
  builder: (context, navigator) => StratumThemeApplication.controlled(
    controller: theme,
    themeMode: ThemeMode.light,
    child: HitOnlyRegion(child: navigator!),
  ),
  // A small window holds two players only by scrolling.
  home: Material(
    child: Center(child: SingleChildScrollView(child: child)),
  ),
);

Future<void> _pumpPlayers(WidgetTester tester, Widget child) async {
  final theme = await StratumThemeController.preload(
    googleFontsTimeout: Duration.zero,
  );
  addTearDown(theme.dispose);
  await tester.pumpWidget(_app(theme, child));
}

/// The play button: `Play` in a bar, and `Play, <player>` in the middle of a
/// video before its first play.
final _playButton = find.bySemanticsLabel(RegExp(r'^Play(, |$)'));

/// Presses the player's play button, and proves that the clip then moves on,
/// takes a seek, and ends.
///
/// It collects what [controller] reports through a listener, never reads it
/// between two pumps: on a loaded machine one pump can take longer than the
/// whole clip.
Future<void> _playToTheEnd(
  WidgetTester tester,
  MediaPlaybackController controller,
) async {
  MediaPlaybackValue value() => controller.value;
  final playing = <Duration>[];
  void record() {
    if (value().isPlaying) playing.add(value().position);
  }

  controller.addListener(record);
  await tester.tap(_playButton.first);
  expect(
    await pumpUntil(
      tester,
      () => playing.any((at) => at > const Duration(seconds: 1)),
    ),
    isTrue,
    reason: 'never moved on: ${value()}',
  );

  // Paused for the seek, so that a clip that already ran out plays on from
  // there too.
  await _answered(controller.pause(), 'pause');
  await _answered(controller.seek(const Duration(seconds: 8)), 'seek');
  playing.clear();
  unawaited(controller.play());
  expect(
    await pumpUntil(tester, () => value().isEnded),
    isTrue,
    reason: 'never ended after the seek: ${value()}',
  );
  // An engine the seek did not reach would report an earlier place. An audio
  // engine may report zero just before its end.
  expect(
    playing,
    everyElement(anyOf(Duration.zero, greaterThan(const Duration(seconds: 7)))),
  );
  expect(value().isPlaying, isFalse);
  // At an end the position stays there, or is back at zero.
  expect(
    value().position,
    anyOf(Duration.zero, greaterThanOrEqualTo(const Duration(seconds: 8))),
  );
  expect(value().phase, MediaPlaybackPhase.ready);
  controller.removeListener(record);

  // A seek to the very end while it plays ends the clip too. A quarter of the
  // speed, so that it still plays when the seek comes.
  await _answered(controller.setSpeed(0.25), 'setSpeed');
  unawaited(controller.play());
  expect(
    await pumpUntil(
      tester,
      () => value().isPlaying && value().position > Duration.zero,
    ),
    isTrue,
    reason: 'never played again: ${value()}',
  );
  await _answered(controller.seek(value().duration!), 'seek to the end');
  expect(
    await pumpUntil(tester, () => value().isEnded),
    isTrue,
    reason: 'never ended after a seek to the end: ${value()}',
  );
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the clip loads, moves on, seeks, and ends on the real engine', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final video = VideoFileController(
      await _seekable(mediaPlayerFixtureClip, 'video/mp4'),
    );
    addTearDown(video.dispose);
    await _pumpPlayers(
      tester,
      StratumVideoPlayer(
        controller: video,
        semanticLabel: mediaPlayerFixtureVideoLabel,
        ratio: StratumMediaRatio.r16x9,
      ),
    );
    expect(video.value.phase, MediaPlaybackPhase.idle);

    await _answered(video.load(), 'load');
    await tester.pump();
    expect(video.value.phase, MediaPlaybackPhase.ready, reason: '$video');
    expect(video.pictureSize, const Size(640, 360));
    expect(
      (video.value.duration! - _length).abs(),
      lessThan(_lengthSlack),
      reason: '${video.value.duration}',
    );

    await _playToTheEnd(tester, video);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('the tone loads, moves on, seeks, and ends on the real engine', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final audio = AudioFileController(
      await _seekable(mediaPlayerFixtureTone, 'audio/mpeg'),
    );
    addTearDown(audio.dispose);
    await _pumpPlayers(
      tester,
      StratumInlineAudioPlayer(
        controller: audio,
        semanticLabel: mediaPlayerFixtureInlineLabel,
      ),
    );
    expect(audio.value.phase, MediaPlaybackPhase.idle);

    await _answered(audio.load(), 'load');
    await tester.pump();
    expect(audio.value.phase, MediaPlaybackPhase.ready, reason: '$audio');
    expect(
      (audio.value.duration! - _length).abs(),
      lessThan(_lengthSlack),
      reason: '${audio.value.duration}',
    );

    await _playToTheEnd(tester, audio);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('full screen and back keeps the place of a playing clip', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final video = VideoFileController(
      await _seekable(mediaPlayerFixtureClip, 'video/mp4'),
    );
    addTearDown(video.dispose);
    await _pumpPlayers(
      tester,
      StratumVideoPlayer(
        controller: video,
        semanticLabel: mediaPlayerFixtureVideoLabel,
        ratio: StratumMediaRatio.r16x9,
      ),
    );
    final turns =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    bool isLandscape() => tester.view.physicalSize.aspectRatio > 1;
    final startsLandscape = isLandscape();

    // A quarter of the speed, so that the clip outlasts both fades and turns.
    await _answered(video.setSpeed(0.25), 'setSpeed');
    final positions = <Duration>[];
    video.addListener(() => positions.add(video.value.position));
    await tester.tap(_playButton.first);
    expect(
      await pumpUntil(
        tester,
        () => video.value.position > const Duration(seconds: 1),
      ),
      isTrue,
      reason: 'never moved on: ${video.value}',
    );

    // By its semantics action, which a hidden bar keeps.
    Future<void> press(String name, bool Function() until) async {
      tester.semantics.tap(find.semantics.byLabel(name));
      expect(
        await pumpUntil(tester, until),
        isTrue,
        reason: '"$name" did not get there: ${tester.view.physicalSize}',
      );
    }

    final before = video.value.position;
    positions.clear();
    await press(
      'Full screen',
      () =>
          find.semantics.byLabel('Exit full screen').evaluate().isNotEmpty &&
          (!turns || isLandscape()),
    );
    await press(
      'Exit full screen',
      () =>
          find.semantics.byLabel('Exit full screen').evaluate().isEmpty &&
          isLandscape() == startsLandscape,
    );
    await tester.pump(const Duration(seconds: 1));

    expect(video.value.isPlaying, isTrue, reason: '${video.value}');
    expect(video.value.position, greaterThan(before));
    // No report goes back, or leaps, across the way in and out.
    var at = before;
    for (final next in positions) {
      expect(
        (next - at).inMilliseconds,
        inInclusiveRange(0, 1000),
        reason: 'from $at to $next in $positions',
      );
      at = next;
    }
    await _answered(video.pause(), 'pause');
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('a second player that starts leaves one playing', (tester) async {
    final video = VideoFileController(mediaPlayerFixtureClip);
    addTearDown(video.dispose);
    final audio = AudioFileController(mediaPlayerFixtureTone);
    addTearDown(audio.dispose);
    await _pumpPlayers(
      tester,
      Column(
        children: [
          StratumVideoPlayer(
            controller: video,
            semanticLabel: mediaPlayerFixtureVideoLabel,
            ratio: StratumMediaRatio.r16x9,
          ),
          StratumFloatedAudioPlayer(
            controller: audio,
            semanticLabel: mediaPlayerFixtureFloatedLabel,
          ),
        ],
      ),
    );

    Future<void> playOn(MediaPlaybackController controller) async {
      final from = controller.value.position;
      await _answered(controller.play(), 'play');
      expect(
        await pumpUntil(
          tester,
          () =>
              controller.value.position >
              from + const Duration(milliseconds: 500),
        ),
        isTrue,
        reason: 'never moved on: ${controller.value}',
      );
    }

    await playOn(audio);
    await playOn(video);
    expect(audio.value.isPlaying, isFalse);
    expect(video.value.isPlaying, isTrue);

    // An engine that went on would answer the next play 2 s further along.
    final held = audio.value.position;
    await tester.pump(const Duration(seconds: 2));
    await _answered(audio.play(), 'play');
    expect(video.value.isPlaying, isFalse);
    expect(audio.value.isPlaying, isTrue);
    expect(
      await pumpUntil(tester, () => audio.value.position != held),
      isTrue,
      reason: 'never moved on: ${audio.value}',
    );
    expect(audio.value.position - held, lessThan(const Duration(seconds: 1)));
    await _answered(audio.pause(), 'pause');
    expect(tester.takeException(), isNull);
  });
}
