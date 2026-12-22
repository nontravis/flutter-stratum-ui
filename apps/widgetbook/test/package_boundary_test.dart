import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

import 'support/catalog_theme.dart';

/// The names under `dependencies`, `dev_dependencies`, and
/// `dependency_overrides` of the pubspec text [source].
Set<String> _dependencyNames(String source) {
  final pubspec = loadYaml(source) as YamlMap;
  return {
    for (final section in const [
      'dependencies',
      'dev_dependencies',
      'dependency_overrides',
    ])
      if (pubspec[section] case final YamlMap map) ...map.keys.cast<String>(),
  };
}

/// Whether [name] is `widgetbook` or one of its `widgetbook_*` packages.
bool _isWidgetbook(String name) => name.startsWith('widgetbook');

void main() {
  test('the catalog depends on stratum_ui by path', () {
    final catalog =
        loadYaml(File('pubspec.yaml').readAsStringSync()) as YamlMap;
    expect(catalog['name'], 'stratum_ui_widgetbook');
    expect((catalog['dependencies'] as YamlMap)['flutter_stratum_ui'], {
      'path': '../../flutter_stratum_ui',
    });
    expect((catalog['dependencies'] as YamlMap)['widgetbook'], '4.0.0-beta.15');
  });
  test('the package depends on no catalog code', () {
    final package = File('../../flutter_stratum_ui/pubspec.yaml')
        .readAsStringSync();
    expect(package, isNot(contains('stratum_ui_widgetbook')));
    expect(_dependencyNames(package).where(_isWidgetbook), isEmpty);
    // gpt_markdown is the chat message renderer, a settled dependency.
    expect(
      _dependencyNames(package).where(
        (name) =>
            name.contains('markdown') &&
            name != 'markdown' &&
            name != 'gpt_markdown',
      ),
      isEmpty,
    );
    expect(_dependencyNames(package), isNot(contains('syntax_highlight')));
  });
  test('the catalog has no widgetbook generator or '
      'annotation', () {
    final names = _dependencyNames(File('pubspec.yaml').readAsStringSync());
    expect(names, isNot(contains('widgetbook_generator')));
    expect(names, isNot(contains('widgetbook_annotation')));
    expect(names, contains('widgetbook'));
  });
  test('loadDefaultThemeSet reads the package default theme', () async {
    expect((await loadDefaultThemeSet()).dark, isNotNull);
  });
}
