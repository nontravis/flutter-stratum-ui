import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _enginePackage = 'package:gpt_markdown/';
const _engineFolder = 'lib/src/components/control/chat/markdown/';

void main() {
  test('pubspec holds the markdown renderer', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(
      pubspec,
      matches(RegExp(r'^  gpt_markdown: \^1\.4\.2$', multiLine: true)),
    );
  });

  test('only the markdown folder imports the markdown renderer', () {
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
