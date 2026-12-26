import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover_container.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip_container.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/kit/example_scenario.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';
import 'package:stratum_ui_widgetbook/overlay/popover_container.stories.dart'
    as popover;
import 'package:stratum_ui_widgetbook/overlay/rich_tooltip_container.stories.dart'
    as tooltip;

import '../support/open_catalog_path.dart';
import '../support/open_story.dart';

final _popoverPage = popover.StratumPopoverContainerComponent;
final _tooltipPage = tooltip.StratumRichTooltipContainerComponent;

const _english = {
  'locale': {'name': 'en'},
};

Finder _inScene(Type type) => find.descendant(
  of: find.byKey(exampleSceneKey),
  matching: find.byType(type),
);

/// Opens the viewer from the preview, taps inside it, then sends Escape.
Future<void> _openAndCloseViewer(WidgetTester tester) async {
  await tester.tap(find.byType(StratumMediaPreview));
  await settleCatalog(tester);
  expect(find.byType(MediaViewer), findsOneWidget);

  await tester.tap(find.byType(MediaViewer));
  await settleCatalog(tester);
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await settleCatalog(tester);

  expect(find.byType(MediaViewer), findsNothing);
}

void main() {
  testWidgets('closing the viewer in the popover scene comes back to the open '
      'popover', (tester) async {
    await openScenario<StratumPopoverContainer>(
      tester,
      '${_popoverPage.fullPath}/${StoryNames.example}',
      'Learning - a tour picture in a popover',
      toolbar: _english,
      catalog: [_popoverPage],
    );
    await tester.tap(_inScene(StratumIconButton));
    await settleCatalog(tester);

    await _openAndCloseViewer(tester);

    expect(find.text('Take the tour'), findsOneWidget);
  });

  testWidgets('closing the viewer in the tooltip scene comes back to the open '
      'tooltip', (tester) async {
    await openScenario<StratumRichTooltipContainer>(
      tester,
      '${_tooltipPage.fullPath}/${StoryNames.example}',
      'Photos - a picture in a feature hint',
      toolbar: _english,
      catalog: [_tooltipPage],
    );
    await tester.longPress(_inScene(StratumButton));
    await settleCatalog(tester);

    await _openAndCloseViewer(tester);

    expect(find.text('Crop a picture'), findsOneWidget);
  });
}
