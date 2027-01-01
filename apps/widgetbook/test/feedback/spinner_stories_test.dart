import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/feedback/spinner.stories.dart';

import 'gallery_support.dart';

void main() {
  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await openGallery<StratumSpinner>(tester, StratumSpinnerComponent);

    expect(captionsOf(tester), [
      'A page that loads',
      'A file on its way up',
      'A file on its way down',
      'Files sent',
      'No connection',
      'A tank that fills',
    ]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each spinner shows its words beside its own look', (
    tester,
  ) async {
    await openGallery<StratumSpinner>(tester, StratumSpinnerComponent);

    expect(
      [
        for (final it in tester.widgetList<StratumSpinner>(
          find.byType(StratumSpinner),
        ))
          '${it.type.name} ${it.value} ${it.feedbackState?.name} '
              '${it.size?.name}',
      ],
      [
        'indeterminate null null large',
        'pieFill 0.65 null large',
        'progress 0.25 null large',
        'indeterminate null positive large',
        'indeterminate null negative large',
        'progress 0.65 null large',
      ],
    );
    for (final words in [
      'Loading…',
      'Uploading…',
      'Downloading…',
      '65% filled',
    ]) {
      expect(find.text(words), findsOneWidget, reason: words);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a finished spinner shows the words of its outcome', (
    tester,
  ) async {
    await openGallery<StratumSpinner>(tester, StratumSpinnerComponent);

    // One text is the caption, the other the words under the spinner.
    expect(find.text('Files sent'), findsNWidgets(2));
    expect(find.text('No connection'), findsNWidgets(2));
    await tester.pumpWidget(const SizedBox());
  });
}
