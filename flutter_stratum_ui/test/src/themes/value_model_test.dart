@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_stratum_ui/src/themes/value_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

final _patterns = RegExp(r'^extension \w+Patterns\b', multiLine: true);

void main() {
  test('valueModel turns map and when off', () {
    expect(valueModel.map, same(FreezedMapOptions.none));
    expect(valueModel.when, same(FreezedWhenOptions.none));
  });

  test('no generated file under lib/src holds a map or when '
      'extension', () {
    final generated = [
      for (final entity in Directory('lib/src').listSync(recursive: true))
        if (entity is File && entity.path.endsWith('.freezed.dart')) entity,
    ];

    expect(generated, isNotEmpty);
    for (final file in generated) {
      expect(
        file.readAsStringSync(),
        isNot(matches(_patterns)),
        reason: file.path,
      );
    }
  });
}
