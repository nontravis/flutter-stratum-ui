import 'dart:math' as math;
import 'dart:ui' show Paragraph;

import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_scale.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_geometry.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_marks.dart';
import 'package:flutter_test/flutter_test.dart';

const double _kHandle = 20;
const TextStyle _kStyle = TextStyle(fontSize: 10, height: 1);

const Color _kTickColor = Color(0xFF336699);
const SliderScale _kContinuous = SliderScale(min: 0, max: 100);
const List<String> _kSix = ['AAA', 'BBB', 'CCC', 'DDD', 'EEE', 'FFF'];

Future<void> _pump(
  WidgetTester tester, {
  Axis axis = Axis.horizontal,
  SliderScale scale = _kContinuous,
  bool isRange = false,
  List<String>? labels,
  double length = 300,
  double textScale = 1,
  TextDirection textDirection = TextDirection.ltr,
  String? fontFamily,
  Locale? locale,
}) {
  final isHorizontal = axis == Axis.horizontal;
  final Widget marks = Directionality(
    textDirection: textDirection,
    child: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: isHorizontal ? length : null,
        height: isHorizontal ? null : length,
        child: SliderMarks(
          axis: axis,
          scale: scale,
          handleExtent: _kHandle,
          isRange: isRange,
          labels: labels,
          tickColor: _kTickColor,
          labelStyle: _kStyle.copyWith(fontFamily: fontFamily),
          textScaler: TextScaler.linear(textScale),
          textDirection: textDirection,
        ),
      ),
    ),
  );
  return tester.pumpWidget(
    locale == null
        ? marks
        : Localizations(
            locale: locale,
            delegates: const [DefaultWidgetsLocalizations.delegate],
            child: marks,
          ),
  );
}

RenderBox _marks(WidgetTester tester) =>
    tester.renderObject<RenderBox>(find.byType(SliderMarks));

/// The box of each mark, in paint order, as the render object's own paint calls
/// place them: a tick's rectangle, or the box of a label's glyphs.
List<Rect> _painted(WidgetTester tester) => [
  for (final (rect, _) in _ticks(tester)) rect,
  for (final (paragraph, offset) in _paragraphs(tester))
    Rect.fromLTRB(
      paragraph.computeLineMetrics().map((line) => line.left).reduce(math.min),
      0,
      paragraph
          .computeLineMetrics()
          .map((line) => line.left + line.width)
          .reduce(math.max),
      paragraph.height,
    ).shift(offset),
];

Iterable<Invocation> _paintCalls(WidgetTester tester) {
  final canvas = TestRecordingCanvas();
  _marks(tester).paint(TestRecordingPaintingContext(canvas), Offset.zero);
  return canvas.invocations.map((call) => call.invocation);
}

/// Each rectangle the render object paints, and its color as ARGB.
List<(Rect, int)> _ticks(WidgetTester tester) => [
  for (final call in _paintCalls(tester))
    if (call.memberName == #drawRect)
      (
        call.positionalArguments[0] as Rect,
        (call.positionalArguments[1] as Paint).color.toARGB32(),
      ),
];

/// Each paragraph the render object paints, and where.
List<(Paragraph, Offset)> _paragraphs(WidgetTester tester) => [
  for (final call in _paintCalls(tester))
    if (call.memberName == #drawParagraph)
      (
        call.positionalArguments[0] as Paragraph,
        call.positionalArguments[1] as Offset,
      ),
];

List<double> _centersX(WidgetTester tester) => [
  for (final rect in _painted(tester)) rect.center.dx,
];

SliderGeometry _track(double length, {bool isRange = false}) => SliderGeometry(
  length: length,
  handleExtent: _kHandle,
  isRange: isRange,
  isReversed: false,
);

void _expectClose(List<double> actual, List<double> expected) {
  expect(actual, hasLength(expected.length));
  for (var i = 0; i < expected.length; i++) {
    expect(actual[i], moreOrLessEquals(expected[i], epsilon: 1e-6));
  }
}

void _expectApartAndInside(List<Rect> rects, Size size) {
  for (var i = 0; i < rects.length; i++) {
    expect(rects[i].left, greaterThanOrEqualTo(-1e-6));
    expect(rects[i].top, greaterThanOrEqualTo(-1e-6));
    expect(rects[i].right, lessThanOrEqualTo(size.width + 1e-6));
    expect(rects[i].bottom, lessThanOrEqualTo(size.height + 1e-6));
    for (var j = i + 1; j < rects.length; j++) {
      expect(rects[i].inflate(0.5).overlaps(rects[j]), isFalse);
    }
  }
}

void main() {
  testWidgets(
    'a tick stands where the handle stops, for each stop of a coarse step',
    (tester) async {
      const scale = SliderScale(min: 0, max: 100, step: 25);

      await _pump(tester, scale: scale);

      _expectClose(_centersX(tester), [
        for (final value in [0.0, 25.0, 50.0, 75.0, 100.0])
          _track(300).centerOf(scale.fractionOf(value), SliderHandle.end),
      ]);
    },
  );

  testWidgets('a fine step or none spreads the fixed number of ticks evenly', (
    tester,
  ) async {
    final even = [for (var i = 0; i < 10; i++) _track(300).pointOf(i / 9)];

    await _pump(tester);
    _expectClose(_centersX(tester), even);

    // Eleven stops, one past the limit.
    await _pump(tester, scale: const SliderScale(min: 0, max: 100, step: 10));
    _expectClose(_centersX(tester), even);

    // Ten stops, on the limit: a tick each, the last step a short one.
    const onLimit = SliderScale(min: 0, max: 100, step: 12);
    await _pump(tester, scale: onLimit);
    _expectClose(_centersX(tester), [
      for (final value in [0, 12, 24, 36, 48, 60, 72, 84, 96, 100])
        _track(300).pointOf(value / 100),
    ]);
  });

  testWidgets('on a range a tick stands at the edge the two handles share', (
    tester,
  ) async {
    const scale = SliderScale(min: 0, max: 100, step: 50);

    await _pump(tester, scale: scale, isRange: true);

    final track = _track(300, isRange: true);
    final centers = _centersX(tester);
    _expectClose(centers, [20, 150, 280]);
    expect(centers[1], track.centerOf(0.5, SliderHandle.start) + _kHandle / 2);
    expect(centers[1], track.centerOf(0.5, SliderHandle.end) - _kHandle / 2);
  });

  testWidgets(
    'labels replace the ticks, spread evenly, the first and last inside the '
    'edges',
    (tester) async {
      await _pump(tester, labels: const ['AAAA', 'BBBB', 'CCCC']);

      final rects = _painted(tester);
      expect(rects, hasLength(3));
      expect(rects.first.left, 0);
      expect(rects[1].center.dx, moreOrLessEquals(150));
      expect(rects.last.right, moreOrLessEquals(300));
      expect(rects.map((rect) => rect.width), everyElement(40));
    },
  );

  testWidgets('middle labels give way until none touch, and the ends show', (
    tester,
  ) async {
    Future<List<Rect>> at(double length, List<String> labels) async {
      await _pump(tester, length: length, labels: labels);
      final rects = _painted(tester);
      _expectApartAndInside(rects, _marks(tester).size);
      expect(rects.first.left, moreOrLessEquals(0), reason: 'first label');
      expect(rects.last.right, moreOrLessEquals(length), reason: 'last label');
      return rects;
    }

    expect(await at(300, _kSix), hasLength(6));
    expect(await at(200, _kSix), hasLength(2));
    expect(await at(50, _kSix), hasLength(2));

    // Seven labels have even strides between all and the ends.
    const seven = ['AAA', 'BBB', 'CCC', 'DDD', 'EEE', 'FFF', 'GGG'];
    final everyOther = await at(220, seven);
    _expectClose(
      [everyOther[1].center.dx, everyOther[2].center.dx],
      [_track(220).pointOf(1 / 3), _track(220).pointOf(2 / 3)],
    );
    expect(await at(120, seven), hasLength(3));
  });

  testWidgets(
    'text scale: at twice the size nothing overflows or touches, and long end '
    'labels wrap inside half the track each',
    (tester) async {
      var rects = <Rect>[];
      // Wide, middling, and narrow.
      for (final (length, shown) in [(600.0, 6), (300.0, 2), (150.0, 2)]) {
        await _pump(tester, length: length, labels: _kSix, textScale: 2);
        rects = _painted(tester);
        expect(rects, hasLength(shown), reason: 'at $length');
        _expectApartAndInside(rects, _marks(tester).size);
        expect(rects.first.left, moreOrLessEquals(0));
        expect(rects.last.right, moreOrLessEquals(length));
        expect(rects.first.height, 20);
      }

      await _pump(
        tester,
        labels: const ['Minimum volume', 'Middle', 'Maximum volume'],
        length: 200,
        textScale: 2,
      );
      rects = _painted(tester);
      final size = _marks(tester).size;
      expect(rects, hasLength(2));
      _expectApartAndInside(rects, size);
      expect(rects.map((rect) => rect.width), everyElement(lessThan(100)));
      expect(rects.map((rect) => rect.height), everyElement(greaterThan(20)));
      expect(size.height, rects.map((rect) => rect.height).reduce(math.max));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a horizontal tick is a thin upright line in its row', (
    tester,
  ) async {
    const scale = SliderScale(min: 0, max: 100, step: 50);

    await _pump(tester, scale: scale);

    expect(_ticks(tester), [
      for (final x in [10.0, 150.0, 290.0])
        (
          Rect.fromCenter(center: Offset(x, 8), width: 1, height: 9),
          _kTickColor.toARGB32(),
        ),
    ]);
    expect(_marks(tester).size, const Size(300, 16));
    expect(_paragraphs(tester), isEmpty);
  });

  testWidgets('a vertical tick is a thin flat line across its box', (
    tester,
  ) async {
    const scale = SliderScale(min: 0, max: 100, step: 50);

    for (final direction in TextDirection.values) {
      await _pump(
        tester,
        axis: Axis.vertical,
        scale: scale,
        textDirection: direction,
      );

      expect(_ticks(tester), [
        for (final y in [290.0, 150.0, 10.0])
          (
            Rect.fromCenter(center: Offset(4, y), width: 8, height: 1),
            _kTickColor.toARGB32(),
          ),
      ]);
    }
  });

  testWidgets('no locale or font family moves a tick', (tester) async {
    for (final axis in Axis.values) {
      await _pump(tester, axis: axis);
      final plain = _ticks(tester);

      await _pump(
        tester,
        axis: axis,
        fontFamily: 'Kanit',
        locale: const Locale('th'),
      );

      expect(plain, hasLength(10));
      expect(_ticks(tester), plain);
    }
  });

  testWidgets('a tick is a mark, so text scale leaves its size', (
    tester,
  ) async {
    await _pump(tester);
    final plain = _painted(tester).first.size;

    await _pump(tester, textScale: 2);

    expect(_painted(tester).first.size, plain);
  });

  testWidgets('one label alone draws tick lines', (tester) async {
    await _pump(tester, labels: const ['Alone']);

    expect(_painted(tester), hasLength(10));
  });

  testWidgets('right to left mirrors horizontal marks', (tester) async {
    const scale = SliderScale(min: 0, max: 100, step: 30);
    await _pump(tester, scale: scale);
    final leftToRight = _centersX(tester);

    await _pump(tester, scale: scale, textDirection: TextDirection.rtl);

    _expectClose(_centersX(tester), [for (final x in leftToRight) 300 - x]);

    await _pump(
      tester,
      labels: const ['AAA', 'BBBB'],
      textDirection: TextDirection.rtl,
    );
    final rects = _painted(tester);
    expect(rects.first.right, moreOrLessEquals(300));
    expect(rects.last.left, moreOrLessEquals(0));
  });

  testWidgets('vertical marks run from the bottom up', (tester) async {
    const scale = SliderScale(min: 0, max: 100, step: 50);

    await _pump(tester, axis: Axis.vertical, scale: scale);

    var rects = _painted(tester);
    _expectClose([for (final rect in rects) rect.center.dy], [290, 150, 10]);
    expect(_marks(tester).size, const Size(8, 300));

    // Taller than a handle, so the end labels would pass the ends.
    await _pump(
      tester,
      axis: Axis.vertical,
      labels: const ['A', 'BB', 'CCC'],
      textScale: 3,
    );
    rects = _painted(tester);
    expect(rects.first.bottom, moreOrLessEquals(300));
    expect(rects[1].center.dy, moreOrLessEquals(150));
    expect(rects.last.top, moreOrLessEquals(0));
    expect(rects.map((rect) => rect.left), everyElement(0));
    expect(_marks(tester).size, const Size(90, 300));

    await _pump(tester, axis: Axis.vertical, labels: _kSix, length: 40);
    expect(_painted(tester), hasLength(2));
    _expectApartAndInside(_painted(tester), _marks(tester).size);

    await _pump(
      tester,
      axis: Axis.vertical,
      labels: const ['A', 'CCC'],
      textDirection: TextDirection.rtl,
    );
    expect(
      _painted(tester).map((rect) => rect.right),
      everyElement(moreOrLessEquals(_marks(tester).size.width)),
    );
  });

  testWidgets('its intrinsic size and dry layout are the size it takes', (
    tester,
  ) async {
    await _pump(
      tester,
      length: 80,
      labels: const ['Minimum volume', 'Maximum volume'],
    );

    var marks = _marks(tester);
    expect(marks.getMinIntrinsicHeight(80), marks.size.height);
    expect(marks.getMaxIntrinsicHeight(80), marks.size.height);
    expect(marks.getDryLayout(marks.constraints), marks.size);
    expect(marks.getMinIntrinsicWidth(double.infinity), 0);

    await _pump(tester, axis: Axis.vertical, labels: const ['A', 'CCC']);
    marks = _marks(tester);
    expect(marks.getMinIntrinsicWidth(300), 30);
    expect(marks.getMaxIntrinsicWidth(300), 30);
    expect(marks.getDryLayout(marks.constraints), marks.size);
    expect(marks.getMinIntrinsicHeight(30), 0);
  });

  testWidgets('with no length given, it asks for what every mark needs', (
    tester,
  ) async {
    const labels = ['A', 'LONGEST', 'CC'];

    await _pump(tester, labels: labels);
    expect(_marks(tester).getMaxIntrinsicHeight(double.infinity), 10);

    await _pump(tester, axis: Axis.vertical, labels: labels);
    expect(_marks(tester).getMaxIntrinsicWidth(double.infinity), 70);
  });

  testWidgets('labels stay at the least gap and give way under it', (
    tester,
  ) async {
    const labels = ['AAA', 'BBB', 'CCC'];

    // The middle label is centered, so each gap is half the length less 45.
    await _pump(tester, length: 98, labels: labels);
    expect(_painted(tester), hasLength(3));

    await _pump(tester, length: 97.8, labels: labels);
    expect(_painted(tester), hasLength(2));
  });

  testWidgets('a track too short for its marks draws what it can', (
    tester,
  ) async {
    for (final axis in Axis.values) {
      for (final length in [0.0, 10.0]) {
        final reason = '$axis at $length';
        await _pump(tester, axis: axis, length: length);
        expect(_ticks(tester), hasLength(10), reason: reason);
        expect(tester.takeException(), isNull, reason: reason);

        await _pump(tester, axis: axis, length: length, labels: _kSix);
        expect(_painted(tester), hasLength(1), reason: reason);
        expect(tester.takeException(), isNull, reason: reason);
      }
    }
  });

  testWidgets('a screen reader finds no mark', (tester) async {
    final semantics = tester.ensureSemantics();

    for (final labels in [null, _kSix]) {
      await _pump(tester, labels: labels);

      expect(_marks(tester).debugSemantics, isNull);
      expect(
        tester.binding.renderViews.single.debugSemantics!.childrenCount,
        0,
      );
    }
    semantics.dispose();
  });
}
