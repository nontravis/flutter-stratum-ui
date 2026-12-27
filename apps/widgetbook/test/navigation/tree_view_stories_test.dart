import 'package:flutter/foundation.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_expand_button_mode.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_node.dart';
import 'package:flutter_stratum_ui/src/components/common/model/tree_view/stratum_tree_row_tap_action.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_expand_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view.dart';
import 'package:flutter_stratum_ui/src/components/navigation/tree_view/tree_view_row.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/kit/variants_grid.dart';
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

final _playground = '${_catalog.single.fullPath}/${StoryNames.playground}';

final _variants = '${_catalog.single.fullPath}/${StoryNames.variants}';

const _variantCaptions = [
  '📐 size=LARGE, 🔢 items=3 · 56714:40378',
  '📐 size=MEDIUM, 🔢 items=3 · 56714:47212',
  '📐 size=SMALL, 🔢 items=3 · 56714:55380',
  '🚦 state=NORMAL, ✅ selected=False, 📐 size=LARGE · 55803:88970',
  '🚦 state=NORMAL, ✅ selected=False, 📐 size=MEDIUM · 55803:89048',
  '🚦 state=NORMAL, ✅ selected=False, 📐 size=SMALL · 55803:89126',
  '🚦 state=NORMAL, ✅ selected=True, 📐 size=LARGE · 55803:89678',
  '🚦 state=NORMAL, ✅ selected=True, 📐 size=MEDIUM · 55803:89758',
  '🚦 state=NORMAL, ✅ selected=True, 📐 size=SMALL · 55803:89838',
  '🚦 state=DISABLED, ✅ selected=False, 📐 size=LARGE · 55803:89204',
  '🚦 state=DISABLED, ✅ selected=False, 📐 size=MEDIUM · 55803:89282',
  '🚦 state=DISABLED, ✅ selected=False, 📐 size=SMALL · 55803:89360',
  '🚦 state=DISABLED, ✅ selected=True, 📐 size=LARGE · 40001560:318654',
  '🚦 state=DISABLED, ✅ selected=True, 📐 size=MEDIUM · 40001560:318666',
  '🚦 state=DISABLED, ✅ selected=True, 📐 size=SMALL · 40001560:318678',
];

const _figmaRowHeights = {
  WidgetSize.large: 48,
  WidgetSize.medium: 40,
  WidgetSize.small: 32,
};

/// The Variants cells that hold a Figma node id, with their captions checked.
List<VariantCell> _figmaCells(WidgetTester tester) {
  final cells = tester
      .widget<VariantsGrid>(find.byType(VariantsGrid))
      .sections
      .expand((section) => section.cells)
      .where((cell) => cell.caption.contains(' · '))
      .toList();
  expect(cells.map((cell) => cell.caption), _variantCaptions);
  return cells;
}

Finder _treeOfCell(VariantCell cell) => find.descendant(
  of: find.byWidget(cell.child),
  matching: find.byType(StratumTreeView),
);

ScrollPosition _scrollOf(WidgetTester tester, Finder tree) => tester
    .state<ScrollableState>(
      find.descendant(of: tree, matching: find.byType(Scrollable)).first,
    )
    .position;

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

  testWidgets('a folder that is still loading stays closed, and a tap on its '
      'row leaves the picked row', (tester) async {
    await _open(tester);
    await _tapLabel(tester, 0, 'styles.css');

    await _tapChevron(tester, 0, 'utils');

    expect(_view(tester, 0).expandedIds, isNot(contains('utils')));

    await _tapLabel(tester, 0, 'utils');

    expect(_view(tester, 0).expandedIds, isNot(contains('utils')));
    expect(_view(tester, 0).selectedId, 'styles.css');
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

  testWidgets('each tree starts with its drawn rows, selection, and guide '
      'lines', (tester) async {
    await _open(tester);

    final rows = [
      for (var i = 0; i < 4; i++)
        find
            .descendant(of: _tree(i), matching: find.byType(TreeViewRow))
            .evaluate()
            .length,
    ];
    final views = [for (var i = 0; i < 4; i++) _view(tester, i)];

    expect(rows, [8, 12, 11, 7]);
    expect(views.map((view) => view.selectedId), ['utils', null, null, 'sent']);
    expect(views.map((view) => view.showGuideLines), [
      true,
      true,
      false,
      false,
    ]);
    expect(views.map((view) => view.showExpandButton), [
      StratumTreeExpandButtonMode.always,
      StratumTreeExpandButtonMode.onHover,
      StratumTreeExpandButtonMode.onHover,
      StratumTreeExpandButtonMode.onHover,
    ]);
    expect(views.map((view) => view.rowTapAction), [
      StratumTreeRowTapAction.toggle,
      StratumTreeRowTapAction.select,
      StratumTreeRowTapAction.select,
      StratumTreeRowTapAction.select,
    ]);
  });

  testWidgets('the page builder tree puts the button after the welcome text '
      'beside the column of that text', (tester) async {
    await _open(
      tester,
      toolbar: {
        'locale': {'name': 'en'},
      },
    );

    double startOf(String label) => tester
        .getTopLeft(
          find.descendant(of: _tree(1), matching: find.text(label)).first,
        )
        .dx;
    double topOf(String label) => tester
        .getTopLeft(
          find.descendant(of: _tree(1), matching: find.text(label)).first,
        )
        .dy;
    expect(topOf('Button'), greaterThan(topOf('Welcome')));
    expect(startOf('Button'), startOf('Column'));
  });

  testWidgets('the Variants story draws the tree at each size and its row in '
      'each held state', (tester) async {
    try {
      for (final platform in [
        TargetPlatform.android,
        TargetPlatform.iOS,
        TargetPlatform.macOS,
      ]) {
        debugDefaultTargetPlatformOverride = platform;
        await openStory<VariantsGrid>(tester, _variants, catalog: _catalog);

        for (final cell in _figmaCells(tester)) {
          final reason = '$platform, ${cell.caption}';
          final tree = _treeOfCell(cell);
          final view = tester.widget<StratumTreeView>(tree);
          final size = WidgetSize.values.byName(
            RegExp(r'size=(\w+)').firstMatch(cell.caption)![1]!.toLowerCase(),
          );
          final rowCount = cell.caption.contains('items=3') ? 3 : 1;

          expect(view.size, size, reason: reason);
          expect(view.nodes, hasLength(rowCount), reason: reason);
          expect(
            view.nodes.map((node) => node.disabled),
            everyElement(cell.caption.contains('state=DISABLED')),
            reason: reason,
          );
          expect(
            view.selectedId,
            cell.caption.contains('selected=True')
                ? view.nodes.single.id
                : null,
            reason: reason,
          );
          expect(tester.getSize(tree).width, 280, reason: reason);
          final position = _scrollOf(tester, tree);
          expect(position.axis, Axis.vertical, reason: reason);
          expect(position.maxScrollExtent, 0, reason: reason);
          if (platform == TargetPlatform.macOS) {
            expect(
              tester.getSize(tree).height,
              rowCount * _figmaRowHeights[size]!,
              reason: reason,
            );
          }
        }
      }
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('at text scale 2 a Variants tree shows its rows whole', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      await openStory<VariantsGrid>(
        tester,
        _variants,
        toolbar: {
          'text-scale': {'factor': '2.00'},
        },
        catalog: _catalog,
      );

      for (final cell in _figmaCells(tester)) {
        final position = _scrollOf(tester, _treeOfCell(cell));
        expect(position.maxScrollExtent, 0, reason: cell.caption);
      }
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('the Playground hands its expand button and row tap knobs to '
      'the tree', (tester) async {
    await openStory<StratumTreeView>(
      tester,
      _playground,
      knobs: {'showExpandButton': 'always', 'rowTapAction': 'toggle'},
      catalog: _catalog,
    );

    final view = _view(tester, 0);
    expect(view.showExpandButton, StratumTreeExpandButtonMode.always);
    expect(view.rowTapAction, StratumTreeRowTapAction.toggle);
  });

  testWidgets('the Playground draws the open folder icon on an open folder '
      'only, until it closes', (tester) async {
    await openStory<StratumTreeView>(
      tester,
      _playground,
      knobs: {'expandedIds': 'Documents open'},
      catalog: _catalog,
    );
    IconData? iconOf(String id) =>
        (_allNodes(_view(tester, 0).nodes)
                    .singleWhere((node) => node.id == id)
                    .icon
                as Icon?)
            ?.icon;

    expect(iconOf('documents'), PhosphorIconsRegular.folderOpen);
    expect(iconOf('pictures'), PhosphorIconsRegular.folder);

    final documents = _view(tester, 0).nodes.first.label;
    await _tapChevron(tester, 0, documents);

    expect(iconOf('documents'), PhosphorIconsRegular.folder);
  });
}
