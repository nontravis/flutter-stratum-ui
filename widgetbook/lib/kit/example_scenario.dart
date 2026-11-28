import 'package:flutter/widgets.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import 'callback_report.dart';

/// A scenario of an Example story that draws its own [scene].
class ExampleScenario<TWidget extends Widget, TArgs extends StoryArgs<TWidget>>
    extends Scenario<TWidget, TArgs> {
  ExampleScenario({required super.name, required this.scene});

  /// Builds this scenario's real-world screen around the page's component.
  final WidgetBuilder scene;

  @override
  Widget buildWithConfig(BuildContext context, Config config) =>
      _ExampleSceneScope(
        scene: scene,
        child: super.buildWithConfig(context, config),
      );
}

/// Carries the [scene] of the scenario being built down to [exampleSetup].
class _ExampleSceneScope extends InheritedWidget {
  const _ExampleSceneScope({required this.scene, required super.child});

  final WidgetBuilder scene;

  static WidgetBuilder? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ExampleSceneScope>()?.scene;

  @override
  bool updateShouldNotify(_ExampleSceneScope oldWidget) =>
      scene != oldWidget.scene;
}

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
  final scene =
      _ExampleSceneScope.maybeOf(context) ??
      WidgetbookState.maybeOf(context)?.story?.scenarios
          .whereType<ExampleScenario<Widget, StoryArgs<Widget>>>()
          .firstOrNull
          ?.scene;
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
