import 'package:flutter/widgets.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

/// Every example of the Example story [story], those of the shared page first,
/// so a loop over them reaches each scene wherever it stands.
///
/// An example of the shared page has no story of its own: open it by name with
/// `openScenario`, or draw its scene.
List<SceneScenario<Widget, StoryArgs<Widget>>> storyExamples(Story story) => [
  for (final scenario
      in story.scenarios.cast<SceneScenario<Widget, StoryArgs<Widget>>>())
    if (scenario is RealUsesScenario<Widget, StoryArgs<Widget>>)
      ...scenario.examples
    else
      scenario,
];
