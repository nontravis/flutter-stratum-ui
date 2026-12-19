import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _chatPackageImport = RegExp(
  r'''(?:import|export)\s+['"]package:(flutter_chat_ui|flutter_chat_core)/''',
);
final _caret = RegExp(r'^\^\d+\.\d+\.\d+$');

/// The engine's network and disk image path: its cache and a user's image
/// source read any non-URL string as a local file and keep every source for
/// good.
final _engineImagePath = RegExp(
  r'\bCachedNetworkImage\b|CrossCache|imageSource',
);
final _engineAvatar = RegExp(r'\bAvatar\b');

/// The Dart files under [folder] that hold code matching [pattern], outside
/// their comment lines.
List<String> _filesWithCode(String folder, RegExp pattern) => [
  for (final entity in Directory(folder).listSync(recursive: true))
    if (entity is File && entity.path.endsWith('.dart'))
      if (entity
          .readAsLinesSync()
          .where((line) => !line.trimLeft().startsWith('//'))
          .any(pattern.hasMatch))
        entity.path,
];

void main() {
  test('pubspec.yaml holds the caret version of both chat packages', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final name in ['flutter_chat_ui', 'flutter_chat_core']) {
      final match = RegExp(
        '^  $name: (.+)\$',
        multiLine: true,
      ).firstMatch(pubspec);
      expect(match, isNotNull, reason: '$name missing from pubspec.yaml');
      expect(_caret.hasMatch(match!.group(1)!.trim()), isTrue, reason: name);
    }
  });

  test(
    'only the chat view folder imports or exports the chat engine packages',
    () {
      const allowed = 'lib/src/components/control/chat/view/';
      final offenders = [
        for (final entity in Directory('lib').listSync(recursive: true))
          if (entity is File && entity.path.endsWith('.dart'))
            if (!entity.path.startsWith(allowed) &&
                _chatPackageImport.hasMatch(entity.readAsStringSync()))
              entity.path,
      ];
      expect(offenders, isEmpty);
    },
  );

  test('no code under lib reaches the engine image cache or a user image '
      'source', () {
    expect(_filesWithCode('lib', _engineImagePath), isEmpty);
  });

  test('the chat view folder never draws the engine avatar', () {
    expect(
      _filesWithCode('lib/src/components/control/chat/view', _engineAvatar),
      isEmpty,
    );
  });
}
