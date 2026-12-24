import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/hit_only_region.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_scale.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/slider_track_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/slider_range/stratum_slider_min_max_position.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_lengths.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_marks.dart';
import 'package:flutter_stratum_ui/src/components/control/slider_range/slider_track.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const double _width = 300;
const double _gap = 6;
const double _marksInset = 4;
const double _boundaryGap = 16;
const double _helperInset = 6;
const double _sideInset = 8;
const double _line = 10;

const String _label = 'Volume';
const String _helper = 'Sets how loud';
const String _min = 'Low';
const String _max = 'High';
const String _long =
    'A boundary label far too long to fit on one line of its place in any '
    'slider of this width, so it takes several lines';

const Key _track = Key('track');
const Key _marks = Key('marks');

const TextStyle _style = TextStyle(
  fontSize: _line,
  height: 1,
  color: Color(0xFF000000),
);

final TextStyle _labelStyle = _style.copyWith(color: const Color(0xFF110000));
final TextStyle _helperStyle = _style.copyWith(color: const Color(0xFF001100));
final TextStyle _boundaryStyle = _style.copyWith(
  color: const Color(0xFF000011),
);

SliderFrameLengths _lengths({double sideTrackBottomInset = _sideInset}) => (
  gap: _gap,
  marksGap: _gap,
  marksInset: _marksInset,
  sideTrackBottomInset: sideTrackBottomInset,
  boundaryGap: _boundaryGap,
  helperInset: _helperInset,
);

HorizontalSliderFrame _horizontal({
  String? label,
  String? helperText,
  String? minLabel = _min,
  String? maxLabel = _max,
  StratumSliderMinMaxPosition position = StratumSliderMinMaxPosition.none,
  bool marks = false,
  double sideTrackBottomInset = _sideInset,
  double? trackWidth,
}) => HorizontalSliderFrame(
  label: label,
  helperText: helperText,
  minLabel: minLabel,
  maxLabel: maxLabel,
  minMaxPosition: position,
  track: SizedBox(key: _track, width: trackWidth, height: 8),
  marks: marks ? const SizedBox(key: _marks, height: 16) : null,
  lengths: _lengths(sideTrackBottomInset: sideTrackBottomInset),
  labelStyle: _labelStyle,
  helperStyle: _helperStyle,
  boundaryStyle: _boundaryStyle,
);

VerticalSliderFrame _vertical({
  double? height,
  String? minLabel = _min,
  String? maxLabel = _max,
  bool marks = false,
}) => VerticalSliderFrame(
  height: height,
  minLabel: minLabel,
  maxLabel: maxLabel,
  track: const SizedBox(key: _track, width: 8, height: 216),
  marks: marks ? const SizedBox(key: _marks, width: 16) : null,
  gap: _gap,
  marksGap: _gap,
  marksInset: _marksInset,
  boundaryStyle: _boundaryStyle,
);

Widget _host(
  Widget child, {
  double width = _width,
  TextDirection direction = TextDirection.ltr,
  double scale = 1,
}) => MediaQuery(
  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
  child: Directionality(
    textDirection: direction,
    child: Center(
      child: SizedBox(
        width: width,
        child: Center(heightFactor: 1, child: child),
      ),
    ),
  ),
);

Size _sizeOfFrame(WidgetTester tester, Type type) =>
    tester.getSize(find.byType(type));

Rect _rect(WidgetTester tester, Key key) => tester.getRect(find.byKey(key));

Rect _text(WidgetTester tester, String text) => tester.getRect(find.text(text));

void _expectWhole(WidgetTester tester, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
  expect(paragraph.didExceedMaxLines, isFalse);
  expect(paragraph.text.toPlainText(), text);
  expect(paragraph.overflow, isNot(TextOverflow.ellipsis));
  expect(paragraph.size.height, greaterThan(_line));
  expect(
    paragraph.size.height,
    greaterThanOrEqualTo(paragraph.getMaxIntrinsicHeight(paragraph.size.width)),
  );
}

TextStyle? _styleOf(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style;

void main() {
  testWidgets('each text takes its own style', (tester) async {
    for (final position in StratumSliderMinMaxPosition.values) {
      if (position == StratumSliderMinMaxPosition.none) continue;
      await tester.pumpWidget(
        _host(
          _horizontal(label: _label, helperText: _helper, position: position),
        ),
      );

      expect(_styleOf(tester, _label), _labelStyle);
      expect(_styleOf(tester, _helper), _helperStyle);
      expect(_styleOf(tester, _min), _boundaryStyle);
      expect(_styleOf(tester, _max), _boundaryStyle);
    }
    await tester.pumpWidget(_host(_vertical()));

    expect(_styleOf(tester, _min), _boundaryStyle);
    expect(_styleOf(tester, _max), _boundaryStyle);
  });

  testWidgets("a side row with no width set keeps the track's width beside "
      'labels of any length', (tester) async {
    final wide = 'W' * 20;
    for (final (min, max, width) in [
      ('Slower', 'Faster', 312.0),
      (wide, 'Max', 296.0),
      (wide, '$wide.', 384.0),
    ]) {
      final frame = _horizontal(
        minLabel: min,
        maxLabel: max,
        position: StratumSliderMinMaxPosition.leftRight,
        trackWidth: 160,
      );
      for (final child in [
        UnconstrainedBox(child: frame),
        IntrinsicWidth(child: frame),
      ]) {
        await tester.pumpWidget(_host(child, width: 600));

        expect(tester.takeException(), isNull, reason: max);
        expect(
          _sizeOfFrame(tester, HorizontalSliderFrame).width,
          moreOrLessEquals(width),
          reason: max,
        );
        expect(_rect(tester, _track).width, moreOrLessEquals(160), reason: max);
      }
    }
  });

  testWidgets('a vertical frame grows past a fixed height its labels do not '
      'fit', (tester) async {
    await tester.pumpWidget(
      _host(
        _vertical(
          height: 280,
          minLabel: _long,
          maxLabel: '$_long.',
          marks: true,
        ),
        scale: 2,
      ),
    );

    expect(tester.takeException(), isNull);
    _expectWhole(tester, _long);
    _expectWhole(tester, '$_long.');
    final frame = tester.getRect(find.byType(VerticalSliderFrame));
    final track = _rect(tester, _track);
    expect(frame.height, greaterThan(280));
    expect(track.height, kMinInteractiveDimension);
    expect(_text(tester, '$_long.').top, frame.top);
    expect(_text(tester, '$_long.').bottom, track.top - _gap);
    expect(_text(tester, _long).top, track.bottom + _gap);
    expect(_text(tester, _long).bottom, frame.bottom);
    expect(_rect(tester, _marks).height, track.height);

    await tester.pumpWidget(
      _host(_vertical(height: 30, minLabel: null, maxLabel: null)),
    );

    expect(_sizeOfFrame(tester, VerticalSliderFrame).height, 30);
    expect(_rect(tester, _track).height, 30);
  });
  testWidgets('label, track, and helper stack in that order, and long text '
      'takes more lines', (tester) async {
    await tester.pumpWidget(
      _host(_horizontal(label: _label, helperText: _helper, marks: true)),
    );

    final label = _text(tester, _label);
    final marks = _rect(tester, _marks);
    final track = _rect(tester, _track);
    expect(marks.top, label.bottom + _gap);
    expect(track.top, marks.bottom + _gap);
    expect(_text(tester, _helper).top, track.bottom + _gap + _helperInset);
    expect(track.width, _width);

    await tester.pumpWidget(
      _host(_horizontal(label: _long, helperText: _long)),
    );

    expect(find.text(_long), findsNWidgets(2));
    for (final element in find.text(_long).evaluate()) {
      expect(element.size!.height, greaterThan(_line));
      expect(element.size!.width, lessThanOrEqualTo(_width));
    }
  });

  testWidgets('a missing or empty label or helper leaves no gap', (
    tester,
  ) async {
    for (final empty in [null, '']) {
      await tester.pumpWidget(
        _host(_horizontal(label: empty, helperText: empty)),
      );

      expect(_sizeOfFrame(tester, HorizontalSliderFrame).height, 8);
      expect(find.byType(Text), findsNothing);

      await tester.pumpWidget(
        _host(_vertical(minLabel: empty, maxLabel: empty)),
      );

      expect(_sizeOfFrame(tester, VerticalSliderFrame), const Size(8, 216));
      expect(find.byType(Text), findsNothing);
    }
  });

  testWidgets('the boundary labels take each of the four positions', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_horizontal(label: _label)));

    expect(find.text(_min), findsNothing);
    expect(find.text(_max), findsNothing);

    await tester.pumpWidget(
      _host(
        _horizontal(
          label: _label,
          helperText: _helper,
          position: StratumSliderMinMaxPosition.top,
          marks: true,
        ),
      ),
    );

    var frame = tester.getRect(find.byType(HorizontalSliderFrame));
    expect(_text(tester, _min).top, _text(tester, _label).bottom + _gap);
    expect(_text(tester, _min).bottom, _rect(tester, _marks).top - _gap);
    expect(_text(tester, _min).left, frame.left);
    expect(
      tester.renderObject<RenderParagraph>(find.text(_max)).textAlign,
      TextAlign.end,
    );
    expect(_text(tester, _max).right, frame.right);

    await tester.pumpWidget(
      _host(
        _horizontal(
          helperText: _helper,
          position: StratumSliderMinMaxPosition.bottom,
        ),
      ),
    );

    expect(_text(tester, _min).top, _rect(tester, _track).bottom + _gap);
    expect(
      _text(tester, _helper).top,
      _text(tester, _min).bottom + _gap + _helperInset,
    );

    await tester.pumpWidget(
      _host(
        _horizontal(
          position: StratumSliderMinMaxPosition.leftRight,
          marks: true,
        ),
      ),
    );

    frame = tester.getRect(find.byType(HorizontalSliderFrame));
    final track = _rect(tester, _track);
    final marks = _rect(tester, _marks);
    expect(_text(tester, _min).left, frame.left);
    expect(_text(tester, _min).right, track.left - _boundaryGap);
    expect(_text(tester, _max).left, track.right + _boundaryGap);
    expect(_text(tester, _max).right, frame.right);
    expect(marks.bottom, track.top - _gap);
    expect(marks.width, track.width);
    expect(_text(tester, _min).bottom, frame.bottom);
    expect(track.bottom, frame.bottom - _sideInset);
  });

  testWidgets("the track's bottom inset shows at left and right alone", (
    tester,
  ) async {
    for (final position in StratumSliderMinMaxPosition.values) {
      final heights = <double>[];
      for (final inset in [8.0, 20.0]) {
        await tester.pumpWidget(
          _host(_horizontal(position: position, sideTrackBottomInset: inset)),
        );
        heights.add(_sizeOfFrame(tester, HorizontalSliderFrame).height);
      }

      expect(
        heights[1] - heights[0],
        position == StratumSliderMinMaxPosition.leftRight ? 12 : 0,
        reason: position.name,
      );
    }
  });

  testWidgets('at left and right a label takes no more than its share of the '
      'width, then wraps and grows the frame taller', (tester) async {
    await tester.pumpWidget(
      _host(_horizontal(position: StratumSliderMinMaxPosition.leftRight)),
    );
    final shortHeight = _sizeOfFrame(tester, HorizontalSliderFrame).height;

    await tester.pumpWidget(
      _host(
        _horizontal(
          minLabel: _long,
          maxLabel: '$_long.',
          position: StratumSliderMinMaxPosition.leftRight,
        ),
      ),
    );

    expect(_text(tester, _long).width, lessThanOrEqualTo(_width / 4));
    expect(_text(tester, '$_long.').width, lessThanOrEqualTo(_width / 4));
    expect(
      _rect(tester, _track).width,
      greaterThanOrEqualTo(_width / 2 - 2 * _boundaryGap),
    );
    expect(
      _sizeOfFrame(tester, HorizontalSliderFrame).height,
      greaterThan(shortHeight),
    );
  });

  testWidgets('a long boundary label wraps with nothing cut', (tester) async {
    final frames = <Widget>[
      for (final position in StratumSliderMinMaxPosition.values)
        if (position != StratumSliderMinMaxPosition.none)
          _horizontal(minLabel: _long, maxLabel: '$_long.', position: position),
      _vertical(minLabel: _long, maxLabel: '$_long.'),
    ];
    for (final frame in frames) {
      await tester.pumpWidget(_host(frame));

      expect(tester.takeException(), isNull);
      _expectWhole(tester, _long);
      _expectWhole(tester, '$_long.');
    }
  });

  testWidgets('text scale: at twice the text size no text overflows', (
    tester,
  ) async {
    final frames = <Widget>[
      for (final position in StratumSliderMinMaxPosition.values)
        _horizontal(
          label: _long,
          helperText: '$_long!',
          minLabel: '$_long?',
          maxLabel: '$_long.',
          position: position,
          marks: true,
        ),
      _vertical(minLabel: '$_long?', maxLabel: '$_long.', marks: true),
    ];
    for (final frame in frames) {
      await tester.pumpWidget(
        _host(SingleChildScrollView(child: frame), scale: 2),
      );

      expect(tester.takeException(), isNull);
      for (final element in find.byType(Text).evaluate()) {
        expect(element.size!.width, lessThanOrEqualTo(_width));
      }
    }
  });

  testWidgets('a vertical frame stacks maximum label, track, minimum label', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_vertical()));

    final track = _rect(tester, _track);
    expect(_text(tester, _max).bottom, track.top - _gap);
    expect(_text(tester, _min).top, track.bottom + _gap);
    expect(_text(tester, _max).center.dx, track.center.dx);
    expect(_text(tester, _min).center.dx, track.center.dx);
    expect(find.byType(Text), findsNWidgets(2));
  });

  testWidgets('a vertical frame of a fixed height gives the track what the '
      'labels leave', (tester) async {
    await tester.pumpWidget(_host(_vertical(height: 280)));

    expect(_sizeOfFrame(tester, VerticalSliderFrame).height, 280);
    expect(_rect(tester, _track).height, 280 - 2 * (_line + _gap));

    await tester.pumpWidget(_host(_vertical()));

    expect(_rect(tester, _track).height, 216);
  });

  testWidgets('the marks stand on the trailing side of a vertical track', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      for (final height in [null, 280.0]) {
        await tester.pumpWidget(
          _host(_vertical(height: height), direction: direction),
        );
        final bare = _rect(tester, _track);

        await tester.pumpWidget(
          _host(_vertical(height: height, marks: true), direction: direction),
        );

        final track = _rect(tester, _track);
        final marks = _rect(tester, _marks);
        expect(track, bare);
        expect(marks.width, 16);
        expect(marks.top, track.top);
        expect(marks.height, track.height);
        if (direction == TextDirection.ltr) {
          expect(marks.left, track.right + _gap + _marksInset);
        } else {
          expect(marks.right, track.left - _gap - _marksInset);
        }
      }
    }
  });

  testWidgets('right to left swaps the left and right boundary labels', (
    tester,
  ) async {
    for (final position in [
      StratumSliderMinMaxPosition.top,
      StratumSliderMinMaxPosition.bottom,
      StratumSliderMinMaxPosition.leftRight,
    ]) {
      await tester.pumpWidget(
        _host(_horizontal(position: position), direction: TextDirection.rtl),
      );

      final frame = tester.getRect(find.byType(HorizontalSliderFrame));
      expect(_text(tester, _min).right, frame.right, reason: position.name);
      expect(_text(tester, _max).left, frame.left, reason: position.name);
    }
  });

  testWidgets('a screen reader finds the boundary labels and no second reading '
      'of the label', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final frame in [
      for (final position in StratumSliderMinMaxPosition.values)
        if (position != StratumSliderMinMaxPosition.none)
          _horizontal(label: _label, position: position),
    ]) {
      await tester.pumpWidget(_host(frame));

      expect(find.bySemanticsLabel(_min), findsOneWidget);
      expect(find.bySemanticsLabel(_max), findsOneWidget);
      expect(find.bySemanticsLabel(_label), findsNothing);
    }
    await tester.pumpWidget(_host(_vertical()));

    expect(find.bySemanticsLabel(_min), findsOneWidget);
    expect(find.bySemanticsLabel(_max), findsOneWidget);
    semantics.dispose();
  });

  testWidgets("a horizontal frame takes its track's width where its parent "
      'sets none', (tester) async {
    for (final position in StratumSliderMinMaxPosition.values) {
      final frame = _horizontal(
        label: _long,
        helperText: _long,
        position: position,
        trackWidth: 160,
      );
      for (final child in [
        UnconstrainedBox(child: frame),
        IntrinsicWidth(child: IntrinsicHeight(child: frame)),
      ]) {
        await tester.pumpWidget(_host(child));

        expect(tester.takeException(), isNull, reason: position.name);
        expect(_rect(tester, _track).width, 160, reason: position.name);
        final width = _sizeOfFrame(tester, HorizontalSliderFrame).width;
        if (position == StratumSliderMinMaxPosition.leftRight) {
          expect(
            width,
            160 +
                _text(tester, _min).width +
                _text(tester, _max).width +
                2 * _boundaryGap,
          );
          expect(_text(tester, _max).height, _line);
        } else {
          expect(width, 160);
        }
      }
    }
  });

  testWidgets('a horizontal frame lines up with its neighbors by the first '
      'line of its text', (tester) async {
    const sibling = 'Beside';
    for (final position in StratumSliderMinMaxPosition.values) {
      final frame = _horizontal(position: position, trackWidth: 160);
      await tester.pumpWidget(
        _host(
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              const Text(sibling, style: _style),
              Expanded(child: frame),
            ],
          ),
          width: 600,
        ),
      );

      if (position != StratumSliderMinMaxPosition.none) {
        expect(
          _text(tester, _min).top,
          _text(tester, sibling).top,
          reason: position.name,
        );
      }
      final box = tester.renderObject<RenderBox>(
        find.byType(HorizontalSliderFrame),
      );
      for (final constraints in [
        const BoxConstraints(),
        const BoxConstraints(maxWidth: _width),
      ]) {
        box.getDryBaseline(constraints, TextBaseline.alphabetic);
        expect(tester.takeException(), isNull, reason: position.name);
      }
    }
  });

  const scale = SliderScale(min: 0, max: 100);
  for (final (part, track, marks) in <(String, Widget, Widget?)>[
    (
      'its track',
      SliderTrack(
        axis: Axis.horizontal,
        scale: scale,
        end: 50,
        lengths: sliderTrackLengths(StratumSliderMetrics.of(WidgetSize.large)),
        look: SliderTrackLook.of(fakeTheme.color, colored: true),
        semanticLabel: _label,
      ),
      null,
    ),
    (
      'tick labels',
      const SizedBox(height: 8),
      const SliderMarks(
        axis: Axis.horizontal,
        scale: scale,
        handleExtent: 20,
        isRange: false,
        labels: [_min, _max],
        tickColor: Color(0xFF000000),
        labelStyle: _style,
        textScaler: TextScaler.noScaling,
        textDirection: TextDirection.ltr,
      ),
    ),
  ]) {
    testWidgets('a frame with no label and $part builds in a baseline row '
        'that takes its own height', (tester) async {
      for (final position in [
        StratumSliderMinMaxPosition.none,
        StratumSliderMinMaxPosition.leftRight,
      ]) {
        await tester.pumpWidget(
          themedHost(
            HitOnlyRegion(
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    const Text('Beside', style: _style),
                    Expanded(
                      child: HorizontalSliderFrame(
                        minLabel: _min,
                        maxLabel: _max,
                        minMaxPosition: position,
                        track: track,
                        marks: marks,
                        lengths: _lengths(),
                        labelStyle: _labelStyle,
                        helperStyle: _helperStyle,
                        boundaryStyle: _boundaryStyle,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull, reason: position.name);
      }
    });
  }
}
