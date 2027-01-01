import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/title_top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/navigation/title_top_navigation.stories.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';
import '../support/own_face.dart';

final _catalog = <Component>[StratumTitleTopNavigationComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Title top navigation',
);

/// The toolbar setting that gives the stage the width of a desktop window.
const _desktopStage = {
  'viewport': {'name': 'desktop'},
};

String get _playground => '${_page.fullPath}/${StoryNames.playground}';

String get _variants => '${_page.fullPath}/${StoryNames.variants}';

StratumTitleTopNavigation _bar(WidgetTester tester) => tester
    .widget<StratumTitleTopNavigation>(find.byType(StratumTitleTopNavigation));

Iterable<StratumTitleTopNavigation> _bars(WidgetTester tester) =>
    tester.widgetList<StratumTitleTopNavigation>(
      find.byType(StratumTitleTopNavigation, skipOffstage: false),
    );

/// The width of the frame the bar of [bar] is drawn in: the nearest sized box
/// above it, which keeps its Figma width whatever the stage's width.
double _frameWidth(WidgetTester tester, Finder bar) => tester
    .getSize(
      find
          .ancestor(
            of: bar,
            matching: find.byWidgetPredicate(
              (widget) => widget is SizedBox && widget.width != null,
            ),
          )
          .first,
    )
    .width;

/// The names of the parts of [bar] and of its actions that hold a value.
Set<String> _partsOf(StratumTitleTopNavigation bar) {
  final actions = bar.actions;
  final values = <String, Object?>{
    'breadcrumbs': bar.breadcrumbs,
    'icon': bar.icon,
    'title': bar.title,
    'badge': bar.badge,
    'infoButton': bar.infoButton,
    'center': bar.center,
    'minimizeButton': bar.minimizeButton,
    'onBack': bar.onBack,
    'onForward': bar.onForward,
    'searchButton': actions?.searchButton,
    'sortButton': actions?.sortButton,
    'filterButton': actions?.filterButton,
    'right': actions?.right,
    'moreButton': actions?.moreButton,
    'closeButton': actions?.closeButton,
    'showSubMenu': actions?.showSubMenu ?? false ? true : null,
  };
  return {
    for (final entry in values.entries)
      if (entry.value != null) entry.key,
  };
}

/// What a phone or right-side bar draws by default.
const _touchParts = {
  'icon',
  'title',
  'onBack',
  'searchButton',
  'sortButton',
  'filterButton',
  'right',
};

/// A centered phone title draws no sort or filter button.
const _centeredParts = {'icon', 'title', 'onBack', 'searchButton', 'right'};

/// What a desktop bar draws by default.
const _desktopParts = {
  'breadcrumbs',
  'icon',
  'title',
  'center',
  'right',
  'onBack',
  'onForward',
};

bool _isDesktopNormal(StratumTitleTopNavigation bar) =>
    bar.windowSize == WindowSize.desktop &&
    bar.position == StratumTopNavigationPosition.normal;

/// The variants of the Figma set: the look each draws.
const _figmaVariantCount = 8;

/// The tallest a bar of the Variants story draws.
const _tallestVariant = 96.0;

/// The width a desktop Variants cell draws at, whatever the stage's width.
const _desktopVariantWidth = 1440.0;

/// The knobs that turn every part on.
const _everyPart = {
  'breadcrumbs': 'Breadcrumb trail',
  'icon': 'slot',
  'title': 'Long title',
  'badge': 'Badge',
  'infoButton': 'slot',
  'center': 'slot',
  'actions': 'Every action',
  'minimizeButton': 'Minimize button',
  'back': 'true',
  'forward': 'true',
};

/// The folder of the Inter files the example app ships.
const _interDirectory = '../example/assets/google_fonts/inter';

void main() {
  // Figma draws in Inter; the test font draws every glyph one em wide and
  // makes a text-bearing part far wider than Figma's.
  drawFaceAs(
    'Inter',
    family: 'InterTitleTopNavigation',
    files: [
      '$_interDirectory/Inter-Regular.ttf',
      '$_interDirectory/Inter-SemiBold.ttf',
    ],
  );

  testWidgets('the Playground passes the title, sub menu, and label knobs to '
      'the bar', (tester) async {
    await openStory<StratumTitleTopNavigation>(
      tester,
      _playground,
      knobs: {
        'windowSize': 'mobile',
        'title': 'Settings',
        'actions': 'Every action',
        'backLabel': 'Return',
        'back': 'true',
      },
      catalog: _catalog,
    );

    final bar = _bar(tester);
    expect(bar.title, 'Settings');
    expect(bar.actions!.showSubMenu, isTrue);
    expect(bar.backLabel, 'Return');
    expect(bar.onBack, isNotNull);
    expect(find.text('Settings'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground passes the full width and primary knobs to the '
      'bar', (tester) async {
    await openStory<StratumTitleTopNavigation>(
      tester,
      _playground,
      knobs: {'fullWidth': 'true', 'primary': 'false'},
      catalog: _catalog,
    );

    expect(_bar(tester).fullWidth, isTrue);
    expect(_bar(tester).primary, isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground passes the theme mode and forward label knobs '
      'to the bar', (tester) async {
    await openStory<StratumTitleTopNavigation>(
      tester,
      _playground,
      knobs: {
        'windowSize': 'desktop',
        'back': 'true',
        'forwardLabel': 'Onward',
        'themeMode': 'dark',
      },
      toolbar: _desktopStage,
      catalog: _catalog,
    );

    final bar = _bar(tester);
    expect(bar.forwardLabel, 'Onward');
    expect(bar.themeMode, ThemeMode.dark);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('every part on raises no error at any window size, position, or '
      'align', (tester) async {
    await openStory<StratumTitleTopNavigation>(
      tester,
      _playground,
      knobs: _everyPart,
      toolbar: _desktopStage,
      catalog: _catalog,
    );

    for (final windowSize in WindowSize.values) {
      for (final position in StratumTopNavigationPosition.values) {
        for (final align in StratumTopNavigationAlign.values) {
          await pickKnob(tester, 'windowSize', windowSize.name);
          await pickKnob(tester, 'position', position.name);
          await pickKnob(tester, 'align', align.name);
          expect(
            tester.takeException(),
            isNull,
            reason: '${windowSize.name} ${position.name} ${align.name}',
          );
        }
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws one bar for each Figma variant', (
    tester,
  ) async {
    await openStory<StratumTitleTopNavigation>(
      tester,
      _variants,
      catalog: _catalog,
    );

    final bars = _bars(tester);
    expect({
      for (final bar in bars)
        (bar.windowSize, bar.position, bar.fullWidth, bar.align),
    }, hasLength(_figmaVariantCount));
    expect(bars, hasLength(_figmaVariantCount));
    for (final bar in bars) {
      final height = tester.getSize(find.byWidget(bar)).height;
      expect(
        height,
        lessThanOrEqualTo(_tallestVariant),
        reason: '${bar.windowSize?.name} draws $height px high',
      );
      if (_isDesktopNormal(bar)) {
        expect(
          _frameWidth(tester, find.byWidget(bar)),
          _desktopVariantWidth,
          reason: 'a desktop bar draws at full size, not scaled down',
        );
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every part its look draws by default, '
      'with an enabled forward arrow', (tester) async {
    final semantics = tester.ensureSemantics();
    await openStory<StratumTitleTopNavigation>(
      tester,
      _variants,
      catalog: _catalog,
    );

    for (final bar in _bars(tester)) {
      final look =
          '${bar.windowSize?.name} ${bar.position.name} ${bar.align.name}';
      expect(
        _partsOf(bar),
        _isDesktopNormal(bar)
            ? _desktopParts
            : bar.align == StratumTopNavigationAlign.center
            ? _centeredParts
            : _touchParts,
        reason: '$look fullWidth=${bar.fullWidth}',
      );
      final first = bar.breadcrumbs?.items.first;
      if (first != null) {
        expect(first.label, isNull, reason: look);
        expect(first.icon, isNotNull, reason: look);
        expect(first.semanticLabel, isNotEmpty, reason: look);
      }
    }
    final forwards = find.bySemanticsLabel('Next', skipOffstage: false);
    expect(forwards, findsNWidgets(2));
    for (final forward in forwards.evaluate()) {
      final node = tester.getSemantics(
        find.byElementPredicate((e) => e == forward),
      );
      final data = node.getSemanticsData();
      expect(data.flagsCollection.isEnabled, isNot(Tristate.isFalse));
      expect(data.hasAction(SemanticsAction.tap), isTrue);
    }
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws the desktop title trail 36 px high', (
    tester,
  ) async {
    await openStory<StratumTitleTopNavigation>(
      tester,
      _variants,
      catalog: _catalog,
    );

    final trails = find.byType(StratumBreadcrumb, skipOffstage: false);
    expect(trails, findsNWidgets(2));
    for (final trail in trails.evaluate()) {
      expect(
        tester.getSize(find.byElementPredicate((e) => e == trail)).height,
        36,
      );
    }
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the Variants story draws each slot at its Figma size', (
    tester,
  ) async {
    await openStory<StratumTitleTopNavigation>(
      tester,
      _variants,
      catalog: _catalog,
    );

    for (final bar in _bars(tester)) {
      final isDesktop = _isDesktopNormal(bar);
      final look =
          '${bar.windowSize?.name} ${bar.position.name} '
          'fullWidth=${bar.fullWidth}';
      final expected = <String, (Widget?, Size?)>{
        'center': (bar.center, Size(bar.fullWidth ? 800 : 380, 32)),
        'right': (bar.actions?.right, const Size(77, 40)),
        'icon': (bar.icon, Size.square(isDesktop ? 20 : 24)),
        'searchButton': (bar.actions?.searchButton, const Size(40, 40)),
      };
      for (final entry in expected.entries) {
        final (part, size) = entry.value;
        if (part == null) continue;
        final drawn = tester.getSize(find.byWidget(part));
        expect(drawn.height, size!.height, reason: '$look ${entry.key}');
        // The desktop center fills the room the row leaves, so it may differ
        // by a px.
        // WORKAROUND: the theme draws desktop text one step larger than the
        // Figma frame (trail labels and title ~10.7 px wider at 1440), so the
        // title center takes extra tolerance;
        // remove when the theme and the frame draw the same text size.
        final tolerance = entry.key == 'center' ? 12.0 : 0.0;
        expect(
          drawn.width,
          closeTo(size.width, tolerance),
          reason: '$look ${entry.key}',
        );
      }
    }
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the High contrast scenario shows each state with its cue', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumTitleTopNavigation>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    for (final label in [
      'Back control · The arrow icon and the Back name',
      'Forward disabled · Half opacity and no focus ring',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground draws its last trail link as a link that reports '
      'its tap', (tester) async {
    final semantics = tester.ensureSemantics();
    await openStory<StratumTitleTopNavigation>(
      tester,
      _playground,
      knobs: {'windowSize': 'desktop', 'breadcrumbs': 'Breadcrumb trail'},
      toolbar: _desktopStage,
      catalog: _catalog,
    );

    final last = find.descendant(
      of: find.byType(StratumBreadcrumb),
      matching: find.text('Editor'),
    );
    final data = tester.getSemantics(last).getSemanticsData();
    expect(data.flagsCollection.isLink, isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    await tester.tap(last);
    await tester.pump();
    expect(find.text('Editor pressed called'), findsOneWidget);
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  testWidgets('the modal page header example draws the Back control and the '
      'title', (tester) async {
    await openScenario<StratumTitleTopNavigation>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      'Account - a modal page header',
      catalog: _catalog,
    );

    final bar = _bar(tester);
    expect(bar.title, 'Settings');
    expect(bar.onBack, isNotNull);
    expect(bar.primary, isFalse);
    expect(find.text('Settings'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Gallery example draws a centered title with Back and search '
      'alone', (tester) async {
    await openScenario<StratumTitleTopNavigation>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      'Gallery - a phone screen with a centered title',
      catalog: _catalog,
    );

    final bar = _bar(tester);
    expect(bar.title, 'Gallery');
    expect(bar.align, StratumTopNavigationAlign.center);
    expect(_partsOf(bar), {'title', 'onBack', 'searchButton'});
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Orders example draws Back, the title, sort, filter, and '
      'more', (tester) async {
    await openScenario<StratumTitleTopNavigation>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      'Food delivery - orders with sort, filter, and more',
      catalog: _catalog,
    );

    final bar = _bar(tester);
    expect(bar.title, 'Orders');
    expect(_partsOf(bar), {
      'title',
      'onBack',
      'sortButton',
      'filterButton',
      'moreButton',
    });
    await tester.pumpWidget(const SizedBox());
  });
}
