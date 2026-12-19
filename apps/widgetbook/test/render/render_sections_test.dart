@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:stratum_ui_widgetbook/components.g.dart' show components;
import 'package:widgetbook/widgetbook.dart' show Component;

import 'render_cases.dart';

const _renderDir = 'test/render';
const _fileSuffix = '_test.dart';
final _sectionCall = RegExp(
  r'''renderSection\(renderedSections\[['"](\w+)['"]\]!,?\s*(?:part: (\d+),\s*parts: (\d+),?\s*)?\)''',
);

/// What one render file opens: a section key, and its part of a split.
class _Opens {
  const _Opens(this.key, this.part, this.parts);

  final String key;
  final int part;
  final int parts;
}

/// What each render file passes to `renderSection`, by file name.
Map<String, _Opens> _opensByFile() => {
  for (final file in Directory(_renderDir).listSync().whereType<File>())
    if (_sectionCall.firstMatch(file.readAsStringSync()) case final m?)
      p.basename(file.path): _Opens(
        m.group(1)!,
        int.parse(m.group(2) ?? '1'),
        int.parse(m.group(3) ?? '1'),
      ),
};

void main() {
  test('sections group the pages by the first segment of their path', () {
    Component page(String path, String name) =>
        Component(name: name, path: path, stories: []);
    final plain = page('Foundation', 'Colors');
    final nested = page('Foundation/Deep', 'Icons');
    final decorated = page('─── Form ────────────────/Inputs', 'Field');
    final fresh = page('Brand new', 'Page');

    expect(groupBySection([plain, nested, decorated, fresh]), {
      'foundation': [plain, nested],
      'form': [decorated],
      'brandnew': [fresh],
    });
  });

  test('every catalog component belongs to exactly one rendered section', () {
    final seen = <String>{};
    final duplicates = <String>[];
    for (final MapEntry(:key, :value) in renderedSections.entries) {
      for (final page in value) {
        if (!seen.add(page.fullPath)) {
          duplicates.add('${page.fullPath} (in $key)');
        }
      }
    }
    final missing = [
      for (final page in components)
        if (!seen.contains(page.fullPath)) page.fullPath,
    ];

    expect(duplicates, isEmpty, reason: 'pages in two sections');
    expect(missing, isEmpty, reason: 'pages in no section');
  });

  test('every rendered section has render files that open exactly it', () {
    final byFile = _opensByFile();
    final problems = <String>[];
    for (final MapEntry(:key, :value) in renderedSections.entries) {
      final files = {
        for (final MapEntry(key: name, value: opens) in byFile.entries)
          if (opens.key == key) name: opens,
      };
      final parts = files.values.map((o) => o.parts).toSet();
      if (parts.length != 1) {
        problems.add(
          '$key: ${files.isEmpty ? 'no render file' : 'mixed parts'}',
        );
        continue;
      }
      final count = parts.single;
      final expected = {
        for (var i = 1; i <= count; i++)
          count == 1 ? '$key$_fileSuffix' : '${key}_$i$_fileSuffix': i,
      };
      final actual = {for (final e in files.entries) e.key: e.value.part};
      if (!_sameMap(expected, actual)) {
        problems.add(
          '$key: files ${actual.keys.toList()..sort()}, want '
          '${expected.keys.toList()..sort()}',
        );
        continue;
      }
      final opened = [
        for (var i = 1; i <= count; i++)
          for (final page in count == 1 ? value : sectionPart(value, i, count))
            page.fullPath,
      ];
      final want = [for (final page in value) page.fullPath];
      if (!_sameMap(
        {
          for (final path in opened)
            path: opened.where((o) => o == path).length,
        },
        {for (final path in want) path: 1},
      )) {
        problems.add('$key: parts do not open each page exactly once');
      }
    }
    final unknown = [
      for (final MapEntry(:key, :value) in byFile.entries)
        if (!renderedSections.containsKey(value.key)) '$key (key ${value.key})',
    ];

    expect(problems, isEmpty, reason: 'sections whose render files are wrong');
    expect(unknown, isEmpty, reason: 'render files for a key the map lacks');
  });
}

bool _sameMap<K, V>(Map<K, V> a, Map<K, V> b) =>
    a.length == b.length && a.entries.every((e) => b[e.key] == e.value);
