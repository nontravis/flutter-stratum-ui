import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../shell/catalog_section.dart';
import 'example_gallery.dart';
import 'example_scenario.dart';

/// The story names every component page uses, in display order.
abstract final class StoryNames {
  static const playground = 'Playground';
  static const variants = 'Variants';
  static const accessibility = 'Accessibility';

  /// The one story of examples; its real uses share one `Scenario`, apart from
  /// those that need the whole stage, and a Figma gallery is one.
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

  /// The last five scenarios of a Layout primitives page's Example story, in
  /// display order. They carry no colon, so [ExampleScenario] keeps them as
  /// written.
  static const recipeScenarios = [
    'Recipe - form row',
    'Recipe - card',
    'Recipe - list item',
    'Recipe - toolbar',
    'Recipe - page with a drawer',
  ];
}

/// The full paths of the tile-grid pages: the Icons, Country flags, and
/// Payment pages of the Icons & Logos folder.
const _tileGridPagePaths = {
  '${CatalogFolder.iconsAndLogos}/Icons',
  '${CatalogFolder.iconsAndLogos}/Country flags',
  '${CatalogFolder.iconsAndLogos}/Payment',
};

/// Whether [component] is a tile-grid page, whose tile grid and controls
/// replace the story set.
bool isTileGridPage(Component component) =>
    _tileGridPagePaths.contains(component.fullPath);

/// The fewest scenarios an Example story holds, and that count in words for
/// the breach message.
const _exampleScenarioMinimum = (count: 3, word: 'three');

/// One message per breach of the story-set order, empty when [component]
/// reads Playground, Variants, Accessibility (holding the nine
/// [StoryNames.accessibilityScenarios] in that order), then one Example story
/// that holds at least three examples of its own, each example of a
/// [RealUsesScenario] counted (a gallery page, whose Example is one gallery
/// scenario, is exempt from that minimum), and empty for a tile-grid page,
/// which keeps no story set.
///
/// A Layout primitives page's Example ends with the five
/// [StoryNames.recipeScenarios], and no other page holds one; on a page with a
/// [RealUsesScenario] they end that page, and one that needs the whole stage
/// stands after it.
///
/// Any other story name is a breach: a further use is a scenario of Example.
List<String> storySetProblems(Component component) {
  if (isTileGridPage(component)) return const [];
  final names = [for (final story in component.stories) story.name];
  final fixed = [
    StoryNames.playground,
    StoryNames.variants,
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
    if (story.name != StoryNames.example) continue;
    final shared = [
      for (final scenario in story.scenarios)
        if (scenario is RealUsesScenario)
          for (final example in scenario.examples) example.name,
    ];
    final apart = [
      for (final scenario in story.scenarios)
        if (scenario is! RealUsesScenario) scenario.name,
    ];
    final scenarios = [...shared, ...apart];
    final own = [
      for (final name in scenarios)
        if (!StoryNames.recipeScenarios.contains(name)) name,
    ];
    if (!isGalleryPage(component) &&
        own.length < _exampleScenarioMinimum.count) {
      problems.add(
        '$path: "${StoryNames.example}" needs at least '
        '${_exampleScenarioMinimum.word} scenarios of its own, apart from the '
        'recipe scenarios',
      );
    }
    final isPrimitive = component.path == CatalogFolder.layoutPrimitives;
    if (isPrimitive) {
      if (!_holdsRecipes(shared: shared, apart: apart)) {
        problems.add(
          '$path: "${StoryNames.example}" must end with the scenarios '
          '${StoryNames.recipeScenarios.join(', ')}',
        );
      }
    } else {
      for (final name in scenarios) {
        if (StoryNames.recipeScenarios.contains(name)) {
          problems.add(
            '$path: "$name" is a recipe scenario; only a Layout primitives '
            'page holds one',
          );
        }
      }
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

/// Whether a Layout primitives page's Example holds each recipe once, in
/// order: at the end of the [shared] page, or, for one that needs the whole
/// stage, among the scenarios [apart] after it. With no shared page, [apart]
/// ends with all of them.
bool _holdsRecipes({
  required List<String> shared,
  required List<String> apart,
}) {
  const recipes = StoryNames.recipeScenarios;
  if ([...shared, ...apart].where(recipes.contains).length != recipes.length) {
    return false;
  }
  for (final names in [shared, apart]) {
    final held = recipes.where(names.contains).toList();
    if (!_sameList(names.where(recipes.contains).toList(), held)) return false;
  }
  final ending = shared.isEmpty ? apart : shared;
  final tail = ending.where(recipes.contains).length;
  return ending.skip(ending.length - tail).every(recipes.contains);
}

bool _sameList(List<String> a, List<String> b) =>
    a.length == b.length &&
    Iterable.generate(a.length).every((i) => a[i] == b[i]);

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
