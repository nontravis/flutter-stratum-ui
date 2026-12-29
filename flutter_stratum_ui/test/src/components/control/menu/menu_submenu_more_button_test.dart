import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_visibility.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _triggerKey = Key('trigger');
const _detailKey = Key('detail');
const _detail = 'Project details';

const _alpha = StratumMenuItem.action(label: 'Alpha');
const _omega = StratumMenuItem.action(label: 'Omega');

/// The one control of the popover of 'Project', so it takes focus on opening.
final Widget _popover = StratumInkWell(
  key: _detailKey,
  onTap: () {},
  child: const Text(_detail),
);

StratumMenuItem _project({bool disabled = false, bool hasSubmenu = true}) =>
    StratumMenuItem.action(
      label: 'Project',
      submenu: hasSubmenu
          ? const [
              StratumMenuItem.action(label: 'Mail'),
              StratumMenuItem.action(label: 'Chat'),
            ]
          : null,
      morePopover: _popover,
      moreButtonLabel: 'More about Project',
      disabled: disabled,
    );

/// A group heading with the label, submenu, and more button of [_project].
final StratumMenuItem _projectHeading = StratumMenuItem.groupHeading(
  'Project',
  submenu: const [
    StratumMenuItem.action(label: 'Mail'),
    StratumMenuItem.action(label: 'Chat'),
  ],
  morePopover: _popover,
  moreButtonLabel: 'More about Project',
);

/// 'Project' as an action row or a heading whose popover holds a text field.
StratumMenuItem _projectWithField({
  required bool isHeading,
  required bool hasSubmenu,
}) {
  const submenu = [StratumMenuItem.action(label: 'Mail')];
  const popover = StratumTextInput();
  return isHeading
      ? StratumMenuItem.groupHeading(
          'Project',
          submenu: hasSubmenu ? submenu : null,
          morePopover: popover,
          moreButtonLabel: 'More about Project',
        )
      : StratumMenuItem.action(
          label: 'Project',
          submenu: hasSubmenu ? submenu : null,
          morePopover: popover,
          moreButtonLabel: 'More about Project',
        );
}

Widget _app({
  required StratumOverlayController controller,
  required TextDirection textDirection,
  required List<StratumMenuItem> items,
  double? customHeight,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  home: StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: Directionality(
      textDirection: textDirection,
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: StratumPopupMenu(
          triggerLabel: 'Edit',
          items: items,
          controller: controller,
          customHeight: customHeight,
          child: StratumInkWell(
            key: _triggerKey,
            onTap: () {},
            child: const SizedBox.square(dimension: 48),
          ),
        ),
      ),
    ),
  ),
);

/// Opens the menu of 'Alpha', [project], and 'Omega'; focus lands on 'Alpha'.
Future<StratumOverlayController> _open(
  WidgetTester tester, {
  TextDirection textDirection = TextDirection.ltr,
  StratumMenuItem? project,
  double? customHeight,
}) async {
  final controller = StratumOverlayController();
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    _app(
      controller: controller,
      textDirection: textDirection,
      items: [_alpha, project ?? _project(), _omega],
      customHeight: customHeight,
    ),
  );
  await tester.tap(find.byKey(_triggerKey));
  await tester.pumpAndSettle();
  expect(_hasFocusIn(_row('Alpha')), isTrue);
  return controller;
}

Finder _row(String label) => find.widgetWithText(MenuItemRow, label);

/// The more button of the row [label].
Finder _buttonOf(String label) => find.byWidgetPredicate(
  (widget) =>
      widget is StratumIconButton &&
      widget.semanticLabel == 'More about $label',
);

final Finder _button = _buttonOf('Project');

int get _openMenus => find.byType(MenuList).evaluate().length;

/// The node that holds primary focus is on or inside [target].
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

/// Whether focus is on the row [label] itself, not on its more button.
bool _isRowFocused(String label) =>
    _hasFocusIn(_row(label)) &&
    (_buttonOf(label).evaluate().isEmpty || !_hasFocusIn(_buttonOf(label)));

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await tester.tap(target);
  await tester.pumpAndSettle();
}

/// Moves focus from 'Alpha' to the 'Project' row.
Future<void> _focusProject(WidgetTester tester) async {
  await _key(tester, LogicalKeyboardKey.arrowDown);
  expect(_isRowFocused('Project'), isTrue);
}

/// Moves focus from 'Alpha' to the more button of 'Project'.
Future<void> _focusButton(
  WidgetTester tester, [
  TextDirection textDirection = TextDirection.ltr,
]) async {
  await _focusProject(tester);
  await _key(tester, _towardEnd(textDirection));
  expect(_hasFocusIn(_button), isTrue);
}

/// The arrow key toward the end of the text.
LogicalKeyboardKey _towardEnd(TextDirection direction) =>
    direction == TextDirection.ltr
    ? LogicalKeyboardKey.arrowRight
    : LogicalKeyboardKey.arrowLeft;

/// The arrow key toward the start of the text.
LogicalKeyboardKey _towardStart(TextDirection direction) =>
    direction == TextDirection.ltr
    ? LogicalKeyboardKey.arrowLeft
    : LogicalKeyboardKey.arrowRight;

Future<TestGesture> _mouse(WidgetTester tester) async {
  debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
  addTearDown(() => debugDefaultTargetPlatformOverride = null);
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  return mouse;
}

/// Clicks the more button of 'Project' with [mouse].
Future<void> _clickButton(WidgetTester tester, TestGesture mouse) async {
  final center = tester.getCenter(_button);
  await mouse.moveTo(center);
  await mouse.down(center);
  await mouse.up();
  await tester.pumpAndSettle();
}

/// Moves [mouse] to [position] and leaves it there well past the delay.
Future<void> _restAt(
  WidgetTester tester,
  TestGesture mouse,
  Offset position,
) async {
  await mouse.moveTo(position);
  await tester.pump(menuHoverRest * 2);
  await tester.pumpAndSettle();
}

/// The focus ring [target] draws around itself.
FullWidgetState _ringOf(WidgetTester tester, Finder target) => tester
    .widget<StratumFocusBorder>(
      find
          .descendant(of: target, matching: find.byType(StratumFocusBorder))
          .first,
    )
    .state;

void main() {
  group('a row with a submenu and a more button', () {
    for (final (name, press) in <(String, Future<void> Function(WidgetTester))>[
      ('a tap', (tester) => _tap(tester, find.text('Project'))),
      (
        'Enter',
        (tester) async {
          await _focusProject(tester);
          await _key(tester, LogicalKeyboardKey.enter);
        },
      ),
      (
        'Space',
        (tester) async {
          await _focusProject(tester);
          await _key(tester, LogicalKeyboardKey.space);
        },
      ),
    ]) {
      testWidgets('$name on the row opens the submenu', (tester) async {
        await _open(tester);

        await press(tester);

        expect(_openMenus, 2);
        expect(_isRowFocused('Mail'), isTrue);
        expect(find.text(_detail), findsNothing);
      });
    }

    for (final (name, press) in <(String, Future<void> Function(WidgetTester))>[
      ('a tap', (tester) => _tap(tester, _button)),
      (
        'Enter',
        (tester) async {
          await _focusButton(tester);
          await _key(tester, LogicalKeyboardKey.enter);
        },
      ),
      (
        'Space',
        (tester) async {
          await _focusButton(tester);
          await _key(tester, LogicalKeyboardKey.space);
        },
      ),
    ]) {
      testWidgets('$name on the button opens the popover', (tester) async {
        final controller = await _open(tester);

        await press(tester);

        expect(find.text(_detail), findsOneWidget);
        expect(_openMenus, 1);
        expect(controller.isOpen, isTrue);
      });
    }

    for (final direction in TextDirection.values) {
      testWidgets('keyboard and focus: the arrow toward the end goes from the '
          'row to the button, then opens the submenu, ${direction.name}', (
        tester,
      ) async {
        await _open(tester, textDirection: direction);
        await _focusProject(tester);

        await _key(tester, _towardEnd(direction));

        expect(_hasFocusIn(_button), isTrue);
        expect(_openMenus, 1);

        await _key(tester, _towardEnd(direction));

        expect(_openMenus, 2);
        expect(_isRowFocused('Mail'), isTrue);
      });

      testWidgets('keyboard and focus: the arrow toward the start goes from '
          'the button to the row, ${direction.name}', (tester) async {
        final controller = await _open(tester, textDirection: direction);
        await _focusButton(tester, direction);

        await _key(tester, _towardStart(direction));

        expect(_isRowFocused('Project'), isTrue);
        expect(controller.isOpen, isTrue);
        expect(_openMenus, 1);
      });
    }

    testWidgets('keyboard and focus: on the button of a row inside a submenu, '
        'the arrow toward the start goes to that row, and the next press '
        'closes the submenu', (tester) async {
      await _open(
        tester,
        project: const StratumMenuItem.action(
          label: 'Project',
          submenu: [
            StratumMenuItem.action(
              label: 'Mail',
              submenu: [StratumMenuItem.action(label: 'Inbox')],
              morePopover: Text('Mail details'),
              moreButtonLabel: 'More about Mail',
            ),
          ],
        ),
      );
      await _focusProject(tester);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      await _key(tester, LogicalKeyboardKey.arrowRight);
      expect(_hasFocusIn(_buttonOf('Mail')), isTrue);

      await _key(tester, LogicalKeyboardKey.arrowLeft);

      expect(_isRowFocused('Mail'), isTrue);
      expect(_openMenus, 2);

      await _key(tester, LogicalKeyboardKey.arrowLeft);

      expect(_openMenus, 1);
      expect(_isRowFocused('Project'), isTrue);
    });

    for (final (name, key) in [
      ('Esc', LogicalKeyboardKey.escape),
      ('the arrow toward the start', LogicalKeyboardKey.arrowLeft),
    ]) {
      testWidgets('keyboard and focus: closing the submenu returns focus to '
          'the row, opened from the button and closed by $name', (
        tester,
      ) async {
        await _open(tester);
        await _focusButton(tester);
        await _key(tester, LogicalKeyboardKey.arrowRight);
        expect(_openMenus, 2);

        await _key(tester, key);

        expect(_openMenus, 1);
        expect(_isRowFocused('Project'), isTrue);
      });
    }

    testWidgets('keyboard and focus: the arrows inside the open popover open '
        'no submenu', (tester) async {
      await _open(tester);
      await _tap(tester, _button);
      expect(_hasFocusIn(find.byKey(_detailKey)), isTrue);

      for (final key in [
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowLeft,
      ]) {
        await _key(tester, key);

        expect(_openMenus, 1);
        expect(find.text(_detail), findsOneWidget);
        expect(_hasFocusIn(find.byKey(_detailKey)), isTrue);
      }
    });

    testWidgets('keyboard and focus: Down Arrow on the button moves to the '
        'next row', (tester) async {
      await _open(tester);
      await _focusButton(tester);

      await _key(tester, LogicalKeyboardKey.arrowDown);

      expect(_isRowFocused('Omega'), isTrue);
      expect(find.text(_detail), findsNothing);
    });

    testWidgets('the popover and the submenu never show together', (
      tester,
    ) async {
      await _open(tester);
      await _tap(tester, find.text('Project'));
      expect(_openMenus, 2);

      await _tap(tester, _button);

      expect(find.text(_detail), findsOneWidget);
      expect(_openMenus, 1);

      await _tap(tester, find.text('Project'));

      expect(find.text(_detail), findsNothing);
      expect(_openMenus, 2);
      expect(_isRowFocused('Mail'), isTrue);
    });

    testWidgets('screen reader: reads the row as a menu item that is '
        'collapsed, then expanded, and then the button by its label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _open(tester);
      final row = find.bySemanticsLabel('Project');

      expect(
        tester.getSemantics(row),
        isSemantics(
          label: 'Project',
          role: SemanticsRole.menuItem,
          hasExpandedState: true,
          isExpanded: false,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('More about Project')),
        isSemantics(label: 'More about Project', isButton: true),
      );
      expect(
        tester.semantics
            .simulatedAccessibilityTraversal()
            .map((node) => node.label)
            .where((label) => label.contains('Project')),
        ['Project', 'More about Project'],
      );

      await _tap(tester, find.text('Project'));

      expect(
        tester.getSemantics(row.first),
        isSemantics(
          label: 'Project',
          role: SemanticsRole.menuItem,
          hasExpandedState: true,
          isExpanded: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a disabled row with both parts draws its caret and takes no '
        'focus', (tester) async {
      await _open(tester, project: _project(disabled: true));
      expect(
        find.descendant(
          of: _row('Project'),
          matching: find.byType(StratumCaret),
        ),
        findsOneWidget,
      );
      expect(_button, findsNothing);

      await _key(tester, LogicalKeyboardKey.arrowDown);

      expect(_isRowFocused('Omega'), isTrue);
    });
  });

  for (final (kind, project) in [
    ('an action row', _project()),
    ('a heading', _projectHeading),
  ]) {
    group('the pointer on the more button of $kind with a submenu', () {
      testWidgets('opens no submenu at rest, and focus follows it to the row', (
        tester,
      ) async {
        final mouse = await _mouse(tester);
        await _open(tester, project: project);

        await _restAt(tester, mouse, tester.getCenter(_button));

        expect(_openMenus, 1);
        expect(_isRowFocused('Project'), isTrue);
      });

      testWidgets('leaves the open submenu open at rest', (tester) async {
        final mouse = await _mouse(tester);
        await _open(tester, project: project);
        await _restAt(tester, mouse, tester.getCenter(find.text('Project')));
        expect(_openMenus, 2);

        await _restAt(tester, mouse, tester.getCenter(_button));

        expect(_openMenus, 2);
      });

      testWidgets('starts the rest that opens the submenu once it moves onto '
          'the rest of the row', (tester) async {
        final mouse = await _mouse(tester);
        await _open(tester, project: project);
        await _restAt(tester, mouse, tester.getCenter(_button));

        await mouse.moveTo(tester.getCenter(find.text('Project')));
        await tester.pump(menuHoverRest - const Duration(milliseconds: 1));
        expect(_openMenus, 1);
        await tester.pump(const Duration(milliseconds: 1));
        await tester.pumpAndSettle();

        expect(_openMenus, 2);
      });

      testWidgets('opens nothing after it leaves the rest of the row before '
          'the delay ends', (tester) async {
        final mouse = await _mouse(tester);
        await _open(tester, project: project);

        await mouse.moveTo(tester.getCenter(find.text('Project')));
        await tester.pump(menuHoverRest ~/ 2);
        await _restAt(tester, mouse, tester.getCenter(_button));

        expect(_openMenus, 1);
        expect(_isRowFocused('Project'), isTrue);
      });

      for (final platform in [
        TargetPlatform.iOS,
        TargetPlatform.android,
        TargetPlatform.macOS,
      ]) {
        for (final direction in TextDirection.values) {
          testWidgets('is on it over its whole tap area and no further, '
              '${platform.name}, ${direction.name}', (tester) async {
            final mouse = await _mouse(tester);
            debugDefaultTargetPlatformOverride = platform;
            await _open(tester, project: project, textDirection: direction);
            final area = tester
                .getRect(_button)
                .intersect(tester.getRect(_row('Project')));

            for (final inside in [
              area.topLeft + const Offset(1, 1),
              area.bottomRight - const Offset(1, 1),
            ]) {
              await _restAt(tester, mouse, inside);

              expect(_openMenus, 1, reason: '$inside in $area');
            }
            for (final outside in [
              area.centerLeft - const Offset(1, 0),
              area.centerRight + const Offset(1, 0),
            ]) {
              await _restAt(tester, mouse, outside);

              expect(_openMenus, 2, reason: '$outside beside $area');
              await _key(tester, LogicalKeyboardKey.escape);
              await _restAt(tester, mouse, area.center);
              expect(_openMenus, 1);
            }
          });
        }
      }
    });
  }

  for (final isHeading in [false, true]) {
    for (final gainsSubmenu in [true, false]) {
      testWidgets('the open popover of ${isHeading ? 'a heading' : 'a row'} '
          'that ${gainsSubmenu ? 'gains' : 'loses'} its submenu keeps the '
          'typed text and focus', (tester) async {
        StratumMenuItem project({required bool hasSubmenu}) =>
            _projectWithField(isHeading: isHeading, hasSubmenu: hasSubmenu);
        final controller = await _open(
          tester,
          project: project(hasSubmenu: !gainsSubmenu),
        );
        await _tap(tester, _button);
        final field = find.byType(EditableText);
        await tester.enterText(field, 'draft');
        await tester.pumpAndSettle();
        expect(_hasFocusIn(field), isTrue);

        await tester.pumpWidget(
          _app(
            controller: controller,
            textDirection: TextDirection.ltr,
            items: [
              _alpha,
              project(hasSubmenu: gainsSubmenu),
              _omega,
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.descendant(
            of: _row('Project'),
            matching: find.byType(StratumCaret),
          ),
          gainsSubmenu ? findsOneWidget : findsNothing,
        );
        expect(find.text('draft'), findsOneWidget);
        expect(_hasFocusIn(field), isTrue);
      });
    }
  }

  for (final (time, before) in [
    ('after', menuHoverRest * 2),
    ('during', menuHoverRest ~/ 4),
  ]) {
    testWidgets('a scroll $time the rest that moves the more button from under '
        'a still pointer opens no submenu until the pointer moves', (
      tester,
    ) async {
      final mouse = await _mouse(tester);
      await _open(tester, customHeight: 100);
      final position = tester
          .state<ScrollableState>(
            find
                .ancestor(
                  of: _row('Project'),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
      final pointer = tester.getRect(_button).bottomCenter - const Offset(0, 1);
      await mouse.moveTo(pointer);
      await tester.pump(before);

      position.jumpTo(position.pixels + 4);
      await tester.pump(menuHoverRest * 2);
      await tester.pumpAndSettle();
      expect(tester.getRect(_row('Project')).contains(pointer), isTrue);
      expect(tester.getRect(_button).contains(pointer), isFalse);
      expect(_openMenus, 1);

      await _restAt(tester, mouse, pointer + const Offset(1, 0));

      expect(_openMenus, 2);
    });
  }

  testWidgets('a scroll during the rest that moves the more button under a '
      'still pointer opens no submenu', (tester) async {
    final mouse = await _mouse(tester);
    await _open(tester, customHeight: 100);
    final position = tester
        .state<ScrollableState>(
          find
              .ancestor(of: _row('Project'), matching: find.byType(Scrollable))
              .first,
        )
        .position;
    final pointer = tester.getRect(_button).bottomCenter - const Offset(0, 1);
    position.jumpTo(4);
    await tester.pumpAndSettle();
    expect(tester.getRect(_button).contains(pointer), isFalse);
    await mouse.moveTo(pointer);
    await tester.pump(menuHoverRest ~/ 4);

    position.jumpTo(0);
    await tester.pump(menuHoverRest * 2);
    await tester.pumpAndSettle();

    expect(tester.getRect(_button).contains(pointer), isTrue);
    expect(_openMenus, 1);
  });

  testWidgets('the pointer that moves from the more button onto the row leaves '
      "the button's popover open and opens no submenu", (tester) async {
    final mouse = await _mouse(tester);
    await _open(tester);
    await _clickButton(tester, mouse);

    await _restAt(tester, mouse, tester.getCenter(find.text('Project')));

    expect(find.text(_detail), findsOneWidget);
    expect(_hasFocusIn(find.byKey(_detailKey)), isTrue);
    expect(_openMenus, 1);
  });

  testWidgets('the pointer that opens the submenu from the more button draws '
      'no focus ring on the row', (tester) async {
    FocusVisibility.resetForTesting();
    final mouse = await _mouse(tester);
    await _open(tester);
    await _restAt(tester, mouse, tester.getCenter(_button));
    await _key(tester, LogicalKeyboardKey.arrowRight);
    expect(_hasFocusIn(_button), isTrue);

    await _restAt(tester, mouse, tester.getCenter(find.text('Project')));

    expect(_openMenus, 2);
    expect(_isRowFocused('Project'), isTrue);
    expect(_ringOf(tester, _row('Project')), FullWidgetState.normal);
  });

  for (final hasSubmenu in [true, false]) {
    group('a row with a more button and '
        '${hasSubmenu ? 'a submenu' : 'no submenu'}', () {
      testWidgets('a quick click on the button keeps its popover', (
        tester,
      ) async {
        final mouse = await _mouse(tester);
        await _open(tester, project: _project(hasSubmenu: hasSubmenu));

        await mouse.moveTo(tester.getCenter(find.text('Project')));
        await tester.pump(menuHoverRest ~/ 4);
        await mouse.moveTo(tester.getCenter(_button));
        await mouse.down(tester.getCenter(_button));
        await mouse.up();
        // The popover takes focus on its first frame, before the rest ends.
        await tester.pump();
        await tester.pump();
        expect(_hasFocusIn(find.byKey(_detailKey)), isTrue);
        await tester.pump(menuHoverRest * 2);
        await tester.pumpAndSettle();

        expect(find.text(_detail), findsOneWidget);
        expect(_openMenus, 1);
        expect(_hasFocusIn(find.byKey(_detailKey)), isTrue);
      });

      for (final (name, reach)
          in <(String, Future<void> Function(WidgetTester, TestGesture))>[
            (
              'an arrow',
              (tester, _) => _key(tester, LogicalKeyboardKey.arrowRight),
            ),
            (
              'a click and Esc',
              (tester, mouse) async {
                await _clickButton(tester, mouse);
                await _key(tester, LogicalKeyboardKey.escape);
              },
            ),
          ]) {
        testWidgets('the focus ring draws once an arrow brings focus back from '
            'the button to a row the pointer rested on, reached by $name', (
          tester,
        ) async {
          FocusVisibility.resetForTesting();
          final mouse = await _mouse(tester);
          await _open(tester, project: _project(hasSubmenu: hasSubmenu));
          await _key(tester, LogicalKeyboardKey.arrowDown);
          await mouse.moveTo(tester.getCenter(find.text('Project')));
          await tester.pump(menuHoverRest);
          await tester.pumpAndSettle();
          expect(_ringOf(tester, _row('Project')), FullWidgetState.normal);

          await reach(tester, mouse);
          expect(_hasFocusIn(_button), isTrue);
          await _key(tester, LogicalKeyboardKey.arrowLeft);

          expect(_isRowFocused('Project'), isTrue);
          expect(_ringOf(tester, _row('Project')), FullWidgetState.focused);
        });
      }

      testWidgets('keyboard and focus: Esc after a click on the button returns '
          'focus to the button', (tester) async {
        final mouse = await _mouse(tester);
        final controller = await _open(
          tester,
          project: _project(hasSubmenu: hasSubmenu),
        );

        await _clickButton(tester, mouse);
        expect(find.text(_detail), findsOneWidget);
        await _key(tester, LogicalKeyboardKey.escape);

        expect(find.text(_detail), findsNothing);
        expect(_hasFocusIn(_button), isTrue);
        expect(controller.isOpen, isTrue);
      });

      testWidgets('keyboard and focus: a second click on the button closes the '
          'popover and leaves focus on the button with no focus ring', (
        tester,
      ) async {
        FocusVisibility.resetForTesting();
        final mouse = await _mouse(tester);
        await _open(tester, project: _project(hasSubmenu: hasSubmenu));

        await _clickButton(tester, mouse);
        await _clickButton(tester, mouse);

        expect(find.text(_detail), findsNothing);
        expect(_hasFocusIn(_button), isTrue);
        expect(_ringOf(tester, _button), FullWidgetState.normal);
      });
    });
  }
}
