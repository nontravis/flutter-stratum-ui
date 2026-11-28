import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/components.g.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

/// Whether [component] sits under the Foundation section, which has no story
/// set.
bool _isFoundation(Component component) =>
    component.path.split('/').first == CatalogSection.foundation.label;

void main() {
  test('the catalog holds component pages besides Foundation', () {
    expect(components.where((c) => !_isFoundation(c)), isNotEmpty);
  });

  test('every catalog page keeps the story set', () {
    final problems = {
      for (final component in components)
        if (!_isFoundation(component))
          component.fullPath: storySetProblems(component),
    };

    expect(
      problems.entries.where((entry) => entry.value.isNotEmpty),
      isEmpty,
      reason: '$problems',
    );
  });

  test('every Example scenario is an ExampleScenario named "<App type>: '
      '<use>", with a distinct App type per page', () {
    final namePattern = RegExp(r'^[^:/]+: [^/]+$');
    final problems = <String>[];
    for (final component in components) {
      if (_isFoundation(component) || isTileGridPage(component)) continue;
      final scenarios = [
        for (final story in component.stories)
          if (story.name == StoryNames.example) ...story.scenarios,
      ];
      final appTypes = <String>[];
      for (final scenario in scenarios) {
        final label = '${component.fullPath}: "${scenario.name}"';
        if (scenario is! ExampleScenario) {
          problems.add('$label is not an ExampleScenario');
        }
        if (!namePattern.hasMatch(scenario.name)) {
          problems.add('$label does not read "<App type>: <use>"');
          continue;
        }
        appTypes.add(scenario.name.split(':').first.trim().toLowerCase());
      }
      if (appTypes.toSet().length != appTypes.length) {
        problems.add('${component.fullPath}: App types repeat in $appTypes');
      }
    }

    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('the Icons, Country flags, and Payment pages are the catalog tile-grid '
      'pages', () {
    expect([
      for (final component in components.where(isTileGridPage)) component.name,
    ], unorderedEquals(['Icons', 'Country flags', 'Payment']));
  });

  test('only the Playground shows knobs', () {
    // A tile-grid page has no Playground: its one Grid story shows the knobs.
    final shown = {
      for (final component in components)
        if (!_isFoundation(component) && !isTileGridPage(component))
          for (final story in component.stories)
            if (story.name != StoryNames.playground &&
                story.args.safeList.isNotEmpty)
              story.path: [for (final arg in story.args.safeList) arg.name],
    };

    expect(
      shown,
      isEmpty,
      reason:
          'these stories show knobs that change '
          'nothing: $shown',
    );
  });

  test('every catalog page has a description', () {
    final missing = [
      for (final component in components)
        if (!_isFoundation(component) && component.docComment == null)
          component.fullPath,
    ];

    expect(missing, isEmpty, reason: 'no /// summary on: $missing');
  });
}
