import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' hide Badge;

/// A key symbol drawn as the package's own stroked icon, in place of a
/// character the theme's mono font does not hold.
///
/// It lays out as one character of [style] and paints from its center, so a
/// cap keeps the size a character gives it. It never mirrors: an arrow names
/// a physical key. It forms no semantics node. Not exported: the cap widgets
/// build it.
class ShortcutKeyIcon extends StatelessWidget {
  const new({super.key, required this.symbol, required this.style});

  /// The symbol drawn: `⌘`, `⇧`, `⌥`, `⌃`, `↑`, `↓`, `←`, `→`, `↵`, or `⌫`.
  final String symbol;

  /// The text style whose size, color, and line the icon takes.
  final TextStyle style;

  /// A character every mono font holds, which the icon takes the place of.
  static const String _cell = '0';

  /// The stroke and the heavier stroke under Bold Text, in em.
  static const double _stroke = 0.08;
  static const double _boldStroke = 0.10;

  // MARK: - Size

  /// The width [symbol]'s ink takes in [style] under [context]'s text scale
  /// and Bold Text: the least width a cap holds the icon in.
  static double inkWidth(BuildContext context, String symbol, TextStyle style) {
    final merged = _merged(context, style);
    return _emOf(context, merged) *
        (_path(symbol).getBounds().width + _strokeOf(context));
  }

  // MARK: - Build

  @override
  Widget build(BuildContext context) {
    final merged = _merged(context, style);
    final painter = TextPainter(
      text: TextSpan(text: _cell, style: merged),
      textDirection: Directionality.of(context),
      textScaler: _scalerOf(context),
      textHeightBehavior:
          DefaultTextStyle.of(context).textHeightBehavior ??
          DefaultTextHeightBehavior.maybeOf(context),
    )..layout();
    final cell = painter.size;
    painter.dispose();
    return CustomPaint(
      size: cell,
      painter: _KeyIconPainter(
        symbol: symbol,
        color: merged.color ?? const Color(0xFF000000),
        em: _emOf(context, merged),
        stroke: _strokeOf(context),
      ),
    );
  }

  /// [style] over the default text style, as a [Text] merges it.
  static TextStyle _merged(BuildContext context, TextStyle style) =>
      DefaultTextStyle.of(context).style.merge(style);

  static TextScaler _scalerOf(BuildContext context) =>
      MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;

  static double _emOf(BuildContext context, TextStyle merged) =>
      _scalerOf(context).scale(merged.fontSize ?? kDefaultFontSize);

  static double _strokeOf(BuildContext context) =>
      MediaQuery.boldTextOf(context) ? _boldStroke : _stroke;

  // MARK: - Shapes

  /// The center lines of [symbol] in em, y down, from the center of the face.
  static Path _path(String symbol) => switch (symbol) {
    '⌘' => _command(),
    '⇧' => _lines(const [
      [
        Offset(0, -0.2415),
        Offset(0.28, 0.03),
        Offset(0.115, 0.03),
        Offset(0.115, 0.2415),
        Offset(-0.115, 0.2415),
        Offset(-0.115, 0.03),
        Offset(-0.28, 0.03),
      ],
    ], closed: true),
    '⌥' => _lines(const [
      [
        Offset(-0.2505, -0.263),
        Offset(-0.10, -0.263),
        Offset(0.11, 0.263),
        Offset(0.2505, 0.263),
      ],
      [Offset(0.08, -0.263), Offset(0.2505, -0.263)],
    ]),
    '⌃' => _lines(const [
      [Offset(-0.232, -0.0415), Offset(0, -0.3185), Offset(0.232, -0.0415)],
    ]),
    '↑' => _arrow((point) => Offset(point.dy, -point.dx)),
    '↓' => _arrow((point) => Offset(-point.dy, point.dx)),
    '←' => _arrow((point) => -point),
    '→' => _arrow((point) => point),
    '↵' => _lines(const [
      [Offset(0.26, -0.24), Offset(0.26, 0.09), Offset(-0.26, 0.09)],
      [Offset(-0.11, -0.06), Offset(-0.26, 0.09), Offset(-0.11, 0.24)],
    ]),
    '⌫' =>
      _lines(const [
        [
          Offset(-0.29, 0),
          Offset(-0.12, -0.21),
          Offset(0.29, -0.21),
          Offset(0.29, 0.21),
          Offset(-0.12, 0.21),
        ],
      ], closed: true)..addPath(
        _lines(const [
          [Offset(-0.005, -0.075), Offset(0.145, 0.075)],
          [Offset(-0.005, 0.075), Offset(0.145, -0.075)],
        ]),
        Offset.zero,
      ),
    _ => throw ArgumentError.value(symbol, 'symbol', 'has no key icon'),
  };

  static Path _lines(List<List<Offset>> lines, {bool closed = false}) {
    final path = Path();
    for (final points in lines) {
      path.addPolygon(points, closed);
    }
    return path;
  }

  /// The right arrow with each point turned by [turn].
  static Path _arrow(Offset Function(Offset point) turn) => _lines([
    [turn(const Offset(-0.26, 0)), turn(const Offset(0.26, 0))],
    [
      turn(const Offset(0.06, -0.20)),
      turn(const Offset(0.26, 0)),
      turn(const Offset(0.06, 0.20)),
    ],
  ]);

  /// Four lines in a square, each pair of ends joined by a loop around its
  /// corner.
  static Path _command() {
    const line = 0.0995;
    const corner = 0.1815;
    const radius = corner - line;
    const loop = math.pi * 3 / 2;
    final path = _lines(const [
      [Offset(-line, -corner), Offset(-line, corner)],
      [Offset(line, -corner), Offset(line, corner)],
      [Offset(-corner, -line), Offset(corner, -line)],
      [Offset(-corner, line), Offset(corner, line)],
    ]);
    for (final (x, y, start) in const [
      (-corner, -corner, math.pi / 2),
      (corner, -corner, math.pi),
      (corner, corner, math.pi * 3 / 2),
      (-corner, corner, 0.0),
    ]) {
      final circle = Rect.fromCircle(center: Offset(x, y), radius: radius);
      path.addArc(circle, start, loop);
    }
    return path;
  }
}

/// Strokes one key symbol as one path, so a see-through color never doubles
/// where its lines cross.
class _KeyIconPainter extends CustomPainter {
  const new({
    required this.symbol,
    required this.color,
    required this.em,
    required this.stroke,
  });

  final String symbol;
  final Color color;

  /// The glyph size, in logical pixels.
  final double em;

  /// The stroke width, in em.
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final center = size.center(Offset.zero);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..scale(em)
      ..drawPath(ShortcutKeyIcon._path(symbol), paint)
      ..restore();
  }

  @override
  bool shouldRepaint(_KeyIconPainter oldDelegate) =>
      symbol != oldDelegate.symbol ||
      color != oldDelegate.color ||
      em != oldDelegate.em ||
      stroke != oldDelegate.stroke;
}
