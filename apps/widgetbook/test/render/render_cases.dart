import 'package:stratum_ui_widgetbook/components.g.dart' show components;
import 'package:stratum_ui_widgetbook/kit/story_set.dart' show StoryNames;
import 'package:stratum_ui_widgetbook/shell/catalog_section.dart'
    show CatalogFolder, CatalogSection;
import 'package:widgetbook/widgetbook.dart' show Component, Scenario, Story;

import '../support/catalog_pages.dart';

/// The toolbar settings a case opens under unless it sets its own: the mobile
/// window in Thai.
const defaultRenderToolbar = {
  'viewport': {'name': 'mobile'},
  'locale': {'name': 'th'},
};

const _largeTextToolbar = {
  ...defaultRenderToolbar,
  'text-scale': {'factor': '2.00'},
};

/// The toolbar of the Example pass in English, dark, and right to left, at
/// large text.
const _englishDarkRtlToolbar = {
  'viewport': {'name': 'mobile'},
  'text-scale': {'factor': '2.00'},
  'locale': {'name': 'en'},
  'theme': {'name': 'default · Dark'},
  'right-to-left': {'enabled': 'true'},
};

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
    this.toolbar = defaultRenderToolbar,
    this.expectsNoThai = false,
    this.expectsThai = false,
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

  /// The toolbar settings the case opens under, by addon query key.
  final Map<String, Map<String, String>> toolbar;

  /// Whether the Example scene must draw or label no Thai text, as it opens in
  /// English.
  final bool expectsNoThai;

  /// Whether the Example scene must draw or label Thai text, as it opens in
  /// Thai.
  final bool expectsThai;
}

/// The catalog's pages by section, keyed as [groupBySection] does.
///
/// Each key has one `<key>_test.dart` here that opens its pages, or
/// `<key>_<part>_test.dart` parts that divide them by [sectionPart].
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

/// Whether [component] is a Layout primitives page or a Layout page, whose
/// Variants boxes must hold their text at large text.
bool _isLayoutPage(Component component) =>
    component.path == CatalogFolder.layoutPrimitives ||
    component.path == CatalogSection.layout.label;

/// One case per story, per scenario, and per component Docs page of
/// [components], leaving out the pages that draw only in a browser; the
/// Variants story of a Layout page also opens at large text in Thai, and in
/// English, dark, and right to left; each Example scenario also opens at large text in Thai, and in English, dark,
/// and right to left; a recipe scenario skips the Thai pass, since its scene
/// holds no Thai text.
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
        if (story.name == StoryNames.variants && _isLayoutPage(component)) ...[
          RenderCase(
            component: component,
            kind: RenderKind.story,
            story: story,
            route: story.path,
            label: '${story.path} at 2.00x text in Thai',
            toolbar: _largeTextToolbar,
          ),
          RenderCase(
            component: component,
            kind: RenderKind.story,
            story: story,
            route: story.path,
            label:
                '${story.path} at 2.00x text in English, dark, right to left',
            toolbar: _englishDarkRtlToolbar,
          ),
        ],
        for (final scenario in story.scenarios) ...[
          RenderCase(
            component: component,
            kind: RenderKind.scenario,
            scenario: scenario,
            route: scenario.path,
            label: scenario.path,
          ),
          if (story.name == StoryNames.example) ...[
            if (!StoryNames.recipeScenarios.contains(scenario.name))
              RenderCase(
                component: component,
                kind: RenderKind.scenario,
                scenario: scenario,
                route: scenario.path,
                label: '${scenario.path} at 2.00x text in Thai',
                toolbar: _largeTextToolbar,
                expectsThai: true,
              ),
            RenderCase(
              component: component,
              kind: RenderKind.scenario,
              scenario: scenario,
              route: scenario.path,
              label:
                  '${scenario.path} at 2.00x text in English, dark, '
                  'right to left',
              toolbar: _englishDarkRtlToolbar,
              expectsNoThai: true,
            ),
          ],
        ],
      ],
      RenderCase(
        component: component,
        kind: RenderKind.docs,
        route: component.docsPath,
        label: component.docsPath,
      ),
    ],
];

/// The pages of [section] that part [part] of [parts] opens (1-based).
///
/// Pages go largest first, by case count and then by path, each to the part
/// with the fewest cases so far, so the parts stay balanced as pages grow and
/// every page lands in exactly one part. The result keeps [section]'s order.
List<Component> sectionPart(List<Component> section, int part, int parts) {
  assert(part >= 1 && part <= parts, 'part $part is outside 1..$parts');
  final sized = [
    for (final page in section) (page: page, size: renderCases([page]).length),
  ];
  sized.sort((a, b) {
    final bySize = b.size.compareTo(a.size);
    return bySize != 0 ? bySize : a.page.fullPath.compareTo(b.page.fullPath);
  });
  final load = List.filled(parts, 0);
  final mine = <Component>{};
  for (final (:page, :size) in sized) {
    var lightest = 0;
    for (var i = 1; i < parts; i++) {
      if (load[i] < load[lightest]) lightest = i;
    }
    load[lightest] += size;
    if (lightest == part - 1) mine.add(page);
  }
  return [
    for (final page in section)
      if (mine.contains(page)) page,
  ];
}
