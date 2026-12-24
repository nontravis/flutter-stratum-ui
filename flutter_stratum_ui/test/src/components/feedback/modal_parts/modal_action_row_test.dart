import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/feedback/modal_parts/modal_action_row.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _gap = 12.0;
const _stackGap = 6.0;
const _labels = ['Delete everything', 'Cancel', 'Help'];
const _fieldMinWidth = 200.0;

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

ModalActionRow _fieldRow({
  ModalActionsFlow flow = ModalActionsFlow.start,
  StratumTextInput field = const StratumTextInput(),
}) => ModalActionRow.maybe(
  field: field,
  primary: _button(_labels[0]),
  secondary: _button(_labels[1]),
  tertiary: _button(_labels[2]),
  flow: flow,
  primaryLast: true,
  gap: _gap,
  stackGap: _stackGap,
)!;

Finder get _field => find.byType(StratumTextInput);
Finder get _primary => find.widgetWithText(StratumButton, _labels[0]);

/// The drawn box of the field, without its label and message.
Finder get _fieldBox =>
    find.descendant(of: _field, matching: find.byType(StratumFocusBorder));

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

  testWidgets('draws the field beside the primary button and drops the other '
      'buttons', (tester) async {
    const width = 600.0;
    for (final direction in TextDirection.values) {
      for (final flow in ModalActionsFlow.values) {
        if (flow == ModalActionsFlow.stack) continue;
        final reason = '$direction $flow';
        await _pump(
          tester,
          _fieldRow(flow: flow),
          width: width,
          direction: direction,
        );

        final field = tester.getRect(_field);
        final button = tester.getRect(_primary);
        expect(find.text(_labels[1]), findsNothing, reason: reason);
        expect(find.text(_labels[2]), findsNothing, reason: reason);
        expect(
          field.width,
          moreOrLessEquals(width - _gap - button.width),
          reason: reason,
        );
        expect(
          direction == TextDirection.ltr
              ? button.left - field.right
              : field.left - button.right,
          moreOrLessEquals(_gap),
          reason: reason,
        );
      }
    }
  });

  testWidgets('moves the button below the field when the two do not fit or are '
      'stacked', (tester) async {
    await _pump(tester, _fieldRow(), width: 600);
    final fitting = _fieldMinWidth + _gap + tester.getSize(_primary).width;

    await _pump(tester, _fieldRow(), width: fitting);
    expect(tester.getSize(_field).width, moreOrLessEquals(_fieldMinWidth));
    expect(
      tester.getRect(_primary).center.dy,
      tester.getRect(_field).center.dy,
    );

    for (final (flow, width) in [
      (ModalActionsFlow.start, fitting - 1),
      (ModalActionsFlow.stack, 600.0),
    ]) {
      await _pump(tester, _fieldRow(flow: flow), width: width);
      final field = tester.getRect(_field);
      final button = tester.getRect(_primary);
      expect(button.top, field.bottom + _stackGap, reason: '$flow');
      expect(field.width, width, reason: '$flow');
      expect(button.width, width, reason: '$flow');
    }
  });

  testWidgets("aligns the button with the field's box when the field shows a "
      'label and an error', (tester) async {
    const fields = [
      StratumTextInput(label: 'Email', errorText: 'Enter an address'),
      StratumTextInput(label: 'Email'),
      StratumTextInput(helperText: 'We never share it'),
      // A box shorter than the button.
      StratumTextInput(size: WidgetSize.small),
    ];
    for (final textScale in [1.0, 2.0]) {
      for (final (index, field) in fields.indexed) {
        final reason = 'field $index at $textScale';
        await _pump(
          tester,
          _fieldRow(field: field),
          // Wide enough for one row at twice the text size.
          width: 1200,
          textScale: textScale,
        );

        expect(
          tester.getRect(_primary).center.dy,
          moreOrLessEquals(tester.getRect(_fieldBox).center.dy),
          reason: reason,
        );
        final row = tester.getRect(find.byType(ModalActionRow));
        for (final part in [_field, _primary]) {
          final rect = tester.getRect(part);
          expect(rect.top, greaterThanOrEqualTo(row.top), reason: reason);
          expect(rect.bottom, lessThanOrEqualTo(row.bottom), reason: reason);
        }
      }
    }
  });

  testWidgets('keeps the typed text when the row stacks', (tester) async {
    await _pump(tester, _fieldRow(), width: 600);
    await tester.enterText(find.byType(EditableText), 'me@example.com');
    final state = tester.state(_field);

    await _pump(tester, _fieldRow(), width: 250);
    expect(
      tester.getRect(_primary).top,
      greaterThan(tester.getRect(_field).top),
    );
    expect(tester.state(_field), same(state));
    expect(find.text('me@example.com'), findsOneWidget);
  });

  testWidgets('answers dry layout with its laid-out size around a field', (
    tester,
  ) async {
    for (final width in [600.0, 250.0]) {
      await _pump(
        tester,
        _fieldRow(
          field: const StratumTextInput(
            label: 'Email',
            errorText: 'Enter an address',
          ),
        ),
        width: width,
      );
      final box = tester.renderObject<RenderBox>(find.byType(ModalActionRow));

      expect(box.getDryLayout(box.constraints), box.size, reason: '$width');
      expect(
        box.getMaxIntrinsicHeight(box.size.width),
        box.size.height,
        reason: '$width',
      );
    }
  });

  testWidgets(
    "aligns the button with a narrowed field's box when its label and "
    'error wrap',
    (tester) async {
      const sentence =
          'Enter the address your company gave you, the one that ends with its '
          'own domain name';
      const fields = [
        StratumTextInput(customWidth: 200, errorText: sentence),
        StratumTextInput(customWidth: 200, label: sentence),
        StratumTextInput(
          customWidth: 200,
          label: sentence,
          errorText: 'Required',
        ),
      ];
      for (final textScale in [1.0, 2.0]) {
        for (final (index, field) in fields.indexed) {
          final reason = 'field $index at $textScale';
          await _pump(
            tester,
            _fieldRow(field: field),
            width: 1200,
            textScale: textScale,
          );

          expect(
            tester.getRect(_primary).center.dy,
            moreOrLessEquals(tester.getRect(_fieldBox).center.dy),
            reason: reason,
          );
          final box = tester.renderObject<RenderBox>(
            find.byType(ModalActionRow),
          );
          expect(box.getDryLayout(box.constraints), box.size, reason: reason);
        }
      }
    },
  );

  testWidgets('answers intrinsic widths and the dry baseline around a field', (
    tester,
  ) async {
    for (final flow in [ModalActionsFlow.start, ModalActionsFlow.stack]) {
      await _pump(
        tester,
        _fieldRow(
          flow: flow,
          field: const StratumTextInput(label: 'Email'),
        ),
        width: 600,
      );
      final box = tester.renderObject<RenderBox>(find.byType(ModalActionRow));
      final children = [
        tester.renderObject<RenderBox>(_field),
        tester.renderObject<RenderBox>(_primary),
      ];
      final button = children.last;
      final stacks = flow == ModalActionsFlow.stack;

      expect(
        box.getMinIntrinsicWidth(double.infinity),
        math.max(_fieldMinWidth, button.getMinIntrinsicWidth(double.infinity)),
        reason: '$flow',
      );
      final buttonWidth = button.getMaxIntrinsicWidth(double.infinity);
      expect(
        box.getMaxIntrinsicWidth(double.infinity),
        stacks
            ? math.max(_fieldMinWidth, buttonWidth)
            : _fieldMinWidth + _gap + buttonWidth,
        reason: '$flow',
      );
      final rowTop = box.localToGlobal(Offset.zero).dy;
      final highest = [
        for (final child in children)
          child.localToGlobal(Offset.zero).dy -
              rowTop +
              child.getDryBaseline(child.constraints, TextBaseline.alphabetic)!,
      ].reduce(math.min);
      expect(
        box.getDryBaseline(box.constraints, TextBaseline.alphabetic),
        moreOrLessEquals(highest),
        reason: '$flow',
      );
    }
  });
}
