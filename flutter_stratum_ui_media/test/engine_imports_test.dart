@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'engine_imports.dart';

const _engine = 'package:video_player/video_player.dart';
const _other = 'lib/src/video_adapter.dart';

void main() {
  test('the engine file with a show list is fine', () {
    expect(
      engineImportProblems({
        videoEngineFile: "import '$_engine' show VideoPlayerController;",
      }),
      isEmpty,
    );
  });

  test('the engine file with no show is named', () {
    expect(engineImportProblems({videoEngineFile: "import '$_engine';"}), [
      contains(videoEngineFile),
    ]);
  });

  test('another file that imports the engine is named, a show list or not', () {
    expect(
      engineImportProblems({
        _other: "import '$_engine' show VideoPlayer;",
        'lib/barrel.dart': "export '$_engine';",
      }),
      [contains(_other), contains('lib/barrel.dart')],
    );
  });

  test('an import over several lines is read whole', () {
    expect(
      engineImportProblems({
        videoEngineFile:
            "import '$_engine'\n    show\n        VideoPlayerController;",
      }),
      isEmpty,
    );
    expect(
      engineImportProblems({
        _other: "import 'stub.dart'\n    if (dart.library.io) '$_engine';",
      }),
      [contains(_other)],
    );
  });

  test('a semicolon or a show inside a comment does not count', () {
    expect(
      engineImportProblems({
        _other:
            "import 'stub.dart' // the default; the engine follows\n"
            "    if (dart.library.io) '$_engine';",
        videoEngineFile: "import '$_engine' /* no show list yet */;",
      }),
      [contains(_other), contains(videoEngineFile)],
    );
  });

  test('a slash pair inside a string starts no comment', () {
    expect(
      engineImportProblems({
        _other:
            "import 'https://a.test/stub.dart'\n"
            "    if (dart.library.io) '$_engine';",
      }),
      [contains(_other)],
    );
  });

  test('an SDK Material import is named in any file', () {
    expect(
      engineImportProblems({
        videoEngineFile: "import 'package:flutter/material.dart' show Theme;",
        _other: 'export "package:flutter/cupertino.dart";',
      }),
      [contains(videoEngineFile), contains(_other)],
    );
  });

  test('no public member of an exported class names an engine type', () {
    final member = RegExp(
      '^  (?:static |final |late )*(?:Future<)?Audio(?:Cache|Player|Context)'
      r'>?\??\s+(?:get\s+)?(?!_)\w+',
      multiLine: true,
    );
    final source = File('lib/src/audio_file_controller.dart')
        .readAsStringSync();

    expect([for (final match in member.allMatches(source)) match[0]], isEmpty);
  });

  test('the package keeps each of these rules', () {
    final sources = {
      for (final entity in Directory('lib').listSync(recursive: true))
        if (entity is File && entity.path.endsWith('.dart'))
          entity.path.replaceAll(r'\', '/'): entity.readAsStringSync(),
    };

    // A run started outside the package would read another `lib/` and pass.
    expect(sources.keys, contains('lib/flutter_stratum_ui_media.dart'));
    expect(engineImportProblems(sources), isEmpty);
  });
}
