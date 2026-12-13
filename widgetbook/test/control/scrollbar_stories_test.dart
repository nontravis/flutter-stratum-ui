import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/scrollbar.stories.dart';
import 'package:stratum_ui_widgetbook/control/scrollbar_knobs.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumScrollbarComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Scrollbar',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

/// The scrollbars the open story draws.
Iterable<StratumScrollbar> _bars(WidgetTester tester) =>
    tester.widgetList<StratumScrollbar>(find.byType(StratumScrollbar));

void main() {
  test('the Scrollbar page sits in the Control section', () {
    expect(_page.path, CatalogSection.control.label);
  });

  test(
    'the Playground has one knob per constructor param but the controller',
    () {
      expect(
        [
          for (final arg in _story(StoryNames.playground).args.safeList)
            arg.name,
        ],
        ['child', 'look', 'customWidth', 'customHeight', 'customStyle'],
      );
    },
  );

  testWidgets('the custom style knob offers both modes', (tester) async {
    late BuildContext context;
    await tester.pumpWidget(
      Builder(
        builder: (built) {
          context = built;
          return const SizedBox();
        },
      ),
    );

    final modes = {
      for (final preset in scrollbarCustomStylePresets.where(
        (preset) => const {'Always visible', 'On scroll'}.contains(preset.name),
      ))
        preset.name: preset.build(context)?.visibility,
    };
    expect(modes['Always visible'], StratumScrollbarVisibility.always);
    expect(modes['On scroll'], StratumScrollbarVisibility.onScroll);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the look knob picks the look the Playground bar draws', (
    tester,
  ) async {
    await openStory<StratumScrollbar>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'look': 'windows'},
      catalog: _catalog,
    );

    expect(_bars(tester).single.look, StratumScrollbarLook.windows);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the child knob picks a horizontal list for the Playground bar', (
    tester,
  ) async {
    await openStory<StratumScrollbar>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'child': 'horizontalList'},
      catalog: _catalog,
    );

    final scrollable = tester.widget<Scrollable>(
      find.descendant(
        of: find.byType(StratumScrollbar),
        matching: find.byType(Scrollable),
      ),
    );
    expect(scrollable.axis, Axis.horizontal);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every look on both axes', (
    tester,
  ) async {
    await openStory<StratumScrollbar>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    expect(
      {for (final bar in _bars(tester)) bar.look},
      {...StratumScrollbarLook.values},
    );
    final axes = {
      for (final element
          in find
              .descendant(
                of: find.byType(StratumScrollbar),
                matching: find.byType(Scrollable),
              )
              .evaluate())
        (element.widget as Scrollable).axis,
    };
    expect(axes, {Axis.vertical, Axis.horizontal});
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the scrollbar', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumScrollbar>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumScrollbar>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Content overflows · A thumb whose length shows the visible share',
      'Content fits · No thumb and no track',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Keyboard and focus scenario lists the drag alternative', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumScrollbar>(
      tester,
      _page,
      StoryNames.keyboardAndFocus,
    );

    expect(find.textContaining('Drag the thumb'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  for (final MapEntry(key: name, value: look) in {
    'Developer tools - reading a build log': StratumScrollbarLook.custom,
    'Banking - a statement in a desktop app': StratumScrollbarLook.windows,
    'Notes - a long note on a Mac': StratumScrollbarLook.macOs,
  }.entries) {
    testWidgets('the Example scenario "$name" draws the ${look.name} bar', (
      tester,
    ) async {
      await openScenario<StratumScrollbar>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(_bars(tester).single.look, look);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
