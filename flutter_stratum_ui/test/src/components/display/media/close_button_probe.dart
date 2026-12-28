import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:act_thumbhash/act_thumbhash.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_ground_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/thumb_hash_image.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_close_button.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/media_ground_pictures.dart';
import '../../common/fakes/rendered_pixels.dart';
import 'fake_picture.dart';

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

const _pictureSide = 200;
const _shot = Key('close button shot');

Finder get closeButton => find.byType(MediaCloseButton);

/// The painted square of the close button, smaller than its tap target.
Finder get _drawn =>
    find.descendant(of: closeButton, matching: find.byType(DecoratedBox)).first;

Finder get _glyph =>
    find.descendant(of: closeButton, matching: find.byType(Icon));

/// A square picture of [color], and of [right] from the share [split] of its
/// width on.
Future<ReadyPicture> coloredPicture(
  WidgetTester tester,
  Color color, {
  Color? right,
  double split = 0.5,
}) async {
  final recorder = ui.PictureRecorder();
  final area = Offset.zero & Size.square(_pictureSide.toDouble());
  final canvas = Canvas(recorder)..drawRect(area, Paint()..color = color);
  if (right != null) {
    canvas.drawRect(
      Rect.fromLTRB(area.width * split, 0, area.right, area.bottom),
      Paint()..color = right,
    );
  }
  final drawn = recorder.endRecording();
  final image = await tester.runAsync(
    () => drawn.toImage(_pictureSide, _pictureSide),
  );
  drawn.dispose();
  return ReadyPicture(image!);
}

/// The base64 ThumbHash of a near white picture, decoded into the image cache
/// so its preview shows in the first frame.
Future<String> brightHash(WidgetTester tester) async {
  const side = 8;
  final hash = base64Encode(
    ThumbHash.encodeSync(
      side,
      side,
      Uint8List.fromList([
        for (var i = 0; i < side * side; i++) ...[
          255,
          255,
          240 + i % side,
          255,
        ],
      ]),
    ),
  );
  await tester.runAsync(() {
    final done = Completer<void>();
    final stream = ThumbHashImage.tryParse(hash)!
        .resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener((_, _) {
      stream.removeListener(listener);
      done.complete();
    });
    stream.addListener(listener);
    return done.future;
  });
  return hash;
}

/// [child] over a white picture the app reads, whose look a component in
/// [child] takes unless something ends it.
Widget inBrightGround(Widget child) => SizedBox.square(
  dimension: 400,
  child: MediaGround(
    media: solidPicture(_white),
    child: Center(child: child),
  ),
);

/// Shows a load that failed, lets the picture be read, and ends the fade of
/// the look.
Future<void> settleCloseButton(WidgetTester tester) async {
  await tester.pump();
  await settleMediaGround(tester);
  await tester.pump(const Duration(milliseconds: 300));
}

void expectCloseButtonColors(
  WidgetTester tester, {
  required Color fill,
  required Color glyph,
}) {
  final fills = [
    for (final box in tester.widgetList<DecoratedBox>(
      find.descendant(of: closeButton, matching: find.byType(DecoratedBox)),
    ))
      if (box.decoration case StyleDecoration(:final color?)) color,
  ];
  expect(fills.single, isSameColorAs(fill));
  expect(tester.widget<Icon>(_glyph).color, isSameColorAs(glyph));
}

/// The close button draws the look of [tone] on a picture in [theme].
void expectCloseButtonTone(
  WidgetTester tester,
  MediaTone tone,
  StratumThemeData theme,
) {
  final look = mediaLookOf(tone, plateOpacity: theme.opacity.mediaPlate);
  expectCloseButtonColors(tester, fill: look.fill, glyph: look.content);
}

/// The close button draws the look it has with no picture.
void expectCloseButtonOffPicture(WidgetTester tester, StratumThemeData theme) =>
    expectCloseButtonColors(
      tester,
      fill: theme.color.button.shaded.normal,
      glyph: theme.color.icon.defaults.primaryOnColor,
    );

/// The pixels of the page [closeButtonPage] shows.
class _Page {
  const new(this.pixels, this.origin);

  final RenderedPixels pixels;
  final Offset origin;

  static Future<_Page> of(WidgetTester tester) async => _Page(
    await pixelsOf(tester, find.byKey(_shot)),
    tester.getTopLeft(find.byKey(_shot)),
  );

  Color at(Offset global) {
    final local = global - origin;
    final offset = (local.dy.floor() * pixels.width + local.dx.floor()) * 4;
    final rgba = pixels.rgba;
    return Color.fromARGB(
      255,
      rgba[offset],
      rgba[offset + 1],
      rgba[offset + 2],
    );
  }
}

/// [child] on a white page [expectReadableGlyph] and [expectTwoLineRing] can
/// read.
Widget closeButtonPage(Widget child) => RepaintBoundary(
  key: _shot,
  child: ColoredBox(
    color: _white,
    child: Padding(padding: const EdgeInsets.all(40), child: child),
  ),
);

/// The glyph holds 4.5:1 over each drawn pixel of the fill round it.
Future<void> expectReadableGlyph(WidgetTester tester, {String? reason}) async {
  const edge = 2.0;
  final box = tester.getRect(_drawn);
  // The glyph's soft edge spills a pixel past its box.
  final glyphBox = tester.getRect(_glyph).inflate(1);
  final glyph = tester.widget<Icon>(_glyph).color!;
  expect(glyph.a, 1, reason: reason);
  final page = await _Page.of(tester);
  final ratios = [
    for (var y = box.top + 0.5; y < box.bottom; y++)
      for (var x = box.left + 0.5; x < box.right; x++)
        if (!glyphBox.contains(Offset(x, y)) &&
            (Offset(x, y) - box.center).distance < box.width / 2 - edge)
          contrastRatio(glyph, page.at(Offset(x, y))),
  ];
  expect(ratios, isNotEmpty);
  expect(ratios, everyElement(greaterThanOrEqualTo(4.5)), reason: reason);
}

/// The focused close button shows a white line and a black line outside it,
/// both whole on all four sides.
Future<void> expectTwoLineRing(WidgetTester tester, {String? reason}) async {
  // The default theme's outside ring: a gap of 2, then 3 px a line.
  const gap = 2;
  const width = 3;
  final box = tester.getRect(_drawn);
  final page = await _Page.of(tester);
  for (final (side, start, step) in [
    ('left', box.centerLeft, const Offset(-1, 0)),
    ('top', box.topCenter, const Offset(0, -1)),
    ('right', box.centerRight, const Offset(1, 0)),
    ('bottom', box.bottomCenter, const Offset(0, 1)),
  ]) {
    final strokes = [
      for (var i = gap; i < gap + 2 * width; i++)
        page.at(start + step * (i + 0.5)),
    ];
    expect(strokes, [
      for (var i = 0; i < width; i++) _near(_white),
      for (var i = 0; i < width; i++) _near(_black),
    ], reason: '${reason ?? ''} $side');
  }
}

/// [color] as a round line draws it, whose edge blends a little.
Matcher _near(Color color) => isA<Color>()
    .having((c) => c.r, 'red', closeTo(color.r, 0.05))
    .having((c) => c.g, 'green', closeTo(color.g, 0.05))
    .having((c) => c.b, 'blue', closeTo(color.b, 0.05));
