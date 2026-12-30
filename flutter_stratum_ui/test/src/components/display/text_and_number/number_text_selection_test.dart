import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/number_text/stratum_number_sign.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/popover_trigger.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/number_text.dart';
import 'package:flutter_stratum_ui/src/components/display/text_and_number/rolling_number.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/rich_tooltip_container.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip_container.dart';
import 'package:flutter_stratum_ui/src/themes/constant/font_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _minus = '\u2212';

/// Well inside a roll, which takes the normal duration.
const _midRoll = Duration(milliseconds: 60);

/// What the platform clipboard holds.
String? _clipboard;

Finder get _subject => find.byType(StratumNumberText);
Finder get _area => find.byType(SelectionArea);
Finder get _rollingDigits => find.byType(RollingDigit);

/// [child] in an app, which owns the copy shortcut of the platform.
Widget _app(Widget child, {TextDirection textDirection = TextDirection.ltr}) =>
    MaterialApp(home: themedHost(child, textDirection: textDirection));

/// [child] after a word, in the selection area of a page.
Widget _page(Widget child) => _app(
  SelectionArea(
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [const Text('To:'), child],
    ),
  ),
);

/// Brings a mouse to [at], as a person does before a press.
Future<TestGesture> _hover(WidgetTester tester, Offset at) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: at);
  // The area comes in one frame and takes in the line in the next two.
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 1));
  }
  return mouse;
}

/// Drags a mouse over [over], from its left edge to [past] its right one.
Future<void> _drag(WidgetTester tester, Finder over, {double past = -1}) async {
  final rect = tester.getRect(over);
  final start = rect.centerLeft + const Offset(1, 0);
  final mouse = await _hover(tester, start);
  await mouse.down(start);
  await tester.pump();
  await mouse.moveTo(rect.centerRight + Offset(past, 0));
  await tester.pump();
  await mouse.up();
  await mouse.removePointer();
  await tester.pump();
}

/// Clicks the number with a mouse that shows up only with the press.
Future<void> _tapByMouse(WidgetTester tester) async {
  final mouse = await tester.startGesture(
    tester.getCenter(_subject),
    kind: PointerDeviceKind.mouse,
  );
  await mouse.up();
  await mouse.removePointer();
}

/// Clicks the middle of the number [count] times and holds the last press.
Future<TestGesture> _click(WidgetTester tester, int count) async {
  final center = tester.getCenter(_subject);
  final mouse = await _hover(tester, center);
  await mouse.down(center);
  for (var i = 1; i < count; i++) {
    await mouse.up();
    await tester.pump(const Duration(milliseconds: 50));
    await mouse.down(tester.getCenter(_subject));
  }
  await tester.pump();
  return mouse;
}

/// Holds a finger on [at] until a long press had time to open what it opens.
Future<TestGesture> _hold(WidgetTester tester, Offset at) async {
  final touch = await tester.startGesture(at);
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 300));
  return touch;
}

/// Presses the copy shortcut of the platform and returns the clipboard.
Future<String?> _copy(WidgetTester tester) async {
  final modifier = switch (defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.macOS => LogicalKeyboardKey.metaLeft,
    _ => LogicalKeyboardKey.controlLeft,
  };
  await tester.sendKeyDownEvent(modifier);
  await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
  await tester.sendKeyUpEvent(modifier);
  await tester.pump();
  return _clipboard;
}

/// Rests a mouse on the number until its tooltip had time to open.
Future<TestGesture> _rest(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(tester.getCenter(_subject));
  await tester.pump();
  await tester.pump(const Duration(seconds: 2));
  return mouse;
}

/// Pumps the frames the app itself asks for, and no more.
Future<void> _pumpAsked(WidgetTester tester) async {
  while (tester.binding.hasScheduledFrame) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

/// Lets the timers of a press and of a tooltip end.
Future<void> _leave(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

/// Reports once that it was opened.
class _PressReport extends StatefulWidget {
  const new(this.onPress);

  final VoidCallback onPress;

  @override
  State<_PressReport> createState() => _PressReportState();
}

class _PressReportState extends State<_PressReport> {
  @override
  void initState() {
    super.initState();
    widget.onPress();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.square(dimension: 8);
}

void main() {
  setUp(() {
    _clipboard = null;
    TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          switch (call.method) {
            case 'Clipboard.setData':
              final data = call.arguments as Map<Object?, Object?>;
              _clipboard = data['text'] as String?;
            case 'Clipboard.getData':
              return {'text': _clipboard};
            case 'Clipboard.hasStrings':
              return {'value': _clipboard != null};
          }
          return null;
        });
  });
  tearDown(
    () => TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null),
  );

  group('a mouse drag and the copy shortcut take the text shown:', () {
    for (final (name, number, copied) in [
      (
        'a value with every part',
        const StratumNumberText(
          -1234.5,
          prefix: r'$',
          suffix: 'USD',
          showSuffixSpace: true,
          isApproximate: true,
        ),
        '~$_minus\$1,234.50 USD',
      ),
      (
        'a written number',
        const StratumNumberText.formatted(
          number: '10,000',
          decimal: '.25',
          sign: StratumNumberSign.plus,
        ),
        '+10,000.25',
      ),
      (
        'a range',
        const StratumNumberText.range(
          10,
          20,
          decimals: 0,
          suffix: 'USD',
          showSuffixSpace: true,
        ),
        '10 USD - 20 USD',
      ),
      (
        'a compact number',
        const StratumNumberText(1234567, isCompact: true),
        '1.2M',
      ),
      (
        'a trend, whose arrow is no text',
        const StratumNumberText(-12.5, showTrend: true, suffix: '%'),
        '${_minus}12.50%',
      ),
      (
        'a hidden number, as its dots',
        const StratumNumberText(1234.5, isHidden: true, prefix: r'$'),
        r'$••••',
      ),
      ('a missing value, as its dashes', const StratumNumberText(null), '--'),
    ]) {
      testWidgets(
        name,
        (tester) async {
          await tester.pumpWidget(_app(number));

          await _drag(tester, _subject);

          expect(await _copy(tester), copied);
          await _leave(tester);
        },
        variant: const TargetPlatformVariant({
          TargetPlatform.macOS,
          TargetPlatform.windows,
        }),
      );
    }
  });

  testWidgets('a number whose option is off selects nothing and leaves a press '
      'to what holds it', (tester) async {
    var presses = 0;
    await tester.pumpWidget(
      _app(
        GestureDetector(
          onTap: () => presses++,
          child: const StratumNumberText(1234.5, isSelectable: false),
        ),
      ),
    );

    await _tapByMouse(tester);
    expect(presses, 1);

    await _drag(tester, _subject);
    expect(await _copy(tester), isNull);
    await _leave(tester);
  });

  testWidgets(
    'in a press handler of the app a number takes the click and leaves '
    'the touch',
    (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        _app(
          GestureDetector(
            onTap: () => presses++,
            child: const StratumNumberText(1234.5),
          ),
        ),
      );

      final mouse = await _click(tester, 1);
      await mouse.up();
      await tester.pump(const Duration(seconds: 1));
      expect(presses, 0);
      await tester.tap(_subject);

      expect(presses, 1);
      await _leave(tester);
    },
  );

  group('inside a Stratum control', () {
    var presses = 0;
    void press() => presses++;
    setUp(() => presses = 0);
    Widget row({required bool isDisabled}) => RowLayout(
      mainAxisSize: MainAxisSize.min,
      interaction: Interaction(onTap: press, disabled: isDisabled),
      children: const [StratumNumberText(1234.5)],
    );

    for (final (name, control) in [
      ('a pressable row', row(isDisabled: false)),
      (
        'a popover trigger',
        PopoverTrigger(
          triggerLabel: 'Rate',
          side: StratumOverlaySide.bottom,
          popoverBuilder: (_, _, _) => _PressReport(press),
          child: const StratumNumberText(1234.5),
        ),
      ),
      (
        'a pressable row around a tooltip container',
        RowLayout(
          mainAxisSize: MainAxisSize.min,
          interaction: Interaction(onTap: press),
          children: const [
            StratumSimpleTooltipContainer(
              triggerLabel: 'Price',
              text: 'Rate',
              child: StratumNumberText(1234.5),
            ),
          ],
        ),
      ),
      (
        'a pressable row around a box that only hears a hover',
        RowLayout(
          mainAxisSize: MainAxisSize.min,
          interaction: Interaction(onTap: press),
          children: [
            RowLayout(
              mainAxisSize: MainAxisSize.min,
              interaction: Interaction(onHover: (_) {}),
              children: const [StratumNumberText(1234.5)],
            ),
          ],
        ),
      ),
    ]) {
      for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
        testWidgets('a ${kind.name} press on the number reaches $name', (
          tester,
        ) async {
          await tester.pumpWidget(_app(control));
          await tester.pumpAndSettle();

          await tester.tap(_subject, kind: kind);
          await tester.pumpAndSettle();

          expect(presses, 1);
          expect(_area, findsNothing);
          await _leave(tester);
        });
      }
    }

    testWidgets('the number selects nothing and shows the cursor of the '
        'control', (tester) async {
      await tester.pumpWidget(_app(row(isDisabled: false)));
      final cursor = await cursorAt(tester, tester.getCenter(_subject));
      expect(cursor, enabledTapCursor);

      await _drag(tester, _subject);
      expect(await _copy(tester), isNull);
      await _leave(tester);
    });

    testWidgets('a disabled one keeps its cursor and the number selects '
        'nothing', (tester) async {
      await tester.pumpWidget(_app(row(isDisabled: true)));

      expect(
        await cursorAt(tester, tester.getCenter(_subject)),
        SystemMouseCursors.forbidden,
      );
      await _drag(tester, _subject);
      expect(await _copy(tester), isNull);
      expect(presses, 0);
      await _leave(tester);
    });

    for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
      testWidgets('a ${kind.name} press on the number opens its menu', (
        tester,
      ) async {
        await tester.pumpWidget(
          _app(
            const StratumPopupMenu(
              triggerLabel: 'Rate',
              items: [StratumMenuItem.action(label: 'Pay')],
              child: StratumNumberText(1234.5),
            ),
          ),
        );

        await tester.tap(_subject, kind: kind);
        await tester.pumpAndSettle();

        expect(find.text('Pay'), findsOneWidget);
        expect(_area, findsNothing);
        await _leave(tester);
      });
    }

    testWidgets('a number in a box that only hears a hover still selects', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          RowLayout(
            mainAxisSize: MainAxisSize.min,
            interaction: Interaction(onHover: (_) {}),
            children: const [StratumNumberText(1234.5)],
          ),
        ),
      );

      await _drag(tester, _subject);

      expect(await _copy(tester), '1,234.50');
      await _leave(tester);
    });

    testWidgets('a number in an overlay the control opened still selects', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          PopoverTrigger(
            triggerLabel: 'Rate',
            side: StratumOverlaySide.bottom,
            popoverBuilder: (_, _, _) => const StratumNumberText(1234.5),
            child: const SizedBox.square(dimension: 40),
          ),
        ),
      );
      await tester.tap(find.byType(PopoverTrigger));
      await tester.pumpAndSettle();

      await _drag(tester, _subject);

      expect(await _copy(tester), '1,234.50');
      await _leave(tester);
    });
  });

  Widget reorderable(ValueChanged<int> onMoved) => _app(
    ReorderableListViewLayout.builder(
      itemCount: 4,
      onReorderItem: (_, to) => onMoved(to),
      itemBuilder: (_, index) => StratumNumberText(
        1000 + index,
        key: ValueKey(index),
        fontSize: FontSize.s36,
      ),
    ),
  );

  testWidgets('a touch long press on a number drags its item of a list that '
      'moves by one', (tester) async {
    int? movedTo;
    await tester.pumpWidget(reorderable((to) => movedTo = to));
    await tester.pumpAndSettle();

    final rows = tester.getSize(_subject.first).height;
    final touch = await tester.startGesture(tester.getCenter(_subject.first));
    await tester.pump(const Duration(milliseconds: 700));
    await touch.moveBy(Offset(0, rows));
    await tester.pump(const Duration(milliseconds: 100));
    await touch.moveBy(Offset(0, rows * 1.2));
    await tester.pump(const Duration(milliseconds: 500));
    await touch.up();
    await tester.pumpAndSettle();

    expect(movedTo, isNotNull);
    expect(find.text('Copy'), findsNothing);
    await _leave(tester);
  });

  testWidgets('a mouse drag selects a number in an item of a list that a long '
      'press moves', (tester) async {
    int? movedTo;
    await tester.pumpWidget(reorderable((to) => movedTo = to));
    await tester.pumpAndSettle();

    await _drag(
      tester,
      find.descendant(of: _subject.first, matching: find.byType(RichText)),
    );

    expect(await _copy(tester), '1,000.00');
    expect(movedTo, isNull);
    await _leave(tester);
  });

  for (final (name, host) in <(String, Widget Function(Widget))>[
    (
      'simple',
      (child) => StratumSimpleTooltipContainer(
        triggerLabel: 'Price',
        text: 'Rate',
        child: child,
      ),
    ),
    (
      'rich',
      (child) => StratumRichTooltipContainer(
        triggerLabel: 'Price',
        tooltip: const StratumRichTooltip(title: 'Rate'),
        child: child,
      ),
    ),
  ]) {
    testWidgets('a touch long press on a number opens the $name tooltip around '
        'it', (tester) async {
      await tester.pumpWidget(_app(host(const StratumNumberText(1234.5))));

      final touch = await tester.startGesture(tester.getCenter(_subject));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Rate'), findsOneWidget);
      expect(find.text('Copy'), findsNothing);
      await touch.up();
      await _leave(tester);
    });

    testWidgets('a mouse drag selects a number in the $name tooltip '
        'container', (tester) async {
      await tester.pumpWidget(_app(host(const StratumNumberText(1234.5))));

      await _drag(tester, _subject);

      expect(await _copy(tester), '1,234.50');
      await _leave(tester);
    });
  }

  group('the selection area of a lone number', () {
    testWidgets('comes with the mouse, and the number asks for no frame of its '
        'own before', (tester) async {
      final shown = ValueNotifier(false);
      addTearDown(shown.dispose);
      await tester.pumpWidget(
        _app(
          ValueListenableBuilder(
            valueListenable: shown,
            builder: (_, isShown, _) =>
                isShown ? const StratumNumberText(1234.5) : const SizedBox(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      shown.value = true;
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
      expect(_area, findsNothing);

      await _hover(tester, tester.getCenter(_subject));

      expect(_area, findsOneWidget);
      await _leave(tester);
    });

    testWidgets('is there for the click after one that no hover came '
        'before', (tester) async {
      await tester.pumpWidget(_app(const StratumNumberText(1234.5)));
      await _tapByMouse(tester);
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));

      final mouse = await _click(tester, 2);
      await mouse.up();

      expect(await _copy(tester), '1,234.50');
      await _leave(tester);
    });

    testWidgets('moves nothing, keeps a roll going, and adds no node as it '
        'comes', (tester) async {
      final handle = tester.ensureSemantics();
      Widget number(num value) => _app(
        StratumNumberText(
          value,
          isRolling: true,
          suffix: 'BTC',
          showSuffixSpace: true,
        ),
      );
      List<Rect> rects() => [
        tester.getRect(_subject),
        tester.getRect(
          find.descendant(of: _subject, matching: find.byType(RichText)).first,
        ),
      ];
      double progress() =>
          tester.widget<RollingDigit>(_rollingDigits).roll.progress.value;
      int nodes() => find.semantics
          .byPredicate((node) => node.label.contains('BTC'))
          .evaluate()
          .length;
      await tester.pumpWidget(number(1));
      await tester.pumpWidget(number(2));
      await tester.pump(_midRoll);
      final reached = progress();
      final before = rects();
      expect(_area, findsNothing);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(_subject));
      await tester.pump();

      expect(_area, findsOneWidget);
      expect(progress(), reached);
      expect(rects(), before);
      expect(nodes(), 1);
      await tester.pump(_midRoll);
      expect(progress(), greaterThan(reached));
      handle.dispose();
      await mouse.removePointer();
      await _leave(tester);
    });
  });

  group('a list of numbers', () {
    Widget list(Axis axis) => _app(
      ListView(
        scrollDirection: axis,
        children: [
          for (var i = 0; i < 80; i++)
            StratumNumberText(1000 + i, fontSize: FontSize.s36),
        ],
      ),
    );
    double offset(WidgetTester tester) =>
        tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels;

    for (final axis in Axis.values) {
      testWidgets('scrolls by a touch that starts on one: ${axis.name}', (
        tester,
      ) async {
        await tester.pumpWidget(list(axis));

        await tester.drag(
          _subject.at(1),
          axis == Axis.vertical ? const Offset(0, -120) : const Offset(-120, 0),
        );
        await tester.pump();

        expect(offset(tester), greaterThan(60));
        await _leave(tester);
      }, variant: TargetPlatformVariant.mobile());
    }

    testWidgets('scrolls by the wheel over one and holds no Tab stop', (
      tester,
    ) async {
      await tester.pumpWidget(list(Axis.vertical));
      final wheel = TestPointer(1, PointerDeviceKind.mouse)
        ..hover(tester.getCenter(_subject.at(1)));
      await tester.sendEventToBinding(wheel.scroll(const Offset(0, 90)));
      await tester.pump();
      expect(offset(tester), 90);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context;
      expect(
        focused?.findAncestorWidgetOfExactType<StratumNumberText>(),
        isNull,
      );
      await _leave(tester);
    });
  });

  for (final (name, host) in <(String, Widget Function(Widget))>[
    ('no Material localizations', themedHost),
    (
      'no overlay',
      (child) => MaterialApp(
        builder: (_, _) => StratumThemeApplication(
          themes: StratumThemeSet(light: fakeTheme),
          themeMode: ThemeMode.light,
          child: Center(child: child),
        ),
      ),
    ),
  ]) {
    testWidgets('a number with $name above it draws and selects nothing', (
      tester,
    ) async {
      await tester.pumpWidget(host(const StratumNumberText(1234.5)));

      final mouse = await _hover(tester, tester.getCenter(_subject));
      await mouse.removePointer();
      final touch = await _hold(tester, tester.getCenter(_subject));
      await touch.up();
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(_subject, findsOneWidget);
      expect(_area, findsNothing);
      await _leave(tester);
    });
  }

  for (final (name, number, shown) in [
    (
      'a value',
      const StratumNumberText(
        -1234.5,
        prefix: r'$',
        suffix: 'USD',
        showSuffixSpace: true,
      ),
      '$_minus\$1,234.50 USD',
    ),
    (
      'a range',
      const StratumNumberText.range(10, 20, decimals: 0, prefix: r'$'),
      r'$10 - $20',
    ),
  ]) {
    testWidgets('pointer and drag: a touch long press selects $name whole, and '
        'the select tooltip copies it, once it shows in an idle app', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const SizedBox()));
      await tester.pumpAndSettle();
      await tester.pumpWidget(_app(number));

      await _pumpAsked(tester);
      await tester.longPress(_subject);
      await tester.pumpAndSettle();
      expect(find.byType(AdaptiveTextSelectionToolbar), findsNothing);
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();

      expect(_clipboard, shown);
      await _leave(tester);
    });

    for (final (clicks, count) in [('double', 2), ('triple', 3)]) {
      testWidgets('a $clicks click selects $name whole, and a drag from there '
          'keeps it', (tester) async {
        await tester.pumpWidget(_app(number));
        await tester.pumpAndSettle();

        final mouse = await _click(tester, count);
        expect(await _copy(tester), shown);

        _clipboard = null;
        await mouse.moveTo(
          tester.getRect(_subject).centerLeft + const Offset(4, 0),
        );
        await tester.pump();
        await mouse.up();
        await tester.pump();
        expect(await _copy(tester), shown);
        await _leave(tester);
      }, variant: TargetPlatformVariant.desktop());
    }
  }

  testWidgets(
    'a touch long press on a compact number opens the full number and '
    'selects nothing, and a double click selects it',
    (tester) async {
      await tester.pumpWidget(
        _app(const StratumNumberText(1234567, isCompact: true)),
      );
      await _pumpAsked(tester);

      final touch = await tester.startGesture(tester.getCenter(_subject));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(StratumSimpleTooltip), findsOneWidget);
      expect(find.text('Copy'), findsNothing);
      await touch.up();
      await tester.pump();
      expect(await _copy(tester), isNull);

      final mouse = await _click(tester, 2);
      await mouse.up();
      expect(await _copy(tester), '1.2M');
      await _leave(tester);
    },
  );

  for (final (name, number, copied) in [
    ('has nothing cut', const StratumNumberText(950, isCompact: true), null),
    (
      'is hidden',
      const StratumNumberText(1234567, isCompact: true, isHidden: true),
      '••••',
    ),
  ]) {
    testWidgets('a touch long press selects a compact number that $name', (
      tester,
    ) async {
      await tester.pumpWidget(_app(number));
      final shown = tester
          .widget<RichText>(
            find.descendant(of: _subject, matching: find.byType(RichText)),
          )
          .text
          .toPlainText();

      final touch = await _hold(tester, tester.getCenter(_subject));
      await touch.up();
      await tester.pump();

      expect(find.byType(StratumSimpleTooltip), findsNothing);
      expect(await _copy(tester), copied ?? shown);
      await _leave(tester);
    });
  }

  group("in a page's selection area a number", () {
    for (final isSelectable in [false, true]) {
      testWidgets('joins the selection and makes no area of its own: '
          'selectable $isSelectable', (tester) async {
        await tester.pumpWidget(
          _page(
            StratumNumberText(
              -1234.5,
              prefix: r'$',
              suffix: 'USD',
              showSuffixSpace: true,
              isSelectable: isSelectable,
            ),
          ),
        );
        expect(_area, findsOneWidget);

        await _drag(tester, find.byType(Row));

        expect(await _copy(tester), 'To:$_minus\$1,234.50 USD');
        await _leave(tester);
      });
    }

    testWidgets('keeps the word rule of the texts around it', (tester) async {
      await tester.pumpWidget(_page(const StratumNumberText(-1234.5)));
      await tester.pumpAndSettle();

      final mouse = await _click(tester, 2);
      await mouse.up();

      expect(await _copy(tester), '1,234.50');
      await _leave(tester);
    });

    testWidgets('gives its short form alone while its full form shows', (
      tester,
    ) async {
      await tester.pumpWidget(
        _page(const StratumNumberText(1234567, isCompact: true)),
      );
      final mouse = await _rest(tester);
      expect(find.byType(StratumSimpleTooltip), findsOneWidget);

      tester
          .state<SelectableRegionState>(find.byType(SelectableRegion))
          .selectAll();
      await tester.pump();
      Actions.invoke(
        tester.element(find.text('To:')),
        CopySelectionTextIntent.copy,
      );

      expect(_clipboard, 'To:1.2M');
      await mouse.removePointer();
      await _leave(tester);
    });
  });

  group('a copy while the digits move takes the new number whole:', () {
    for (final (name, host) in <(String, Widget Function(Widget))>[
      ('alone', _app),
      ("in a page's selection area", _page),
    ]) {
      testWidgets(name, (tester) async {
        Widget number(num value) =>
            host(StratumNumberText(value, isRolling: true));
        await tester.pumpWidget(number(1234.5));
        await tester.pumpWidget(number(1299.7));
        await tester.pump(_midRoll);
        expect(_rollingDigits, findsNWidgets(3));

        await _drag(tester, _subject);

        expect(_rollingDigits, findsNWidgets(3));
        expect(await _copy(tester), '1,299.70');
        await _leave(tester);
      });
    }

    for (final (name, before, isRolling, host)
        in <(String, num, bool, Widget Function(Widget))>[
          ('a shorter one', 999.5, true, _app),
          ('a shorter one, with no roll', 999.5, false, _app),
          ('a longer one', 1234567.8, true, _app),
          ("a shorter one in a page's selection area", 999.5, true, _page),
        ]) {
      testWidgets('selected before the change from $name', (tester) async {
        Widget number(num value) =>
            host(StratumNumberText(value, isRolling: isRolling));
        await tester.pumpWidget(number(before));
        await _drag(tester, _subject);
        await tester.pumpWidget(number(1299.7));
        await tester.pump();
        await tester.pump(_midRoll);
        expect(await _copy(tester), '1,299.70', reason: 'during');

        await tester.pumpAndSettle();
        expect(await _copy(tester), '1,299.70', reason: 'after');
        await _leave(tester);
      });
    }
  });

  testWidgets('a loading number has nothing to select', (tester) async {
    await tester.pumpWidget(
      _app(withCursorSentinel(const StratumNumberText(1234.5, loading: true))),
    );

    expect(await cursorAt(tester, tester.getCenter(_subject)), sentinelCursor);
    await _drag(tester, _subject);
    expect(await _copy(tester), isNull);
    await _leave(tester);
  });

  testWidgets('mouse cursor: a number that can be selected shows the text '
      'cursor, any other the arrow', (tester) async {
    const plain = StratumNumberText(1234.5);
    for (final (host, cursor) in [
      (
        _app(const StratumNumberText(1234.5, isSelectable: false)),
        SystemMouseCursors.basic,
      ),
      (_app(plain), SystemMouseCursors.text),
      (_page(plain), SystemMouseCursors.text),
    ]) {
      await tester.pumpWidget(host);
      expect(await cursorAt(tester, tester.getCenter(_subject)), cursor);
      await _leave(tester);
    }
  });

  testWidgets('mouse cursor: a moving digit that can be selected shows the '
      'text cursor', (tester) async {
    await tester.pumpWidget(_page(const StratumNumberText(1, isRolling: true)));
    await tester.pumpWidget(_page(const StratumNumberText(2, isRolling: true)));
    await tester.pump(_midRoll);

    expect(
      await cursorAt(tester, tester.getCenter(_rollingDigits)),
      SystemMouseCursors.text,
    );
    await _leave(tester);
  });

  testWidgets('keyboard and focus: a selectable number adds no Tab stop', (
    tester,
  ) async {
    final before = FocusNode();
    final after = FocusNode();
    addTearDown(before.dispose);
    addTearDown(after.dispose);
    await tester.pumpWidget(
      _app(
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Focus(
              focusNode: before,
              child: const SizedBox.square(dimension: 8),
            ),
            const StratumNumberText(1234.5),
            Focus(focusNode: after, child: const SizedBox.square(dimension: 8)),
          ],
        ),
      ),
    );
    await _hover(tester, tester.getCenter(_subject));
    expect(_area, findsOneWidget);
    before.requestFocus();
    await tester.pump();

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    expect(after.hasPrimaryFocus, isTrue);
    await _leave(tester);
  });

  testWidgets('screen reader: a selectable number is the same one node', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final heard = <String>[];
    for (final isSelectable in [false, true]) {
      await tester.pumpWidget(
        _app(
          StratumNumberText(
            1234567,
            isCompact: true,
            suffix: 'BTC',
            showSuffixSpace: true,
            isSelectable: isSelectable,
          ),
        ),
      );
      final node = find.semantics
          .byPredicate((node) => node.label.contains('1,234'))
          .evaluate()
          .single;
      expect(node.childrenCount, 0);
      final data = node.getSemanticsData();
      heard.add('${data.label} ${data.flagsCollection} ${data.actions}');
    }

    expect(heard.first, startsWith('1,234,567'));
    expect(heard.last, heard.first);
    handle.dispose();
    await _leave(tester);
  });

  group('right-to-left: a copy holds the parts in the order they show and no '
      'mark that is not seen', () {
    Widget number([num value = -1234.5]) =>
        StratumNumberText(value, suffix: 'د.إ', showSuffixSpace: true);

    testWidgets('alone, whole, also once its value changes', (tester) async {
      Widget host(num value) =>
          _app(number(value), textDirection: TextDirection.rtl);
      await tester.pumpWidget(host(-1234.5));
      // The right edge of a right-to-left unit is where it starts.
      await _drag(tester, _subject, past: 4);
      expect(await _copy(tester), '${_minus}1,234.50 د.إ');

      await tester.pumpWidget(host(-1234567.5));
      await _pumpAsked(tester);
      expect(await _copy(tester), '${_minus}1,234,567.50 د.إ');
      await _leave(tester);
    });

    testWidgets('alone, in part', (tester) async {
      await tester.pumpWidget(_app(number()));

      await _drag(tester, _subject, past: -tester.getSize(_subject).width / 2);

      expect(await _copy(tester), '${_minus}1,234');
      await _leave(tester);
    });

    testWidgets("in a page's selection area", (tester) async {
      await tester.pumpWidget(_page(number()));

      await _drag(tester, find.byType(Row), past: 4);

      expect(await _copy(tester), 'To:${_minus}1,234.50 د.إ');
      await _leave(tester);
    });
  });

  testWidgets('a selectable number takes the room of a plain one', (
    tester,
  ) async {
    Widget number({required bool isSelectable}) => _app(
      StratumNumberText(
        1234.5,
        suffix: 'BTC',
        showSuffixSpace: true,
        isSelectable: isSelectable,
      ),
    );
    await tester.pumpWidget(number(isSelectable: false));
    final room = tester.getRect(_subject);

    await tester.pumpWidget(number(isSelectable: true));

    expect(tester.getRect(_subject), room);
    await _leave(tester);
  });

  group('under an app with a selection color of its own the highlight', () {
    const appColor = Color(0xFF123456);
    RenderObject line(WidgetTester tester) => tester.renderObject(
      find.descendant(of: _subject, matching: find.byType(RichText)).first,
    );

    Widget colored(Widget child) =>
        DefaultSelectionStyle(selectionColor: appColor, child: child);
    const number = StratumNumberText(1234.5);

    testWidgets("is a text input's when the number is alone", (tester) async {
      await tester.pumpWidget(
        _app(colored(const StratumTextInput(autofocus: true))),
      );
      await tester.pump();
      final inputColor = tester
          .widget<EditableText>(find.byType(EditableText))
          .selectionColor;
      expect(inputColor, isNotNull);
      await _leave(tester);

      await tester.pumpWidget(_app(colored(number)));
      await _drag(tester, _subject);

      expect(line(tester), paints..rect(color: inputColor));
      await _leave(tester);
    });

    testWidgets("is the page's in a page's selection area", (tester) async {
      await tester.pumpWidget(_page(colored(number)));
      await _drag(tester, _subject);

      expect(line(tester), paints..rect(color: appColor));
      await _leave(tester);
    });
  });

  group('a change of who selects a number', () {
    for (final (name, before, after) in [
      ('the option on', (_app, false), (_app, true)),
      ('the option off', (_app, true), (_app, false)),
      ("into a page's area", (_app, true), (_page, true)),
    ]) {
      testWidgets('keeps its roll going: $name', (tester) async {
        final key = GlobalKey();
        Widget host((Widget Function(Widget), bool) look, num value) => look.$1(
          StratumNumberText(
            value,
            key: key,
            isRolling: true,
            isSelectable: look.$2,
          ),
        );
        double progress() =>
            tester.widget<RollingDigit>(_rollingDigits).roll.progress.value;
        await tester.pumpWidget(host(before, 1));
        await tester.pumpWidget(host(before, 2));
        await tester.pump(_midRoll);
        final reached = progress();
        expect(reached, greaterThan(0));

        await tester.pumpWidget(host(after, 2));

        expect(progress(), reached);
        await tester.pump(_midRoll);
        expect(progress(), greaterThan(reached));
        await _leave(tester);
      });

      testWidgets('keeps its skeleton: $name', (tester) async {
        final key = GlobalKey();
        Widget host((Widget Function(Widget), bool) look) => look.$1(
          StratumNumberText(1, key: key, loading: true, isSelectable: look.$2),
        );
        await tester.pumpWidget(host(before));
        final skeleton = tester.element(find.byType(StratumTextSkeleton));

        await tester.pumpWidget(host(after));

        expect(tester.element(find.byType(StratumTextSkeleton)), skeleton);
        await _leave(tester);
      });
    }
  });
}
