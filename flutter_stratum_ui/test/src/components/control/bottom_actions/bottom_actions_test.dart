import 'dart:math' as math;
import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/page_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/control/bottom_actions/bottom_actions.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover_container.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

enum _Role { negative, tertiary, secondary, primary }

const _mobileWidth = 420.0;
const _wideWidth = 800.0;
const _desktopWidth = 1280.0;
const _pagePadding = 16.0;
const _desktopPagePadding = 32.0;
const _homeIndicator = 34.0;
const _slotKey = ValueKey<String>('slot');

/// Hosts [bar] in a view [width] px wide, which picks the window size, under
/// the default Tab and activation keys, on the page background.
Future<void> _pump(
  WidgetTester tester,
  Widget bar, {
  double width = _mobileWidth,
  TextDirection textDirection = TextDirection.ltr,
  double bottomInset = 0,
  TextScaler textScaler = TextScaler.noScaling,
  StratumThemeData? theme,
}) async {
  tester.view
    ..physicalSize = Size(width, 900)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final data = theme ?? fakeTheme;
  await tester.pumpWidget(
    themedHost(
      Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            padding: EdgeInsets.only(bottom: bottomInset),
            textScaler: textScaler,
          ),
          child: Shortcuts(
            shortcuts: WidgetsApp.defaultShortcuts,
            child: Actions(
              actions: WidgetsApp.defaultActions,
              child: FocusScope(
                autofocus: true,
                child: ColoredBox(
                  color: data.color.background.defaults.normal,
                  child: SizedBox(width: width, child: bar),
                ),
              ),
            ),
          ),
        ),
      ),
      theme: data,
      textDirection: textDirection,
    ),
  );
}

Key _keyOf(_Role role) => ValueKey(role);

Finder _action(_Role role) => find.byKey(_keyOf(role));

Finder get _bar => find.byType(StratumBottomActions);

StratumButton _button(_Role role, void Function(_Role role)? onTap) =>
    StratumButton(
      key: _keyOf(role),
      label: role.name,
      style: switch (role) {
        _Role.negative => StratumButtonStyle.destructive,
        _Role.tertiary => StratumButtonStyle.ghost,
        _Role.secondary => StratumButtonStyle.outline,
        _Role.primary => StratumButtonStyle.filledBrand,
      },
      onPressed: onTap == null ? () {} : () => onTap(role),
    );

Widget _slotWidget() => const SizedBox(key: _slotKey, height: 48);

Widget _widget({
  Set<_Role> roles = const {_Role.secondary, _Role.primary},
  StratumBottomActionsPosition position =
      StratumBottomActionsPosition.horizontalResponsive,
  bool reverse = false,
  bool safeArea = false,
  bool disabled = false,
  Widget? slot,
  StratumBottomActionsStyle? customStyle,
  void Function(_Role role)? onTap,
}) {
  StratumButton? role(_Role value) =>
      roles.contains(value) ? _button(value, onTap) : null;
  return StratumBottomActions(
    negativeButton: role(_Role.negative),
    tertiaryButton: role(_Role.tertiary),
    secondaryButton: role(_Role.secondary),
    primaryButton: role(_Role.primary),
    slot: slot,
    position: position,
    reverse: reverse,
    safeArea: safeArea,
    disabled: disabled,
    customStyle: customStyle,
  );
}

Widget _fourWidget({
  StratumBottomActionsPosition position =
      StratumBottomActionsPosition.horizontalResponsive,
  bool reverse = false,
  bool disabled = false,
  void Function(_Role role)? onTap,
}) => _widget(
  roles: _Role.values.toSet(),
  position: position,
  reverse: reverse,
  disabled: disabled,
  onTap: onTap,
);

const StratumBottomActionsPosition _vertical =
    StratumBottomActionsPosition.vertical;
const StratumBottomActionsPosition _horizontal =
    StratumBottomActionsPosition.horizontal;

const List<StratumBottomActionsPosition> _hugging = [
  StratumBottomActionsPosition.start,
  StratumBottomActionsPosition.center,
  StratumBottomActionsPosition.end,
];

/// A bar of plain boxes [widths] px wide in the roles of the same index, so
/// each action's content width is exact.
Widget _boxBar(
  List<double> widths, {
  StratumBottomActionsPosition position =
      StratumBottomActionsPosition.horizontalResponsive,
  WidgetSize? size,
}) {
  Widget? box(_Role role) => role.index < widths.length
      ? SizedBox(key: _keyOf(role), width: widths[role.index], height: 48)
      : null;
  return StratumBottomActions(
    negativeButton: box(_Role.negative),
    tertiaryButton: box(_Role.tertiary),
    secondaryButton: box(_Role.secondary),
    primaryButton: box(_Role.primary),
    position: position,
    size: size,
  );
}

/// [role]'s rect from the bar's left padding edge.
Rect _inner(WidgetTester tester, _Role role) => tester
    .getRect(_action(role))
    .shift(-tester.getTopLeft(_bar) - const Offset(_pagePadding, 0));

/// The shown roles in on-screen order: the leading edge first for a
/// horizontal bar (the right edge under right-to-left), the top first for a
/// vertical one.
List<_Role> _onScreen(
  WidgetTester tester, {
  bool vertical = false,
  bool rtl = false,
}) {
  final shown = [
    for (final role in _Role.values)
      if (_action(role).evaluate().isNotEmpty) role,
  ];
  double position(_Role role) {
    final rect = tester.getRect(_action(role));
    if (vertical) return rect.top;
    return rtl ? -rect.left : rect.left;
  }

  shown.sort((a, b) => position(a).compareTo(position(b)));
  return shown;
}

double _gap(WidgetTester tester, _Role first, _Role second) =>
    tester.getRect(_action(second)).left - tester.getRect(_action(first)).right;

double _verticalGap(WidgetTester tester, _Role first, _Role second) =>
    tester.getRect(_action(second)).top - tester.getRect(_action(first)).bottom;

/// The gap between the first and second row of a wrapped horizontal bar.
double _rowGap(WidgetTester tester) {
  final rects = [
    for (final role in _Role.values) tester.getRect(_action(role)),
  ];
  final firstTop = rects.map((rect) => rect.top).reduce(math.min);
  final firstRowBottom = rects
      .where((rect) => rect.top == firstTop)
      .map((rect) => rect.bottom)
      .reduce(math.max);
  final secondTop = rects
      .where((rect) => rect.top > firstTop)
      .map((rect) => rect.top)
      .reduce(math.min);
  return secondTop - firstRowBottom;
}

/// The padding each side of the bar leaves around its actions.
({double top, double bottom, double start, double end}) _padding(
  WidgetTester tester,
) {
  final bar = tester.getRect(_bar);
  final rects = [
    for (final role in _Role.values)
      if (_action(role).evaluate().isNotEmpty) tester.getRect(_action(role)),
  ];
  return (
    top: rects.map((r) => r.top).reduce(math.min) - bar.top,
    bottom: bar.bottom - rects.map((r) => r.bottom).reduce(math.max),
    start: rects.map((r) => r.left).reduce(math.min) - bar.left,
    end: bar.right - rects.map((r) => r.right).reduce(math.max),
  );
}

/// The roles the focused stop belongs to after each of [presses] Tab presses.
Future<List<_Role>> _tabOrder(WidgetTester tester, int presses) async {
  final order = <_Role>[];
  for (var i = 0; i < presses; i++) {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final button = FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<StratumButton>();
    order.add((button!.key! as ValueKey<_Role>).value);
  }
  return order;
}

void _visitSemantics(WidgetTester tester, void Function(SemanticsNode) visit) {
  void walk(SemanticsNode node) {
    visit(node);
    node.visitChildren((child) {
      walk(child);
      return true;
    });
  }

  walk(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
}

int _semanticsNodeCount(WidgetTester tester) {
  var count = 0;
  _visitSemantics(tester, (_) => count++);
  return count;
}

/// The nodes that read as disabled.
int _disabledNodeCount(WidgetTester tester) {
  var count = 0;
  _visitSemantics(tester, (node) {
    if (node.getSemanticsData().flagsCollection.isEnabled == Tristate.isFalse) {
      count++;
    }
  });
  return count;
}

StratumThemeData _themeWithPageSpace(double value) => fakeTheme.copyWith(
  space: {
    ...fakeTheme.space,
    'page-space': StratumByWindowSize.all(FixedDimension(value)),
  },
);

StratumThemeData _themeWithGaps({required double md, required double sm}) =>
    fakeTheme.copyWith(
      space: {
        ...fakeTheme.space,
        'md': StratumByWindowSize.all(FixedDimension(md)),
        'sm': StratumByWindowSize.all(FixedDimension(sm)),
      },
    );

/// The first fade a disabled bar draws: the bar's own, outside its actions.
double _fadeOf(WidgetTester tester) => tester
    .widget<AnimatedOpacity>(
      find.descendant(of: _bar, matching: find.byType(AnimatedOpacity)).first,
    )
    .opacity;

class _Probe extends StatefulWidget {
  const new();

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  Widget build(BuildContext context) => const SizedBox(width: 120, height: 48);
}

void main() {
  group('StratumBottomActions', () {
    group('order', () {
      testWidgets('a horizontal bar orders negative, tertiary, secondary, '
          'primary from the leading edge', (tester) async {
        await _pump(tester, _fourWidget(), width: _wideWidth);
        expect(_onScreen(tester), [
          _Role.negative,
          _Role.tertiary,
          _Role.secondary,
          _Role.primary,
        ]);
      });

      testWidgets('a reversed horizontal bar orders primary, secondary, '
          'tertiary, negative from the leading edge', (tester) async {
        await _pump(tester, _fourWidget(reverse: true), width: _wideWidth);
        expect(_onScreen(tester), [
          _Role.primary,
          _Role.secondary,
          _Role.tertiary,
          _Role.negative,
        ]);
      });

      testWidgets('a vertical bar orders negative, tertiary, secondary, '
          'primary from the top', (tester) async {
        await _pump(tester, _fourWidget(position: _vertical));
        expect(_onScreen(tester, vertical: true), [
          _Role.negative,
          _Role.tertiary,
          _Role.secondary,
          _Role.primary,
        ]);
      });

      testWidgets('a reversed vertical bar orders primary, secondary, '
          'tertiary, negative from the top', (tester) async {
        await _pump(tester, _fourWidget(position: _vertical, reverse: true));
        expect(_onScreen(tester, vertical: true), [
          _Role.primary,
          _Role.secondary,
          _Role.tertiary,
          _Role.negative,
        ]);
      });
    });

    group('right to left', () {
      for (final (reverse, expected) in [
        (
          false,
          [_Role.negative, _Role.tertiary, _Role.secondary, _Role.primary],
        ),
        (
          true,
          [_Role.primary, _Role.secondary, _Role.tertiary, _Role.negative],
        ),
      ]) {
        testWidgets('a horizontal bar with reverse $reverse mirrors, so the '
            'leading edge is the right edge', (tester) async {
          await _pump(
            tester,
            _fourWidget(reverse: reverse),
            width: _wideWidth,
            textDirection: TextDirection.rtl,
          );
          expect(_onScreen(tester, rtl: true), expected);
          expect(
            tester.getRect(_action(expected.first)).right,
            greaterThan(tester.getRect(_action(expected.last)).right),
          );
        });
      }

      testWidgets('a vertical bar keeps its order and its column', (
        tester,
      ) async {
        await _pump(
          tester,
          _fourWidget(position: _vertical),
          textDirection: TextDirection.rtl,
        );
        expect(_onScreen(tester, vertical: true), [
          _Role.negative,
          _Role.tertiary,
          _Role.secondary,
          _Role.primary,
        ]);
        final bar = tester.getRect(_bar);
        for (final role in _Role.values) {
          final rect = tester.getRect(_action(role));
          expect(rect.left, bar.left + _pagePadding);
          expect(rect.right, bar.right - _pagePadding);
        }
      });
    });

    group('a role left out', () {
      testWidgets('a horizontal bar leaves a null role out with no gap and '
          'no node', (tester) async {
        await _pump(tester, _widget());
        expect(find.byType(StratumButton), findsNWidgets(2));
        final bar = tester.getRect(_bar);
        expect(
          tester.getRect(_action(_Role.secondary)).left,
          bar.left + _pagePadding,
        );
        expect(_gap(tester, _Role.secondary, _Role.primary), 16);
      });

      testWidgets('a vertical bar leaves a null role out with no gap and no '
          'node', (tester) async {
        await _pump(
          tester,
          _widget(roles: {_Role.tertiary, _Role.primary}, position: _vertical),
        );
        expect(find.byType(StratumButton), findsNWidgets(2));
        expect(_padding(tester).top, 0);
        expect(_verticalGap(tester, _Role.tertiary, _Role.primary), 12);
      });
    });

    group('slot', () {
      for (final position in StratumBottomActionsPosition.values) {
        testWidgets('a ${position.name} bar with a slot shows it at the inner '
            'width and none of the role props', (tester) async {
          await _pump(
            tester,
            _widget(position: position, slot: _slotWidget()),
            width: _desktopWidth,
          );
          expect(find.byType(StratumButton), findsNothing);
          final bar = tester.getRect(_bar);
          final slot = tester.getRect(find.byKey(_slotKey));
          expect(slot.left, bar.left + _desktopPagePadding);
          expect(slot.right, bar.right - _desktopPagePadding);
        });
      }
    });

    group('position', () {
      test('an unset position is horizontal responsive', () {
        expect(
          const StratumBottomActions().position,
          StratumBottomActionsPosition.horizontalResponsive,
        );
      });

      for (final (size, least) in const [
        (WidgetSize.small, 80.0),
        (WidgetSize.medium, 100.0),
        (WidgetSize.large, 120.0),
        (null, 120.0),
        (WidgetSize.huge, 136.0),
      ]) {
        testWidgets('a horizontal responsive bar of size ${size?.name} is at '
            'least $least px per action', (tester) async {
          await _pump(tester, _boxBar([10, 10], size: size));
          expect(_inner(tester, _Role.negative).width, least);
          expect(_inner(tester, _Role.tertiary).width, least);
        });
      }

      testWidgets('a horizontal bar gives every action an equal part with no '
          'least width', (tester) async {
        await _pump(tester, _boxBar([10, 20, 30, 40], position: _horizontal));
        for (final role in _Role.values) {
          expect(
            _inner(tester, role),
            Rect.fromLTWH(role.index * (85.0 + 16), 0, 85, 48),
          );
        }
      });

      testWidgets('a horizontal bar keeps one row when the widest content '
          'just fits its part', (tester) async {
        await _pump(tester, _boxBar([10, 186], position: _horizontal));
        expect(
          _inner(tester, _Role.negative),
          const Rect.fromLTWH(0, 0, 186, 48),
        );
        expect(
          _inner(tester, _Role.tertiary),
          const Rect.fromLTWH(202, 0, 186, 48),
        );
      });

      for (final (size, part) in const [
        (WidgetSize.medium, 188.0),
        (WidgetSize.large, 186.0),
      ]) {
        testWidgets('a ${size.name} horizontal bar stacks every action at the '
            'inner width, in order from the top and 12 px apart, when one '
            'content is 1 px wider than its part', (tester) async {
          await _pump(
            tester,
            _boxBar([10, part + 1], position: _horizontal, size: size),
          );
          expect(
            _inner(tester, _Role.negative),
            const Rect.fromLTWH(0, 0, 388, 48),
          );
          expect(
            _inner(tester, _Role.tertiary),
            const Rect.fromLTWH(0, 60, 388, 48),
          );
        });
      }

      testWidgets('a stacked horizontal bar has no greatest width', (
        tester,
      ) async {
        await _pump(
          tester,
          _boxBar([10, 400], position: _horizontal),
          width: _wideWidth,
        );
        final padding = _padding(tester);
        expect(padding.start, padding.end);
        expect(
          _inner(tester, _Role.negative).width,
          _wideWidth - 2 * padding.start,
        );
      });

      for (final (position, direction, lefts) in const [
        (StratumBottomActionsPosition.start, TextDirection.ltr, [0.0, 26.0]),
        (
          StratumBottomActionsPosition.center,
          TextDirection.ltr,
          [171.0, 197.0],
        ),
        (StratumBottomActionsPosition.end, TextDirection.ltr, [342.0, 368.0]),
        (StratumBottomActionsPosition.start, TextDirection.rtl, [378.0, 342.0]),
        (
          StratumBottomActionsPosition.center,
          TextDirection.rtl,
          [207.0, 171.0],
        ),
        (StratumBottomActionsPosition.end, TextDirection.rtl, [36.0, 0.0]),
      ]) {
        testWidgets('a ${position.name} bar under ${direction.name} text keeps '
            'each action as wide as its content, at that edge', (tester) async {
          await _pump(
            tester,
            _boxBar([10, 20], position: position),
            textDirection: direction,
          );
          expect(
            _inner(tester, _Role.negative),
            Rect.fromLTWH(lefts[0], 0, 10, 48),
          );
          expect(
            _inner(tester, _Role.tertiary),
            Rect.fromLTWH(lefts[1], 0, 20, 48),
          );
        });
      }

      for (final (position, first, second) in const [
        (StratumBottomActionsPosition.start, 0.0, 0.0),
        (StratumBottomActionsPosition.center, 100.5, 101.0),
        (StratumBottomActionsPosition.end, 201.0, 202.0),
      ]) {
        testWidgets('a ${position.name} bar wraps the action that is 1 px too '
            'wide, with the same alignment', (tester) async {
          await _pump(tester, _boxBar([186, 186], position: position));
          expect(_inner(tester, _Role.tertiary).top, 0);
          await _pump(tester, _boxBar([187, 186], position: position));
          expect(
            _inner(tester, _Role.negative),
            Rect.fromLTWH(first, 0, 187, 48),
          );
          expect(
            _inner(tester, _Role.tertiary),
            Rect.fromLTWH(second, 60, 186, 48),
          );
        });
      }

      testWidgets('an action keeps its state across every position', (
        tester,
      ) async {
        Widget bar(StratumBottomActionsPosition position) =>
            StratumBottomActions(
              primaryButton: const _Probe(),
              position: position,
            );
        await _pump(tester, bar(StratumBottomActionsPosition.values.first));
        final state = tester.state<_ProbeState>(find.byType(_Probe));
        for (final position in StratumBottomActionsPosition.values.reversed) {
          await _pump(tester, bar(position));
          expect(tester.state<_ProbeState>(find.byType(_Probe)), same(state));
        }
      });

      testWidgets('keyboard and focus: a row that stacks keeps the focus, and '
          'Tab goes on down the stack', (tester) async {
        await _pump(tester, _fourWidget(position: _horizontal), width: 800);
        expect(await _tabOrder(tester, 2), [_Role.negative, _Role.tertiary]);
        final focused = FocusManager.instance.primaryFocus;
        await _pump(tester, _fourWidget(position: _horizontal), width: 300);
        expect(
          tester.getRect(_action(_Role.tertiary)).top,
          greaterThan(tester.getRect(_action(_Role.negative)).top),
        );
        expect(FocusManager.instance.primaryFocus, same(focused));
        expect(await _tabOrder(tester, 2), [_Role.secondary, _Role.primary]);
      });

      testWidgets('keyboard and focus: focus stays on the same action when '
          'the position changes', (tester) async {
        await _pump(tester, _fourWidget(position: _horizontal), width: 800);
        expect(await _tabOrder(tester, 3), [
          _Role.negative,
          _Role.tertiary,
          _Role.secondary,
        ]);
        final focused = FocusManager.instance.primaryFocus;
        for (final position in StratumBottomActionsPosition.values) {
          await _pump(tester, _fourWidget(position: position), width: 800);
          await tester.pump();
          expect(
            FocusManager.instance.primaryFocus,
            same(focused),
            reason: position.name,
          );
        }
      });

      for (final position in _hugging) {
        testWidgets('keyboard and focus: Tab moves through a wrapped '
            '${position.name} bar in on-screen order', (tester) async {
          await _pump(tester, _fourWidget(position: position), width: 300);
          expect(
            tester.getRect(_action(_Role.primary)).top,
            greaterThan(tester.getRect(_action(_Role.negative)).top),
          );
          expect(await _tabOrder(tester, 4), _Role.values);
        });
      }

      for (final position in StratumBottomActionsPosition.values) {
        testWidgets('the ${position.name} bar answers intrinsic, dry layout, '
            'and baseline queries as it lays out', (tester) async {
          Widget bar() => _fourWidget(position: position);
          await _pump(tester, IntrinsicHeight(child: bar()), width: 360);
          expect(tester.takeException(), isNull);
          final box = tester.renderObject<RenderBox>(_bar);
          final constraints = box.constraints;
          expect(box.getMinIntrinsicHeight(360), box.size.height);
          expect(box.getMaxIntrinsicHeight(360), box.size.height);
          expect(box.getDryLayout(constraints), box.size);
          final dry = box.getDryBaseline(constraints, TextBaseline.alphabetic);
          expect(dry, isNotNull);

          await _pump(
            tester,
            Align(
              alignment: Alignment.topLeft,
              child: IntrinsicWidth(child: bar()),
            ),
            width: _wideWidth,
          );
          final tops = {
            for (final role in _Role.values) tester.getRect(_action(role)).top,
          };
          expect(
            tops.length,
            position == _vertical ? 4 : 1,
            reason:
                'at its own intrinsic width the bar neither wraps nor '
                'stacks',
          );
        });
      }
    });

    testWidgets('a horizontal row under an unbounded width gives every action '
        "the widest one's width", (tester) async {
      await _pump(
        tester,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: _boxBar([310, 65], position: _horizontal),
        ),
      );

      expect(tester.getSize(_action(_Role.negative)).width, 310);
      expect(tester.getSize(_action(_Role.tertiary)).width, 310);
    });

    group('vertical', () {
      testWidgets('the column is as wide as the inner width below the '
          'greatest width, each action spanning it, 12 px apart', (
        tester,
      ) async {
        await _pump(tester, _fourWidget(position: _vertical));
        final bar = tester.getRect(_bar);
        final inner = bar.width - 2 * _pagePadding;
        expect(inner, lessThan(400));
        for (final role in _Role.values) {
          final rect = tester.getRect(_action(role));
          expect(rect.left, bar.left + _pagePadding);
          expect(rect.width, inner);
        }
        expect(_verticalGap(tester, _Role.negative, _Role.tertiary), 12);
        expect(_verticalGap(tester, _Role.tertiary, _Role.secondary), 12);
        expect(_verticalGap(tester, _Role.secondary, _Role.primary), 12);
      });

      testWidgets('the column stops at 400 px and sits centred in a wider '
          'bar', (tester) async {
        await _pump(
          tester,
          _fourWidget(position: _vertical),
          width: _desktopWidth,
        );
        final bar = tester.getRect(_bar);
        for (final role in _Role.values) {
          final rect = tester.getRect(_action(role));
          expect(rect.width, 400);
          expect(rect.center.dx, bar.center.dx);
        }
      });
    });

    group('padding', () {
      testWidgets('a mobile bar pads 16 px on start, end, and bottom and 0 on '
          'top', (tester) async {
        await _pump(tester, _widget());
        expect(_padding(tester), (
          top: 0.0,
          bottom: _pagePadding,
          start: _pagePadding,
          end: _pagePadding,
        ));
      });

      testWidgets('a desktop bar pads 32 px on start, end, and bottom and 0 '
          'on top', (tester) async {
        await _pump(tester, _widget(), width: _desktopWidth);
        expect(_padding(tester), (
          top: 0.0,
          bottom: _desktopPagePadding,
          start: _desktopPagePadding,
          end: _desktopPagePadding,
        ));
      });

      testWidgets('a vertical bar pads like a horizontal one', (tester) async {
        await _pump(tester, _widget(position: _vertical));
        expect(_padding(tester), (
          top: 0.0,
          bottom: _pagePadding,
          start: _pagePadding,
          end: _pagePadding,
        ));
      });
    });

    group('inset', () {
      testWidgets('safeArea adds the bottom system inset below the bottom '
          'padding', (tester) async {
        await _pump(
          tester,
          _widget(safeArea: true),
          bottomInset: _homeIndicator,
        );
        expect(_padding(tester).bottom, _pagePadding + _homeIndicator);
      });

      testWidgets('no safeArea adds no inset', (tester) async {
        await _pump(tester, _widget(), bottomInset: _homeIndicator);
        expect(_padding(tester).bottom, _pagePadding);
      });

      testWidgets('safeArea with no system inset adds none', (tester) async {
        await _pump(tester, _widget(safeArea: true));
        expect(_padding(tester).bottom, _pagePadding);
      });

      testWidgets('safeArea in a page footer adds no inset of its own, since '
          'the page already took it', (tester) async {
        await _pump(
          tester,
          PageLayout(
            body: const SizedBox.shrink(),
            footer: _widget(safeArea: true),
          ),
          bottomInset: _homeIndicator,
        );
        expect(_padding(tester).bottom, _pagePadding);
      });
    });

    group('empty', () {
      for (final (name, position) in [
        ('horizontal', StratumBottomActionsPosition.horizontalResponsive),
        ('vertical', _vertical),
        ('one-row', _horizontal),
      ]) {
        testWidgets('a $name bar with nothing to show is as tall as its '
            'bottom padding', (tester) async {
          await _pump(tester, _widget(roles: const {}, position: position));
          expect(tester.getSize(_bar).height, _pagePadding);
        });

        testWidgets('a $name bar with nothing to show and safeArea keeps '
            'the inset', (tester) async {
          await _pump(
            tester,
            _widget(roles: const {}, position: position, safeArea: true),
            bottomInset: _homeIndicator,
          );
          expect(tester.getSize(_bar).height, _pagePadding + _homeIndicator);
        });
      }
    });

    group('no look of its own', () {
      testWidgets('an enabled bar adds no decoration, blur, or running '
          'animation outside its actions', (tester) async {
        await _pump(tester, _fourWidget());
        bool outsideActions(Element element) => find
            .ancestor(
              of: find.byElementPredicate((other) => other == element),
              matching: find.byType(StratumButton),
            )
            .evaluate()
            .isEmpty;
        for (final type in [DecoratedBox, BackdropFilter]) {
          final own = find
              .descendant(of: _bar, matching: find.byType(type))
              .evaluate()
              .where(outsideActions);
          expect(own, isEmpty, reason: '$type outside the actions');
        }
        expect(tester.hasRunningAnimations, isFalse);
      });

      testWidgets('a change of the inset or the window width shows in the '
          'next frame with no animation of the bar', (tester) async {
        await _pump(tester, _widget(safeArea: true));
        expect(_padding(tester).bottom, _pagePadding);
        await _pump(
          tester,
          _widget(safeArea: true),
          bottomInset: _homeIndicator,
        );
        await tester.pump();
        expect(_padding(tester).bottom, _pagePadding + _homeIndicator);
        expect(tester.hasRunningAnimations, isFalse);
        await _pump(tester, _widget(safeArea: true), width: _desktopWidth);
        await tester.pump();
        expect(_padding(tester).start, _desktopPagePadding);
      });

      testWidgets('a change of the greatest column width shows in the next '
          'frame with no animation of the bar', (tester) async {
        await _pump(tester, _widget(position: _vertical), width: _wideWidth);
        await _pump(
          tester,
          _widget(
            position: _vertical,
            customStyle: const StratumBottomActionsStyle(maxVerticalWidth: 300),
          ),
          width: _wideWidth,
        );
        await tester.pump();
        expect(tester.getSize(_action(_Role.primary)).width, 300);
        expect(tester.hasRunningAnimations, isFalse);
      });
    });

    group('disabled', () {
      testWidgets('a disabled bar fades its content to the theme disabled '
          'opacity', (tester) async {
        await _pump(tester, _fourWidget(disabled: true));
        await tester.pumpAndSettle();
        expect(_fadeOf(tester), fakeTheme.opacity.disabled);
      });

      testWidgets('an enabled bar does not fade', (tester) async {
        await _pump(tester, _fourWidget());
        expect(_fadeOf(tester), 1);
      });

      testWidgets('a disabled bar runs no action on a tap', (tester) async {
        final tapped = <_Role>[];
        await _pump(tester, _fourWidget(disabled: true, onTap: tapped.add));
        for (final role in _Role.values) {
          await tester.tap(_action(role), warnIfMissed: false);
        }
        expect(tapped, isEmpty);
      });

      testWidgets('an enabled bar runs an action on a tap', (tester) async {
        final tapped = <_Role>[];
        await _pump(tester, _fourWidget(onTap: tapped.add));
        await tester.tap(_action(_Role.primary));
        expect(tapped, [_Role.primary]);
      });

      testWidgets('Tab reaches no action of a disabled bar', (tester) async {
        await _pump(tester, _fourWidget(disabled: true));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(
          FocusManager.instance.primaryFocus?.context
              ?.findAncestorWidgetOfExactType<StratumButton>(),
          isNull,
        );
      });

      testWidgets('a disabled bar reads as one disabled node above its '
          'actions, an enabled bar as none', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, _fourWidget(disabled: true));
        final barNode = tester.getSemantics(_bar);
        expect(
          barNode,
          matchesSemantics(hasEnabledState: true, isEnabled: false),
        );
        final action = tester.getSemantics(
          find.bySemanticsLabel(_Role.primary.name),
        );
        var above = action.parent;
        while (above != null && above != barNode) {
          above = above.parent;
        }
        expect(above, barNode);

        await _pump(tester, _fourWidget());
        expect(_disabledNodeCount(tester), 0);
        handle.dispose();
      });
    });

    group('custom style:', () {
      testWidgets('custom style: spacing moves the gap between actions and '
          'keeps the theme padding', (tester) async {
        await _pump(
          tester,
          _widget(customStyle: const StratumBottomActionsStyle(spacing: 24)),
        );
        expect(_gap(tester, _Role.secondary, _Role.primary), 24);
        expect(_padding(tester).start, _pagePadding);
      });

      testWidgets('custom style: runSpacing moves the gap between wrapped '
          'rows and keeps the gap between actions', (tester) async {
        await _pump(
          tester,
          _widget(
            roles: _Role.values.toSet(),
            customStyle: const StratumBottomActionsStyle(runSpacing: 40),
          ),
        );
        expect(_rowGap(tester), 40);
        expect(_gap(tester, _Role.negative, _Role.tertiary), 16);
      });

      testWidgets('custom style: verticalSpacing moves the gap in a column '
          'and keeps the theme padding', (tester) async {
        await _pump(
          tester,
          _widget(
            roles: {_Role.tertiary, _Role.primary},
            position: _vertical,
            customStyle: const StratumBottomActionsStyle(verticalSpacing: 30),
          ),
        );
        expect(_verticalGap(tester, _Role.tertiary, _Role.primary), 30);
        expect(_padding(tester).start, _pagePadding);
      });

      testWidgets('custom style: maxVerticalWidth sets the greatest column '
          'width and keeps the 12 px gap', (tester) async {
        await _pump(
          tester,
          _widget(
            roles: {_Role.tertiary, _Role.primary},
            position: _vertical,
            customStyle: const StratumBottomActionsStyle(maxVerticalWidth: 300),
          ),
          width: _wideWidth,
        );
        expect(tester.getSize(_action(_Role.primary)).width, 300);
        expect(_verticalGap(tester, _Role.tertiary, _Role.primary), 12);
      });

      testWidgets('custom style: padding replaces the theme padding and keeps '
          'the gap between actions', (tester) async {
        await _pump(
          tester,
          _widget(
            customStyle: const StratumBottomActionsStyle(
              padding: EdgeInsetsDirectional.only(start: 8, end: 4, bottom: 2),
            ),
          ),
        );
        expect(_padding(tester), (top: 0.0, bottom: 2.0, start: 8.0, end: 4.0));
        expect(_gap(tester, _Role.secondary, _Role.primary), 16);
      });
    });

    group('theme look:', () {
      testWidgets('theme look: the padding follows the theme page space', (
        tester,
      ) async {
        await _pump(tester, _widget(), theme: _themeWithPageSpace(24));
        final themed = _padding(tester);
        await _pump(tester, _widget(), theme: _themeWithPageSpace(8));
        expect(themed.start, 24);
        expect(_padding(tester).start, 8);
      });
    });

    group('screen reader:', () {
      testWidgets('screen reader: each action reads unchanged under the bar '
          'and the bar adds no node', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, _widget());
        for (final role in [_Role.secondary, _Role.primary]) {
          expect(
            tester.getSemantics(find.bySemanticsLabel(role.name)),
            matchesSemantics(
              label: role.name,
              isButton: true,
              hasEnabledState: true,
              isEnabled: true,
              isFocusable: true,
              hasTapAction: true,
              hasFocusAction: true,
            ),
          );
        }
        final withBar = _semanticsNodeCount(tester);
        await _pump(
          tester,
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _button(_Role.secondary, null),
              _button(_Role.primary, null),
            ],
          ),
        );
        expect(withBar, _semanticsNodeCount(tester));
        handle.dispose();
      });
    });

    group('keyboard and focus:', () {
      for (final (name, direction) in [
        ('left-to-right', TextDirection.ltr),
        ('right-to-left', TextDirection.rtl),
      ]) {
        testWidgets('keyboard and focus: Tab moves through the actions of a '
            'wrapped $name row in on-screen order', (tester) async {
          await _pump(tester, _fourWidget(), textDirection: direction);
          final rtl = direction == TextDirection.rtl;
          final rects = {
            for (final role in _Role.values)
              role: tester.getRect(_action(role)),
          };
          expect(
            rects[_Role.primary]!.top,
            greaterThan(rects[_Role.negative]!.top),
            reason: 'the four actions wrap onto a second row',
          );
          final onScreen = _Role.values.toList()
            ..sort((a, b) {
              final byRow = rects[a]!.top.compareTo(rects[b]!.top);
              if (byRow != 0) return byRow;
              return rtl
                  ? rects[b]!.left.compareTo(rects[a]!.left)
                  : rects[a]!.left.compareTo(rects[b]!.left);
            });
          expect(await _tabOrder(tester, 4), onScreen);
        });
      }

      testWidgets('keyboard and focus: Tab moves through a vertical bar from '
          'the top', (tester) async {
        await _pump(tester, _fourWidget(position: _vertical, reverse: true));
        expect(await _tabOrder(tester, 4), [
          _Role.primary,
          _Role.secondary,
          _Role.tertiary,
          _Role.negative,
        ]);
      });
    });

    group('text scale:', () {
      testWidgets('text scale: a four-action bar at twice the text size wraps '
          'with no overflow and no ellipsized label', (tester) async {
        await _pump(
          tester,
          _fourWidget(),
          width: 360,
          textScaler: const TextScaler.linear(2),
        );
        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(_action(_Role.primary)).top,
          greaterThan(tester.getRect(_action(_Role.negative)).top),
          reason: 'the four actions wrap onto a second row',
        );
        for (final role in _Role.values) {
          final label = tester.renderObject<RenderParagraph>(
            find.descendant(of: _action(role), matching: find.text(role.name)),
          );
          expect(label.didExceedMaxLines, isFalse, reason: role.name);
        }
      });
    });

    group('text scale:', () {
      for (final position in StratumBottomActionsPosition.values) {
        testWidgets('text scale: a ${position.name} bar at twice the text size '
            'cuts off no label', (tester) async {
          const labels = ['Delete', 'Not now', 'Go back', 'Confirm transfer'];
          StratumButton button(String label) =>
              StratumButton(label: label, onPressed: () {});
          await _pump(
            tester,
            StratumBottomActions(
              negativeButton: button(labels[0]),
              tertiaryButton: button(labels[1]),
              secondaryButton: button(labels[2]),
              primaryButton: button(labels[3]),
              position: position,
            ),
            width: 360,
            textScaler: const TextScaler.linear(2),
          );
          expect(tester.takeException(), isNull);
          for (final label in labels) {
            final paragraph = tester.renderObject<RenderParagraph>(
              find.text(label),
            );
            expect(paragraph.didExceedMaxLines, isFalse, reason: label);
            expect(
              paragraph.size.width,
              greaterThanOrEqualTo(
                paragraph.getMinIntrinsicWidth(double.infinity),
              ),
              reason: label,
            );
          }
        });
      }
    });

    group('text scale:', () {
      for (final (name, width, height) in [
        ('customWidth', 200.0, null),
        ('customHeight', null, 36.0),
      ]) {
        for (final position in StratumBottomActionsPosition.values) {
          testWidgets('text scale: a ${position.name} bar with a $name at '
              'twice the text size cuts off no label', (tester) async {
            const labels = ['Not now', 'Save all'];
            StratumButton button(String label) =>
                StratumButton(label: label, onPressed: () {});
            await _pump(
              tester,
              Align(
                alignment: Alignment.topLeft,
                child: StratumBottomActions(
                  secondaryButton: button(labels[0]),
                  primaryButton: button(labels[1]),
                  position: position,
                  customWidth: width,
                  customHeight: height,
                ),
              ),
              textScaler: const TextScaler.linear(2),
            );
            expect(tester.takeException(), isNull);
            for (final label in labels) {
              final paragraph = tester.renderObject<RenderParagraph>(
                find.text(label),
              );
              expect(paragraph.didExceedMaxLines, isFalse, reason: label);
              expect(
                paragraph.size.width,
                greaterThanOrEqualTo(
                  paragraph.getMinIntrinsicWidth(double.infinity),
                ),
                reason: label,
              );
              expect(
                paragraph.size.height,
                greaterThanOrEqualTo(
                  paragraph.getMinIntrinsicHeight(paragraph.size.width),
                ),
                reason: label,
              );
            }
          });
        }
      }
    });

    group('target size:', () {
      testWidgets('target size: every action meets the platform size', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, _fourWidget(), width: _wideWidth);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(
          tester,
          meetsGuideline(
            const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
          ),
        );
        handle.dispose();
      });
    });

    group('contrast and labels:', () {
      testWidgets('contrast and labels: text contrast and labeled tap targets '
          'pass on four actions', (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(
          tester,
          _fourWidget(),
          width: _wideWidth,
          theme: defaultThemeSet.dark,
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    });

    group('rebuild', () {
      testWidgets('an action keeps its state when a sibling role appears, '
          'the order flips, or the bar is disabled', (tester) async {
        Widget bar({
          bool tertiary = false,
          bool reverse = false,
          bool disabled = false,
        }) => StratumBottomActions(
          primaryButton: const _Probe(),
          tertiaryButton: tertiary ? _button(_Role.tertiary, null) : null,
          reverse: reverse,
          disabled: disabled,
        );
        await _pump(tester, bar());
        final state = tester.state<_ProbeState>(find.byType(_Probe));
        for (final next in [
          bar(tertiary: true),
          bar(tertiary: true, reverse: true),
          bar(tertiary: true, reverse: true, disabled: true),
        ]) {
          await _pump(tester, next);
          expect(tester.state<_ProbeState>(find.byType(_Probe)), same(state));
        }
      });

      testWidgets('disabling the bar while an action holds focus moves the '
          'focus off every action', (tester) async {
        await _pump(tester, _fourWidget());
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        StratumButton? focused() => FocusManager.instance.primaryFocus?.context
            ?.findAncestorWidgetOfExactType<StratumButton>();
        expect(focused(), isNotNull);
        await _pump(tester, _fourWidget(disabled: true));
        await tester.pump();
        expect(focused(), isNull);
      });
    });

    group('custom style values', () {
      for (final (name, build)
          in <(String, StratumBottomActionsStyle Function(double))>[
            ('spacing', (v) => StratumBottomActionsStyle(spacing: v)),
            ('runSpacing', (v) => StratumBottomActionsStyle(runSpacing: v)),
            (
              'verticalSpacing',
              (v) => StratumBottomActionsStyle(verticalSpacing: v),
            ),
          ]) {
        test('$name rejects a negative or non-finite value', () {
          for (final value in [-1.0, double.nan, double.infinity]) {
            expect(() => build(value), throwsAssertionError, reason: '$value');
          }
          expect(() => build(0), returnsNormally);
        });
      }

      test(
        'maxVerticalWidth rejects a zero, negative, or non-finite value',
        () {
          for (final value in [0.0, -1.0, double.nan, double.infinity]) {
            expect(
              () => StratumBottomActionsStyle(maxVerticalWidth: value),
              throwsAssertionError,
              reason: '$value',
            );
          }
        },
      );
    });

    group('real buttons', () {
      testWidgets('wrapped fill buttons keep every label on one line at each '
          'narrow width', (tester) async {
        var wrapped = false;
        for (var width = 260.0; width <= 420; width += 10) {
          await _pump(
            tester,
            StratumBottomActions(
              secondaryButton: StratumButton(
                key: _keyOf(_Role.secondary),
                label: 'Back',
                size: WidgetSize.large,
                style: StratumButtonStyle.outline,
                onPressed: () {},
              ),
              primaryButton: StratumButton(
                key: _keyOf(_Role.primary),
                label: 'Confirm',
                size: WidgetSize.large,
                style: StratumButtonStyle.filledBrand,
                onPressed: () {},
              ),
              tertiaryButton: StratumButton(
                key: _keyOf(_Role.tertiary),
                label: 'Not now',
                size: WidgetSize.large,
                style: StratumButtonStyle.ghost,
                onPressed: () {},
              ),
              negativeButton: StratumButton(
                key: _keyOf(_Role.negative),
                label: 'Delete',
                size: WidgetSize.large,
                style: StratumButtonStyle.destructive,
                onPressed: () {},
              ),
              reverse: true,
            ),
            width: width,
          );
          final tops = {
            for (final role in _Role.values) tester.getRect(_action(role)).top,
          };
          if (tops.length > 1) wrapped = true;
          for (final label in ['Back', 'Confirm', 'Not now', 'Delete']) {
            final paragraph = tester.renderObject<RenderParagraph>(
              find.text(label),
            );
            final lines = paragraph
                .getBoxesForSelection(
                  TextSelection(
                    baseOffset: 0,
                    extentOffset: paragraph.text.toPlainText().length,
                  ),
                )
                .map((box) => box.top)
                .toSet();
            expect(lines, hasLength(1), reason: '$label at $width px');
          }
        }
        expect(wrapped, isTrue, reason: 'some swept width wraps a row');
      });
      testWidgets('four buttons wrapped at twice the text size answer an '
          'intrinsic height query as they lay out', (tester) async {
        await _pump(
          tester,
          IntrinsicHeight(child: _fourWidget()),
          width: 360,
          textScaler: const TextScaler.linear(2),
        );
        expect(tester.takeException(), isNull);
        final rows = {
          for (final role in _Role.values) tester.getRect(_action(role)).top,
        };
        expect(rows.length, greaterThan(1), reason: 'the actions wrap');
        final bar = tester.renderObject<RenderBox>(_bar);
        expect(bar.getMinIntrinsicHeight(360), bar.size.height);
        expect(bar.getMaxIntrinsicHeight(360), bar.size.height);
      });

      for (final label in [
        'สวัสดีครับขอบคุณมากเลย',
        '🎉🎉🎉🎉🎉',
        'שלום Hello עולם',
      ]) {
        testWidgets('a hug action labeled "$label" paints one line', (
          tester,
        ) async {
          await _pump(
            tester,
            StratumBottomActions(
              negativeButton: StratumButton(label: label, onPressed: () {}),
              primaryButton: _button(_Role.primary, null),
            ),
          );
          final paragraph = tester.renderObject<RenderParagraph>(
            find.text(label),
          );
          final lines = paragraph
              .getBoxesForSelection(
                TextSelection(
                  baseOffset: 0,
                  extentOffset: paragraph.text.toPlainText().length,
                ),
              )
              .map((box) => box.top)
              .toSet();
          expect(lines, hasLength(1));
        });
      }
    });

    group('theme gaps', () {
      testWidgets('the gaps follow the theme space tokens', (tester) async {
        final theme = _themeWithGaps(md: 24, sm: 8);
        await _pump(tester, _widget(), theme: theme);
        expect(_gap(tester, _Role.secondary, _Role.primary), 24);
        await _pump(tester, _fourWidget(), theme: theme);
        expect(_rowGap(tester), 8);
        await _pump(tester, _fourWidget(position: _vertical), theme: theme);
        expect(_verticalGap(tester, _Role.negative, _Role.tertiary), 8);
      });

      testWidgets('the gaps follow the theme space tokens of the window '
          'size', (tester) async {
        final theme = fakeTheme.copyWith(
          space: {
            ...fakeTheme.space,
            'md': StratumByWindowSize(const {
              WindowSize.mobile: FixedDimension(16),
              WindowSize.desktop: FixedDimension(24),
            }),
          },
        );
        await _pump(tester, _widget(), theme: theme);
        expect(_gap(tester, _Role.secondary, _Role.primary), 16);
        await _pump(tester, _widget(), width: _desktopWidth, theme: theme);
        expect(_gap(tester, _Role.secondary, _Role.primary), 24);
      });

      testWidgets('the gaps follow the theme the bar names by themeMode', (
        tester,
      ) async {
        tester.view
          ..physicalSize = const Size(_mobileWidth, 900)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          StratumThemeApplication(
            themes: StratumThemeSet(
              light: fakeTheme,
              dark: _themeWithGaps(md: 24, sm: 8),
            ),
            themeMode: ThemeMode.light,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: SizedBox(
                  width: _mobileWidth,
                  child: StratumBottomActions(
                    secondaryButton: _button(_Role.secondary, null),
                    primaryButton: _button(_Role.primary, null),
                    themeMode: ThemeMode.dark,
                  ),
                ),
              ),
            ),
          ),
        );
        expect(_gap(tester, _Role.secondary, _Role.primary), 24);
      });

      testWidgets('the default theme gaps are 16 between actions and 12 '
          'between rows and in a column', (tester) async {
        await _pump(tester, _widget());
        expect(_gap(tester, _Role.secondary, _Role.primary), 16);
        await _pump(tester, _fourWidget());
        expect(_rowGap(tester), 12);
        await _pump(tester, _fourWidget(position: _vertical));
        expect(_verticalGap(tester, _Role.negative, _Role.tertiary), 12);
      });

      testWidgets('custom style gaps win over the theme gaps', (tester) async {
        await _pump(
          tester,
          _widget(customStyle: const StratumBottomActionsStyle(spacing: 30)),
          theme: _themeWithGaps(md: 24, sm: 8),
        );
        expect(_gap(tester, _Role.secondary, _Role.primary), 30);
      });
    });

    group('size', () {
      StratumBottomActions sized({
        WidgetSize? size,
        Set<_Role> roles = const {
          _Role.negative,
          _Role.tertiary,
          _Role.secondary,
          _Role.primary,
        },
        StratumBottomActionsPosition position =
            StratumBottomActionsPosition.horizontalResponsive,
        double? customWidth,
        double? customHeight,
      }) => StratumBottomActions(
        negativeButton: roles.contains(_Role.negative)
            ? _button(_Role.negative, null)
            : null,
        tertiaryButton: roles.contains(_Role.tertiary)
            ? _button(_Role.tertiary, null)
            : null,
        secondaryButton: roles.contains(_Role.secondary)
            ? _button(_Role.secondary, null)
            : null,
        primaryButton: roles.contains(_Role.primary)
            ? _button(_Role.primary, null)
            : null,
        position: position,
        size: size,
        customWidth: customWidth,
        customHeight: customHeight,
      );

      const pair = {_Role.secondary, _Role.primary};

      /// Runs [body] on a desktop platform, whose tap target does not grow a
      /// small button's box, and restores the platform before it returns.
      Future<void> onDesktop(Future<void> Function() body) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        try {
          await body();
        } finally {
          debugDefaultTargetPlatformOverride = null;
        }
      }

      testWidgets("size: a bar with no size keeps each button's own size and "
          'draws the large gaps', (tester) async {
        await onDesktop(() async {
          await _pump(tester, sized(roles: pair));
          expect(
            tester.getSize(_action(_Role.primary)).height,
            StratumButtonMetrics.of(WidgetSize.medium).height,
          );
          expect(_gap(tester, _Role.secondary, _Role.primary), 16);
          await _pump(tester, sized(), width: 200);
          expect(_rowGap(tester), 12);
          await _pump(tester, sized(position: _vertical));
          expect(_verticalGap(tester, _Role.negative, _Role.tertiary), 12);
        });
      });

      for (final (size, gap, runGap) in const [
        (WidgetSize.huge, 16.0, 12.0),
        (WidgetSize.large, 16.0, 12.0),
        (WidgetSize.medium, 12.0, 8.0),
        (WidgetSize.small, 12.0, 8.0),
      ]) {
        testWidgets('size: ${size.name} gives the buttons the button size of '
            'the same name and the gaps of its row', (tester) async {
          await onDesktop(() async {
            final height = StratumButtonMetrics.of(size).height;
            await _pump(
              tester,
              sized(size: size, roles: pair),
              width: _wideWidth,
            );
            expect(tester.getSize(_action(_Role.primary)).height, height);
            expect(_gap(tester, _Role.secondary, _Role.primary), gap);
            await _pump(tester, sized(size: size), width: 200);
            expect(_rowGap(tester), runGap);
            await _pump(tester, sized(size: size, position: _vertical));
            expect(_verticalGap(tester, _Role.negative, _Role.tertiary), 12);
            expect(tester.getSize(_action(_Role.negative)).height, height);
          });
        });
      }

      testWidgets('size: a slot bar sizes a button that sets no size', (
        tester,
      ) async {
        await onDesktop(() async {
          await _pump(
            tester,
            StratumBottomActions(
              slot: StratumButton(
                key: _slotKey,
                label: 'Slot',
                onPressed: () {},
              ),
              size: WidgetSize.small,
            ),
          );
          expect(
            tester.getSize(find.byKey(_slotKey)).height,
            StratumButtonMetrics.of(WidgetSize.small).height,
          );
        });
      });

      testWidgets('size: a popover opened from the bar keeps the theme default '
          'button size', (tester) async {
        await onDesktop(() async {
          final controller = StratumOverlayController();
          addTearDown(controller.dispose);
          await _pump(
            tester,
            StratumBottomActions(
              size: WidgetSize.huge,
              primaryButton: StratumPopoverContainer(
                triggerLabel: 'More',
                controller: controller,
                popover: StratumPopover(
                  primaryLabel: 'Apply',
                  onPrimaryPressed: () {},
                ),
                child: StratumButton(label: 'Open', onPressed: () {}),
              ),
            ),
          );
          final bar = StratumButtonMetrics.of(WidgetSize.huge).height;
          expect(tester.getSize(find.byType(StratumButton)).height, bar);

          controller.open();
          await tester.pumpAndSettle();

          expect(
            tester.getSize(find.widgetWithText(StratumButton, 'Apply')).height,
            StratumButtonMetrics.of(WidgetSize.medium).height,
          );
        });
      });

      testWidgets('custom size: a customHeight picks the largest button size '
          'that fits it and its gaps', (tester) async {
        await onDesktop(() async {
          await _pump(
            tester,
            sized(roles: pair, customHeight: 44),
            width: _wideWidth,
          );
          expect(
            tester.getSize(_action(_Role.primary)).height,
            StratumButtonMetrics.of(WidgetSize.medium).height,
          );
          expect(_gap(tester, _Role.secondary, _Role.primary), 12);
        });
      });

      testWidgets('custom size: a customWidth sets the width of the bar', (
        tester,
      ) async {
        await _pump(
          tester,
          Align(
            alignment: Alignment.topLeft,
            child: sized(roles: pair, customWidth: 300),
          ),
        );
        expect(tester.getSize(_bar).width, 300);
      });

      testWidgets('size: a button that sets its own size keeps it', (
        tester,
      ) async {
        await _pump(
          tester,
          StratumBottomActions(
            primaryButton: StratumButton(
              key: _keyOf(_Role.primary),
              label: 'Save',
              size: WidgetSize.huge,
              onPressed: () {},
            ),
            size: WidgetSize.small,
          ),
        );
        expect(
          tester.getSize(_action(_Role.primary)).height,
          StratumButtonMetrics.of(WidgetSize.huge).height,
        );
      });
    });
  });
}
