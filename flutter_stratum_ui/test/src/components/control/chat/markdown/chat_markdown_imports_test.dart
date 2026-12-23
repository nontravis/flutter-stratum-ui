import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pubspec holds the markdown renderer', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(
      pubspec,
      matches(RegExp(r'^  gpt_markdown: \^1\.4\.2$', multiLine: true)),
    );
  });
}
