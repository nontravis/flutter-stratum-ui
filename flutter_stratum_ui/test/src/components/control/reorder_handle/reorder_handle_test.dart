import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/reorderable_list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/reorder_handle/reorder_handle.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _itemExtent = 56.0;

/// The handle of item [id].
Finder _handle(int id) => find.byKey(ValueKey('handle $id'));

/// The item [id], the box its handle sits in.
Finder _item(int id) => find.byKey(ValueKey('item $id'));

Finder get _menu => find.byType(MenuList);

/// The handle an item builds for [id]; the default is a plain handle.
typedef _HandleBuilder = Widget Function(int id);

Widget _plainHandle(int id) =>
    StratumReorderHandle(key: ValueKey('handle $id'));

/// A reorderable list of [count] items, 200 px along its axis so five items
/// overflow it, each item a [_itemExtent] px row that ends in its handle.
class _Harness extends StatefulWidget {
  const new({
    super.key,
    this.count = 5,
    this.reverse = false,
    this.axis = Axis.vertical,
    this.itemsController,
    this.handle = _plainHandle,
  });

  final int count;
  final bool reverse;
  final Axis axis;
  final ReorderableItemsController? itemsController;
  final _HandleBuilder handle;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  late final List<int> ids = [for (var i = 0; i < widget.count; i++) i];
  final moves = <(int, int)>[];
  final events = <String>[];

  /// Removes the id at [index], through the items controller when one is
  /// given so the item animates out.
  void remove(int index) {
    setState(() => ids.removeAt(index));
    widget.itemsController?.removeItem(index);
  }

  @override
  Widget build(BuildContext context) {
    final isVertical = widget.axis == Axis.vertical;
    return SizedBox(
      width: isVertical ? 240 : 200,
      height: 200,
      child: ReorderableListViewLayout.builder(
        scrollDirection: widget.axis,
        reverse: widget.reverse,
        longPressDrag: false,
        itemsController: widget.itemsController,
        itemCount: ids.length,
        onReorderStart: (index) => events.add('start $index'),
        onReorderEnd: (index) => events.add('end $index'),
        onReorderItem: (from, to) => setState(() {
          moves.add((from, to));
          ids.insert(to, ids.removeAt(from));
        }),
        itemBuilder: (context, index) => SizedBox(
          key: ValueKey('item ${ids[index]}'),
          width: isVertical ? null : 90,
          height: _itemExtent,
          child: Row(
            children: [
              const Expanded(child: SizedBox()),
              widget.handle(ids[index]),
            ],
          ),
        ),
      ),
    );
  }
}

_HarnessState _harness(WidgetTester tester) =>
    tester.state<_HarnessState>(find.byType(_Harness));

/// A list that faces one screen direction, with the names its one-slot moves
/// read there.
class _Facing {
  const new(
    this.name,
    this.harness,
    this.textDirection, {
    required this.previous,
    required this.next,
  });

  final String name;
  final _Harness harness;
  final TextDirection textDirection;

  /// The name of the move to the slot before the item.
  final String previous;

  /// The name of the move to the slot after the item.
  final String next;

  @override
  String toString() => name;
}

/// [child] in an app with an overlay, localizations, and the default keys,
/// on the page background of [theme], else [fakeTheme].
Widget _app(
  Widget child, {
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) {
  final data = theme ?? fakeTheme;
  return MaterialApp(
    home: Material(
      child: themedHost(
        ColoredBox(color: data.color.background.defaults.normal, child: child),
        theme: data,
        textDirection: textDirection,
      ),
    ),
  );
}

/// [child] in an app under the package default's high-contrast light theme.
Widget _highContrastApp(Widget child) => MaterialApp(
  home: Material(
    child: StratumThemeApplication(
      themes: defaultThemeSet,
      themeMode: ThemeMode.light,
      highContrast: StratumHighContrastMode.on,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Center(child: child),
      ),
    ),
  ),
);

/// Whether the primary focus sits in [finder]'s subtree.
bool _hasFocusIn(WidgetTester tester, Finder finder) {
  final target = tester.element(finder);
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  if (focused == target) return true;
  var isInside = false;
  focused.visitAncestorElements((element) {
    isInside = element == target;
    return !isInside;
  });
  return isInside;
}

/// Opens the menu of item [id]'s handle by a tap.
Future<void> _openMenu(WidgetTester tester, int id) async {
  await tester.tap(_handle(id));
  await tester.pumpAndSettle();
}

/// The labels of the screen-reader move actions of item [id].
Set<String> _moveActions(WidgetTester tester, int id) => {
  for (final actionId
      in tester
              .getSemantics(_item(id))
              .getSemanticsData()
              .customSemanticsActionIds ??
          const <int>[])
    CustomSemanticsAction.getAction(actionId)!.label!,
};

/// The labels of the menu's rows.
Set<String> _menuLabels(WidgetTester tester) => {
  for (final text in tester.widgetList<Text>(
    find.descendant(of: _menu, matching: find.byType(Text)),
  ))
    text.data!,
};

/// The glyph each menu row draws, in row order, as the screen shows it: a
/// left or right arrow that mirrors under right-to-left text counts as the
/// side it then points to.
List<IconData> _drawnGlyphs(WidgetTester tester, TextDirection direction) => [
  for (final icon in tester.widgetList<Icon>(
    find.descendant(of: _menu, matching: find.byType(Icon)),
  ))
    if (direction == TextDirection.rtl && icon.icon!.matchTextDirection)
      _mirrored[icon.icon!] ?? icon.icon!
    else
      icon.icon!,
];

final _mirrored = <IconData, IconData>{
  PhosphorIconsRegular.arrowLeft: PhosphorIconsRegular.arrowRight,
  PhosphorIconsRegular.arrowRight: PhosphorIconsRegular.arrowLeft,
  PhosphorIconsRegular.arrowLineLeft: PhosphorIconsRegular.arrowLineRight,
  PhosphorIconsRegular.arrowLineRight: PhosphorIconsRegular.arrowLineLeft,
};

/// The color of the ring the handle's tap surface paints, the last
/// `drawDRRect` under it.
Color _ringColor(WidgetTester tester, int id) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(
        of: _handle(id),
        matching: find.byType(StratumFocusBorder),
      ),
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        color = arguments.whereType<Paint>().single.color;
      }
      return true;
    }),
  );
  return color;
}

Color _glyphColor(WidgetTester tester, int id) => tester
    .widget<Icon>(find.descendant(of: _handle(id), matching: find.byType(Icon)))
    .color!;

/// Runs [body] with [defaultTargetPlatform] overridden to [platform],
/// restored before this returns.
Future<void> _withTargetPlatform(
  TargetPlatform platform,
  Future<void> Function() body,
) async {
  debugDefaultTargetPlatformOverride = platform;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

void main() {
  group('StratumReorderHandle', () {
    testWidgets('the first handle menu lists only the moves toward the end', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const _Harness()));
      await _openMenu(tester, 0);

      expect(_menuLabels(tester), {'Move down', 'Move to the end'});
    });

    final directions = ValueVariant<_Facing>({
      const _Facing(
        'reversed',
        _Harness(count: 3, reverse: true),
        TextDirection.ltr,
        previous: 'Move down',
        next: 'Move up',
      ),
      const _Facing(
        'horizontal left to right',
        _Harness(count: 3, axis: Axis.horizontal),
        TextDirection.ltr,
        previous: 'Move left',
        next: 'Move right',
      ),
      const _Facing(
        'horizontal right to left',
        _Harness(count: 3, axis: Axis.horizontal),
        TextDirection.rtl,
        previous: 'Move right',
        next: 'Move left',
      ),
      const _Facing(
        'horizontal reversed left to right',
        _Harness(count: 3, axis: Axis.horizontal, reverse: true),
        TextDirection.ltr,
        previous: 'Move right',
        next: 'Move left',
      ),
      const _Facing(
        'horizontal reversed right to left',
        _Harness(count: 3, axis: Axis.horizontal, reverse: true),
        TextDirection.rtl,
        previous: 'Move left',
        next: 'Move right',
      ),
    });
    testWidgets("names the menu's moves by screen direction, as the item's "
        'screen-reader actions read, and the previous-slot entry moves the '
        'item toward the start', (tester) async {
      final handle = tester.ensureSemantics();
      final facing = directions.currentValue!;
      await tester.pumpWidget(
        _app(facing.harness, textDirection: facing.textDirection),
      );
      final actions = _moveActions(tester, 1);
      await _openMenu(tester, 1);

      expect(_menuLabels(tester), {
        'Move to the start',
        facing.previous,
        facing.next,
        'Move to the end',
      });
      expect(_menuLabels(tester), actions);
      await tester.tap(find.text(facing.previous));
      await tester.pumpAndSettle();
      expect(_harness(tester).moves, [(1, 0)]);
      handle.dispose();
    }, variant: directions);

    final glyphs = ValueVariant<(_Harness, TextDirection, List<IconData>)>({
      (
        const _Harness(count: 3),
        TextDirection.ltr,
        [
          PhosphorIconsRegular.arrowLineUp,
          PhosphorIconsRegular.arrowUp,
          PhosphorIconsRegular.arrowDown,
          PhosphorIconsRegular.arrowLineDown,
        ],
      ),
      (
        const _Harness(count: 3, reverse: true),
        TextDirection.ltr,
        [
          PhosphorIconsRegular.arrowLineDown,
          PhosphorIconsRegular.arrowDown,
          PhosphorIconsRegular.arrowUp,
          PhosphorIconsRegular.arrowLineUp,
        ],
      ),
      (
        const _Harness(count: 3, axis: Axis.horizontal),
        TextDirection.ltr,
        [
          PhosphorIconsRegular.arrowLineLeft,
          PhosphorIconsRegular.arrowLeft,
          PhosphorIconsRegular.arrowRight,
          PhosphorIconsRegular.arrowLineRight,
        ],
      ),
      (
        const _Harness(count: 3, axis: Axis.horizontal),
        TextDirection.rtl,
        [
          PhosphorIconsRegular.arrowLineRight,
          PhosphorIconsRegular.arrowRight,
          PhosphorIconsRegular.arrowLeft,
          PhosphorIconsRegular.arrowLineLeft,
        ],
      ),
    });
    testWidgets('each move in the menu shows an arrow toward the screen side '
        'the item moves to, whatever the list order or text direction', (
      tester,
    ) async {
      final (harness, direction, expected) = glyphs.currentValue!;
      await tester.pumpWidget(_app(harness, textDirection: direction));
      await _openMenu(tester, 1);

      expect(_drawnGlyphs(tester, direction), expected);
    }, variant: glyphs);

    final closers = ValueVariant<String>({'Escape', 'a tap outside'});
    testWidgets('Escape and a tap outside close the menu with no move and '
        'focus on the same handle', (tester) async {
      await tester.pumpWidget(_app(const _Harness()));
      await _openMenu(tester, 2);
      expect(_menu, findsOneWidget);

      if (closers.currentValue == 'Escape') {
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      } else {
        await tester.tapAt(const Offset(4, 4));
      }
      await tester.pumpAndSettle();

      expect(_menu, findsNothing);
      expect(_harness(tester).moves, isEmpty);
      expect(_hasFocusIn(tester, _handle(2)), isTrue);
    }, variant: closers);

    final pointers = ValueVariant<PointerDeviceKind>({
      PointerDeviceKind.mouse,
      PointerDeviceKind.touch,
    });
    testWidgets('a drag past the slop on the third handle, above the first '
        'item, lands it first and opens no menu', (tester) async {
      await tester.pumpWidget(_app(const _Harness()));
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      final gesture = await tester.startGesture(
        tester.getCenter(_handle(2)),
        kind: pointers.currentValue!,
      );
      await tester.pump();
      for (var step = 0; step < 6; step++) {
        await gesture.moveBy(const Offset(0, -25));
        await tester.pump();
      }
      expect(position.pixels, 0);
      await gesture.up();
      await tester.pumpAndSettle();

      final harness = _harness(tester);
      expect(harness.moves, [(2, 0)]);
      expect(harness.events, ['start 2', 'end 0']);
      expect(_menu, findsNothing);
    }, variant: pointers);

    testWidgets('a press that moves less than the touch slop opens the menu '
        'and fires no drag callback', (tester) async {
      await tester.pumpWidget(_app(const _Harness()));
      final gesture = await tester.startGesture(
        tester.getCenter(_handle(2)),
        kind: pointers.currentValue!,
      );
      await tester.pump();
      await gesture.moveBy(const Offset(0, 3));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(_menu, findsOneWidget);
      expect(_harness(tester).events, isEmpty);
    }, variant: pointers);

    testWidgets('a touch press held past the long-press time, then dragged '
        'past the slop, lifts the item and lands it first', (tester) async {
      await tester.pumpWidget(_app(const _Harness()));
      final gesture = await tester.startGesture(tester.getCenter(_handle(2)));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      for (var step = 0; step < 6; step++) {
        await gesture.moveBy(const Offset(0, -25));
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();

      final harness = _harness(tester);
      expect(harness.moves, [(2, 0)]);
      expect(harness.events, ['start 2', 'end 0']);
    });

    final horizontals = ValueVariant<TextDirection>({
      TextDirection.ltr,
      TextDirection.rtl,
    });
    testWidgets('a drag past the slop on the second handle of a horizontal '
        'list, toward its start, lands it first and scrolls nothing', (
      tester,
    ) async {
      final textDirection = horizontals.currentValue!;
      await tester.pumpWidget(
        _app(
          const _Harness(axis: Axis.horizontal),
          textDirection: textDirection,
        ),
      );
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      final towardStart = textDirection == TextDirection.ltr
          ? const Offset(-25, 0)
          : const Offset(25, 0);
      final gesture = await tester.startGesture(tester.getCenter(_handle(1)));
      await tester.pump();
      for (var step = 0; step < 6; step++) {
        await gesture.moveBy(towardStart);
        await tester.pump();
      }
      expect(position.pixels, 0);
      await gesture.up();
      await tester.pumpAndSettle();

      final harness = _harness(tester);
      expect(harness.moves, [(1, 0)]);
      expect(harness.events, ['start 1', 'end 0']);
    }, variant: horizontals);

    testWidgets('a drag on the handle whose menu is open closes the menu once '
        'the item lifts', (tester) async {
      await tester.pumpWidget(_app(const _Harness()));
      await _openMenu(tester, 2);
      expect(_menu, findsOneWidget);

      final gesture = await tester.startGesture(tester.getCenter(_handle(2)));
      await tester.pump();
      for (var step = 0; step < 2; step++) {
        await gesture.moveBy(const Offset(0, -25));
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();

      expect(_harness(tester).events, ['start 2']);
      expect(_menu, findsNothing);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a press whose item leaves the list, then moves past the slop, '
        'throws nothing', (tester) async {
      await tester.pumpWidget(_app(const _Harness()));

      final gesture = await tester.startGesture(tester.getCenter(_handle(2)));
      await tester.pump();
      _harness(tester).remove(2);
      await tester.pump();
      for (var step = 0; step < 2; step++) {
        await gesture.moveBy(const Offset(0, -25));
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 500));

      expect(tester.takeException(), isNull);
      await gesture.up();
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('a drag frame rebuilds no const handle of the list', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(_Harness(handle: (_) => const StratumReorderHandle())),
      );
      final handle = find.descendant(
        of: _item(2),
        matching: find.byType(StratumReorderHandle),
      );
      final gesture = await tester.startGesture(tester.getCenter(handle));
      await tester.pump();
      await gesture.moveBy(const Offset(0, -25));
      await tester.pump();
      expect(_harness(tester).events, ['start 2']);

      var rebuilds = 0;
      debugOnRebuildDirtyWidget = (element, _) {
        if (element.widget is StratumReorderHandle) rebuilds += 1;
      };
      addTearDown(() => debugOnRebuildDirtyWidget = null);
      for (var step = 0; step < 4; step++) {
        await gesture.moveBy(const Offset(0, -10));
        await tester.pump();
      }
      debugOnRebuildDirtyWidget = null;

      expect(rebuilds, 0);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a touch tap on the handle in a scrolled list opens the menu', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const _Harness()));
      tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position
          .jumpTo(60);
      await tester.pump();

      await _openMenu(tester, 3);

      expect(_menu, findsOneWidget);
      expect(_menuLabels(tester), {
        'Move to the start',
        'Move up',
        'Move down',
        'Move to the end',
      });
    });

    testWidgets('a disabled handle opens no menu and starts no drag', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          _Harness(
            handle: (id) => StratumReorderHandle(
              key: ValueKey('handle $id'),
              disabled: true,
            ),
          ),
        ),
      );
      await tester.tap(_handle(2));
      await tester.pumpAndSettle();
      await tester.drag(_handle(2), const Offset(0, -150));
      await tester.pumpAndSettle();

      expect(_menu, findsNothing);
      expect(_harness(tester).events, isEmpty);
      expect(_harness(tester).moves, isEmpty);
    });

    final steps = ValueVariant<(WidgetSize?, Size)>({
      (WidgetSize.tiny, const Size(16, 24)),
      (WidgetSize.small, const Size(20, 32)),
      (null, const Size(24, 40)),
      (WidgetSize.large, const Size(28, 48)),
      (WidgetSize.huge, const Size(32, 56)),
    });
    testWidgets('takes the narrow box of its step in its row, the box its '
        'hover fill paints', (tester) async {
      final (size, box) = steps.currentValue!;
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          _app(
            _Harness(
              handle: (id) =>
                  StratumReorderHandle(key: ValueKey('handle $id'), size: size),
            ),
          ),
        );
        expect(tester.getSize(_handle(2)), box);
        expect(
          tester.getSize(
            find
                .descendant(
                  of: _handle(2),
                  matching: find.byType(StratumFocusBorder),
                )
                .first,
          ),
          box,
        );
      });
    }, variant: steps);

    testWidgets('on Android a touch tap 10 px beside the box opens the menu, '
        'and a drag from there lifts the item', (tester) async {
      await _withTargetPlatform(TargetPlatform.android, () async {
        await tester.pumpWidget(_app(const _Harness()));
        expect(tester.getSize(_handle(2)), const Size(24, 40));
        Offset besideBox() =>
            tester.getRect(_handle(2)).centerLeft - const Offset(10, 0);

        await tester.tapAt(besideBox());
        await tester.pumpAndSettle();
        expect(_menu, findsOneWidget);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();

        final gesture = await tester.startGesture(besideBox());
        await tester.pump();
        for (var step = 0; step < 6; step++) {
          await gesture.moveBy(const Offset(0, -25));
          await tester.pump();
        }
        await gesture.up();
        await tester.pumpAndSettle();
        expect(_harness(tester).events, ['start 2', 'end 0']);
      });
    });

    testWidgets('closes the menu when the list falls to one item', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const _Harness(count: 2)));
      await _openMenu(tester, 1);
      expect(_menu, findsOneWidget);

      _harness(tester).remove(0);
      await tester.pumpAndSettle();

      expect(_menu, findsNothing);
    });

    testWidgets('a handle in an item leaving the list builds inert', (
      tester,
    ) async {
      final controller = ReorderableItemsController();
      await tester.pumpWidget(
        _app(_Harness(count: 3, itemsController: controller)),
      );

      Finder button() => find.descendant(
        of: _handle(1),
        matching: find.byType(StratumIconButton),
      );
      expect(tester.widget<StratumIconButton>(button()).disabled, isFalse);

      _harness(tester).remove(1);
      await tester.pump(const Duration(milliseconds: 20));

      expect(tester.takeException(), isNull);
      expect(tester.widget<StratumIconButton>(button()).disabled, isTrue);
      await tester.pumpAndSettle();
    });

    testWidgets('asserts outside a reorderable list item', (tester) async {
      await tester.pumpWidget(_app(const StratumReorderHandle()));

      expect(tester.takeException(), isA<AssertionError>());
    });

    testWidgets('asserts on an empty label', (tester) async {
      expect(
        () => StratumReorderHandle(semanticLabel: ''),
        throwsA(isA<AssertionError>()),
      );
    });
  });

  group('StratumReorderHandle accessibility gate', () {
    testWidgets('pointer and drag: a tap on the third handle and a pick of the '
        'up move moves the item, closes the menu, and focuses that handle', (
      tester,
    ) async {
      await tester.pumpWidget(_app(const _Harness()));
      await _openMenu(tester, 2);
      await tester.tap(find.text('Move up'));
      await tester.pumpAndSettle();

      expect(_harness(tester).moves, [(2, 1)]);
      expect(_harness(tester).events, isEmpty);
      expect(_menu, findsNothing);
      expect(_hasFocusIn(tester, _handle(2)), isTrue);
    });

    testWidgets('keyboard and focus: Tab reaches each handle in reading '
        'order, Enter and Space open the menu, and the focused look differs '
        'from idle', (tester) async {
      await tester.pumpWidget(_app(const _Harness(count: 3)));
      final idle = _ringColor(tester, 1);
      final reached = <int>[];
      for (var press = 0; press < 8 && reached.length < 2; press++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        for (final id in [0, 1, 2]) {
          if (_hasFocusIn(tester, _handle(id))) reached.add(id);
        }
      }
      expect(reached, [0, 1]);
      await tester.pumpAndSettle();
      expect(_ringColor(tester, 1), isNot(isSameColorAs(idle)));

      for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(_menu, findsOneWidget, reason: key.keyLabel);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(_hasFocusIn(tester, _handle(1)), isTrue);
      }
    });

    testWidgets('screen reader: each handle reads one button node inside its '
        "row, named by the built-in label or the caller's label", (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          _Harness(
            count: 2,
            handle: (id) => StratumReorderHandle(
              key: ValueKey('handle $id'),
              semanticLabel: id == 0 ? 'Move fruit' : null,
            ),
          ),
        ),
      );

      for (final label in ['Reorder', 'Move fruit']) {
        expect(find.bySemanticsLabel(label), findsOneWidget);
        final node = tester.getSemantics(find.bySemanticsLabel(label));
        expect(
          node,
          matchesSemantics(
            label: label,
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasExpandedState: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
      }
      final row = tester.getSemantics(_item(1));
      expect(row.label, isNot(contains('Reorder')));
      handle.dispose();
    });

    testWidgets('screen reader: the handle of a one-item list reads '
        'disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(const _Harness(count: 1)));

      expect(
        tester.getSemantics(find.bySemanticsLabel('Reorder')),
        matchesSemantics(
          label: 'Reorder',
          isButton: true,
          hasEnabledState: true,
          hasExpandedState: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('color-only meaning: the focused handle shows a ring under '
        'high contrast', (tester) async {
      await tester.pumpWidget(_highContrastApp(const _Harness(count: 3)));
      await tester.pumpAndSettle();
      expect(_ringColor(tester, 0).a, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(_hasFocusIn(tester, _handle(0)), isTrue);
      expect(_ringColor(tester, 0).a, greaterThan(0));
    });

    testWidgets('color-only meaning: the handle of a one-item list under high '
        'contrast reads disabled, opens no menu, and starts no drag', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_highContrastApp(const _Harness(count: 1)));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Reorder')),
        matchesSemantics(
          label: 'Reorder',
          isButton: true,
          hasEnabledState: true,
          hasExpandedState: true,
        ),
      );

      await tester.tap(_handle(0));
      await tester.pumpAndSettle();
      await tester.drag(_handle(0), const Offset(0, 60));
      await tester.pumpAndSettle();

      expect(_menu, findsNothing);
      expect(_harness(tester).events, isEmpty);
      handle.dispose();
    });

    testWidgets('mouse cursor: a mouse at rest on the handle shows the grab '
        'cursor on every platform, and the forbidden cursor while disabled', (
      tester,
    ) async {
      for (final platform in TargetPlatform.values) {
        await _withTargetPlatform(platform, () async {
          await tester.pumpWidget(_app(const _Harness()));
          await tester.pump(const Duration(seconds: 1));
          expect(
            await cursorAt(tester, tester.getCenter(_handle(2))),
            SystemMouseCursors.grab,
            reason: platform.name,
          );
          await tester.pumpWidget(_app(_Harness(key: UniqueKey(), count: 1)));
          await tester.pump(const Duration(seconds: 1));
          expect(
            await cursorAt(tester, tester.getCenter(_handle(0))),
            SystemMouseCursors.forbidden,
            reason: platform.name,
          );
        });
      }
    });

    testWidgets('contrast and labels: text contrast and labeled tap targets '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(const _Harness()));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('contrast in every theme: text contrast passes in every '
        'bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      for (final theme in themes) {
        await tester.pumpWidget(_app(const _Harness(), theme: theme));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });

    testWidgets('target size: every target meets the platform size', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(const _Harness()));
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

    for (final (platform, reach) in [
      (TargetPlatform.iOS, 20.0),
      (TargetPlatform.android, 22.0),
    ]) {
      testWidgets(
        'target size: a tiny handle opens its menu from a tap anywhere in '
        'the platform tap target on ${platform.name}',
        (tester) async {
          await _withTargetPlatform(platform, () async {
            await tester.pumpWidget(
              _app(
                _Harness(
                  handle: (id) => StratumReorderHandle(
                    key: ValueKey('handle $id'),
                    size: WidgetSize.tiny,
                  ),
                ),
              ),
            );
            final center = tester.getCenter(_handle(2));
            expect(
              tester
                  .getSize(
                    find.descendant(
                      of: _handle(2),
                      matching: find.byType(StratumIconButton),
                    ),
                  )
                  .width,
              greaterThanOrEqualTo(TapTargetSize.currentMinimum.width),
            );
            await tester.tapAt(center + Offset(-reach, 0));
            await tester.pumpAndSettle();
            expect(_menu, findsOneWidget);
          });
        },
      );
    }

    testWidgets('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _app(const _Harness()),
        ),
      );
      await _openMenu(tester, 2);
      expect(tester.takeException(), isNull);
    });

    testWidgets('reduced motion: the handle adds no motion, so one frame '
        'after a pick the item it passes shows its new slot', (tester) async {
      Widget host() => _app(_Harness(key: UniqueKey()));
      Future<void> pick() async {
        await _openMenu(tester, 2);
        await tester.tap(find.text('Move up'));
      }

      // The target: the item's rect once every animation has settled.
      await tester.pumpWidget(host());
      await pick();
      await tester.pumpAndSettle();
      final target = tester.getRect(_item(1));
      // A fresh, idle tree; then the same pick and one frame.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(host());
      await pick();
      await tester.pump();
      expect(tester.getRect(_item(1)), rectMoreOrLessEquals(target));
      await tester.pumpAndSettle();
    });

    testWidgets('theme look: the glyph differs between the light and dark '
        'themes', (tester) async {
      Future<Color> glyph(StratumThemeData theme) async {
        await tester.pumpWidget(_app(const _Harness(), theme: theme));
        await tester.pumpAndSettle();
        return _glyphColor(tester, 2);
      }

      final light = await glyph(defaultThemeSet.light);
      expect(await glyph(defaultThemeSet.dark!), isNot(isSameColorAs(light)));
    });

    testWidgets('custom style: one set field shows and the others keep the '
        'theme default', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          _app(
            _Harness(
              handle: (id) => StratumReorderHandle(
                key: ValueKey('handle $id'),
                customStyle: const StratumIconButtonCustomStyle(side: 48),
              ),
            ),
          ),
        );
        expect(tester.getSize(_handle(2)), const Size.square(48));
        expect(
          tester.getSize(
            find.descendant(of: _handle(2), matching: find.byType(Icon)),
          ),
          const Size.square(20),
        );
      });
    });
  });
}
