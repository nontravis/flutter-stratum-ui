import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/status_dot.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/status_indicator.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/badge.stories.dart';
import 'package:stratum_ui_widgetbook/display/counter.stories.dart';
import 'package:stratum_ui_widgetbook/display/status_dot.stories.dart';
import 'package:stratum_ui_widgetbook/display/status_indicator.stories.dart';
import 'package:stratum_ui_widgetbook/display/tag.stories.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:widgetbook/widgetbook.dart' show Component;

import '../support/open_story.dart';

final _catalog = <Component>[
  StratumBadgeComponent,
  StratumCounterComponent,
  StratumStatusDotComponent,
  StratumStatusIndicatorComponent,
  StratumTagComponent,
];

/// The size of the [T] the Playground of the page [name] draws, on a stage
/// that hands the story the whole viewport.
Future<Size> _playgroundSize<T extends Widget>(
  WidgetTester tester,
  String name,
) async {
  final page = _catalog.singleWhere((component) => component.name == name);
  await openStory<T>(
    tester,
    '${page.fullPath}/${StoryNames.playground}',
    catalog: _catalog,
  );
  final size = tester.getSize(find.byType(T).first);
  await tester.pumpWidget(const SizedBox());
  return size;
}

void main() {
  group('a chip Playground draws the chip at its content size, not at the '
      'size of the stage', () {
    testWidgets('Counter', (tester) async {
      expect(
        await _playgroundSize<StratumCounter>(tester, 'Counter'),
        const Size(20, 20),
      );
    });

    testWidgets('Status dot', (tester) async {
      expect(
        await _playgroundSize<StratumStatusDot>(tester, 'Status dot'),
        const Size(8, 8),
      );
    });

    testWidgets('Status indicator', (tester) async {
      final size = await _playgroundSize<StratumStatusIndicator>(
        tester,
        'Status indicator',
      );

      expect(size.height, 24);
      expect(size.width, lessThan(200));
    });

    testWidgets('Badge', (tester) async {
      final size = await _playgroundSize<StratumBadge>(tester, 'Badge');

      expect(size.height, 20);
      expect(size.width, lessThan(200));
    });

    testWidgets('Tag', (tester) async {
      final size = await _playgroundSize<StratumTag>(tester, 'Tag');

      expect(size.height, 24);
      expect(size.width, lessThan(200));
    });
  });
}
