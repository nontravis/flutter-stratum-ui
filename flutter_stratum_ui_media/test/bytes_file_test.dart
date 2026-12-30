@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_stratum_ui_media/src/temp_file.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_audio_platform.dart';

// Plain tests: writing a file never finishes in a widget test's fake time.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAudioPlatform engine;

  setUp(() => (engine: engine, session: _) = installFakes());

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 200));

  final source = MediaSource.bytes(
    Uint8List.fromList([1, 2, 3]),
    mimeType: 'audio/mpeg',
  );

  for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
    test('on $platform two players of the same bytes, opened at once, each '
        'write and delete a file of their own', () async {
      await onPlatform(platform, () async {
        final first = AudioFileController(source);
        final second = AudioFileController(source);
        final paths = <String>[];

        await first.load();
        paths.add(engine.source!);
        final third = AudioFileController(source);
        await Future.wait([second.load(), third.load()]);
        paths.add(engine.source!);

        expect(paths.toSet(), hasLength(2));
        expect(File(paths.first).readAsBytesSync(), [1, 2, 3]);
        first.dispose();
        await settle();
        expect(File(paths.first).existsSync(), isFalse);
        expect(File(paths.last).existsSync(), isTrue);
        second.dispose();
        third.dispose();
        await settle();
      });
    });
  }

  test('a file the system does not let go is no error', () async {
    final folder = Directory.systemTemp.createTempSync('stratum_bytes');
    final blocker = File('${folder.path}/file')..writeAsStringSync('');

    await expectLater(deleteTempFile('${blocker.path}/x/clip'), completes);

    folder.deleteSync(recursive: true);
  });
}
