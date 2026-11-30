import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/components.g.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/kit/variants_grid.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import 'support/catalog_pages.dart';
import 'support/open_story.dart';

void main() {
  test('the catalog holds component pages besides Foundation', () {
    expect(components.where((c) => !isFoundation(c)), isNotEmpty);
  });

  test('every catalog page keeps the story set', () {
    final problems = {
      for (final component in components)
        if (!isFoundation(component))
          component.fullPath: storySetProblems(component),
    };

    expect(
      problems.entries.where((entry) => entry.value.isNotEmpty),
      isEmpty,
      reason: '$problems',
    );
  });

  for (final component in components) {
    if (isFoundation(component) ||
        isTileGridPage(component) ||
        needsBrowser(component.fullPath) ||
        !component.stories.any((story) => story.name == StoryNames.variants)) {
      continue;
    }
    testWidgets('${component.fullPath} Variants draws one VariantsGrid', (
      tester,
    ) async {
      await openStory<VariantsGrid>(
        tester,
        '${component.fullPath}/${StoryNames.variants}',
        toolbar: const {
          'viewport': {'name': 'mobile'},
        },
      );

      expect(find.byType(VariantsGrid), findsOneWidget);
      final error = tester.takeException();
      await tester.pumpWidget(const SizedBox());
      await tester.pump(noticeCloseTime);

      expect(error, isNull);
    });
  }

  test('every Example scenario is an ExampleScenario named "<App type> - '
      '<use>", with a distinct App type per page', () {
    final namePattern = RegExp(r'^[^:/]+ - [^/]+$');
    final problems = <String>[];
    for (final component in components) {
      if (isFoundation(component) || isTileGridPage(component)) continue;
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
          problems.add('$label does not read "<App type> - <use>"');
          continue;
        }
        appTypes.add(scenario.name.split(' - ').first.trim().toLowerCase());
      }
      if (appTypes.toSet().length != appTypes.length) {
        problems.add('${component.fullPath}: App types repeat in $appTypes');
      }
    }

    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test(
    'no scenario name holds a colon, so every page opens in the browser',
    () {
      final named = [
        for (final component in components)
          for (final story in component.stories)
            for (final scenario in story.scenarios)
              '${story.path}: "${scenario.name}"',
      ];

      expect(
        named.where((label) => label.contains(':', label.indexOf('"'))),
        isEmpty,
      );
    },
  );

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
        if (!isFoundation(component) && !isTileGridPage(component))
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
        if (!isFoundation(component) && component.docComment == null)
          component.fullPath,
    ];

    expect(missing, isEmpty, reason: 'no /// summary on: $missing');
  });

  test('every Playground size knob starts empty', () {
    final started = {
      for (final component in components)
        for (final story in component.stories)
          if (story.name == StoryNames.playground)
            for (final arg in story.args.safeList)
              if (arg.name == 'size' && arg is NullableEnumArg<WidgetSize>)
                story.path: arg.value,
    };

    expect(started, isNotEmpty);
    expect(
      started.entries.where((entry) => entry.value != null),
      isEmpty,
      reason: 'these Playground size knobs start set: $started',
    );
  });
}
