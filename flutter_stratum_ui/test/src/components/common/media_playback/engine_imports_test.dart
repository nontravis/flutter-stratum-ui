@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The media engines, each with its platform packages, and the opt-in package
/// that holds them.
const _engines =
    r'(?:(?:audioplayers|video_player|wakelock_plus)\w*'
    '|flutter_stratum_ui_media)';

final _engineUri = RegExp('package:$_engines/');
final _engineDependency = RegExp('^ +$_engines:', multiLine: true);

void main() {
  test('no file under lib names a media engine', () {
    final files = [
      for (final entity in Directory('lib').listSync(recursive: true))
        if (entity is File && entity.path.endsWith('.dart')) entity,
    ];

    expect(files, isNotEmpty);
    expect([
      for (final file in files)
        if (_engineUri.hasMatch(file.readAsStringSync())) file.path,
    ], isEmpty);
  });

  test('pubspec.yaml depends on no media engine', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(
      _engineDependency.allMatches(pubspec).map((match) => match.group(0)),
      isEmpty,
    );
  });
}
