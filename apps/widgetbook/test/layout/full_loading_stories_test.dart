import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/layout/full_loading.stories.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

const _toolbar = {
  'viewport': {'name': 'mobile'},
  'locale': {'name': 'en'},
};

final _catalog = <Component>[FullLoadingPageComponent];

String _path(String story) => FullLoadingPageComponent.stories
    .singleWhere((other) => other.name == story)
    .path;

Future<void> _press(WidgetTester tester, String label) async {
  final button = find.widgetWithText(StratumButton, label);
  await tester.ensureVisible(button);
  await tester.pump();
  await tester.tap(button);
  await tester.pump();
}

/// Passes the wait before the look, then lets the layer build and fade in.
Future<void> _appear(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 250));
}

Future<void> _end(WidgetTester tester, Duration task) async {
  await tester.pump(task);
  await tester.pumpAndSettle();
  expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
}

Future<void> _openExample(WidgetTester tester, String scenario) =>
    openScenario<StratumButton>(
      tester,
      _path(StoryNames.example),
      scenario,
      toolbar: _toolbar,
      catalog: _catalog,
    );

void main() {
  testWidgets('the Playground task covers its stage until it ends', (
    tester,
  ) async {
    await openStory<FullLoadingPage>(
      tester,
      _path(StoryNames.playground),
      toolbar: _toolbar,
      catalog: _catalog,
    );
    await _press(tester, 'Start task');
    await _appear(tester);

    expect(find.text('Loading'), findsOneWidget);
    expect(
      find.widgetWithText(StratumButton, 'Start task').hitTestable(),
      findsNothing,
    );
    await _end(tester, const Duration(seconds: 3));
  });

  testWidgets('the fast save shows no layer', (tester) async {
    await _openExample(tester, 'Notes - a fast save that shows nothing');
    await _press(tester, 'Save note');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpAndSettle();

    expect(find.byType(StratumSpinnerIndeterminate), findsNothing);
  });

  testWidgets('the failing booking shows an error notice once the layer is '
      'gone', (tester) async {
    await _openExample(tester, 'Travel - a booking that fails');
    await _press(tester, 'Book now');
    await _appear(tester);
    await _end(tester, const Duration(seconds: 1));

    expect(
      find.text('The booking did not go through. Try again.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('two uploads draw one layer, the second until it ends, then the '
      'first', (tester) async {
    await _openExample(tester, 'Photo sharing - two uploads at once');
    await _press(tester, 'Upload two photos');
    await _appear(tester);

    expect(find.text('Photo 2'), findsOneWidget);
    expect(find.text('Photo 1'), findsNothing);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Photo 1'), findsOneWidget);
    await _end(tester, const Duration(seconds: 2));
  });
}
