import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/image.stories.dart';

import '../feedback/gallery_support.dart';

Iterable<StratumImage> _images(WidgetTester tester) => tester
    .widgetList<StratumImage>(find.byType(StratumImage, skipOffstage: false));

String? _assetOf(StratumImage image) => switch (image.image) {
  final AssetImage asset => asset.assetName,
  _ => null,
};

void main() {
  testWidgets('the Example story draws the Figma examples in order', (
    tester,
  ) async {
    await openGallery<StratumImage>(tester, StratumImageComponent);

    expect(captionsOf(tester), [
      'A playlist cover',
      'A photo that cannot be shown',
      'A photo to send',
    ]);
    expect(
      [for (final image in _images(tester)) _assetOf(image)],
      ['assets/sample_ocean.png', null, 'assets/sample_sunset.png'],
    );
    expect(
      [
        for (var i = 0; i < 3; i++)
          tester.getSize(find.byType(StratumImage).at(i)),
      ],
      const [Size(280, 280), Size(280, 210), Size(280, 280)],
    );
    expect(find.text('Photo unavailable'), findsOneWidget);
    expect(find.text('Focus Flow Music'), findsOneWidget);
    expect(find.text('Uptempo instrumental hip hop beats.'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a photo to send leaves at its close button, which names it, '
      'and Show again brings it back', (tester) async {
    final semantics = tester.ensureSemantics();
    await openGallery<StratumImage>(tester, StratumImageComponent);

    await press(tester, find.bySemanticsLabel('Remove the photo'));
    expect(_images(tester), hasLength(2));

    await press(tester, find.text('Show again'));
    expect(_images(tester), hasLength(3));
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
  });
}
