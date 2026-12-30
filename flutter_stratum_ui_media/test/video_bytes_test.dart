@TestOn('vm')
library;

import 'dart:async';
import 'dart:io';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/src/video_bytes_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import 'fake_video.dart';
import 'fake_video_platform.dart';

// Plain tests: writing a file never finishes in a widget test's fake time.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeVideoPlatform engine;

  setUp(() => (engine: engine, session: _, lock: _) = installVideoFakes());

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 200));

  MediaSource bytes(String mimeType) =>
      MediaSource.bytes(Uint8List.fromList([1, 2, 3]), mimeType: mimeType);

  File written() => File.fromUri(Uri.parse(engine.source.uri!));

  for (final (mimeType, extension) in [
    ('video/mp4', '.mp4'),
    ('video/webm', '.webm'),
    ('video/quicktime', '.mov'),
    ('video/x-unknown', '.mp4'),
  ]) {
    test('$mimeType is written to a $extension file in the temporary folder, '
        'gone after dispose', () async {
      final controller = makeVideo(source: bytes(mimeType));
      await controller.load();

      expect(engine.source.sourceType, DataSourceType.file);
      final file = written();
      expect(file.path, endsWith(extension));
      expect(file.path, startsWith(Directory.systemTemp.path));
      expect(file.readAsBytesSync(), [1, 2, 3]);
      controller.dispose();
      await settle();
      expect(file.existsSync(), isFalse);
    });
  }

  test('each controller writes a file of its own', () async {
    final first = makeVideo(source: bytes('video/mp4'));
    final second = makeVideo(source: bytes('video/mp4'));

    await first.load();
    final one = written();
    await second.load();

    expect(written().path, isNot(one.path));
    first.dispose();
    await settle();
    expect(written().existsSync(), isTrue);
    second.dispose();
    await settle();
  });

  test('a failed load leaves no file, and a new one writes it again', () async {
    final controller = makeVideo(source: bytes('video/mp4'));
    engine.loadError = PlatformException(code: 'VideoError', message: 'bad');
    final errors = <Object>[];
    final report = FlutterError.onError;
    FlutterError.onError = (details) => errors.add(details.exception);

    await controller.load();
    final file = written();
    await settle();

    FlutterError.onError = report;
    expect(controller.value.phase, MediaPlaybackPhase.failed);
    expect(file.existsSync(), isFalse);

    engine.loadError = null;
    await controller.load();

    expect(written().existsSync(), isTrue);
    controller.dispose();
    await settle();
  });

  test('a dispose while the file is written leaves none', () async {
    final gate = Completer<void>();
    final written = Completer<String>();
    final controller = makeVideo(source: bytes('video/mp4'))
      ..writeBytes = (data, mimeType) async {
        final path = await createVideoAddress(data, mimeType);
        written.complete(path);
        await gate.future;
        return path;
      };

    final loading = controller.load();
    final file = File(await written.future);
    controller.dispose();
    gate.complete();
    await loading;
    await settle();

    expect(file.existsSync(), isFalse);
    expect(engine.created, 0);
  });

  test('a dispose before the file is written writes none', () async {
    final before = Directory.systemTemp
        .listSync()
        .where((e) => e.path.contains('stratum_video_'))
        .length;
    final controller = makeVideo(source: bytes('video/mp4'));

    final loading = controller.load();
    controller.dispose();
    await loading;
    await settle();

    expect(
      Directory.systemTemp.listSync().where(
        (e) => e.path.contains('stratum_video_'),
      ),
      hasLength(before),
    );
    expect(engine.created, 0);
  });

  test('the file goes again once the player is closed, for a system that holds '
      'an open file', () async {
    final closedAtDelete = <bool>[];
    final controller = makeVideo(source: bytes('video/mp4'))
      ..deleteBytes = (path) async {
        closedAtDelete.add(engine.disposedPlayers.isNotEmpty);
        await revokeVideoAddress(path);
      };
    await controller.load();

    controller.dispose();
    await settle();

    expect(closedAtDelete, [false, true]);
  });

  test('the file of a player that never opens is gone at once', () async {
    engine.createGate = Completer();
    final controller = makeVideo(source: bytes('video/mp4'));
    unawaited(controller.load());
    // Writing the file takes real time, more on a loaded machine.
    while (engine.creations.isEmpty) {
      await settle();
    }
    final file = written();

    controller.dispose();
    while (file.existsSync()) {
      await settle();
    }
  });
}
