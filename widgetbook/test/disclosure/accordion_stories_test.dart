import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_caret_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_style.dart';
import 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/disclosure/accordion.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumAccordionComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Accordion',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

/// What one Variants section draws of a section, so a set compares cells.
typedef _Look = ({
  StratumAccordionStyle? style,
  WidgetSize? size,
  bool open,
  bool disabled,
  bool loading,
  StratumAccordionCaretSide caretSide,
  FullWidgetState forced,
});

_Look _lookOf(StratumAccordion accordion) => (
  style: accordion.style,
  size: accordion.size,
  open: accordion.initiallyExpanded,
  disabled: accordion.disabled,
  loading: accordion.loading,
  caretSide: accordion.caretSide,
  forced: accordion.state,
);

void main() {
  test(
    'the Accordion page sits in the Accordion folder of the Disclosure section',
    () {
      expect(_page.path, CatalogFolder.accordion);
    },
  );

  test(
    'the Playground has one knob per constructor param but the callback',
    () {
      expect(
        [
          for (final arg in _story(StoryNames.playground).args.safeList)
            arg.name,
        ],
        [
          'label',
          'body',
          'helperText',
          'helperEndText',
          'icon',
          'caretSide',
          'expanded',
          'initiallyExpanded',
          'expandedLabel',
          'collapsedLabel',
          'loadingLabel',
          'windowSize',
          'style',
          'size',
          'customWidth',
          'customHeight',
          'state',
          'disabled',
          'loading',
          'themeMode',
          'customStyle',
        ],
      );
    },
  );

  testWidgets('a tap on the Playground header opens the body and reports '
      'onExpansionChanged', (tester) async {
    await openStory<StratumAccordion>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    expect(find.text('Standard delivery, 3 to 5 days, ฿40'), findsNothing);
    await tester.tap(find.text('Shipping options'));
    await tester.pumpAndSettle();

    expect(find.text('onExpansionChanged called'), findsOneWidget);
    expect(find.text('Standard delivery, 3 to 5 days, ฿40'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Closed expanded preset reports the tap and keeps the body '
      'hidden', (tester) async {
    await openStory<StratumAccordion>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    await pickKnob(tester, 'expanded', 'Closed');
    await tester.tap(find.text('Shipping options'));
    await tester.pumpAndSettle();

    expect(find.text('onExpansionChanged called'), findsOneWidget);
    expect(find.text('Standard delivery, 3 to 5 days, ฿40'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every style, size, and state, the '
      'caret at the end', (tester) async {
    await openStory<StratumAccordion>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final drawn = {
      for (final accordion in tester.widgetList<StratumAccordion>(
        find.byType(StratumAccordion),
      ))
        _lookOf(accordion),
    };
    const sizes = [WidgetSize.large, WidgetSize.medium, WidgetSize.small];
    const states = [
      (open: false, disabled: false, loading: false),
      (open: true, disabled: false, loading: false),
      (open: true, disabled: true, loading: false),
      (open: false, disabled: false, loading: true),
    ];
    const forcedStates = [FullWidgetState.hovered, FullWidgetState.pressed];
    _Look look(
      StratumAccordionStyle style,
      WidgetSize size,
      ({bool open, bool disabled, bool loading}) state, {
      StratumAccordionCaretSide caretSide = StratumAccordionCaretSide.start,
      FullWidgetState forced = FullWidgetState.normal,
    }) => (
      style: style,
      size: size,
      open: state.open,
      disabled: state.disabled,
      loading: state.loading,
      caretSide: caretSide,
      forced: forced,
    );
    expect(drawn, {
      for (final style in StratumAccordionStyle.values) ...{
        for (final size in sizes)
          for (final state in states) look(style, size, state),
        for (final size in sizes)
          for (final forced in forcedStates)
            look(style, size, states[0], forced: forced),
        for (final open in [0, 1])
          look(
            style,
            WidgetSize.medium,
            states[open],
            caretSide: StratumAccordionCaretSide.end,
          ),
      },
    });
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the accordion', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumAccordion>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumAccordion>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Closed · The caret points to the end and the body is hidden',
      'Open · The caret points down and the body shows',
      'Disabled · Half opacity and no focus ring',
      'Loading · The spinner shape at the header end',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Reduced motion scenario offers its trigger', (tester) async {
    await openAccessibilityScenario<StratumAccordion>(
      tester,
      _page,
      StoryNames.reducedMotion,
    );

    expect(find.text('Open the section'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  test('the Example story holds three scenarios from different apps', () {
    expect(
      [
        for (final scenario in _story(StoryNames.example).scenarios)
          scenario.name,
      ],
      [
        'E-commerce - choosing shipping at checkout',
        'Support - reading a frequently asked question',
        'Banking - opening statement details',
      ],
    );
  });

  testWidgets('the Banking scenario draws a loading statement section', (
    tester,
  ) async {
    await openScenario<StratumAccordion>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      'Banking - opening statement details',
      catalog: _catalog,
    );

    final sections = tester.widgetList<StratumAccordion>(
      find.byType(StratumAccordion),
    );
    expect(sections.where((section) => section.loading), hasLength(1));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground passes its windowSize knob to the accordion', (
    tester,
  ) async {
    await openStory<StratumAccordion>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'windowSize': 'tablet'},
      catalog: _catalog,
    );

    expect(
      tester.widget<StratumAccordion>(find.byType(StratumAccordion)).windowSize,
      WindowSize.tablet,
    );
    await tester.pumpWidget(const SizedBox());
  });
}
