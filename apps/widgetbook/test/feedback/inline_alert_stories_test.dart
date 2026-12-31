import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/inline_alert.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/feedback/inline_alert.stories.dart';

import 'gallery_support.dart';

void main() {
  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await openGallery<StratumInlineAlert>(tester, StratumInlineAlertComponent);

    expect(captionsOf(tester), [
      'No risk check in test mode',
      'A file did not upload',
      'A step is done',
    ]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a close button removes its example, which Show again brings '
      'back', (tester) async {
    await openGallery<StratumInlineAlert>(tester, StratumInlineAlertComponent);

    await press(tester, find.bySemanticsLabel('Close').first);

    expect(find.byType(StratumInlineAlert), findsNWidgets(2));
    await press(tester, find.widgetWithText(StratumButton, 'Show again'));
    expect(find.byType(StratumInlineAlert), findsNWidgets(3));
  });

  testWidgets('each action reports its press', (tester) async {
    await openGallery<StratumInlineAlert>(tester, StratumInlineAlertComponent);

    for (final label in ['Retry']) {
      await press(tester, find.text(label));
      expect(find.text('$label called'), findsOneWidget);
    }
  });
}
