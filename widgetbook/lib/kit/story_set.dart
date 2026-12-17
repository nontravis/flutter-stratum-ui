import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../shell/catalog_section.dart';
import 'example_gallery.dart';

/// The story names every component page uses, in display order.
abstract final class StoryNames {
  static const playground = 'Playground';
  static const variants = 'Variants';
  static const accessibility = 'Accessibility';

  /// The one story of examples; each real use or Figma gallery is a `Scenario`
  /// under it.
  static const example = 'Example';

  static const contrastAndLabels = 'Contrast and labels';
  static const keyboardAndFocus = 'Keyboard and focus';
  static const reducedMotion = 'Reduced motion';
  static const textScale = 'Text scale';
  static const targetSize = 'Target size';
  static const screenReader = 'Screen reader';
  static const everyTheme = 'Every theme';
  static const highContrast = 'High contrast';
  static const rightToLeft = 'Right to left';

  /// The scenarios of the Accessibility story, in display order.
  static const accessibilityScenarios = [
    contrastAndLabels,
    keyboardAndFocus,
    reducedMotion,
    textScale,
    targetSize,
    screenReader,
    everyTheme,
    highContrast,
    rightToLeft,
  ];

  /// The stories a layout primitive page (a `Layout` section page named
  /// `...Layout`, except a route-shown one) shows in place of [variants].
  static const recipes = [
    'Recipe: form row',
    'Recipe: card',
    'Recipe: list item',
    'Recipe: toolbar',
    'Recipe: page with drawer',
  ];
}

/// The full paths of the tile-grid pages: the Icons, Country flags, and
/// Payment pages of the Icons & Logos folder.
const _tileGridPagePaths = {
  '${CatalogFolder.iconsAndLogos}/Icons',
  '${CatalogFolder.iconsAndLogos}/Country flags',
  '${CatalogFolder.iconsAndLogos}/Payment',
};

/// The full paths of the layout pages whose layout an app shows through a
/// route: they keep [StoryNames.variants] in place of the recipes.
final _routeShownLayoutPagePaths = {
  '${CatalogSection.layout.label}/ModalLayout',
};

/// Whether [component] is a tile-grid page, whose tile grid and controls
/// replace the story set.
bool isTileGridPage(Component component) =>
    _tileGridPagePaths.contains(component.fullPath);

/// The fewest scenarios an Example story holds, and that count in words for
/// the breach message.
const _exampleScenarioMinimum = (count: 3, word: 'three');

/// One message per breach of the story-set order, empty when [component]
/// reads Playground, Variants (the five recipes on a layout primitive page: a
/// `Layout` section page whose name ends in `Layout`, a route-shown one
/// excepted),
/// Accessibility (holding the nine [StoryNames.accessibilityScenarios] in that
/// order), then one Example story that holds at least three local scenarios
/// (a gallery page, whose Example is one gallery scenario, is exempt from that
/// minimum), and empty for a tile-grid page, which keeps no story set.
///
/// Any other story name is a breach: a further use is a scenario of Example.
List<String> storySetProblems(Component component) {
  if (isTileGridPage(component)) return const [];
  final names = [for (final story in component.stories) story.name];
  final fixed = [
    StoryNames.playground,
    ..._isLayoutPage(component) ? StoryNames.recipes : [StoryNames.variants],
    StoryNames.accessibility,
    StoryNames.example,
  ];
  final path = component.fullPath;
  final problems = <String>[
    for (final name in fixed)
      if (!names.contains(name)) '$path: missing story "$name"',
    for (final name in names.toSet())
      if (!fixed.contains(name))
        '$path: "$name" is not a story of the page; show a use as a '
            'scenario of "${StoryNames.example}"',
    for (final name in fixed)
      if (names.where((other) => other == name).length > 1)
        '$path: story "$name" appears more than once',
  ];
  final present = names.where(fixed.contains).toSet().toList();
  if (!_sameList(present, fixed.where(names.contains).toList())) {
    problems.add('$path: stories must read ${fixed.join(', ')} in that order');
  }
  for (final story in component.stories) {
    if (story.name == StoryNames.example &&
        !isGalleryPage(component) &&
        story.scenarios.length < _exampleScenarioMinimum.count) {
      problems.add(
        '$path: "${StoryNames.example}" needs at least '
        '${_exampleScenarioMinimum.word} scenarios',
      );
    }
  }
  for (final story in component.stories) {
    if (story.name != StoryNames.accessibility) continue;
    final scenarios = [for (final scenario in story.scenarios) scenario.name];
    if (!_sameList(scenarios, StoryNames.accessibilityScenarios)) {
      problems.add(
        '$path: "${StoryNames.accessibility}" scenarios must read '
        '${StoryNames.accessibilityScenarios.join(', ')} in that order',
      );
    }
  }
  return problems;
}

bool _sameList(List<String> a, List<String> b) =>
    a.length == b.length &&
    Iterable.generate(a.length).every((i) => a[i] == b[i]);

/// Whether [component] is a layout primitive: a page of the `Layout` section
/// whose name ends in `Layout`, except a route-shown layout page. Other pages
/// of that section are components drawn in Figma and keep
/// [StoryNames.variants].
bool _isLayoutPage(Component component) =>
    component.path.split('/').first == CatalogSection.layout.label &&
    component.name.endsWith('Layout') &&
    !_routeShownLayoutPagePaths.contains(component.fullPath);

/// [child] in a box of [height] (and [width] when set): the way to show a
/// widget that fills its parent in a scrolling column, which leaves the height
/// unbounded.
Widget fixedBox({
  double? width,
  required double height,
  required Widget child,
}) => ContainerLayout(
  style: WidgetStyle(width: width, height: height),
  child: child,
);
