import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/shrink_to_width.dart';
import 'package:flutter_test/flutter_test.dart';

/// 200 by 20 px in the test font, with its baseline at 15.
const _text = Text(
  'abcdefghij',
  softWrap: false,
  style: TextStyle(fontFamily: 'FlutterTest', fontSize: 20, height: 1),
);

Widget _host(Widget child, {double maxWidth = double.infinity}) =>
    Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: UnconstrainedBox(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: child,
          ),
        ),
      ),
    );

RenderBox _box(WidgetTester tester) =>
    tester.renderObject<RenderBox>(find.byType(ShrinkToWidth));

void main() {
  for (final (maxWidth, size, baseline) in [
    (100.0, const Size(100, 10), 7.5),
    (200.0, const Size(200, 20), 15.0),
    (double.infinity, const Size(200, 20), 15.0),
    (0.0, Size.zero, 0.0),
  ]) {
    testWidgets('size and baseline shrink together, dry and laid out alike: '
        'room $maxWidth', (tester) async {
      await tester.pumpWidget(
        _host(const ShrinkToWidth(child: _text), maxWidth: maxWidth),
      );

      expect(tester.takeException(), isNull);
      final box = _box(tester);
      final constraints = BoxConstraints(maxWidth: maxWidth);
      expect(box.size, size);
      expect(box.getDryLayout(constraints), size);
      expect(
        box.getDryBaseline(constraints, TextBaseline.alphabetic),
        baseline,
      );
      expect(box.getMinIntrinsicHeight(maxWidth), size.height);
      expect(box.getMaxIntrinsicHeight(maxWidth), size.height);
    });
  }

  testWidgets("it may take no width at all and at most the child's own", (
    tester,
  ) async {
    await tester.pumpWidget(_host(const ShrinkToWidth(child: _text)));

    expect(_box(tester).getMinIntrinsicWidth(double.infinity), 0);
    expect(_box(tester).getMaxIntrinsicWidth(double.infinity), 200);
  });

  testWidgets('a tap lands on what shows under it', (tester) async {
    final taps = <String>[];
    Widget half(String name) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => taps.add(name),
      child: const SizedBox(width: 100, height: 40),
    );
    await tester.pumpWidget(
      _host(
        ShrinkToWidth(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [half('start'), half('end')],
          ),
        ),
        maxWidth: 100,
      ),
    );

    await tester.tapAt(const Offset(25, 10));
    await tester.tapAt(const Offset(75, 10));

    expect(taps, ['start', 'end']);
  });
}
