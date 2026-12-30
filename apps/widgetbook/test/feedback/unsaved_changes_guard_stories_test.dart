import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal/alert_modal.dart';
import 'package:flutter_stratum_ui/src/components/feedback/unsaved_changes_guard/unsaved_changes_guard.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/feedback/unsaved_changes_guard.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';
import '../support/story_examples.dart';

const _toolbar = {
  'viewport': {'name': 'mobile'},
  'locale': {'name': 'en'},
};

final _catalog = <Component>[UnsavedChangesGuardComponent];

final _unsaved = find.text('Unsaved changes');
final _nothingToSave = find.text('Nothing to save');

Story _story(String name) => UnsavedChangesGuardComponent.stories.singleWhere(
  (story) => story.name == name,
);

Future<void> _openPlayground(WidgetTester tester) =>
    openStory<UnsavedChangesGuard>(
      tester,
      _story(StoryNames.playground).path,
      toolbar: _toolbar,
      catalog: _catalog,
    );

Future<void> _type(WidgetTester tester, String label, String text) async {
  final field = find.widgetWithText(StratumTextInput, label);
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

Future<void> _press(WidgetTester tester, String label) async {
  final button = find.widgetWithText(StratumButton, label);
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void _expectLeftUnasked() {
  expect(find.byType(StratumAlertModal), findsNothing);
  expect(find.widgetWithText(StratumButton, 'Open the form'), findsOneWidget);
}

void main() {
  testWidgets('a text typed and typed back leaves with no alert', (
    tester,
  ) async {
    await _openPlayground(tester);
    await _type(tester, 'Display name', 'Ann');
    expect(_unsaved, findsOneWidget);

    await _type(tester, 'Display name', '');
    expect(_nothingToSave, findsOneWidget);
    await _press(tester, 'Back');

    _expectLeftUnasked();
  });

  testWidgets('after Save, a text typed back to the saved one leaves with no '
      'alert', (tester) async {
    await _openPlayground(tester);
    await _type(tester, 'Display name', 'Ann');
    await _press(tester, 'Save');
    await _type(tester, 'Display name', '');
    expect(_unsaved, findsOneWidget);

    await _type(tester, 'Display name', 'Ann');
    expect(_nothingToSave, findsOneWidget);
    await _press(tester, 'Back');

    _expectLeftUnasked();
  });

  testWidgets('a form stays unsaved until its last changed field is typed '
      'back', (tester) async {
    await openScenario<UnsavedChangesGuard>(
      tester,
      _story(StoryNames.example).path,
      storyExamples(_story(StoryNames.example)).first.name,
      toolbar: _toolbar,
      catalog: _catalog,
    );
    await _type(tester, 'Recipient account', '123');
    await _type(tester, 'Amount (THB)', '50');

    await _type(tester, 'Amount (THB)', '');
    expect(_unsaved, findsOneWidget);

    await _type(tester, 'Recipient account', '');
    expect(_nothingToSave, findsOneWidget);
  });
}
