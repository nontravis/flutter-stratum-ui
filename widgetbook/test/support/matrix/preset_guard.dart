import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart'
    show WindowSize;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Theme;
import 'package:stratum_ui_widgetbook/kit/preset.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/widgetbook.dart' show Component, Story;

import '../catalog_pages.dart';
import '../open_story.dart';

/// The Playground of one component page that has a story set.
class PlaygroundCase {
  PlaygroundCase(this.page, this.story);

  final Component page;
  final Story story;

  String get description =>
      '${story.path} builds with each preset of each preset knob picked';
}

/// The Playground of each page of [pages] outside Foundation.
List<PlaygroundCase> playgroundCases(List<Component> pages) => [
  for (final page in pages)
    if (!isFoundation(page))
      for (final story in page.stories)
        if (story.name == StoryNames.playground) PlaygroundCase(page, story),
];

/// Registers one test per Playground of [pages] that builds the story with
/// each preset of each preset knob picked in place, the other knobs at their
/// first preset.
void presetKnobsGuard(List<Component> pages) {
  for (final playground in playgroundCases(pages)) {
    final story = playground.story;
    testWidgets(playground.description, skip: needsBrowser(story.path), (
      tester,
    ) async {
      // The desktop window: the test font is wider than the catalog's,
      // so row layouts overflow the mobile width here and not there.
      await openStory<Theme>(
        tester,
        story.path,
        catalog: [playground.page],
        toolbar: {
          'viewport': {'name': WindowSize.desktop.name},
        },
      );

      for (final arg in story.args.safeList) {
        if (arg is! PresetArgBase) continue;
        for (final preset in arg.values) {
          await pickKnob(tester, arg.name, preset.name);
          expect(
            tester.takeException(),
            isNull,
            reason: '${story.path}: ${arg.name} = ${preset.name}',
          );
        }
        await pickKnob(tester, arg.name, arg.values.first.name);
        expect(
          tester.takeException(),
          isNull,
          reason: '${story.path}: ${arg.name} back to ${arg.values.first.name}',
        );
      }
    });
  }
}
