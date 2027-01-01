import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/callout/inline_callout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/feedback/inline_callout.stories.dart';

import 'gallery_support.dart';

void main() {
  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await openGallery<StratumInlineCallout>(
      tester,
      StratumInlineCalloutComponent,
    );

    expect(captionsOf(tester), [
      'A change that reaches every workspace',
      'Invite the team',
    ]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a close button removes its example, which Show again brings '
      'back', (tester) async {
    await openGallery<StratumInlineCallout>(
      tester,
      StratumInlineCalloutComponent,
    );

    await press(tester, find.bySemanticsLabel('Close').first);

    expect(find.byType(StratumInlineCallout), findsNWidgets(1));
    await press(tester, find.widgetWithText(StratumButton, 'Show again'));
    expect(find.byType(StratumInlineCallout), findsNWidgets(2));
  });

  testWidgets('each action reports its press', (tester) async {
    await openGallery<StratumInlineCallout>(
      tester,
      StratumInlineCalloutComponent,
    );

    for (final label in ['Invite people →']) {
      await press(tester, find.text(label));
      expect(find.text('$label called'), findsOneWidget);
    }
  });

  testWidgets('each example draws the look Figma draws', (tester) async {
    await openGallery<StratumInlineCallout>(
      tester,
      StratumInlineCalloutComponent,
    );

    expect(
      [
        for (final each in tester.widgetList<StratumInlineCallout>(
          find.byType(StratumInlineCallout),
        ))
          _lookOf(each),
      ],
      ['light large null null', 'medium large filled null'],
    );
    await tester.pumpWidget(const SizedBox());
  });
}

/// The look of [each], its button styles last.
String _lookOf(StratumInlineCallout each) =>
    '${each.accent.name} ${each.size?.name} '
    '${each.primaryButton?.style?.name} '
    '${each.secondaryButton?.style?.name}';
