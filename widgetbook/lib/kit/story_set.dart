import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../shell/catalog_section.dart';

/// The story names every component page uses, in display order.
abstract final class StoryNames {
  static const playground = 'Playground';
  static const variants = 'Variants';
  static const accessibility = 'Accessibility';

  /// The one story of real use; each use is a `Scenario` under it.
  static const example = 'Example';

  /// The stories a `Layout` page shows in place of [variants].
  static const recipes = [
    'Recipe: form row',
    'Recipe: card',
    'Recipe: list item',
    'Recipe: toolbar',
    'Recipe: page with drawer',
  ];
}

/// The state frames [accessibilityFrames] accepts, besides the three it
/// always shows.
const _stateFrameLabels = {'Loading', 'Error', 'Empty'};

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
/// reads Playground, Variants (the five recipes on a `Layout` page),
/// Accessibility, then one Example story that holds at least three local
/// scenarios, and empty for a tile-grid page, which keeps no story set.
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
        story.scenarios.length < _exampleScenarioMinimum.count) {
      problems.add(
        '$path: "${StoryNames.example}" needs at least '
        '${_exampleScenarioMinimum.word} scenarios',
      );
    }
  }
  return problems;
}

bool _sameList(List<String> a, List<String> b) =>
    a.length == b.length &&
    Iterable.generate(a.length).every((i) => a[i] == b[i]);

bool _isLayoutPage(Component component) =>
    component.path.split('/').first == CatalogSection.layout.label;

/// [child] in a box of [height] (and [width] when set): the way to show a
/// widget that fills its parent in a frame list, since a scrolling frame
/// column leaves the height unbounded.
Widget fixedBox({
  double? width,
  required double height,
  required Widget child,
}) => ContainerLayout(
  style: WidgetStyle(width: width, height: height),
  child: child,
);

/// The logical size every accessibility frame's stage shows its content at:
/// the catalog's mobile width, so a stage that sizes itself to its content
/// (an `Overlay.wrap` the Toast page builds) never reads the unbounded
/// height the frames column gives it and lays its entries out 0 px wide.
const Size _accessibilityStageSize = Size(390, 480);

/// The accessibility frames of a component page: `200% text`,
/// `Right to left`, `Disabled` when [disabled] is set, then one frame per
/// [states] key (`Loading`, `Error`, or `Empty`).
///
/// Each frame's stage is bounded to [_accessibilityStageSize] and publishes
/// that size as its `MediaQuery.size`, so a frame's overlays size and place
/// their entries as they would in a window of that size.
///
/// Throws an [ArgumentError] for a [states] key outside that set.
///
/// Pass [disabled] only when the widget takes the shared `disabled` prop.
Widget accessibilityFrames({
  required WidgetBuilder build,
  WidgetBuilder? disabled,
  Map<String, WidgetBuilder> states = const {},
}) {
  for (final key in states.keys) {
    if (!_stateFrameLabels.contains(key)) {
      throw ArgumentError.value(
        key,
        'states',
        'key must be one of $_stateFrameLabels',
      );
    }
  }
  return ColumnLayout(
    scroll: const Scroll(),
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: 16,
    children: [
      _Frame(
        label: '200% text',
        child: _Stage(textScaler: const TextScaler.linear(2), builder: build),
      ),
      _Frame(
        label: 'Right to left',
        child: _Stage(textDirection: TextDirection.rtl, builder: build),
      ),
      if (disabled != null)
        _Frame(
          label: 'Disabled',
          child: _Stage(builder: disabled),
        ),
      for (final MapEntry(:key, :value) in states.entries)
        _Frame(
          label: key,
          child: _Stage(builder: value),
        ),
    ],
  );
}

/// A label above the content it names.
class _Frame extends StatelessWidget {
  const _Frame({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => ColumnLayout(
    crossAxisAlignment: CrossAxisAlignment.start,
    gap: 4,
    children: [Text(label), child],
  );
}

/// [builder] on the bounded [_accessibilityStageSize] stage, under the
/// frame's [textScaler] and [textDirection] (each falls back to the ambient
/// value), in an [Overlay] of its own so a notice the frame opens draws
/// inside the frame, under its settings. The stage has no `Navigator` of its
/// own, so a route draws outside the frame.
class _Stage extends StatelessWidget {
  const _Stage({this.textScaler, this.textDirection, required this.builder});

  final TextScaler? textScaler;
  final TextDirection? textDirection;
  final WidgetBuilder builder;

  @override
  Widget build(BuildContext context) => ContainerLayout(
    fit: BoxFit.contain,
    style: WidgetStyle(
      width: _accessibilityStageSize.width,
      height: _accessibilityStageSize.height,
      clipBehavior: Clip.hardEdge,
    ),
    child: SizedBox.fromSize(
      size: _accessibilityStageSize,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          size: _accessibilityStageSize,
          textScaler: textScaler ?? MediaQuery.textScalerOf(context),
        ),
        child: WindowSizeScope(
          child: _FrameTheme(
            child: Directionality(
              textDirection: textDirection ?? Directionality.of(context),
              child: Overlay.wrap(
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: Builder(builder: builder),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// A [StratumThemeApplication] of the toolbar's theme set and mode, inside a
/// frame, so the Material theme resolves under the frame's window size and
/// text scale instead of the toolbar's (the theme addon resolved it once,
/// above the frame). Without an application above, the frame has none either.
class _FrameTheme extends StatelessWidget {
  const _FrameTheme({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final outer = context
        .dependOnInheritedWidgetOfExactType<StratumThemeApplication>();
    if (outer == null) return child;
    return StratumThemeApplication(
      themes: outer.themes,
      themeMode: outer.themeMode,
      child: child,
    );
  }
}
