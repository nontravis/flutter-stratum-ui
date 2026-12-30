import 'dart:async';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/src/video_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'fake_video.dart';
import 'fake_video_platform.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeVideoPlatform platform;

  setUp(() => platform = installVideoFakes().engine);

  VideoEngine open() => VideoEngine(
    MediaSource.network(Uri.parse('https://a.test/clip.mp4')),
    address: null,
    isWeb: false,
    mixesWithOthers: false,
  );

  test('a position answered after the dispose changes nothing', () async {
    final engine = open();
    await engine.initialize();
    platform
      ..position = platform.length + const Duration(seconds: 1)
      ..positionGate = Completer<void>();

    final read = engine.readPosition();
    await engine.dispose();
    platform.positionGate!.complete();

    await expectLater(read, completes);
  });

  test('the shortest clip above an overflowed length keeps its own', () async {
    platform.length = const Duration(milliseconds: 2);
    final engine = open();

    await engine.initialize();

    expect(engine.hasLength, isTrue);
    expect(engine.duration, platform.length);
    await engine.dispose();
  });

  test('a position read before the load states no length', () async {
    final engine = open();

    await engine.readPosition();

    expect(engine.duration, Duration.zero);
    await engine.dispose();
  });

  // A longer length would keep the next play from starting the clip over.
  test('a position read after the end leaves the length', () async {
    final engine = open();
    await engine.initialize();
    platform.emit(VideoEventType.completed);
    await pumpEventQueue();

    await engine.readPosition();

    expect(engine.duration, platform.length);
    await engine.dispose();
  });
}
