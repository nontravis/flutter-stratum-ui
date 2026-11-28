import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/components.g.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import 'support/catalog_pages.dart';
import 'support/open_story.dart';

/// The toolbar settings every Accessibility scenario opens under: the mobile
/// window in Thai.
const _toolbar = {
  'viewport': {'name': 'mobile'},
  'locale': {'name': 'th'},
};

void main() {
  for (final component in components) {
    if (isFoundation(component) ||
        isTileGridPage(component) ||
        needsBrowser(component.fullPath)) {
      continue;
    }
    for (final name in StoryNames.accessibilityScenarios) {
      testWidgets(
        '${component.fullPath} Accessibility "$name" opens without an error '
        'and comes to rest on mobile in Thai',
        (tester) async {
          // The scene's root `Builder`: this test checks errors, not the
          // page's centerpiece, which each page's own test names.
          await openAccessibilityScenario<Builder>(
            tester,
            component,
            name,
            toolbar: _toolbar,
          );
          final error = tester.takeException();
          final isBusy = tester.binding.hasScheduledFrame;
          await tester.pumpWidget(const SizedBox());
          await tester.pump(noticeCloseTime);

          expect(error, isNull);
          if (!loopsOnPurpose(component.fullPath)) {
            expect(isBusy, isFalse, reason: 'a frame is still scheduled');
          }
        },
      );
    }
  }
}
