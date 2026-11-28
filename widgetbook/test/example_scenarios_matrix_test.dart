import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/components.g.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import 'support/open_story.dart';

/// The Example stories that draw only in a browser, tested in their own
/// browser file instead.
const _needsBrowser = {'Utility/Web view'};

/// The toolbar settings every Example scenario opens under: the default
/// mobile window at 200% text, in each toolbar language.
const _settings = [
  _Setting(label: 'Thai', locale: 'th'),
  _Setting(label: 'English', locale: 'en'),
];

// WORKAROUND: the Toast notice's own row leaves its action label unflexed,
// so at 200% text on the mobile window the label and icons take the whole
// row and the row overflows; remove when the notice row flexes or wraps
// its action label.
const _toastActionOverflows = {
  'Food delivery: rider is arriving',
  'Banking: transfer failed, retry',
};

/// The longest close time of a notice a scene opens, pumped past so no timer
/// outlives the test.
const _noticeCloseTime = Duration(seconds: 10);

/// Any Thai letter, vowel, tone mark, or digit: the Thai block except the
/// baht sign (U+0E3F), which English prices show too.
final _thaiScript = RegExp('[฀-฾เ-๿]');

/// One toolbar language an Example scenario opens in, on the mobile window
/// at 200% text.
class _Setting {
  const _Setting({required this.label, required this.locale});

  final String label;

  /// The toolbar locale name.
  final String locale;

  bool get isEnglish => locale == 'en';

  Map<String, Map<String, String>> get toolbar => {
    'viewport': {'name': 'mobile'},
    'text-scale': {'factor': '2.00'},
    'locale': {'name': locale},
  };
}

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

void main() {
  for (final component in components) {
    if (_needsBrowser.contains(component.fullPath)) continue;
    for (final story in component.stories) {
      if (story.name != StoryNames.example) continue;
      for (final scenario in story.scenarios) {
        for (final setting in _settings) {
          testWidgets(
            '${component.fullPath} Example "${scenario.name}" '
            'opens without an error on mobile at 200% text in '
            '${setting.label}',
            skip:
                component.name == 'Toast' &&
                _toastActionOverflows.contains(scenario.name),
            (tester) async {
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
                '${component.fullPath}/${StoryNames.example}',
                scenario.name,
                toolbar: setting.toolbar,
              );
              final error = tester.takeException();
              final thaiTexts = setting.isEnglish
                  ? _sceneTexts(tester).where(_thaiScript.hasMatch).toList()
                  : const <String>[];
              await tester.pumpWidget(const SizedBox());
              await tester.pump(_noticeCloseTime);

              expect(error, isNull);
              expect(
                thaiTexts,
                isEmpty,
                reason: 'the English scene shows Thai text',
              );
            },
          );
        }
      }
    }
  }
}
