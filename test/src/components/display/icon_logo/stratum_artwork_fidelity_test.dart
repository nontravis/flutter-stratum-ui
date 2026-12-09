@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/model/icon_logo/stratum_artwork.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/constant_bytes_loader.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_bank_logos.g.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_circle_flags.g.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_rectangle_flags.g.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_graphics/vector_graphics.dart';

const _side = 64;
const _artworkRoot = 'tools/icons/artwork';

// A pixel differs when a premultiplied channel is further than this from every
// pixel within one pixel of it in the other picture.
const _channelTolerance = 48;

// Share of the pixels that may differ. Every rectangle flag and bank tile
// measures 0 against its SVG, so 8 pixels is slack for a renderer change. A
// circle flag measures up to 1.17%: its mask edge is anti-aliased in the
// shipped data and hard in the SVG render. A dropped shape moves far more.
const _differingShare = 0.002;
const _circleDifferingShare = 0.015;

class _Artwork {
  const new(this.set, this.artwork);

  final String set;
  final StratumArtwork artwork;

  double get allowedShare =>
      set == 'circle' ? _circleDifferingShare : _differingShare;
}

final List<_Artwork> _all = [
  for (final artwork in StratumCircleFlags.all) _Artwork('circle', artwork),
  for (final artwork in StratumRectangleFlags.all)
    _Artwork('rectangle', artwork),
  for (final artwork in StratumBankLogos.all) _Artwork('bank', artwork),
  const _Artwork('bank', StratumBankLogos.none),
];

final GlobalKey _boundary = GlobalKey();

Future<Uint8List> _render(WidgetTester tester, BytesLoader loader) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          key: _boundary,
          child: VectorGraphic(
            loader: loader,
            width: _side.toDouble(),
            height: _side.toDouble(),
          ),
        ),
      ),
    ),
  );
  await loader.loadBytes(null);
  await tester.pump();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundary),
  );
  final image = await boundary.toImage();
  final pixels = await image.toByteData();
  image.dispose();
  return pixels!.buffer.asUint8List();
}

// The largest gap of alpha or a premultiplied color channel between the pixel
// of [a] at ([ax], [ay]) and the pixel of [b] at ([bx], [by]).
int _gap(Uint8List a, Uint8List b, int ax, int ay, int bx, int by) {
  final i = (ay * _side + ax) * 4;
  final j = (by * _side + bx) * 4;
  final alphaA = a[i + 3];
  final alphaB = b[j + 3];
  var gap = (alphaA - alphaB).abs();
  for (var c = 0; c < 3; c++) {
    final channelGap = (a[i + c] * alphaA ~/ 255 - b[j + c] * alphaB ~/ 255)
        .abs();
    if (channelGap > gap) gap = channelGap;
  }
  return gap;
}

// The smallest gap between the pixel of [a] at ([x], [y]) and the pixels of
// [b] within one pixel of it, so an edge moved by under a pixel is no gap.
int _nearestGap(Uint8List a, Uint8List b, int x, int y) {
  var nearest = 255;
  for (var ny = max(0, y - 1); ny <= min(_side - 1, y + 1); ny++) {
    for (var nx = max(0, x - 1); nx <= min(_side - 1, x + 1); nx++) {
      nearest = min(nearest, _gap(a, b, x, y, nx, ny));
    }
  }
  return nearest;
}

double _differingShareOf(Uint8List shipped, Uint8List reference) {
  var differing = 0;
  for (var y = 0; y < _side; y++) {
    for (var x = 0; x < _side; x++) {
      final gap = max(
        _nearestGap(shipped, reference, x, y),
        _nearestGap(reference, shipped, x, y),
      );
      if (gap > _channelTolerance) differing++;
    }
  }
  return differing / (_side * _side);
}

void main() {
  testWidgets('every shipped artwork draws what its SVG file draws', (
    tester,
  ) async {
    expect(_all, hasLength(535));
    final failures = <String>[];

    await tester.runAsync(() async {
      for (final item in _all) {
        final name = item.artwork.name;
        final svg = File('$_artworkRoot/${item.set}/$name.svg')
            .readAsStringSync();
        final shipped = await _render(
          tester,
          ConstantBytesLoader(item.artwork),
        );
        final reference = await _render(tester, SvgStringLoader(svg));
        final share = _differingShareOf(shipped, reference);
        if (share > item.allowedShare) {
          failures.add(
            '${item.set}/$name: ${(share * 100).toStringAsFixed(2)}% of pixels '
            'differ',
          );
        }
      }
    });

    expect(failures, isEmpty, reason: failures.join('\n'));
  });
}
