import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/display/steps.stories.dart' as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = stories.StratumStepsComponent;
final _catalog = [_page];

void main() {
  test('the Steps page sits directly under Display', () {
    expect(_page.path, CatalogSection.display.label);
  });

  test('the Steps Accessibility story holds the nine scenarios', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.accessibility,
    );

    expect([
      for (final scenario in story.scenarios) scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  test('the Steps Example story holds three scenarios of different app '
      'types', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    expect(story.scenarios, hasLength(3));
  });

  testWidgets('every Steps Example scenario draws steps', (tester) async {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    for (final scenario in story.scenarios) {
      await openScenario<StratumSteps>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        scenario.name,
        catalog: _catalog,
      );
      expect(find.byType(StratumSteps), findsOneWidget, reason: scenario.name);
      expect(tester.takeException(), isNull, reason: scenario.name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each Steps Accessibility scenario draws steps', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumSteps>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws steps on each axis', (tester) async {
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
              data: const MediaQueryData(size: Size(1200, 4000)),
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

    expect({
      for (final steps in tester.widgetList<StratumSteps>(
        find.byType(StratumSteps),
      ))
        steps.axis,
    }, Axis.values.toSet());
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Variants story draws every size and style on each axis '
      'with descriptions', (tester) async {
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
              data: const MediaQueryData(size: Size(1200, 4000)),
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

    final drawn = {
      for (final steps in tester.widgetList<StratumSteps>(
        find.byType(StratumSteps),
      ))
        (steps.axis, steps.size, steps.style),
    };
    expect(drawn, {
      for (final axis in Axis.values) ...{
        (axis, WidgetSize.large, StratumStepStyle.number),
        (axis, WidgetSize.large, StratumStepStyle.icon),
        (axis, WidgetSize.medium, StratumStepStyle.icon),
        (axis, WidgetSize.medium, StratumStepStyle.dot),
        (axis, WidgetSize.small, StratumStepStyle.dot),
        (axis, WidgetSize.small, StratumStepStyle.icon),
      },
    });
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is StratumStep && widget.status == StratumStepStatus.current,
      ),
      findsWidgets,
    );
    expect(find.text('Where the parcel goes'), findsWidgets);
  });

  testWidgets('the Playground passes its axis knob to the steps', (
    tester,
  ) async {
    await openStory<StratumSteps>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'axis': 'vertical'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumSteps>(find.byType(StratumSteps)).axis,
      Axis.vertical,
    );
    await tester.pumpWidget(const SizedBox());
  });

  Future<List<StratumStep>> playgroundSteps(
    WidgetTester tester,
    Map<String, String> knobs,
  ) async {
    await openStory<StratumSteps>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: knobs,
      catalog: _catalog,
    );
    final steps = tester.widget<StratumSteps>(find.byType(StratumSteps)).steps;
    await tester.pumpWidget(const SizedBox());
    return steps;
  }

  testWidgets('the Playground draws as many steps as its steps knob', (
    tester,
  ) async {
    for (final count in [2, 3, 4, 5]) {
      final steps = await playgroundSteps(tester, {'steps': '$count'});
      expect(steps, hasLength(count), reason: '$count');
    }
  });

  testWidgets('the Playground completes the steps before the current one, '
      'leaves the later ones incomplete, and disables them on request', (
    tester,
  ) async {
    var steps = await playgroundSteps(tester, {
      'steps': '5',
      'currentStep': '3',
    });
    expect(
      [for (final step in steps) step.status],
      [
        StratumStepStatus.completed,
        StratumStepStatus.completed,
        StratumStepStatus.current,
        StratumStepStatus.incomplete,
        StratumStepStatus.incomplete,
      ],
    );

    steps = await playgroundSteps(tester, {
      'steps': '4',
      'currentStep': '2',
      'disableAfterCurrent': 'true',
    });
    expect(
      [for (final step in steps) step.status],
      [
        StratumStepStatus.completed,
        StratumStepStatus.current,
        StratumStepStatus.disabled,
        StratumStepStatus.disabled,
      ],
    );

    steps = await playgroundSteps(tester, {'steps': '2', 'currentStep': '5'});
    expect(steps.last.status, StratumStepStatus.current);
  });

  testWidgets('the Playground passes its title, subtitle, description, icon, '
      'and content knobs to every step', (tester) async {
    var steps = await playgroundSteps(tester, {
      'title': 'Ship',
      'showSubtitle': 'true',
      'subtitle': 'Phase',
      'description': 'Soon',
      'showIcon': 'true',
      'showContent': 'true',
    });
    for (final step in steps) {
      expect(step.title, startsWith('Ship '));
      expect(step.subtitle, 'Phase');
      expect(step.description, 'Soon');
      expect(step.icon, isNotNull);
      expect(step.content, isNotNull);
    }

    steps = await playgroundSteps(tester, {'showDescription': 'false'});
    for (final step in steps) {
      expect(step.subtitle, isNull);
      expect(step.description, isNull);
      expect(step.icon, isNull);
      expect(step.content, isNull);
    }
  });

  testWidgets('the Playground puts loading and the feedback state on the '
      'current step only', (tester) async {
    for (final state in [FeedbackState.warning, FeedbackState.negative]) {
      final steps = await playgroundSteps(tester, {
        'steps': '4',
        'currentStep': '2',
        'loading': 'true',
        'feedbackState': state.name,
      });
      expect(
        [for (final step in steps) step.loading],
        [false, true, false, false],
      );
      expect(
        [for (final step in steps) step.feedbackState],
        [null, state, null, null],
      );
    }
  });
}
