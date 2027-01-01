import 'package:flutter_stratum_ui/src/components/display/video/video.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/video.stories.dart';

import '../feedback/gallery_support.dart';

Iterable<StratumVideo> _videos(WidgetTester tester) => tester
    .widgetList<StratumVideo>(find.byType(StratumVideo, skipOffstage: false));

String? _assetOf(StratumVideo video) => switch (video.poster) {
  final AssetImage asset => asset.assetName,
  _ => null,
};

void main() {
  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await openGallery<StratumVideo>(tester, StratumVideoComponent);

    expect(captionsOf(tester), [
      'A welcome video',
      'A video that loads',
      'A video to send',
    ]);
    expect(
      [for (final video in _videos(tester)) (_assetOf(video), video.loading)],
      [
        ('assets/sample_sunset.png', false),
        (null, true),
        ('assets/sample_ocean.png', false),
      ],
    );
    expect(
      [
        for (var i = 0; i < 3; i++)
          tester.getSize(find.byType(StratumVideo).at(i)),
      ],
      const [Size(280, 175), Size(280, 157.5), Size(280, 280)],
    );
    expect(find.text('Welcome to Stratum!'), findsOneWidget);
    expect(
      find.text(
        'Watch this quick video to know how Stratum can transform your '
        'productivity.',
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a video to send leaves at its close button, which names it, '
      'and Show again brings it back', (tester) async {
    final semantics = tester.ensureSemantics();
    await openGallery<StratumVideo>(tester, StratumVideoComponent);

    await press(tester, find.bySemanticsLabel('Remove the video'));
    expect(_videos(tester), hasLength(2));

    await press(tester, find.text('Show again'));
    expect(_videos(tester), hasLength(3));
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
  });
}
