import 'package:flutter_stratum_ui/src/components/feedback/progress_bar/progress_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/feedback/progress_bar.stories.dart';

import 'gallery_support.dart';

void main() {
  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await openGallery<StratumProgressBar>(tester, StratumProgressBarComponent);

    expect(captionsOf(tester), ['Responses toward a goal', 'Tasks left']);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each example draws its own values at the large size', (
    tester,
  ) async {
    await openGallery<StratumProgressBar>(tester, StratumProgressBarComponent);

    final drawn = tester
        .widgetList<StratumProgressBar>(find.byType(StratumProgressBar))
        .toList();
    expect(drawn.map((it) => it.size?.name), everyElement('large'));
    expect(
      [for (final it in drawn) '${it.value} ${it.label} / ${it.helperText}'],
      [
        '0.5 5 responses / 50% to your goal',
        '0.3 30% complete / 3 tasks left (about 4 minutes)',
      ],
    );
    await tester.pumpWidget(const SizedBox());
  });
}
