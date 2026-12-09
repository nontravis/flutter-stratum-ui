import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar_group/stratum_avatar_group.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/avatar_group.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = stories.StratumAvatarGroupComponent;
final _catalog = [_page];

void main() {
  test('the Avatar group page sits directly under Display', () {
    expect(_page.path, CatalogSection.display.label);
  });

  test('the page holds one story set and no page for the overflow button', () {
    expect(
      [for (final story in _page.stories) story.name],
      [
        StoryNames.playground,
        StoryNames.variants,
        StoryNames.accessibility,
        StoryNames.example,
      ],
    );
  });

  test('the Avatar group Accessibility story holds the nine scenarios', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  test('the Avatar group Example story holds three or more scenarios', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    expect(story.scenarios.length, greaterThanOrEqualTo(3));
    expect({
      for (final scenario in story.scenarios) scenario.name.split(' - ').first,
    }, hasLength(story.scenarios.length));
  });

  testWidgets('each Avatar group Accessibility scenario draws a group', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumAvatarGroup>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumAvatarGroup>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    expect(find.textContaining('Disabled · '), findsOneWidget);
    expect(find.textContaining('Overflow hidden · '), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each Example scenario draws a group', (tester) async {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );
    for (final scenario in story.scenarios) {
      await openScenario<StratumAvatarGroup>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        scenario.name,
        catalog: _catalog,
      );
      expect(tester.takeException(), isNull, reason: scenario.name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every size, the member counts, and '
      'the states', (tester) async {
    final set = await loadDefaultThemeSet();
    await tester.pumpWidget(
      StratumThemeApplication(
        themes: set,
        themeMode: ThemeMode.light,
        child: Localizations(
          locale: const Locale('en'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: MediaQuery(
              data: const MediaQueryData(size: Size(390, 4000)),
              child: Builder(
                builder: (context) => stories.$Variants.setup(
                  context,
                  const SizedBox.shrink(),
                  stories.$Variants.args,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final groups = tester.widgetList<StratumAvatarGroup>(
      find.byType(StratumAvatarGroup),
    );
    expect(
      {for (final group in groups) group.size},
      containsAll([
        WidgetSize.tiny,
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
        WidgetSize.huge,
        WidgetSize.extraHuge,
      ]),
    );
    expect(groups.any((group) => group.disabled), isTrue);
    expect(groups.any((group) => !group.showOverflow), isTrue);
    expect(groups.any((group) => group.total != null), isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Playground draws a group of its members', (tester) async {
    await openStory<StratumAvatarGroup>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    expect(
      tester
          .widget<StratumAvatarGroup>(find.byType(StratumAvatarGroup))
          .members,
      hasLength(3),
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground passes its maxAvatars and total knobs', (
    tester,
  ) async {
    await openStory<StratumAvatarGroup>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'members': 'Twelve people', 'maxAvatars': '3', 'total': '12,840'},
      catalog: _catalog,
    );

    final group = tester.widget<StratumAvatarGroup>(
      find.byType(StratumAvatarGroup),
    );
    expect(group.maxAvatars, 3);
    expect(group.total, 12840);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'the Playground leaves maxAvatars unset and shows as many members as '
    'its parent holds',
    (tester) async {
      await openStory<StratumAvatarGroup>(
        tester,
        '${_page.fullPath}/${StoryNames.playground}',
        knobs: {'members': 'Twelve people'},
        catalog: _catalog,
      );

      expect(tester.takeException(), isNull);
      final group = tester.widget<StratumAvatarGroup>(
        find.byType(StratumAvatarGroup),
      );
      expect(group.maxAvatars, isNull);
      final parentWidth = tester
          .renderObject<RenderBox>(find.byType(StratumAvatarGroup))
          .constraints
          .maxWidth;
      final avatars = find.byType(StratumCircleAvatar);
      Rect ringOf(int index) => tester.getRect(
        find
            .ancestor(
              of: avatars.at(index),
              matching: find.byType(ContainerLayout),
            )
            .first,
      );
      final box = ringOf(0).width;
      final step = ringOf(1).left - ringOf(0).left;
      final fit = ((parentWidth - box) / step).floor() + 1;
      expect(avatars, findsNWidgets(fit >= 12 ? 12 : fit - 1));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('the Variants story opens at the mobile window size with no '
      'overflow', (tester) async {
    await openStory<StratumAvatarGroup>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      toolbar: {
        'viewport': {'name': 'mobile'},
      },
      catalog: _catalog,
    );

    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground picks extra tiny and draws it', (tester) async {
    await openStory<StratumAvatarGroup>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'size': 'extraTiny'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumAvatarGroup>(find.byType(StratumAvatarGroup)).size,
      WidgetSize.extraTiny,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground opens at the mobile window size with no '
      'overflow', (tester) async {
    await openStory<StratumAvatarGroup>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'members': 'Twelve people', 'maxAvatars': '8'},
      toolbar: {
        'viewport': {'name': 'mobile'},
      },
      catalog: _catalog,
    );

    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground gives the group a press action only while '
      'pressable is on', (tester) async {
    await openStory<StratumAvatarGroup>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    expect(
      tester
          .widget<StratumAvatarGroup>(find.byType(StratumAvatarGroup))
          .onPressed,
      isNull,
    );

    await pickKnob(tester, 'pressable', 'true');
    await tester.pump();

    expect(
      tester
          .widget<StratumAvatarGroup>(find.byType(StratumAvatarGroup))
          .onPressed,
      isNotNull,
    );
    await tester.pumpWidget(const SizedBox());
  });
}
