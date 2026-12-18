import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_engine.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Narrowest bars of empty margin on each end of the bars.
const double _quietUnits = 10;

/// Logical px of one narrowest bar where the parent sets no width.
const double _naturalUnitWidth = 2;

/// The bars' path per line, in narrow-bar units on x and a unit height on y,
/// built once.
final Expando<Path> _paths = Expando('BarcodePainter paths');

/// Internal. The width a barcode of [line] takes where its parent sets none:
/// each narrowest bar [_naturalUnitWidth] px wide, the quiet zones included.
double barcodeNaturalWidthOf(BarLine line) =>
    barcodeUnitsOf(line) * _naturalUnitWidth;

/// Internal. How many narrowest bars span a barcode of [line], the quiet zones
/// included.
double barcodeUnitsOf(BarLine line) => line.totalUnits + 2 * _quietUnits;

/// Internal. Paints the bars of a [BarLine] across the full width of the box,
/// with a quiet zone of 10 narrowest bars before the first and after the last.
///
/// The painter reads no theme and no text direction: [color] is the bar color,
/// and the first bar is always on the left.
class BarcodePainter extends CustomPainter {
  const new(this.line, {required this.color});

  final BarLine line;

  /// The color of every bar.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / (line.totalUnits + 2 * _quietUnits);
    canvas
      ..save()
      ..translate(_quietUnits * unit, 0)
      ..scale(unit, size.height)
      ..drawPath(_pathOf(line), Paint()..color = color)
      ..restore();
  }

  @override
  bool shouldRepaint(BarcodePainter oldDelegate) =>
      oldDelegate.line != line || oldDelegate.color != color;
}

Path _pathOf(BarLine line) => _paths[line] ??= _buildPath(line);

Path _buildPath(BarLine line) {
  final path = Path();
  for (final (start, width) in line.bars) {
    path.addRect(Rect.fromLTWH(start, 0, width, 1));
  }
  return path;
}
