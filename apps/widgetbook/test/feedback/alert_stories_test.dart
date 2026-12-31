import 'package:flutter_stratum_ui/src/components/control/link/link_text.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/alert/alert.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/feedback/alert.stories.dart';

import 'gallery_support.dart';

void main() {
  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await openGallery<StratumAlert>(tester, StratumAlertComponent);

    expect(captionsOf(tester), [
      'Payout details are missing',
      'Verify an email address',
      'A purchase went through',
      'A delivery promise',
    ]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a close button removes its alert, which Show again brings '
      'back', (tester) async {
    await openGallery<StratumAlert>(tester, StratumAlertComponent);

    await press(tester, find.bySemanticsLabel('Close').first);

    expect(find.byType(StratumAlert), findsNWidgets(3));
    await press(tester, find.widgetWithText(StratumButton, 'Show again'));
    expect(find.byType(StratumAlert), findsNWidgets(4));
  });

  testWidgets('each action reports its press', (tester) async {
    await openGallery<StratumAlert>(tester, StratumAlertComponent);

    for (final label in [
      'Add bank details',
      'Resend email',
      'Contact support',
    ]) {
      await press(tester, find.widgetWithText(StratumButton, label));
      expect(find.text('$label called'), findsOneWidget);
    }
    await press(tester, find.byType(StratumLinkText));
    expect(find.text('Here’s how called'), findsOneWidget);
  });

  testWidgets('each example draws the look Figma draws', (tester) async {
    await openGallery<StratumAlert>(tester, StratumAlertComponent);

    expect(
      [
        for (final each in tester.widgetList<StratumAlert>(
          find.byType(StratumAlert),
        ))
          _lookOf(each),
      ],
      [
        'negative medium large destructive null',
        'positive light large filled ghost',
        'positive medium large null null',
        'info light large null null',
      ],
    );
    await tester.pumpWidget(const SizedBox());
  });
}

/// The look of [each], its button styles last.
String _lookOf(StratumAlert each) =>
    '${each.feedbackState?.name} '
    '${each.accent.name} ${each.size?.name} '
    '${each.primaryButton?.style?.name} '
    '${each.secondaryButton?.style?.name}';
