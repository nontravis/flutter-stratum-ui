import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal_parts/modal_action_row.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _gap = 12.0;
const _stackGap = 6.0;
const _labels = ['Delete everything', 'Cancel', 'Help'];

StratumButton _button(String label) =>
    StratumButton(label: label, onPressed: () {});

ModalActionRow _row(
  ModalActionsFlow flow, {
  bool primaryLast = false,
  List<String> labels = _labels,
}) => ModalActionRow.maybe(
  primary: _button(labels[0]),
  secondary: _button(labels[1]),
  tertiary: _button(labels[2]),
  flow: flow,
  primaryLast: primaryLast,
  gap: _gap,
  stackGap: _stackGap,
)!;

Future<void> _pump(
  WidgetTester tester,
  Widget row, {
  required double width,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
}) {
  tester.view.physicalSize = const Size(3200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  return tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
      child: themedHost(
        SizedBox(width: width, child: row),
        textDirection: direction,
      ),
    ),
  );
}

/// The rects of the buttons, primary first.
List<Rect> _rects(WidgetTester tester) => [
  for (final label in _labels)
    tester.getRect(find.widgetWithText(StratumButton, label)),
];

void main() {
  test('builds nothing when no button is passed', () {
    expect(
      ModalActionRow.maybe(
        flow: ModalActionsFlow.start,
        primaryLast: false,
        gap: _gap,
        stackGap: _stackGap,
      ),
      isNull,
    );
  });

  testWidgets('places the buttons of each flow in the drawn order', (
    tester,
  ) async {
    const width = 1500.0;
    for (final direction in TextDirection.values) {
      for (final flow in ModalActionsFlow.values) {
        for (final primaryLast in [false, true]) {
          final reason = '$direction $flow primaryLast: $primaryLast';
          await _pump(
            tester,
            _row(flow, primaryLast: primaryLast),
            width: width,
            direction: direction,
          );
          final box = tester.getRect(find.byType(ModalActionRow));
          final rects = _rects(tester);
          if (flow == ModalActionsFlow.stack) {
            expect(rects[0].top, box.top, reason: reason);
            expect(rects[1].top, rects[0].bottom + _stackGap, reason: reason);
            expect(rects[2].top, rects[1].bottom + _stackGap, reason: reason);
            for (final rect in rects) {
              expect(rect.width, width, reason: reason);
            }
            continue;
          }
          final ltr = direction == TextDirection.ltr;
          final inRow = primaryLast ? rects.reversed.toList() : rects;
          final fromLeft = ltr ? inRow : inRow.reversed.toList();
          for (var i = 1; i < fromLeft.length; i++) {
            expect(
              fromLeft[i].left,
              moreOrLessEquals(fromLeft[i - 1].right + _gap),
              reason: reason,
            );
            expect(fromLeft[i].top, box.top, reason: reason);
          }
          final left = fromLeft.first.left - box.left;
          final right = box.right - fromLeft.last.right;
          final (start, end) = ltr ? (left, right) : (right, left);
          switch (flow) {
            case ModalActionsFlow.start:
              expect(start, moreOrLessEquals(0), reason: reason);
              expect(end, greaterThan(1), reason: reason);
            case ModalActionsFlow.end:
              expect(end, moreOrLessEquals(0), reason: reason);
              expect(start, greaterThan(1), reason: reason);
            case ModalActionsFlow.center:
              expect(start, moreOrLessEquals(end), reason: reason);
              expect(start, greaterThan(1), reason: reason);
            case ModalActionsFlow.fill:
              expect(start, moreOrLessEquals(0), reason: reason);
              expect(end, moreOrLessEquals(0), reason: reason);
            case ModalActionsFlow.stack:
          }
        }
      }
    }
  });

  testWidgets('shares the width evenly in the fill flow', (tester) async {
    const labels = ['A', 'B', 'C'];
    await _pump(
      tester,
      _row(ModalActionsFlow.fill, labels: labels),
      width: 420,
    );

    for (final label in labels) {
      final button = find.widgetWithText(StratumButton, label);
      final box = find
          .descendant(of: button, matching: find.byType(DecoratedBox))
          .first;
      const share = (420 - 2 * _gap) / 3;
      expect(tester.getSize(button).width, moreOrLessEquals(share));
      expect(tester.getSize(box).width, moreOrLessEquals(share));
    }
  });

  testWidgets('turns into a stack, primary first, when one row is too narrow', (
    tester,
  ) async {
    for (final textScale in [1.0, 2.0]) {
      for (final flow in [ModalActionsFlow.end, ModalActionsFlow.fill]) {
        Future<void> pumpAt(double width) => _pump(
          tester,
          _row(flow, primaryLast: true),
          width: width,
          textScale: textScale,
        );
        await _pump(
          tester,
          _row(ModalActionsFlow.start),
          width: 3000,
          textScale: textScale,
        );
        final widths = [for (final rect in _rects(tester)) rect.width];
        final widest = widths.reduce((a, b) => a > b ? a : b);
        final fitting = flow == ModalActionsFlow.fill
            ? 3 * widest + 2 * _gap
            : widths.reduce((a, b) => a + b) + 2 * _gap;
        final reason = '$flow at $textScale';

        await pumpAt(fitting);
        expect(
          {for (final rect in _rects(tester)) rect.top},
          hasLength(1),
          reason: reason,
        );

        await pumpAt(fitting - 1);
        final rects = _rects(tester);
        expect(rects[0].top, lessThan(rects[1].top), reason: reason);
        expect(rects[1].top, lessThan(rects[2].top), reason: reason);
        for (final rect in rects) {
          expect(rect.width, moreOrLessEquals(fitting - 1), reason: reason);
        }
        expect(tester.takeException(), isNull, reason: reason);
      }
    }
  });

  testWidgets(
    'answers dry layout and intrinsic height with its laid-out size',
    (tester) async {
      for (final flow in ModalActionsFlow.values) {
        for (final width in [1500.0, 200.0]) {
          await _pump(tester, _row(flow), width: width);
          final box = tester.renderObject<RenderBox>(
            find.byType(ModalActionRow),
          );
          final reason = '$flow at $width';

          expect(box.getDryLayout(box.constraints), box.size, reason: reason);
          expect(
            box.getMinIntrinsicHeight(box.size.width),
            box.size.height,
            reason: reason,
          );
          expect(
            box.getMaxIntrinsicHeight(box.size.width),
            box.size.height,
            reason: reason,
          );
        }
      }
    },
  );
}
