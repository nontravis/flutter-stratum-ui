import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_engine.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Internal. Modules of empty margin on each side of the matrix.
const int qrQuietModules = 4;

/// A module's corner radius as a share of its side.
const double _cornerShare = 0.4;

/// The most a logo's widest side takes of the matrix width, quiet zone left
/// out; [qrLogoShareOf] lowers it where the code's error correction cannot
/// absorb the cleared modules.
const double qrLogoShare = 0.2;

/// The logo share of the versions whose cleared square at [qrLogoShare] would
/// touch more codewords than the error correction can lose, by version. A
/// version left out takes [qrLogoShare].
const Map<int, double> _logoShareCaps = {1: 0.14};

/// Modules of white padding around the logo's widest side.
const double _logoPaddingModules = 1;

/// The joined-module path of each matrix, per cleared rect, in module units,
/// built once. It lives here, not on [QrMatrix], so the engine stays free of
/// Flutter.
final Expando<Map<Rect?, Path>> _paths = Expando('QrCodePainter paths');

/// Internal. A logo's widest side as a share of the width of a matrix of
/// [matrixSize] modules: [qrLogoShare], or less where a version's error
/// correction is too small for the modules that share clears.
double qrLogoShareOf(int matrixSize) => math.min(
  _logoShareCaps[(matrixSize - 17) ~/ 4] ?? qrLogoShare,
  qrLogoShare,
);

/// Internal. The square, in module units, that a logo at the cap and its
/// padding cover at the center of a matrix of [matrixSize] modules.
Rect qrLogoClearRectOf(int matrixSize) => Rect.fromCenter(
  center: Offset(matrixSize / 2, matrixSize / 2),
  width: qrLogoShareOf(matrixSize) * matrixSize + 2 * _logoPaddingModules,
  height: qrLogoShareOf(matrixSize) * matrixSize + 2 * _logoPaddingModules,
);

/// Internal. Paints a QR matrix as joined rounded modules, centered in the
/// largest square the box holds, with a quiet zone of 4 modules around it.
///
/// Each run of dark modules in a row or column is one rounded rect of one
/// path, so neighbours join where per-module dots would not. The painter
/// reads no theme and no text direction: [color] is the module color, and
/// column 0 is always the left edge.
///
/// A module that meets [clearRect] is skipped whole, so no half module shows
/// at its edge.
class QrCodePainter extends CustomPainter {
  const new(this.matrix, {required this.color, this.clearRect});

  final QrMatrix matrix;

  /// The color of every dark module.
  final Color color;

  /// The area in module units that draws no module; null clears none.
  final Rect? clearRect;

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    final module = side / (matrix.size + 2 * qrQuietModules);
    final margin = qrQuietModules * module;
    canvas
      ..save()
      ..translate(
        (size.width - side) / 2 + margin,
        (size.height - side) / 2 + margin,
      )
      ..scale(module)
      ..drawPath(_pathOf(matrix, clearRect), Paint()..color = color)
      ..restore();
  }

  @override
  bool shouldRepaint(QrCodePainter oldDelegate) =>
      oldDelegate.matrix != matrix ||
      oldDelegate.color != color ||
      oldDelegate.clearRect != clearRect;
}

Path _pathOf(QrMatrix matrix, Rect? clearRect) => (_paths[matrix] ??= {})
    .putIfAbsent(clearRect, () => _buildPath(matrix, clearRect));

Path _buildPath(QrMatrix matrix, Rect? clearRect) {
  const radius = Radius.circular(_cornerShare);
  final path = Path();
  for (final run in _runs(
    matrix,
    clearRect,
    vertical: false,
  ).followedBy(_runs(matrix, clearRect, vertical: true))) {
    path.addRRect(RRect.fromRectAndRadius(run, radius));
  }
  return path;
}

/// Yields each run of dark modules along every row, or along every column
/// when [vertical], in module units. A lone module already lies in its
/// row's run, so a column run needs two or more. A module meeting
/// [clearRect] ends a run.
Iterable<Rect> _runs(
  QrMatrix matrix,
  Rect? clearRect, {
  required bool vertical,
}) sync* {
  final shortest = vertical ? 2 : 1;
  for (var line = 0; line < matrix.size; line++) {
    var start = -1;
    for (var step = 0; step <= matrix.size; step++) {
      final x = vertical ? line : step;
      final y = vertical ? step : line;
      final dark =
          step < matrix.size &&
          matrix.isDark(x, y) &&
          !(clearRect?.overlaps(
                Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1),
              ) ??
              false);
      if (dark && start < 0) start = step;
      if (dark || start < 0) continue;
      final length = step - start;
      if (length >= shortest) {
        yield vertical
            ? Rect.fromLTWH(
                line.toDouble(),
                start.toDouble(),
                1,
                length.toDouble(),
              )
            : Rect.fromLTWH(
                start.toDouble(),
                line.toDouble(),
                length.toDouble(),
                1,
              );
      }
      start = -1;
    }
  }
}
