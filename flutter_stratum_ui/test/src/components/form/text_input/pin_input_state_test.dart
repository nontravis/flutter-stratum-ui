import 'package:flutter/foundation.dart' show precisionErrorTolerance;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/pin_input_cells.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _dot = '•';
const _wideParent = 600.0;
const _blink = Duration(milliseconds: 500);

({TextEditingController controller, FocusNode focusNode}) _handles([
  String code = '',
]) {
  final controller = TextEditingController(text: code);
  final focusNode = FocusNode();
  addTearDown(controller.dispose);
  addTearDown(focusNode.dispose);
  return (controller: controller, focusNode: focusNode);
}

StratumPinInput _field(
  ({TextEditingController controller, FocusNode focusNode}) handles, {
  String? errorText,
  bool secure = false,
}) => StratumPinInput(
  semanticLabel: 'Verification code',
  controller: handles.controller,
  focusNode: handles.focusNode,
  secure: secure,
  errorText: errorText,
);

/// The field under the app's editing and Tab keys, after a focus stop, with
/// the media settings of [data] where given.
Widget _host(Widget child, {MediaQueryData? data, FocusNode? before}) {
  Widget field = SizedBox(
    width: _wideParent,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (before != null)
          Focus(focusNode: before, child: const SizedBox.square()),
        child,
      ],
    ),
  );
  if (data != null) field = MediaQuery(data: data, child: field);
  return DefaultTextEditingShortcuts(
    child: Shortcuts(
      shortcuts: WidgetsApp.defaultShortcuts,
      child: Actions(
        actions: WidgetsApp.defaultActions,
        child: FocusScope(
          autofocus: true,
          child: themedHost(TapRegionSurface(child: field)),
        ),
      ),
    ),
  );
}

Finder get _row => find.byType(PinInputCells);

Finder get _cells =>
    find.descendant(of: _row, matching: find.byType(ContainerLayout));

Finder get _caret =>
    find.descendant(of: _row, matching: find.byType(ColoredBox));

/// The stroke of the ring around each cell, left to right; a hidden ring has
/// an alpha of 0.
List<BorderSide> _rings(WidgetTester tester) => [
  for (var index = 0; index < 6; index++)
    ((tester
                        .widget<DecoratedBox>(
                          find
                              .descendant(
                                of: find
                                    .descendant(
                                      of: _row,
                                      matching: find.byType(StratumFocusBorder),
                                    )
                                    .at(index),
                                matching: find.byType(DecoratedBox),
                              )
                              .first,
                        )
                        .decoration
                    as ShapeDecoration)
                .shape
            as RoundedRectangleBorder)
        .side,
];

/// The cells that show a ring.
List<int> _ringed(WidgetTester tester) => [
  for (final (index, side) in _rings(tester).indexed)
    if (side.color.a > 0) index,
];

/// The colors cell [index] paints.
List<Color> _painted(WidgetTester tester, int index) {
  final colors = <Color>[];
  expect(
    tester.renderObject(_cells.at(index)),
    paints..everything((method, arguments) {
      colors.addAll(arguments.whereType<Paint>().map((paint) => paint.color));
      return true;
    }),
  );
  return colors;
}

/// The index of the cell that holds the caret.
int _caretCell(WidgetTester tester) {
  final center = tester.getCenter(_caret);
  return [
    for (var index = 0; index < 6; index++) tester.getRect(_cells.at(index)),
  ].indexWhere((cell) => cell.contains(center));
}

StratumTheme _tokens(WidgetTester tester) =>
    StratumTheme.of(tester.element(_row));

Future<void> _focus(WidgetTester tester) async {
  await tester.tapAt(tester.getCenter(_cells.first));
  await tester.pumpAndSettle();
}

Future<TestGesture> _mouse(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(mouse.removePointer);
  await mouse.addPointer(location: Offset.zero);
  return mouse;
}

void main() {
  testWidgets('keyboard and focus: Tab marks only the next cell to fill with a '
      'ring and a caret', (tester) async {
    final handles = _handles('12');
    final before = FocusNode();
    addTearDown(before.dispose);
    await tester.pumpWidget(_host(_field(handles), before: before));
    before.requestFocus();
    await tester.pump();
    expect(_ringed(tester), isEmpty);
    expect(_caret, findsNothing);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();

    expect(_ringed(tester), [2]);
    expect(_rings(tester)[2].width, 2);
    expect(_caretCell(tester), 2);
    final border = _tokens(tester).color.border.defaults;
    expect(_painted(tester, 2), contains(isSameColorAs(border.active)));
    expect(_painted(tester, 3), contains(isSameColorAs(border.normal)));
    expect(_painted(tester, 3), isNot(contains(isSameColorAs(border.active))));
  });

  testWidgets('a click draws the same', (tester) async {
    await tester.pumpWidget(_host(_field(_handles('12'))));

    await tester.tapAt(tester.getCenter(_cells.at(5)));
    await tester.pumpAndSettle();

    expect(_ringed(tester), [2]);
    expect(_caretCell(tester), 2);
  });

  testWidgets('a tap on a gap marks the first empty cell too', (tester) async {
    final handles = _handles('1');
    await tester.pumpWidget(_host(_field(handles)));

    final left = tester.getRect(_cells.at(3));
    await tester.tapAt(left.centerRight + const Offset(6, 0));
    await tester.pumpAndSettle();

    expect(handles.focusNode.hasFocus, isTrue);
    expect(_caretCell(tester), 1);
  });

  testWidgets('a full field keeps them on its final cell, the caret past the '
      'digit', (tester) async {
    await tester.pumpWidget(_host(_field(_handles('123456'))));
    final digit = find.descendant(of: _row, matching: find.text('6'));
    final before = tester.getRect(digit);

    await _focus(tester);

    expect(_ringed(tester), [5]);
    expect(tester.getRect(digit), before);
    expect(tester.getRect(_caret).left, moreOrLessEquals(before.right + 1));
    expect(_caretCell(tester), 5);
  });

  testWidgets('a caret in an empty cell sits at its center', (tester) async {
    await tester.pumpWidget(_host(_field(_handles())));
    await _focus(tester);

    expect(
      tester.getCenter(_caret),
      offsetMoreOrLessEquals(tester.getCenter(_cells.first)),
    );
  });

  testWidgets('the focused and the negative cell both take the ring', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(_field(_handles('12'), errorText: 'Wrong code')),
    );
    await _focus(tester);

    expect(_ringed(tester), [2]);
    final negative = _tokens(tester).color.border.color.negative;
    expect(_painted(tester, 2), contains(isSameColorAs(negative)));
  });

  testWidgets(
    'the caret is 2 by 28, on Apple platforms too, and only its height grows '
    'with the text',
    (tester) async {
      for (final scale in [1.0, 2.0]) {
        for (final code in ['', '123456']) {
          await tester.pumpWidget(
            _host(
              _field(_handles(code)),
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            ),
          );
          await _focus(tester);

          expect(
            tester.getSize(_caret),
            Size(2, 28 * scale),
            reason: '$scale "$code"',
          );
          await tester.pumpWidget(const SizedBox());
        }
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );

  testWidgets('the caret of a full narrow field keeps clear of the digit, '
      'inside its cell, at each text scale', (tester) async {
    for (final scale in [1.0, 2.0, 3.0]) {
      await tester.pumpWidget(
        _host(
          SizedBox(
            width: 320,
            child: StratumPinInput(
              semanticLabel: 'Verification code',
              length: 8,
              secure: false,
              controller: _handles('12345678').controller,
            ),
          ),
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        ),
      );
      await _focus(tester);

      final digit = tester.getRect(
        find.descendant(of: _row, matching: find.text('8')),
      );
      final caret = tester.getRect(_caret);
      expect(
        caret.left - digit.right,
        greaterThanOrEqualTo(1 - precisionErrorTolerance),
        reason: '$scale',
      );
      expect(
        caret.right,
        lessThanOrEqualTo(
          tester.getRect(_cells.at(7)).right + precisionErrorTolerance,
        ),
        reason: '$scale',
      );
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('the caret blinks and shows at once after an edit', (
    tester,
  ) async {
    final handles = _handles('123456');
    await tester.pumpWidget(_host(_field(handles)));
    await _focus(tester);
    expect(_caret, findsOneWidget);

    await tester.pump(_blink);
    expect(_caret, findsNothing);
    await tester.pump(_blink);
    expect(_caret, findsOneWidget);
    await tester.pump(_blink);
    expect(_caret, findsNothing);

    // Backspace from a full field leaves the caret in the same cell.
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(handles.controller.text, '12345');
    expect(_caret, findsOneWidget);
    await tester.pump(_blink - const Duration(milliseconds: 1));
    expect(_caret, findsOneWidget);

    // A full code over a full code keeps the caret's element, so only its
    // restart can show it in the hidden half.
    handles.controller.text = '123456';
    await tester.pump();
    await tester.pump(_blink);
    expect(_caret, findsNothing);
    handles.controller.text = '654321';
    await tester.pump();
    expect(_caret, findsOneWidget);
  });

  testWidgets('an idle focused field schedules no frame between blinks, and '
      'none once blurred', (tester) async {
    final handles = _handles('12');
    await tester.pumpWidget(_host(_field(handles)));
    await _focus(tester);

    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.binding.hasScheduledFrame, isFalse);

    handles.focusNode.unfocus();
    await tester.pumpAndSettle();
    expect(_caret, findsNothing);
    await tester.pump(_blink * 3);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('hover draws the hover border on every cell', (tester) async {
    await tester.pumpWidget(_host(_field(_handles('12'))));
    final border = _tokens(tester).color.border.defaults;
    final mouse = await _mouse(tester);

    await mouse.moveTo(tester.getRect(_row).centerLeft + const Offset(4, 0));
    await tester.pumpAndSettle();

    for (var index = 0; index < 6; index++) {
      expect(_painted(tester, index), contains(isSameColorAs(border.hover)));
    }
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(_painted(tester, 0), contains(isSameColorAs(border.normal)));
  });

  testWidgets('mouse cursor: the text cursor over the cells, the gaps, and the '
      'space beside them', (tester) async {
    await tester.pumpWidget(_host(_field(_handles())));
    final mouse = await _mouse(tester);
    final row = tester.getRect(_row);

    for (final at in [
      tester.getCenter(_cells.first),
      tester.getRect(_cells.first).centerRight + const Offset(6, 0),
      row.centerLeft + const Offset(4, 0),
    ]) {
      await mouse.moveTo(at);
      await tester.pump();

      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.text,
        reason: '$at',
      );
    }
  });

  testWidgets('a state change runs the fast level on the sine curve', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_field(_handles())));
    final border = _tokens(tester).color.border.defaults;
    final duration = _tokens(tester).animation.fast.duration!;
    expect(duration, greaterThan(Duration.zero));
    final at = Curves.easeInOutSine.transform(0.25);
    final mouse = await _mouse(tester);

    await mouse.moveTo(tester.getCenter(_cells.at(3)));
    await tester.pump();
    await tester.pump(duration * 0.25);
    expect(
      _painted(tester, 3),
      contains(isSameColorAs(Color.lerp(border.normal, border.hover, at)!)),
    );
    await tester.pump(duration * 0.75);
    expect(_painted(tester, 3), contains(isSameColorAs(border.hover)));

    await tester.tapAt(tester.getCenter(_cells.first));
    await tester.pump();
    await tester.pump(duration * 0.25);
    final midway = _rings(tester).first.color.a;
    await tester.pumpAndSettle();
    expect(
      midway / _rings(tester).first.color.a,
      moreOrLessEquals(at, epsilon: 0.01),
    );
  });

  testWidgets(
    'reduced motion: the ring and colors jump and the caret stays on',
    (tester) async {
      for (final platform in [false, true]) {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        await tester.pumpWidget(
          _host(
            _field(_handles()),
            data: platform
                ? null
                : const MediaQueryData(disableAnimations: true),
          ),
        );
        final active = _tokens(tester).color.border.defaults.active;

        await tester.tapAt(tester.getCenter(_cells.first));
        await tester.pump();

        expect(
          _rings(tester).first.color,
          isSameColorAs(_tokens(tester).focus.insideColor),
          reason: 'platform: $platform',
        );
        expect(_painted(tester, 0), contains(isSameColorAs(active)));
        await tester.pump(_blink);
        expect(_caret, findsOneWidget, reason: 'platform: $platform');
        await tester.pump(_blink);
        expect(_caret, findsOneWidget, reason: 'platform: $platform');
        expect(tester.binding.hasScheduledFrame, isFalse);
        await tester.pumpWidget(const SizedBox());
      }
    },
  );

  testWidgets('a digit appears at once, and an error and an edit move nothing '
      'and send no haptic', (tester) async {
    final haptics = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method.startsWith('HapticFeedback')) haptics.add(call.method);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    final handles = _handles('1');
    await tester.pumpWidget(_host(_field(handles, secure: true)));
    await _focus(tester);
    List<Rect> rects() => [
      for (var index = 0; index < 6; index++) tester.getRect(_cells.at(index)),
    ];
    final before = rects();

    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: '12',
        selection: TextSelection.collapsed(offset: 2),
      ),
    );
    await tester.pump();
    expect(
      find.descendant(of: _row, matching: find.text(_dot)),
      findsNWidgets(2),
    );

    await tester.pumpWidget(
      _host(_field(handles, secure: true, errorText: 'Wrong code')),
    );
    await tester.pump(const Duration(milliseconds: 40));
    expect(rects(), before);
    await tester.pumpAndSettle();
    expect(rects(), before);
    expect(haptics, isEmpty);
  });

  testWidgets('color-only meaning: focus shows a ring and a caret, an error '
      'its text, a digit its glyph', (tester) async {
    await tester.pumpWidget(
      _host(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          highContrast: StratumHighContrastMode.on,
          child: _field(_handles('12'), errorText: 'Wrong code'),
        ),
      ),
    );
    await _focus(tester);

    expect(_ringed(tester), [2]);
    expect(_caret, findsOneWidget);
    expect(find.text('Wrong code'), findsOneWidget);
    expect(find.descendant(of: _row, matching: find.text('1')), findsOneWidget);
  });
}
