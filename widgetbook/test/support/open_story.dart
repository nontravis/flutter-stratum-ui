import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/accessibility_scenarios.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/shell/catalog_config.dart';
import 'package:widgetbook/src/core/widgetbook_app.dart';
import 'package:widgetbook/src/core/workbench/workbench.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import 'catalog_theme.dart';

/// Opens the story at [path] in [catalog] with the knob values
/// [knobs] (arg name to field value), and asserts that a [T] shows, so a
/// test never runs against a story that did not open.
///
/// [toolbar] sets toolbar addons by their query key, each to that addon's own
/// query fields: `{'viewport': {'name': 'desktop'}}`,
/// `{'locale': {'name': 'th'}}`, `{'right-to-left': {'enabled': 'true'}}`.
///
/// [catalog] holds the pages the test opens, so its imports name each one.
///
/// Fails right after the story opens, and on any later frame the test pumps,
/// when a route sits on Widgetbook's root navigator (see
/// [expectNoRootRoute]). A frame callback does the later check, as a test
/// teardown runs after the tree is gone; so a route opened by a test's last
/// action shows only if the test pumps after it. A test that expects the
/// failure takes it with `tester.takeException()`.
///
/// Uses `dart:io` through the theme loader, so it runs on the VM only.
Future<void> openStory<T extends Widget>(
  WidgetTester tester,
  String path, {
  Map<String, String> knobs = const {},
  Map<String, Map<String, String>> toolbar = const {},
  required List<Component> catalog,
}) async {
  final config = await _pumpCatalog(
    tester,
    path,
    knobs: knobs,
    toolbar: toolbar,
    catalog: catalog,
  );

  final state = WidgetbookState.of(_workbench(tester));
  _resetArgsAfterTest(state.story!);

  expect(find.byType(T), findsWidgets);
  _expectKnobs('openStory', state.story!, knobs);
  _expectToolbar('openStory', config.addons ?? const [], toolbar);
}

/// Puts the story's knobs back to their defaults when the test ends.
///
/// Widgetbook writes a decoded knob value into the story's arg, and the
/// catalog's stories are top-level values that every test of an isolate
/// shares, so a bundled run would hand the next test the picked value.
void _resetArgsAfterTest(Story story) {
  // ignore: invalid_use_of_internal_member, no public reset exists; Widgetbook calls it when a story changes.
  addTearDown(story.resetArgs);
}

/// Picks the preset [value] of the knob [knob] on the story [openStory]
/// opened, in place, and asserts the knob decodes it.
///
/// It sets the knob's query group on the Widgetbook state, as the knobs panel
/// does, and pumps no new app, so the root-navigator check [openStory]
/// installed keeps watching the later frames.
Future<void> pickKnob(WidgetTester tester, String knob, String value) async {
  final state = WidgetbookState.of(_workbench(tester));
  state.updateQueryGroup(knob, QueryGroup({'value': value}));
  await _settle(tester);
  _expectKnobs('pickKnob', state.story!, {knob: value});
}

/// Opens the Example scenario [scenario] of the story at [storyPath] in
/// [catalog], and asserts that a [T] shows inside the scene and that
/// [toolbar] applied.
///
/// A [T] the frame around the scene builds (the callback report's
/// `ColumnLayout`, a theme's `ContainerLayout`) does not count, so name the
/// scene's own centerpiece.
///
/// Fails with a reason naming [scenario] when the story has no scenario of
/// that name, since Widgetbook then opens no scenario. [toolbar] and
/// [catalog] work as in [openStory]; the root-navigator check is the same.
Future<void> openScenario<T extends Widget>(
  WidgetTester tester,
  String storyPath,
  String scenario, {
  Map<String, Map<String, String>> toolbar = const {},
  required List<Component> catalog,
}) => _openScene<T>(
  tester,
  helper: 'openScenario',
  storyPath: storyPath,
  scenario: scenario,
  sceneKey: exampleSceneKey,
  toolbar: toolbar,
  catalog: catalog,
);

/// Opens the Accessibility scenario [scenario] of [page] in a catalog of that
/// page alone, and asserts that a [T] shows inside the scene, as
/// [openScenario] does with the accessibility scene's key.
///
/// [toolbar] works as in [openStory]; [catalog] replaces the one-page catalog.
Future<void> openAccessibilityScenario<T extends Widget>(
  WidgetTester tester,
  Component page,
  String scenario, {
  Map<String, Map<String, String>> toolbar = const {},
  List<Component>? catalog,
}) => _openScene<T>(
  tester,
  helper: 'openAccessibilityScenario',
  storyPath: '${page.fullPath}/${StoryNames.accessibility}',
  scenario: scenario,
  sceneKey: accessibilitySceneKey,
  toolbar: toolbar,
  catalog: catalog ?? [page],
);

Future<void> _openScene<T extends Widget>(
  WidgetTester tester, {
  required String helper,
  required String storyPath,
  required String scenario,
  required Key sceneKey,
  required Map<String, Map<String, String>> toolbar,
  required List<Component> catalog,
}) async {
  final config = await _pumpCatalog(
    tester,
    '$storyPath/$scenario',
    toolbar: toolbar,
    catalog: catalog,
  );

  final state = WidgetbookState.of(_workbench(tester));
  expect(
    state.scenario?.name,
    scenario,
    reason: '$helper: no scenario "$scenario" in story "$storyPath"',
  );
  expect(
    find.descendant(of: find.byKey(sceneKey), matching: find.byType(T)),
    findsWidgets,
    reason: '$helper: no $T inside the scene of "$scenario"',
  );
  _expectToolbar(helper, config.addons ?? const [], toolbar);
}

/// Opens the Example scenario [scenario] of the layout page [page], in a
/// catalog of that page alone, on a desktop viewport in Thai, and asserts that
/// a [T] shows inside the scene, as [openScenario] does: `find.byType` matches
/// the exact runtime type, so name the page's own layout widget, not `Widget`.
Future<void> openLayoutScenario<T extends Widget>(
  WidgetTester tester,
  Component page,
  String scenario, {
  List<Component>? catalog,
}) => openScenario<T>(
  tester,
  '${page.fullPath}/${StoryNames.example}',
  scenario,
  toolbar: _desktopThaiToolbar,
  catalog: catalog ?? [page],
);

const _desktopThaiToolbar = {
  'viewport': {'name': 'desktop'},
  'locale': {'name': 'th'},
};

/// Opens the Accessibility scenario [scenario] of the layout page [page], in a
/// catalog of that page alone, on a desktop viewport in Thai, and asserts that
/// a [T] shows inside the scene, as [openLayoutScenario] does for an Example
/// scenario.
Future<void> openLayoutAccessibilityScenario<T extends Widget>(
  WidgetTester tester,
  Component page,
  String scenario, {
  List<Component>? catalog,
}) => openAccessibilityScenario<T>(
  tester,
  page,
  scenario,
  toolbar: _desktopThaiToolbar,
  catalog: catalog,
);

/// The element of Widgetbook's workbench, the one page of its root navigator;
/// no public widget sits in that page.
BuildContext _workbench(WidgetTester tester) =>
    // ignore: invalid_use_of_internal_member
    tester.element(find.byType(Workbench));

/// Pumps [catalog] at [path] with
/// [knobs] and [toolbar] in the route, and fails when a route sits on
/// Widgetbook's root navigator, then or on any later frame. Returns the
/// catalog config.
Future<Config> _pumpCatalog(
  WidgetTester tester,
  String path, {
  Map<String, String> knobs = const {},
  Map<String, Map<String, String>> toolbar = const {},
  required List<Component> catalog,
}) async {
  tester.view.physicalSize = const Size(1200, 800);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final set = await loadDefaultThemeSet();
  final route = Uri(
    path: '/',
    queryParameters: {
      'path': path,
      for (final MapEntry(:key, :value) in knobs.entries)
        key: QueryGroup({'value': value}).toParam(),
      for (final MapEntry(:key, :value) in toolbar.entries)
        key: QueryGroup(value).toParam(),
    },
  ).toString();
  final config = catalogConfig(
    components: catalog,
    themes: {'default': set},
    initialRoute: route,
  );
  NavigatorState? rootNavigator;
  var watching = true;
  var reported = false;
  tester.binding.addPersistentFrameCallback((_) {
    final navigator = rootNavigator;
    if (!watching || reported || navigator == null) return;
    if (!navigator.mounted || !navigator.canPop()) return;
    reported = true;
    expectNoRootRoute(navigator, path);
  });
  addTearDown(() => watching = false);
  await tester.pumpWidget(WidgetbookApp(key: UniqueKey(), config: config));
  await _settle(tester);

  rootNavigator = Navigator.of(_workbench(tester), rootNavigator: true);
  expectNoRootRoute(rootNavigator, path);
  return config;
}

const _settleStep = Duration(milliseconds: 16);
const _settleBound = Duration(seconds: 2);

const _imageLoadStep = Duration(milliseconds: 10);
const _imageLoadBound = Duration(seconds: 5);
const _imageLoadFailBound = Duration(seconds: 20);

/// Pumps at least one [_settleStep], then until no frame is scheduled, or
/// [_settleBound] passes; then, while pictures are still loading, waits for
/// them in real time (up to [_imageLoadBound]) and settles again.
///
/// The first step advances fake time, so a ready timer fires even when no
/// frame is scheduled. Unlike `pumpAndSettle`, it does not throw on an
/// animation that loops without end, such as a spinner or a shimmer.
Future<void> _settle(WidgetTester tester) async {
  await _pumpUntilIdle(tester);
  if (imageCache.pendingImageCount == 0) return;
  await _awaitPendingImages(tester);
  await _pumpUntilIdle(tester);
}

Future<void> _pumpUntilIdle(WidgetTester tester) async {
  var elapsed = Duration.zero;
  do {
    await tester.pump(_settleStep);
    elapsed += _settleStep;
  } while (tester.binding.hasScheduledFrame && elapsed < _settleBound);
}

/// Asset pictures load through real I/O, which fake time never advances, so a
/// loading placeholder's ticker would stay scheduled until a real wait ends.
Future<void> _awaitPendingImages(
  WidgetTester tester, [
  Duration bound = _imageLoadBound,
]) async {
  var waited = Duration.zero;
  while (imageCache.pendingImageCount > 0 && waited < bound) {
    await tester.runAsync(() => Future<void>.delayed(_imageLoadStep));
    waited += _imageLoadStep;
  }
}

/// Waits in real time until every picture has loaded, and fails when one is
/// still loading after [_imageLoadFailBound].
///
/// Only real time passes, so a test that pins fake time keeps its clock.
Future<void> awaitImageLoad(WidgetTester tester) async {
  await _awaitPendingImages(tester, _imageLoadFailBound);
  if (imageCache.pendingImageCount > 0) {
    fail(
      'A picture was still loading after $_imageLoadFailBound of real time.',
    );
  }
}

/// Fails when a route sits on Widgetbook's [rootNavigator] above its one
/// page, for the story at [path].
///
/// A route pushed there (a `showDialog` with the default root navigator)
/// escapes every toolbar setting, and no wrapper can intercept it, so a story
/// opens its routes with `useRootNavigator: false`. A [rootNavigator] no
/// longer mounted passes, as it holds no route.
void expectNoRootRoute(NavigatorState rootNavigator, String path) {
  if (!rootNavigator.mounted) return;
  if (rootNavigator.canPop()) {
    fail(
      'Story "$path" left a route on the root navigator. Open it with '
      '`useRootNavigator: false` so it stays under the toolbar settings.',
    );
  }
}

/// Fails when a knob value passed to [openStory] did not reach [story]:
/// Widgetbook ignores a key that names no knob and decodes a value it does
/// not know as the default, so the story would open at its defaults and a
/// test would pass against them.
void _expectKnobs(String helper, Story story, Map<String, String> knobs) {
  final args = {for (final arg in story.args.safeList) arg.name: arg};
  for (final MapEntry(:key, :value) in knobs.entries) {
    final arg = args[key];
    if (arg == null) {
      fail('$helper: no knob "$key"; the story has ${args.keys.toList()}');
    }
    expect(
      arg.toQueryGroup()?.toParam(),
      QueryGroup({'value': value}).toParam(),
      reason: '$helper: knob "$key" did not decode "$value"',
    );
  }
}

/// Fails when a toolbar value passed to [openStory] or [openScenario] did not
/// reach its addon, for the same reason as [_expectKnobs].
void _expectToolbar(
  String helper,
  List<Addon<dynamic>> toolbarAddons,
  Map<String, Map<String, String>> toolbar,
) {
  final addons = {for (final addon in toolbarAddons) addon.groupName: addon};
  for (final MapEntry(:key, :value) in toolbar.entries) {
    final addon = addons[key];
    if (addon == null) {
      fail('$helper: no toolbar addon "$key"; there are ${addons.keys}');
    }
    final group = QueryGroup(value);
    expect(
      addon.valueToQueryGroup(addon.valueFromQueryGroup(group)).toParam(),
      group.toParam(),
      reason: '$helper: toolbar "$key" did not decode $value',
    );
  }
}
