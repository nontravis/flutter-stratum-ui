import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_forward_button/back_forward_button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/close_drawer_button/close_drawer_button.dart';
import 'package:flutter_stratum_ui/src/components/control/filter_button/filter_button.dart';
import 'package:flutter_stratum_ui/src/components/control/sort_button/sort_button.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/search_top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/navigation/search_top_navigation.stories.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';

final _catalog = <Component>[StratumSearchTopNavigationComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Search top navigation',
);

/// The toolbar setting that gives the stage the width of a desktop window.
const _desktopStage = {
  'viewport': {'name': 'desktop'},
};

/// The variants of the Figma set: the window size, position, and width each
/// draws.
const _figmaVariants = {
  (WindowSize.mobile, StratumTopNavigationPosition.normal, true),
  (WindowSize.mobile, StratumTopNavigationPosition.normal, false),
  (WindowSize.desktop, StratumTopNavigationPosition.rightSide, true),
  (WindowSize.desktop, StratumTopNavigationPosition.rightSide, false),
};

String get _playground => '${_page.fullPath}/${StoryNames.playground}';

String get _variants => '${_page.fullPath}/${StoryNames.variants}';

String get _example => '${_page.fullPath}/${StoryNames.example}';

StratumSearchTopNavigation _bar(WidgetTester tester) =>
    tester.widget<StratumSearchTopNavigation>(
      find.byType(StratumSearchTopNavigation),
    );

Iterable<StratumSearchTopNavigation> _bars(WidgetTester tester) =>
    tester.widgetList<StratumSearchTopNavigation>(
      find.byType(StratumSearchTopNavigation, skipOffstage: false),
    );

void main() {
  testWidgets('the Variants story draws one bar for each Figma variant', (
    tester,
  ) async {
    await openStory<StratumSearchTopNavigation>(
      tester,
      _variants,
      catalog: _catalog,
    );

    final bars = _bars(tester);
    expect(bars, hasLength(_figmaVariants.length));
    expect({
      for (final bar in bars) (bar.windowSize, bar.position, bar.fullWidth),
    }, _figmaVariants);
    for (final bar in bars) {
      expect(bar.onBack, isNotNull);
      expect(bar.actions?.sortButton, isNotNull);
      expect(bar.actions?.filterButton, isNotNull);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws each slot at its Figma size', (
    tester,
  ) async {
    await openStory<StratumSearchTopNavigation>(
      tester,
      _variants,
      catalog: _catalog,
    );

    for (final bar in _bars(tester)) {
      expect(
        tester.getSize(find.byWidget(bar.actions!.right!)),
        const Size(77, 40),
        reason: '${bar.position.name} fullWidth=${bar.fullWidth}',
      );
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground at the normal position draws the back button at '
      'desktop size', (tester) async {
    await openStory<StratumSearchTopNavigation>(
      tester,
      _playground,
      knobs: {'windowSize': 'desktop', 'back': 'true'},
      toolbar: _desktopStage,
      catalog: _catalog,
    );

    expect(find.byType(StratumBackButton), findsOneWidget);
    expect(find.byType(StratumBackForwardButton), findsNothing);

    await pickKnob(tester, 'position', 'rightSide');
    expect(find.byType(StratumCloseDrawerButton), findsOneWidget);

    await pickKnob(tester, 'searchField', 'No icon');
    expect(tester.takeException(), isNull);
    expect(_bar(tester).searchField.leftItem, isNull);

    await pickKnob(tester, 'searchField', 'Search icon');
    expect(tester.takeException(), isNull);
    expect(_bar(tester).searchField.leftItem, isNotNull);

    await pickKnob(tester, 'actions', 'Sort, filter');
    expect(tester.takeException(), isNull);
    expect(find.byType(StratumSortButton), findsOneWidget);
    expect(find.byType(StratumFilterButton), findsOneWidget);

    await pickKnob(tester, 'actions', 'Every action');
    expect(tester.takeException(), isNull);
    expect(find.byType(StratumSortButton), findsOneWidget);
    expect(find.byType(StratumFilterButton), findsOneWidget);
    expect(find.byType(StratumCloseButton), findsOneWidget);
    expect(_bar(tester).actions?.right, isNotNull);
    expect(_bar(tester).actions?.moreButton, isNotNull);
    expect(_bar(tester).actions?.showSubMenu, isTrue);

    await pickKnob(tester, 'actions', 'None');
    expect(tester.takeException(), isNull);
    expect(_bar(tester).actions, isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows Back with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumSearchTopNavigation>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    expect(
      find.text('Back control · The arrow icon and the Back name'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground passes the full width and primary knobs to the '
      'bar', (tester) async {
    await openStory<StratumSearchTopNavigation>(
      tester,
      _playground,
      knobs: {'fullWidth': 'true', 'primary': 'false'},
      catalog: _catalog,
    );

    expect(_bar(tester).fullWidth, isTrue);
    expect(_bar(tester).primary, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Retail example searches products on a phone with sort and '
      'filter', (tester) async {
    await openScenario<StratumSearchTopNavigation>(
      tester,
      _example,
      'Retail - search products with sort and filter',
      catalog: _catalog,
    );

    final bar = _bar(tester);
    expect(bar.windowSize, WindowSize.mobile);
    expect(bar.searchField.placeholder, 'Search products');
    expect(bar.onBack, isNotNull);
    expect(bar.actions?.sortButton, isNotNull);
    expect(bar.actions?.filterButton, isNotNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Team chat example searches members at the right side', (
    tester,
  ) async {
    await openScenario<StratumSearchTopNavigation>(
      tester,
      _example,
      'Team chat - search members beside the page',
      catalog: _catalog,
    );

    final bar = _bar(tester);
    expect(bar.position, StratumTopNavigationPosition.rightSide);
    expect(bar.searchField.placeholder, 'Search members');
    expect(find.byType(StratumCloseDrawerButton), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Banking example searches inside a modal below the screen '
      'top', (tester) async {
    await openScenario<StratumSearchTopNavigation>(
      tester,
      _example,
      'Banking - search inside a modal',
      catalog: _catalog,
    );

    final bar = _bar(tester);
    expect(bar.primary, isFalse);
    expect(bar.searchField.placeholder, 'Search payees');
    expect(bar.onBack, isNotNull);
    await tester.pumpWidget(const SizedBox());
  });
}
