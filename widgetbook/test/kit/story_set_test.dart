import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scroll.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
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
/// [exampleScenarios] scenarios, or [galleryScenarios] gallery scenarios
/// first when set, and the Accessibility story holds
/// [accessibilityScenarios].
Component _page(
  List<String> names, {
  String path = 'Display',
  String name = 'Stub',
  int exampleScenarios = 3,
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

  test('a layout primitive page in Layout carries Recipes in the Variants '
      'place', () {
    final recipes = _page(
      [StoryNames.playground, ...StoryNames.recipes, ..._tail],
      path: 'Layout',
      name: 'ColumnLayout',
    );
    final variants = _page(
      [StoryNames.playground, StoryNames.variants, ..._tail],
      path: 'Layout',
      name: 'ColumnLayout',
    );

    expect(storySetProblems(recipes), isEmpty);
    expect(storySetProblems(variants), isNotEmpty);
  });

  test('a route-shown layout page in Layout keeps Variants and fails with '
      'Recipes', () {
    final variants = _page(
      [StoryNames.playground, StoryNames.variants, ..._tail],
      path: 'Layout',
      name: 'ModalLayout',
    );
    final recipes = _page(
      [StoryNames.playground, ...StoryNames.recipes, ..._tail],
      path: 'Layout',
      name: 'ModalLayout',
    );

    expect(storySetProblems(variants), isEmpty);
    expect(
      storySetProblems(recipes),
      contains('Layout/ModalLayout: missing story "Variants"'),
    );
  });

  test('a component page in Layout that is no layout primitive keeps '
      'Variants', () {
    final variants = _page(
      [StoryNames.playground, StoryNames.variants, ..._tail],
      path: 'Layout',
      name: 'SideDivider',
    );
    final recipes = _page(
      [StoryNames.playground, ...StoryNames.recipes, ..._tail],
      path: 'Layout',
      name: 'SideDivider',
    );

    expect(storySetProblems(variants), isEmpty);
    expect(storySetProblems(recipes), isNotEmpty);
  });

  test('a page outside Layout fails with Recipes', () {
    final page = _page([
      StoryNames.playground,
      ...StoryNames.recipes,
      ..._tail,
    ]);

    expect(storySetProblems(page), isNotEmpty);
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
}
