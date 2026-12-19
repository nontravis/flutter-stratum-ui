import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _enginePackage = 'package:fl_chart/';
const _engineFolder = 'lib/src/components/display/chart_graph/engine/';

void main() {
  test('pubspec holds the chart engine', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(
      pubspec,
      matches(RegExp(r'^  fl_chart: \^1\.3\.2$', multiLine: true)),
    );
  });

  test('only the engine folder imports the chart engine', () {
    final offenders = <String>[];
    final files = Directory('lib/src')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));

    for (final file in files) {
      final path = file.path.replaceAll(r'\', '/');
      if (path.startsWith(_engineFolder)) continue;
      if (file.readAsStringSync().contains(_enginePackage)) offenders.add(path);
    }

    expect(offenders, isEmpty);
  });
}
