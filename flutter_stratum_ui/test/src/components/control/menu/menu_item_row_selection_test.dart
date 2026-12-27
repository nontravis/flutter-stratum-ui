import 'package:flutter/rendering.dart'
    show RenderAnimatedOpacity, RenderOpacity;
import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/feedback/oval_skeleton/oval_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/item_icon_probes.dart';

enum _Kind { checkbox, radio, toggle }

/// What the design draws at one size step: the row height with and without a
/// description line, the row padding, the content inset, and the padding and
/// box of the checkbox, radio, and toggle slots.
class _Step {
  const new(
    this.size,
    this.height,
    this.heightWithoutDescription,
    this.rowPadding,
    this.contentStart,
    this.boxPadding,
    this.boxSide,
    this.boxSlot,
    this.togglePadding,
    this.toggleBox,
    this.toggleSlot,
    this.labelStart,
  );

  final WidgetSize size;
  final double height;
  final double heightWithoutDescription;
  final double Function(StratumTheme theme) rowPadding;
  final double Function(StratumTheme theme) contentStart;
  final EdgeInsetsDirectional Function(StratumTheme theme) boxPadding;
  final double boxSide;
  final Size boxSlot;
  final EdgeInsetsDirectional Function(StratumTheme theme) togglePadding;
  final Size toggleBox;
  final Size toggleSlot;

  /// The x of a checkbox or radio row's label from the row edge.
  final double labelStart;
}

final List<_Step> _steps = [
  _Step(
    WidgetSize.large,
    66,
    48,
    (t) => t.space.sm,
    (t) => t.space.xs4,
    (t) => EdgeInsetsDirectional.fromSTEB(
      t.space.xs5,
      t.space.xs5,
      t.space.xs4,
      t.space.xs5,
    ),
    20,
    const Size(26, 24),
    (t) => EdgeInsetsDirectional.fromSTEB(
      0,
      t.space.xs5,
      t.space.xs5,
      t.space.xs5,
    ),
    const Size(32, 20),
    const Size(34, 24),
    46,
  ),
  _Step(
    WidgetSize.medium,
    58,
    40,
    (t) => t.space.xs2,
    (t) => 4,
    (t) => EdgeInsetsDirectional.all(t.space.xs4),
    16,
    const Size(24, 24),
    (t) => EdgeInsetsDirectional.fromSTEB(
      0,
      t.space.xs4,
      t.space.xs4,
      t.space.xs4,
    ),
    const Size(28, 16),
    const Size(32, 24),
    40,
  ),
  _Step(
    WidgetSize.small,
    50,
    32,
    (t) => t.space.xs2,
    (t) => 4,
    (t) => EdgeInsetsDirectional.fromSTEB(
      t.space.xs5,
      t.space.xs5,
      0,
      t.space.xs5,
    ),
    12,
    const Size(14, 16),
    (t) => EdgeInsetsDirectional.fromSTEB(
      0,
      t.space.xs5,
      t.space.xs5,
      t.space.xs5,
    ),
    const Size(22, 12),
    const Size(24, 16),
    30,
  ),
];

const _description = 'Copies the text';

/// A description that wraps onto a second line in the rows under test.
const _longDescription =
    'Copies the selection to the clipboard and keeps the menu open after';

/// The "copy" shortcut the rows under test show.
StratumKeyboardShortcut _copyShortcut([List<int>? runs]) =>
    StratumKeyboardShortcut(
      id: 'copy',
      keys: const [StratumKey.command(), StratumKey.character('C')],
      onInvoked: () => runs?.add(1),
    );

StratumMenuItem _item(
  _Kind kind, {
  String label = 'Copy',
  String? description,
  StratumKeyboardShortcut? shortcut,
  StratumMenuItemBadge? badge,
  bool value = false,
  bool disabled = false,
  bool loading = false,
  ValueChanged<bool>? onChanged,
}) => switch (kind) {
  _Kind.checkbox => StratumMenuItem.checkbox(
    label: label,
    description: description,
    shortcut: shortcut,
    badge: badge,
    value: value,
    disabled: disabled,
    loading: loading,
    onChanged: onChanged,
  ),
  _Kind.radio => StratumMenuItem.radio(
    label: label,
    description: description,
    shortcut: shortcut,
    badge: badge,
    value: value,
    disabled: disabled,
    loading: loading,
    onChanged: onChanged,
  ),
  _Kind.toggle => StratumMenuItem.toggle(
    label: label,
    description: description,
    shortcut: shortcut,
    badge: badge,
    value: value,
    disabled: disabled,
    loading: loading,
    onChanged: onChanged,
  ),
};

Finder _controlOf(_Kind kind) => switch (kind) {
  _Kind.checkbox => find.byType(StratumCheckbox),
  _Kind.radio => find.byType(StratumRadio<bool>),
  _Kind.toggle => find.byType(StratumToggle),
};

/// The skeleton the [kind] row draws in place of its control.
Finder _skeletonOf(_Kind kind) => switch (kind) {
  _Kind.checkbox => find.byType(StratumSquareSkeleton),
  _Kind.radio || _Kind.toggle => find.byType(StratumOvalSkeleton),
};

/// The box the control of [kind] paints: its track, or its bordered box.
Finder _paintedBoxOf(_Kind kind) => find
    .descendant(
      of: _controlOf(kind),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox && widget.decoration is StyleDecoration,
      ),
    )
    .first;

/// The product of every fade over the box of the [kind] control, the control's
/// own included; the mark inside the box has a fade of its own, left out.
double _fadeOfControl(WidgetTester tester, _Kind kind) {
  var product = 1.0;
  final mark = find
      .descendant(of: _controlOf(kind), matching: find.byType(ContainerLayout))
      .at(1);
  var node = tester.renderObject(mark).parent;
  while (node != null) {
    if (node is RenderOpacity) product *= node.opacity;
    if (node is RenderAnimatedOpacity) product *= node.opacity.value;
    node = node.parent;
  }
  return product;
}

Widget _host(
  StratumMenuItem item, {
  WidgetSize size = WidgetSize.large,
  TextDirection textDirection = TextDirection.ltr,
  List<int>? runs,
  StratumThemeData? theme,
  double textScale = 1,
}) => themedHost(
  theme: theme,
  textDirection: textDirection,
  ShortcutSetup(
    overrides: const {},
    hintVisibility: .always,
    child: StratumShortcutScope(
      shortcuts: [_copyShortcut(runs)],
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: SizedBox(
            width: 320,
            child: MenuItemRow(item: item, size: size),
          ),
        ),
      ),
    ),
  ),
);

final Finder _row = find.byType(MenuItemRow);

StratumTheme _theme(WidgetTester tester) =>
    StratumTheme.of(tester.element(_row));

int _labeledNodes(WidgetTester tester, String label) {
  var count = 0;
  void visit(SemanticsNode node) {
    if (node.label == label) count++;
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return count;
}

void main() {
  for (final step in _steps) {
    for (final kind in _Kind.values) {
      group('the ${step.size.name} ${kind.name} row', () {
        testWidgets('is ${step.height} px high with a description and '
            '${step.heightWithoutDescription} px without', (tester) async {
          await tester.pumpWidget(
            _host(
              _item(kind, description: _description, onChanged: (_) {}),
              size: step.size,
            ),
          );

          expect(tester.getSize(_row).height, step.height);

          await tester.pumpWidget(
            _host(_item(kind, onChanged: (_) {}), size: step.size),
          );

          expect(tester.getSize(_row).height, step.heightWithoutDescription);
        });

        testWidgets('nests its control at the step of the row', (tester) async {
          await tester.pumpWidget(
            _host(_item(kind, onChanged: (_) {}), size: step.size),
          );

          final size = switch (kind) {
            _Kind.checkbox =>
              tester.widget<StratumCheckbox>(_controlOf(kind)).size,
            _Kind.radio =>
              tester.widget<StratumRadio<bool>>(_controlOf(kind)).size,
            _Kind.toggle => tester.widget<StratumToggle>(_controlOf(kind)).size,
          };

          expect(size, step.size);
        });

        testWidgets('draws the control in the slot the design gives it', (
          tester,
        ) async {
          await tester.pumpWidget(
            _host(_item(kind, onChanged: (_) {}), size: step.size),
          );
          final theme = _theme(tester);
          final rowBox = tester.getRect(_row);
          final control = tester.getRect(_controlOf(kind));
          final rowPadding = step.rowPadding(theme);

          if (kind == _Kind.toggle) {
            final padding = step.togglePadding(theme);

            expect(control.size, step.toggleBox);
            expect(
              control.right,
              rowBox.right - rowPadding - padding.end,
              reason: 'the switch ends the first line',
            );
            expect(control.top, rowBox.top + rowPadding + padding.top);
            expect(padding.horizontal + control.width, step.toggleSlot.width);
            expect(padding.vertical + control.height, step.toggleSlot.height);
          } else {
            final padding = step.boxPadding(theme);

            expect(control.size, Size.square(step.boxSide));
            expect(
              control.left,
              rowBox.left + rowPadding + padding.start,
              reason: 'the control sits beside the whole text column',
            );
            expect(control.top, rowBox.top + rowPadding + padding.top);
            expect(
              tester.getTopLeft(find.text('Copy')).dx,
              control.right +
                  padding.end +
                  theme.space.xs4 +
                  step.contentStart(theme),
            );
            expect(padding.horizontal + control.width, step.boxSlot.width);
            expect(padding.vertical + control.height, step.boxSlot.height);
          }
        });

        testWidgets('dims a disabled row control to 70 % and the label to '
            '40 %, and an enabled row to none', (tester) async {
          await tester.pumpWidget(
            _host(_item(kind, onChanged: (_) {}), size: step.size),
          );

          expect(_fadeOfControl(tester, kind), 1);

          await tester.pumpWidget(
            _host(
              _item(kind, disabled: true, onChanged: (_) {}),
              size: step.size,
            ),
          );
          await tester.pumpAndSettle();

          expect(_fadeOfControl(tester, kind), 0.7);
          expect(paintedOpacity(tester, find.text('Copy')), 0.4);
        });

        testWidgets('owns one focus node and one tap handler, none on the '
            'nested control', (tester) async {
          final changes = <bool>[];
          await tester.pumpWidget(
            _host(_item(kind, onChanged: changes.add), size: step.size),
          );

          final focusable = FocusManager.instance.rootScope.traversalDescendants
              .where((node) => node is! FocusScopeNode && node.canRequestFocus);
          await tester.tapAt(tester.getCenter(_controlOf(kind)));
          await tester.pump();

          expect(focusable, hasLength(1));
          expect(changes, hasLength(1));
        });

        testWidgets('keeps its control in the normal look while the row is '
            'hovered and pressed', (tester) async {
          await tester.pumpWidget(
            _host(_item(kind, value: true, onChanged: (_) {}), size: step.size),
          );
          Decoration look() =>
              tester.widget<DecoratedBox>(_paintedBoxOf(kind)).decoration;
          final normal = look();

          await hoverOver(tester, _row);
          await tester.pumpAndSettle();

          expect(
            paintedFill(tester, _row),
            _theme(tester).color.state.hoverLight,
          );
          expect(look(), normal);

          final press = await pressPart(tester, _row);
          await tester.pump(const Duration(seconds: 1));

          expect(
            paintedFill(tester, _row),
            _theme(tester).color.state.pressLight,
          );
          expect(look(), normal);
          await press.up();
        });

        testWidgets('mirrors its first line under right-to-left text', (
          tester,
        ) async {
          await tester.pumpWidget(
            _host(
              _item(kind, onChanged: (_) {}),
              size: step.size,
              textDirection: TextDirection.rtl,
            ),
          );
          final theme = _theme(tester);
          final rowBox = tester.getRect(_row);
          final control = tester.getRect(_controlOf(kind));
          final rowPadding = step.rowPadding(theme);

          if (kind == _Kind.toggle) {
            final padding = step.togglePadding(theme);

            expect(control.left, rowBox.left + rowPadding + padding.end);
            expect(control.top, rowBox.top + rowPadding + padding.top);
          } else {
            final padding = step.boxPadding(theme);

            expect(control.right, rowBox.right - rowPadding - padding.start);
            expect(
              tester.getTopRight(find.text('Copy')).dx,
              control.left -
                  padding.end -
                  theme.space.xs4 -
                  step.contentStart(theme),
            );
          }
        });

        if (kind != _Kind.toggle) {
          testWidgets('starts the description at the label start edge, the '
              'control beside the whole text column', (tester) async {
            for (final direction in TextDirection.values) {
              await tester.pumpWidget(
                _host(
                  _item(kind, description: _description, onChanged: (_) {}),
                  size: step.size,
                  textDirection: direction,
                ),
              );
              final rowBox = tester.getRect(_row);
              final label = tester.getRect(find.text('Copy'));
              final description = tester.getRect(find.text(_description));
              final isLtr = direction == TextDirection.ltr;

              expect(
                isLtr ? description.left : description.right,
                isLtr ? label.left : label.right,
                reason: '$direction',
              );
              expect(
                isLtr ? label.left - rowBox.left : rowBox.right - label.right,
                step.labelStart,
                reason: '$direction',
              );
              expect(
                tester.getRect(_controlOf(kind)).top,
                lessThan(label.bottom),
                reason: 'the control is top-aligned with the first line',
              );
            }
          });
        }

        if (kind == _Kind.toggle) {
          testWidgets('end the description of a toggle row before the toggle', (
            tester,
          ) async {
            for (final direction in TextDirection.values) {
              await tester.pumpWidget(
                _host(
                  _item(kind, description: _longDescription, onChanged: (_) {}),
                  size: step.size,
                  textDirection: direction,
                ),
              );
              final theme = _theme(tester);
              final control = tester.getRect(_controlOf(kind));
              final slotStart = step.togglePadding(theme).start;
              final description = tester.getRect(find.text(_longDescription));

              expect(
                direction == TextDirection.ltr
                    ? control.left - slotStart - description.right
                    : description.left - control.right - slotStart,
                theme.space.xs4 * 2,
                reason: '$direction',
              );
            }
          });
        }

        testWidgets('draws a skeleton in place of the control while loading', (
          tester,
        ) async {
          await tester.pumpWidget(
            _host(
              _item(kind, loading: true, onChanged: (_) {}),
              size: step.size,
            ),
          );
          final theme = _theme(tester);
          final rowBox = tester.getRect(_row);
          final skeleton = tester.getRect(_skeletonOf(kind));
          final rowPadding = step.rowPadding(theme);

          expect(_controlOf(kind), findsNothing);
          expect(find.text('Copy'), findsNothing);

          if (kind == _Kind.toggle) {
            final padding = step.togglePadding(theme);

            expect(skeleton.size, step.toggleBox);
            expect(skeleton.right, rowBox.right - rowPadding - padding.end);
            expect(skeleton.top, rowBox.top + rowPadding + padding.top);
          } else {
            final padding = step.boxPadding(theme);

            expect(skeleton.size, Size.square(step.boxSide));
            expect(skeleton.left, rowBox.left + rowPadding + padding.start);
            expect(skeleton.top, rowBox.top + rowPadding + padding.top);
          }
        });
      });
    }

    group('the ${step.size.name} selection rows', () {
      testWidgets('centre the badge and the shortcut of a checkbox and a '
          'radio on the label', (tester) async {
        final shortcut = _copyShortcut();
        for (final kind in [_Kind.checkbox, _Kind.radio]) {
          await tester.pumpWidget(
            _host(
              _item(
                kind,
                shortcut: shortcut,
                badge: const StratumMenuItemBadge.count(3),
                onChanged: (_) {},
              ),
              size: step.size,
            ),
          );

          final label = tester.getRect(find.text('Copy')).center.dy;
          final control = tester.getRect(_controlOf(kind)).center.dy;
          final shortcutBox = tester.getRect(find.byType(StratumShortcutGroup));
          final badge = tester.getRect(find.byType(StratumCounter));
          expect(shortcutBox.center.dy, closeTo(label, 0.5), reason: '$kind');
          expect(badge.center.dy, closeTo(label, 0.5), reason: '$kind');
          expect(control, closeTo(label, 0.5), reason: '$kind');
        }
      });

      testWidgets('draw the badge at medium on a large row and small on a '
          'medium or small row', (tester) async {
        for (final kind in _Kind.values) {
          await tester.pumpWidget(
            _host(
              _item(
                kind,
                badge: const StratumMenuItemBadge.count(3),
                onChanged: (_) {},
              ),
              size: step.size,
            ),
          );

          expect(
            tester.widget<StratumCounter>(find.byType(StratumCounter)).size,
            step.size == WidgetSize.large
                ? WidgetSize.medium
                : WidgetSize.small,
            reason: '$kind',
          );
        }
      });

      testWidgets('put the checkbox and radio before the label and the '
          'toggle after the shortcut', (tester) async {
        final shortcut = _copyShortcut();
        for (final kind in _Kind.values) {
          await tester.pumpWidget(
            _host(
              _item(
                kind,
                shortcut: shortcut,
                badge: const StratumMenuItemBadge.count(3),
                onChanged: (_) {},
              ),
              size: step.size,
            ),
          );

          final control = tester.getRect(_controlOf(kind));
          final label = tester.getRect(find.text('Copy'));
          final shortcutBox = tester.getRect(find.byType(StratumShortcutGroup));
          final badge = tester.getRect(find.byType(StratumCounter));

          if (kind == _Kind.toggle) {
            expect(control.left, greaterThanOrEqualTo(shortcutBox.right));
            expect(control.left, greaterThanOrEqualTo(badge.right));
          } else {
            expect(control.right, lessThanOrEqualTo(label.left));
          }
        }
      });
    });
  }

  group('the selection rows', () {
    testWidgets('fade a disabled control once in every theme, at the opacity '
        'the control draws by itself', (tester) async {
      final themes = [
        defaultThemeSet.light,
        defaultThemeSet.dark,
        defaultThemeSet.highContrastLight,
        defaultThemeSet.highContrastDark,
      ].nonNulls;
      expect(themes, hasLength(4));
      for (final (index, theme) in themes.indexed) {
        for (final kind in _Kind.values) {
          for (final (value, opacity) in [(false, 0.7), (true, 0.2)]) {
            await tester.pumpWidget(
              _host(
                _item(kind, value: value, disabled: true, onChanged: (_) {}),
                theme: theme,
              ),
            );
            await tester.pumpAndSettle();

            expect(
              _fadeOfControl(tester, kind),
              opacity,
              reason: 'theme $index, ${kind.name}, $value',
            );
          }
        }
      }
    });

    testWidgets('text scale: a toggle stays in place when loading ends, at '
        'the normal and twice the text size', (tester) async {
      for (final step in _steps) {
        for (final scale in [1.0, 2.0]) {
          Future<Offset> centerOf(Finder part, {required bool loading}) async {
            await tester.pumpWidget(
              _host(
                _item(
                  _Kind.toggle,
                  description: _description,
                  loading: loading,
                  onChanged: (_) {},
                ),
                size: step.size,
                textScale: scale,
              ),
            );
            return tester.getCenter(part) - tester.getTopLeft(_row);
          }

          expect(
            await centerOf(_skeletonOf(_Kind.toggle), loading: true),
            await centerOf(_controlOf(_Kind.toggle), loading: false),
            reason: '${step.size.name} at $scale',
          );
        }
      }
    });

    testWidgets('keep both skeleton bars of a loading toggle beside the '
        'toggle', (tester) async {
      for (final step in _steps) {
        for (final direction in TextDirection.values) {
          await tester.pumpWidget(
            _host(
              _item(
                _Kind.toggle,
                description: _description,
                loading: true,
                onChanged: (_) {},
              ),
              size: step.size,
              textDirection: direction,
            ),
          );
          final theme = _theme(tester);
          final toggle = tester.getRect(_skeletonOf(_Kind.toggle));
          final bars = find.byType(StratumTextSkeleton);

          expect(bars, findsNWidgets(2));
          for (var i = 0; i < 2; i++) {
            final bar = tester.getRect(bars.at(i));
            expect(
              direction == TextDirection.ltr
                  ? toggle.left - bar.right
                  : bar.left - toggle.right,
              theme.space.xs4 * 2,
              reason: 'bar $i, ${step.size.name}, ${direction.name}',
            );
          }
        }
      }
    });

    testWidgets('flip a checkbox and a toggle and send a pick, never a clear, '
        'from a radio', (tester) async {
      for (final kind in _Kind.values) {
        for (final value in [false, true]) {
          final changes = <bool>[];
          await tester.pumpWidget(
            _host(_item(kind, value: value, onChanged: changes.add)),
          );

          await tester.tap(_row);

          expect(changes, [if (kind == _Kind.radio) true else !value]);
        }
      }
    });

    testWidgets('hand the control the value of the row', (tester) async {
      for (final kind in _Kind.values) {
        for (final value in [true, false]) {
          await tester.pumpWidget(
            _host(_item(kind, value: value, onChanged: (_) {})),
          );

          final shown = switch (kind) {
            _Kind.checkbox =>
              tester.widget<StratumCheckbox>(_controlOf(kind)).value,
            _Kind.toggle =>
              tester.widget<StratumToggle>(_controlOf(kind)).value,
            _Kind.radio =>
              RadioGroup.maybeOf<bool>(tester.element(_controlOf(kind)))
                      ?.groupValue ??
                  false,
          };

          expect(shown, value, reason: '${kind.name} with value $value');
        }
      }
    });

    testWidgets('read as one labeled node, the control adding none', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final kind in _Kind.values) {
        await tester.pumpWidget(_host(_item(kind, onChanged: (_) {})));

        expect(_labeledNodes(tester, 'Copy'), 1);
      }
      handle.dispose();
    });

    testWidgets('take no press while disabled', (tester) async {
      for (final kind in _Kind.values) {
        final changes = <bool>[];
        await tester.pumpWidget(
          _host(_item(kind, disabled: true, onChanged: changes.add)),
        );

        await tester.tap(_row);

        expect(changes, isEmpty);
      }
    });

    testWidgets('show the caps and end the name with the key names, yet a '
        'press runs only their own press', (tester) async {
      final handle = tester.ensureSemantics();
      for (final kind in _Kind.values) {
        final runs = <int>[];
        final changes = <bool>[];
        await tester.pumpWidget(
          _host(
            _item(kind, shortcut: _copyShortcut(runs), onChanged: changes.add),
            runs: runs,
          ),
        );

        await tester.tap(_row);

        expect(changes, hasLength(1), reason: '$kind');
        expect(runs, isEmpty, reason: '$kind');
        expect(find.byType(StratumShortcutGroup), findsOneWidget);
        expect(_labeledNodes(tester, 'Copy, Command C'), 1, reason: '$kind');
      }
      handle.dispose();
    });

    testWidgets('with no change callback take a press and run no shortcut', (
      tester,
    ) async {
      for (final kind in _Kind.values) {
        final runs = <int>[];
        await tester.pumpWidget(
          _host(_item(kind, shortcut: _copyShortcut(runs)), runs: runs),
        );

        await tester.tap(_row);

        expect(runs, isEmpty, reason: '$kind');
      }
    });
  });
}
