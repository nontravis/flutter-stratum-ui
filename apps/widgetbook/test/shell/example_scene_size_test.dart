import 'package:flutter_stratum_ui/src/components/feedback/buffering_bar/buffering_bar.dart';
import 'package:flutter_stratum_ui/src/components/feedback/indeterminate_progress_bar/indeterminate_progress_bar.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/progress_bar.dart';
import 'package:flutter_stratum_ui/src/components/feedback/segmented_bar/segmented_bar.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/feedback/buffering_bar.stories.dart';
import 'package:stratum_ui_widgetbook/feedback/indeterminate_progress_bar.stories.dart';
import 'package:stratum_ui_widgetbook/feedback/progress_bar.stories.dart';
import 'package:stratum_ui_widgetbook/feedback/segmented_bar.stories.dart';
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/widgetbook.dart' hide ThemeMode;

import '../support/open_story.dart';
import '../support/story_examples.dart';

/// The real-use Example scenes of these pages draw their own component and
/// follow the toolbar component size: none of them pins a size. A Figma gallery
/// scenario pins the sizes Figma draws, so it is left out; the icon button's
/// Example story holds only that gallery, so its page has no entry.
void main() {
  _followsToolbar<StratumProgressBar>(
    StratumProgressBarComponent,
    (bar) => bar.size,
  );
  _followsToolbar<StratumBufferingBar>(
    StratumBufferingBarComponent,
    (bar) => bar.size,
  );
  _followsToolbar<StratumSegmentedBar>(
    StratumSegmentedBarComponent,
    (bar) => bar.size,
  );
  _followsToolbar<StratumIndeterminateProgressBar>(
    StratumIndeterminateProgressBarComponent,
    (bar) => bar.size,
  );
}

void _followsToolbar<T extends Widget>(
  Component page,
  WidgetSize? Function(T widget) sizeOf,
) {
  final example = page.stories.singleWhere(
    (story) => story.name == StoryNames.example,
  );
  for (final scenario in storyExamples(example)) {
    if (scenario is ExampleGalleryScenario) continue;
    testWidgets('${page.name} Example "${scenario.name}" sets no size on its '
        'component, so the toolbar size reaches it', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await openScenario<T>(
        tester,
        '${page.fullPath}/${StoryNames.example}',
        scenario.name,
        catalog: [page],
        toolbar: const {
          'component-size': {'size': 'huge'},
        },
      );

      final sizes = [
        for (final widget in tester.widgetList<T>(find.byType(T)))
          sizeOf(widget),
      ];
      expect(sizes, isNotEmpty);
      expect(sizes, everyElement(isNull));
      await tester.pumpWidget(const SizedBox());
    });
  }
}
