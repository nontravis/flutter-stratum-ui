import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/form/number_input/number_input.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/form/number_input.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumNumberInputComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Number input',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

/// The number inputs the open story draws.
Iterable<StratumNumberInput> _inputs(WidgetTester tester) =>
    tester.widgetList<StratumNumberInput>(find.byType(StratumNumberInput));

void main() {
  test('the Number input page sits in the Form section', () {
    expect(_page.path, CatalogSection.form.label);
  });

  test('the Playground has one knob per constructor param but the change '
      'callback', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'value',
        'min',
        'max',
        'step',
        'isLoading',
        'label',
        'helperText',
        'errorText',
        'warningText',
        'successText',
        'style',
        'size',
        'customWidth',
        'customHeight',
        'disabled',
      ],
    );
  });

  testWidgets('the style knob picks the style the Playground field draws', (
    tester,
  ) async {
    await openStory<StratumNumberInput>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'style': 'shaded'},
      catalog: _catalog,
    );

    expect(_inputs(tester).single.style, StratumFieldStyle.shaded);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the range knobs hand their bounds to the Playground field', (
    tester,
  ) async {
    await openStory<StratumNumberInput>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'min': '1', 'max': '10', 'step': '5'},
      catalog: _catalog,
    );

    final input = _inputs(tester).single;
    expect([input.min, input.max, input.step], [1, 10, 5]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a value outside the range knobs shows the nearest bound with no '
      'error', (tester) async {
    await openStory<StratumNumberInput>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'value': '50', 'max': '10'},
      catalog: _catalog,
    );

    expect(_inputs(tester).single.value, 10);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the status knobs hand their text to the Playground field', (
    tester,
  ) async {
    await openStory<StratumNumberInput>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'errorText': 'Only 12 in stock'},
      catalog: _catalog,
    );

    expect(_inputs(tester).single.errorText, 'Only 12 in stock');
    expect(
      find.descendant(
        of: find.byType(StratumNumberInput),
        matching: find.text('Only 12 in stock'),
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('stepping in the Playground reports onChanged', (tester) async {
    await openStory<StratumNumberInput>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    await tester.tap(
      find.descendant(
        of: find.byType(StratumNumberInput),
        matching: find.byIcon(PhosphorIconsRegular.caretUp),
      ),
    );
    await tester.pump();

    expect(find.text('onChanged called'), findsOneWidget);
    expect(_inputs(tester).single.value, 6);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws both styles and every status', (
    tester,
  ) async {
    await openStory<StratumNumberInput>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    expect(
      {for (final input in _inputs(tester)) input.style},
      {...StratumFieldStyle.values},
    );
    final inputs = _inputs(tester);
    expect(inputs.any((input) => input.errorText != null), isTrue);
    expect(inputs.any((input) => input.warningText != null), isTrue);
    expect(inputs.any((input) => input.successText != null), isTrue);
    expect(inputs.any((input) => input.isLoading), isTrue);
    expect(inputs.any((input) => input.disabled), isTrue);
    expect(inputs.any((input) => input.step == 0.5), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the number input', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumNumberInput>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumNumberInput>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Error · The ⚠ glyph and a message under the box',
      'Warning · The ⚠ glyph and a message under the box',
      'Success · The ✓ glyph and a message under the box',
      'Disabled · A dimmed box that takes no focus',
      'At the minimum · The decrease chip dims and stays visible',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Keyboard and focus scenario lists the press and hold '
      'alternative', (tester) async {
    await openAccessibilityScenario<StratumNumberInput>(
      tester,
      _page,
      StoryNames.keyboardAndFocus,
    );

    expect(find.textContaining('Press and hold a chip'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  for (final MapEntry(key: name, value: bounds) in {
    'E-commerce - seats in a cart': (1, 6),
    'Travel - guests on a booking': (1, 4),
    'Office - copies to print': (1, null),
  }.entries) {
    testWidgets('the Example scenario "$name" draws one number input with '
        'its range', (tester) async {
      await openScenario<StratumNumberInput>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      final input = _inputs(tester).single;
      expect((input.min, input.max), bounds);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
