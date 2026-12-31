import 'package:flutter_stratum_ui/src/components/display/avatar_group/stratum_avatar_group.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/avatar_group.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';

final _page = stories.StratumAvatarGroupComponent;

Future<void> _openGallery(WidgetTester tester) =>
    openScenario<StratumAvatarGroup>(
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
      ['People on a project', 'People in a meeting', 'Followers of a page'],
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each group counts the people it does not show', (tester) async {
    await _openGallery(tester);

    final groups = tester
        .widgetList<StratumAvatarGroup>(find.byType(StratumAvatarGroup))
        .toList();
    expect(groups.map((g) => g.members.length), [4, 3, 4]);
    expect(groups.map((g) => g.total), [13, null, 132]);
    expect(find.text('+9'), findsOneWidget);
    expect(find.text('99+'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the count of a group reports its press', (tester) async {
    await _openGallery(tester);

    await tester.tap(find.text('+9'));
    await tester.pump();

    expect(find.text('onPressed called'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
