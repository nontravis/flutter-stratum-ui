import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/rendered_pixels.dart';

/// The opaque page the art draws on, so every pixel read is a straight color.
const artPage = Color(0xFFFFFFFF);

/// The real-clock rounds a vector art gets to load and parse before the read.
const _decodeRounds = 10;
const _decodeWait = Duration(milliseconds: 20);

/// The most a channel of a read pixel may miss the expected one by.
const double _channelTolerance = 2 / 255;

/// Pumps [widget] on [artPage], lets the vector art in it load and parse, and
/// reads its pixels at the test's pixel ratio of 1.
Future<RenderedPixels> pixelsOnPage(WidgetTester tester, Widget widget) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: ColoredBox(color: artPage, child: widget),
    ),
  );
  for (var round = 0; round < _decodeRounds; round++) {
    await tester.runAsync(() => Future<void>.delayed(_decodeWait));
    // A zero step fires the zero timers the parse schedules on the test clock.
    await tester.pump(Duration.zero);
  }
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  final image = (await tester.runAsync(boundary.toImage))!;
  final data = (await tester.runAsync(image.toByteData))!;
  final pixels = RenderedPixels(
    image.width,
    image.height,
    data.buffer.asUint8List(),
  );
  image.dispose();
  return pixels;
}

/// Matches a pixel that draws [token] over [backdrop] at full coverage.
Matcher isPaintedAs(Color token, {Color backdrop = artPage}) => isSameColorAs(
  Color.alphaBlend(token, backdrop),
  threshold: _channelTolerance,
);

/// Reads the color of opaque rendered pixels.
extension PaintedColor on RenderedPixels {
  /// The color of the pixel at the global [point].
  Color colorAt(Offset point) => _color(point.dx.floor(), point.dy.floor());

  /// The color inside [area] that differs most from [backdrop]: a pixel the
  /// art covers fully, away from its anti-aliased edges.
  Color strongestIn(Rect area, {Color backdrop = artPage}) {
    var strongest = backdrop;
    var farthest = -1.0;
    for (var y = area.top.ceil(); y < area.bottom.floor(); y++) {
      for (var x = area.left.ceil(); x < area.right.floor(); x++) {
        final color = _color(x, y);
        final distance =
            (color.r - backdrop.r).abs() +
            (color.g - backdrop.g).abs() +
            (color.b - backdrop.b).abs();
        if (distance > farthest) {
          farthest = distance;
          strongest = color;
        }
      }
    }
    return strongest;
  }

  Color _color(int x, int y) {
    final offset = (y * width + x) * 4;
    return Color.fromARGB(
      rgba[offset + 3],
      rgba[offset],
      rgba[offset + 1],
      rgba[offset + 2],
    );
  }
}
