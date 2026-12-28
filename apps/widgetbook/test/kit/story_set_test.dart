import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

/// Story args of [_Story].
class _StoryArgs extends StoryArgs<SizedBox> {
  const _StoryArgs();

  @override
  List<Arg?> get list => const [];
}

/// A stub story that only carries a name and its scenarios.
class _Story extends Story<SizedBox, _StoryArgs> {
  _Story({required super.name, super.scenarios})
    : super(
        args: const _StoryArgs(),
        builder: (_, _) => const SizedBox.shrink(),
      );
}

/// A page of stories named [names]; the Example story holds
/// [exampleScenarios] scenarios followed by [recipeScenarios], or
/// [galleryScenarios] gallery scenarios first when set, and the Accessibility
/// story holds [accessibilityScenarios].
Component _page(
  List<String> names, {
  String path = 'Display',
  String name = 'Stub',
  int exampleScenarios = 3,
  List<String> recipeScenarios = const [],
  int galleryScenarios = 0,
  List<String> accessibilityScenarios = StoryNames.accessibilityScenarios,
}) => Component(
  name: name,
  path: path,
  stories: [
    for (final name in names)
      _Story(
        name: name,
        scenarios: [
          if (name == StoryNames.example) ...[
            for (var i = 0; i < galleryScenarios; i++)
              ExampleGalleryScenario<SizedBox, _StoryArgs>(
                examples: [
                  (caption: 'Gallery $i', build: (_) => const SizedBox()),
                ],
              ),
            for (var i = 1; i <= exampleScenarios; i++)
              Scenario(name: 'Use $i'),
            for (final recipe in recipeScenarios) Scenario(name: recipe),
          ] else if (name == StoryNames.accessibility)
            for (final scenario in accessibilityScenarios)
              Scenario(name: scenario),
        ],
      ),
  ],
);

const _tail = [StoryNames.accessibility, StoryNames.example];

void main() {
  test('a page reading Playground, Variants, Accessibility, then one Example '
      'with scenarios passes', () {
    final page = _page(['Playground', 'Variants', 'Accessibility', 'Example']);

    expect(storySetProblems(page), isEmpty);
  });

  test('a misplaced Example gets one order message, not a false '
      'missing-Example one', () {
    final page = _page([
      StoryNames.playground,
      StoryNames.variants,
      StoryNames.example,
      StoryNames.accessibility,
    ]);

    expect(storySetProblems(page), [contains('stories must read')]);
  });

  test('storySetProblems reports a story out of order', () {
    final page = _page([StoryNames.variants, StoryNames.playground, ..._tail]);

    expect(storySetProblems(page), isNotEmpty);
  });

  test('storySetProblems reports a missing story', () {
    final page = _page([StoryNames.playground, ..._tail]);

    expect(storySetProblems(page), [contains('missing story "Variants"')]);
  });

  test('a story after Example is reported', () {
    final page = _page([
      StoryNames.playground,
      StoryNames.variants,
      ..._tail,
      'Extras',
    ]);

    expect(storySetProblems(page), [contains('"Extras" is not a story')]);
  });

  test('a story between the fixed ones is reported', () {
    final page = _page([
      StoryNames.playground,
      'Extras',
      StoryNames.variants,
      ..._tail,
    ]);

    expect(storySetProblems(page), [contains('"Extras" is not a story')]);
  });

  test('a page with no Example story fails', () {
    final page = _page([
      StoryNames.playground,
      StoryNames.variants,
      StoryNames.accessibility,
    ]);

    expect(storySetProblems(page), [contains('missing story "Example"')]);
  });

  test('a second Example-like story fails; a use is a scenario', () {
    final page = _page([
      StoryNames.playground,
      StoryNames.variants,
      StoryNames.accessibility,
      StoryNames.example,
      'Example 2',
    ]);

    expect(storySetProblems(page), [contains('"Example 2" is not a story')]);
  });

  test('a prefixed use story fails in place of Example', () {
    const prefixed = '${StoryNames.example}: x';
    final page = _page([
      StoryNames.playground,
      StoryNames.variants,
      StoryNames.accessibility,
      prefixed,
    ]);

    expect(storySetProblems(page), [
      contains('missing story "Example"'),
      contains('"$prefixed" is not a story'),
    ]);
  });

  test('a repeated Example story fails', () {
    final page = _page([
      StoryNames.playground,
      StoryNames.variants,
      StoryNames.accessibility,
      StoryNames.example,
      StoryNames.example,
    ]);

    expect(storySetProblems(page), [
      contains('story "Example" appears more than once'),
    ]);
  });

  for (final count in [0, 2]) {
    test('an Example with $count scenarios fails', () {
      final page = _page([
        StoryNames.playground,
        StoryNames.variants,
        ..._tail,
      ], exampleScenarios: count);

      expect(storySetProblems(page), [
        contains('"Example" needs at least three scenarios'),
      ]);
    });
  }

  test('each example on the shared page counts toward the Example minimum', () {
    Component page(int count) => Component(
      name: 'Stub',
      path: 'Display',
      stories: [
        for (final name in [
          StoryNames.playground,
          StoryNames.variants,
          ..._tail,
        ])
          _Story(
            name: name,
            scenarios: [
              if (name == StoryNames.example)
                ...exampleScenarios<SizedBox, _StoryArgs>([
                  for (var i = 0; i < count; i++)
                    ExampleScenario(
                      name: 'App $i - use',
                      scene: (_) => const SizedBox(),
                    ),
                ])
              else if (name == StoryNames.accessibility)
                for (final scenario in StoryNames.accessibilityScenarios)
                  Scenario(name: scenario),
            ],
          ),
      ],
    );

    expect(storySetProblems(page(3)), isEmpty);
    expect(storySetProblems(page(2)), [
      contains('"Example" needs at least three scenarios'),
    ]);
  });

  /// A primitives page whose Example holds one real use, one whole-stage use,
  /// and [recipes], then [after] outside the shared page.
  Component movedPrimitive(
    List<String> recipes, {
    Set<String> wholeStage = const {},
    List<String> after = const [],
  }) {
    ExampleScenario<SizedBox, _StoryArgs> example(
      String name, {
      bool needsWholeStage = false,
    }) => ExampleScenario(
      name: name,
      scene: (_) => const SizedBox(),
      needsWholeStage: needsWholeStage,
    );
    return Component(
      name: 'CustomScrollViewLayout',
      path: CatalogFolder.layoutPrimitives,
      stories: [
        for (final name in [
          StoryNames.playground,
          StoryNames.variants,
          ..._tail,
        ])
          _Story(
            name: name,
            scenarios: [
              if (name == StoryNames.example) ...[
                ...exampleScenarios<SizedBox, _StoryArgs>([
                  example('A - one'),
                  example('B - two'),
                  example('C - album', needsWholeStage: true),
                  for (final recipe in recipes)
                    example(
                      recipe,
                      needsWholeStage: wholeStage.contains(recipe),
                    ),
                ]),
                for (final name in after) example(name, needsWholeStage: true),
              ] else if (name == StoryNames.accessibility)
                for (final scenario in StoryNames.accessibilityScenarios)
                  Scenario(name: scenario),
            ],
          ),
      ],
    );
  }

  test('recipes end the shared page, and a whole-stage example, a recipe too, '
      'stands after it', () {
    expect(
      storySetProblems(movedPrimitive(StoryNames.recipeScenarios)),
      isEmpty,
    );
    expect(
      storySetProblems(
        movedPrimitive(
          StoryNames.recipeScenarios,
          wholeStage: {StoryNames.recipeScenarios.last},
        ),
      ),
      isEmpty,
    );
  });

  test('a moved primitives page still needs each recipe once, in order, at the '
      'end of the shared page', () {
    const recipes = StoryNames.recipeScenarios;
    final swapped = [recipes[1], recipes[0], ...recipes.skip(2)];
    final use = [recipes[0], 'D - late use', ...recipes.skip(1)];
    for (final names in [swapped, use, recipes.sublist(1)]) {
      expect(storySetProblems(movedPrimitive(names)), [
        contains('must end with the scenarios'),
      ], reason: '$names');
    }
    expect(storySetProblems(movedPrimitive(recipes, after: [recipes.first])), [
      contains('must end with the scenarios'),
    ]);
  });

  test('an Example of one gallery scenario passes', () {
    final page = _page(
      [StoryNames.playground, StoryNames.variants, ..._tail],
      exampleScenarios: 0,
      galleryScenarios: 1,
    );

    expect(storySetProblems(page), isEmpty);
  });

  test('an Example of a gallery scenario beside a real-use scenario fails', () {
    final page = _page(
      [StoryNames.playground, StoryNames.variants, ..._tail],
      exampleScenarios: 1,
      galleryScenarios: 1,
    );

    expect(storySetProblems(page), [
      contains('"Example" needs at least three scenarios'),
    ]);
  });

  test('an Example with three scenarios passes', () {
    final page = _page([
      StoryNames.playground,
      StoryNames.variants,
      ..._tail,
    ], exampleScenarios: 3);

    expect(storySetProblems(page), isEmpty);
  });

  test('a page holding a Recipe story is reported', () {
    final page = _page(
      [StoryNames.playground, StoryNames.variants, 'Recipe form row', ..._tail],
      path: CatalogFolder.layoutPrimitives,
      name: 'ColumnLayout',
      recipeScenarios: StoryNames.recipeScenarios,
    );

    expect(storySetProblems(page), [
      contains('"Recipe form row" is not a story of the page'),
    ]);
  });

  for (final name in ['ColumnLayout', 'ModalLayout', 'SideDivider']) {
    test('the $name page of Layout reads the one story set', () {
      final page = _page(
        [StoryNames.playground, StoryNames.variants, ..._tail],
        path: 'Layout',
        name: name,
      );

      expect(storySetProblems(page), isEmpty);
    });
  }

  test('every page needs Variants', () {
    final layout = _page(
      [StoryNames.playground, ..._tail],
      path: 'Layout',
      name: 'ColumnLayout',
    );
    final primitive = _page(
      [StoryNames.playground, ..._tail],
      path: CatalogFolder.layoutPrimitives,
      name: 'ColumnLayout',
      recipeScenarios: StoryNames.recipeScenarios,
    );

    expect(storySetProblems(layout), [contains('missing story "Variants"')]);
    expect(storySetProblems(primitive), [contains('missing story "Variants"')]);
  });

  for (final name in ['Icons', 'Country flags', 'Payment']) {
    test('the $name page in Icons & Logos is a tile-grid page and keeps no '
        'story set', () {
      final page = _page(
        ['Grid'],
        name: name,
        path: CatalogFolder.iconsAndLogos,
      );

      expect(isTileGridPage(page), isTrue);
      expect(storySetProblems(page), isEmpty);
    });

    for (final path in ['Display', 'Layout']) {
      test('a page named $name outside Icons & Logos keeps the story set at '
          '$path', () {
        final page = _page(['Grid'], name: name, path: path);

        expect(isTileGridPage(page), isFalse);
        expect(storySetProblems(page), isNotEmpty);
      });
    }
  }

  test('the old flags and bank logos page name is no tile-grid page', () {
    final page = _page(
      ['Grid'],
      name: 'Flags and bank logos',
      path: CatalogFolder.iconsAndLogos,
    );

    expect(isTileGridPage(page), isFalse);
  });

  test('a Display page that is not a tile-grid page keeps the story set', () {
    final page = _page(['Grid'], name: 'Badge');

    expect(isTileGridPage(page), isFalse);
    expect(storySetProblems(page), isNotEmpty);
  });

  testWidgets('fixedBox gives a child that fills its parent a '
      'bounded size inside a scrolling frame list', (tester) async {
    BoxConstraints? seen;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ColumnLayout(
          scroll: const Scroll(),
          children: [
            fixedBox(
              width: 320,
              height: 240,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  seen = constraints;
                  return const SizedBox.expand();
                },
              ),
            ),
          ],
        ),
      ),
    );

    expect(seen, BoxConstraints.tight(const Size(320, 240)));
  });

  test('a page whose Accessibility story holds the nine scenarios in order '
      'passes', () {
    final page = _page([StoryNames.playground, StoryNames.variants, ..._tail]);

    expect(storySetProblems(page), isEmpty);
  });

  test('a missing accessibility scenario is reported', () {
    final page = _page(
      [StoryNames.playground, StoryNames.variants, ..._tail],
      accessibilityScenarios: [
        for (final name in StoryNames.accessibilityScenarios)
          if (name != StoryNames.highContrast) name,
      ],
    );

    expect(storySetProblems(page), [
      'Display/Stub: "Accessibility" scenarios must read '
          '${StoryNames.accessibilityScenarios.join(', ')} in that order',
    ]);
  });

  test('accessibility scenarios out of order are reported', () {
    final page = _page(
      [StoryNames.playground, StoryNames.variants, ..._tail],
      accessibilityScenarios: StoryNames.accessibilityScenarios.reversed
          .toList(),
    );

    expect(storySetProblems(page), [
      contains('"Accessibility" scenarios must read'),
    ]);
  });

  group('the recipe scenarios of a layout primitive page', () {
    const primitives = CatalogFolder.layoutPrimitives;
    final stories = [StoryNames.playground, StoryNames.variants, ..._tail];

    test('a primitive page with its own scenarios then the five passes', () {
      final page = _page(
        stories,
        path: primitives,
        name: 'ColumnLayout',
        recipeScenarios: StoryNames.recipeScenarios,
      );

      expect(storySetProblems(page), isEmpty);
    });

    test('an Example lacking the five last scenarios is reported', () {
      final page = _page(stories, path: primitives, name: 'ColumnLayout');

      expect(storySetProblems(page), [contains('must end with')]);
    });

    test('the five scenarios out of order are reported', () {
      final page = _page(
        stories,
        path: primitives,
        name: 'ColumnLayout',
        recipeScenarios: StoryNames.recipeScenarios.reversed.toList(),
      );

      expect(storySetProblems(page), [contains('must end with')]);
    });

    test('two own scenarios plus the five breach the minimum', () {
      final page = _page(
        stories,
        path: primitives,
        name: 'ColumnLayout',
        exampleScenarios: 2,
        recipeScenarios: StoryNames.recipeScenarios,
      );

      expect(storySetProblems(page), [
        contains('"Example" needs at least three scenarios'),
      ]);
    });

    test('a recipe name earlier in the Example is reported', () {
      final page = _page(
        stories,
        path: primitives,
        name: 'ColumnLayout',
        recipeScenarios: [
          StoryNames.recipeScenarios[1],
          ...StoryNames.recipeScenarios,
        ],
      );

      expect(storySetProblems(page), [contains('must end with')]);
    });

    test('a page outside the primitives folder holding one is reported', () {
      final page = _page(
        stories,
        recipeScenarios: [StoryNames.recipeScenarios[1]],
      );

      expect(storySetProblems(page), [contains('Recipe - card')]);
    });
  });
}
