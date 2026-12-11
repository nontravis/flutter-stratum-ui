import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/form/stepper/stepper.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/form/stepper.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumStepperComponent];

final _page = _catalog.singleWhere((component) => component.name == 'Stepper');

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

/// The steppers the open story draws.
Iterable<StratumStepper> _steppers(WidgetTester tester) =>
    tester.widgetList<StratumStepper>(find.byType(StratumStepper));

void main() {
  test('the Stepper page sits in the Form section', () {
    expect(_page.path, CatalogSection.form.label);
  });

  test('the Playground has one knob per constructor param but the change '
      'callback, and a switch for the remove callback', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'value',
        'min',
        'max',
        'step',
        'unit',
        'label',
        'errorText',
        'warningText',
        'successText',
        'style',
        'size',
        'customWidth',
        'customHeight',
        'disabled',
        'removable',
      ],
    );
  });

  testWidgets('the style knob picks the style the Playground stepper draws', (
    tester,
  ) async {
    await openStory<StratumStepper>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'style': 'shaded'},
      catalog: _catalog,
    );

    expect(_steppers(tester).single.style, StratumFieldStyle.shaded);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the range knobs hand their bounds to the Playground stepper', (
    tester,
  ) async {
    await openStory<StratumStepper>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'min': '1', 'max': '10', 'step': '2'},
      catalog: _catalog,
    );

    final stepper = _steppers(tester).single;
    expect([stepper.min, stepper.max, stepper.step], [1, 10, 2]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a value outside the range knobs shows the nearest bound with no '
      'error', (tester) async {
    await openStory<StratumStepper>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'value': '50', 'max': '10'},
      catalog: _catalog,
    );

    expect(_steppers(tester).single.value, 10);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the status knobs hand their text to the Playground stepper', (
    tester,
  ) async {
    await openStory<StratumStepper>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'errorText': 'Over what the room sleeps'},
      catalog: _catalog,
    );

    expect(_steppers(tester).single.errorText, 'Over what the room sleeps');
    expect(
      find.descendant(
        of: find.byType(StratumStepper),
        matching: find.text('Over what the room sleeps'),
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('stepping in the Playground reports onChanged', (tester) async {
    await openStory<StratumStepper>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    await tester.tap(
      find.descendant(
        of: find.byType(StratumStepper),
        matching: find.byIcon(PhosphorIconsRegular.plus),
      ),
    );
    await tester.pump();

    expect(find.text('onChanged called'), findsOneWidget);
    expect(_steppers(tester).single.value, 4);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the delete switch turns the minus into a trash that reports '
      'onRemovePressed at the minimum', (tester) async {
    await openStory<StratumStepper>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'value': '1', 'min': '1', 'removable': 'true'},
      catalog: _catalog,
    );

    final trash = find.descendant(
      of: find.byType(StratumStepper),
      matching: find.byIcon(PhosphorIconsRegular.trash),
    );
    expect(trash, findsOneWidget);
    await tester.tap(trash);
    await tester.pump();

    expect(find.text('onRemovePressed called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws both styles, every status, and '
      'delete mode', (tester) async {
    await openStory<StratumStepper>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    expect(
      {for (final stepper in _steppers(tester)) stepper.style},
      {...StratumFieldStyle.values},
    );
    final steppers = _steppers(tester);
    expect(steppers.any((stepper) => stepper.errorText != null), isTrue);
    expect(steppers.any((stepper) => stepper.warningText != null), isTrue);
    expect(steppers.any((stepper) => stepper.successText != null), isTrue);
    expect(steppers.any((stepper) => stepper.disabled), isTrue);
    expect(steppers.any((stepper) => stepper.step == 0.5), isTrue);
    expect(steppers.any((stepper) => stepper.onRemovePressed != null), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the stepper', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumStepper>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumStepper>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Error · The ⚠ glyph and a message under the box',
      'Warning · The ⚠ glyph and a message under the box',
      'Success · The ✓ glyph and a message under the box',
      'Disabled · A dimmed box that takes no focus',
      'At the minimum · The minus button dims and stays visible',
      'Delete mode · A trash glyph in place of the minus at the minimum',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Keyboard and focus scenario lists the press and hold '
      'alternative', (tester) async {
    await openAccessibilityScenario<StratumStepper>(
      tester,
      _page,
      StoryNames.keyboardAndFocus,
    );

    expect(find.textContaining('Press and hold a button'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  for (final MapEntry(key: name, value: expected) in {
    'E-commerce - quantity in a cart row': (1, null, true),
    'Travel - guests on a booking': (1, 4, false),
    'Office - nights in a room booking': (1, 14, false),
  }.entries) {
    testWidgets('the Example scenario "$name" draws one stepper with its '
        'range', (tester) async {
      await openScenario<StratumStepper>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      final stepper = _steppers(tester).single;
      expect(
        (stepper.min, stepper.max, stepper.onRemovePressed != null),
        (expected.$1, expected.$2, expected.$3),
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
}
