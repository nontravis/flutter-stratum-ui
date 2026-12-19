import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import 'callback_report.dart';

/// A scenario that draws its own [scene] in place of the page's component.
class SceneScenario<TWidget extends Widget, TArgs extends StoryArgs<TWidget>>
    extends Scenario<TWidget, TArgs> {
  SceneScenario({required super.name, required this.scene});

  /// Builds this scenario's screen around the page's component.
  final WidgetBuilder scene;

  @override
  Widget buildWithConfig(BuildContext context, Config config) =>
      _SceneScope(scene: scene, child: super.buildWithConfig(context, config));
}

/// A scenario of an Example story that draws its own scene; a name written
/// "App type: use" reads "App type - use" in the catalog.
class ExampleScenario<TWidget extends Widget, TArgs extends StoryArgs<TWidget>>
    extends SceneScenario<TWidget, TArgs> {
  // WORKAROUND: Widgetbook builds node paths with package:path in platform
  // style, and on web (URL style) a name holding `:` reads as a URL scheme and
  // drops the path above it; remove when Widgetbook builds node paths with a
  // posix path context on web.
  ExampleScenario({required String name, required super.scene})
    : super(name: name.replaceFirst(': ', ' - '));
}

/// Carries the scene of the scenario being built down to a story's `setup:`.
class _SceneScope extends InheritedWidget {
  const _SceneScope({required this.scene, required super.child});

  final WidgetBuilder scene;

  static WidgetBuilder? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SceneScope>()?.scene;

  @override
  bool updateShouldNotify(_SceneScope oldWidget) => scene != oldWidget.scene;
}

/// The scene of the scenario being built, else the first [SceneScenario] of
/// the open story, else null.
WidgetBuilder? sceneOf(BuildContext context) =>
    _SceneScope.maybeOf(context) ??
    WidgetbookState.maybeOf(context)?.story?.scenarios
        .whereType<SceneScenario<Widget, StoryArgs<Widget>>>()
        .firstOrNull
        ?.scene;

/// The key of the root of every scene [exampleSetup] draws, so a test finds
/// the scene's own widgets apart from the frame around it.
const exampleSceneKey = Key('example scene');

/// The `setup:` of an Example story: drops the page widget and draws the
/// scene of the open scenario, or of the story's first one, under
/// [exampleSceneKey].
Widget exampleSetup(
  BuildContext context,
  Widget child,
  StoryArgs<Widget> args,
) {
  final scene = sceneOf(context);
  if (scene == null) {
    throw StateError(
      'exampleSetup found no scene: the story has no ExampleScenario.',
    );
  }
  return CallbackReport(
    child: KeyedSubtree(
      key: exampleSceneKey,
      child: Builder(builder: scene),
    ),
  );
}
