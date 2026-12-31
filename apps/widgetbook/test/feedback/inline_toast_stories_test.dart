import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_plain_look.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/feedback/inline_toast.stories.dart';

import 'gallery_support.dart';

void main() {
  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await openGallery<StratumToastPlainLook>(tester, StratumToastHostComponent);

    expect(captionsOf(tester), [
      'Reminders cannot be shown',
      'A contract link was copied',
      'New recommendations',
      'A group was created',
      'A canvas loads',
    ]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a close button and an action each close their notice, which '
      'Show again brings back', (tester) async {
    await openGallery<StratumToastPlainLook>(tester, StratumToastHostComponent);
    final looks = find.byType(StratumToastPlainLook);
    final showAgain = find.widgetWithText(StratumButton, 'Show again');

    await press(tester, find.bySemanticsLabel('Close'));
    expect(looks, findsNWidgets(4));
    await press(tester, showAgain);
    expect(looks, findsNWidgets(5));

    await press(tester, find.widgetWithText(StratumButton, 'Undo'));
    expect(find.text('Undo called'), findsOneWidget);
    expect(looks, findsNWidgets(4));
    await tester.pumpWidget(const SizedBox());
  });
}
