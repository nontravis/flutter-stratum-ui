import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('pubspec holds the chart engine', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(
      pubspec,
      matches(RegExp(r'^  fl_chart: \^1\.3\.2$', multiLine: true)),
    );
  });
}
