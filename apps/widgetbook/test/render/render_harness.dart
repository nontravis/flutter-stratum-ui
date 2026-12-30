import 'package:flutter/semantics.dart' show SemanticsNode;
import 'package:flutter/widgets.dart'
    show Locale, MatrixUtils, Navigator, Rect, RenderBox, RichText;
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_text.dart';
import 'package:stratum_ui_widgetbook/kit/docs/catalog_usage.dart';
import 'package:stratum_ui_widgetbook/kit/docs/usage_box.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/kit/playground_frame.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart';
import 'package:stratum_ui_widgetbook/shell/window_size_addon.dart';
import 'package:widgetbook/widgetbook.dart' show Component, WidgetbookState;

import '../support/catalog_pages.dart';
import '../support/open_catalog_path.dart';
import 'knob_driver.dart';
import 'render_cases.dart';

/// The locale of the Run button labels a Docs page draws.
const _locale = Locale('th');

/// Any Thai letter, vowel, tone mark, or digit: the Thai block except the
/// baht sign (U+0E3F), which English prices show too.
final _thaiScript = RegExp('[\u0E00-\u0E3E\u0E40-\u0E7F]');

/// The window a Docs page opens in; a story takes the toolbar's viewport. It
/// is the mobile window the catalog's toolbar starts on.
final _docsWindow = catalogWindowSizes[WindowSize.mobile]!;

/// Long enough for a timer a page starts at build to fire.
const _lateWindow = Duration(seconds: 1);

/// Opens [c] in a catalog of its component alone under [toolbar], and fails
/// when the route does not reach the case's own page, or the page throws, even
/// after the first frame, or leaves a route on the root navigator.
///
/// [toolbar] replaces the case's own toolbar.
///
/// A case that [RenderCase.expectsNoThai] also fails on Thai text in the
/// Example scene, and one that [RenderCase.expectsThai] on a scene with none.
/// Both Thai checks read the scene's [RichText] and the semantics labels of
/// the nodes drawn inside it, so a scene that draws its text through a
/// `TextPainter` (chart labels) shows them nothing unless it labels it, and
/// one Thai [RichText] or label of a built-in widget passes a scene whose own
/// copy stays English. An Accessibility scenario also fails when a frame is still
/// scheduled once it opens or after [_lateWindow], unless the looping table
/// names its page.
///
/// A Playground also fails unless it sits centered or fills the stage as its
/// page allows.
///
/// A Docs page also taps each Run button once; a Playground story or tile grid
/// also picks every value of every knob.
Future<void> expectOpens(
  WidgetTester tester,
  RenderCase c, {
  Map<String, Map<String, String>>? toolbar,
}) async {
  final state = await openCatalogPath(
    tester,
    c.route,
    toolbar: toolbar ?? c.toolbar,
    catalog: [c.component],
    windowSize: c.kind == RenderKind.docs ? _docsWindow : null,
  );
  _expectReached(state, c);
  if (_isAccessibilityScenario(c)) await _expectAtRest(tester, c);
  if (_isFramedPlayground(c)) expectPlaygroundFrame(tester, c.component);
  if (c.kind == RenderKind.docs) await _tapRunButtons(tester);
  if (_drivesKnobs(c)) await driveKnobs(tester, c.story!, c.label);
  await tester.pump(_lateWindow);
  expect(tester.takeException(), isNull, reason: c.label);
  if (c.expectsNoThai) await _expectNoThai(tester, c);
  if (c.expectsThai) await _expectThai(tester, c);
}

/// The mobile window a Playground frame sits in.
final _mobileStage = catalogWindowSizes[WindowSize.mobile]!;

/// The pages whose component is a whole screen or an overlay host, so its
/// Playground fills the stage; every other page's component hugs its content.
final _fillPagePaths = {
  '${CatalogFolder.chat}/Chat view',
  '${CatalogSection.feedback.label}/Update gate',
  '${CatalogSection.feedback.label}/Placeholder page',
  '${CatalogFolder.toast}/Toast',
  '${CatalogFolder.toast}/Inline toast',
  '${CatalogFolder.toast}/Compact toast',
  '${CatalogSection.utility.label}/Web zoom',
};

/// The Layout page that hugs and places its layout by the `type` knob, so it
/// is neither centered nor filling; its own page test checks the placement.
final _hugLayoutPagePath = '${CatalogSection.layout.label}/ModalLayout';

/// The Layout page whose component is a whole page, so its Playground fills
/// the stage like the Foundation layout primitive pages do.
final _fillLayoutPagePath = '${CatalogSection.layout.label}/PageLayout';

/// The pages [_fillPagePaths] and [_chipSizes] name, by page path.
Set<String> get harnessTablePaths => {..._fillPagePaths, ..._chipSizes.keys};

bool _fills(Component component) =>
    component.path == CatalogFolder.layoutPrimitives ||
    component.fullPath == _fillLayoutPagePath ||
    _fillPagePaths.contains(component.fullPath);

/// The content size of a chip a Playground draws: [width] when fixed, else any
/// width under [_chipWidthLimit].
class _ChipSize {
  const _ChipSize(this.height, [this.width]);

  final double height;
  final double? width;
}

const _chipWidthLimit = 200.0;

/// The chip pages whose Playground draws at its content size, by page path.
final _chipSizes = {
  '${CatalogFolder.badgesAndTags}/Counter': const _ChipSize(20, 20),
  '${CatalogFolder.badgesAndTags}/Status dot': const _ChipSize(8, 8),
  '${CatalogFolder.badgesAndTags}/Status indicator': const _ChipSize(24),
  '${CatalogFolder.badgesAndTags}/Badge': const _ChipSize(20),
  '${CatalogFolder.badgesAndTags}/Tag': const _ChipSize(24),
};

/// Whether [c] is the Playground of a page that draws one in a frame.
bool _isFramedPlayground(RenderCase c) =>
    c.kind == RenderKind.story &&
    c.story!.name == StoryNames.playground &&
    !isFoundation(c.component) &&
    !isTileGridPage(c.component);

/// Fails unless [page]'s open Playground has one [PlaygroundFrame] that fills
/// the stage where the page's table says so, and otherwise hands its component
/// loose constraints and centers it.
void expectPlaygroundFrame(WidgetTester tester, Component page) {
  final frame = find.byType(PlaygroundFrame);
  expect(
    frame,
    findsOneWidget,
    reason: '${page.fullPath} does not draw exactly one frame',
  );
  final fills = _fills(page);
  final actual = tester.widget<PlaygroundFrame>(frame).fill;
  expect(
    actual,
    fills,
    reason:
        '${page.fullPath}: the frame fills $actual, the page table says '
        '$fills',
  );

  final stage = find
      .ancestor(of: frame, matching: find.byType(Navigator))
      .first;
  expect(tester.getSize(stage), _mobileStage, reason: 'the stage size');
  final child = find.descendant(
    of: frame,
    matching: find.byWidget(tester.widget<PlaygroundFrame>(frame).child),
  );
  if (fills) {
    expect(tester.getSize(child), _mobileStage, reason: 'the filling child');
    return;
  }
  // A component may fill its own width, as a bar does; the frame must still
  // hand it loose constraints on both axes.
  final given = tester.renderObject<RenderBox>(child).constraints;
  expect(given.minWidth, 0, reason: 'stretched on width: $given');
  expect(given.minHeight, 0, reason: 'stretched on height: $given');
  final chip = _chipSizes[page.fullPath];
  if (chip != null) {
    final size = tester.getSize(child);
    expect(size.height, chip.height, reason: '${page.fullPath}: chip height');
    if (chip.width case final width?) {
      expect(size.width, width, reason: '${page.fullPath}: chip width');
    } else {
      expect(size.width, lessThan(_chipWidthLimit), reason: 'chip width');
    }
  }
  if (page.fullPath != _hugLayoutPagePath) {
    final off = tester.getCenter(child) - tester.getCenter(stage);
    expect(off.distance, lessThan(0.5), reason: 'off center by $off');
  }
}

/// Whether [c] opens a scenario of its page's Accessibility story.
bool _isAccessibilityScenario(RenderCase c) =>
    c.kind == RenderKind.scenario &&
    c.component.stories.any(
      (story) =>
          story.name == StoryNames.accessibility &&
          story.scenarios.any((scenario) => identical(scenario, c.scenario)),
    );

/// Fails when the scene is still animating after the open settled, or again
/// after [_lateWindow], unless the page loops on purpose, and fails a scene the
/// looping table names that has come to rest by then.
///
/// The second look is the one that tells a loop: a component may wait before it
/// shows its spinner, and rests until then.
Future<void> _expectAtRest(WidgetTester tester, RenderCase c) async {
  final loops = loopReason(c.component.fullPath, c.scenario!.name) != null;
  if (!loops) _expectNoFrame(tester, c);
  await tester.pump(_lateWindow);
  await settleCatalog(tester);
  if (!loops) return _expectNoFrame(tester, c);
  expect(
    tester.binding.hasScheduledFrame,
    isTrue,
    reason:
        '${c.label}: no frame is scheduled; remove it from the looping table',
  );
}

void _expectNoFrame(WidgetTester tester, RenderCase c) => expect(
  tester.binding.hasScheduledFrame,
  isFalse,
  reason: '${c.label}: a frame is still scheduled',
);

/// The copy of the Example scene: every text it draws, then every semantics
/// label of the nodes drawn inside it, so an icon-only scene that carries its
/// copy in labels still counts.
Future<List<String>> _sceneCopy(WidgetTester tester, Finder scene) async {
  final handle = tester.ensureSemantics();
  try {
    await tester.pump();
    return readSceneCopy(tester, scene);
  } finally {
    handle.dispose();
  }
}

/// The copy of [scene] read from the semantics tree [tester] holds, in the
/// scene's logical px whatever the device pixel ratio; public so a test reads
/// it at a ratio of its own.
List<String> readSceneCopy(WidgetTester tester, Finder scene) {
  final copy = [
    for (final text in tester.widgetList<RichText>(
      find.descendant(of: scene, matching: find.byType(RichText)),
    ))
      text.text.toPlainText(),
  ];
  final sceneRect = tester.getRect(scene);
  final pixelRatio = tester.view.devicePixelRatio;
  void collect(SemanticsNode node) {
    final center = _globalRect(node).center / pixelRatio;
    if (node.label.isNotEmpty && sceneRect.contains(center)) {
      copy.add(node.label);
    }
    node.visitChildren((child) {
      collect(child);
      return true;
    });
  }

  collect(tester.getSemantics(scene));
  return copy;
}

/// The rect of [node] in the root's coordinates, in physical px: the root
/// node's transform is the view's device pixel ratio, so a caller that
/// compares it with a logical rect divides by that ratio.
Rect _globalRect(SemanticsNode node) {
  var rect = node.rect;
  for (SemanticsNode? up = node; up != null; up = up.parent) {
    final transform = up.transform;
    if (transform != null) rect = MatrixUtils.transformRect(transform, rect);
  }
  return rect;
}

/// The copy of each Example scene of [c] by its label, a scene of the shared
/// page scrolled into view first; a recipe scene, which holds no Thai text, is
/// left out of the Thai pass by [skipsRecipes].
Future<Map<String, List<String>>> _sceneCopies(
  WidgetTester tester,
  RenderCase c, {
  bool skipsRecipes = false,
}) async {
  final scenario = c.scenario;
  final names = scenario is RealUsesScenario
      ? [for (final example in scenario.examples) example.name]
      : [null];
  final scenes = find.byKey(exampleSceneKey);
  expect(
    scenes,
    findsNWidgets(names.length),
    reason: '${c.label} draws no Example scene',
  );
  final copies = <String, List<String>>{};
  for (final (index, name) in names.indexed) {
    if (skipsRecipes && StoryNames.recipeScenarios.contains(name)) continue;
    final scene = scenes.at(index);
    if (name != null) await tester.ensureVisible(scene);
    final label = name == null ? c.label : '${c.label}, "$name"';
    copies[label] = await _sceneCopy(tester, scene);
  }
  return copies;
}

/// Fails when an Example scene draws or labels no Thai letter, vowel, mark,
/// or digit.
Future<void> _expectThai(WidgetTester tester, RenderCase c) async {
  final copies = await _sceneCopies(tester, c, skipsRecipes: true);
  for (final MapEntry(key: label, value: copy) in copies.entries) {
    expect(
      copy.any(_thaiScript.hasMatch),
      isTrue,
      reason: '$label: the Thai scene shows no Thai text',
    );
  }
}

/// Fails when an Example scene draws or labels a Thai letter, vowel, mark,
/// or digit.
Future<void> _expectNoThai(WidgetTester tester, RenderCase c) async {
  final copies = await _sceneCopies(tester, c);
  for (final MapEntry(key: label, value: copy) in copies.entries) {
    expect(
      [
        for (final text in copy)
          if (_thaiScript.hasMatch(text)) text,
      ],
      isEmpty,
      reason: '$label: the English scene shows Thai text',
    );
  }
}

/// The name of the one story of a tile-grid page.
const _gridStoryName = 'Grid';

/// Whether [c] is a story whose knobs the render test drives: a Playground, or
/// the grid story of a tile-grid page.
bool _drivesKnobs(RenderCase c) =>
    c.kind == RenderKind.story &&
    (c.story!.name == StoryNames.playground ||
        (isTileGridPage(c.component) && c.story!.name == _gridStoryName));

/// Fails when the app opened on another page than [c]'s: an unresolved route
/// opens the home page, and a repeated name opens the first of its twins.
void _expectReached(WidgetbookState state, RenderCase c) {
  final reached = switch (c.kind) {
    RenderKind.story => identical(state.story, c.story),
    RenderKind.scenario => identical(state.scenario, c.scenario),
    RenderKind.docs =>
      state.docs != null && identical(state.component, c.component),
  };
  if (!reached) {
    fail(
      '"${c.route}" did not open its own page; the app is at '
      '"${state.path}", which holds ${state.activeNode?.data.runtimeType}.',
    );
  }
}

/// Taps each Run button of a Docs page once, and fails unless the page draws
/// one for each of its Run examples.
Future<void> _tapRunButtons(WidgetTester tester) async {
  final runs = find.text(CatalogText.run.resolve(_locale));
  final count = runs.evaluate().length;
  expect(
    count,
    _runExampleCount(tester),
    reason: 'Run buttons drawn, against Run examples on the page',
  );
  for (var i = 0; i < count; i++) {
    await tester.ensureVisible(runs.at(i));
    final target = runs.at(i).hitTestable();
    expect(target, findsOneWidget, reason: 'a Run button no tap can reach');
    await tester.tap(target);
    await tester.pump();
    await tester.pump(_lateWindow);
  }
}

int _runExampleCount(WidgetTester tester) => find
    .byType(UsageBox)
    .evaluate()
    .where((box) => (box.widget as UsageBox).usage is RunUsage)
    .length;

/// Declares one test per case of [section], named by its label.
///
/// With [parts] above one, declares only the cases of the pages that
/// [sectionPart] gives [part].
void renderSection(List<Component> section, {int part = 1, int parts = 1}) {
  final pages = parts == 1 ? section : sectionPart(section, part, parts);
  for (final c in renderCases(pages)) {
    testWidgets(c.label, (tester) => expectOpens(tester, c));
  }
}
