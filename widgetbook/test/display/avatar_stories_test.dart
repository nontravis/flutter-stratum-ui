import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/components.g.dart';
import 'package:stratum_ui_widgetbook/display/avatar.stories.dart' as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = components.singleWhere((component) => component.name == 'Avatar');

/// Long enough for a failed picture to reach its avatar; the skeleton's
/// shimmer never settles, so no test waits for every frame to end.
const _settle = Duration(milliseconds: 500);

Finder get _avatars => find.byWidgetPredicate(
  (widget) => widget is StratumCircleAvatar || widget is StratumSquaredAvatar,
);

void main() {
  test('the Avatar page sits directly under Display', () {
    expect(_page.path, CatalogSection.display.label);
  });

  test('the Avatar Accessibility story holds the nine scenarios', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  test('the Avatar Example story holds four scenarios of different app '
      'types', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    expect(story.scenarios, hasLength(4));
    expect({
      for (final scenario in story.scenarios) scenario.name.split(' - ').first,
    }, hasLength(4));
  });

  testWidgets('each Avatar Accessibility scenario draws an avatar', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumCircleAvatar>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Avatar High contrast scenario shows each state with its '
      'cue', (tester) async {
    await openAccessibilityScenario<StratumCircleAvatar>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'online · The status dot, and the word online a screen reader reads',
      '6 new messages · The digit 6 in the counter at the top corner',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each Avatar Example scene draws its avatars with no error', (
    tester,
  ) async {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );
    for (final scenario in story.scenarios) {
      final path = '${_page.fullPath}/${StoryNames.example}';
      if (scenario.name.startsWith('Project tool')) {
        await openScenario<StratumSquaredAvatar>(tester, path, scenario.name);
      } else {
        await openScenario<StratumCircleAvatar>(tester, path, scenario.name);
      }
      await tester.pump(_settle);
      expect(tester.takeException(), isNull, reason: scenario.name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the social feed scene shows the initials of the picture that '
      'fails, and the payee scene draws its avatars as skeleton shapes', (
    tester,
  ) async {
    final path = '${_page.fullPath}/${StoryNames.example}';
    await openScenario<StratumCircleAvatar>(
      tester,
      path,
      'Social feed - profile picture that fails to load',
    );
    await tester.pump(_settle);
    expect(
      find.descendant(of: _avatars, matching: find.byType(Text)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: _avatars, matching: find.byType(RawImage)),
      findsNothing,
    );

    await openScenario<StratumCircleAvatar>(
      tester,
      path,
      'Banking - payee list while it loads',
    );
    await tester.pump(_settle);
    expect(_avatars, findsNWidgets(3));
    expect(
      find.descendant(of: _avatars, matching: find.byType(Text)),
      findsNothing,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws both shapes in every style, color, '
      'size, and state', (tester) async {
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
              data: const MediaQueryData(size: Size(1200, 6000)),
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

    final circles = tester.widgetList<StratumCircleAvatar>(
      find.byType(StratumCircleAvatar),
    );
    final squares = tester.widgetList<StratumSquaredAvatar>(
      find.byType(StratumSquaredAvatar),
    );
    for (final (shape, styles, colors, sizes, states, disabled) in [
      (
        'circle',
        {for (final item in circles) item.style},
        {for (final item in circles) item.badgeColor},
        {for (final item in circles) item.size},
        {for (final item in circles) item.state},
        circles.any((item) => item.disabled),
      ),
      (
        'squared',
        {for (final item in squares) item.style},
        {for (final item in squares) item.badgeColor},
        {for (final item in squares) item.size},
        {for (final item in squares) item.state},
        squares.any((item) => item.disabled),
      ),
    ]) {
      expect(styles, containsAll(StratumAvatarStyle.values), reason: shape);
      expect(colors, containsAll(StratumBadgeColor.values), reason: shape);
      expect(
        sizes,
        containsAll(const [
          WidgetSize.tiny,
          WidgetSize.small,
          WidgetSize.medium,
          WidgetSize.large,
          WidgetSize.huge,
          WidgetSize.extraHuge,
        ]),
        reason: shape,
      );
      expect(
        states,
        containsAll(const [FullWidgetState.hovered, FullWidgetState.pressed]),
        reason: shape,
      );
      expect(disabled, isTrue, reason: shape);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Playground reports onPressed when the avatar is pressed', (
    tester,
  ) async {
    await openStory<StratumCircleAvatar>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'onPressed': 'Report'},
    );

    await tester.tap(find.byType(StratumCircleAvatar));
    await tester.pump();

    expect(find.text('onPressed called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground state knob forces the hovered and pressed '
      'look', (tester) async {
    for (final state in [FullWidgetState.hovered, FullWidgetState.pressed]) {
      await openStory<StratumCircleAvatar>(
        tester,
        '${_page.fullPath}/${StoryNames.playground}',
        knobs: {'state': state.name, 'onPressed': 'Report'},
      );

      expect(
        tester
            .widget<StratumCircleAvatar>(find.byType(StratumCircleAvatar))
            .state,
        state,
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the Playground shape knob draws the squared avatar', (
    tester,
  ) async {
    await openStory<StratumSquaredAvatar>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'shape': 'squared'},
    );

    expect(find.byType(StratumSquaredAvatar), findsOneWidget);
    expect(find.byType(StratumCircleAvatar), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
