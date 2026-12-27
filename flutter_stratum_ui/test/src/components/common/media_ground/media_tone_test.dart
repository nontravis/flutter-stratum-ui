import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart'
    show contrastRatio;
import 'package:flutter_test/flutter_test.dart';

/// A cell is 1/64 of the picture's longer side and two pixels cover it each
/// way, so this picture has 10 px cells and 5 px pixels.
const _picture = Size(640, 640);
const _side = 128;
const _cell = 10.0;

/// An opaque gray picture of [_side] pixels a side, [gray] where [shade]
/// returns null.
MediaPixelGrid _grid({int gray = 255, int? Function(int x, int y)? shade}) {
  final rgba = Uint8List(_side * _side * 4);
  for (var y = 0; y < _side; y++) {
    for (var x = 0; x < _side; x++) {
      final value = shade?.call(x, y) ?? gray;
      rgba.setAll((y * _side + x) * 4, [value, value, value, 255]);
    }
  }
  return MediaPixelGrid(width: _side, height: _side, rgba: rgba);
}

/// Black in the cell at [column], [row], white elsewhere.
MediaPixelGrid _blackCell(int column, int row) =>
    _grid(shade: (x, y) => x ~/ 2 == column && y ~/ 2 == row ? 0 : null);

/// A box covering whole cells.
Rect _cells(int column, int row, [int span = 4]) =>
    Rect.fromLTWH(column * _cell, row * _cell, span * _cell, span * _cell);

/// A white reading of [width] x [height] pixels whose [partRow] or [partColumn]
/// is covered in part, so partly transparent, and whose [darkRow] is black.
MediaPixelGrid _edged({
  required int width,
  required int height,
  int? partRow,
  int? partColumn,
  int? darkRow,
}) {
  final rgba = Uint8List(width * height * 4);
  for (var y = 0; y < height; y++) {
    for (var x = 0; x < width; x++) {
      final isPart = y == partRow || x == partColumn;
      final gray = y == darkRow ? 0 : (isPart ? 85 : 255);
      rgba.setAll((y * width + x) * 4, [
        gray,
        gray,
        gray,
        if (isPart) 85 else 255,
      ]);
    }
  }
  return MediaPixelGrid(width: width, height: height, rgba: rgba);
}

void main() {
  MediaTone toneOf(MediaPixelGrid grid, Rect box) =>
      grid.toneUnder(box, picture: _picture);

  test('a gray black still reads on at press takes the faint look', () {
    expect(toneOf(_grid(gray: 127), _cells(10, 10)), MediaTone.faint);
    expect(toneOf(_grid(gray: 126), _cells(10, 10)), MediaTone.strong);
  });

  test('every gray and hue is judged by its contrast with black at press', () {
    const press = 1 - 0.08;
    const pixel = Size(1, 1);
    for (final hue in [
      for (var bits = 1; bits < 8; bits++) [bits & 1, bits >> 1 & 1, bits >> 2],
    ]) {
      for (var level = 0; level < 256; level++) {
        final rgb = [for (final channel in hue) channel * level];
        final contrast = contrastRatio(
          const Color(0xFF000000),
          Color.from(
            alpha: 1,
            red: rgb[0] * press / 255,
            green: rgb[1] * press / 255,
            blue: rgb[2] * press / 255,
          ),
        );
        final grid = MediaPixelGrid(
          width: 1,
          height: 1,
          rgba: Uint8List.fromList([...rgb, 255]),
        );

        expect(
          grid.toneUnder(Offset.zero & pixel, picture: pixel),
          contrast >= 4.5 ? MediaTone.faint : MediaTone.strong,
          reason: '$rgb',
        );
      }
    }
  });

  test('the darkest cell under the box decides', () {
    final box = _cells(10, 10);

    expect(toneOf(_blackCell(11, 11), box), MediaTone.strong);
    expect(toneOf(_blackCell(16, 11), box), MediaTone.faint);
  });

  test('a dark cell touching the box counts', () {
    final box = _cells(10, 10);

    expect(toneOf(_blackCell(9, 11), box), MediaTone.strong);
    expect(toneOf(_blackCell(14, 11), box), MediaTone.strong);
    expect(toneOf(_blackCell(11, 9), box), MediaTone.strong);
    expect(toneOf(_blackCell(11, 14), box), MediaTone.strong);
  });

  test('a dark cell two cells beside the box does not count', () {
    final box = _cells(10, 10);

    for (final (column, row) in [(8, 11), (15, 11), (11, 8), (11, 15)]) {
      expect(
        toneOf(_blackCell(column, row), box),
        MediaTone.faint,
        reason: 'column $column, row $row',
      );
    }
  });

  test('a wide picture is read where the box lies', () {
    const size = Size(640, 320);
    final rgba = Uint8List(_side * _side ~/ 2 * 4)
      ..fillRange(0, _side * _side ~/ 2 * 4, 255);
    // Black in the four pixels of the cell at column 40, row 20.
    for (final y in [40, 41]) {
      final start = (y * _side + 80) * 4;
      rgba.fillRange(start, start + 8, 0);
    }
    final grid = MediaPixelGrid(width: _side, height: _side ~/ 2, rgba: rgba);

    expect(grid.toneUnder(_cells(39, 19), picture: size), MediaTone.strong);
    for (final elsewhere in [_cells(19, 19), _cells(39, 10), _cells(10, 27)]) {
      expect(
        grid.toneUnder(elsewhere, picture: size),
        MediaTone.faint,
        reason: '$elsewhere',
      );
    }
  });

  test('two boxes on one picture take their own look', () {
    final grid = _grid(shade: (x, y) => y >= _side ~/ 2 ? 0 : null);

    expect(toneOf(grid, _cells(10, 4)), MediaTone.faint);
    expect(toneOf(grid, _cells(10, 50)), MediaTone.strong);
  });

  test('a transparent cell counts as black', () {
    final grid = _grid();
    grid.rgba.fillRange((22 * _side + 22) * 4, (22 * _side + 22) * 4 + 4, 0);

    expect(toneOf(grid, _cells(10, 10)), MediaTone.strong);
  });

  test('a box reaching past the picture takes the strong look', () {
    final grid = _grid();
    const size = 40.0;

    for (final box in const [
      Rect.fromLTWH(-1, 100, size, size),
      Rect.fromLTWH(100, -1, size, size),
      Rect.fromLTWH(601, 100, size, size),
      Rect.fromLTWH(100, 601, size, size),
    ]) {
      expect(toneOf(grid, box), MediaTone.strong, reason: '$box');
    }
    expect(
      toneOf(grid, const Rect.fromLTWH(-0.5, -0.5, 641, 641)),
      MediaTone.faint,
    );
  });

  test('a checkerboard of one-cell squares takes the strong look', () {
    final grid = _grid(shade: (x, y) => (x ~/ 2 + y ~/ 2).isEven ? 0 : null);

    expect(toneOf(grid, _cells(10, 10)), MediaTone.strong);
  });

  test('a black mark one cell wide, off the grid, takes the strong look', () {
    // One pixel off: it covers a quarter of four cells.
    final grid = _grid(
      shade: (x, y) => (x == 23 || x == 24) && (y == 23 || y == 24) ? 0 : null,
    );

    expect(toneOf(grid, _cells(10, 10)), MediaTone.strong);
  });

  group('a pixel the picture covers only in part at its edge', () {
    // 6 px a pixel: the 200 px side ends a third into the 34th one.
    const wide = Size(768, 200);
    const tall = Size(200, 768);

    test('does not count below a box', () {
      final grid = _edged(width: 128, height: 34, partRow: 33);

      expect(
        grid.toneUnder(const Rect.fromLTWH(100, 172, 40, 20), picture: wide),
        MediaTone.faint,
      );
    });

    test('does not count beside a box', () {
      final grid = _edged(width: 34, height: 128, partColumn: 33);

      expect(
        grid.toneUnder(const Rect.fromLTWH(172, 100, 20, 40), picture: tall),
        MediaTone.faint,
      );
    });

    test('leaves a dark last whole row to count', () {
      final grid = _edged(width: 128, height: 34, partRow: 33, darkRow: 32);

      expect(
        grid.toneUnder(const Rect.fromLTWH(100, 172, 40, 20), picture: wide),
        MediaTone.strong,
      );
    });

    test('is all a picture with no whole pixel holds, which is strong', () {
      const thin = Size(768, 5);

      expect(
        _edged(
          width: 128,
          height: 1,
          partRow: 0,
        ).toneUnder(Offset.zero & thin, picture: thin),
        MediaTone.strong,
      );
    });
  });
}
