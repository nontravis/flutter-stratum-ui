import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/link_text.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumLinkTextComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Link text',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

void main() {
  test('the Link text page sits in the Link folder of the Control section', () {
    expect(_page.path, CatalogFolder.link);
  });

  test(
    'the Playground has one knob per constructor param but the callback',
    () {
      expect(
        [
          for (final arg in _story(StoryNames.playground).args.safeList)
            arg.name,
        ],
        [
          'text',
          'isExternal',
          'externalLabel',
          'semanticLabel',
          'underlined',
          'size',
          'customWidth',
          'customHeight',
          'state',
          'disabled',
          'themeMode',
          'customStyle',
          'metrics',
        ],
      );
    },
  );

  testWidgets('a tap on the Playground link reports onPressed', (tester) async {
    await openStory<StratumLinkText>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await tester.tap(find.byType(StratumLinkText));
    await tester.pump();

    expect(find.text('onPressed called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every size, state, icon, and '
      'underline', (tester) async {
    await openStory<StratumLinkText>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final links = tester.widgetList<StratumLinkText>(
      find.byType(StratumLinkText),
    );
    expect(
      {
        for (final link in links)
          (
            link.size,
            link.state.name,
            link.disabled,
            link.isExternal,
            link.underlined,
          ),
      },
      {
        for (final size in [WidgetSize.medium, WidgetSize.small])
          for (final (state, disabled) in [
            ('normal', false),
            ('hovered', false),
            ('pressed', false),
            ('normal', true),
          ])
            for (final external in [false, true])
              for (final underlined in [true, false])
                (size, state, disabled, external, underlined),
      },
    );
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the link', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumLinkText>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumLinkText>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Enabled · The underline',
      'External · The outside-link icon',
      'Disabled · Fainter words and no focus ring',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Reduced motion scenario offers its trigger', (tester) async {
    await openAccessibilityScenario<StratumLinkText>(
      tester,
      _page,
      StoryNames.reducedMotion,
    );

    expect(find.text('Rest the pointer on the link'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('the Example story holds three scenarios from different apps', () {
    expect(
      [
        for (final scenario in _story(StoryNames.example).scenarios)
          scenario.name,
      ],
      [
        'Banking - recovering a password',
        'Ticketing - opening an event page',
        'News - reading on after an article',
      ],
    );
  });
}
