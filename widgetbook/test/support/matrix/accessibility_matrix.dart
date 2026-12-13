import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/widgetbook.dart' show Component;

import '../catalog_pages.dart';
import '../open_story.dart';

/// The toolbar settings every Accessibility scenario opens under: the mobile
/// window in Thai.
const _toolbar = {
  'viewport': {'name': 'mobile'},
  'locale': {'name': 'th'},
};

/// One Accessibility scenario of a component page.
class AccessibilityCase {
  const AccessibilityCase(this.page, this.scenario);

  final Component page;
  final String scenario;

  String get description =>
      '${page.fullPath} Accessibility "$scenario" opens without an error '
      'and comes to rest on mobile in Thai';
}

/// Every Accessibility scenario of each page of [pages] that has a story set
/// and needs no browser.
List<AccessibilityCase> accessibilityCases(List<Component> pages) => [
  for (final page in pages)
    if (!isFoundation(page) &&
        !isTileGridPage(page) &&
        !needsBrowser(page.fullPath))
      for (final scenario in StoryNames.accessibilityScenarios)
        AccessibilityCase(page, scenario),
];

/// Registers one test per Accessibility case of [pages] that opens the
/// scenario without an error and, unless the page loops on purpose, at rest.
void accessibilityScenariosMatrix(List<Component> pages) {
  for (final accessibilityCase in accessibilityCases(pages)) {
    final page = accessibilityCase.page;
    testWidgets(accessibilityCase.description, (tester) async {
      // The scene's root `Builder`: this test checks errors, not the
      // page's centerpiece, which each page's own test names.
      await openAccessibilityScenario<Builder>(
        tester,
        page,
        accessibilityCase.scenario,
        toolbar: _toolbar,
        catalog: [page],
      );
      final error = tester.takeException();
      final isBusy = tester.binding.hasScheduledFrame;
      await tester.pumpWidget(const SizedBox());
      await tester.pump(noticeCloseTime);

      expect(error, isNull);
      if (!loopsOnPurpose(page.fullPath, accessibilityCase.scenario)) {
        expect(isBusy, isFalse, reason: 'a frame is still scheduled');
      }
    });
  }
}
