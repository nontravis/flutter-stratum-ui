import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_caret_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/accordion/stratum_accordion_style.dart';
import 'package:flutter_stratum_ui/src/components/disclosure/accordion/accordion.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/disclosure/text_accordion.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[TextAccordionPageComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Text accordion',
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
  test('the Text accordion page sits in the Accordion folder of the '
      'Disclosure section', () {
    expect(_page.path, CatalogFolder.accordion);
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
          'label',
          'content',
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

  testWidgets('a tap on the Playground header shows the text and reports '
      'onExpansionChanged', (tester) async {
    await openStory<StratumAccordion>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );
    expect(
      tester.widget<StratumAccordion>(find.byType(StratumAccordion)).content,
      isNotNull,
    );
    await tester.tap(find.byType(StratumAccordion));
    await tester.pumpAndSettle();

    expect(find.text('onExpansionChanged called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every style, size, and state of the '
      'text section and the caret at the end', (tester) async {
    await openStory<StratumAccordion>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final accordions = tester
        .widgetList<StratumAccordion>(find.byType(StratumAccordion))
        .toList();
    final drawn = {for (final accordion in accordions) _lookOf(accordion)};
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
    expect(accordions.every((accordion) => accordion.content != null), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the text accordion', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumAccordion>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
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
        'Support - reading a frequently asked question',
        'E-commerce - reading the product details',
        'Settings - reading the help for a setting',
      ],
    );
  });

  testWidgets('each Example scenario draws text accordions', (tester) async {
    for (final scenario in [
      'Support - reading a frequently asked question',
      'E-commerce - reading the product details',
      'Settings - reading the help for a setting',
    ]) {
      await openScenario<StratumAccordion>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        scenario,
        catalog: _catalog,
      );
      expect(tester.takeException(), isNull, reason: scenario);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
