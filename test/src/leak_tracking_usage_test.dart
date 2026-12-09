@Tags(['guard'])
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const String _helper = 'test/src/leak_tracking.dart';

// Split so that this file does not match itself.
const String _bareCall =
    'LeakTesting'
    '.enable(';

void main() {
  test('no test file but the leak tracking helper enables leak testing', () {
    final offenders = <String>[];
    for (final entity in Directory('test').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      if (entity.path == _helper) continue;
      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        final line = lines[i].trimLeft();
        if (!line.startsWith('//') && line.contains(_bareCall)) {
          offenders.add('${entity.path}:${i + 1}');
        }
      }
    }

    expect(offenders, isEmpty);
  });
}
