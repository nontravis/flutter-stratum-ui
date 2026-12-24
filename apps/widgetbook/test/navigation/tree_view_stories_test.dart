import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_node.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_expand_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view_row.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/navigation/tree_view.stories.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_catalog_path.dart';
import '../support/open_story.dart';

final _catalog = <Component>[StratumTreeViewComponent];

final _example = '${_catalog.single.fullPath}/${StoryNames.example}';

const _captions = [
  "A project's files, one folder loading",
  'The outline of a page builder',
  'A music library with file sizes',
  'Mail folders with unread counts',
];

/// The closed folders each tree starts with that can be opened.
const _closedFolders = [
  {'interactions'},
  {'section-4'},
  {
    'music/garageband',
    'music/itunes/album-artwork',
    'music/itunes/itunes-music',
    'music/itunes/mobile-applications',
    'pictures',
  },
  <String>{},
];

Future<void> _open(
  WidgetTester tester, {
  Map<String, Map<String, String>> toolbar = const {},
}) => openScenario<StratumTreeView>(
  tester,
  _example,
  figmaExamplesScenarioName,
  toolbar: toolbar,
  catalog: _catalog,
);

Finder _tree(int index) => find.byType(StratumTreeView).at(index);

StratumTreeView _view(WidgetTester tester, int index) =>
    tester.widget<StratumTreeView>(_tree(index));

Finder _row(int index, String label) => find.descendant(
  of: _tree(index),
  matching: find.byWidgetPredicate(
    (widget) => widget is TreeViewRow && widget.label == label,
  ),
);

IconData? _iconOf(WidgetTester tester, int index, String label) =>
    (tester.widget<TreeViewRow>(_row(index, label)).icon as Icon?)?.icon;

/// Brings the whole tree on screen, then taps [finder] inside it; revealing
/// the row itself would also scroll the tree's own rows out of the window.
Future<void> _tap(WidgetTester tester, int index, Finder finder) async {
  await tester.ensureVisible(_tree(index));
  await settleCatalog(tester);
  await tester.tap(finder);
  await settleCatalog(tester);
}

Future<void> _tapChevron(WidgetTester tester, int index, String label) => _tap(
  tester,
  index,
  find.descendant(
    of: _row(index, label),
    matching: find.byType(TreeExpandButton),
  ),
);

Future<void> _tapLabel(WidgetTester tester, int index, String label) => _tap(
  tester,
  index,
  find.descendant(of: _row(index, label), matching: find.text(label)),
);

Iterable<StratumTreeNode> _allNodes(List<StratumTreeNode> nodes) sync* {
  for (final node in nodes) {
    yield node;
    yield* _allNodes(node.children);
  }
}

void main() {
  testWidgets('the Example story draws the four Figma trees in order', (
    tester,
  ) async {
    await _open(tester);

    final gallery = tester.widget<ExampleGallery>(find.byType(ExampleGallery));
    expect(gallery.examples.map((example) => example.caption), _captions);
    expect(find.byType(StratumTreeView), findsNWidgets(4));
    for (final caption in _captions) {
      expect(find.text(caption), findsOneWidget);
    }
  });

  testWidgets('each tree shows every drawn row without scrolling', (
    tester,
  ) async {
    for (final viewport in ['mobile', 'desktop']) {
      await _open(
        tester,
        toolbar: {
          'viewport': {'name': viewport},
        },
      );

      for (var i = 0; i < 4; i++) {
        final reason = '$viewport, ${_captions[i]}';
        final scrollable = tester.state<ScrollableState>(
          find
              .descendant(of: _tree(i), matching: find.byType(Scrollable))
              .first,
        );
        expect(scrollable.position.axis, Axis.vertical, reason: reason);
        expect(scrollable.position.maxScrollExtent, 0, reason: reason);
        expect(tester.getSize(_tree(i)).width, 280, reason: reason);
      }
    }
  });

  testWidgets('a closed folder holds something to open', (tester) async {
    await _open(tester);

    for (var i = 0; i < 4; i++) {
      final view = _view(tester, i);
      final nodes = _allNodes(view.nodes).toList();
      for (final node in nodes) {
        if (node.expandable && !node.loading) {
          expect(node.children, isNotEmpty, reason: node.id);
        }
      }
      final closed = {
        for (final node in nodes)
          if (!node.loading &&
              node.children.isNotEmpty &&
              !view.expandedIds.contains(node.id))
            node.id,
      };
      expect(closed, _closedFolders[i], reason: _captions[i]);
    }

    expect(_row(0, 'focus.ts'), findsNothing);
    expect(_iconOf(tester, 0, 'interactions'), PhosphorIconsLight.folder);

    await _tapChevron(tester, 0, 'interactions');

    expect(_row(0, 'focus.ts'), findsOneWidget);
    expect(_iconOf(tester, 0, 'interactions'), PhosphorIconsLight.folderOpen);
  });

  testWidgets('a folder that is still loading stays closed', (tester) async {
    await _open(tester);

    await _tapChevron(tester, 0, 'utils');

    expect(_view(tester, 0).expandedIds, isNot(contains('utils')));

    await _tapLabel(tester, 0, 'utils');

    expect(_view(tester, 0).expandedIds, isNot(contains('utils')));
    expect(_view(tester, 0).selectedId, 'utils');
    expect(_iconOf(tester, 0, 'utils'), PhosphorIconsLight.folder);
  });

  testWidgets('a tree keeps its open folders and picked row across a language '
      'switch', (tester) async {
    await _open(
      tester,
      toolbar: {
        'locale': {'name': 'en'},
      },
    );
    await _tapChevron(tester, 0, 'interactions');
    await _tapLabel(tester, 0, 'focus.ts');

    catalogState(tester).updateQueryGroup('locale', QueryGroup({'name': 'th'}));
    await settleCatalog(tester);

    expect(Localizations.localeOf(tester.element(_tree(0))).languageCode, 'th');
    expect(_view(tester, 0).expandedIds, contains('interactions'));
    expect(_view(tester, 0).selectedId, 'interactions/focus.ts');
  });

  testWidgets('at text scale 2 a tree scrolls inside its box', (tester) async {
    await _open(
      tester,
      toolbar: {
        'viewport': {'name': 'mobile'},
        'text-scale': {'factor': '2.00'},
      },
    );

    final scrollable = tester.state<ScrollableState>(
      find.descendant(of: _tree(2), matching: find.byType(Scrollable)).first,
    );
    expect(scrollable.position.maxScrollExtent, greaterThan(0));
    expect(tester.takeException(), isNull);
  });
}
