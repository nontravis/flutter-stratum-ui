import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final sources = Directory('lib/src')
      .listSync(recursive: true)
      .whereType<File>()
      .where((file) => file.path.endsWith('.dart'))
      .toList();

  Iterable<String> offenders(bool Function(String line) isViolation) sync* {
    for (final file in sources) {
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (isViolation(lines[i])) yield '${file.path}:${i + 1}';
      }
    }
  }

  test('lib/src has Dart files to scan', () {
    expect(sources, isNotEmpty);
  });

  test('no lib/src file imports the SDK Material library', () {
    final found = offenders(
      (line) => line.contains('package:flutter/material.dart'),
    );

    expect(found, isEmpty);
  });

  test('octo_image is imported only as show OctoImage', () {
    final found = offenders(
      (line) =>
          line.contains('package:octo_image/') &&
          !RegExp(r'''show\s+OctoImage\s*;''').hasMatch(line),
    );

    expect(found, isEmpty);
  });

  test('no lib/src file references an Octo set, placeholder, progress, or '
      'error widget', () {
    final pattern = RegExp(
      r'\bOcto(Set|Placeholder|ProgressIndicator|Error)\b',
    );

    final found = offenders(pattern.hasMatch);

    expect(found, isEmpty);
  });
}
