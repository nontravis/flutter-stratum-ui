import 'package:flutter_stratum_ui/src/components/feedback/segmented_bar/segmented_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/feedback/segmented_bar.stories.dart';

import 'gallery_support.dart';

void main() {
  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await openGallery<StratumSegmentedBar>(
      tester,
      StratumSegmentedBarComponent,
    );

    expect(captionsOf(tester), [
      'Steps passed',
      'A machine close to its limit',
      'How strong a password is',
    ]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each example draws its own values at the large size', (
    tester,
  ) async {
    await openGallery<StratumSegmentedBar>(
      tester,
      StratumSegmentedBarComponent,
    );

    final drawn = tester
        .widgetList<StratumSegmentedBar>(find.byType(StratumSegmentedBar))
        .toList();
    expect(drawn.map((it) => it.size?.name), everyElement('large'));
    expect(
      [
        for (final it in drawn)
          '${it.completedCount}/${it.segmentCount} ${it.label} / '
              '${it.helperText ?? it.errorMessage}',
      ],
      [
        '3/4 3 of 4 steps passed / null',
        '5/6 null / Temperature is close to 90 °C',
        '3/4 Password strength / Good. Add a symbol to make it strong.',
      ],
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the password strength bar is colored as Figma draws it', (
    tester,
  ) async {
    await openGallery<StratumSegmentedBar>(
      tester,
      StratumSegmentedBarComponent,
    );

    expect(
      tester
          .widgetList<StratumSegmentedBar>(find.byType(StratumSegmentedBar))
          .map((bar) => bar.colored),
      [true, false, true],
    );
    await tester.pumpWidget(const SizedBox());
  });
}
