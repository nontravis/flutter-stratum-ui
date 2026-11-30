import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/components.g.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';

/// The size of the [T] the Playground of the page [name] draws, on a stage
/// that hands the story the whole viewport.
Future<Size> _playgroundSize<T extends Widget>(
  WidgetTester tester,
  String name,
) async {
  final page = components.singleWhere((component) => component.name == name);
  await openStory<T>(tester, '${page.fullPath}/${StoryNames.playground}');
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
