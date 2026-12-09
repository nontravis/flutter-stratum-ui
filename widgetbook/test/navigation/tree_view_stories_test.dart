import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_node.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/navigation/tree_view.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';

import '../support/open_story.dart';

final _page = stories.StratumTreeViewComponent;
final _catalog = [_page];

void main() {
  test('the Tree view page sits directly under Navigation', () {
    expect(_page.path, CatalogSection.navigation.label);
  });

  testWidgets(
    'the Tree view Playground draws the label of each top-level node',
    (tester) async {
      await openStory<StratumTreeView>(
        tester,
        '${_page.fullPath}/${StoryNames.playground}',
        catalog: _catalog,
      );

      expect(find.text('Pictures'), findsOneWidget);
      expect(find.text('Music'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('the Tree view Variants draw each size, the guide lines, and a '
      'disabled, a loading, and an expandable row', (tester) async {
    await openStory<StratumTreeView>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final trees = tester.widgetList<StratumTreeView>(
      find.byType(StratumTreeView),
    );
    expect(
      trees.map((tree) => tree.size).toSet(),
      containsAll([
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
        null,
      ]),
    );
    expect(trees.any((tree) => tree.showGuideLines), isTrue);
    for (final test in <bool Function(StratumTreeNode)>[
      (node) => node.disabled,
      (node) => node.loading,
      (node) => node.expandable,
    ]) {
      expect(trees.any((tree) => tree.nodes.any(test)), isTrue);
    }
    await tester.pumpWidget(const SizedBox());
  });

  for (final scenario in const [
    'Cloud storage - folders of a shared drive',
    'E-commerce - a category menu',
    'Project management - a folder that loads on open',
    'Banking - accounts grouped by branch',
  ]) {
    testWidgets('the Example scenario "$scenario" draws a tree that selects '
        'the row the user taps', (tester) async {
      await openScenario<StratumTreeView>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        scenario,
        catalog: _catalog,
      );

      final before = tester.widget<StratumTreeView>(
        find.byType(StratumTreeView),
      );
      final other = before.nodes
          .map((node) => node.id)
          .firstWhere((id) => id != before.selectedId);
      before.onSelected!(other);
      await tester.pump();

      expect(
        tester.widget<StratumTreeView>(find.byType(StratumTreeView)).selectedId,
        other,
      );
      await tester.pumpWidget(const SizedBox());
    });
  }
}
