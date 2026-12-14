import 'package:stratum_ui_widgetbook/components.g.dart' show components;
import 'package:widgetbook/widgetbook.dart' show Component, Scenario, Story;

import '../support/catalog_pages.dart';

/// What a [RenderCase] opens.
enum RenderKind { story, scenario, docs }

/// One catalog route the render test opens.
class RenderCase {
  const RenderCase({
    required this.component,
    required this.kind,
    required this.route,
    required this.label,
    this.story,
    this.scenario,
  });

  final Component component;
  final RenderKind kind;

  /// The story a [RenderKind.story] case opens, which its route must reach.
  final Story? story;

  /// The scenario a [RenderKind.scenario] case opens, which its route must
  /// reach.
  final Scenario? scenario;

  /// The catalog path the app opens at.
  final String route;

  /// The test name.
  final String label;
}

/// The catalog's pages by section, keyed as [groupBySection] does.
///
/// Each key has one `<key>_test.dart` here that opens its pages.
final Map<String, List<Component>> renderedSections = groupBySection(
  components,
);

/// Groups [pages] by the first segment of their path (the section's tree
/// folder), in order, keyed by that segment's lowercase letters and digits:
/// `Foundation` is `foundation`, and `─── Form ────` is `form`.
Map<String, List<Component>> groupBySection(List<Component> pages) {
  final sections = <String, List<Component>>{};
  for (final page in pages) {
    final folder = page.path.split('/').first;
    final key = folder.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
    sections.putIfAbsent(key, () => []).add(page);
  }
  return sections;
}

/// One case per story, per scenario, and per component Docs page of
/// [components], leaving out the pages that draw only in a browser.
List<RenderCase> renderCases(List<Component> components) => [
  for (final component in components)
    if (!needsBrowser(component.fullPath)) ...[
      for (final story in component.stories) ...[
        RenderCase(
          component: component,
          kind: RenderKind.story,
          story: story,
          route: story.path,
          label: story.path,
        ),
        for (final scenario in story.scenarios)
          RenderCase(
            component: component,
            kind: RenderKind.scenario,
            scenario: scenario,
            route: scenario.path,
            label: scenario.path,
          ),
      ],
      RenderCase(
        component: component,
        kind: RenderKind.docs,
        route: component.docsPath,
        label: component.docsPath,
      ),
    ],
];
