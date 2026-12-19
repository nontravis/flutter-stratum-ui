import 'package:material_ui/material_ui.dart' hide Badge;

/// The share of a page's height its top-right corner is cut off by.
const double filePageCutShare = 0.25;

/// The height of a format label's box on the page, in logical px.
const double fileLabelHeight = 16;

/// The gap between the page's bottom edge and the soft style's label pill,
/// in logical px.
const double filePillInset = 6;

/// How far the soft style's label pill reaches past the page's start edge,
/// in logical px.
const double filePillOverhang = 4;

/// The page of a file mark: a rounded rectangle with its top-right corner cut
/// off, the one shape of the file mark and its loading skeleton.
///
/// Not exported: the file widgets draw it.
class FilePageClipper extends CustomClipper<Path> {
  const new({required this.cut, required this.radius});

  /// The length of the cut along each edge of the corner.
  final double cut;

  /// The radius of the three rounded corners.
  final double radius;

  @override
  Path getClip(Size size) {
    final width = size.width;
    final height = size.height;
    return Path()
      ..moveTo(radius, 0)
      ..lineTo(width - cut, 0)
      ..lineTo(width, cut)
      ..lineTo(width, height - radius)
      ..quadraticBezierTo(width, height, width - radius, height)
      ..lineTo(radius, height)
      ..quadraticBezierTo(0, height, 0, height - radius)
      ..lineTo(0, radius)
      ..quadraticBezierTo(0, 0, radius, 0)
      ..close();
  }

  @override
  bool shouldReclip(FilePageClipper oldClipper) =>
      oldClipper.cut != cut || oldClipper.radius != radius;
}

/// Draws the cut corner's edge, which the page's rectangular border lacks.
///
/// Not exported: the file widgets draw it.
class FileCutEdgePainter extends CustomPainter {
  const new({required this.cut, required this.color});

  /// The length of the cut along each edge of the corner.
  final double cut;

  /// The color of the edge, the page border's.
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 1.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    const half = stroke / 2;
    canvas.drawLine(
      Offset(size.width - cut, half),
      Offset(size.width - half, cut),
      paint,
    );
  }

  @override
  bool shouldRepaint(FileCutEdgePainter oldDelegate) =>
      oldDelegate.cut != cut || oldDelegate.color != color;
}
