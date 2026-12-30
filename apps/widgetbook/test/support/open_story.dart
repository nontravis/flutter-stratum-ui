import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/accessibility_scenarios.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import 'open_catalog_path.dart';

/// Opens the story at [path] in [catalog] with the knob values
/// [knobs] (arg name to field value), and asserts that a [T] shows, so a
/// test never runs against a story that did not open.
///
/// [toolbar], [catalog], and the root-navigator check work as in
/// [openCatalogPath]; the story's knobs go back when the test ends.
Future<void> openStory<T extends Widget>(
  WidgetTester tester,
  String path, {
  Map<String, String> knobs = const {},
  Map<String, Map<String, String>> toolbar = const {},
  required List<Component> catalog,
}) async {
  await openCatalogPath(
    tester,
    path,
    knobs: knobs,
    toolbar: toolbar,
    catalog: catalog,
  );
  expect(find.byType(T), findsWidgets);
}

/// Picks the preset [value] of the knob [knob] on the story [openStory]
/// opened, in place, and asserts the knob decodes it.
///
/// It sets the knob's query group on the Widgetbook state, as the knobs panel
/// does, and pumps no new app, so the root-navigator check the open installed
/// keeps watching the later frames.
Future<void> pickKnob(WidgetTester tester, String knob, String value) async {
  final state = catalogState(tester);
  state.updateQueryGroup(knob, QueryGroup({'value': value}));
  await settleCatalog(tester);
  expectKnobs(state.story, {knob: value});
}

/// Opens the Example scenario [scenario] of the story at [storyPath] in
/// [catalog], and asserts that a [T] shows inside the scene and that
/// [toolbar] applied.
///
/// A [T] the frame around the scene builds (the callback report's
/// `ColumnLayout`, a theme's `ContainerLayout`) does not count, so name the
/// scene's own centerpiece.
///
/// An example of the [realUsesScenarioName] scenario opens by its own name,
/// alone on the stage.
///
/// Fails with a reason naming [scenario] when the story has no scenario and no
/// example of that name, since Widgetbook then opens no scenario. [toolbar] and
/// [catalog] work as in [openStory]; the root-navigator check is the same.
Future<void> openScenario<T extends Widget>(
  WidgetTester tester,
  String storyPath,
  String scenario, {
  Map<String, Map<String, String>> toolbar = const {},
  required List<Component> catalog,
}) {
  _listAlone(storyPath, scenario, catalog);
  return _openScene<T>(
    tester,
    helper: 'openScenario',
    storyPath: storyPath,
    scenario: scenario,
    sceneKey: exampleSceneKey,
    toolbar: toolbar,
    catalog: catalog,
  );
}

/// Lists the example [name] of the shared page of the story at [storyPath] as
/// a scenario until the test ends; does nothing when the story lists [name]
/// itself or has no such example.
void _listAlone(String storyPath, String name, List<Component> catalog) {
  final scenarios = [
    for (final component in catalog)
      for (final story in component.stories)
        if (story.path == storyPath) ...story.scenarios,
  ];
  if (scenarios.any((scenario) => scenario.name == name)) return;
  for (final shared in scenarios.whereType<RealUsesScenario>().toList()) {
    if (shared.examples.every((example) => example.name != name)) continue;
    addTearDown(shared.listAlone(name));
  }
}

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
  final state = await openCatalogPath(
    tester,
    '$storyPath/$scenario',
    toolbar: toolbar,
    catalog: catalog,
  );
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
