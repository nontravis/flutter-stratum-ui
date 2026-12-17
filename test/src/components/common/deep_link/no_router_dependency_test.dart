@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

const _routerPackage = 'go_router';
const _keeperFile = 'route_link_keeper.dart';
const _keeperDir = 'lib/src/components/common/deep_link';
const _packagePrefix = 'package:flutter_stratum_ui/';
const _entryPoints = ['lib/flutter_stratum_ui.dart', 'lib/src/src.dart'];
const _routerTypes = ['GoRouter', 'GoRoute', 'RouterConfig'];

final _exportLine = RegExp(
  r'''^[ \t]*export[ \t]+(['"])(.+?)\1''',
  multiLine: true,
);

/// The `lib/` files reachable from [entries] through `export` lines.
Set<String> _exportedFiles(List<String> entries) {
  final seen = <String>{};
  final pending = [...entries];
  while (pending.isNotEmpty) {
    final path = pending.removeLast();
    if (!seen.add(path)) continue;
    final source = File(path).readAsStringSync();
    for (final match in _exportLine.allMatches(source)) {
      final uri = match.group(2)!;
      if (uri.startsWith(_packagePrefix)) {
        pending.add('lib/${uri.substring(_packagePrefix.length)}');
      } else if (!uri.contains(':')) {
        pending.add(p.normalize(p.join(p.dirname(path), uri)));
      }
    }
  }
  return seen;
}

void main() {
  test('the package depends on no router and exports no link keeper', () {
    final pubspec = loadYaml(File('pubspec.yaml').readAsStringSync()) as Map;
    final dependencies = pubspec['dependencies'] as Map;
    expect(dependencies.containsKey(_routerPackage), isFalse);

    final exported = _exportedFiles(_entryPoints);
    expect(exported.map(p.basename), isNot(contains(_keeperFile)));

    final keeperSources = Directory(_keeperDir)
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'));
    for (final file in keeperSources) {
      final source = file.readAsStringSync();
      for (final type in _routerTypes) {
        expect(source, isNot(contains(type)), reason: file.path);
      }
    }
  });
}
