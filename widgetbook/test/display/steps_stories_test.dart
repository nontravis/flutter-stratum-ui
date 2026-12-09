import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_step_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/step/stratum_step_style.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/step/step.dart';
import 'package:flutter_stratum_ui/src/components/display/step/steps.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/steps.stories.dart' as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/catalog_theme.dart';
import '../support/open_story.dart';

final _page = stories.StratumStepsComponent;
final _catalog = [_page];
const _badgeKey = ValueKey('step-badge');

Future<void> _pumpVariants(WidgetTester tester) async {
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
}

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

  test('the Steps Example story holds five scenarios of different app '
      'types', () {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );

    expect(story.scenarios, hasLength(5));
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

  testWidgets('the Steps Accessibility scenarios draw steps that take a press '
      'and one disabled step', (tester) async {
    await openAccessibilityScenario<StratumSteps>(
      tester,
      _page,
      StoryNames.accessibilityScenarios.first,
    );

    final steps = tester.widgetList<StratumStep>(find.byType(StratumStep));
    expect(
      [for (final step in steps) step.onPressed != null],
      [true, true, true],
    );
    expect(
      [for (final step in steps) step.status],
      [
        StratumStepStatus.completed,
        StratumStepStatus.current,
        StratumStepStatus.disabled,
      ],
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pressing a finished step in the Example returns the flow to '
      'it, and its Continue control moves the flow on', (tester) async {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );
    await openScenario<StratumSteps>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      story.scenarios.last.name,
      catalog: _catalog,
    );
    List<StratumStepStatus> statuses() => [
      for (final step in tester.widgetList<StratumStep>(
        find.byType(StratumStep),
      ))
        step.status,
    ];

    expect(statuses(), [
      StratumStepStatus.completed,
      StratumStepStatus.completed,
      StratumStepStatus.current,
      StratumStepStatus.incomplete,
    ]);

    await tester.tap(
      find.descendant(
        of: find.byType(StratumSteps),
        matching: find.text('Search'),
      ),
    );
    await tester.pump();
    expect(statuses(), [
      StratumStepStatus.current,
      StratumStepStatus.incomplete,
      StratumStepStatus.incomplete,
      StratumStepStatus.incomplete,
    ]);

    await tester.tap(find.byType(StratumIconButton));
    await tester.pump();
    expect(statuses(), [
      StratumStepStatus.completed,
      StratumStepStatus.current,
      StratumStepStatus.incomplete,
      StratumStepStatus.incomplete,
    ]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pressing a finished step or Continue in the Example moves '
      'keyboard focus to the new current step\'s Continue button', (
    tester,
  ) async {
    final story = _page.stories.singleWhere(
      (story) => story.name == StoryNames.example,
    );
    await openScenario<StratumSteps>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      story.scenarios.last.name,
      catalog: _catalog,
    );
    StratumStep? ownerOfFocus() {
      StratumStep? owner;
      FocusManager.instance.primaryFocus?.context?.visitAncestorElements((
        element,
      ) {
        final widget = element.widget;
        if (widget is StratumStep) owner = widget;
        return owner == null;
      });
      return owner;
    }

    StratumStep? focusedStep() {
      var inButton = false;
      FocusManager.instance.primaryFocus?.context?.visitAncestorElements((
        element,
      ) {
        if (element.widget is StratumIconButton) inButton = true;
        return !inButton;
      });
      return inButton ? ownerOfFocus() : null;
    }

    await tester.tap(
      find.descendant(
        of: find.byType(StratumSteps),
        matching: find.text('Search'),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(focusedStep()?.title, 'Search');

    await tester.tap(find.byType(StratumIconButton));
    await tester.pump();
    await tester.pump();
    expect(focusedStep()?.title, 'Seats');

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(focusedStep(), isNull);
    expect(FocusManager.instance.primaryFocus?.context, isNotNull);
    expect(ownerOfFocus()?.title, 'Search');

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focusedStep()?.title, 'Seats');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(focusedStep(), isNull);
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
    await _pumpVariants(tester);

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
    await _pumpVariants(tester);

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

  testWidgets('the Variants story draws the completed badge on icon steps at '
      'medium and small', (tester) async {
    await _pumpVariants(tester);

    for (final axis in Axis.values) {
      for (final size in [WidgetSize.medium, WidgetSize.small]) {
        final steps = find.byWidgetPredicate(
          (widget) =>
              widget is StratumSteps &&
              widget.axis == axis &&
              widget.size == size &&
              widget.style == StratumStepStyle.icon,
        );
        expect(
          find.descendant(of: steps, matching: find.byKey(_badgeKey)),
          findsWidgets,
          reason: '$axis $size',
        );
      }
    }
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

  testWidgets('the Playground treats a blank description knob as empty, so '
      'the feedback step under the icon style keeps its sample problem', (
    tester,
  ) async {
    for (final blank in ['', '   ']) {
      final steps = await playgroundSteps(tester, {
        'steps': '3',
        'currentStep': '2',
        'style': 'icon',
        'description': blank,
        'feedbackState': 'warning',
      });

      expect(
        [for (final step in steps) step.description?.trim().isNotEmpty],
        [null, true, null],
        reason: '"$blank"',
      );
    }
  });

  testWidgets('the Playground names the problem on a feedback step under the '
      'icon style even with the description knob off', (tester) async {
    for (final state in [FeedbackState.warning, FeedbackState.negative]) {
      final steps = await playgroundSteps(tester, {
        'steps': '3',
        'currentStep': '2',
        'style': 'icon',
        'showDescription': 'false',
        'feedbackState': state.name,
      });

      expect(
        [for (final step in steps) step.description?.trim().isNotEmpty],
        [null, true, null],
        reason: '$state',
      );
    }

    final numbered = await playgroundSteps(tester, {
      'size': 'large',
      'style': 'number',
      'showDescription': 'false',
      'feedbackState': 'negative',
    });
    expect([
      for (final step in numbered) step.description,
    ], everyElement(isNull));

    for (final size in ['large', 'small']) {
      final unset = await playgroundSteps(tester, {
        'size': size,
        'showDescription': 'false',
        'feedbackState': 'warning',
      });
      expect(
        [for (final step in unset) step.description],
        everyElement(isNull),
        reason: size,
      );
    }
  });

  testWidgets('the Playground gives the completed steps onPressed only when '
      'the pressable knob is on', (tester) async {
    const knobs = {'steps': '4', 'currentStep': '3'};

    final off = await playgroundSteps(tester, knobs);
    expect([for (final step in off) step.onPressed], everyElement(isNull));

    final on = await playgroundSteps(tester, {...knobs, 'pressable': 'true'});
    expect(
      [for (final step in on) step.onPressed != null],
      [true, true, false, false],
    );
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
