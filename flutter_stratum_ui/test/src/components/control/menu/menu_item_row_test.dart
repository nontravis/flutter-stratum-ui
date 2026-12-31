import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shown_shortcuts.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart'
    show contrastRatio;
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/item_icon_probes.dart';
import '../../display/shortcut/cap_glyph.dart';

const _copy = 'Copy';

const _copyDescription = 'Copies the selection';

/// A destructive or plain row with a description.
StratumMenuItem _described({required bool isDestructive}) =>
    StratumMenuItem.action(
      label: _copy,
      description: _copyDescription,
      isDestructive: isDestructive,
      onPressed: () {},
    );

/// The contrast of a row's description at rest, on hover, and on press, where
/// the design draws it under 4.5: kept and pinned. Every other pair holds 4.5,
/// each in the high contrast themes included.
const _lowDescriptionRatios = <(ThemeMode, bool), List<double>>{
  (ThemeMode.light, false): [3.98, 3.94, 3.91],
  (ThemeMode.light, true): [3.45, 3.39, 3.32],
  (ThemeMode.dark, true): [2.64, 2.55, 2.46],
};

const _controlC = [StratumKey.control(), StratumKey.character('C')];

/// A "copy" shortcut that adds to [runs] when it runs.
StratumKeyboardShortcut _copyShortcut([List<int>? runs]) =>
    StratumKeyboardShortcut(
      id: 'copy',
      keys: _controlC,
      onInvoked: () => runs?.add(1),
    );

/// A menu opened by a trigger under a scope that declares [declared], else
/// the "copy" shortcut, and, with [hasScope] false, under no scope at all.
Widget _app({
  required StratumOverlayController controller,
  required List<StratumMenuItem> items,
  List<StratumKeyboardShortcut>? declared,
  StratumShortcutHintVisibility visibility = .always,
  bool hasScope = true,
  ThemeMode themeMode = ThemeMode.light,
  StratumHighContrastMode highContrast = StratumHighContrastMode.system,
  bool isLazy = false,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: themeMode,
    highContrast: highContrast,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: _scoped(
        declared ?? [_copyShortcut()],
        visibility,
        hasScope,
        Align(
          alignment: Alignment.topLeft,
          child: StratumPopupMenu(
            triggerLabel: 'Edit',
            items: items,
            controller: controller,
            matchesTriggerWidth: isLazy,
            child: StratumInkWell(
              onTap: () {},
              child: SizedBox(width: isLazy ? 320 : 48, height: 48),
            ),
          ),
        ),
      ),
    ),
  ),
);

/// [child] under a scope declaring [declared] with a focus to start from,
/// else, with [hasScope] false, under the setup alone.
Widget _scoped(
  List<StratumKeyboardShortcut> declared,
  StratumShortcutHintVisibility visibility,
  bool hasScope,
  Widget child,
) => ShortcutSetup(
  overrides: const {},
  hintVisibility: visibility,
  child: hasScope
      ? StratumShortcutScope(
          shortcuts: declared,
          child: Focus(autofocus: true, child: child),
        )
      : Focus(autofocus: true, child: child),
);

Finder get _copyRow => find.widgetWithText(MenuItemRow, _copy);

Finder get _pasteRow => find.widgetWithText(MenuItemRow, 'Paste');

/// Whether primary focus sits on or inside [target].
bool _hasFocusIn(Finder target) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return false;
  final element = target.evaluate().single;
  var found = identical(focused, element);
  focused.visitAncestorElements((ancestor) {
    found = found || identical(ancestor, element);
    return !found;
  });
  return found;
}

void main() {
  late StratumOverlayController controller;
  late int pressed;
  late List<int> runs;
  late List<StratumMenuItem> items;

  setUp(() {
    controller = StratumOverlayController();
    pressed = 0;
    runs = [];
    items = [
      StratumMenuItem.action(
        label: _copy,
        shortcut: _copyShortcut(runs),
        onPressed: () => pressed++,
      ),
      const StratumMenuItem.action(label: 'Paste'),
    ];
    addTearDown(controller.dispose);
  });

  Future<void> openMenu(
    WidgetTester tester, {
    List<StratumKeyboardShortcut>? declared,
    StratumShortcutHintVisibility visibility = .always,
  }) async {
    await tester.pumpWidget(
      _app(
        controller: controller,
        items: items,
        declared: declared ?? [_copyShortcut(runs)],
        visibility: visibility,
      ),
    );
    controller.open();
    await tester.pumpAndSettle();
    expect(controller.isOpen, isTrue);
  }

  for (final isLazy in [false, true]) {
    testWidgets('turning high contrast on redraws a destructive description in '
        'an open ${isLazy ? 'lazy ' : ''}menu in full', (tester) async {
      await tester.pumpWidget(
        _app(
          controller: controller,
          items: [_described(isDestructive: true)],
          isLazy: isLazy,
        ),
      );
      controller.open();
      await tester.pumpAndSettle();
      final description = find.text(_copyDescription);
      expect(paintedOpacity(tester, description), 0.6);

      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(highContrast: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpAndSettle();

      expect(paintedOpacity(tester, description), 1);
      expect(
        tester.widget<Text>(description).style?.color,
        defaultThemeSet
            .pick(dark: false, highContrast: true)
            .color
            .text
            .color
            .negative,
      );
    });
  }

  testWidgets('contrast in every theme: the description over the row', (
    tester,
  ) async {
    for (final (mode, highContrast) in [
      (ThemeMode.light, StratumHighContrastMode.off),
      (ThemeMode.dark, StratumHighContrastMode.off),
      (ThemeMode.light, StratumHighContrastMode.on),
      (ThemeMode.dark, StratumHighContrastMode.on),
    ]) {
      for (final isDestructive in [false, true]) {
        await tester.pumpWidget(
          _app(
            controller: controller,
            items: [_described(isDestructive: isDestructive)],
            themeMode: mode,
            highContrast: highContrast,
          ),
        );
        controller.open();
        await tester.pumpAndSettle();
        final description = find.text(_copyDescription);
        final color = StratumTheme.of(tester.element(find.byType(MenuItemRow)))
            .color;
        final popover = color.background.control.popover;
        final style = tester.widget<Text>(description).style!.color!;
        final drawn = style.withValues(
          alpha: style.a * paintedOpacity(tester, description),
        );
        final pinned = highContrast == StratumHighContrastMode.on
            ? null
            : _lowDescriptionRatios[(mode, isDestructive)];
        for (final (index, (name, fill)) in [
          ('rest', popover),
          ('hover', Color.alphaBlend(color.state.hoverLight, popover)),
          ('press', Color.alphaBlend(color.state.pressLight, popover)),
        ].indexed) {
          expect(
            contrastRatio(Color.alphaBlend(drawn, fill), fill),
            pinned == null
                ? greaterThanOrEqualTo(4.5)
                : closeTo(pinned[index], 0.01),
            reason:
                '${mode.name}, high contrast ${highContrast.name}, '
                '${isDestructive ? 'destructive' : 'plain'}, $name',
          );
        }
      }
    }
  });

  group('an action row press', () {
    testWidgets('a tap runs the press action once and closes the menu', (
      tester,
    ) async {
      await openMenu(tester);

      await tester.tap(_copyRow);
      await tester.pumpAndSettle();

      expect(pressed, 1);
      expect(controller.isOpen, isFalse);
    });

    for (final key in [LogicalKeyboardKey.enter, LogicalKeyboardKey.space]) {
      testWidgets('${key.debugName} on the focused row runs the press action '
          'once and closes the menu', (tester) async {
        await openMenu(tester);

        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();

        expect(pressed, 1);
        expect(controller.isOpen, isFalse);
      });
    }

    testWidgets('a row with no press action closes the menu on a press', (
      tester,
    ) async {
      await openMenu(tester);

      await tester.tap(find.widgetWithText(MenuItemRow, 'Paste'));
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
    });

    testWidgets('a row that opens a submenu leaves the menu open on a press', (
      tester,
    ) async {
      items = [
        const StratumMenuItem.action(
          label: 'Share',
          submenu: [StratumMenuItem.action(label: 'Email')],
        ),
        const StratumMenuItem.action(label: 'Paste'),
      ];
      await openMenu(tester);

      await tester.tap(find.widgetWithText(MenuItemRow, 'Share'));
      await tester.pumpAndSettle();

      expect(controller.isOpen, isTrue);
    });

    testWidgets('a disabled row runs nothing and leaves the menu open', (
      tester,
    ) async {
      items = [
        StratumMenuItem.action(
          label: _copy,
          disabled: true,
          onPressed: () => pressed++,
        ),
        const StratumMenuItem.action(label: 'Paste'),
      ];
      await openMenu(tester);

      await tester.tap(_copyRow, warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(pressed, 0);
      expect(controller.isOpen, isTrue);
    });
  });

  group('a selection row press', () {
    late List<bool> changes;

    setUp(() => changes = []);

    StratumMenuItem selection(
      String kind, {
      required bool value,
      bool disabled = false,
    }) => switch (kind) {
      'checkbox' => StratumMenuItem.checkbox(
        label: 'Bold',
        value: value,
        disabled: disabled,
        onChanged: changes.add,
      ),
      'radio' => StratumMenuItem.radio(
        label: 'Bold',
        value: value,
        disabled: disabled,
        onChanged: changes.add,
      ),
      _ => StratumMenuItem.toggle(
        label: 'Bold',
        value: value,
        disabled: disabled,
        onChanged: changes.add,
      ),
    };

    Finder nestedControl(String kind) => switch (kind) {
      'checkbox' => find.byType(StratumCheckbox),
      'radio' => find.byType(StratumRadio<bool>),
      _ => find.byType(StratumToggle),
    };

    for (final kind in ['checkbox', 'toggle']) {
      for (final value in [false, true]) {
        final press = <String, Future<void> Function(WidgetTester)>{
          'a tap': (tester) => tester.tap(find.text('Bold')),
          'a tap on the nested control': (tester) =>
              tester.tapAt(tester.getCenter(nestedControl(kind))),
          'Enter': (tester) => tester.sendKeyEvent(LogicalKeyboardKey.enter),
          'Space': (tester) => tester.sendKeyEvent(LogicalKeyboardKey.space),
        };
        for (final MapEntry(key: how, value: act) in press.entries) {
          testWidgets('a $kind row at $value sends ${!value} on $how and '
              'leaves the menu open', (tester) async {
            items = [selection(kind, value: value)];
            await openMenu(tester);

            await act(tester);
            await tester.pumpAndSettle();

            expect(changes, [!value]);
            expect(controller.isOpen, isTrue);
          });
        }
      }
    }

    for (final kind in ['checkbox', 'radio', 'toggle']) {
      testWidgets('a disabled $kind row sends nothing and leaves the menu '
          'open on a press', (tester) async {
        items = [
          selection(kind, value: false, disabled: true),
          const StratumMenuItem.action(label: 'Paste'),
        ];
        await openMenu(tester);

        await tester.tap(find.text('Bold'), warnIfMissed: false);
        await tester.tap(nestedControl(kind), warnIfMissed: false);
        await tester.pumpAndSettle();

        expect(changes, isEmpty);
        expect(controller.isOpen, isTrue);
      });
    }

    final radioPress = <String, Future<void> Function(WidgetTester)>{
      'a tap on the nested control': (tester) =>
          tester.tapAt(tester.getCenter(nestedControl('radio'))),
      'Space': (tester) => tester.sendKeyEvent(LogicalKeyboardKey.space),
    };
    for (final MapEntry(key: how, value: act) in radioPress.entries) {
      testWidgets('a radio row sends true and closes the menu on $how', (
        tester,
      ) async {
        items = [selection('radio', value: false)];
        await openMenu(tester);

        await act(tester);
        await tester.pumpAndSettle();

        expect(changes, [true]);
        expect(controller.isOpen, isFalse);
      });
    }

    for (final value in [false, true]) {
      testWidgets('a radio row at $value sends true and closes the menu '
          'on a tap', (tester) async {
        items = [selection('radio', value: value)];
        await openMenu(tester);

        await tester.tap(find.text('Bold'));
        await tester.pumpAndSettle();

        expect(changes, [true]);
        expect(controller.isOpen, isFalse);
      });

      testWidgets('a radio row at $value sends true and closes the menu '
          'on Enter', (tester) async {
        items = [selection('radio', value: value)];
        await openMenu(tester);

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();

        expect(changes, [true]);
        expect(controller.isOpen, isFalse);
      });
    }

    for (final kind in ['checkbox', 'radio', 'toggle']) {
      testWidgets('a $kind row gives the menu one Tab stop, none for its '
          'nested control', (tester) async {
        items = [
          selection(kind, value: false),
          const StratumMenuItem.action(label: 'Paste'),
        ];
        await openMenu(tester);

        final scope = FocusManager.instance.primaryFocus!.nearestScope!;
        final stops = scope.traversalDescendants.toList();

        expect(stops, hasLength(2));
        expect(_hasFocusIn(find.widgetWithText(MenuItemRow, 'Bold')), isTrue);
      });
    }
  });

  group('loading rows', () {
    /// Opens the menu with fixed pumps: a running shimmer never settles.
    Future<void> openShimmering(WidgetTester tester) async {
      await tester.pumpWidget(_app(controller: controller, items: items));
      controller.open();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(controller.isOpen, isTrue);
    }

    setUp(() {
      items = const [
        StratumMenuItem.action(label: 'Cut', loading: true),
        StratumMenuItem.action(label: _copy, loading: true),
        StratumMenuItem.action(label: 'Undo', loading: true),
        StratumMenuItem.action(label: 'Paste'),
      ];
    });

    testWidgets('screen reader: three in a row read as one busy node with '
        'the loading label', (tester) async {
      final handle = tester.ensureSemantics();
      await openShimmering(tester);

      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      for (final label in ['Cut', _copy, 'Undo']) {
        expect(find.bySemanticsLabel(label), findsNothing);
      }
      expect(find.bySemanticsLabel('Paste'), findsOneWidget);

      handle.dispose();
    });

    testWidgets('screen reader: a ready row between two runs splits them '
        'into two busy nodes', (tester) async {
      items = const [
        StratumMenuItem.action(label: 'Cut', loading: true),
        StratumMenuItem.action(label: 'Paste'),
        StratumMenuItem.action(label: 'Undo', loading: true),
      ];
      final handle = tester.ensureSemantics();
      await openShimmering(tester);

      expect(find.bySemanticsLabel('Loading'), findsNWidgets(2));

      handle.dispose();
    });

    testWidgets('a row keeps its element while it or a neighbor starts and '
        'stops loading', (tester) async {
      List<StratumMenuItem> rows({required bool cutLoads}) => [
        StratumMenuItem.action(label: 'Cut', loading: cutLoads),
        const StratumMenuItem.action(label: 'Paste'),
        const StratumMenuItem.action(label: 'Undo', disabled: true),
      ];
      items = rows(cutLoads: false);
      await openMenu(tester);
      final cut = tester.element(find.byType(MenuItemRow).first);
      final paste = tester.element(_pasteRow);
      final undo = tester.element(find.widgetWithText(MenuItemRow, 'Undo'));

      await tester.pumpWidget(
        _app(controller: controller, items: rows(cutLoads: true)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.element(find.byType(MenuItemRow).first), same(cut));
      expect(tester.element(_pasteRow), same(paste));
      expect(
        tester.element(find.widgetWithText(MenuItemRow, 'Undo')),
        same(undo),
      );

      await tester.pumpWidget(
        _app(controller: controller, items: rows(cutLoads: false)),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.element(find.byType(MenuItemRow).first), same(cut));
      expect(tester.element(_pasteRow), same(paste));
      expect(
        tester.element(find.widgetWithText(MenuItemRow, 'Undo')),
        same(undo),
      );
    });

    testWidgets('reduced motion: the shimmer stops on the base color', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await openShimmering(tester);

      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('the shimmer runs while motion is allowed', (tester) async {
      await openShimmering(tester);

      expect(tester.hasRunningAnimations, isTrue);
    });
  });

  group('a row shortcut', () {
    Future<void> pressControl(
      WidgetTester tester,
      LogicalKeyboardKey key,
    ) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
    }

    testWidgets('runs from the scope above with the menu closed', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          controller: controller,
          items: items,
          declared: [_copyShortcut(runs)],
        ),
      );
      expect(controller.isOpen, isFalse);

      await pressControl(tester, LogicalKeyboardKey.keyC);

      expect(runs, hasLength(1));
      expect(pressed, 0);
    });

    testWidgets('runs with the menu open and not modal, and closes the menu', (
      tester,
    ) async {
      await openMenu(tester);

      await pressControl(tester, LogicalKeyboardKey.keyC);

      expect(runs, hasLength(1));
      expect(pressed, 0);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('is bound by the scope alone: the row given other keys than '
        'the scope declares runs nothing on its own', (tester) async {
      final scoped = StratumKeyboardShortcut(
        id: 'copy',
        keys: const [StratumKey.control(), StratumKey.character('X')],
        onInvoked: () => runs.add(1),
      );
      await openMenu(tester, declared: [scoped]);
      expect(_hasFocusIn(_copyRow), isTrue);

      await pressControl(tester, LogicalKeyboardKey.keyC);

      expect(runs, isEmpty);
      expect(pressed, 0);
      expect(controller.isOpen, isTrue);

      await pressControl(tester, LogicalKeyboardKey.keyX);

      expect(runs, hasLength(1));
    });

    testWidgets(
      'screen reader: reads after the label as one phrase of its key names',
      (tester) async {
        final handle = tester.ensureSemantics();
        await openMenu(tester);

        expect(find.bySemanticsLabel('Copy, Control C'), findsOneWidget);
        expect(find.bySemanticsLabel('Control C'), findsNothing);

        handle.dispose();
      },
    );

    testWidgets(
      'screen reader: reads no key names while the hint visibility hides the '
      'caps',
      (tester) async {
        final handle = tester.ensureSemantics();
        await openMenu(tester, visibility: .never);

        expect(find.bySemanticsLabel(_copy), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('Control')), findsNothing);

        handle.dispose();
      },
    );

    testWidgets('screen reader: leaves the row name as the only node, with '
        'the badge count and description given no node of their own', (
      tester,
    ) async {
      items = [
        StratumMenuItem.action(
          label: _copy,
          description: 'Copies the selection',
          badge: const StratumMenuItemBadge.count(7),
          shortcut: _copyShortcut(runs),
        ),
        const StratumMenuItem.action(label: 'Paste'),
      ];
      final handle = tester.ensureSemantics();
      await openMenu(tester);

      expect(find.bySemanticsLabel('Copy, Control C'), findsOneWidget);
      expect(find.bySemanticsLabel('7'), findsNothing);
      expect(find.bySemanticsLabel('Copies the selection'), findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Copy, Control C')).hint,
        'Copies the selection',
      );

      handle.dispose();
    });

    testWidgets('a row with a shortcut and no press action runs the shortcut '
        'on a press and closes the menu', (tester) async {
      items = [
        StratumMenuItem.action(label: _copy, shortcut: _copyShortcut(runs)),
        const StratumMenuItem.action(label: 'Paste'),
      ];
      await openMenu(tester);

      await tester.tap(_copyRow);
      await tester.pumpAndSettle();

      expect(runs, hasLength(1));
      expect(controller.isOpen, isFalse);
    });

    testWidgets('a row whose shortcut cannot run and that has no press action '
        'takes no focus, so the arrows pass over it in both directions', (
      tester,
    ) async {
      final off = StratumKeyboardShortcut(
        id: 'cut',
        keys: const [StratumKey.control(), StratumKey.character('X')],
        disabled: true,
        onInvoked: () => runs.add(1),
      );
      items = [
        StratumMenuItem.action(label: _copy, onPressed: () => pressed++),
        StratumMenuItem.action(label: 'Cut', shortcut: off),
        const StratumMenuItem.action(label: 'Paste'),
      ];
      await openMenu(tester, declared: [off]);
      expect(_hasFocusIn(_copyRow), isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();

      expect(_hasFocusIn(_pasteRow), isTrue);
      expect(_hasFocusIn(find.widgetWithText(MenuItemRow, 'Cut')), isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();

      expect(_hasFocusIn(_copyRow), isTrue);
      expect(_hasFocusIn(find.widgetWithText(MenuItemRow, 'Cut')), isFalse);
    });

    testWidgets('the tooltip trigger above hears the shortcut while the row '
        'name holds its key names, and not while loading drops them', (
      tester,
    ) async {
      final shown = ShownShortcuts();
      addTearDown(shown.dispose);
      Widget row({required bool loading}) => themedHost(
        ShownShortcutsScope(
          shortcuts: shown,
          child: _scoped(
            [_copyShortcut()],
            .always,
            true,
            MenuItemRow(
              item: StratumMenuItem.action(
                label: _copy,
                loading: loading,
                shortcut: _copyShortcut(),
              ),
              size: WidgetSize.medium,
            ),
          ),
        ),
      );

      await tester.pumpWidget(row(loading: false));
      await tester.pump();
      expect(shown.shows('copy'), isTrue);

      await tester.pumpWidget(row(loading: true));
      await tester.pump();
      expect(shown.shows('copy'), isFalse);
    });

    testWidgets("a row's caps sink while their keys are down", (tester) async {
      await openMenu(tester);
      double top(String glyph) => tester
          .getTopLeft(find.descendant(of: _copyRow, matching: capGlyph(glyph)))
          .dy;
      final control = top('⌃');
      final c = top('C');

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expect(top('⌃'), greaterThan(control));
      expect(top('C'), c);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    });

    for (final (name, rowDisabled, shortcutDisabled) in [
      ('a disabled row', true, false),
      ('a row whose shortcut is off', false, true),
    ]) {
      testWidgets('the dimmed caps of $name do not sink', (tester) async {
        final shortcut = StratumKeyboardShortcut(
          id: 'copy',
          keys: _controlC,
          disabled: shortcutDisabled,
          onInvoked: () {},
        );
        items = [
          StratumMenuItem.action(
            label: _copy,
            disabled: rowDisabled,
            shortcut: shortcut,
            onPressed: () {},
          ),
        ];
        await openMenu(tester, declared: [shortcut]);
        final glyph = find.descendant(of: _copyRow, matching: capGlyph('⌃'));
        final rest = tester.getTopLeft(glyph).dy;

        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();

        expect(tester.getTopLeft(glyph).dy, rest);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      });
    }
  });

  group('a row under the pointer', () {
    testWidgets('moves focus to a row the pointer rests on', (tester) async {
      await openMenu(tester);
      expect(_hasFocusIn(_copyRow), isTrue);

      await hoverOver(tester, _pasteRow);
      await tester.pump(menuHoverRest);

      expect(_hasFocusIn(_pasteRow), isTrue);
    });

    testWidgets('after the rows change, a resting pointer focuses a live row '
        'and never a row that went', (tester) async {
      await openMenu(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(_pasteRow));

      await tester.pumpWidget(
        _app(
          controller: controller,
          items: const [
            StratumMenuItem.action(label: _copy),
            StratumMenuItem.groupHeading('More'),
            StratumMenuItem.action(label: 'Paste'),
          ],
        ),
      );
      await tester.pump(menuHoverRest * 2);

      expect(tester.takeException(), isNull);
      expect(_hasFocusIn(_copyRow), isTrue);

      await mouse.moveTo(Offset.zero);
      await tester.pump();
      await mouse.moveTo(tester.getCenter(_pasteRow));
      await tester.pump(menuHoverRest);

      expect(_hasFocusIn(_pasteRow), isTrue);
    });

    testWidgets('disposes the focus node of a row that went', (tester) async {
      await openMenu(tester);
      await hoverOver(tester, _pasteRow);
      await tester.pump(menuHoverRest);
      final node = FocusManager.instance.primaryFocus!;
      expect(_hasFocusIn(_pasteRow), isTrue);

      await tester.pumpWidget(_app(controller: controller, items: [items[0]]));
      await tester.pump();

      expect(() => node.addListener(() {}), throwsFlutterError);
    });

    testWidgets('keeps focus on a row when rows are added above it', (
      tester,
    ) async {
      await openMenu(tester);
      expect(_hasFocusIn(_copyRow), isTrue);

      await tester.pumpWidget(
        _app(
          controller: controller,
          items: [
            const StratumMenuItem.action(label: 'Cut'),
            ...items,
          ],
        ),
      );
      await tester.pump();

      expect(_hasFocusIn(_copyRow), isTrue);
    });

    testWidgets('leaves focus where it is when the pointer only passes over '
        'a row', (tester) async {
      await openMenu(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      await mouse.moveTo(tester.getCenter(_pasteRow));
      await tester.pump(menuHoverRest ~/ 2);
      await mouse.moveTo(const Offset(700, 500));
      await tester.pump(menuHoverRest * 2);

      expect(_hasFocusIn(_copyRow), isTrue);
      expect(_hasFocusIn(_pasteRow), isFalse);
    });
  });

  group('a text field row', () {
    late TextEditingController text;
    final field = find.byType(StratumTextInput);

    setUp(() {
      text = TextEditingController();
      addTearDown(text.dispose);
      items = [
        const StratumMenuItem.action(label: 'Apple'),
        StratumMenuItem.textField(controller: text, semanticLabel: 'Search'),
        const StratumMenuItem.action(label: 'Cherry'),
        const StratumMenuItem.action(label: 'Pear'),
      ];
    });

    Future<void> openWithFocusInField(WidgetTester tester) async {
      await openMenu(tester);
      await tester.tap(field);
      await tester.pumpAndSettle();
      expect(_hasFocusIn(field), isTrue);
    }

    testWidgets(
      'takes the typed text and moves focus to no row by type-ahead',
      (tester) async {
        await openWithFocusInField(tester);

        await tester.sendKeyEvent(LogicalKeyboardKey.keyP, character: 'p');
        await tester.enterText(field, 'pe');
        await tester.pumpAndSettle();

        expect(text.text, 'pe');
        expect(_hasFocusIn(field), isTrue);
        expect(_hasFocusIn(find.widgetWithText(MenuItemRow, 'Pear')), isFalse);
      },
    );

    testWidgets('Down Arrow and Up Arrow leave the field for the next and the '
        'previous row', (tester) async {
      await openWithFocusInField(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(_hasFocusIn(find.widgetWithText(MenuItemRow, 'Cherry')), isTrue);

      await tester.tap(field);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(_hasFocusIn(find.widgetWithText(MenuItemRow, 'Apple')), isTrue);
    });

    testWidgets('Left Arrow, Right Arrow, Home, and End stay in the field', (
      tester,
    ) async {
      await openWithFocusInField(tester);

      for (final key in [
        LogicalKeyboardKey.arrowLeft,
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.home,
        LogicalKeyboardKey.end,
      ]) {
        await tester.sendKeyEvent(key);
      }
      await tester.pumpAndSettle();

      expect(_hasFocusIn(field), isTrue);
    });

    testWidgets('screen reader: the field reads its semanticLabel as its own '
        'name, once', (tester) async {
      final handle = tester.ensureSemantics();
      await openMenu(tester);

      expect(find.bySemanticsLabel('Search'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Search')),
        isSemantics(label: 'Search', isTextField: true),
      );

      handle.dispose();
    });
  });
}
