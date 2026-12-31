import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/callout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/feedback/callout.stories.dart';

import 'gallery_support.dart';

void main() {
  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await openGallery<StratumCallout>(tester, StratumCalloutComponent);

    expect(captionsOf(tester), [
      'A stream only for members',
      'Welcome to a new page',
      'The basics are done',
    ]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a close button removes its example, which Show again brings '
      'back', (tester) async {
    await openGallery<StratumCallout>(tester, StratumCalloutComponent);

    await press(tester, find.bySemanticsLabel('Close').first);

    expect(find.byType(StratumCallout), findsNWidgets(2));
    await press(tester, find.widgetWithText(StratumButton, 'Show again'));
    expect(find.byType(StratumCallout), findsNWidgets(3));
  });

  testWidgets('each action reports its press', (tester) async {
    await openGallery<StratumCallout>(tester, StratumCalloutComponent);

    for (final label in ['Invite teammates', 'Create a project']) {
      await press(tester, find.widgetWithText(StratumButton, label));
      expect(find.text('$label called'), findsOneWidget);
    }
    await press(tester, find.byType(StratumLinkText));
    expect(find.text('Go to Help Docs called'), findsOneWidget);
  });
}
