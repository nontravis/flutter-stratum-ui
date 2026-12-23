import 'package:flutter/gestures.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/pin_input/stratum_pin_input_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input_cells.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _custom = Color(0xFF123456);
const _reference = 'ABCD';
const _error = 'Incorrect code';
const _referenceLine = 'Reference: ABCD';

/// A focused field with one digit typed, an error, and a reference, so every
/// colored part is on screen.
Future<void> _pump(
  WidgetTester tester, {
  StratumPinInputCustomStyle? customStyle,
  bool secure = false,
  bool disabled = false,
  String? errorText = _error,
}) async {
  await tester.pumpWidget(const SizedBox.shrink());
  final controller = TextEditingController(text: '1');
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    themedHost(
      SizedBox(
        width: 400,
        child: StratumPinInput(
          semanticLabel: 'Code',
          controller: controller,
          secure: secure,
          autofocus: true,
          disabled: disabled,
          errorText: errorText,
          reference: _reference,
          customStyle: customStyle,
        ),
      ),
    ),
  );
  // Settling would never end the caret's blink.
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Finder _inCells(Finder matching) =>
    find.descendant(of: find.byType(PinInputCells), matching: matching);

/// The fill and border the cell at [index] paints.
({Color fill, Color border}) _box(WidgetTester tester, [int index = 0]) {
  late Color fill;
  late Color border;
  expect(
    tester.renderObject(_inCells(find.byType(ContainerLayout)).at(index)),
    paints..everything((method, arguments) {
      if (method == #drawRRect) fill = (arguments[1] as Paint).color;
      if (method == #drawDRRect) border = (arguments[2] as Paint).color;
      return true;
    }),
  );
  return (fill: fill, border: border);
}

/// The color of every part a custom style can set.
Map<String, Color> _colors(WidgetTester tester) {
  final box = _box(tester);
  return {
    'background': box.fill,
    'borderColor': box.border,
    'digitColor': tester.widget<Text>(_inCells(find.text('1'))).style!.color!,
    'caretColor': tester
        .widget<ColoredBox>(_inCells(find.byType(ColoredBox)))
        .color,
    'errorTextColor': tester.widget<Text>(find.text(_error)).style!.color!,
    'referenceTextColor': tester
        .widget<Text>(find.text(_referenceLine))
        .style!
        .color!,
  };
}

void main() {
  const fields = {
    'background': StratumPinInputCustomStyle(background: _custom),
    'borderColor': StratumPinInputCustomStyle(borderColor: _custom),
    'digitColor': StratumPinInputCustomStyle(digitColor: _custom),
    'caretColor': StratumPinInputCustomStyle(caretColor: _custom),
    'errorTextColor': StratumPinInputCustomStyle(errorTextColor: _custom),
    'referenceTextColor': StratumPinInputCustomStyle(
      referenceTextColor: _custom,
    ),
  };
  for (final MapEntry(key: field, value: style) in fields.entries) {
    testWidgets('custom style: $field shows and the rest keep the theme', (
      tester,
    ) async {
      await _pump(tester);
      final themed = _colors(tester);

      await _pump(tester, customStyle: style);
      final colors = _colors(tester);

      for (final MapEntry(key: part, value: color) in colors.entries) {
        expect(
          color,
          isSameColorAs(part == field ? _custom : themed[part]!),
          reason: part,
        );
      }
    });
  }

  testWidgets('custom style: digitColor colors the secure dot', (tester) async {
    await _pump(
      tester,
      secure: true,
      customStyle: const StratumPinInputCustomStyle(digitColor: _custom),
    );

    expect(tester.widget<Text>(find.text('\u2022')).style!.color, _custom);
  });

  testWidgets('a disabled field keeps its custom colors and fades once', (
    tester,
  ) async {
    const style = StratumPinInputCustomStyle(
      background: _custom,
      borderColor: _custom,
      digitColor: _custom,
      errorTextColor: _custom,
      referenceTextColor: _custom,
    );
    await _pump(tester, customStyle: style, disabled: true);

    final box = _box(tester);
    for (final color in [
      box.fill,
      box.border,
      tester.widget<Text>(_inCells(find.text('1'))).style!.color!,
      tester.widget<Text>(find.text(_error)).style!.color!,
      tester.widget<Text>(find.text(_referenceLine)).style!.color!,
    ]) {
      expect(color, isSameColorAs(_custom));
    }
    expect(
      find.byWidgetPredicate(
        (widget) => widget is AnimatedOpacity && widget.opacity < 1,
      ),
      findsOneWidget,
    );
  });

  testWidgets('a custom border and fill hold on hover, on focus, and with an '
      'error', (tester) async {
    const fill = Color(0xFF654321);
    const style = StratumPinInputCustomStyle(
      borderColor: _custom,
      background: fill,
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);

    for (final errorText in [null, _error]) {
      // The first cell is at rest, the second holds the caret.
      await _pump(tester, customStyle: style, errorText: errorText);
      for (final isHovered in [false, true]) {
        await mouse.moveTo(
          isHovered
              ? tester.getCenter(find.byType(PinInputCells))
              : Offset.zero,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        for (final index in [0, 1]) {
          final box = _box(tester, index);
          final row = 'cell $index, hovered: $isHovered, error: $errorText';
          expect(box.fill, isSameColorAs(fill), reason: row);
          expect(box.border, isSameColorAs(_custom), reason: row);
        }
      }
    }
  });
}
