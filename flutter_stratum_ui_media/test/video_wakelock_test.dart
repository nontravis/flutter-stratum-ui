import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'fake_audio_platform.dart';
import 'fake_video.dart';
import 'fake_video_platform.dart';

void main() {
  late FakeVideoPlatform engine;
  late FakeWakelock lock;

  setUp(() => (engine: engine, session: _, lock: lock) = installVideoFakes());

  for (final (platform, isWeb) in [
    (TargetPlatform.android, false),
    (TargetPlatform.macOS, true),
  ]) {
    final name = isWeb ? 'the web' : '$platform';

    testWidgets('on $name the screen stays on from a play to a pause', (
      tester,
    ) async {
      await onPlatform(platform, () async {
        final controller = makeVideo(isWeb: isWeb);
        await controller.load();
        expect(lock.switches, isEmpty);

        await controller.play();
        await tester.pump();
        expect(lock.switches, [true]);

        await controller.pause();
        expect(lock.switches, [true, false]);
        await endVideo(tester, controller);
      });
    });

    for (final (ending, happen)
        in <(String, void Function(VideoFileController))>[
          ('the end', (_) => engine.emit(VideoEventType.completed)),
          (
            'a failure',
            (_) => engine.fail(PlatformException(code: 'e', message: 'bad')),
          ),
          ('a dispose', (c) => c.dispose()),
        ]) {
      testWidgets('on $name it lets go at $ending', (tester) async {
        await onPlatform(platform, () async {
          final controller = await playingVideo(tester, isWeb: isWeb);

          happen(controller);
          await tester.pump();

          expect(lock.switches, [true, false]);
          tester.takeException();
          await endVideo(tester, controller);
        });
      });
    }
  }

  testWidgets('two playing videos and one pause keep it on', (tester) async {
    final first = await playingVideo(tester, pausesOthers: false);
    final second = await playingVideo(tester, pausesOthers: false);

    await first.pause();

    expect(lock.isOn, isTrue);
    await second.pause();
    expect(lock.switches, [true, false]);
    await endVideo(tester, first, second);
  });

  testWidgets('a turn that passes to another video keeps it on with no gap', (
    tester,
  ) async {
    final first = await playingVideo(tester);
    final second = await playingVideo(tester);

    expect(lock.switches, [true]);
    await endVideo(tester, first, second);
  });

  for (final platform in [
    TargetPlatform.iOS,
    TargetPlatform.macOS,
    TargetPlatform.windows,
  ]) {
    testWidgets('on $platform it asks for nothing, as the engine does it', (
      tester,
    ) async {
      await onPlatform(platform, () async {
        final controller = await playingVideo(tester);
        await controller.pause();
        await endVideo(tester, controller);

        expect(lock.switches, isEmpty);
      });
    });
  }
}
