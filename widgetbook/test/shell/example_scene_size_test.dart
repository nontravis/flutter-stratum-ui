import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/buffering_bar/buffering_bar.dart';
import 'package:flutter_stratum_ui/src/components/feedback/indeterminate_progress_bar/indeterminate_progress_bar.dart';
import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/progress_bar.dart';
import 'package:flutter_stratum_ui/src/components/feedback/segmented_bar/segmented_bar.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';
import '../support/sections/control_pages.dart';
import '../support/sections/feedback_pages.dart';

/// The Example scenes of these pages draw their own component and follow the
/// toolbar component size: none of them pins a size.
void main() {
  _followsToolbar<StratumProgressBar>('Progress bar', (bar) => bar.size);
  _followsToolbar<StratumBufferingBar>('Buffering bar', (bar) => bar.size);
  _followsToolbar<StratumSegmentedBar>('Segmented bar', (bar) => bar.size);
  _followsToolbar<StratumIndeterminateProgressBar>(
    'Indeterminate progress bar',
    (bar) => bar.size,
  );
  _followsToolbar<StratumIconButton>('Icon button', (button) => button.size);
}

void _followsToolbar<T extends Widget>(
  String pageName,
  WidgetSize? Function(T widget) sizeOf,
) {
  final page = [
    ...controlPages,
    ...feedbackPages,
  ].singleWhere((page) => page.name == pageName);
  final example = page.stories.singleWhere(
    (story) => story.name == StoryNames.example,
  );
  for (final scenario in example.scenarios) {
    testWidgets('$pageName Example "${scenario.name}" sets no size on its '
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
