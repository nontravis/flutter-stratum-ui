import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

/// Opens the Figma gallery of [page] in English on a [window] window.
Future<void> openGallery<T extends Widget>(
  WidgetTester tester,
  Component page, {
  String window = 'desktop',
}) => openScenario<T>(
  tester,
  '${page.fullPath}/${StoryNames.example}',
  figmaExamplesScenarioName,
  toolbar: {
    'viewport': {'name': window},
    'locale': const {'name': 'en'},
  },
  catalog: [page],
);

/// The captions of the open gallery, in order.
Iterable<String> captionsOf(WidgetTester tester) => tester
    .widget<ExampleGallery>(find.byType(ExampleGallery))
    .examples
    .map((example) => example.caption);

/// Scrolls [finder] into view and taps it.
Future<void> press(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}
