import 'package:flutter_stratum_ui/src/components/navigation/breadcrumb/breadcrumb.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/top_navigation_options.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/navigation/top_navigation.stories.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';
import '../support/own_face.dart';
import '../support/story_examples.dart';

final _catalog = <Component>[StratumTopNavigationComponent];

final _page = _catalog.singleWhere(
  (component) => component.name == 'Top navigation',
);

/// The toolbar setting that gives the stage the width of a desktop window.
const _desktopStage = {
  'viewport': {'name': 'desktop'},
};

String get _playground => '${_page.fullPath}/${StoryNames.playground}';

StratumTopNavigation _bar(WidgetTester tester) =>
    tester.widget<StratumTopNavigation>(find.byType(StratumTopNavigation));

/// The rectangle of the bar on screen.
Rect _barRect(WidgetTester tester) =>
    tester.getRect(find.byType(StratumTopNavigation));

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

/// Whether [inner] lies inside [outer], to a hundredth of a px.
bool _isWithin(Rect inner, Rect outer) =>
    outer.inflate(0.01).contains(inner.topLeft) &&
    outer.inflate(0.01).contains(inner.bottomRight);

/// Expects every drawn slot of the bar to hug its label and sit inside the
/// bar, the start slot before the center and the center before the end.
void _expectSlotsInBar(WidgetTester tester, String reason) {
  final bar = _bar(tester);
  final barRect = _barRect(tester);
  final rects = [
    for (final slot in [bar.left ?? bar.brand, bar.center, bar.right].nonNulls)
      tester.getRect(find.byWidget(slot)),
  ];
  for (final rect in rects) {
    expect(rect.width, greaterThan(0), reason: reason);
    expect(_isWithin(rect, barRect), isTrue, reason: reason);
  }
  for (var i = 1; i < rects.length; i++) {
    expect(
      rects[i - 1].right,
      lessThanOrEqualTo(rects[i].left),
      reason: reason,
    );
  }
}

/// The names of the parts of [bar] that hold a value.
Set<String> _partsOf(StratumTopNavigation bar) {
  final values = <String, Object?>{
    'left': bar.left,
    'brand': bar.brand,
    'center': bar.center,
    'right': bar.right,
    'minimizeButton': bar.minimizeButton,
  };
  return {
    for (final MapEntry(:key, :value) in values.entries)
      if (value != null) key,
  };
}

const _slotParts = {'left', 'center', 'right'};
const _brandParts = {'brand', 'center', 'right'};

/// The size of the center placeholder of a centered base bar, which leaves
/// both sides the width of the wider one.
const _centeredSlotSize = Size(210, 40);

/// The slot sizes of each window, constructor, and width, as the Figma
/// variants draw them.
const _variantSlotSizes = <String, Map<String, Size>>{
  'mobile base': {
    'left': Size(69, 40),
    'center': Size(218, 40),
    'right': Size(77, 40),
  },
  'mobile brand': {
    'brand': Size(142, 40),
    'center': Size(145, 40),
    'right': Size(77, 40),
  },
  'desktop brand false': {
    'brand': Size(184, 48),
    'center': Size(448, 32),
    'right': Size(280, 32),
  },
  'desktop brand true': {
    'brand': Size(184, 48),
    'center': Size(868, 32),
    'right': Size(280, 32),
  },
  'desktop base false': {
    'left': Size(280, 32),
    'center': Size(352, 32),
    'right': Size(280, 32),
  },
  'desktop base true': {
    'left': Size(280, 32),
    'center': Size(772, 32),
    'right': Size(280, 32),
  },
};

/// One Example scenario: the window and width it draws for, and the parts and
/// height its bar shows.
typedef _Example = ({
  String name,
  WindowSize windowSize,
  bool fullWidth,
  Set<String> parts,
  double height,
});

const _desktop = WindowSize.desktop;
const _mobile = WindowSize.mobile;

/// The least height of a desktop base bar.
const _shortFloor = 64.0;

/// The least height of a phone bar and of a desktop brand bar.
const _tallFloor = 72.0;

/// The tallest a bar of the Variants story draws: the mobile bar, whose three
/// placeholders wrap a line in the test font, which is wider than the
/// catalog's.
const _tallestVariant = 96.0;

/// The widths a desktop Example scene and a desktop Variants cell draw at,
/// whatever the stage's width.
const _desktopSceneWidth = 1200.0;
const _desktopVariantWidth = 1440.0;

const _examples = <_Example>[
  (
    name: 'Marketplace - a centred desktop bar',
    windowSize: _desktop,
    fullWidth: false,
    parts: _slotParts,
    height: _shortFloor,
  ),
  (
    name: 'Streaming - a desktop bar with the brand name',
    windowSize: _desktop,
    fullWidth: false,
    parts: _brandParts,
    height: _tallFloor,
  ),
  (
    name: 'Documentation - a full-width bar with section links',
    windowSize: _desktop,
    fullWidth: true,
    parts: _slotParts,
    height: _shortFloor,
  ),
  (
    name: 'Retail - a full-width bar with a catalog button',
    windowSize: _desktop,
    fullWidth: true,
    parts: _slotParts,
    height: _shortFloor,
  ),
  (
    name: 'Design tool - an editor bar with a breadcrumb trail',
    windowSize: _desktop,
    fullWidth: true,
    parts: _slotParts,
    height: _shortFloor,
  ),
  (
    name: 'Food delivery - a mobile bar with a search field',
    windowSize: _mobile,
    fullWidth: true,
    parts: _slotParts,
    height: _tallFloor,
  ),
  (
    name: 'Banking - a mobile bar with no center',
    windowSize: _mobile,
    fullWidth: true,
    parts: {'left', 'right'},
    height: _tallFloor,
  ),
  (
    name: 'Travel - a mobile bar with no left part',
    windowSize: _mobile,
    fullWidth: true,
    parts: {'center', 'right'},
    height: _tallFloor,
  ),
  (
    name: 'Real estate - a mobile bar with a filter chip in the search field',
    windowSize: _mobile,
    fullWidth: true,
    parts: {'center', 'right'},
    height: _tallFloor,
  ),
  (
    name: 'Social - a mobile bar with view links',
    windowSize: _mobile,
    fullWidth: true,
    parts: {'center', 'right'},
    height: _tallFloor,
  ),
];

/// The variants of the Figma set: the look each draws.
const _figmaVariantCount = 10;

/// The folder of the Inter files the example app ships.
const _interDirectory = '../example/assets/google_fonts/inter';

void main() {
  // Figma draws in Inter; the test font draws every glyph one em wide and
  // makes a text-bearing part far wider than Figma's.
  drawFaceAs(
    'Inter',
    family: 'InterTopNavigation',
    files: [
      '$_interDirectory/Inter-Regular.ttf',
      '$_interDirectory/Inter-SemiBold.ttf',
    ],
  );

  test('the page reads Playground, Variants, Accessibility, then Example '
      'with one scenario per component example', () {
    expect(
      [for (final story in _page.stories) story.name],
      [
        StoryNames.playground,
        StoryNames.variants,
        StoryNames.accessibility,
        StoryNames.example,
      ],
    );
    expect(
      [for (final scene in storyExamples(_page.stories.last)) scene.name],
      [for (final example in _examples) example.name],
    );
  });

  testWidgets('the Playground mobile bar with the default knobs is one bar '
      'high and holds the left, center, and right slots in order', (
    tester,
  ) async {
    await openStory<StratumTopNavigation>(
      tester,
      _playground,
      knobs: {'windowSize': 'mobile'},
      toolbar: _desktopStage,
      catalog: _catalog,
    );

    expect(
      tester.getSize(find.byType(StratumTopNavigation)).height,
      _tallFloor,
    );
    expect(_partsOf(_bar(tester)), _slotParts);
    _expectSlotsInBar(tester, 'Playground defaults');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Playground bar stays at its floor on a desktop stage', (
    tester,
  ) async {
    await openStory<StratumTopNavigation>(
      tester,
      _playground,
      knobs: {'windowSize': 'desktop'},
      toolbar: _desktopStage,
      catalog: _catalog,
    );

    expect(
      tester.getSize(find.byType(StratumTopNavigation)).height,
      _shortFloor,
    );
    _expectSlotsInBar(tester, 'Playground desktop');
    await tester.pumpWidget(const SizedBox());
  });

  for (final brand in ['none', 'slot']) {
    testWidgets('the Playground passes the window size, full width, primary, '
        'minimize button, and theme mode knobs to the bar with brand $brand', (
      tester,
    ) async {
      await openStory<StratumTopNavigation>(
        tester,
        _playground,
        knobs: {
          'brand': brand,
          'windowSize': 'mobile',
          'fullWidth': 'true',
          'primary': 'false',
          'minimizeButton': 'Minimize button',
          'themeMode': 'dark',
        },
        catalog: _catalog,
      );

      final bar = _bar(tester);
      expect(bar.brand != null, brand == 'slot');
      expect(bar.windowSize, WindowSize.mobile);
      expect(bar.fullWidth, isTrue);
      expect(bar.primary, isFalse);
      expect(bar.minimizeButton, isNotNull);
      expect(bar.themeMode, ThemeMode.dark);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the brand knob builds the brand bar, with no left slot', (
    tester,
  ) async {
    await openStory<StratumTopNavigation>(
      tester,
      _playground,
      knobs: {'windowSize': 'desktop'},
      toolbar: _desktopStage,
      catalog: _catalog,
    );
    expect(_partsOf(_bar(tester)), _slotParts);

    await pickKnob(tester, 'brand', 'slot');

    expect(_partsOf(_bar(tester)), _brandParts);
    expect(tester.getSize(find.byType(StratumTopNavigation)).height, 72);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the High contrast scenario shows the minimize button with its '
      'cue', (tester) async {
    await openAccessibilityScenario<StratumTopNavigation>(
      tester,
      _page,
      StoryNames.highContrast,
    );

    expect(
      find.text('Minimize button · The sidebar icon and the Minimize name'),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the align knob centers a phone bar', (tester) async {
    await openStory<StratumTopNavigation>(
      tester,
      _playground,
      knobs: {'windowSize': 'mobile', 'align': 'center'},
      catalog: _catalog,
    );

    expect(_bar(tester).align, StratumTopNavigationAlign.center);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws one bar for each Figma variant', (
    tester,
  ) async {
    await openStory<StratumTopNavigation>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final bars = tester.widgetList<StratumTopNavigation>(
      find.byType(StratumTopNavigation, skipOffstage: false),
    );
    expect({
      for (final bar in bars)
        (bar.windowSize, bar.brand != null, bar.fullWidth, bar.align),
    }, hasLength(_figmaVariantCount));
    expect(bars, hasLength(_figmaVariantCount));
    for (final bar in bars) {
      final height = tester.getSize(find.byWidget(bar)).height;
      expect(
        height,
        lessThanOrEqualTo(_tallestVariant),
        reason: '${bar.windowSize?.name} draws $height px high',
      );
      if (bar.windowSize == _desktop) {
        expect(
          _frameWidth(tester, find.byWidget(bar)),
          _desktopVariantWidth,
          reason: 'draws at full size, not scaled down',
        );
      }
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws every part its look draws by '
      'default', (tester) async {
    await openStory<StratumTopNavigation>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final bars = tester.widgetList<StratumTopNavigation>(
      find.byType(StratumTopNavigation, skipOffstage: false),
    );
    for (final bar in bars) {
      expect(
        _partsOf(bar),
        bar.brand == null ? _slotParts : _brandParts,
        reason: '${bar.windowSize?.name} fullWidth=${bar.fullWidth}',
      );
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the Variants story draws each slot at its Figma size', (
    tester,
  ) async {
    await openStory<StratumTopNavigation>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: _catalog,
    );

    final bars = tester.widgetList<StratumTopNavigation>(
      find.byType(StratumTopNavigation, skipOffstage: false),
    );
    for (final bar in bars) {
      final kind = bar.brand == null ? 'base' : 'brand';
      final look = bar.windowSize == _desktop
          ? 'desktop $kind ${bar.fullWidth}'
          : 'mobile $kind';
      final sizes = _variantSlotSizes[look]!;
      final expected = <String, (Widget?, Size?)>{
        'left': (bar.left, sizes['left']),
        'brand': (bar.brand, sizes['brand']),
        'center': (
          bar.center,
          bar.align == StratumTopNavigationAlign.center
              ? _centeredSlotSize
              : sizes['center'],
        ),
        'right': (bar.right, sizes['right']),
      };
      for (final entry in expected.entries) {
        final (part, size) = entry.value;
        if (part == null) continue;
        final drawn = tester.getSize(find.byWidget(part));
        expect(drawn.height, size!.height, reason: '$look ${entry.key}');
        // The center fills the room the row leaves, so it may differ by a px.
        expect(
          drawn.width,
          closeTo(size.width, entry.key == 'center' ? 2.0 : 0.0),
          reason: '$look ${entry.key}',
        );
      }
    }
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

  for (final example in _examples) {
    testWidgets('the Example "${example.name}" draws its look and parts', (
      tester,
    ) async {
      await openScenario<StratumTopNavigation>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        example.name,
        catalog: _catalog,
      );

      final bar = _bar(tester);
      expect(bar.windowSize, example.windowSize);
      expect(bar.fullWidth, example.fullWidth);
      expect(_partsOf(bar), example.parts);
      expect(
        tester.getSize(find.byType(StratumTopNavigation)).height,
        example.height,
        reason: '"${example.name}" draws one bar high',
      );
      _expectSlotsInBar(tester, example.name);
      final barRect = _barRect(tester);
      if (example.windowSize == _desktop) {
        expect(
          _frameWidth(tester, find.byType(StratumTopNavigation)),
          _desktopSceneWidth,
          reason: '"${example.name}" draws the bar at full size',
        );
      } else {
        final scene = tester.getRect(find.byKey(exampleSceneKey));
        expect(
          _isWithin(barRect, scene),
          isTrue,
          reason: '"${example.name}" shows the whole bar in the stage',
        );
      }
      await tester.pumpWidget(const SizedBox());
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }

  testWidgets(
    'the editor example on a touch platform grows to hug its trail links at '
    'the platform target and clips nothing',
    (tester) async {
      final example = _examples.firstWhere(
        (example) => example.name.startsWith('Design tool'),
      );
      await openScenario<StratumTopNavigation>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        example.name,
        catalog: _catalog,
      );

      final trail = find.byType(StratumBreadcrumb);
      expect(tester.getSize(trail).height, 48);
      expect(
        tester.getSize(find.byType(StratumTopNavigation)).height,
        _shortFloor + 8,
      );
      expect(_isWithin(tester.getRect(trail), _barRect(tester)), isTrue);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}
