import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import 'callback_report.dart';
import 'example_gallery.dart';

/// A scenario that draws its own [scene] in place of the page's component.
class SceneScenario<TWidget extends Widget, TArgs extends StoryArgs<TWidget>>
    extends Scenario<TWidget, TArgs> {
  SceneScenario({required super.name, required this.scene});

  /// Builds this scenario's screen around the page's component.
  final WidgetBuilder scene;

  @override
  Widget buildWithConfig(BuildContext context, Config config) => _SceneScope(
    scenario: this,
    child: super.buildWithConfig(context, config),
  );

  /// The scene as [exampleSetup] draws it.
  Widget _drawExample() => _FramedScene(scene: scene);
}

/// A scenario of an Example story that draws its own scene; a name written
/// "App type: use" reads "App type - use" in the catalog.
class ExampleScenario<TWidget extends Widget, TArgs extends StoryArgs<TWidget>>
    extends SceneScenario<TWidget, TArgs> {
  // WORKAROUND: Widgetbook builds node paths with package:path in platform
  // style, and on web (URL style) a name holding `:` reads as a URL scheme and
  // drops the path above it; remove when Widgetbook builds node paths with a
  // posix path context on web.
  ExampleScenario({
    required String name,
    required super.scene,
    this.needsWholeStage = false,
  }) : super(name: name.replaceFirst(': ', ' - '));

  /// Whether [exampleScenarios] keeps this example a scenario of its own: it
  /// opens a route or an overlay over the stage, or fills the stage with a
  /// page, a scroll, or a drag of its own.
  final bool needsWholeStage;
}

/// The scenarios of an Example story: one named [realUsesScenarioName] that
/// draws every example of [examples] not marked
/// [ExampleScenario.needsWholeStage], then each marked one under its own name.
///
/// Asserts [examples] is not empty and no name repeats.
List<ExampleScenario<TWidget, TArgs>> exampleScenarios<
  TWidget extends Widget,
  TArgs extends StoryArgs<TWidget>
>(List<ExampleScenario<TWidget, TArgs>> examples) {
  assert(examples.isNotEmpty);
  assert(
    examples.map((example) => example.name).toSet().length == examples.length,
  );
  final shared = [
    for (final example in examples)
      if (!example.needsWholeStage) example,
  ];
  return [
    if (shared.isNotEmpty) RealUsesScenario(examples: shared),
    for (final example in examples)
      if (example.needsWholeStage) example,
  ];
}

/// The scenario that draws [examples] in one column that scrolls, each with its
/// name under it; [exampleScenarios] makes it.
class RealUsesScenario<TWidget extends Widget, TArgs extends StoryArgs<TWidget>>
    extends ExampleScenario<TWidget, TArgs> {
  RealUsesScenario({required this.examples})
    : super(
        name: realUsesScenarioName,
        scene: (context) => _RealUses(examples: examples),
      );

  /// The examples on the page, in the order drawn.
  final List<ExampleScenario<TWidget, TArgs>> examples;

  /// Lists the example [name] in the story as a scenario of its own, so a test
  /// opens it alone; call the result to take it off again.
  @visibleForTesting
  VoidCallback listAlone(String name) {
    final example = examples.singleWhere((example) => example.name == name);
    final alone = ExampleScenario<TWidget, TArgs>(
      name: example.name,
      scene: example.scene,
    )..story = story;
    story.scenarios.add(alone);
    return () => story.scenarios.remove(alone);
  }

  /// Each example brings its own report and [exampleSceneKey].
  @override
  Widget _drawExample() => Builder(builder: scene);
}

class _RealUses extends StatelessWidget {
  const _RealUses({required this.examples});

  final List<SceneScenario<Widget, StoryArgs<Widget>>> examples;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, stage) => ExampleGallery(
      scrollsSideways: false,
      examples: [
        for (final example in examples)
          (
            caption: example.name,
            build: (_) => ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: stage.maxWidth,
                maxWidth: stage.maxWidth,
                maxHeight: stage.maxHeight,
              ),
              child: example._drawExample(),
            ),
          ),
      ],
    ),
  );
}

/// One scene with its own callback report, under [exampleSceneKey].
class _FramedScene extends StatelessWidget {
  const _FramedScene({required this.scene});

  final WidgetBuilder scene;

  @override
  Widget build(BuildContext context) => CallbackReport(
    child: KeyedSubtree(
      key: exampleSceneKey,
      child: Builder(builder: scene),
    ),
  );
}

/// Carries the scene of the scenario being built down to a story's `setup:`.
class _SceneScope extends InheritedWidget {
  const _SceneScope({required this.scenario, required super.child});

  final SceneScenario<Widget, StoryArgs<Widget>> scenario;

  static SceneScenario<Widget, StoryArgs<Widget>>? maybeOf(
    BuildContext context,
  ) => context.dependOnInheritedWidgetOfExactType<_SceneScope>()?.scenario;

  @override
  bool updateShouldNotify(_SceneScope oldWidget) =>
      scenario != oldWidget.scenario;
}

/// The scene of the scenario being built, else the first [SceneScenario] of
/// the open story, else null.
WidgetBuilder? sceneOf(BuildContext context) => _scenarioOf(context)?.scene;

SceneScenario<Widget, StoryArgs<Widget>>? _scenarioOf(BuildContext context) =>
    _SceneScope.maybeOf(context) ??
    WidgetbookState.maybeOf(context)?.story?.scenarios
        .whereType<SceneScenario<Widget, StoryArgs<Widget>>>()
        .firstOrNull;

/// The key of the root of every scene [exampleSetup] draws, so a test finds
/// the scene's own widgets apart from the frame around it; the
/// [realUsesScenarioName] scenario holds one per example.
const exampleSceneKey = Key('example scene');

/// The `setup:` of an Example story: drops the page widget and draws the
/// scene of the open scenario, or of the story's first one, under
/// [exampleSceneKey].
Widget exampleSetup(
  BuildContext context,
  Widget child,
  StoryArgs<Widget> args,
) {
  final scenario = _scenarioOf(context);
  if (scenario == null) {
    throw StateError(
      'exampleSetup found no scene: the story has no ExampleScenario.',
    );
  }
  return scenario._drawExample();
}
