import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The key of the box that paints a link's underline.
const linkUnderlineKey = ValueKey<String>('LinkSurface.underline');

/// How far under the baseline the line starts, in ems.
const double _offsetEm = 0.42;

/// The thickness of the line at a text scale of one.
const double _thickness = 1;

/// How far apart, in ems, the baselines of two parts of one text line can
/// round to: the words and a scaled inline widget round their own.
const double _sameLineEm = 0.25;

/// A word, the first one with any space before it, so the space a line wraps
/// at is in no match.
final _word = RegExp(r'^\s*\S+|\S+');

/// The part a child of [LinkUnderline] plays in the line.
enum LinkUnderlinePart {
  /// A `Text` whose laid-out lines are underlined.
  words,

  /// A box that follows the words on their last line, such as an icon and its
  /// gap, which the line runs on under.
  trailing,
}

/// Paints one underline per text line of the [LinkUnderlinePart]s in [child],
/// under all of it, so no part of a see-through line draws twice.
///
/// A line's top is [_offsetEm] under the baseline, and no lower than the
/// bottom of the words' line box less the line. A line that starts below this
/// box draws none, as its words are clipped.
class LinkUnderline extends SingleChildRenderObjectWidget {
  const new({
    super.key,
    required super.child,
    required this.thickening,
    required this.color,
  });

  /// The color of the line; null paints none.
  final Color? color;

  /// How many times its thickness the line draws, growing downwards.
  final double thickening;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderLinkUnderline(color, thickening);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderLinkUnderline)
      ..color = color
      ..thickening = thickening;
  }
}

/// One text line in the coordinates of the underline box.
class _Line {
  new({
    required this.left,
    required this.right,
    required this.top,
    required this.height,
    required this.baseline,
    required this.em,
  });

  double left;
  double right;

  /// The top of the underline and its thickness before any thickening.
  final double top;
  final double height;
  final double baseline;

  /// The font size the line draws at.
  final double em;

  void cover(double from, double to) {
    left = math.min(left, from);
    right = math.max(right, to);
  }
}

class _RenderLinkUnderline extends RenderProxyBox {
  new(this._color, this._thickening);

  Color? _color;
  set color(Color? value) {
    if (value == _color) return;
    _color = value;
    markNeedsPaint();
  }

  double _thickening;
  set thickening(double value) {
    if (value == _thickening) return;
    _thickening = value;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final color = _color;
    if (color != null) {
      final paint = Paint()..color = color;
      for (final line in _lines()) {
        if (line.top >= size.height) continue;
        context.canvas.drawRect(
          Rect.fromLTWH(
            line.left,
            line.top,
            line.right - line.left,
            line.height * _thickening,
          ).shift(offset),
          paint,
        );
      }
    }
    super.paint(context, offset);
  }

  /// The lines to underline, the parts that share a baseline joined into one.
  List<_Line> _lines() {
    final lines = <_Line>[];
    void visit(RenderObject node) {
      if (node case RenderMetaData(
        metaData: final LinkUnderlinePart part,
        :final child?,
      )) {
        switch (part) {
          case LinkUnderlinePart.words:
            final paragraph = _paragraphIn(child);
            if (paragraph == null) break;
            for (final line in _linesOf(paragraph)) {
              final same = lines
                  .where(
                    (other) =>
                        (other.baseline - line.baseline).abs() <
                        line.em * _sameLineEm,
                  )
                  .firstOrNull;
              if (same == null) {
                lines.add(line);
              } else {
                same.cover(line.left, line.right);
              }
            }
          case LinkUnderlinePart.trailing:
            final box = MatrixUtils.transformRect(
              child.getTransformTo(this),
              Offset.zero & child.size,
            );
            // The box sits on the last line of the words before it.
            if (lines.isNotEmpty) lines.last.cover(box.left, box.right);
        }
      }
      node.visitChildren(visit);
    }

    visitChildren(visit);
    return lines;
  }

  RenderParagraph? _paragraphIn(RenderObject node) {
    if (node is RenderParagraph) return node;
    RenderParagraph? found;
    node.visitChildren((child) => found ??= _paragraphIn(child));
    return found;
  }

  /// The lines of the words of [paragraph], leaving out its inline widgets.
  Iterable<_Line> _linesOf(RenderParagraph paragraph) sync* {
    final plain = paragraph.text.toPlainText(includeSemanticsLabels: false);
    // An inline widget ends the text; without one, U+FFFC is a typed character.
    final words = paragraph.childCount == 0
        ? plain
        : plain.substring(0, plain.lastIndexOf('\uFFFC'));
    final style = paragraph.text.style;
    final fontSize = style?.fontSize ?? kDefaultFontSize;
    final em = paragraph.textScaler.scale(fontSize);
    final thickness = _thickness * em / fontSize;
    final transform = paragraph.getTransformTo(this);
    final (drop: _, :descent, :height) = _oneLine(paragraph, ' ');
    for (final row in _rowsOf(paragraph, words, height)) {
      final baseline = _baselineOf(paragraph, words, row);
      final left = row.map((box) => box.left).reduce(math.min);
      final right = row.map((box) => box.right).reduce(math.max);
      // A line box ends on a whole pixel, which this sum can read just under.
      final lineBottom = (baseline + descent).roundToDouble();
      // A whole pixel, so a one-pixel line does not blur over two rows; the
      // cap rounds down, so rounding never passes the line box.
      final y = math.min(
        (baseline + _offsetEm * em).roundToDouble(),
        (lineBottom - thickness).floorToDouble(),
      );
      final rect = MatrixUtils.transformRect(
        transform,
        Rect.fromLTRB(left, y, right, y + thickness),
      );
      yield _Line(
        left: rect.left,
        right: rect.right,
        top: rect.top,
        height: rect.height,
        em: rect.height * em / thickness,
        baseline: MatrixUtils.transformPoint(
          transform,
          Offset(left, baseline),
        ).dy,
      );
    }
  }

  /// The boxes of [words], the start of the text of [paragraph], one list per
  /// text line of [lineHeight].
  List<List<ui.TextBox>> _rowsOf(
    RenderParagraph paragraph,
    String words,
    double lineHeight,
  ) {
    final rows = <List<ui.TextBox>>[];
    for (final word in _word.allMatches(words)) {
      final selection = TextSelection(
        baseOffset: word.start,
        extentOffset: word.end,
      );
      for (final box in paragraph.getBoxesForSelection(selection)) {
        // By the tops: under a tight line height the boxes of two lines
        // overlap.
        if (rows.isEmpty || box.top - rows.last.first.top >= lineHeight / 2) {
          rows.add([]);
        }
        rows.last.add(box);
      }
    }
    return rows;
  }

  /// The baseline of the line of [row]. A fallback font's box reaches further
  /// under it, or less far, than the words' own, so the font is measured on
  /// the first character the line draws: a break or a zero-width mark draws
  /// none and is in no font of the line. A line that draws none takes a space.
  double _baselineOf(
    RenderParagraph paragraph,
    String words,
    List<ui.TextBox> row,
  ) {
    final box = row.where((box) => box.right > box.left).firstOrNull;
    if (box == null) {
      return row.first.bottom - _oneLine(paragraph, ' ').drop;
    }
    final inward = box.direction == TextDirection.ltr ? 0.1 : -0.1;
    final offset = paragraph
        .getPositionForOffset(
          Offset(box.start + inward, (box.top + box.bottom) / 2),
        )
        .offset
        .clamp(0, words.length - 1);
    final first = CharacterRange.at(words, offset, offset + 1).current;
    return box.bottom - _oneLine(paragraph, first).drop;
  }

  /// [text] alone on a line in the style of [paragraph]: how far its box drops
  /// under the baseline, how far the line box reaches under it, and the height
  /// of that box.
  ({double drop, double descent, double height}) _oneLine(
    RenderParagraph paragraph,
    String text,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: paragraph.text.style),
      textDirection: paragraph.textDirection,
      textScaler: paragraph.textScaler,
      strutStyle: paragraph.strutStyle,
      textHeightBehavior: paragraph.textHeightBehavior,
      locale: paragraph.locale,
    )..layout();
    final line = painter.computeLineMetrics().single;
    final box = painter
        .getBoxesForSelection(
          TextSelection(baseOffset: 0, extentOffset: text.length),
        )
        .firstOrNull;
    painter.dispose();
    return (
      drop: box == null ? line.descent : box.bottom - line.baseline,
      descent: line.descent,
      height: line.height,
    );
  }
}
