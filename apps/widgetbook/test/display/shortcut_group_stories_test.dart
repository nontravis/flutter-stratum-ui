import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/shortcut_group.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';

final _page = stories.StratumShortcutGroupComponent;

Future<void> _openGallery(WidgetTester tester) =>
    openScenario<StratumShortcutGroup>(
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
      ['Save every file', 'Save a copy on Windows'],
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each group draws the keys of its shortcut', (tester) async {
    await _openGallery(tester);

    final groups = tester
        .widgetList<StratumShortcutGroup>(find.byType(StratumShortcutGroup))
        .toList();
    expect(groups.map((g) => g.keys), [
      const [
        StratumKey.command(),
        StratumKey.option(),
        StratumKey.character('S'),
      ],
      const [
        StratumKey.control(),
        StratumKey.shift(),
        StratumKey.character('S'),
      ],
    ]);
    expect(groups.every((g) => g.size == WidgetSize.large), isTrue);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets("a screen reader reads each shortcut's name", (tester) async {
    await _openGallery(tester);

    // One node is the caption, the other the name of the keys.
    for (final name in ['Save every file', 'Save a copy on Windows']) {
      expect(find.bySemanticsLabel(name), findsNWidgets(2), reason: name);
    }
    await tester.pumpWidget(const SizedBox());
  });
}
