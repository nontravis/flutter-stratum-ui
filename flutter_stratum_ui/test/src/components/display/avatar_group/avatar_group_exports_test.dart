@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

final _exportOfOverflowButton = RegExp(
  r'''^export\s+['"][^'"]*avatar_overflow_button\.dart['"]''',
  multiLine: true,
);

void main() {
  test('no package barrel exports the overflow button', () {
    final exporters = [
      for (final entity in Directory('lib').listSync(recursive: true))
        if (entity is File && entity.path.endsWith('.dart'))
          if (entity.readAsStringSync() case final source
              when source.contains(RegExp(r'^export\s', multiLine: true)))
            (entity.path, source),
    ];
    expect(exporters, isNotEmpty);
    for (final (path, source) in exporters) {
      expect(source, isNot(matches(_exportOfOverflowButton)), reason: path);
    }
    expect(
      File('lib/src/components/display/display.dart').readAsStringSync(),
      contains("export 'avatar_group/avatar_group.dart';"),
    );
  });
}
