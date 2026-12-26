import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_stratum_ui/src/components/common/media_ground/media_tone.dart';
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

void main() {
  MediaTone toneOf(MediaPixelGrid grid, Rect box) =>
      grid.toneUnder(box, picture: _picture);

  test('a gray black still reads on at press takes the faint look', () {
    expect(toneOf(_grid(gray: 127), _cells(10, 10)), MediaTone.faint);
    expect(toneOf(_grid(gray: 126), _cells(10, 10)), MediaTone.strong);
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
}
