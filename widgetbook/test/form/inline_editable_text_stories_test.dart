import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/form/editable_text/inline_editable_text.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/form/inline_editable_text.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumInlineEditableTextComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Inline editable text',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

/// The fields the open story draws.
Iterable<StratumInlineEditableText> _fields(WidgetTester tester) =>
    tester.widgetList<StratumInlineEditableText>(
      find.byType(StratumInlineEditableText),
    );

void main() {
  test('the Inline editable text page sits in the Form section', () {
    expect(_page.path, CatalogSection.form.label);
  });

  test('the Playground has one knob per constructor param but the submit '
      'callback', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'text',
        'placeholder',
        'semanticLabel',
        'errorText',
        'warningText',
        'successText',
        'style',
        'customWidth',
        'customHeight',
        'disabled',
      ],
    );
  });

  testWidgets('the style knob picks the style the Playground field draws', (
    tester,
  ) async {
    await openStory<StratumInlineEditableText>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'style': 'shaded'},
      catalog: _catalog,
    );

    expect(_fields(tester).single.style, StratumFieldStyle.shaded);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the status knobs hand their text to the Playground field', (
    tester,
  ) async {
    await openStory<StratumInlineEditableText>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      knobs: {'errorText': 'This name is taken'},
      catalog: _catalog,
    );

    expect(_fields(tester).single.errorText, 'This name is taken');
    expect(
      find.descendant(
        of: find.byType(StratumInlineEditableText),
        matching: find.text('This name is taken'),
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('committing an edit in the Playground reports onSubmitted and '
      'shows the new text', (tester) async {
    await openStory<StratumInlineEditableText>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: _catalog,
    );

    await tester.tap(find.byType(StratumInlineEditableText));
    await tester.pump();
    await tester.enterText(
      find.descendant(
        of: find.byType(StratumInlineEditableText),
        matching: find.byType(EditableText),
      ),
      'Launch plan',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(find.text('onSubmitted called'), findsOneWidget);
    expect(_fields(tester).single.text, 'Launch plan');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws both styles and every status', (
    tester,
  ) async {
    await openStory<StratumInlineEditableText>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    expect(
      {for (final field in _fields(tester)) field.style},
      {...StratumFieldStyle.values},
    );
    final fields = _fields(tester);
    expect(fields.any((field) => field.errorText != null), isTrue);
    expect(fields.any((field) => field.warningText != null), isTrue);
    expect(fields.any((field) => field.successText != null), isTrue);
    expect(fields.any((field) => field.disabled), isTrue);
    expect(fields.any((field) => field.text.isEmpty), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story shows each style at rest, focused, and '
      'editing, and a tap moves the edit to the field beside it', (
    tester,
  ) async {
    await openStory<StratumInlineEditableText>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );
    await tester.pump();

    Finder cell(String state, StratumFieldStyle style) =>
        find.byKey(ValueKey('$state-${style.name}'));
    FullWidgetState ring(String state, StratumFieldStyle style) => tester
        .widget<StratumFocusBorder>(
          find.descendant(
            of: cell(state, style),
            matching: find.byType(StratumFocusBorder),
          ),
        )
        .state;
    Finder editor(String state, StratumFieldStyle style) => find.descendant(
      of: cell(state, style),
      matching: find.byType(EditableText),
    );

    for (final style in StratumFieldStyle.values) {
      expect(cell('rest', style), findsOneWidget);
      expect(cell('focused', style), findsOneWidget);
      expect(cell('editing', style), findsOneWidget);
    }
    const outline = StratumFieldStyle.outline;
    expect(ring('rest', outline), FullWidgetState.normal);
    expect(ring('focused', outline), FullWidgetState.focused);
    expect(editor('focused', outline), findsNothing);

    await tester.tap(
      find.descendant(
        of: cell('editing', outline),
        matching: find.byType(StratumInlineEditableText),
      ),
    );
    await tester.pumpAndSettle();

    expect(editor('editing', outline), findsOneWidget);
    expect(ring('editing', outline), FullWidgetState.focused);
    expect(ring('focused', outline), FullWidgetState.normal);
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the field', (tester) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumInlineEditableText>(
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
    await openAccessibilityScenario<StratumInlineEditableText>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Error · The ⚠ glyph and a message under the text',
      'Warning · The ⚠ glyph and a message under the text',
      'Success · The ✓ glyph and a message under the text',
      'Disabled · Dimmed text that takes no focus',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Keyboard and focus scenario lists the tap alternative', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumInlineEditableText>(
      tester,
      _page,
      StoryNames.keyboardAndFocus,
    );

    expect(find.textContaining('Tab to the text'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  for (final name in [
    'Project management - renaming a board',
    'Chat - naming a group',
    'E-commerce - renaming a wish list',
  ]) {
    testWidgets('the Example scenario "$name" draws one field', (tester) async {
      await openScenario<StratumInlineEditableText>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(_fields(tester).single.onSubmitted, isNotNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
