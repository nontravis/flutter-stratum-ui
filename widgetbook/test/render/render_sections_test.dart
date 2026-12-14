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
final _sectionKey = RegExp(
  r'''renderSection\(renderedSections\[['"](\w+)['"]\]''',
);

/// The section key each render file passes to `renderSection`, by file name.
Map<String, String> _renderedKeysByFile() => {
  for (final file in Directory(_renderDir).listSync().whereType<File>())
    if (_sectionKey.firstMatch(file.readAsStringSync()) case final match?)
      p.basename(file.path): match.group(1)!,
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

  test('every rendered section has a render file that opens exactly it', () {
    final byFile = _renderedKeysByFile();
    final expected = {
      for (final key in renderedSections.keys) '$key$_fileSuffix': key,
    };

    final unrendered = [
      for (final MapEntry(:key, :value) in expected.entries)
        if (byFile[key] != value) '$key (opens ${byFile[key] ?? 'nothing'})',
    ];
    final unknown = [
      for (final MapEntry(:key, :value) in byFile.entries)
        if (!expected.containsKey(key)) '$key (key $value)',
    ];

    expect(
      unrendered,
      isEmpty,
      reason: 'sections with no matching render file',
    );
    expect(unknown, isEmpty, reason: 'render files for a key the map lacks');
  });
}
