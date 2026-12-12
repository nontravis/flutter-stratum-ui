import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/components/form/common/clear_button.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/form/text_input.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumTextInputComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Text input',
);

Story _story(String name) =>
    _page.stories.singleWhere((story) => story.name == name);

/// The text inputs the open story draws.
Iterable<StratumTextInput> _inputs(WidgetTester tester) =>
    tester.widgetList<StratumTextInput>(find.byType(StratumTextInput));

/// The editable text inside the text input, not the knob panel's.
final _editable = find.descendant(
  of: find.byType(StratumTextInput),
  matching: find.byType(EditableText),
);

/// The one text input the Playground draws, with [knobs] picked.
Future<StratumTextInput> _playground(
  WidgetTester tester, {
  Map<String, String> knobs = const {},
}) async {
  await openStory<StratumTextInput>(
    tester,
    '${_page.fullPath}/${StoryNames.playground}',
    knobs: knobs,
    catalog: _catalog,
  );
  return _inputs(tester).single;
}

void main() {
  test('the Text input page sits in the Form section', () {
    expect(_page.path, CatalogSection.form.label);
  });

  test('the Playground has one knob per constructor param but the controller, '
      'the focus node, and the callbacks', () {
    expect(
      [for (final arg in _story(StoryNames.playground).args.safeList) arg.name],
      [
        'placeholder',
        'label',
        'helperText',
        'errorText',
        'warningText',
        'successText',
        'isRequired',
        'isClearable',
        'leftItem',
        'rightItem',
        'shortcut',
        'keyboardType',
        'textInputAction',
        'obscureText',
        'autofillHints',
        'inputFormatters',
        'autofocus',
        'readOnly',
        'clearButtonLabel',
        'loadingLabel',
        'style',
        'size',
        'customWidth',
        'customHeight',
        'disabled',
        'loading',
      ],
    );
  });

  testWidgets('the style knob picks the style the Playground input draws', (
    tester,
  ) async {
    final input = await _playground(tester, knobs: {'style': 'shaded'});

    expect(input.style, StratumFieldStyle.shaded);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the size knob picks the size the Playground input draws', (
    tester,
  ) async {
    final input = await _playground(tester, knobs: {'size': 'small'});

    expect(input.size, WidgetSize.small);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the status knobs hand their text to the Playground input', (
    tester,
  ) async {
    final input = await _playground(
      tester,
      knobs: {'errorText': 'Enter a full address, such as name@example.com'},
    );

    expect(input.errorText, 'Enter a full address, such as name@example.com');
    expect(
      find.descendant(
        of: find.byType(StratumTextInput),
        matching: find.text('Enter a full address, such as name@example.com'),
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the state knobs reach the Playground input', (tester) async {
    final input = await _playground(
      tester,
      knobs: {
        'isRequired': 'true',
        'isClearable': 'true',
        'obscureText': 'true',
        'readOnly': 'true',
        'disabled': 'true',
        'loading': 'true',
      },
    );

    expect(input.isRequired, isTrue);
    expect(input.isClearable, isTrue);
    expect(input.obscureText, isTrue);
    expect(input.readOnly, isTrue);
    expect(input.disabled, isTrue);
    expect(input.loading, isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the item knobs pick the kind each side draws', (tester) async {
    final none = await _playground(tester);
    expect(none.leftItem, isNull);
    expect(none.rightItem, isNull);
    await tester.pumpWidget(const SizedBox());

    final prefix = await _playground(
      tester,
      knobs: {'leftItem': 'Prefix', 'rightItem': 'Button'},
    );
    expect(prefix.leftItem, isA<StratumTextInputLeftPrefix>());
    expect(prefix.rightItem, isA<StratumTextInputRightButton>());
    await tester.pumpWidget(const SizedBox());

    final acting = await _playground(
      tester,
      knobs: {'leftItem': 'Acting icon', 'rightItem': 'Acting icon'},
    );
    expect((acting.leftItem as StratumTextInputLeftIcon).onPressed, isNotNull);
    expect(
      (acting.rightItem as StratumTextInputRightIcon).onPressed,
      isNotNull,
    );
    await tester.pumpWidget(const SizedBox());

    final plain = await _playground(
      tester,
      knobs: {'leftItem': 'Icon', 'rightItem': 'Suffix'},
    );
    expect((plain.leftItem as StratumTextInputLeftIcon).onPressed, isNull);
    expect(plain.rightItem, isA<StratumTextInputRightSuffix>());
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('typing in the Playground reports onChanged', (tester) async {
    await _playground(tester);

    await tester.enterText(_editable, 'Hello');
    await tester.pump();

    expect(find.text('onChanged called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('submitting in the Playground reports onSubmitted', (
    tester,
  ) async {
    await _playground(tester);

    await tester.tap(_editable);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    expect(find.text('onSubmitted called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('clearing in the Playground reports onCleared', (tester) async {
    await _playground(tester, knobs: {'isClearable': 'true'});

    await tester.enterText(_editable, 'Hello');
    await tester.pump();
    await tester.tap(find.byType(ClearButton));
    await tester.pump();

    expect(find.text('onCleared called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws both styles, every size, and every '
      'item kind', (tester) async {
    await openStory<StratumTextInput>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final inputs = _inputs(tester);
    expect(
      {for (final input in inputs) input.style},
      {...StratumFieldStyle.values},
    );
    expect(
      {for (final input in inputs) input.size},
      {null, WidgetSize.small, WidgetSize.medium, WidgetSize.large},
    );
    expect(inputs.any((input) => input.errorText != null), isTrue);
    expect(inputs.any((input) => input.warningText != null), isTrue);
    expect(inputs.any((input) => input.successText != null), isTrue);
    expect(inputs.any((input) => input.disabled), isTrue);
    expect(inputs.any((input) => input.loading), isTrue);
    expect(inputs.any((input) => input.readOnly), isTrue);
    expect(inputs.any((input) => input.obscureText), isTrue);
    expect(inputs.any((input) => input.isRequired), isTrue);
    expect(inputs.any((input) => input.isClearable), isTrue);
    expect(inputs.any((input) => input.shortcut != null), isTrue);
    expect(
      inputs.any((input) => input.leftItem is StratumTextInputLeftIcon),
      isTrue,
    );
    expect(
      inputs.any((input) => input.leftItem is StratumTextInputLeftPrefix),
      isTrue,
    );
    expect(
      inputs.any((input) => input.rightItem is StratumTextInputRightIcon),
      isTrue,
    );
    expect(
      inputs.any((input) => input.rightItem is StratumTextInputRightSuffix),
      isTrue,
    );
    expect(
      inputs.any((input) => input.rightItem is StratumTextInputRightButton),
      isTrue,
    );
    await tester.pumpWidget(const SizedBox());
  });

  test('the Accessibility story holds the nine scenarios', () {
    expect([
      for (final scenario in _story(StoryNames.accessibility).scenarios)
        scenario.name,
    ], StoryNames.accessibilityScenarios);
  });

  testWidgets('each Accessibility scenario draws the text input', (
    tester,
  ) async {
    for (final name in StoryNames.accessibilityScenarios) {
      await openAccessibilityScenario<StratumTextInput>(tester, _page, name);
      expect(tester.takeException(), isNull, reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumTextInput>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Error · The ⚠ glyph and a message under the box',
      'Warning · The ⚠ glyph and a message under the box',
      'Success · The ✓ glyph and a message under the box',
      'Disabled · The box dims and takes no pointer or focus',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  for (final MapEntry(key: name, value: matches)
      in <String, bool Function(StratumTextInput)>{
        'Sign-up - an email with a hint': (input) =>
            input.helperText != null && input.leftItem == null,
        'Checkout - a phone number with a clear button': (input) =>
            input.isClearable && input.leftItem is StratumTextInputLeftIcon,
        'Toolbar - a search field with its shortcut': (input) =>
            input.style == StratumFieldStyle.shaded && input.shortcut != null,
        'Shipping - a weight with its unit': (input) =>
            input.rightItem is StratumTextInputRightSuffix,
        'Developer - an API key with a copy button': (input) =>
            input.rightItem is StratumTextInputRightButton,
        'Contact form - a required field left empty': (input) =>
            input.isRequired && input.errorText != null,
        'Settings - a field the user may not edit': (input) => input.disabled,
      }.entries) {
    testWidgets('the Example scenario "$name" draws one text input of its '
        'kind', (tester) async {
      await openScenario<StratumTextInput>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        name,
        catalog: _catalog,
      );

      expect(matches(_inputs(tester).single), isTrue);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
