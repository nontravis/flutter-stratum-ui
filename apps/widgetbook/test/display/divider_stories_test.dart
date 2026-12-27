import 'package:flutter_stratum_ui/src/components/display/divider/divider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/divider.stories.dart' as stories;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';

final _page = stories.StratumDividerComponent;

Future<void> _openGallery(WidgetTester tester) => openScenario<StratumDivider>(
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
      [
        'Two parts of a page',
        'A time in a conversation',
        'Add a section here',
        'A date in a conversation',
        'More of a long list',
        'Remove a row',
        'Where a reader is in a list',
        'Two groups of tools',
        'Two ways to sign in',
      ],
    );
  });

  testWidgets('each divider keeps the length Figma draws', (tester) async {
    await _openGallery(tester);

    final dividers = find.byType(StratumDivider).evaluate().toList();
    final sizes = [
      for (final element in dividers)
        (axis: (element.widget as StratumDivider).axis, size: element.size!),
    ];
    expect([
      for (final divider in sizes)
        if (divider.axis == Axis.horizontal) divider.size.width,
    ], List.filled(7, 280.0));
    expect(
      [
        for (final divider in sizes)
          if (divider.axis == Axis.vertical) divider.size.height,
      ],
      [24.0, 120.0],
    );
  });
}
