import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/overlay/rich_tooltip.stories.dart';
import 'package:stratum_ui_widgetbook/overlay/simple_tooltip.stories.dart';
import 'package:stratum_ui_widgetbook/overlay/simple_tooltip_container.stories.dart';

import '../support/open_catalog_path.dart';
import '../support/press_shortcut.dart';

void main() {
  for (final (page, shortcut, key, report) in [
    (
      StratumSimpleTooltipComponent,
      'Primary B',
      LogicalKeyboardKey.keyB,
      'bold shortcut called',
    ),
    (
      StratumSimpleTooltipContainerComponent,
      'Primary B',
      LogicalKeyboardKey.keyB,
      'bold shortcut called',
    ),
    (
      StratumRichTooltipComponent,
      'Primary K',
      LogicalKeyboardKey.keyK,
      'share shortcut called',
    ),
  ]) {
    testWidgets('the ${page.name} Playground reports the keys its bubble '
        'shows, each time once', (tester) async {
      await openCatalogPath(
        tester,
        '${page.fullPath}/${StoryNames.playground}',
        knobs: {'shortcut': shortcut},
        catalog: [page],
      );
      expect(find.text(report), findsNothing);

      await pressShortcut(tester, key);
      expect(find.text(report), findsOneWidget);
      await pressShortcut(tester, key);
      expect(find.text(report), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
