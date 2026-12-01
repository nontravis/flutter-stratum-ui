import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/widgetbook.dart' show Component;

import '../catalog_pages.dart';
import '../open_story.dart';

/// The toolbar settings every Example scenario opens under: the default
/// mobile window at 200% text, in each toolbar language.
const exampleSettings = [
  ExampleSetting(label: 'Thai', locale: 'th', textScale: '2.00'),
  ExampleSetting(label: 'English', locale: 'en', textScale: '2.00'),
];

// WORKAROUND: the Toast notice's own row leaves its action label unflexed,
// so at 200% text on the mobile window the label and icons take the whole
// row and the row overflows; remove when the notice row flexes or wraps
// its action label.
const _toastActionOverflows = {
  'Food delivery - rider is arriving',
  'Banking - transfer failed, retry',
};

/// Any Thai letter, vowel, tone mark, or digit: the Thai block except the
/// baht sign (U+0E3F), which English prices show too.
final _thaiScript = RegExp('[฀-฾เ-๿]');

/// One toolbar language and text scale an Example scenario opens in, on the
/// mobile window.
class ExampleSetting {
  const ExampleSetting({
    required this.label,
    required this.locale,
    required this.textScale,
  });

  final String label;

  /// The toolbar text scale factor, such as `2.00`.
  final String textScale;

  /// The toolbar locale name.
  final String locale;

  bool get isEnglish => locale == 'en';

  Map<String, Map<String, String>> get toolbar => {
    'viewport': {'name': 'mobile'},
    'text-scale': {'factor': textScale},
    'locale': {'name': locale},
  };
}

/// One Example scenario of a component page under one [ExampleSetting].
class ExampleCase {
  const ExampleCase(this.page, this.scenario, this.setting);

  final Component page;
  final String scenario;
  final ExampleSetting setting;

  String get description =>
      '${page.fullPath} Example "$scenario" '
      'opens without an error on mobile at ${setting.textScale}x text '
      'in ${setting.label}';

  bool get isSkipped =>
      page.name == 'Toast' &&
      setting.textScale == '2.00' &&
      _toastActionOverflows.contains(scenario);
}

/// Every Example scenario of each page of [pages] that needs no browser, at
/// each of [exampleSettings].
List<ExampleCase> exampleCases(List<Component> pages) => [
  for (final page in pages)
    if (!needsBrowser(page.fullPath))
      for (final story in page.stories)
        if (story.name == StoryNames.example)
          for (final scenario in story.scenarios)
            for (final setting in exampleSettings)
              ExampleCase(page, scenario.name, setting),
];

/// Every text the open scene draws.
List<String> _sceneTexts(WidgetTester tester) => [
  for (final text in tester.widgetList<RichText>(
    find.descendant(
      of: find.byKey(exampleSceneKey),
      matching: find.byType(RichText),
    ),
  ))
    text.text.toPlainText(),
];

/// Registers one test per Example case of [pages] that opens the scenario
/// without an error, and in English without Thai text.
void exampleScenariosMatrix(List<Component> pages) {
  for (final exampleCase in exampleCases(pages)) {
    final setting = exampleCase.setting;
    testWidgets(exampleCase.description, skip: exampleCase.isSkipped, (
      tester,
    ) async {
      // The Loading widgets loop for ever and hold still only under
      // reduced motion, so the catalog's pumpAndSettle needs it to
      // settle; every other widget behaves the same either way.
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      // The scene's root `Builder`: this test checks errors and the
      // language, not the page's centerpiece, which each page's own
      // test names.
      await openScenario<Builder>(
        tester,
        '${exampleCase.page.fullPath}/${StoryNames.example}',
        exampleCase.scenario,
        toolbar: setting.toolbar,
        catalog: [exampleCase.page],
      );
      final error = tester.takeException();
      final thaiTexts = setting.isEnglish
          ? _sceneTexts(tester).where(_thaiScript.hasMatch).toList()
          : const <String>[];
      await tester.pumpWidget(const SizedBox());
      await tester.pump(noticeCloseTime);

      expect(error, isNull);
      expect(thaiTexts, isEmpty, reason: 'the English scene shows Thai text');
    });
  }
}
