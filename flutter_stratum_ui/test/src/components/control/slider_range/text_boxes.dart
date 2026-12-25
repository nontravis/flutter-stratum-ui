import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_marks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The room rounding takes from a box that holds its glyphs exactly.
const double _kRounding = 0.5;

/// The box around [boxes], moved by [origin].
Rect _around(List<TextBox> boxes, Offset origin) => boxes
    .map((box) => box.toRect())
    .reduce((all, rect) => all.expandToInclude(rect))
    .shift(origin);

/// Whether [outer] holds [inner], rounding aside.
bool holds(Rect outer, Rect inner) {
  final room = outer.inflate(_kRounding);
  return room.contains(inner.topLeft) && room.contains(inner.bottomRight);
}

/// The glyph box of the one text [finder] finds, which must show it whole: no
/// line dropped, and no glyph outside the box of its paragraph.
Rect wholeTextRect(WidgetTester tester, Finder finder) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: finder, matching: find.byType(RichText)),
  );
  final text = paragraph.text.toPlainText();
  final origin = paragraph.localToGlobal(Offset.zero);
  // Word by word: the space a line wraps at may hang past the box.
  final glyphs = _around([
    for (final word in RegExp(r'\S+').allMatches(text))
      ...paragraph.getBoxesForSelection(
        TextSelection(baseOffset: word.start, extentOffset: word.end),
      ),
  ], origin);
  expect(paragraph.didExceedMaxLines, isFalse, reason: text);
  expect(holds(origin & paragraph.size, glyphs), isTrue, reason: 'cut: $text');
  return glyphs;
}

/// The glyph box of each tick label the marks paint.
List<Rect> _markRects(WidgetTester tester) {
  final marks = tester.renderObject<RenderBox>(find.byType(SliderMarks));
  final canvas = TestRecordingCanvas();
  marks.paint(
    TestRecordingPaintingContext(canvas),
    marks.localToGlobal(Offset.zero),
  );
  final room = marks.localToGlobal(Offset.zero) & marks.size;
  return [
    for (final RecordedInvocation(:invocation) in canvas.invocations)
      if (invocation.memberName == #drawParagraph)
        () {
          final paragraph = invocation.positionalArguments[0] as ui.Paragraph;
          final glyphs = _around(
            paragraph.getBoxesForRange(0, 1000),
            invocation.positionalArguments[1] as Offset,
          );
          expect(paragraph.didExceedMaxLines, isFalse);
          expect(holds(room, glyphs), isTrue, reason: 'cut: $glyphs in $room');
          return glyphs;
        }(),
  ];
}

/// Fails when a text of the slider [finder] finds is cut, leaves the slider,
/// or touches another text. A tick label of a vertical slider stands beside
/// the slider, so [marksStandBeside] leaves it out of the second check.
void expectTextsWholeAndApart(
  WidgetTester tester,
  Finder finder, {
  bool marksStandBeside = false,
  String? reason,
}) {
  final slider = tester.getRect(finder);
  final texts = find.descendant(of: finder, matching: find.byType(Text));
  final own = [
    for (var i = 0; i < texts.evaluate().length; i++)
      wholeTextRect(tester, texts.at(i)),
  ];
  final marks = _markRects(tester);
  for (final rect in [...own, if (!marksStandBeside) ...marks]) {
    expect(holds(slider, rect), isTrue, reason: '$reason: $rect in $slider');
  }
  final all = [...own, ...marks];
  for (var i = 0; i < all.length; i++) {
    for (var j = i + 1; j < all.length; j++) {
      expect(
        all[i].inflate(_kRounding).overlaps(all[j]),
        isFalse,
        reason: '$reason: ${all[i]} touches ${all[j]}',
      );
    }
  }
}
