import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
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
/// [exampleScenarios] scenarios.
Component _page(
  List<String> names, {
  String path = 'Display',
  String name = 'Stub',
  int exampleScenarios = 3,
}) => Component(
  name: name,
  path: path,
  stories: [
    for (final name in names)
      _Story(
        name: name,
        scenarios: [
          if (name == StoryNames.example)
            for (var i = 1; i <= exampleScenarios; i++)
              Scenario(name: 'Use $i'),
        ],
      ),
  ],
);

const _tail = [StoryNames.accessibility, StoryNames.example];

/// The label texts [accessibilityFrames] shows, in order.
Future<List<String>> _labels(WidgetTester tester, Widget frames) async {
  await tester.pumpWidget(
    MediaQuery(
      data: const MediaQueryData(size: Size(800, 6000)),
      child: Directionality(textDirection: TextDirection.ltr, child: frames),
    ),
  );
  return [
    for (final text in tester.widgetList<Text>(find.byType(Text)))
      text.data ?? '',
  ];
}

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

  test('an Example with three scenarios passes', () {
    final page = _page([
      StoryNames.playground,
      StoryNames.variants,
      ..._tail,
    ], exampleScenarios: 3);

    expect(storySetProblems(page), isEmpty);
  });

  test('a Layout page carries Recipes in the Variants '
      'place', () {
    final recipes = _page([
      StoryNames.playground,
      ...StoryNames.recipes,
      ..._tail,
    ], path: 'Layout');
    final variants = _page([
      StoryNames.playground,
      StoryNames.variants,
      ..._tail,
    ], path: 'Layout');

    expect(storySetProblems(recipes), isEmpty);
    expect(storySetProblems(variants), isNotEmpty);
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

  testWidgets('every accessibility frame has an Overlay of '
      'its own, under that frame\'s text scale and direction', (tester) async {
    final reads = <({OverlayState overlay, double scale, TextDirection dir})>[];
    Widget probe(BuildContext context) {
      reads.add((
        overlay: Overlay.of(context),
        scale: MediaQuery.textScalerOf(context).scale(10),
        dir: Directionality.of(context),
      ));
      return const SizedBox(width: 10, height: 10);
    }

    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(800, 6000)),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: accessibilityFrames(build: probe, disabled: probe),
        ),
      ),
    );

    expect(reads, hasLength(3));
    expect(reads.map((read) => read.overlay).toSet(), hasLength(3));
    expect(reads[0].scale, 20);
    expect(reads[1].dir, TextDirection.rtl);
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

  testWidgets('a widget with no loading, error, or empty state '
      'shows three frames', (tester) async {
    final labels = await _labels(
      tester,
      accessibilityFrames(
        build: (_) => const SizedBox.shrink(),
        disabled: (_) => const SizedBox.shrink(),
      ),
    );

    expect(labels, ['200% text', 'Right to left', 'Disabled']);
  });

  testWidgets('a widget with no disabled prop shows no Disabled '
      'frame', (tester) async {
    final labels = await _labels(
      tester,
      accessibilityFrames(build: (_) => const SizedBox.shrink()),
    );

    expect(labels, ['200% text', 'Right to left']);
  });

  testWidgets('accessibilityFrames adds one frame per state', (tester) async {
    final labels = await _labels(
      tester,
      accessibilityFrames(
        build: (_) => const SizedBox.shrink(),
        states: {
          'Loading': (_) => const SizedBox.shrink(),
          'Empty': (_) => const SizedBox.shrink(),
        },
      ),
    );

    expect(labels, ['200% text', 'Right to left', 'Loading', 'Empty']);
  });

  testWidgets('accessibilityFrames sets scale and direction', (tester) async {
    final reads = <String, (TextScaler, TextDirection)>{};
    WidgetBuilder probe(String key) => (context) {
      reads[key] = (
        MediaQuery.textScalerOf(context),
        Directionality.of(context),
      );
      return const SizedBox.shrink();
    };
    var calls = 0;
    await _labels(
      tester,
      accessibilityFrames(
        build: (context) {
          // Frames build in order: 200% text, then Right to left.
          probe(calls++ == 0 ? 'scaled' : 'rtl')(context);
          return const SizedBox.shrink();
        },
        disabled: probe('disabled'),
      ),
    );

    expect(reads['scaled']!.$1, const TextScaler.linear(2));
    expect(reads['scaled']!.$2, TextDirection.ltr);
    expect(reads['rtl']!.$1, TextScaler.noScaling);
    expect(reads['rtl']!.$2, TextDirection.rtl);
    expect(reads['disabled']!.$1, TextScaler.noScaling);
    expect(reads['disabled']!.$2, TextDirection.ltr);
  });

  testWidgets('the 200% text, Disabled, and state frames '
      'keep the ambient direction under the toolbar right to left', (
    tester,
  ) async {
    final reads = <String, TextDirection>{};
    var calls = 0;
    WidgetBuilder probe(String key) => (context) {
      reads[key] = Directionality.of(context);
      return const SizedBox.shrink();
    };
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(800, 6000)),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: accessibilityFrames(
            build: (context) {
              // Frames build in order: 200% text, then Right to left.
              probe(calls++ == 0 ? 'scaled' : 'rtl')(context);
              return const SizedBox.shrink();
            },
            disabled: probe('disabled'),
            states: {'Loading': probe('state')},
          ),
        ),
      ),
    );

    expect(reads, {
      'scaled': TextDirection.rtl,
      'rtl': TextDirection.rtl,
      'disabled': TextDirection.rtl,
      'state': TextDirection.rtl,
    });
  });

  test('accessibilityFrames rejects an unknown state key', () {
    expect(
      () => accessibilityFrames(
        build: (_) => const SizedBox.shrink(),
        states: {'Busy': (_) => const SizedBox.shrink()},
      ),
      throwsArgumentError,
    );
  });
}
