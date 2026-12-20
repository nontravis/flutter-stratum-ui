import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show LogicalKeyboardKey, rootBundle;
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_flight.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/thumb_hash_image.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/display/image_knobs.dart'
    show thumbHashPresets;
import 'package:stratum_ui_widgetbook/display/media_viewer.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/display/media_viewer_knobs.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';

final _page = stories.MediaViewerComponent;

const _frame = Duration(milliseconds: 60);

Rect _rectOf(WidgetTester tester, Element element) =>
    tester.getRect(find.byElementPredicate((e) => e == element));

/// The rects of the launcher's resting thumbnails.
List<Rect> _thumbnails(WidgetTester tester) => [
  for (final e in find.byType(StratumImage).evaluate()) _rectOf(tester, e),
];

/// The rect of the picture the open or close flight draws.
Rect? _flyingRect(WidgetTester tester) {
  final picture = find.descendant(
    // ignore: invalid_use_of_internal_member, the flight is the widget under test.
    of: find.byType(SharedElementFlightView),
    matching: find.byType(RawImage),
  );
  return picture.evaluate().isEmpty ? null : tester.getRect(picture.first);
}

void _expectFlying(Rect? flying, Rect thumbnail, Size window, String when) {
  expect(flying, isNotNull, reason: 'no picture flies $when');
  expect(
    flying!.width,
    allOf(greaterThan(thumbnail.width), lessThan(window.width)),
    reason: '$when: picture $flying, thumbnail $thumbnail, window $window',
  );
  expect(
    flying.height,
    allOf(greaterThan(thumbnail.height), lessThan(window.height)),
    reason: '$when: picture $flying, thumbnail $thumbnail, window $window',
  );
}

Future<List<Rect>> _openPlayground(WidgetTester tester) async {
  await openStory<StratumImage>(
    tester,
    '${_page.fullPath}/${StoryNames.playground}',
    catalog: [_page],
  );
  return _thumbnails(tester);
}

Size _windowOf(WidgetTester tester) =>
    tester.view.physicalSize / tester.view.devicePixelRatio;

/// The largest gap, over red, green, and blue, between the average colours of
/// the ThumbHash [hash] preview and of the asset picture [assetName].
Future<double> _colourGap(String hash, String assetName) async {
  final preview = await _firstImage(ThumbHashImage.tryParse(hash)!);
  final bytes = await rootBundle.load(assetName);
  final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List());
  final picture = (await codec.getNextFrame()).image;
  final previewAverage = await _averageColour(preview);
  final pictureAverage = await _averageColour(picture);
  return [
    for (var c = 0; c < 3; c++) (previewAverage[c] - pictureAverage[c]).abs(),
  ].reduce((a, b) => a > b ? a : b);
}

Future<ui.Image> _firstImage(ImageProvider provider) {
  final completer = Completer<ui.Image>();
  late final ImageStreamListener listener;
  final stream = provider.resolve(ImageConfiguration.empty);
  listener = ImageStreamListener((info, _) {
    stream.removeListener(listener);
    completer.complete(info.image);
  });
  stream.addListener(listener);
  return completer.future;
}

Future<List<double>> _averageColour(ui.Image image) async {
  final data = (await image.toByteData())!.buffer.asUint8List();
  final pixels = data.length ~/ 4;
  return [
    for (var c = 0; c < 3; c++)
      [for (var i = c; i < data.length; i += 4) data[i]]
              .reduce((a, b) => a + b) /
          pixels,
  ];
}

/// How far, per colour channel out of 255, a preview may stray from its
/// picture's average; a hash of another picture strays by far more.
const _colourTolerance = 24.0;

void main() {
  testWidgets('the viewer opened from a stage page flies from the '
      'thumbnail', (tester) async {
    final resting = await _openPlayground(tester);

    await tester.tap(find.byType(StratumImage).first);
    // The route's first frame, then the one that draws the flight.
    await tester.pump();
    await tester.pump();
    await tester.pump(_frame);

    _expectFlying(
      _flyingRect(tester),
      resting.first,
      _windowOf(tester),
      'mid-open',
    );
    await tester.pumpAndSettle();
  });

  testWidgets('the viewer closed on a stage page flies back to the '
      'thumbnail', (tester) async {
    final resting = await _openPlayground(tester);
    await tester.tap(find.byType(StratumImage).first);
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.pump();
    await tester.pump(_frame);

    _expectFlying(
      _flyingRect(tester),
      resting.first,
      _windowOf(tester),
      'mid-close',
    );
    await tester.pumpAndSettle();
  });

  testWidgets('each preview hash of the viewer samples fits its own picture', (
    tester,
  ) async {
    final samples = {
      for (final sample in [
        ...mediaGallerySamples,
        mediaSlowSample,
        mediaFailedSample,
      ])
        if (sample.previewHash != null) sample.id: sample,
    };

    final gaps = (await tester.runAsync(
      () => Future.wait([
        for (final sample in samples.values)
          _colourGap(
            sample.previewHash!,
            (sample.picture as AssetImage).assetName,
          ),
      ]),
    ))!;

    expect(gaps, isNotEmpty);
    for (final gap in gaps) {
      expect(gap, lessThan(_colourTolerance));
    }
  });

  testWidgets(
    'the sample ThumbHash of the image page fits the sunset picture',
    (tester) async {
      await tester.pumpWidget(const SizedBox());
      final context = tester.element(find.byType(SizedBox));
      final hash = thumbHashPresets.last.build(context)!;

      final gap = (await tester.runAsync(
        () => _colourGap(hash, 'assets/sample_sunset.png'),
      ))!;

      expect(gap, lessThan(_colourTolerance));
    },
  );

  testWidgets('the chat example flies a tapped photo into the viewer', (
    tester,
  ) async {
    await openStory<StratumImage>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      catalog: [_page],
    );
    final resting = _thumbnails(tester);

    await tester.tap(find.byType(StratumImage).first);
    await tester.pump();
    await tester.pump();
    await tester.pump(_frame);

    _expectFlying(
      _flyingRect(tester),
      resting.first,
      _windowOf(tester),
      'mid-open',
    );
    await tester.pumpAndSettle();
  });
}
