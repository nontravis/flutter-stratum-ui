import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The RGBA pixels of a rendered widget, row by row.
class RenderedPixels {
  const new(this.width, this.height, this.rgba);

  final int width;
  final int height;
  final Uint8List rgba;

  /// Whether every channel of every pixel is within [tolerance] of the
  /// pixel of [other] mirrored left to right.
  bool isMirrorOf(RenderedPixels other, {int tolerance = 2}) {
    if (width != other.width || height != other.height) return false;
    for (var y = 0; y < height; y++) {
      for (var x = 0; x < width; x++) {
        final mine = (y * width + x) * 4;
        final theirs = (y * width + (width - 1 - x)) * 4;
        for (var channel = 0; channel < 4; channel++) {
          if ((rgba[mine + channel] - other.rgba[theirs + channel]).abs() >
              tolerance) {
            return false;
          }
        }
      }
    }
    return true;
  }
}

/// Mounts [widget] in a repaint boundary, pumps [after], and reads the
/// boundary's pixels at the test's pixel ratio of 1.
Future<RenderedPixels> renderPixels(
  WidgetTester tester,
  Widget widget, {
  Duration after = Duration.zero,
}) async {
  final key = GlobalKey();
  await tester.pumpWidget(RepaintBoundary(key: key, child: widget));
  await tester.pump(after);
  return pixelsOf(tester, find.byKey(key));
}

/// Reads the pixels of the [RepaintBoundary] [boundary] finds as it paints
/// now, at the test's pixel ratio of 1.
Future<RenderedPixels> pixelsOf(WidgetTester tester, Finder boundary) async {
  final renderObject = tester.renderObject<RenderRepaintBoundary>(boundary);
  final image = (await tester.runAsync(renderObject.toImage))!;
  final data = (await tester.runAsync(image.toByteData))!;
  final pixels = RenderedPixels(
    image.width,
    image.height,
    data.buffer.asUint8List(),
  );
  image.dispose();
  return pixels;
}

/// Unmounts everything, so the next [renderPixels] starts its animations
/// from zero.
Future<void> unmountAll(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox.shrink());
