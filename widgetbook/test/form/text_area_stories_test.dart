import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/form/text_area/text_area.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/form/text_area.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumTextAreaComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Text area',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

/// The text areas the open story draws.
Iterable<StratumTextArea> _areas(WidgetTester tester) =>
    tester.widgetList<StratumTextArea>(find.byType(StratumTextArea));

void main() {
  test('the Text area page sits in the Form section', () {
    expect(_page.path, CatalogSection.form.label);
  });

  test('the Playground has one knob per constructor param but the controller, '
      'the focus node, and the change callback', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'placeholder',
        'label',
        'helperText',
        'errorText',
        'warningText',
        'successText',
        'semanticLabel',
        'minLines',
        'maxLines',
        'readOnly',
        'isResizable',
        'style',
        'customWidth',
        'customHeight',
        'disabled',
      ],
    );
  });

  testWidgets('the style knob picks the style the Playground text area draws', (
    tester,
  ) async {
    await openStory<StratumTextArea>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'style': 'shaded'},
      catalog: _catalog,
    );

    expect(_areas(tester).single.style, StratumFieldStyle.shaded);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the status knobs hand their text to the Playground text area', (
    tester,
  ) async {
    await openStory<StratumTextArea>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'errorText': 'Write at least 20 characters'},
      catalog: _catalog,
    );

    expect(_areas(tester).single.errorText, 'Write at least 20 characters');
    expect(
      find.descendant(
        of: find.byType(StratumTextArea),
        matching: find.text('Write at least 20 characters'),
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('typing in the Playground reports onChanged', (tester) async {
    await openStory<StratumTextArea>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    await tester.enterText(
      find.descendant(
        of: find.byType(StratumTextArea),
        matching: find.byType(EditableText),
      ),
      'Hello',
    );
    await tester.pump();

    expect(find.text('onChanged called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws both styles and every status', (
    tester,
  ) async {
    await openStory<StratumTextArea>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    expect(
      {for (final area in _areas(tester)) area.style},
      {...StratumFieldStyle.values},
    );
    final areas = _areas(tester);
    expect(areas.any((area) => area.errorText != null), isTrue);
    expect(areas.any((area) => area.warningText != null), isTrue);
    expect(areas.any((area) => area.successText != null), isTrue);
    expect(areas.any((area) => area.disabled), isTrue);
    expect(areas.any((area) => !area.isResizable), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the text area', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumTextArea>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumTextArea>(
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

  testWidgets('the Keyboard and focus scenario lists the drag alternative', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumTextArea>(
      tester,
      _page,
      StoryNames.keyboardAndFocus,
    );

    expect(find.textContaining('Drag the corner'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  for (final MapEntry(key: name, value: isResizable) in {
    'Chat - writing a reply': false,
    'Food delivery - a note for the rider': true,
    'Banking - disputing a charge': true,
  }.entries) {
    testWidgets('the Example scenario "$name" draws one text area that '
        '${isResizable ? 'resizes' : 'keeps its height'}', (tester) async {
      await openScenario<StratumTextArea>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(_areas(tester).single.isResizable, isResizable);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
