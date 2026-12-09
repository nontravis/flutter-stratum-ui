import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/form/combobox/combobox.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/form/combobox.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumComboboxComponent];

final _page = _catalog.singleWhere((component) => component.name == 'Combobox');

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

/// The comboboxes the open story draws.
Iterable<StratumCombobox<String>> _boxes(WidgetTester tester) => tester
    .widgetList<StratumCombobox<String>>(find.byType(StratumCombobox<String>));

Finder get _field => find.descendant(
  of: find.byType(StratumCombobox<String>),
  matching: find.byType(EditableText),
);

void main() {
  test('the Combobox page sits in the Form section', () {
    expect(_page.path, CatalogSection.form.label);
  });

  test('the Playground has one knob per constructor param but the display '
      'function and the callbacks, then a switch for the clear callback', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'optionsBuilder',
        'value',
        'icon',
        'placeholder',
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
        'clearable',
      ],
    );
  });

  testWidgets('the style knob picks the style the Playground field draws', (
    tester,
  ) async {
    await openStory<StratumCombobox<String>>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'style': 'shaded'},
      catalog: _catalog,
    );

    expect(_boxes(tester).single.style, StratumFieldStyle.shaded);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the value knob fills the Playground field with its city', (
    tester,
  ) async {
    await openStory<StratumCombobox<String>>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'value': 'Berlin'},
      catalog: _catalog,
    );

    expect(_boxes(tester).single.value, 'Berlin');
    expect(tester.widget<EditableText>(_field).controller.text, 'Berlin');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the status knobs hand their text to the Playground field', (
    tester,
  ) async {
    await openStory<StratumCombobox<String>>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'errorText': 'Choose a city from the list'},
      catalog: _catalog,
    );

    expect(_boxes(tester).single.errorText, 'Choose a city from the list');
    expect(
      find.descendant(
        of: find.byType(StratumCombobox<String>),
        matching: find.text('Choose a city from the list'),
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('typing in the Playground lists the matching cities, and '
      'picking one reports onSelected', (tester) async {
    await openStory<StratumCombobox<String>>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    await tester.enterText(_field, 'be');
    await tester.pump();
    await tester.pump();
    expect(find.text('Berlin'), findsOneWidget);
    expect(find.text('Bern'), findsOneWidget);
    expect(find.text('Bangkok'), findsNothing);

    await tester.tap(find.text('Bern'));
    await tester.pump();
    await tester.pump();
    expect(find.text('onSelected called'), findsOneWidget);
    expect(_boxes(tester).single.value, 'Bern');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the No options preset shows the no-results row', (tester) async {
    await openStory<StratumCombobox<String>>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'optionsBuilder': 'No options'},
      catalog: _catalog,
    );

    await tester.enterText(_field, 'zzz');
    await tester.pump();
    await tester.pump();
    expect(find.text('No results'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws both styles and every status', (
    tester,
  ) async {
    await openStory<StratumCombobox<String>>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    expect(
      {for (final box in _boxes(tester)) box.style},
      {...StratumFieldStyle.values},
    );
    final boxes = _boxes(tester);
    expect(boxes.any((box) => box.errorText != null), isTrue);
    expect(boxes.any((box) => box.warningText != null), isTrue);
    expect(boxes.any((box) => box.successText != null), isTrue);
    expect(boxes.any((box) => box.onCleared != null), isTrue);
    expect(boxes.any((box) => box.icon != null), isTrue);
    expect(boxes.any((box) => box.disabled), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the combobox', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumCombobox<String>>(
        tester,
        _page,
        name,
      );
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumCombobox<String>>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Error · The ⚠ glyph and a message under the box',
      'Warning · The ⚠ glyph and a message under the box',
      'Success · The ✓ glyph and a message under the box',
      'Disabled · A dimmed box that takes no focus',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  for (final MapEntry(key: name, value: size) in {
    'Travel - where are you flying to': WidgetSize.large,
    'Checkout - shipping city': WidgetSize.medium,
    'Toolbar - filter by city': WidgetSize.small,
  }.entries) {
    testWidgets('the Example scenario "$name" draws one combobox at its '
        'size', (tester) async {
      await openScenario<StratumCombobox<String>>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(_boxes(tester).single.size, size);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
