import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/image_blur_filter.dart';
import 'package:flutter_stratum_ui/src/components/display/media/edge_mirrored_blur.dart';
import 'package:flutter_test/flutter_test.dart';

const _side = 100;
const _filter = ImageBlurFilter(sigmaX: 12, sigmaY: 12);
const _boundary = Key('boundary');

/// A [_side] square picture, clear but for an opaque [opaque] rect.
Future<ui.Image> _pictureWith(WidgetTester tester, Rect opaque) async {
  final recorder = ui.PictureRecorder();
  Canvas(recorder).drawRect(opaque, Paint()..color = const Color(0xFFFF0000));
  return (await tester.runAsync(
    () => recorder.endRecording().toImage(_side, _side),
  ))!;
}

Widget _blurred(
  ui.Image image, {
  bool enabled = true,
  Size size = const Size.square(100),
}) => Directionality(
  textDirection: TextDirection.ltr,
  child: Center(
    child: RepaintBoundary(
      key: _boundary,
      child: SizedBox.fromSize(
        size: size,
        child: EdgeMirroredBlur(
          filter: _filter,
          enabled: enabled,
          child: RawImage(image: image),
        ),
      ),
    ),
  ),
);

/// The drawn RGBA bytes of the box, row by row.
Future<List<int>> _pixels(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundary),
  );
  final bytes = (await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = await image.toByteData();
    image.dispose();
    return data!.buffer.asUint8List();
  }))!;
  return bytes;
}

/// The drawn alpha of each pixel of the box, row by row.
Future<List<int>> _alphas(WidgetTester tester) async {
  final bytes = await _pixels(tester);
  return [for (var i = 3; i < bytes.length; i += 4) bytes[i]];
}

int _at(List<int> alphas, int x, int y) => alphas[y * _side + x];

void main() {
  testWidgets('a blurred opaque picture keeps its full alpha at every edge', (
    tester,
  ) async {
    final image = await _pictureWith(
      tester,
      const Rect.fromLTWH(0, 0, 100, 100),
    );
    addTearDown(image.dispose);
    await tester.pumpWidget(_blurred(image));

    final alphas = await _alphas(tester);

    for (final (x, y) in [
      (0, 0),
      (99, 0),
      (0, 99),
      (99, 99),
      (50, 0),
      (50, 99),
      (0, 50),
      (99, 50),
    ]) {
      expect(_at(alphas, x, y), greaterThanOrEqualTo(254), reason: '$x,$y');
    }
  });

  testWidgets(
    'a blurred picture with a clear background shows no sharp pixel',
    (tester) async {
      final image = await _pictureWith(
        tester,
        const Rect.fromLTWH(49, 0, 2, 100),
      );
      addTearDown(image.dispose);
      await tester.pumpWidget(_blurred(image));

      final alphas = await _alphas(tester);

      // A 2 px line under a blur of sigma 12 keeps about a tenth of its alpha.
      expect(alphas.reduce((a, b) => a > b ? a : b), lessThan(48));
      expect(_at(alphas, 50, 50), greaterThan(0));
    },
  );

  testWidgets('a blurred box that is not square takes each edge from its own '
      'side', (tester) async {
    const red = Color(0xFFFF0000);
    const green = Color(0xFF00FF00);
    const blue = Color(0xFF0000FF);
    const black = Color(0xFF000000);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    for (final (left, top, color) in [
      (0.0, 0.0, red),
      (50.0, 0.0, green),
      (0.0, 30.0, blue),
      (50.0, 30.0, black),
    ]) {
      canvas.drawRect(Rect.fromLTWH(left, top, 50, 30), Paint()..color = color);
    }
    final image = (await tester.runAsync(
      () => recorder.endRecording().toImage(100, 60),
    ))!;
    addTearDown(image.dispose);
    await tester.pumpWidget(_blurred(image, size: const Size(100, 60)));

    final bytes = await _pixels(tester);

    // A plain copy would bring the far color past each edge.
    for (final (x, y, color) in [
      (0, 0, red),
      (99, 0, green),
      (0, 59, blue),
      (99, 59, black),
    ]) {
      final at = (y * 100 + x) * 4;
      for (final (channel, value) in [color.r, color.g, color.b].indexed) {
        expect(
          bytes[at + channel],
          closeTo(value * 255, 15),
          reason: '$x,$y channel $channel',
        );
      }
    }
  });

  testWidgets('turning the blur on and off keeps one child, and copies it only '
      'while on', (tester) async {
    final image = await _pictureWith(tester, const Rect.fromLTWH(0, 0, 9, 9));
    addTearDown(image.dispose);
    await tester.pumpWidget(_blurred(image, enabled: false));
    final first = tester.element(find.byType(RawImage));

    await tester.pumpWidget(_blurred(image));
    expect(find.byType(RawImage).evaluate(), hasLength(9));
    expect(find.byType(RawImage).evaluate().last, same(first));

    await tester.pumpWidget(_blurred(image, enabled: false));
    expect(find.byType(RawImage).evaluate().single, same(first));
  });
}
