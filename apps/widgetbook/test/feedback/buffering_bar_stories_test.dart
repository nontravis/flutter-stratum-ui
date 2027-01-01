import 'package:flutter_stratum_ui/src/components/feedback/buffering_bar/buffering_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/feedback/buffering_bar.stories.dart';

import 'gallery_support.dart';

void main() {
  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await openGallery<StratumBufferingBar>(
      tester,
      StratumBufferingBarComponent,
    );

    expect(captionsOf(tester), [
      'A video that buffers',
      'A song that loads',
      'A live stream that reconnects',
    ]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('each example draws its own values at the large size', (
    tester,
  ) async {
    await openGallery<StratumBufferingBar>(
      tester,
      StratumBufferingBarComponent,
    );

    final drawn = tester
        .widgetList<StratumBufferingBar>(find.byType(StratumBufferingBar))
        .toList();
    expect(drawn.map((it) => it.size?.name), everyElement('large'));
    expect(
      [for (final it in drawn) it.helperText],
      [
        'Buffering...',
        'Loading the song...',
        'Reconnecting to the live stream...',
      ],
    );
    await tester.pumpWidget(const SizedBox());
  });
}
