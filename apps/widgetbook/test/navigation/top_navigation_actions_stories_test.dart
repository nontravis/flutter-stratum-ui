import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/search_top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/title_top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_actions.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/navigation/top_navigation_actions.stories.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumTopNavigationActionsComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Top navigation actions',
);

String get _playground => '${_page.fullPath}/${StoryNames.playground}';

String get _variants => '${_page.fullPath}/${StoryNames.variants}';

String get _example => '${_page.fullPath}/${StoryNames.example}';

/// The knobs that turn every part on.
const _everyPart = {
  'searchButton': 'Search button',
  'sortButton': 'Sort button',
  'filterButton': 'Filter button',
  'right': 'slot',
  'moreButton': 'More button',
  'closeButton': 'Close button',
  'showSubMenu': 'true',
};

StratumTopNavigationActions _actions(WidgetTester tester) =>
    tester.widget<StratumTopNavigationActions>(
      find.byType(StratumTopNavigationActions),
    );

/// The left edge of each part of the actions on the stage, in constructor
/// order.
List<double> _leftEdges(WidgetTester tester) {
  final actions = _actions(tester);
  return [
    for (final part in [
      actions.searchButton,
      actions.sortButton,
      actions.filterButton,
      actions.right,
      actions.moreButton,
      actions.closeButton,
    ])
      tester.getTopLeft(find.byWidget(part!)).dx,
    tester.getTopLeft(find.byType(StratumCaret)).dx,
  ];
}

/// The names of the parts of [actions] that hold a value.
Set<String> _partsOf(StratumTopNavigationActions actions) => {
  if (actions.searchButton != null) 'searchButton',
  if (actions.sortButton != null) 'sortButton',
  if (actions.filterButton != null) 'filterButton',
  if (actions.right != null) 'right',
  if (actions.moreButton != null) 'moreButton',
  if (actions.closeButton != null) 'closeButton',
  if (actions.showSubMenu) 'showSubMenu',
};

/// Asserts that each button of [actions] draws once.
void _expectDrawn(StratumTopNavigationActions actions) {
  for (final part in [
    actions.searchButton,
    actions.sortButton,
    actions.filterButton,
    actions.moreButton,
  ].nonNulls) {
    expect(find.byWidget(part), findsOneWidget, reason: '$part');
  }
}

void main() {
  testWidgets('the Variants story draws the Figma group at its size', (
    tester,
  ) async {
    await openStory<StratumTopNavigationActions>(
      tester,
      _variants,
      catalog: _catalog,
    );

    expect(find.text('TopNavigationActions · 40002867:532300'), findsOneWidget);
    expect(_partsOf(_actions(tester)), {
      'searchButton',
      'sortButton',
      'filterButton',
      'right',
    });
    expect(tester.getSize(find.byWidget(_actions(tester).right!)).width, 77);
    expect(
      tester.getSize(find.byType(StratumTopNavigationActions)),
      const Size(197, 40),
    );
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the High contrast scenario shows the disabled actions with '
      'their cue', (tester) async {
    await openAccessibilityScenario<StratumTopNavigationActions>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    expect(
      find.text('Disabled · Half opacity and no focus ring'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground draws every part in order', (tester) async {
    await openStory<StratumTopNavigationActions>(
      tester,
      _playground,
      knobs: _everyPart,
      catalog: _catalog,
    );

    final edges = _leftEdges(tester);
    expect(edges, orderedEquals([...edges]..sort()));
    expect(edges.toSet(), hasLength(edges.length));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the search and more stand-ins draw their icon in the color of '
      'the sort button', (tester) async {
    await openStory<StratumTopNavigationActions>(
      tester,
      _playground,
      knobs: _everyPart,
      catalog: _catalog,
    );

    final actions = _actions(tester);
    Color? iconColor(Widget part) => tester
        .widget<Icon>(
          find.descendant(of: find.byWidget(part), matching: find.byType(Icon)),
        )
        .color;
    final sort = iconColor(actions.sortButton!);
    expect(iconColor(actions.searchButton!), sort);
    expect(iconColor(actions.moreButton!), sort);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground draws the parts the other way under '
      'right-to-left text', (tester) async {
    await openStory<StratumTopNavigationActions>(
      tester,
      _playground,
      knobs: _everyPart,
      toolbar: {
        'right-to-left': {'enabled': 'true'},
      },
      catalog: _catalog,
    );

    final edges = _leftEdges(tester);
    expect(edges.reversed, orderedEquals([...edges]..sort()));
    expect(edges.toSet(), hasLength(edges.length));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Streaming example puts search and more in the right slot of '
      'a phone brand bar', (tester) async {
    await openScenario<StratumTopNavigation>(
      tester,
      _example,
      'Streaming - a phone brand bar',
      catalog: _catalog,
    );

    final bar = tester.widget<StratumTopNavigation>(
      find.byType(StratumTopNavigation),
    );
    expect(bar.brand, isNotNull);
    final label = tester.renderObject<RenderParagraph>(find.text('❖ Brand'));
    expect(
      label.size.width,
      greaterThanOrEqualTo(label.getMaxIntrinsicWidth(double.infinity)),
    );
    expect(bar.windowSize, WindowSize.mobile);
    expect(bar.right, isA<StratumTopNavigationActions>());
    final actions = bar.right! as StratumTopNavigationActions;
    expect(_partsOf(actions), {'searchButton', 'moreButton'});
    _expectDrawn(actions);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Shop example ends a desktop title bar with sort, filter, '
      'and more', (tester) async {
    await openScenario<StratumTitleTopNavigation>(
      tester,
      _example,
      'Shop - a title bar on a desktop window',
      catalog: _catalog,
    );

    final bar = tester.widget<StratumTitleTopNavigation>(
      find.byType(StratumTitleTopNavigation),
    );
    expect(bar.windowSize, WindowSize.desktop);
    expect(_partsOf(bar.actions!), {
      'sortButton',
      'filterButton',
      'moreButton',
    });
    _expectDrawn(bar.actions!);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Travel example ends a phone search bar with filter and '
      'more', (tester) async {
    await openScenario<StratumSearchTopNavigation>(
      tester,
      _example,
      'Travel - a search bar on a phone',
      catalog: _catalog,
    );

    final bar = tester.widget<StratumSearchTopNavigation>(
      find.byType(StratumSearchTopNavigation),
    );
    expect(bar.windowSize, WindowSize.mobile);
    expect(_partsOf(bar.actions!), {'filterButton', 'moreButton'});
    _expectDrawn(bar.actions!);
    await tester.pumpWidget(const SizedBox());
  });
}
