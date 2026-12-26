import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/foundation.dart'
    show TargetPlatform, ValueListenable, debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart'
    show RenderAnimatedOpacity, RenderDecoratedBox, RenderOpacity;
import 'package:flutter/semantics.dart'
    show SemanticsAction, SemanticsNode, SemanticsRole;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item_badge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle.dart';
import 'package:flutter_stratum_ui/src/components/display/divider/divider.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_icon.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/feedback/oval_skeleton/oval_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
import 'package:flutter_stratum_ui/src/components/feedback/text_skeleton/text_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart'
    show contrastRatio;
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/focus_ring_probe.dart';

enum _Kind { checkbox, radio, toggle }

const _label = 'Copy';
const _longLabel = 'A label so long that it can only be cut short by its side';
const _description = 'Copies the text';
const _wrappingDescription =
    'Copies the selection to the clipboard and keeps the menu open after';
const double _rowWidth = 280;
const _lead = StratumIconContent.icon(PhosphorIconsRegular.copy);

/// The "copy" shortcut the rows under test show, which counts its runs in
/// [runs].
StratumKeyboardShortcut _copyShortcut([List<int>? runs]) =>
    StratumKeyboardShortcut(
      id: 'copy',
      keys: const [StratumKey.control(), StratumKey.character('C')],
      onInvoked: () => runs?.add(1),
    );

/// A row of [kind], split when [onContentPressed] is set.
StratumMenuItem _item(
  _Kind kind, {
  String label = _label,
  String? description,
  StratumIconContent? lead,
  StratumMenuItemBadge? badge,
  StratumKeyboardShortcut? shortcut,
  bool value = false,
  bool disabled = false,
  bool loading = false,
  ValueChanged<bool>? onChanged,
  VoidCallback? onContentPressed,
}) => switch (kind) {
  _Kind.checkbox => StratumMenuItem.checkbox(
    label: label,
    description: description,
    lead: lead,
    badge: badge,
    shortcut: shortcut,
    value: value,
    disabled: disabled,
    loading: loading,
    onChanged: onChanged,
    onContentPressed: onContentPressed,
  ),
  _Kind.radio => StratumMenuItem.radio(
    label: label,
    description: description,
    lead: lead,
    badge: badge,
    shortcut: shortcut,
    value: value,
    disabled: disabled,
    loading: loading,
    onChanged: onChanged,
    onContentPressed: onContentPressed,
  ),
  _Kind.toggle => StratumMenuItem.toggle(
    label: label,
    description: description,
    lead: lead,
    badge: badge,
    shortcut: shortcut,
    value: value,
    disabled: disabled,
    loading: loading,
    onChanged: onChanged,
    onContentPressed: onContentPressed,
  ),
};

void _ignoreChange(bool _) {}

void _ignorePress() {}

/// [item] as one row, [_rowWidth] wide, inside the semantics of a menu.
Widget _host(
  StratumMenuItem item, {
  WidgetSize size = WidgetSize.large,
  TextDirection textDirection = TextDirection.ltr,
  StratumThemeData? theme,
  double textScale = 1,
  bool reducesMotion = false,
  FocusNode? focusNode,
  FocusNode? contentFocusNode,
  bool? isHighlighted,
  FullWidgetState? forcedState,
  bool? isSelected,
}) => themedHost(
  theme: theme,
  textDirection: textDirection,
  ShortcutSetup(
    overrides: const {},
    hintVisibility: .always,
    child: StratumShortcutScope(
      shortcuts: [_copyShortcut()],
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reducesMotion,
          ),
          child: Semantics(
            container: true,
            explicitChildNodes: true,
            role: SemanticsRole.menu,
            child: SizedBox(
              width: _rowWidth,
              child: MenuItemRow(
                item: item,
                size: size,
                isInMenu: true,
                focusNode: focusNode,
                contentFocusNode: contentFocusNode,
                isHighlighted: isHighlighted,
                forcedState: forcedState,
                isSelected: isSelected,
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

/// A menu of [items] on a trigger, under a scope that declares a "copy"
/// shortcut counting its runs in [runs].
Widget _menu(
  StratumOverlayController controller,
  ValueListenable<List<StratumMenuItem>> items, {
  List<int>? runs,
  WidgetSize? size,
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
      textDirection: TextDirection.ltr,
      child: ShortcutSetup(
        overrides: const {},
        hintVisibility: .always,
        child: StratumShortcutScope(
          shortcuts: [_copyShortcut(runs)],
          child: Align(
            alignment: Alignment.topLeft,
            child: ValueListenableBuilder(
              valueListenable: items,
              builder: (context, rows, _) => StratumPopupMenu(
                triggerLabel: 'Edit',
                items: rows,
                controller: controller,
                size: size,
                child: StratumInkWell(
                  onTap: () {},
                  child: const SizedBox.square(dimension: 48),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

final Finder _row = find.byType(MenuItemRow);

final Finder _line = find.byType(StratumDivider);

Finder _controlOf(_Kind kind) => switch (kind) {
  _Kind.checkbox => find.byType(StratumCheckbox),
  _Kind.radio => find.byType(StratumRadio<bool>),
  _Kind.toggle => find.byType(StratumToggle),
};

/// The tap surface that holds [part].
Finder _sideOf(Finder part) =>
    find.ancestor(of: part, matching: find.byType(StratumInkWell)).first;

Finder _controlSide(_Kind kind) => _sideOf(_controlOf(kind));

Finder get _textSide => _sideOf(find.text(_label));

/// The fill the face of [side] paints this frame, or null while it has none.
Color? _fillOf(WidgetTester tester, Finder side) {
  final boxes = find.descendant(
    of: find.descendant(of: side, matching: find.byType(ContainerLayout)).first,
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox && widget.decoration is StyleDecoration,
    ),
  );
  if (boxes.evaluate().isEmpty) return null;
  final box = tester.widget<DecoratedBox>(boxes.first);
  return (box.decoration as StyleDecoration).color;
}

/// The product of the fades above [part] in the render tree.
double _fadeAbove(WidgetTester tester, Finder part) {
  var product = 1.0;
  for (
    var node = tester.renderObject(part).parent;
    node != null;
    node = node.parent
  ) {
    if (node is RenderOpacity) product *= node.opacity;
    if (node is RenderAnimatedOpacity) product *= node.opacity.value;
  }
  return product;
}

/// What the control of [kind] draws besides its colors: the fades and the
/// boxes under it.
List<Object> _shapesOf(WidgetTester tester, _Kind kind) => [
  for (final element
      in find
          .descendant(
            of: _controlOf(kind),
            matching: find.byWidgetPredicate(
              (widget) => widget is RenderObjectWidget,
            ),
          )
          .evaluate())
    ?switch (element.renderObject) {
      final RenderOpacity fade => fade.opacity,
      final RenderAnimatedOpacity fade => fade.opacity.value,
      final RenderDecoratedBox box => box.localToGlobal(Offset.zero) & box.size,
      _ => null,
    },
];

/// Every node under the root that [matches].
List<SemanticsNode> _nodesWhere(
  WidgetTester tester,
  bool Function(SemanticsNode node) matches,
) {
  final nodes = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (matches(node)) nodes.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return nodes;
}

/// The nodes a tap by a screen reader presses.
List<SemanticsNode> _pressableNodes(WidgetTester tester) => _nodesWhere(
  tester,
  (node) => node.getSemanticsData().hasAction(SemanticsAction.tap),
);

/// The node of the control of a [kind] row: the one that reads a state.
SemanticsNode _controlNode(WidgetTester tester, _Kind kind) =>
    _nodesWhere(tester, (node) {
      final data = node.getSemanticsData();
      return switch (kind) {
        _Kind.checkbox => data.role == SemanticsRole.menuItemCheckbox,
        _Kind.radio => data.role == SemanticsRole.menuItemRadio,
        _Kind.toggle =>
          data.role == SemanticsRole.menuItem &&
              data.flagsCollection.isToggled != Tristate.none,
      };
    }).single;

/// The node of the text side: a menu item with no checked, on, or off state.
SemanticsNode _textNode(WidgetTester tester) => _nodesWhere(tester, (node) {
  final data = node.getSemanticsData();
  return data.role == SemanticsRole.menuItem &&
      data.flagsCollection.isChecked == CheckedState.none &&
      data.flagsCollection.isToggled == Tristate.none;
}).single;

/// Where the design draws the parts of a [_rowWidth] wide row, from its start
/// edge: the drawn control, the line, the lead, and the text.
class _Place {
  const new(
    this.size,
    this.kinds, {
    required this.control,
    required this.line,
    required this.lead,
    required this.text,
  });

  final WidgetSize size;
  final List<_Kind> kinds;
  final (double, double) control;
  final double line;
  final (double, double) lead;

  /// From the start of a label, which is `space.4xs` into the text.
  final (double, double) text;
}

const List<_Kind> _boxes = [_Kind.checkbox, _Kind.radio];

const _places = [
  _Place(
    WidgetSize.large,
    _boxes,
    control: (14, 34),
    line: 46,
    lead: (55, 79),
    text: (87, 268),
  ),
  _Place(
    WidgetSize.medium,
    _boxes,
    control: (12, 28),
    line: 38,
    lead: (45, 69),
    text: (77, 272),
  ),
  _Place(
    WidgetSize.small,
    _boxes,
    control: (10, 22),
    line: 28,
    lead: (35, 51),
    text: (59, 272),
  ),
  _Place(
    WidgetSize.large,
    [_Kind.toggle],
    control: (234, 266),
    line: 225,
    lead: (12, 36),
    text: (44, 217),
  ),
  _Place(
    WidgetSize.medium,
    [_Kind.toggle],
    control: (240, 268),
    line: 233,
    lead: (8, 32),
    text: (40, 227),
  ),
  _Place(
    WidgetSize.small,
    [_Kind.toggle],
    control: (248, 270),
    line: 241,
    lead: (8, 24),
    text: (32, 235),
  ),
];

/// The room above and below the line: the row's padding and 2 px.
double _lineInset(WidgetSize size) => size == WidgetSize.large ? 14 : 10;

final List<StratumThemeData> _themes = [
  defaultThemeSet.light,
  defaultThemeSet.dark!,
  defaultThemeSet.highContrastLight!,
  defaultThemeSet.highContrastDark!,
];

void _platform(TargetPlatform platform) {
  debugDefaultTargetPlatformOverride = platform;
  addTearDown(() => debugDefaultTargetPlatformOverride = null);
}

void main() {
  late List<bool> changes;
  late int contentPresses;

  setUp(() {
    changes = [];
    contentPresses = 0;
  });

  /// A row of [kind] that records what each side sends.
  StratumMenuItem recording(
    _Kind kind, {
    String? description,
    StratumMenuItemBadge? badge,
    StratumKeyboardShortcut? shortcut,
    bool value = false,
    bool disabled = false,
    bool loading = false,
    bool isSplit = true,
  }) => _item(
    kind,
    description: description,
    lead: _lead,
    badge: badge,
    shortcut: shortcut,
    value: value,
    disabled: disabled,
    loading: loading,
    onChanged: changes.add,
    onContentPressed: isSplit ? () => contentPresses++ : null,
  );

  group('a split row', () {
    testWidgets('draws no line and one tap surface with no content callback', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final kind in _Kind.values) {
        await tester.pumpWidget(_host(recording(kind, isSplit: false)));

        expect(_line, findsNothing, reason: kind.name);
        expect(_pressableNodes(tester), hasLength(1), reason: kind.name);
      }
      handle.dispose();
    });

    testWidgets('draws a line and two tap surfaces with a content callback', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final kind in _Kind.values) {
        await tester.pumpWidget(_host(recording(kind)));

        expect(_line, findsOneWidget, reason: kind.name);
        expect(_pressableNodes(tester), hasLength(2), reason: kind.name);
      }
      handle.dispose();
    });

    testWidgets('pointer and drag: one tap on the control sends the value and '
        'never runs the content callback', (tester) async {
      for (final kind in _Kind.values) {
        for (final value in [false, true]) {
          changes.clear();
          await tester.pumpWidget(_host(recording(kind, value: value)));

          await tester.tapAt(tester.getCenter(_controlOf(kind)));
          await tester.pumpAndSettle();

          final reason = '${kind.name} at $value';
          expect(changes, [kind == _Kind.radio || !value], reason: reason);
          expect(contentPresses, 0, reason: reason);
        }
      }
    });

    testWidgets('pointer and drag: one tap on the text runs the content '
        'callback once and sends no value', (tester) async {
      for (final kind in _Kind.values) {
        contentPresses = 0;
        await tester.pumpWidget(_host(recording(kind)));

        await tester.tap(find.text(_label));
        await tester.pumpAndSettle();

        expect(contentPresses, 1, reason: kind.name);
        expect(changes, isEmpty, reason: kind.name);
      }
    });

    testWidgets('a null change callback leaves the control silent and the text '
        'working', (tester) async {
      for (final kind in _Kind.values) {
        contentPresses = 0;
        await tester.pumpWidget(
          _host(_item(kind, onContentPressed: () => contentPresses++)),
        );

        await tester.tapAt(tester.getCenter(_controlOf(kind)));
        await tester.pumpAndSettle();
        expect(contentPresses, 0, reason: kind.name);

        await tester.tap(find.text(_label));
        await tester.pumpAndSettle();
        expect(contentPresses, 1, reason: kind.name);
      }
    });

    testWidgets('a press on the line, and on each side of it, answers once', (
      tester,
    ) async {
      for (final kind in _Kind.values) {
        for (final direction in TextDirection.values) {
          await tester.pumpWidget(
            _host(recording(kind), textDirection: direction),
          );
          final line = tester.getRect(_line).center;
          final towardText =
              (tester.getCenter(find.text(_label)).dx - line.dx).sign;

          for (final (step, onControl) in [
            (-3.0, true),
            (0.0, true),
            (3.0, false),
          ]) {
            changes.clear();
            contentPresses = 0;

            await tester.tapAt(line + Offset(step * towardText, 0));
            await tester.pumpAndSettle();

            final reason = '${kind.name}, ${direction.name}, $step px';
            expect(changes, hasLength(onControl ? 1 : 0), reason: reason);
            expect(contentPresses, onControl ? 0 : 1, reason: reason);
          }
        }
      }
    });
  });

  group('the look of a split row', () {
    testWidgets('places the line, the lead, and the text at each size, left to '
        'right and right to left', (tester) async {
      for (final place in _places) {
        for (final kind in place.kinds) {
          for (final direction in TextDirection.values) {
            await tester.pumpWidget(
              _host(
                _item(
                  kind,
                  label: _longLabel,
                  lead: _lead,
                  onChanged: _ignoreChange,
                  onContentPressed: _ignorePress,
                ),
                size: place.size,
                textDirection: direction,
              ),
            );
            // The padding of the last size eases to this one's.
            await tester.pumpAndSettle();
            final row = tester.getRect(_row);
            (double, double) spanOf(Finder part) {
              final rect = tester.getRect(part);
              return direction == TextDirection.ltr
                  ? (rect.left - row.left, rect.right - row.left)
                  : (row.right - rect.right, row.right - rect.left);
            }

            final reason = '${place.size.name} ${kind.name}, ${direction.name}';
            expect(spanOf(_controlOf(kind)), place.control, reason: reason);
            expect(spanOf(_line), (place.line, place.line + 1), reason: reason);
            expect(
              spanOf(find.byType(StratumIcon)),
              place.lead,
              reason: reason,
            );
            expect(spanOf(find.text(_longLabel)), place.text, reason: reason);
          }
        }
      }
    });

    testWidgets('ends the line short of the content and keeps the control at '
        'its height, with and without a description', (tester) async {
      for (final size in [
        WidgetSize.large,
        WidgetSize.medium,
        WidgetSize.small,
      ]) {
        for (final kind in _Kind.values) {
          for (final description in [null, _wrappingDescription]) {
            Future<double> controlTop({required bool isSplit}) async {
              await tester.pumpWidget(
                _host(
                  recording(kind, description: description, isSplit: isSplit),
                  size: size,
                ),
              );
              await tester.pumpAndSettle();
              return tester.getRect(_controlOf(kind)).top -
                  tester.getRect(_row).top;
            }

            final wholeTop = await controlTop(isSplit: false);
            final splitTop = await controlTop(isSplit: true);
            final row = tester.getRect(_row);
            final line = tester.getRect(_line);

            final reason = '${size.name} ${kind.name}, $description';
            expect(splitTop, wholeTop, reason: reason);
            expect(line.top - row.top, _lineInset(size), reason: reason);
            expect(row.bottom - line.bottom, _lineInset(size), reason: reason);
            if (size == WidgetSize.large) {
              expect(
                line.height,
                description == null ? 20 : 54,
                reason: reason,
              );
            }
          }
        }
      }
    });

    testWidgets('text scale: centres the control and the lead on the first '
        'line at each size, whole and split', (tester) async {
      for (final size in [
        WidgetSize.large,
        WidgetSize.medium,
        WidgetSize.small,
      ]) {
        for (final kind in _Kind.values) {
          for (final description in [null, _wrappingDescription]) {
            for (final isSplit in [false, true]) {
              await tester.pumpWidget(
                _host(
                  _item(
                    kind,
                    lead: _lead,
                    description: description,
                    onChanged: _ignoreChange,
                    onContentPressed: isSplit ? _ignorePress : null,
                  ),
                  size: size,
                  textScale: 2,
                ),
              );
              await tester.pumpAndSettle();
              final label = tester.getRect(find.text(_label)).center.dy;
              final reason =
                  '${size.name} ${kind.name}, $description, split: $isSplit';

              expect(
                tester.getRect(_controlOf(kind)).center.dy,
                closeTo(label, 0.5),
                reason: reason,
              );
              expect(
                tester.getRect(find.byType(StratumIcon)).center.dy,
                closeTo(label, 0.5),
                reason: reason,
              );
            }
          }
        }
      }
    });

    testWidgets('text scale: a count taller than the label moves neither the '
        'control nor the lead off the first line, nor grows the row', (
      tester,
    ) async {
      for (final size in [
        WidgetSize.large,
        WidgetSize.medium,
        WidgetSize.small,
      ]) {
        for (final kind in _Kind.values) {
          for (final isSplit in [false, true]) {
            Future<double> pumpRow(StratumMenuItemBadge? badge) async {
              await tester.pumpWidget(
                _host(
                  _item(
                    kind,
                    lead: _lead,
                    badge: badge,
                    onChanged: _ignoreChange,
                    onContentPressed: isSplit ? _ignorePress : null,
                  ),
                  size: size,
                  textScale: 2,
                ),
              );
              await tester.pumpAndSettle();
              return tester.getSize(_row).height;
            }

            final plainHeight = await pumpRow(null);
            final height = await pumpRow(const StratumMenuItemBadge.count(3));
            final label = tester.getRect(find.text(_label)).center.dy;
            final reason = '${size.name} ${kind.name}, split: $isSplit';

            expect(height, plainHeight, reason: reason);
            for (final part in [_controlOf(kind), find.byType(StratumIcon)]) {
              expect(
                tester.getRect(part).center.dy,
                closeTo(label, 0.5),
                reason: reason,
              );
            }
          }
        }
      }
    });

    testWidgets('draws the lead of a checkbox and a radio after the line', (
      tester,
    ) async {
      for (final kind in _boxes) {
        await tester.pumpWidget(_host(recording(kind)));

        expect(
          tester.getRect(find.byType(StratumIcon)).left,
          greaterThan(tester.getRect(_line).right),
          reason: kind.name,
        );
      }
    });

    testWidgets('tints only the side under the pointer, on hover and on '
        'press', (tester) async {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      for (final kind in _Kind.values) {
        await mouse.moveTo(Offset.zero);
        await tester.pumpWidget(_host(recording(kind)));
        await tester.pumpAndSettle();
        final state = StratumTheme.of(tester.element(_row)).color.state;

        for (final (under, other) in [
          (_controlSide(kind), _textSide),
          (_textSide, _controlSide(kind)),
        ]) {
          await mouse.moveTo(tester.getCenter(under));
          await tester.pumpAndSettle();
          expect(_fillOf(tester, under), state.hoverLight, reason: kind.name);
          expect(
            _fillOf(tester, other),
            isNot(state.hoverLight),
            reason: kind.name,
          );

          await mouse.down(tester.getCenter(under));
          await tester.pumpAndSettle();
          expect(_fillOf(tester, under), state.pressLight, reason: kind.name);
          expect(
            _fillOf(tester, other),
            isNot(state.pressLight),
            reason: kind.name,
          );
          await mouse.up();
          await tester.pumpAndSettle();
        }
      }
    });

    testWidgets('a highlight, a forced state, and a selection change nothing', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      for (final kind in _Kind.values) {
        await tester.pumpWidget(
          _host(
            recording(kind),
            isHighlighted: true,
            forcedState: FullWidgetState.pressed,
            isSelected: true,
          ),
        );
        await tester.pumpAndSettle();
        final state = StratumTheme.of(tester.element(_row)).color.state;

        for (final side in [_controlSide(kind), _textSide]) {
          expect(
            _fillOf(tester, side),
            isNot(anyOf(state.hoverLight, state.pressLight)),
            reason: kind.name,
          );
        }
        for (final node in [_controlNode(tester, kind), _textNode(tester)]) {
          expect(
            node.getSemanticsData().flagsCollection.isSelected,
            Tristate.none,
            reason: kind.name,
          );
        }
      }
      handle.dispose();
    });

    testWidgets('reduced motion: the tint of a side shows at once', (
      tester,
    ) async {
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await tester.pumpWidget(
        _host(recording(_Kind.checkbox), reducesMotion: true),
      );
      final state = StratumTheme.of(tester.element(_row)).color.state;
      expect(_line, findsOneWidget);

      for (final side in [_controlSide(_Kind.checkbox), _textSide]) {
        await mouse.moveTo(tester.getCenter(side));
        await tester.pump();

        expect(_fillOf(tester, side), state.hoverLight);
      }
    });

    testWidgets('text scale: the line follows the row at twice the text size, '
        'and nothing overflows', (tester) async {
      for (final kind in _Kind.values) {
        Future<double> lineHeightAt(double textScale) async {
          await tester.pumpWidget(
            _host(
              recording(
                kind,
                description: _wrappingDescription,
                badge: const StratumMenuItemBadge.text('New'),
                shortcut: _copyShortcut(),
              ),
              textScale: textScale,
            ),
          );
          final line = tester.getRect(_line);
          expect(
            tester.getSize(_row).height - line.height,
            2 * _lineInset(WidgetSize.large),
            reason: '${kind.name} at $textScale',
          );
          return line.height;
        }

        final normal = await lineHeightAt(1);

        expect(await lineHeightAt(2), greaterThan(normal), reason: kind.name);
        expect(tester.takeException(), isNull, reason: kind.name);
      }
    });

    testWidgets('theme look: the line follows the theme', (tester) async {
      final colors = <Color?>{};
      for (final theme in _themes.take(2)) {
        await tester.pumpWidget(_host(recording(_Kind.checkbox), theme: theme));
        await tester.pumpAndSettle();
        final box = tester.widget<DecoratedBox>(
          find.descendant(of: _line, matching: find.byType(DecoratedBox)).first,
        );
        final color = (box.decoration as StyleDecoration).color;

        expect(color, theme.color.border.defaults.normal);
        colors.add(color);
      }

      expect(colors, hasLength(2));
    });
  });

  group('a disabled or loading split row', () {
    testWidgets('a disabled row runs nothing from its two sides, and both dim '
        'as a whole row does', (tester) async {
      for (final kind in _Kind.values) {
        Future<List<double>> fades({required bool isSplit}) async {
          await tester.pumpWidget(
            _host(
              recording(
                kind,
                description: _description,
                shortcut: _copyShortcut(),
                disabled: true,
                isSplit: isSplit,
              ),
            ),
          );
          await tester.pumpAndSettle();
          return [
            _fadeAbove(tester, find.text(_label)),
            _fadeAbove(tester, find.text(_description)),
            _fadeAbove(tester, find.byType(StratumIcon)),
            _fadeAbove(tester, find.byType(StratumShortcutGroup)),
            _fadeAbove(
              tester,
              find
                  .descendant(
                    of: _controlOf(kind),
                    matching: find.byType(ContainerLayout),
                  )
                  .at(1),
            ),
          ];
        }

        final whole = await fades(isSplit: false);

        expect(whole, [0.4, 0.7, 0.5, 0.5, 0.7], reason: kind.name);
        expect(await fades(isSplit: true), whole, reason: kind.name);
        expect(_line, findsOneWidget, reason: kind.name);

        await tester.tapAt(tester.getCenter(_controlOf(kind)));
        await tester.tapAt(tester.getCenter(find.text(_label)));
        await tester.pumpAndSettle();

        expect(changes, isEmpty, reason: kind.name);
        expect(contentPresses, 0, reason: kind.name);
      }
    });

    testWidgets('a loading row draws skeletons on both sides of the line and '
        'takes no press', (tester) async {
      for (final kind in _Kind.values) {
        await tester.pumpWidget(
          _host(recording(kind, description: _description, loading: true)),
        );
        final line = tester.getRect(_line);
        final centers = [
          for (final type in [
            StratumSquareSkeleton,
            StratumOvalSkeleton,
            StratumTextSkeleton,
          ])
            for (final element in find.byType(type).evaluate())
              tester.getCenter(find.byWidget(element.widget)),
        ];
        final before = centers.where((center) => center.dx < line.left);
        final after = centers.where((center) => center.dx > line.right);

        // The control alone on its side; the lead and two text bars opposite.
        final isToggle = kind == _Kind.toggle;
        expect(before, hasLength(isToggle ? 3 : 1), reason: kind.name);
        expect(after, hasLength(isToggle ? 1 : 3), reason: kind.name);
        expect(find.text(_label), findsNothing);

        for (final center in centers) {
          await tester.tapAt(center);
        }
        await tester.pump(const Duration(seconds: 1));

        expect(changes, isEmpty, reason: kind.name);
        expect(contentPresses, 0, reason: kind.name);
      }
    });
  });

  group('the reading of a split row', () {
    testWidgets('screen reader: reads two items by one name, the state on the '
        'control alone', (tester) async {
      final handle = tester.ensureSemantics();
      for (final kind in _Kind.values) {
        for (final value in [false, true]) {
          await tester.pumpWidget(_host(recording(kind, value: value)));
          final control = _controlNode(tester, kind);
          final flags = control.getSemanticsData().flagsCollection;

          final reason = '${kind.name} at $value';
          expect(control.label, _label, reason: reason);
          expect(_textNode(tester).label, _label, reason: reason);
          if (kind == _Kind.toggle) {
            expect(
              flags.isToggled,
              value ? Tristate.isTrue : Tristate.isFalse,
              reason: reason,
            );
          } else {
            expect(
              flags.isChecked,
              value ? CheckedState.isTrue : CheckedState.isFalse,
              reason: reason,
            );
          }
        }
      }
      handle.dispose();
    });

    testWidgets(
      'screen reader: reads each side as enabled, or both as disabled '
      'on a disabled row',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final kind in _Kind.values) {
          for (final disabled in [false, true]) {
            await tester.pumpWidget(_host(recording(kind, disabled: disabled)));

            for (final (side, node) in [
              ('control', _controlNode(tester, kind)),
              ('text', _textNode(tester)),
            ]) {
              expect(
                node.getSemanticsData().flagsCollection.isEnabled,
                disabled ? Tristate.isFalse : Tristate.isTrue,
                reason: '${kind.name} $side, disabled $disabled',
              );
            }
          }
        }
        handle.dispose();
      },
    );

    testWidgets('screen reader: reads the badge on the text, the description '
        'on both, and the keys on the control', (tester) async {
      final handle = tester.ensureSemantics();
      for (final kind in _Kind.values) {
        await tester.pumpWidget(
          _host(
            recording(
              kind,
              description: _description,
              badge: const StratumMenuItemBadge.text('New'),
              shortcut: _copyShortcut(),
            ),
          ),
        );
        final control = _controlNode(tester, kind);
        final text = _textNode(tester);

        expect(control.label, '$_label, Control C', reason: kind.name);
        expect(control.value, isEmpty, reason: kind.name);
        expect(control.hint, _description, reason: kind.name);
        expect(text.label, _label, reason: kind.name);
        expect(text.value, 'New', reason: kind.name);
        expect(text.hint, _description, reason: kind.name);
      }
      handle.dispose();
    });

    testWidgets('color-only meaning: under high contrast, the mark tells on '
        'from off, and the focus border the focused side', (tester) async {
      final controlNode = FocusNode();
      final textNode = FocusNode();
      addTearDown(controlNode.dispose);
      addTearDown(textNode.dispose);
      for (final kind in _Kind.values) {
        Future<List<Object>> shapes({required bool value}) async {
          await tester.pumpWidget(
            _host(
              recording(kind, value: value),
              theme: defaultThemeSet.highContrastLight,
              focusNode: controlNode,
              contentFocusNode: textNode,
            ),
          );
          await tester.pumpAndSettle();
          return _shapesOf(tester, kind);
        }

        final off = await shapes(value: false);
        expect(await shapes(value: true), isNot(off), reason: kind.name);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        for (final (node, focused, other) in [
          (controlNode, _controlSide(kind), _textSide),
          (textNode, _textSide, _controlSide(kind)),
        ]) {
          node.requestFocus();
          await tester.pumpAndSettle();

          expect(focusRingAlpha(tester, focused), 1, reason: kind.name);
          expect(focusRingAlpha(tester, other), 0, reason: kind.name);
        }
      }
    });

    testWidgets('contrast in every theme: the text over the hover and press '
        'tint', (tester) async {
      for (final (index, theme) in _themes.indexed) {
        await tester.pumpWidget(_host(recording(_Kind.checkbox), theme: theme));
        await tester.pumpAndSettle();
        final color = theme.color;
        final popover = color.background.control.popover;
        final label = tester.widget<Text>(find.text(_label)).style!.color!;
        for (final tint in [color.state.hoverLight, color.state.pressLight]) {
          final fill = Color.alphaBlend(tint, popover);

          expect(
            contrastRatio(Color.alphaBlend(label, fill), fill),
            greaterThanOrEqualTo(4.5),
            reason: 'theme $index, $tint',
          );
        }
      }
    });
  });

  group('a split row in a menu', () {
    late StratumOverlayController controller;
    late ValueNotifier<List<StratumMenuItem>> rows;
    late List<int> runs;

    setUp(() {
      controller = StratumOverlayController();
      rows = ValueNotifier(const []);
      runs = [];
      addTearDown(controller.dispose);
      addTearDown(rows.dispose);
    });

    Future<void> open(
      WidgetTester tester,
      List<StratumMenuItem> items, {
      WidgetSize? size,
    }) async {
      rows.value = items;
      await tester.pumpWidget(_menu(controller, rows, runs: runs, size: size));
      controller.open();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(controller.isOpen, isTrue);
    }

    /// Lets a press run and the menu close, with no wait for a skeleton, whose
    /// shimmer never settles.
    Future<void> settle(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('contrast and labels: both sides carry a label and pass the '
        'text contrast', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, [for (final kind in _Kind.values) recording(kind)]);

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    for (final (platform, guideline) in [
      (TargetPlatform.iOS, iOSTapTargetGuideline),
      (TargetPlatform.android, androidTapTargetGuideline),
      (
        TargetPlatform.macOS,
        const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
      ),
    ]) {
      testWidgets('target size: both sides meet the ${platform.name} guideline '
          'while the drawn size stays', (tester) async {
        _platform(platform);
        final handle = tester.ensureSemantics();
        final isTouch = platform != TargetPlatform.macOS;
        for (final kind in _Kind.values) {
          await open(tester, [recording(kind)], size: WidgetSize.small);

          await expectLater(tester, meetsGuideline(guideline));
          expect(
            tester.getSize(_controlSide(kind)),
            Size(switch ((kind, isTouch)) {
              (_Kind.toggle, true) => 54,
              (_Kind.toggle, false) => 38,
              (_, true) => 46,
              (_, false) => 28,
            }, isTouch ? 48 : 32),
            reason: kind.name,
          );
          controller.close();
          await settle(tester);
        }
        handle.dispose();
        debugDefaultTargetPlatformOverride = null;
      });
    }

    testWidgets('mouse cursor: each side shows the enabled tap cursor, and a '
        'disabled row the arrow', (tester) async {
      for (final kind in _Kind.values) {
        Future<List<Object>> cursors({required bool disabled}) async {
          await tester.pumpWidget(
            withCursorSentinel(_host(recording(kind, disabled: disabled))),
          );
          return [
            await cursorAt(tester, tester.getCenter(_controlSide(kind))),
            await cursorAt(tester, tester.getCenter(_textSide)),
          ];
        }

        expect(await cursors(disabled: false), [
          enabledTapCursor,
          enabledTapCursor,
        ], reason: kind.name);
        // No cursor of its own, so the page's shows: the arrow by default.
        expect(await cursors(disabled: true), [
          sentinelCursor,
          sentinelCursor,
        ], reason: kind.name);
      }
    });

    testWidgets('the control of a checkbox and a toggle keeps the menu open, '
        'and that of a radio closes it', (tester) async {
      for (final kind in _Kind.values) {
        changes.clear();
        await open(tester, [recording(kind)]);

        await tester.tapAt(tester.getCenter(_controlOf(kind)));
        await settle(tester);

        expect(changes, [true], reason: kind.name);
        expect(controller.isOpen, kind != _Kind.radio, reason: kind.name);
        controller.close();
        await settle(tester);
      }
    });

    testWidgets('the text closes the menu after its callback', (tester) async {
      for (final kind in _Kind.values) {
        bool? wasOpen;
        await open(tester, [
          _item(
            kind,
            onChanged: changes.add,
            onContentPressed: () => wasOpen = controller.isOpen,
          ),
        ]);

        await tester.tap(find.text(_label));
        await settle(tester);

        expect(wasOpen, isTrue, reason: kind.name);
        expect(changes, isEmpty, reason: kind.name);
        expect(controller.isOpen, isFalse, reason: kind.name);
      }
    });

    for (final (surface, window) in [
      ('box', const Size(1280, 800)),
      ('sheet', const Size(390, 844)),
    ]) {
      testWidgets('a content callback that closes the menu itself, or changes '
          'the rows, throws nothing in a $surface', (tester) async {
        tester.view.physicalSize = window;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        for (final (name, act) in <(String, VoidCallback)>[
          ('closes', () => controller.close()),
          (
            'changes the rows',
            () => rows.value = const [StratumMenuItem.action(label: 'Paste')],
          ),
          ('empties the rows', () => rows.value = const []),
        ]) {
          await open(tester, [
            _item(
              _Kind.checkbox,
              onChanged: changes.add,
              onContentPressed: act,
            ),
          ]);

          await tester.tap(find.text(_label));
          await settle(tester);

          expect(tester.takeException(), isNull, reason: name);
          expect(controller.isOpen, isFalse, reason: name);
        }
      });
    }

    testWidgets('a press on a disabled row leaves the menu open', (
      tester,
    ) async {
      await open(tester, [recording(_Kind.radio, disabled: true)]);

      await tester.tapAt(tester.getCenter(_controlOf(_Kind.radio)));
      await tester.tapAt(tester.getCenter(find.text(_label)));
      await settle(tester);

      expect(controller.isOpen, isTrue);
    });

    testWidgets('loading rows, a split one among them, read as one busy node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await open(tester, [
        const StratumMenuItem.action(label: 'Cut', loading: true),
        recording(_Kind.checkbox, loading: true),
        const StratumMenuItem.action(label: 'Undo', loading: true),
        const StratumMenuItem.action(label: 'Paste'),
      ]);

      final busy = _nodesWhere(
        tester,
        (node) => node.getSemanticsData().role == SemanticsRole.loadingSpinner,
      );
      expect(busy.map((node) => node.label), ['Loading']);
      expect(_nodesWhere(tester, (node) => node.label == _label), isEmpty);
      handle.dispose();
    });

    testWidgets('the shortcut of a row runs its own action once and never the '
        'content callback', (tester) async {
      for (final kind in _Kind.values) {
        runs.clear();
        await open(tester, [recording(kind, shortcut: _copyShortcut())]);

        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await settle(tester);

        expect(runs, hasLength(1), reason: kind.name);
        expect(contentPresses, 0, reason: kind.name);
        expect(changes, isEmpty, reason: kind.name);
        controller.close();
        await settle(tester);
      }
    });
  });
}
