import 'package:flutter_stratum_ui/src/components/display/badge_tag/status_indicator.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/status_indicator.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';

final _page = stories.StratumStatusIndicatorComponent;

Future<void> _openGallery(WidgetTester tester) =>
    openScenario<StratumStatusIndicator>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      figmaExamplesScenarioName,
      catalog: [_page],
    );

void main() {
  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await _openGallery(tester);

    expect(
      tester
          .widget<ExampleGallery>(find.byType(ExampleGallery))
          .examples
          .map((example) => example.caption),
      ['A canceled order', 'A delivered order', 'An order waiting for payment'],
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each status says its word beside its color', (tester) async {
    await _openGallery(tester);

    final statuses = tester
        .widgetList<StratumStatusIndicator>(find.byType(StratumStatusIndicator))
        .toList();
    expect(statuses.map((s) => (s.label, s.color)), [
      ('Canceled', ColorEnum.red),
      ('Delivered', ColorEnum.green),
      ('Awaiting payment', ColorEnum.amber),
    ]);
    expect(statuses.every((s) => s.size == WidgetSize.large), isTrue);
    await tester.pumpWidget(const SizedBox());
  });
}
