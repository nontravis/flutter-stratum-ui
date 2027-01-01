import 'dart:math';
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/foundation.dart'
    show
        TargetPlatform,
        debugDefaultTargetPlatformOverride,
        defaultTargetPlatform;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shown_shortcuts.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/wrap_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_icon.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_target.dart'
    show FieldTarget, FieldTargetHost, RenderFieldTarget, fieldTargetExtent;
import 'package:flutter_stratum_ui/src/components/form/dropdown/tag_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/text_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/tag_rows.dart'
    show ClipBelow;
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input_item.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/focus_ring_probe.dart';
import '../../common/fakes/shortcut_keys.dart';
import '../common/drawn_look.dart';

const _parentWidth = 300.0;
const _label = 'Skills';
const _helper = 'Pick every skill you have';
const _placeholder = 'Select skills';
const _requiredMark = '✱';

/// [child] in a parent [_parentWidth] px wide over a surface that every tap
/// hits, as an app's page is.
Widget _host(Widget child) => TapRegionSurface(
  child: ColoredBox(
    color: const Color(0x00000000),
    child: themedHost(SizedBox(width: _parentWidth, child: child)),
  ),
);

Finder get _subject =>
    find.byWidgetPredicate((widget) => widget is StratumTagDropdown);

/// The box the field draws: the first container under it.
Finder get _box =>
    find.descendant(of: _subject, matching: find.byType(ContainerLayout)).first;

Finder get _tags => find.byType(StratumTag);

/// The clip around the first tag: its rect is the room the tag is shown in.
Finder get _visibleFirstTag =>
    find.ancestor(of: _tags.first, matching: find.byType(ClipBelow)).first;

/// The least width the first tag is shown at: its height plus a remove target.
double _leastTagWidth(WidgetTester tester) =>
    tester.getSize(_tags.first).height + 24;

Finder _tag(String label) => find.widgetWithText(StratumTag, label);

Finder _removeOf(String label) => find.descendant(
  of: _tag(label),
  matching: find.byType(StratumBadgeCloseButton),
);

Finder _row(String label) => find.widgetWithText(MenuItemRow, label);

/// The labels of the checkbox rows that show ticked, in list order.
List<String> _tickedRows(WidgetTester tester) => [
  for (final row in tester.widgetList<MenuItemRow>(find.byType(MenuItemRow)))
    if (row.item case StratumMenuItemCheckbox(:final label, value: true)) label,
];

Color _fill(WidgetTester tester) =>
    tester.widget<ContainerLayout>(_box).style!.backgroundColor!;

Color _borderColor(WidgetTester tester) =>
    tester.widget<ContainerLayout>(_box).style!.border!.top.color;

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

const List<StratumDropdownOption<int>> _five = [
  StratumDropdownOption(value: 0, label: 'Design'),
  StratumDropdownOption(value: 1, label: 'Code'),
  StratumDropdownOption(value: 2, label: 'Research'),
  StratumDropdownOption(value: 3, label: 'Writing'),
  StratumDropdownOption(value: 4, label: 'Testing'),
];

const List<StratumDropdownOption<int>> _skills = [
  StratumDropdownOption(value: 0, label: 'Design'),
  StratumDropdownOption(value: 1, label: 'Code'),
  StratumDropdownOption(value: 2, label: 'Research'),
  StratumDropdownOption(value: 3, label: 'Writing'),
];

List<StratumDropdownOption<int>> _numbered(
  int count, {
  Set<int> disabled = const {},
}) => [
  for (var i = 0; i < count; i++)
    StratumDropdownOption(
      value: i,
      label: 'Option $i',
      disabled: disabled.contains(i),
    ),
];

/// [count] options with labels short enough to share a row.
List<StratumDropdownOption<int>> _short(int count) => [
  for (var i = 0; i < count; i++) StratumDropdownOption(value: i, label: 'T$i'),
];

const _primaryK = [StratumKey.primary(), StratumKey.character('K')];

final _macOS = TargetPlatformVariant.only(TargetPlatform.macOS);
final _windows = TargetPlatformVariant.only(TargetPlatform.windows);

/// A "find" shortcut that counts its runs in [runs].
StratumKeyboardShortcut _findShortcut({
  List<int>? runs,
  bool disabled = false,
}) => StratumKeyboardShortcut(
  id: 'find',
  keys: _primaryK,
  disabled: disabled,
  onInvoked: () => runs?.add(1),
);

/// [child] under a scope declaring [declared], with the caps shown as
/// [visibility] says.
Widget _declared({
  required Widget child,
  StratumKeyboardShortcut? declared,
  StratumShortcutHintVisibility visibility = .always,
}) => ShortcutSetup(
  overrides: const {},
  hintVisibility: visibility,
  child: StratumShortcutScope(
    shortcuts: [declared ?? _findShortcut()],
    child: child,
  ),
);

/// A tag dropdown that holds its own set, as an app does, and logs each set
/// it hears.
class _Holder extends StatefulWidget {
  const new({
    super.key,
    this.log,
    this.options = _skills,
    this.value = const {},
    this.focusNode,
    this.size,
    this.customWidth,
    this.maxLines = 3,
    this.pickedCountLabel,
    this.removeLabel,
    this.leftItem,
    this.rightItem,
    this.shortcut,
    this.loading = false,
    this.emptyLabel,
    this.loadingLabel,
    this.disabled = false,
    this.isRequired = false,
    this.placeholder,
  });

  final bool isRequired;
  final String? placeholder;
  final List<Set<int>>? log;
  final List<StratumDropdownOption<int>> options;
  final Set<int> value;
  final FocusNode? focusNode;
  final WidgetSize? size;
  final double? customWidth;
  final int maxLines;
  final String? pickedCountLabel;
  final String? removeLabel;
  final StratumTextInputLeftItem? leftItem;
  final StratumTextInputRightItem? rightItem;
  final StratumKeyboardShortcut? shortcut;
  final bool loading;
  final String? emptyLabel;
  final String? loadingLabel;
  final bool disabled;

  @override
  State<_Holder> createState() => _HolderState();
}

class _HolderState extends State<_Holder> {
  late Set<int> _value = widget.value;

  @override
  Widget build(BuildContext context) => StratumTagDropdown<int>(
    label: _label,
    options: widget.options,
    value: _value,
    focusNode: widget.focusNode,
    size: widget.size,
    customWidth: widget.customWidth,
    maxLines: widget.maxLines,
    pickedCountLabel: widget.pickedCountLabel,
    removeLabel: widget.removeLabel,
    leftItem: widget.leftItem,
    rightItem: widget.rightItem,
    shortcut: widget.shortcut,
    loading: widget.loading,
    emptyLabel: widget.emptyLabel,
    loadingLabel: widget.loadingLabel,
    disabled: widget.disabled,
    isRequired: widget.isRequired,
    placeholder: widget.placeholder,
    onChanged: (next) {
      widget.log?.add(next);
      setState(() => _value = next);
    },
  );
}

/// [child] under the app's default Tab keys, in a focused scope so the first
/// Tab press reaches them.
Widget _keyboardHost(Widget child) => Shortcuts(
  shortcuts: WidgetsApp.defaultShortcuts,
  child: Actions(
    actions: WidgetsApp.defaultActions,
    child: FocusScope(autofocus: true, child: _host(child)),
  ),
);

Future<void> _tabToField(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pumpAndSettle();
}

/// Every semantics node that carries [label].
List<SemanticsNode> _nodesLabeled(WidgetTester tester, String label) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (node.label == label) found.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

/// Every semantics node with [role].
List<SemanticsNode> _nodesWithRole(WidgetTester tester, SemanticsRole role) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (node.getSemanticsData().role == role) found.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

/// The semantics node that reads the field itself: the one whose label opens
/// with the field label, alone on its line or before the key phrase.
SemanticsNode _fieldNode(WidgetTester tester) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    final label = node.label;
    if (label.startsWith('$_label\n') || label.startsWith('$_label, ')) {
      found.add(node);
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found.single;
}

/// The rect of the semantics node labeled [label], in logical pixels of the
/// test window.
Rect _semanticsRect(WidgetTester tester, String label) {
  final node = tester.getSemantics(find.bySemanticsLabel(label));
  var rect = node.rect;
  for (SemanticsNode? up = node; up != null; up = up.parent) {
    final transform = up.transform;
    if (transform != null) rect = MatrixUtils.transformRect(transform, rect);
  }
  final scale = tester.view.devicePixelRatio;
  return Rect.fromLTRB(
    rect.left / scale,
    rect.top / scale,
    rect.right / scale,
    rect.bottom / scale,
  );
}

/// Records each `announce` message of [SystemChannels.accessibility] into
/// [events].
void _recordAnnouncements(WidgetTester tester, List<String> events) {
  tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<Object?>(
    SystemChannels.accessibility,
    (message) async {
      final map = message! as Map;
      if (map['type'] == 'announce') {
        events.add((map['data'] as Map)['message'] as String);
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
          SystemChannels.accessibility,
          null,
        ),
  );
}

/// The product of every opacity above [target].
double _opacityAbove(WidgetTester tester, Finder target) {
  var product = 1.0;
  final layers = find.ancestor(
    of: target,
    matching: find.byWidgetPredicate(
      (widget) => widget is Opacity || widget is FadeTransition,
    ),
  );
  for (final element in layers.evaluate()) {
    final widget = element.widget;
    product *= widget is Opacity
        ? widget.opacity
        : (widget as FadeTransition).opacity.value;
  }
  return product;
}

/// A point 1 px inside [area] on a side that reaches past [drawn], or null.
Offset? _outerPoint(Rect area, Rect drawn) {
  for (final point in [
    area.centerLeft + const Offset(1, 0),
    area.centerRight - const Offset(1, 0),
    area.topCenter + const Offset(0, 1),
    area.bottomCenter - const Offset(0, 1),
  ]) {
    if (!drawn.contains(point)) return point;
  }
  return null;
}

/// Whether a pointer at [point] hits [control] or a part of it.
bool _reaches(WidgetTester tester, Finder control, Offset point) {
  final target = tester.renderObject(control);
  return tester.hitTestOnBinding(point).path.any((entry) {
    final hit = entry.target;
    if (hit is! RenderObject) return false;
    for (RenderObject? node = hit; node != null; node = node.parent) {
      if (identical(node, target)) return true;
    }
    return false;
  });
}

void main() {
  test('custom height: a height under 24 px does not build', () {
    expect(
      () => StratumTagDropdown<int>(
        label: _label,
        options: _skills,
        customHeight: 20,
      ),
      throwsAssertionError,
    );
  });

  testWidgets('custom height: 24 px builds and draws a 24 px box', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        const StratumTagDropdown<int>(
          label: _label,
          options: _skills,
          customHeight: 24,
        ),
      ),
    );
    expect(tester.getSize(_box).height, 24);
  });

  testWidgets('custom height: at 24 px on Android the picked tags fit inside '
      'the box', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    await tester.pumpWidget(
      _host(
        StratumTagDropdown<int>(
          label: _label,
          options: _skills,
          value: const {0, 1},
          customHeight: 24,
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    final box = tester.getRect(_box);
    expect(box.height, 24);
    expect(_tags, findsWidgets);
    for (final tag in _tags.evaluate()) {
      final rect = tester.getRect(find.byWidget(tag.widget));
      expect(rect.top, greaterThanOrEqualTo(box.top));
      expect(rect.bottom, lessThanOrEqualTo(box.bottom));
    }
  });

  testWidgets('custom height: at 24 px a left icon item and a right button '
      'item leave the box 24 px tall', (tester) async {
    await tester.pumpWidget(
      _host(
        StratumTagDropdown<int>(
          label: _label,
          options: _skills,
          value: const {0},
          customHeight: 24,
          leftItem: StratumTextInputLeftItem.icon(
            icon: const IconData(0xe001),
            semanticLabel: 'Search',
            onPressed: () {},
          ),
          rightItem: StratumTextInputRightItem.button(
            label: 'Go',
            onPressed: () {},
          ),
          onChanged: (_) {},
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(tester.getSize(_box).height, 24);
  });

  group('StratumTagDropdown', () {
    test('a field with maxLines below 1 does not build', () {
      expect(
        () => StratumTagDropdown<int>(
          label: 'Skills',
          options: _skills,
          maxLines: 0,
        ),
        throwsAssertionError,
      );
    });

    testWidgets('frame: the label, helper, and required mark draw around the '
        'box in the outline style', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumTagDropdown<int>(
            options: _skills,
            label: _label,
            helperText: _helper,
            isRequired: true,
            placeholder: _placeholder,
          ),
        ),
      );

      expect(find.text(_label), findsOneWidget);
      expect(find.text(_helper), findsOneWidget);
      expect(find.text(_placeholder), findsOneWidget);
      expect(find.text(_requiredMark), findsOneWidget);
      expect(
        tester.getTopLeft(find.text(_label)).dy,
        lessThan(tester.getTopLeft(_box).dy),
      );
      expect(
        tester.getTopLeft(find.text(_helper)).dy,
        greaterThan(tester.getBottomLeft(_box).dy - 1),
      );
      expect(_fill(tester), fakeTheme.color.background.control.inputOutlined);
    });

    for (final (name, text, glyph) in [
      ('error', 'Choose one', '⚠'),
      ('warning', 'Check it', '⚠'),
      ('success', 'Saved', '✓'),
    ]) {
      testWidgets('frame: a $name status shows its glyph beside its message', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            StratumTagDropdown<int>(
              semanticLabel: _label,
              options: _skills,
              helperText: _helper,
              errorText: name == 'error' ? text : null,
              warningText: name == 'warning' ? text : null,
              successText: name == 'success' ? text : null,
            ),
          ),
        );

        expect(find.text(text), findsOneWidget);
        expect(find.text(glyph), findsOneWidget);
        expect(find.text(_helper), findsNothing);
      });
    }

    testWidgets('style: the shaded style draws the shaded fill', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const StratumTagDropdown<int>(
            semanticLabel: _label,
            options: _skills,
            style: StratumFieldStyle.shaded,
          ),
        ),
      );

      expect(_fill(tester), fakeTheme.color.background.control.inputShaded);
    });

    testWidgets('value: the placeholder shows until a tag does, and the '
        'required mark goes with it', (tester) async {
      Widget field(Set<int> value) => _host(
        StratumTagDropdown<int>(
          semanticLabel: _label,
          options: _skills,
          value: value,
          placeholder: _placeholder,
          isRequired: true,
        ),
      );
      await tester.pumpWidget(field(const {}));
      expect(find.text(_placeholder), findsOneWidget);
      expect(find.text(_requiredMark), findsOneWidget);
      expect(_tags, findsNothing);

      await tester.pumpWidget(field(const {1, 0}));

      expect(find.text(_placeholder), findsNothing);
      expect(find.text(_requiredMark), findsNothing);
      expect(tester.widgetList<StratumTag>(_tags).map((tag) => tag.label), [
        'Code',
        'Design',
      ]);
    });

    for (final (size, height) in [
      (WidgetSize.large, 48.0),
      (WidgetSize.medium, 40.0),
      (WidgetSize.small, 32.0),
    ]) {
      testWidgets('size: ${size.name} draws a $height px box and medium tags, '
          'small ones at the small step', (tester) async {
        await tester.pumpWidget(
          _host(
            StratumTagDropdown<int>(
              semanticLabel: _label,
              options: _skills,
              value: const {0},
              size: size,
            ),
          ),
        );

        expect(tester.getSize(_box).height, height);
        expect(
          tester.widget<StratumTag>(_tags).size,
          size == WidgetSize.small ? WidgetSize.small : WidgetSize.medium,
        );
      });
    }

    for (final (customWidth, width) in [
      (null, _parentWidth),
      (200.0, 200.0),
      (400.0, _parentWidth),
    ]) {
      testWidgets('width: a custom width of $customWidth in a $_parentWidth '
          'px parent draws a $width px box', (tester) async {
        await tester.pumpWidget(
          _host(
            StratumTagDropdown<int>(
              semanticLabel: _label,
              options: _skills,
              customWidth: customWidth,
            ),
          ),
        );

        expect(tester.getSize(_box).width, width);
      });
    }

    testWidgets('keyboard and focus: Tab draws the focused look and a blur '
        'takes it away', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(_keyboardHost(_Holder(focusNode: focusNode)));
      final idle = _borderColor(tester);
      expect(idle, fakeTheme.color.border.defaults.normal);

      await _tabToField(tester);
      expect(focusNode.hasPrimaryFocus, isTrue);
      expect(_borderColor(tester), fakeTheme.color.border.defaults.active);
      expect(focusRingAlpha(tester, _subject), greaterThan(0));

      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(_borderColor(tester), idle);
      expect(focusRingAlpha(tester, _subject), 0);
    });

    testWidgets('open: the field keeps its focused look while the list is '
        'open, and focus returns to the field once it closes', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(_host(_Holder(focusNode: focusNode)));
      expect(_borderColor(tester), fakeTheme.color.border.defaults.normal);

      await tester.tap(_box);
      await tester.pumpAndSettle();
      expect(find.byType(MenuItemRow), findsNWidgets(_skills.length));
      expect(focusNode.hasFocus, isFalse);
      expect(_borderColor(tester), fakeTheme.color.border.defaults.active);
      expect(focusRingAlpha(tester, _subject), greaterThan(0));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(MenuItemRow), findsNothing);
      expect(focusNode.hasFocus, isTrue);
      expect(_borderColor(tester), fakeTheme.color.border.defaults.active);
    });

    group('container:', () {
      for (final (size, gap, end) in [
        (WidgetSize.large, 12.0, 8.0),
        (WidgetSize.medium, 10.0, 6.0),
        (WidgetSize.small, 8.0, 2.0),
      ]) {
        testWidgets('${size.name}: the tags end $gap px before the '
            'caret and the caret ends $end px inside the box', (tester) async {
          await tester.pumpWidget(
            _host(
              StratumTagDropdown<int>(
                options: _skills,
                semanticLabel: _label,
                value: const {0, 1, 2, 3},
                size: size,
              ),
            ),
          );
          final caret = find.descendant(
            of: _subject,
            matching: find.byType(StratumCaret),
          );
          final tags = find.descendant(
            of: _subject,
            matching: find.byType(WrapLayout),
          );

          expect(
            tester.getTopLeft(caret).dx - tester.getTopRight(tags).dx,
            closeTo(gap, 0.01),
          );
          expect(
            tester.getTopRight(_box).dx - tester.getTopRight(caret).dx,
            closeTo(end, 0.01),
          );
        });
      }
    });

    group('list:', () {
      testWidgets('a tap on the box and a tap on a tag open one checkbox row '
          'per option, the picked rows ticked', (tester) async {
        await tester.pumpWidget(_host(const _Holder(value: {1})));

        await tester.tap(_box);
        await tester.pumpAndSettle();
        expect(find.byType(MenuItemRow), findsNWidgets(_skills.length));
        expect(
          tester
              .widgetList<MenuItemRow>(find.byType(MenuItemRow))
              .map((row) => row.item),
          everyElement(isA<StratumMenuItemCheckbox>()),
        );
        expect(_tickedRows(tester), ['Code']);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        await tester.tap(_tag('Code'));
        await tester.pumpAndSettle();
        expect(find.byType(MenuItemRow), findsNWidgets(_skills.length));
      });

      testWidgets('an option in the open list draws its control, then its '
          'icon, then its label', (tester) async {
        await tester.pumpWidget(
          _host(
            const _Holder(
              options: [
                StratumDropdownOption(
                  value: 0,
                  label: 'Design',
                  icon: PhosphorIconsRegular.gear,
                ),
              ],
            ),
          ),
        );
        await tester.tap(_box);
        await tester.pumpAndSettle();

        Rect inRow(Finder part) =>
            tester.getRect(find.descendant(of: _row('Design'), matching: part));
        final control = inRow(find.byType(StratumCheckbox));
        final icon = inRow(find.byType(StratumIcon));
        final label = inRow(find.text('Design'));
        expect(control.right, lessThanOrEqualTo(icon.left));
        expect(icon.right, lessThanOrEqualTo(label.left));
      });

      testWidgets('width: the list is as wide as its field', (tester) async {
        await tester.pumpWidget(_host(const _Holder(customWidth: 220)));

        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(tester.getSize(find.byType(MenuList)).width, 220);
        expect(
          tester.getTopLeft(find.byType(MenuList)).dx,
          tester.getTopLeft(_box).dx,
        );
      });

      for (final (name, key) in [
        ('Enter', LogicalKeyboardKey.enter),
        ('Space', LogicalKeyboardKey.space),
        ('Down Arrow', LogicalKeyboardKey.arrowDown),
      ]) {
        testWidgets('$name opens the list with focus on the first picked row '
            'in list order', (tester) async {
          await tester.pumpWidget(
            _keyboardHost(
              _Holder(options: _numbered(60), value: const {40, 33}),
            ),
          );
          await _tabToField(tester);

          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();

          expect(_hasFocusIn(_row('Option 33')), isTrue);
        });
      }

      testWidgets('with no pick the list opens with focus on the first '
          'enabled row, and a picked disabled row does not take it', (
        tester,
      ) async {
        await tester.pumpWidget(
          _keyboardHost(_Holder(options: _numbered(5, disabled: {0}))),
        );
        await _tabToField(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(_hasFocusIn(_row('Option 1')), isTrue);

        await tester.pumpWidget(
          _keyboardHost(
            _Holder(
              options: _numbered(5, disabled: {0, 2}),
              value: const {2},
            ),
          ),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(_hasFocusIn(_row('Option 1')), isTrue);
      });
    });

    group('one line:', () {
      testWidgets('two tags that fit share one line and show no count', (
        tester,
      ) async {
        await tester.pumpWidget(_host(const _Holder(value: {0, 1})));

        expect(_tags, findsNWidgets(2));
        expect(
          tester.getTopLeft(_tags.first).dy,
          tester.getTopLeft(_tags.last).dy,
        );
        expect(find.textContaining('+'), findsNothing);
      });

      testWidgets('tags that outgrow the field hide from the end and a count '
          'of the hidden ones follows the last shown tag', (tester) async {
        await tester.pumpWidget(
          _host(
            const _Holder(options: _five, value: {0, 1, 2, 3, 4}, maxLines: 1),
          ),
        );

        final shown = tester.widgetList<StratumTag>(_tags).toList();
        final hidden = 5 - (shown.length - 1);
        expect(hidden, greaterThan(0));
        expect(shown.last.label, '+$hidden');
        expect(
          shown.take(shown.length - 1).map((tag) => tag.label),
          ['Design', 'Code', 'Research', 'Writing', 'Testing'].take(5 - hidden),
        );
        final tops = {
          for (final tag in _tags.evaluate())
            tester.getTopLeft(find.byWidget(tag.widget)).dy,
        };
        expect(tops, hasLength(1));
        expect(tester.getSize(_box).height, 40);
      });

      testWidgets('the count counts hidden tags as a limited wrap counts '
          'them, and reads with the built-in more phrase', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            const _Holder(options: _five, value: {0, 1, 2, 3, 4}, maxLines: 1),
          ),
        );
        final shown = tester.widgetList<StratumTag>(_tags).toList();
        final hidden = 5 - (shown.length - 1);

        expect(_fieldNode(tester).label, contains('\n$hidden more\n'));
        expect(_nodesLabeled(tester, '+$hidden'), isEmpty);
        handle.dispose();
      });

      testWidgets('the count reads in Thai under a Thai app', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          Localizations(
            locale: const Locale('th'),
            delegates: const [DefaultWidgetsLocalizations.delegate],
            child: _host(
              const _Holder(
                options: _five,
                value: {0, 1, 2, 3, 4},
                maxLines: 1,
              ),
            ),
          ),
        );
        final shown = tester.widgetList<StratumTag>(_tags).toList();
        final hidden = 5 - (shown.length - 1);

        expect(
          _fieldNode(tester).label,
          contains(
            lookupStratumLabels(const Locale('th')).moreItemsPhrase(hidden),
          ),
        );
        handle.dispose();
      });

      testWidgets('at twice the text size the tags stay on one line and the '
          'box grows taller', (tester) async {
        Widget scaled(double scale) => themedHost(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: const SizedBox(
                width: _parentWidth,
                child: _Holder(
                  options: _five,
                  value: {0, 1, 2, 3, 4},
                  maxLines: 1,
                ),
              ),
            ),
          ),
        );
        await tester.pumpWidget(scaled(1));
        final unscaled = tester.getSize(_box).height;

        await tester.pumpWidget(scaled(2));

        expect(tester.getSize(_box).height, greaterThan(unscaled));
        final tops = {
          for (final tag in _tags.evaluate())
            tester.getTopLeft(find.byWidget(tag.widget)).dy,
        };
        expect(tops, hasLength(1));
      });
    });

    group('first tag wider than the box:', () {
      const wide = [
        StratumDropdownOption(
          value: 0,
          label: 'A skill name far wider than the box that holds it',
        ),
        StratumDropdownOption(value: 1, label: 'Code'),
        StratumDropdownOption(value: 2, label: 'Design'),
      ];

      testWidgets('maxLines 1: the first tag still shows, clipped, with the '
          'count after it', (tester) async {
        await tester.pumpWidget(
          _host(
            const _Holder(
              options: wide,
              value: {0, 1, 2},
              customWidth: 160,
              maxLines: 1,
            ),
          ),
        );

        final shown = tester.widgetList<StratumTag>(_tags).toList();
        expect(shown, hasLength(2));
        expect(shown.first.label, wide.first.label);
        expect(shown.last.label, '+2');
        final first = find.byWidget(shown.first);
        final count = find.byWidget(shown.last);
        expect(tester.getTopLeft(first).dy, tester.getTopLeft(count).dy);
        expect(
          tester.getTopLeft(count).dx,
          greaterThanOrEqualTo(tester.getTopRight(first).dx),
        );
        expect(
          tester.getTopRight(count).dx,
          lessThanOrEqualTo(tester.getTopRight(_box).dx),
        );
      });

      for (final size in [
        WidgetSize.large,
        WidgetSize.medium,
        WidgetSize.small,
      ]) {
        testWidgets('maxLines 1 at ${size.name}: the room kept for the count '
            "is the count tag's own width", (tester) async {
          final options = [
            const StratumDropdownOption(
              value: 0,
              label: 'A skill name far wider than the box that holds it',
            ),
            for (var i = 1; i <= 99; i++)
              StratumDropdownOption(value: i, label: 'T$i'),
          ];
          await tester.pumpWidget(
            _host(
              _Holder(
                options: options,
                value: {for (var i = 0; i <= 99; i++) i},
                customWidth: 240,
                size: size,
                maxLines: 1,
              ),
            ),
          );

          final count = find.byWidgetPredicate(
            (widget) => widget is StratumTag && widget.label == '+99',
          );
          final tags = find.descendant(
            of: _subject,
            matching: find.byType(WrapLayout),
          );
          expect(count, findsOneWidget);
          expect(
            tester.getTopRight(count).dx,
            closeTo(tester.getTopRight(tags).dx, 0.01),
          );
        });
      }

      testWidgets('maxLines 1: the count keeps its room inside the row when it '
          'gains a digit as a pick joins live', (tester) async {
        final options = [
          const StratumDropdownOption(
            value: 0,
            label: 'A skill name far wider than the box that holds it',
          ),
          for (var i = 1; i <= 10; i++)
            StratumDropdownOption(value: i, label: 'T$i'),
        ];
        Widget field(Set<int> value) => _host(
          StratumTagDropdown<int>(
            label: _label,
            options: options,
            value: value,
            customWidth: 240,
            maxLines: 1,
            onChanged: (_) {},
          ),
        );

        await tester.pumpWidget(field({for (var i = 0; i < 10; i++) i}));
        await tester.pumpWidget(field({for (var i = 0; i <= 10; i++) i}));

        final count = find.byWidgetPredicate(
          (widget) => widget is StratumTag && widget.label == '+10',
        );
        final tags = find.descendant(
          of: _subject,
          matching: find.byType(WrapLayout),
        );
        expect(count, findsOneWidget);
        expect(
          tester.getTopRight(count).dx,
          closeTo(tester.getTopRight(tags).dx, 0.01),
        );
      });

      testWidgets('maxLines 3: the first tag shows on the first row, clipped '
          'to the box', (tester) async {
        await tester.pumpWidget(
          _host(
            const _Holder(options: wide, value: {0, 1, 2}, customWidth: 160),
          ),
        );

        final first = find.widgetWithText(StratumTag, wide.first.label);
        expect(first, findsOneWidget);
        expect(
          tester.getTopRight(first).dx,
          lessThanOrEqualTo(tester.getTopRight(_box).dx),
        );
      });
    });

    group('wrapped rows:', () {
      const fourTags = {0, 1, 2, 3};

      Set<double> rowTops(WidgetTester tester) => {
        for (final tag in _tags.evaluate())
          tester.getTopLeft(find.byWidget(tag.widget)).dy,
      };

      testWidgets('four tags in a 240 px box wrap onto two rows, each a tag '
          'high and a wrap gap apart, and the box holds both', (tester) async {
        await tester.pumpWidget(
          _host(_Holder(options: _short(4), value: fourTags, customWidth: 240)),
        );

        final tops = rowTops(tester).toList()..sort();
        expect(tops, hasLength(2));
        for (final tag in tester.widgetList<StratumTag>(_tags)) {
          expect(
            tester.getSize(find.byWidget(tag)).height,
            24,
            reason: 'each row is as high as a medium tag',
          );
        }
        expect(tops[1] - tops[0], 24 + 6);
        expect(tester.getSize(_box).height, 8 + 24 + 6 + 24 + 8);
      });

      testWidgets('the box grows one row at a time up to three rows', (
        tester,
      ) async {
        Future<double> heightOf(Set<int> value) async {
          await tester.pumpWidget(
            _host(
              _Holder(
                key: ValueKey(value.length),
                options: _short(18),
                value: value,
                customWidth: 240,
              ),
            ),
          );
          return tester.getSize(_box).height;
        }

        final one = await heightOf({0, 1});
        final two = await heightOf({for (var i = 0; i < 4; i++) i});
        final three = await heightOf({for (var i = 0; i < 6; i++) i});
        final more = await heightOf({for (var i = 0; i < 18; i++) i});

        expect(one, 40);
        expect(two - one, 24 + 6);
        expect(three - two, 24 + 6);
        expect(more, three);
      });

      group('count:', () {
        final every = {for (var i = 0; i < 18; i++) i};
        final count = find.byWidgetPredicate(
          (widget) => widget is StratumTag && widget.label.startsWith('+'),
        );

        testWidgets('tags past the last row end it with a count, and no '
            'scrollable sits under the field', (tester) async {
          await tester.pumpWidget(
            _host(_Holder(options: _short(18), value: every, customWidth: 240)),
          );

          final tops = rowTops(tester).toList()..sort();
          expect(tops, hasLength(3));
          expect(count, findsOneWidget);
          expect(tester.getTopLeft(count).dy, tops.last);
          final lastRow = [
            for (final tag in tester.widgetList<StratumTag>(_tags))
              if (tester.getTopLeft(find.byWidget(tag)).dy == tops.last) tag,
          ];
          expect(lastRow.last, tester.widget<StratumTag>(count));
          expect(
            find.descendant(of: _subject, matching: find.byType(Scrollable)),
            findsNothing,
          );
        });

        testWidgets('a tap on the count opens the list', (tester) async {
          await tester.pumpWidget(
            _host(_Holder(options: _short(18), value: every, customWidth: 240)),
          );

          await tester.tap(count);
          await tester.pumpAndSettle();

          expect(find.byType(MenuItemRow), findsWidgets);
        });

        testWidgets('Tab from the field skips the count', (tester) async {
          await tester.pumpWidget(
            _keyboardHost(
              _Holder(options: _short(18), value: every, customWidth: 240),
            ),
          );
          await _tabToField(tester);
          expect(FocusManager.instance.primaryFocus, isNotNull);

          await _tabToField(tester);

          expect(_hasFocusIn(count), isFalse);
        });

        testWidgets('a screen reader reads the count as the built-in more '
            'phrase with its number', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _host(_Holder(options: _short(18), value: every, customWidth: 240)),
          );
          final hidden = int.parse(
            tester.widget<StratumTag>(count).label.substring(1),
          );

          expect(_fieldNode(tester).label, contains('\n$hidden more\n'));
          handle.dispose();
        });
      });
    });

    group('screen reader:', () {
      testWidgets('a narrowed suffix and a wrapped button read their whole '
          'text', (tester) async {
        final handle = tester.ensureSemantics();
        final suffix = 'x' * 40;
        await tester.pumpWidget(
          _host(
            _Holder(
              customWidth: 140,
              value: const {0, 1},
              rightItem: StratumTextInputRightItem.suffix(suffix),
            ),
          ),
        );
        expect(_fieldNode(tester).label, endsWith('\n2 selected\n$suffix'));

        Widget field(String label) => _host(
          _Holder(
            customWidth: 140,
            value: const {0, 1},
            rightItem: StratumTextInputRightItem.button(
              label: label,
              onPressed: () {},
            ),
          ),
        );
        await tester.pumpWidget(field('Add'));
        final oneLine = tester.getSize(find.byType(StratumButton)).height;

        const label = 'Add one more skill to this list';
        await tester.pumpWidget(field(label));
        expect(
          tester.getSize(find.byType(StratumButton)).height,
          greaterThan(oneLine),
        );
        final text = find.descendant(
          of: find.byType(StratumButton),
          matching: find.text(label),
        );
        expect(
          tester.widget<Text>(text).overflow,
          isNot(TextOverflow.ellipsis),
        );
        expect(
          tester.renderObject<RenderParagraph>(text).didExceedMaxLines,
          isFalse,
        );
        expect(
          find.descendant(of: _subject, matching: find.bySemanticsLabel(label)),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
        handle.dispose();
      });

      testWidgets('the field reads its label, then its tag labels, then the '
          'picked count', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(const _Holder(value: {0, 1})));

        expect(_fieldNode(tester).label, '$_label\nDesign\nCode\n2 selected');
        handle.dispose();
      });

      testWidgets('the field is one button node that reads its name, its '
          'tags, and its count, collapsed while the list is closed', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(const _Holder(value: {0, 1})));

        final data = _fieldNode(tester).getSemanticsData();
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.flagsCollection.isExpanded, Tristate.isFalse);
        expect(data.hasAction(SemanticsAction.tap), isTrue);
        expect(data.role, isNot(SemanticsRole.comboBox));
        final remove = _nodesLabeled(tester, 'Remove Design').single;
        expect(remove.getSemanticsData().flagsCollection.isButton, isTrue);
        expect(tester.takeException(), isNull);
        handle.dispose();
      });

      testWidgets('a required field reads its one button node as required, an '
          'optional one does not', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(const _Holder(value: {0, 1}, isRequired: true)),
        );

        var data = _fieldNode(tester).getSemanticsData();
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.flagsCollection.isRequired, Tristate.isTrue);

        await tester.pumpWidget(_host(const _Holder(value: {0, 1})));
        data = _fieldNode(tester).getSemanticsData();
        expect(data.flagsCollection.isRequired, isNot(Tristate.isTrue));
        handle.dispose();
      });

      testWidgets('the same node reads expanded while the list is open', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(const _Holder(value: {0})));

        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(
          _fieldNode(tester).getSemanticsData().flagsCollection.isExpanded,
          Tristate.isTrue,
        );
        handle.dispose();
      });

      testWidgets('a field with no label reads its screen-reader name first '
          'in the one node', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            const StratumTagDropdown<int>(
              semanticLabel: 'Pick skills',
              options: _skills,
              value: {0},
            ),
          ),
        );

        final nodes = _nodesLabeled(tester, 'Pick skills\nDesign\n1 selected');
        expect(nodes, hasLength(1));
        expect(
          nodes.single.getSemanticsData().flagsCollection.isButton,
          isTrue,
        );
        handle.dispose();
      });

      testWidgets('the open list reads as a menu whose rows are menu item '
          'checkboxes, the ticked rows checked', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(const _Holder(options: _skills, value: {0, 2})),
        );

        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(_nodesWithRole(tester, SemanticsRole.menu), hasLength(1));
        expect(_nodesWithRole(tester, SemanticsRole.comboBox), isEmpty);
        final rows = _nodesWithRole(tester, SemanticsRole.menuItemCheckbox);
        expect(
          {
            for (final row in rows)
              row.label: row.getSemanticsData().flagsCollection.isChecked,
          },
          {
            'Design': CheckedState.isTrue,
            'Code': CheckedState.isFalse,
            'Research': CheckedState.isTrue,
            'Writing': CheckedState.isFalse,
          },
        );
        expect(tester.takeException(), isNull);
        handle.dispose();
      });

      test(
        'a field with no label and no screen-reader name does not build',
        () {
          expect(
            () => StratumTagDropdown<int>(options: _skills),
            throwsAssertionError,
          );
          expect(
            () => StratumTagDropdown<int>(
              label: '',
              semanticLabel: '',
              options: _skills,
            ),
            throwsAssertionError,
          );
        },
      );

      testWidgets('a field with no tag reads no count', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(const _Holder()));

        expect(_nodesLabeled(tester, '0 selected'), isEmpty);
        expect(_nodesLabeled(tester, _label), isNotEmpty);
        handle.dispose();
      });

      testWidgets("the Developer's count replaces the built-in phrase in the "
          'reading and the announcement', (tester) async {
        final handle = tester.ensureSemantics();
        final events = <String>[];
        _recordAnnouncements(tester, events);
        await tester.pumpWidget(
          _host(const _Holder(value: {0}, pickedCountLabel: 'One skill')),
        );
        expect(_fieldNode(tester).label, '$_label\nDesign\nOne skill');

        await tester.tap(_box);
        await tester.pumpAndSettle();
        await tester.tap(_row('Code'));
        await tester.pumpAndSettle();

        expect(events, ['One skill']);
        handle.dispose();
      });

      testWidgets('a tick announces the count and an untick announces the '
          'new count', (tester) async {
        final events = <String>[];
        _recordAnnouncements(tester, events);
        await tester.pumpWidget(_host(const _Holder(value: {0, 1})));
        await tester.tap(_box);
        await tester.pumpAndSettle();

        await tester.tap(_row('Research'));
        await tester.pumpAndSettle();
        expect(events, ['3 selected']);

        await tester.tap(_row('Design'));
        await tester.pumpAndSettle();
        expect(events, ['3 selected', '2 selected']);
      });

      testWidgets('a set the app leaves as it was announces nothing', (
        tester,
      ) async {
        final events = <String>[];
        _recordAnnouncements(tester, events);
        await tester.pumpWidget(
          _host(
            StratumTagDropdown<int>(
              label: _label,
              options: _skills,
              value: const {0, 1},
              onChanged: (_) {},
            ),
          ),
        );
        await tester.tap(_box);
        await tester.pumpAndSettle();

        await tester.tap(_row('Research'));
        await tester.pumpAndSettle();

        expect(events, isEmpty);
      });

      testWidgets('the count announces in Thai under a Thai app', (
        tester,
      ) async {
        final events = <String>[];
        _recordAnnouncements(tester, events);
        await tester.pumpWidget(
          Localizations(
            locale: const Locale('th'),
            delegates: const [DefaultWidgetsLocalizations.delegate],
            child: _host(const _Holder(value: {0, 1})),
          ),
        );
        await tester.tap(_box);
        await tester.pumpAndSettle();

        await tester.tap(_row('Research'));
        await tester.pumpAndSettle();

        expect(events, [
          lookupStratumLabels(const Locale('th')).pickedCountPhrase(3),
        ]);
      });

      testWidgets('each remove button reads Remove and its tag, and a screen '
          'reader tap on it removes the tag with no Tab stop', (tester) async {
        final handle = tester.ensureSemantics();
        final log = <Set<int>>[];
        await tester.pumpWidget(_host(_Holder(log: log, value: const {0, 1})));

        expect(_nodesLabeled(tester, 'Remove Design'), hasLength(1));
        expect(_nodesLabeled(tester, 'Remove Code'), hasLength(1));
        tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
          _nodesLabeled(tester, 'Remove Design').single.id,
          SemanticsAction.tap,
        );
        await tester.pump();

        expect(log, [
          {1},
        ]);
        handle.dispose();
      });

      testWidgets("the Developer's remove word replaces the built-in word", (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(const _Holder(value: {0}, removeLabel: 'Delete')),
        );

        expect(_nodesLabeled(tester, 'Delete Design'), hasLength(1));
        expect(_nodesLabeled(tester, 'Remove Design'), isEmpty);
        handle.dispose();
      });
    });

    group('tick:', () {
      testWidgets('a tick keeps the list open, adds a tag, and sends the '
          'whole set as a new set', (tester) async {
        final log = <Set<int>>[];
        final held = <int>{1};
        await tester.pumpWidget(_host(_Holder(log: log, value: held)));
        await tester.tap(_box);
        await tester.pumpAndSettle();

        await tester.tap(_row('Design'));
        await tester.pumpAndSettle();

        expect(find.byType(MenuItemRow), findsNWidgets(_skills.length));
        expect(log, [
          {1, 0},
        ]);
        expect(held, {1});
        expect(tester.widgetList<StratumTag>(_tags).map((tag) => tag.label), [
          'Code',
          'Design',
        ]);
      });

      testWidgets('an untick drops the tag and sends the whole set the same '
          'way', (tester) async {
        final log = <Set<int>>[];
        await tester.pumpWidget(_host(_Holder(log: log, value: const {0, 1})));
        await tester.tap(_box);
        await tester.pumpAndSettle();

        await tester.tap(_row('Design'));
        await tester.pumpAndSettle();

        expect(find.byType(MenuItemRow), findsNWidgets(_skills.length));
        expect(log, [
          {1},
        ]);
        expect(_tag('Design'), findsNothing);
        expect(_tag('Code'), findsOneWidget);
      });

      testWidgets('removing the first tag keeps the next tag, which keeps its '
          'state', (tester) async {
        await tester.pumpWidget(_host(const _Holder(value: {0, 1, 2})));
        final next = tester.element(_tag('Code'));

        await tester.tap(_removeOf('Design'));
        await tester.pump();

        expect(_tag('Design'), findsNothing);
        expect(tester.element(_tag('Code')), same(next));
        expect(next.mounted, isTrue);
      });

      testWidgets('a value no option holds draws no tag and stays in the set '
          'the app receives', (tester) async {
        final log = <Set<int>>[];
        await tester.pumpWidget(_host(_Holder(log: log, value: const {9, 0})));
        expect(_tags, findsOneWidget);

        await tester.tap(_removeOf('Design'));
        await tester.pump();

        expect(log, [
          {9},
        ]);
      });
    });

    group('remove button:', () {
      testWidgets('a press unticks the row, drops the tag, sends the set, and '
          'leaves the list closed', (tester) async {
        final log = <Set<int>>[];
        await tester.pumpWidget(_host(_Holder(log: log, value: const {0, 1})));

        await tester.tap(_removeOf('Design'));
        await tester.pumpAndSettle();

        expect(log, [
          {1},
        ]);
        expect(_tag('Design'), findsNothing);
        expect(find.byType(MenuItemRow), findsNothing);

        await tester.tap(_box);
        await tester.pumpAndSettle();
        expect(_tickedRows(tester), ['Code']);
      });

      testWidgets('a press while the list is open removes the tag, unticks its '
          'row, and keeps the list open', (tester) async {
        final log = <Set<int>>[];
        await tester.pumpWidget(_host(_Holder(log: log, value: const {0, 1})));
        await tester.tap(_box);
        await tester.pumpAndSettle();

        await tester.tap(_removeOf('Code'));
        await tester.pumpAndSettle();

        expect(log, [
          {0},
        ]);
        expect(find.byType(MenuItemRow), findsWidgets);
        expect(_tickedRows(tester), ['Design']);
      });

      testWidgets('Tab moves past the remove buttons to the next stop', (
        tester,
      ) async {
        final first = FocusNode();
        final next = FocusNode();
        addTearDown(first.dispose);
        addTearDown(next.dispose);
        await tester.pumpWidget(
          _keyboardHost(
            Column(
              children: [
                _Holder(value: const {0, 1}, focusNode: first),
                Focus(focusNode: next, child: const SizedBox(height: 10)),
              ],
            ),
          ),
        );
        await _tabToField(tester);
        expect(first.hasPrimaryFocus, isTrue);

        await _tabToField(tester);

        expect(next.hasPrimaryFocus, isTrue);
      });

      testWidgets('a press moves focus to the field', (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        await tester.pumpWidget(
          _host(_Holder(value: const {0, 1}, focusNode: focusNode)),
        );

        await tester.tap(_removeOf('Code'));
        await tester.pumpAndSettle();

        expect(focusNode.hasPrimaryFocus, isTrue);
      });

      for (final size in [
        WidgetSize.large,
        WidgetSize.medium,
        WidgetSize.small,
      ]) {
        for (final maxLines in [1, 3]) {
          testWidgets(
            'tap area: at ${size.name} with $maxLines line(s) and a nonlinear '
            'text scaler the remove hit rect is as tall as its tag',
            (tester) async {
              final handle = tester.ensureSemantics();
              await tester.pumpWidget(
                themedHost(
                  Builder(
                    builder: (context) => MediaQuery(
                      data: MediaQuery.of(context)
                          .copyWith(textScaler: const _GrowSmallScaler()),
                      child: SizedBox(
                        width: _parentWidth,
                        child: _Holder(
                          value: const {0},
                          size: size,
                          maxLines: maxLines,
                        ),
                      ),
                    ),
                  ),
                ),
              );

              final rect = _semanticsRect(tester, 'Remove Design');
              final tag = tester.getRect(_tag('Design'));
              expect(rect.height, moreOrLessEquals(tag.height));
              handle.dispose();
            },
          );

          testWidgets(
            'tap area: at ${size.name} with $maxLines line(s) and twice the '
            'text size the remove hit rect is no wider than its button and a '
            'tap on the label beside it opens the list',
            (tester) async {
              final handle = tester.ensureSemantics();
              final log = <Set<int>>[];
              await tester.pumpWidget(
                themedHost(
                  Builder(
                    builder: (context) => MediaQuery(
                      data: MediaQuery.of(context)
                          .copyWith(textScaler: const TextScaler.linear(2)),
                      child: SizedBox(
                        width: _parentWidth,
                        child: _Holder(
                          log: log,
                          value: const {0},
                          size: size,
                          maxLines: maxLines,
                        ),
                      ),
                    ),
                  ),
                ),
              );

              final rect = _semanticsRect(tester, 'Remove Design');
              final button = tester.getSize(_removeOf('Design')).width;
              expect(rect.width, lessThanOrEqualTo(max(24, button) + 0.01));
              final label = tester.getRect(
                find.descendant(
                  of: _tag('Design'),
                  matching: find.text('Design'),
                ),
              );
              final x = min(label.right - 2, rect.left - 1);
              expect(label.contains(Offset(x, label.center.dy)), isTrue);
              await tester.tapAt(Offset(x, label.center.dy));
              await tester.pumpAndSettle();

              expect(log, isEmpty);
              expect(find.byType(MenuItemRow), findsWidgets);
              handle.dispose();
            },
          );
        }
      }

      for (final size in [
        WidgetSize.large,
        WidgetSize.medium,
        WidgetSize.small,
      ]) {
        for (final maxLines in [1, 3]) {
          testWidgets(
            'tap area: at ${size.name} with $maxLines line(s) and twice the '
            'text size the remove hit rect is as tall as its tag and inside it',
            (tester) async {
              final handle = tester.ensureSemantics();
              await tester.pumpWidget(
                themedHost(
                  Builder(
                    builder: (context) => MediaQuery(
                      data: MediaQuery.of(context)
                          .copyWith(textScaler: const TextScaler.linear(2)),
                      child: SizedBox(
                        width: _parentWidth,
                        child: _Holder(
                          value: const {0},
                          size: size,
                          maxLines: maxLines,
                        ),
                      ),
                    ),
                  ),
                ),
              );

              final rect = _semanticsRect(tester, 'Remove Design');
              final tag = tester.getRect(_tag('Design'));
              expect(rect.height, moreOrLessEquals(tag.height));
              expect(rect.width, greaterThanOrEqualTo(24));
              expect(
                tag.inflate(0.01).expandToInclude(rect),
                tag.inflate(0.01),
              );
              handle.dispose();
            },
          );

          testWidgets(
            'tap area: at ${size.name} with $maxLines line(s) right to left '
            'the remove hit rect is as tall as its tag, at least 24 px wide, '
            'and inside the tag',
            (tester) async {
              final handle = tester.ensureSemantics();
              await tester.pumpWidget(
                themedHost(
                  textDirection: TextDirection.rtl,
                  SizedBox(
                    width: _parentWidth,
                    child: _Holder(
                      value: const {0},
                      size: size,
                      maxLines: maxLines,
                    ),
                  ),
                ),
              );

              final rect = _semanticsRect(tester, 'Remove Design');
              final tag = tester.getRect(_tag('Design'));
              expect(rect.height, moreOrLessEquals(tag.height));
              expect(rect.width, greaterThanOrEqualTo(24));
              expect(
                tag.inflate(0.01).expandToInclude(rect),
                tag.inflate(0.01),
              );
              expect(rect.center.dx, lessThan(tag.center.dx));
              handle.dispose();
            },
          );
        }
      }

      for (final size in [
        WidgetSize.large,
        WidgetSize.medium,
        WidgetSize.small,
      ]) {
        for (final platform in [
          TargetPlatform.iOS,
          TargetPlatform.android,
          TargetPlatform.macOS,
          TargetPlatform.linux,
        ]) {
          for (final maxLines in [1, 3]) {
            testWidgets(
              'tap area: at ${size.name} on ${platform.name} with $maxLines '
              'line(s) the remove hit rect is as tall as its tag, at least '
              '24 px wide, and inside the tag',
              (tester) async {
                debugDefaultTargetPlatformOverride = platform;
                addTearDown(() => debugDefaultTargetPlatformOverride = null);
                final handle = tester.ensureSemantics();
                await tester.pumpWidget(
                  _host(
                    _Holder(value: const {0}, size: size, maxLines: maxLines),
                  ),
                );

                final rect = _semanticsRect(tester, 'Remove Design');
                final tag = tester.getRect(_tag('Design'));
                expect(rect.height, moreOrLessEquals(tag.height));
                expect(rect.width, greaterThanOrEqualTo(24));
                expect(
                  tag.inflate(0.01).expandToInclude(rect),
                  tag.inflate(0.01),
                );
                handle.dispose();
              },
            );
          }

          testWidgets(
            'tap area: at ${size.name} on ${platform.name} two wrapped tags '
            'on different rows share no remove hit area',
            (tester) async {
              debugDefaultTargetPlatformOverride = platform;
              addTearDown(() => debugDefaultTargetPlatformOverride = null);
              final handle = tester.ensureSemantics();
              await tester.pumpWidget(
                _host(
                  _Holder(
                    options: _short(4),
                    value: const {0, 1, 2, 3},
                    customWidth: 240,
                    size: size,
                  ),
                ),
              );

              expect(
                {for (var i = 0; i < 4; i++) tester.getTopLeft(_tag('T$i')).dy},
                hasLength(2),
                reason: 'four tags wrap onto two rows',
              );
              final rects = [
                for (var i = 0; i < 4; i++)
                  _semanticsRect(tester, 'Remove T$i'),
              ];
              for (var a = 0; a < rects.length; a++) {
                for (var b = a + 1; b < rects.length; b++) {
                  expect(
                    rects[a].overlaps(rects[b]),
                    isFalse,
                    reason: '${rects[a]} and ${rects[b]}',
                  );
                }
              }
              handle.dispose();
            },
          );

          testWidgets(
            'tap area: at ${size.name} on ${platform.name} the open list rows '
            'meet the platform tap target and unticking a row removes its tag',
            (tester) async {
              debugDefaultTargetPlatformOverride = platform;
              addTearDown(() => debugDefaultTargetPlatformOverride = null);
              final handle = tester.ensureSemantics();
              await tester.pumpWidget(
                _host(_Holder(value: const {0, 1}, size: size)),
              );
              await tester.tap(_box);
              await tester.pumpAndSettle();

              final target = switch (platform) {
                TargetPlatform.iOS => 44.0,
                TargetPlatform.android => 48.0,
                _ => 24.0,
              };
              final rows = find.byType(MenuItemRow);
              expect(rows, findsWidgets);
              for (final row in rows.evaluate()) {
                final rowSize = tester.getSize(find.byWidget(row.widget));
                expect(rowSize.height, greaterThanOrEqualTo(target));
                expect(rowSize.width, greaterThanOrEqualTo(target));
              }
              await tester.tap(_row('Code'));
              await tester.pumpAndSettle();
              expect(_tag('Code'), findsNothing);
              expect(_tag('Design'), findsOneWidget);
              handle.dispose();
            },
          );
        }
      }
    });

    group('Backspace:', () {
      testWidgets('removes the last tag and sends the set', (tester) async {
        final log = <Set<int>>[];
        await tester.pumpWidget(
          _keyboardHost(_Holder(log: log, value: const {0, 1, 2})),
        );
        await _tabToField(tester);

        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.pumpAndSettle();

        expect(log, [
          {0, 1},
        ]);
        expect(_tag('Research'), findsNothing);
        expect(_tags, findsNWidgets(2));
      });

      testWidgets('with no tag it sends nothing, and a typed character '
          'changes nothing', (tester) async {
        final log = <Set<int>>[];
        await tester.pumpWidget(
          _keyboardHost(_Holder(log: log, value: const {0})),
        );
        await _tabToField(tester);

        await tester.sendKeyEvent(LogicalKeyboardKey.keyA, character: 'a');
        await tester.pumpAndSettle();
        expect(log, isEmpty);
        expect(_tags, findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.pumpAndSettle();
        expect(log, hasLength(1));
      });
    });

    group('items:', () {
      const icon = IconData(0xe001);
      final sizes = [WidgetSize.large, WidgetSize.medium, WidgetSize.small];

      for (final size in sizes) {
        testWidgets('a left icon and a right button draw at the ${size.name} '
            'step', (tester) async {
          final step = StratumTextInputMetrics.of(size);
          await tester.pumpWidget(
            _host(
              _Holder(
                size: size,
                leftItem: const StratumTextInputLeftItem.icon(icon: icon),
                rightItem: StratumTextInputRightItem.button(
                  label: 'Add',
                  onPressed: () {},
                ),
              ),
            ),
          );

          final items = tester
              .widgetList<TextInputItem>(find.byType(TextInputItem))
              .toList();
          expect(items, hasLength(2));
          expect(items.map((item) => item.step), [size, size]);
          expect(
            tester
                .widget<Icon>(
                  find.descendant(
                    of: find.byType(TextInputItem).first,
                    matching: find.byType(Icon),
                  ),
                )
                .size,
            step.iconSize,
          );
          expect(
            tester.widget<StratumButton>(find.byType(StratumButton)).size,
            step.buttonSize,
          );
          expect(find.text('Add'), findsOneWidget);
          expect(tester.getSize(_box).height, step.height);
        });
      }

      testWidgets('a dropdown item opens its own list and leaves the tag '
          'list closed', (tester) async {
        await tester.pumpWidget(
          _host(
            const _Holder(
              value: {0},
              leftItem: StratumTextInputLeftItem.dropdown(
                StratumTextDropdown<int>(
                  options: [
                    StratumDropdownOption(value: 0, label: 'Newest'),
                    StratumDropdownOption(value: 1, label: 'Oldest'),
                  ],
                  value: 0,
                  semanticLabel: 'Sort by',
                ),
              ),
            ),
          ),
        );
        await tester.tap(find.byType(StratumTextDropdown<int>));
        await tester.pumpAndSettle();
        expect(_row('Oldest'), findsOneWidget);
        expect(_row('Research'), findsNothing);
      });

      testWidgets('a prefix and a suffix fill the height of the box', (
        tester,
      ) async {
        // Wide enough that both items, the tag, and the 24 px caret fit.
        await tester.pumpWidget(
          themedHost(
            const SizedBox(
              width: 400,
              child: _Holder(
                value: {0},
                leftItem: StratumTextInputLeftItem.prefix('https://'),
                rightItem: StratumTextInputRightItem.suffix('.com'),
              ),
            ),
          ),
        );

        final box = tester.getSize(_box).height;
        for (final item
            in tester.widgetList(find.byType(TextInputItem)).indexed) {
          expect(tester.getSize(find.byWidget(item.$2)).height, box);
        }
        expect(_tags, findsOneWidget);
      });

      testWidgets('a field too narrow for its items clips its value row and '
          'throws nothing, also at twice the text size', (tester) async {
        Widget field({required double scale, required double width}) =>
            themedHost(
              Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(scale)),
                  child: SizedBox(
                    width: _parentWidth,
                    child: _Holder(
                      value: const {0, 1},
                      customWidth: width,
                      leftItem: const StratumTextInputLeftItem.prefix(
                        'https://',
                      ),
                      rightItem: const StratumTextInputRightItem.suffix('.com'),
                    ),
                  ),
                ),
              ),
            );
        for (final (scale, width) in [
          (1.0, 160.0),
          (1.0, 60.0),
          (2.0, 300.0),
        ]) {
          await tester.pumpWidget(field(scale: scale, width: width));
          expect(tester.takeException(), isNull, reason: '$scale at $width');
        }
      });

      for (final size in sizes) {
        testWidgets('a long suffix in a 140 px box is cut short and leaves the '
            'first tag and its remove button whole inside the box at the '
            '${size.name} step', (tester) async {
          await tester.pumpWidget(
            _host(
              _Holder(
                size: size,
                customWidth: 140,
                value: const {0, 1, 2},
                rightItem: StratumTextInputRightItem.suffix('x' * 40),
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          final box = tester.getRect(_box);
          final tag = tester.getRect(_visibleFirstTag);
          expect(tag.width, greaterThanOrEqualTo(_leastTagWidth(tester)));
          expect(box.contains(tag.topLeft), isTrue);
          expect(box.contains(tag.bottomRight), isTrue);
          final remove = tester.getRect(
            find.byType(StratumBadgeCloseButton).first,
          );
          expect(remove.right, lessThanOrEqualTo(tag.right));
          expect(
            tester.getRect(find.byType(TextInputItem)).right,
            lessThanOrEqualTo(box.right),
          );
        });
      }

      testWidgets('a long button label in a 140 px box wraps, grows the box, '
          'and leaves a tag painted', (tester) async {
        Widget field(String label) => _host(
          _Holder(
            customWidth: 140,
            value: const {0, 1, 2},
            rightItem: StratumTextInputRightItem.button(
              label: label,
              onPressed: () {},
            ),
          ),
        );
        await tester.pumpWidget(field('Add'));
        final oneLine = tester.getSize(_box).height;

        await tester.pumpWidget(field('Add one more skill to this list'));

        expect(tester.takeException(), isNull);
        final box = tester.getRect(_box);
        expect(box.height, greaterThan(oneLine));
        final tag = tester.getRect(_visibleFirstTag);
        expect(tag.width, greaterThanOrEqualTo(_leastTagWidth(tester)));
        expect(box.contains(tag.topLeft), isTrue);
        expect(box.contains(tag.bottomRight), isTrue);
      });

      for (final size in [WidgetSize.medium, WidgetSize.large]) {
        for (final width in [100.0, 140.0]) {
          testWidgets('target size: a narrowed button in a $width px box at '
              'the ${size.name} step stays at least its tap target wide and '
              'acts', (tester) async {
            var presses = 0;
            await tester.pumpWidget(
              _host(
                _Holder(
                  size: size,
                  customWidth: width,
                  value: const {0, 1, 2},
                  rightItem: StratumTextInputRightItem.button(
                    label: 'Add new tag',
                    onPressed: () => presses++,
                  ),
                ),
              ),
            );

            expect(tester.takeException(), isNull);
            final box = tester.getRect(_box);
            final button = tester.getRect(find.byType(StratumButton));
            expect(
              button.width,
              greaterThanOrEqualTo(
                fieldTargetExtent(
                  step: size,
                  platform: defaultTargetPlatform,
                  boxHeight: StratumTextInputMetrics.of(size).height,
                ),
              ),
            );
            expect(button.right, lessThanOrEqualTo(box.right));
            await tester.tapAt(button.center);
            await tester.pump(const Duration(milliseconds: 500));
            expect(presses, 1);
            expect(find.byType(MenuItemRow), findsNothing);
          });
        }
      }

      testWidgets('a long prefix and a long suffix in a 140 px box share the '
          'cut, so both still show', (tester) async {
        await tester.pumpWidget(
          _host(
            _Holder(
              customWidth: 140,
              value: const {0, 1, 2},
              leftItem: StratumTextInputLeftItem.prefix('p' * 40),
              rightItem: StratumTextInputRightItem.suffix('s' * 40),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        final items = find.byType(TextInputItem);
        final prefix = tester.getSize(items.first).width;
        final suffix = tester.getSize(items.last).width;
        expect(prefix, greaterThan(0));
        expect(prefix, moreOrLessEquals(suffix, epsilon: 0.5));
      });

      testWidgets('a wrapped button taller than the first row paints inside '
          'the box, beside the placeholder and beside tag rows', (
        tester,
      ) async {
        for (final value in const [
          <int>{},
          {0, 1, 2},
        ]) {
          await tester.pumpWidget(
            _host(
              _Holder(
                key: ValueKey(value.length),
                customWidth: 140,
                value: value,
                placeholder: _placeholder,
                rightItem: StratumTextInputRightItem.button(
                  label: 'Add one more skill to this list',
                  onPressed: () {},
                ),
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          final box = tester.getRect(_box);
          final button = tester.getRect(find.byType(StratumButton));
          final reason = '${value.length} tags';
          expect(button.top, greaterThanOrEqualTo(box.top), reason: reason);
          expect(button.bottom, lessThanOrEqualTo(box.bottom), reason: reason);
        }
      });

      testWidgets('a dropdown item with a long option in a 140 px box '
          'overflows nothing', (tester) async {
        await tester.pumpWidget(
          _host(
            _Holder(
              customWidth: 140,
              value: const {0, 1},
              leftItem: StratumTextInputLeftItem.dropdown(
                StratumTextDropdown<int>(
                  options: [StratumDropdownOption(value: 0, label: 'x' * 40)],
                  value: 0,
                  semanticLabel: 'Kind',
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(find.byType(TextInputItem)).right,
          lessThanOrEqualTo(tester.getRect(_tags.first).left),
        );
      });

      testWidgets('target size: an acting button beside a long prefix in a '
          '140 px box still acts', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final calls = <String>[];
        await tester.pumpWidget(
          _host(
            _Holder(
              size: WidgetSize.medium,
              customWidth: 140,
              value: const {0, 1},
              leftItem: StratumTextInputLeftItem.prefix('x' * 40),
              rightItem: StratumTextInputRightItem.button(
                label: 'Add',
                onPressed: () => calls.add('right'),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        final center = tester.getCenter(find.byType(StratumButton));
        for (final offset in const [
          Offset.zero,
          Offset(12, 12),
          Offset(-12, -12),
        ]) {
          await tester.tapAt(center + offset);
          await tester.pump(const Duration(milliseconds: 500));
        }
        expect(calls, ['right', 'right', 'right']);
        expect(find.byType(MenuItemRow), findsNothing);
      });

      testWidgets('keyboard and focus: in a 140 px box Tab visits the left '
          'item, the field, then the right item', (tester) async {
        final field = FocusNode();
        addTearDown(field.dispose);
        final calls = <String>[];
        await tester.pumpWidget(
          _keyboardHost(
            _Holder(
              focusNode: field,
              customWidth: 140,
              value: const {0},
              leftItem: StratumTextInputLeftItem.dropdown(
                StratumTextDropdown<int>(
                  options: [StratumDropdownOption(value: 0, label: 'x' * 40)],
                  value: 0,
                  semanticLabel: 'Kind',
                ),
              ),
              rightItem: StratumTextInputRightItem.button(
                label: 'Add',
                onPressed: () => calls.add('right'),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);

        await _tabToField(tester);
        expect(_hasFocusIn(find.byType(TextInputItem).first), isTrue);
        await _tabToField(tester);
        expect(field.hasPrimaryFocus, isTrue);
        await _tabToField(tester);
        expect(_hasFocusIn(find.byType(TextInputItem).last), isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(calls, ['right']);
        expect(tester.takeException(), isNull);
      });

      testWidgets('a press on a tag body, on the box between tags, and on a '
          'narrowed suffix each open the list', (tester) async {
        await tester.pumpWidget(
          _host(
            _Holder(
              customWidth: 140,
              value: const {0, 1},
              rightItem: StratumTextInputRightItem.suffix('x' * 40),
            ),
          ),
        );
        final box = tester.getRect(_box);
        final tagBody = tester.getCenter(
          find.descendant(of: _tag('Design'), matching: find.text('Design')),
        );
        final suffix = tester.getCenter(find.byType(TextInputItem));
        final between = Offset(box.center.dx, box.bottom - 2);

        for (final point in [tagBody, between, suffix]) {
          await tester.tapAt(point);
          await tester.pumpAndSettle();
          expect(_row('Research'), findsOneWidget, reason: '$point');
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
          expect(_row('Research'), findsNothing, reason: '$point');
        }
      });

      testWidgets('the placeholder and a one-row field keep the item and the '
          'caret on the box middle', (tester) async {
        Widget field({required Set<int> value, required int maxLines}) =>
            themedHost(
              Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: const TextScaler.linear(2)),
                  child: SizedBox(
                    width: _parentWidth,
                    child: _Holder(
                      value: value,
                      maxLines: maxLines,
                      leftItem: const StratumTextInputLeftItem.icon(
                        icon: IconData(0xe001),
                      ),
                    ),
                  ),
                ),
              ),
            );
        final icon = find.descendant(
          of: find.byType(TextInputItem),
          matching: find.byType(Icon),
        );

        for (final (value, maxLines) in [
          (const <int>{}, 3),
          (const {0, 1}, 1),
        ]) {
          await tester.pumpWidget(field(value: value, maxLines: maxLines));
          final middle = tester.getCenter(_box).dy;
          expect(tester.takeException(), isNull);
          expect(
            tester.getCenter(icon).dy,
            closeTo(middle, 0.5),
            reason: 'icon, $value at $maxLines lines',
          );
          expect(
            tester.getCenter(find.byType(StratumCaret)).dy,
            closeTo(middle, 0.5),
            reason: 'caret, $value at $maxLines lines',
          );
        }
      });

      testWidgets('at twice the text size an icon item and the caret center '
          'on the first tag row', (tester) async {
        await tester.pumpWidget(
          themedHost(
            Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2)),
                child: SizedBox(
                  width: _parentWidth,
                  child: _Holder(
                    options: _short(6),
                    value: const {0, 1, 2, 3, 4, 5},
                    leftItem: const StratumTextInputLeftItem.icon(
                      icon: IconData(0xe001),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        final rows = {
          for (final tag in tester.widgetList(_tags))
            tester.getCenter(find.byWidget(tag)).dy.round(),
        };
        expect(rows, hasLength(3));
        final firstCenter = tester.getCenter(_tags.first).dy;
        expect(
          tester
              .getCenter(
                find.descendant(
                  of: find.byType(TextInputItem),
                  matching: find.byType(Icon),
                ),
              )
              .dy,
          closeTo(firstCenter, 0.5),
        );
        expect(
          tester.getCenter(find.byType(StratumCaret)).dy,
          closeTo(firstCenter, 0.5),
        );
        expect(
          tester.getSize(find.byType(TextInputItem)).height,
          tester.getSize(_box).height,
        );
      });

      testWidgets('a declared shortcut shows its caps while no tag does and '
          'is read by no screen reader', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(_declared(child: _Holder(shortcut: _findShortcut()))),
        );
        expect(find.byType(StratumShortcutGroup), findsOneWidget);
        expect(_nodesLabeled(tester, 'K'), isEmpty);

        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _host(
            _declared(
              child: _Holder(shortcut: _findShortcut(), value: const {0}),
            ),
          ),
        );
        expect(find.byType(StratumShortcutGroup), findsNothing);

        await tester.pumpWidget(
          _host(
            _declared(child: _Holder(shortcut: _findShortcut(), loading: true)),
          ),
        );
        expect(find.byType(StratumShortcutGroup), findsNothing);
        handle.dispose();
      }, variant: _macOS);

      group('shortcut name:', () {
        Widget field({
          Set<int> value = const {},
          StratumShortcutHintVisibility visibility = .always,
          bool shortcutDisabled = false,
          bool disabled = false,
          List<int>? runs,
        }) => _host(
          _declared(
            declared: _findShortcut(runs: runs, disabled: shortcutDisabled),
            visibility: visibility,
            child: _Holder(
              value: value,
              disabled: disabled,
              shortcut: _findShortcut(),
            ),
          ),
        );

        testWidgets(
          'screen reader: the name ends with the key phrase while caps show',
          (tester) async {
            final handle = tester.ensureSemantics();
            await tester.pumpWidget(field());

            expect(_fieldNode(tester).label, '$_label, Command K');
            expect(
              _fieldNode(tester).getSemanticsData().flagsCollection.isButton,
              isTrue,
            );
            handle.dispose();
          },
          variant: _macOS,
        );

        testWidgets(
          'screen reader: the name ends with the control key phrase under '
          'Windows',
          (tester) async {
            final handle = tester.ensureSemantics();
            await tester.pumpWidget(field());

            expect(_fieldNode(tester).label, '$_label, Control K');
            handle.dispose();
          },
          variant: _windows,
        );

        testWidgets('screen reader: the name keeps the key phrase before the '
            'tags once a tag hides the caps', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(field(value: const {0}));

          expect(find.byType(StratumShortcutGroup), findsNothing);
          expect(
            _fieldNode(tester).label,
            '$_label, Command K\nDesign\n1 selected',
          );
          handle.dispose();
        }, variant: _macOS);

        testWidgets('screen reader: the name holds no key phrase under the '
            'hint visibility never', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(field(visibility: .never));

          expect(_nodesLabeled(tester, _label), hasLength(1));
          expect(_nodesLabeled(tester, '$_label, Command K'), isEmpty);
          handle.dispose();
        }, variant: _macOS);

        for (final disabled in [false, true]) {
          testWidgets('screen reader: a field with no label reads its '
              'screen-reader name, a comma, then the key phrase in one node '
              '(disabled: $disabled)', (tester) async {
            final handle = tester.ensureSemantics();
            await tester.pumpWidget(
              _host(
                _declared(
                  child: StratumTagDropdown<int>(
                    semanticLabel: 'Pick skills',
                    options: _skills,
                    disabled: disabled,
                    shortcut: _findShortcut(),
                  ),
                ),
              ),
            );

            final flags = _nodesLabeled(
              tester,
              'Pick skills, Command K',
            ).single.getSemanticsData().flagsCollection;
            expect(flags.isButton, isTrue);
            expect(
              flags.isEnabled,
              disabled ? Tristate.isFalse : Tristate.isTrue,
            );
            handle.dispose();
          }, variant: _macOS);
        }

        testWidgets('screen reader: a disabled field reads as one disabled '
            'button node, its name then the key phrase', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(field(disabled: true));

          final flags = _nodesLabeled(
            tester,
            '$_label, Command K',
          ).single.getSemanticsData().flagsCollection;
          expect(flags.isButton, isTrue);
          expect(flags.isEnabled, Tristate.isFalse);
          expect(_nodesLabeled(tester, _label), isEmpty);
          expect(_nodesLabeled(tester, 'Command K'), isEmpty);
          handle.dispose();
        }, variant: _macOS);

        testWidgets('the tooltip trigger above hears the shown shortcut while '
            'the name holds its key names, also once a tag or loading '
            'hides the caps', (tester) async {
          final shown = ShownShortcuts();
          addTearDown(shown.dispose);
          Widget under({Set<int> value = const {}, bool loading = false}) =>
              ShownShortcutsScope(
                shortcuts: shown,
                child: _host(
                  _declared(
                    child: StratumTagDropdown<int>(
                      label: _label,
                      options: _skills,
                      value: value,
                      loading: loading,
                      shortcut: _findShortcut(),
                    ),
                  ),
                ),
              );

          await tester.pumpWidget(under());
          await tester.pump();
          expect(shown.shows('find'), isTrue);

          await tester.pumpWidget(under(value: const {0}));
          await tester.pump();
          expect(shown.shows('find'), isTrue);

          await tester.pumpWidget(under());
          await tester.pump();
          await tester.pumpWidget(under(loading: true));
          await tester.pump();
          expect(shown.shows('find'), isTrue);
        }, variant: _macOS);

        testWidgets('a tap opens the list and runs no shortcut', (
          tester,
        ) async {
          final runs = <int>[];
          await tester.pumpWidget(field(runs: runs));

          await tester.tap(_box);
          await tester.pumpAndSettle();

          expect(find.byType(MenuItemRow), findsWidgets);
          expect(runs, isEmpty);
        }, variant: _macOS);

        testWidgets('a tap on dimmed caps opens the list and runs no '
            'shortcut', (tester) async {
          final runs = <int>[];
          await tester.pumpWidget(field(runs: runs, shortcutDisabled: true));
          expect(
            StratumDisabled.fadesOf(
              tester.element(find.byType(StratumShortcutGroup)),
            ),
            isTrue,
          );

          await tester.tap(
            find.byType(StratumShortcutGroup),
            warnIfMissed: false,
          );
          await tester.pumpAndSettle();

          expect(find.byType(MenuItemRow), findsWidgets);
          expect(runs, isEmpty);
        }, variant: _macOS);
      });

      testWidgets('Tab visits the left item, the field, then the right '
          'item', (tester) async {
        final field = FocusNode();
        addTearDown(field.dispose);
        final calls = <String>[];
        await tester.pumpWidget(
          _keyboardHost(
            _Holder(
              focusNode: field,
              value: const {0},
              leftItem: StratumTextInputLeftItem.icon(
                icon: icon,
                semanticLabel: 'Search',
                onPressed: () => calls.add('left'),
              ),
              rightItem: StratumTextInputRightItem.icon(
                icon: icon,
                semanticLabel: 'Open',
                onPressed: () => calls.add('right'),
              ),
            ),
          ),
        );

        await _tabToField(tester);
        expect(_hasFocusIn(find.byType(TextInputItem).first), isTrue);
        await _tabToField(tester);
        expect(field.hasPrimaryFocus, isTrue);
        await _tabToField(tester);
        expect(_hasFocusIn(find.byType(TextInputItem).last), isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(calls, ['right']);
      });

      testWidgets('a press on an acting item acts and never opens the list, '
          'and a press on a decorative item opens it', (tester) async {
        final calls = <String>[];
        Widget field({required bool acts}) => _host(
          _Holder(
            leftItem: acts
                ? StratumTextInputLeftItem.icon(
                    icon: icon,
                    semanticLabel: 'Search',
                    onPressed: () => calls.add('left'),
                  )
                : const StratumTextInputLeftItem.icon(icon: icon),
            rightItem: acts
                ? StratumTextInputRightItem.button(
                    label: 'Add',
                    onPressed: () => calls.add('right'),
                  )
                : const StratumTextInputRightItem.suffix('.com'),
          ),
        );
        await tester.pumpWidget(field(acts: true));

        await tester.tap(find.byType(TextInputItem).first);
        await tester.tap(find.byType(TextInputItem).last);
        await tester.pumpAndSettle();
        expect(calls, ['left', 'right']);
        expect(find.byType(MenuItemRow), findsNothing);

        await tester.pumpWidget(field(acts: false));
        await tester.tap(find.byType(TextInputItem).first);
        await tester.pumpAndSettle();
        expect(find.byType(MenuItemRow), findsNWidgets(_skills.length));
      });

      for (final size in sizes) {
        for (final platform in [
          TargetPlatform.iOS,
          TargetPlatform.android,
          TargetPlatform.macOS,
        ]) {
          testWidgets('target size: at ${size.name} on ${platform.name} the '
              'acting items take the field tap extent inside the box', (
            tester,
          ) async {
            debugDefaultTargetPlatformOverride = platform;
            addTearDown(() => debugDefaultTargetPlatformOverride = null);
            final handle = tester.ensureSemantics();
            await tester.pumpWidget(
              _host(
                _Holder(
                  size: size,
                  leftItem: StratumTextInputLeftItem.icon(
                    icon: icon,
                    semanticLabel: 'Search',
                    onPressed: () {},
                  ),
                  rightItem: StratumTextInputRightItem.icon(
                    icon: icon,
                    semanticLabel: 'Open',
                    onPressed: () {},
                  ),
                ),
              ),
            );
            final hostFinder = find.byType(FieldTargetHost);
            final box = tester.getRect(hostFinder);
            final host = tester.renderObject<RenderBox>(hostFinder);
            final extent = fieldTargetExtent(
              step: size,
              platform: platform,
              boxHeight: box.height,
            );
            for (final target in [
              find.descendant(
                of: find.byType(TextInputItem).first,
                matching: find.byType(FieldTarget),
              ),
              find.descendant(
                of: find.byType(TextInputItem).last,
                matching: find.byType(FieldTarget),
              ),
            ]) {
              final drawn = tester.getRect(target);
              final area = tester
                  .renderObject<RenderFieldTarget>(target)
                  .hitRectIn(host)
                  .shift(box.topLeft);
              expect(area.width, moreOrLessEquals(max(extent, drawn.width)));
              expect(area.height, moreOrLessEquals(max(extent, drawn.height)));
              expect(
                box.inflate(0.01).expandToInclude(area),
                box.inflate(0.01),
              );
              for (final point in [
                area.topLeft + const Offset(1, 1),
                area.topRight + const Offset(-1, 1),
                area.bottomLeft + const Offset(1, -1),
                area.bottomRight + const Offset(-1, -1),
              ]) {
                expect(
                  _reaches(tester, target, point),
                  isTrue,
                  reason: '$point',
                );
              }
            }
            await expectLater(
              tester,
              meetsGuideline(
                const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
              ),
            );
            handle.dispose();
          });
        }
      }

      for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
        testWidgets('target size: on ${platform.name} a tap inside the '
            'extended area runs a large field item and a tap 1 px above the '
            'box misses', (tester) async {
          debugDefaultTargetPlatformOverride = platform;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          final calls = <String>[];
          await tester.pumpWidget(
            _host(
              _Holder(
                size: WidgetSize.large,
                rightItem: StratumTextInputRightItem.button(
                  label: 'Add',
                  onPressed: () => calls.add('right'),
                ),
              ),
            ),
          );
          final hostFinder = find.byType(FieldTargetHost);
          final box = tester.getRect(hostFinder);
          final target = find.byType(FieldTarget);
          final area = tester
              .renderObject<RenderFieldTarget>(target)
              .hitRectIn(tester.renderObject<RenderBox>(hostFinder))
              .shift(box.topLeft);
          await tester.tapAt(Offset(area.center.dx, box.top - 1));
          await tester.pump(const Duration(milliseconds: 500));
          expect(calls, isEmpty);
          final point = _outerPoint(area, tester.getRect(target));
          expect(point, isNotNull);
          await tester.tapAt(point!);
          await tester.pump(const Duration(milliseconds: 500));
          expect(calls, ['right']);
        });
      }

      testWidgets('a disabled field takes no press on its items', (
        tester,
      ) async {
        final calls = <String>[];
        await tester.pumpWidget(
          _keyboardHost(
            _Holder(
              disabled: true,
              leftItem: StratumTextInputLeftItem.icon(
                icon: icon,
                semanticLabel: 'Search',
                onPressed: () => calls.add('left'),
              ),
            ),
          ),
        );

        await tester.tap(find.byType(TextInputItem), warnIfMissed: false);
        await _tabToField(tester);

        expect(calls, isEmpty);
        expect(_hasFocusIn(find.byType(TextInputItem)), isFalse);
      });
    });

    group('loading:', () {
      Finder spinner() => find.descendant(
        of: _subject,
        matching: find.byType(StratumSpinnerIndeterminate),
      );

      testWidgets('the field shows the spinner in place of the required mark '
          'and the list opens with three loading rows', (tester) async {
        await tester.pumpWidget(
          _host(const _Holder(options: _five, loading: true)),
        );
        expect(spinner(), findsOneWidget);

        await tester.tap(_box);
        await tester.pump(const Duration(milliseconds: 400));

        final rows = find.byType(MenuItemRow);
        expect(rows, findsNWidgets(3));
        for (final row in tester.widgetList<MenuItemRow>(rows)) {
          expect(MenuItemRow.isLoading(row.item), isTrue);
        }
        expect(_row('Design'), findsNothing);
      });

      testWidgets('options that share a value draw the first one as the tag '
          'and tick only its row', (tester) async {
        await tester.pumpWidget(
          _host(
            const _Holder(
              value: {1},
              options: [
                StratumDropdownOption(value: 1, label: 'First'),
                StratumDropdownOption(value: 1, label: 'Second'),
              ],
            ),
          ),
        );
        expect(find.text('First'), findsOneWidget);
        expect(find.text('Second'), findsNothing);

        await tester.tap(_box);
        await tester.pump(const Duration(milliseconds: 400));

        bool isTicked(String label) =>
            (tester.widget<MenuItemRow>(_row(label)).item
                    as StratumMenuItemCheckbox)
                .value;
        expect(isTicked('First'), isTrue);
        expect(isTicked('Second'), isFalse);
      });

      testWidgets('options that arrive while the list is open move focus to '
          'the first row, and the arrow keys then work', (tester) async {
        Widget field({required bool loading}) =>
            _host(_Holder(options: _five, loading: loading));
        await tester.pumpWidget(field(loading: true));
        await tester.tap(_box);
        await tester.pump(const Duration(milliseconds: 400));

        await tester.pumpWidget(field(loading: false));
        await tester.pump(const Duration(milliseconds: 400));
        expect(_hasFocusIn(_row('Design')), isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump(const Duration(milliseconds: 400));
        expect(_hasFocusIn(_row('Code')), isTrue);
      });

      testWidgets('the spinner stays until the Developer clears loading', (
        tester,
      ) async {
        Widget field({required bool loading}) =>
            _host(_Holder(loading: loading));
        await tester.pumpWidget(field(loading: true));
        await tester.pump(const Duration(seconds: 30));
        expect(spinner(), findsOneWidget);

        await tester.pumpWidget(field(loading: false));
        await tester.pump(const Duration(seconds: 1));

        expect(spinner(), findsNothing);
      });

      testWidgets('a screen reader reads the field name then the loading '
          'label as busy, and the spinner adds no node', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(const _Holder(loading: true)));
        await tester.pump(const Duration(milliseconds: 100));

        expect(_nodesLabeled(tester, '$_label\nLoading'), hasLength(1));
        expect(_nodesLabeled(tester, 'Loading'), isEmpty);
        handle.dispose();
      });

      testWidgets("the Developer's loading label replaces the built-in "
          'text', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(const _Holder(loading: true, loadingLabel: 'Checking')),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(_nodesLabeled(tester, '$_label\nChecking'), hasLength(1));
        handle.dispose();
      });

      testWidgets('the busy field keeps its tags and takes no pick row', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(const _Holder(value: {0}, loading: true)),
        );

        expect(_tags, findsOneWidget);
        expect(spinner(), findsOneWidget);
      });
    });

    group('empty:', () {
      testWidgets('an empty list shows one disabled row with the built-in '
          'text, and the Developer text replaces it', (tester) async {
        await tester.pumpWidget(_host(const _Holder(options: [])));
        await tester.tap(_box);
        await tester.pumpAndSettle();
        expect(find.byType(MenuItemRow), findsOneWidget);
        expect(_row('No options'), findsOneWidget);
        expect(
          tester.widget<MenuItemRow>(find.byType(MenuItemRow)).item,
          isA<StratumMenuItemAction>().having(
            (item) => item.disabled,
            'disabled',
            isTrue,
          ),
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpWidget(
          _host(const _Holder(options: [], emptyLabel: 'Nothing here')),
        );
        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(_row('Nothing here'), findsOneWidget);
      });

      testWidgets('the row reads in the language of the app', (tester) async {
        await tester.pumpWidget(
          Localizations(
            locale: const Locale('th'),
            delegates: const [DefaultWidgetsLocalizations.delegate],
            child: _host(const _Holder(options: [])),
          ),
        );

        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(
          _row(lookupStratumLabels(const Locale('th')).noOptionsLabel),
          findsOneWidget,
        );
      });
    });

    group('accessibility gate:', () {
      for (final (source, app, platform, reduced) in [
        ('the app setting', true, false, true),
        ('the platform setting', false, true, true),
        ('no setting', false, false, false),
      ]) {
        testWidgets('reduced motion: with $source the list is '
            '${reduced ? 'fully shown after one pump' : 'still fading in'}', (
          tester,
        ) async {
          if (platform) {
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                const FakeAccessibilityFeatures(reduceMotion: true);
            addTearDown(
              tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
            );
          }
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData.fromView(tester.view)
                  .copyWith(disableAnimations: app),
              child: _host(const _Holder()),
            ),
          );

          await tester.tap(_box);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 16));

          expect(_row('Design'), findsOneWidget);
          expect(
            _opacityAbove(tester, _row('Design')),
            reduced ? 1.0 : lessThan(1.0),
          );
          await tester.pumpAndSettle();
        });
      }

      for (final (axis, width, height) in [
        ('custom width', 200.0, null),
        ('custom height', null, 40.0),
      ]) {
        testWidgets('text scale: twice the text size with a $axis and every '
            'tag throws nothing', (tester) async {
          await tester.pumpWidget(
            themedHost(
              Builder(
                builder: (context) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: const TextScaler.linear(2)),
                  child: SizedBox(
                    width: _parentWidth,
                    child: StratumTagDropdown<int>(
                      label: _label,
                      options: _five,
                      value: const {0, 1, 2, 3, 4},
                      customWidth: width,
                      customHeight: height,
                      onChanged: (_) {},
                    ),
                  ),
                ),
              ),
            ),
          );

          expect(tester.takeException(), isNull);
          if (width != null) expect(tester.getSize(_box).width, width);
          if (height != null) {
            expect(tester.getSize(_box).height, greaterThanOrEqualTo(height));
          }
        });
      }

      testWidgets('text scale: twice the text size with every tag, items, and '
          'a long label throws nothing', (tester) async {
        await tester.pumpWidget(
          themedHost(
            Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2)),
                child: const SizedBox(
                  width: _parentWidth,
                  child: _Holder(
                    options: _five,
                    value: {0, 1, 2, 3, 4},
                    leftItem: StratumTextInputLeftItem.icon(
                      icon: IconData(0xe001),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
      });

      testWidgets('contrast in every theme: the placeholder, which adds no '
          'semantics node, is read off its painted color', (tester) async {
        double contrast(Color ink, Color page) {
          final shown = Color.alphaBlend(ink, page).computeLuminance();
          final back = page.computeLuminance();
          final lighter = shown > back ? shown : back;
          final darker = shown > back ? back : shown;
          return (lighter + 0.05) / (darker + 0.05);
        }

        final themes = [
          ('light', defaultThemeSet.light),
          ('dark', defaultThemeSet.dark!),
          ('highContrastLight', defaultThemeSet.highContrastLight!),
          ('highContrastDark', defaultThemeSet.highContrastDark!),
        ];
        final low = <String>[];
        for (final (name, theme) in themes) {
          await tester.pumpWidget(
            TapRegionSurface(
              child: themedHost(
                theme: theme,
                ColoredBox(
                  color: theme.color.background.defaults.normal,
                  child: SizedBox(
                    width: _parentWidth,
                    child: StratumTagDropdown<int>(
                      label: _label,
                      options: _skills,
                      placeholder: _placeholder,
                      onChanged: (_) {},
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final under = Color.alphaBlend(
            _fill(tester),
            theme.color.background.defaults.normal,
          );
          final ink = tester
              .renderObject<RenderParagraph>(find.text(_placeholder))
              .text
              .style!
              .color!;
          final ratio = contrast(ink, under);
          if (ratio < MinimumTextContrastGuideline.kMinimumRatioNormalText) {
            low.add('$name ${ratio.toStringAsFixed(2)}:1');
          }
        }

        // The placeholder takes Figma's `text.default.secondary` as drawn,
        // which the light theme keeps at half. Nothing else may fall short.
        expect(low, ['light 3.98:1']);
      });

      testWidgets('contrast in every theme: the tag text '
          'and the rows reach 4.5:1', (tester) async {
        double contrast(Color ink, Color page) {
          final shown = Color.alphaBlend(ink, page).computeLuminance();
          final back = page.computeLuminance();
          final lighter = shown > back ? shown : back;
          final darker = shown > back ? back : shown;
          return (lighter + 0.05) / (darker + 0.05);
        }

        final themes = [
          ('light', defaultThemeSet.light),
          ('dark', defaultThemeSet.dark!),
          ('highContrastLight', defaultThemeSet.highContrastLight!),
          ('highContrastDark', defaultThemeSet.highContrastDark!),
        ];
        final low = <String>[];
        for (final (name, theme) in themes) {
          await tester.pumpWidget(
            TapRegionSurface(
              child: themedHost(
                theme: theme,
                ColoredBox(
                  color: theme.color.background.defaults.normal,
                  child: const SizedBox(
                    width: _parentWidth,
                    child: _Holder(value: {0}),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          final page = theme.color.background.defaults.normal;
          final tag = tester
              .widget<Text>(
                find.descendant(
                  of: _tag('Design'),
                  matching: find.text('Design'),
                ),
              )
              .style!
              .color!;
          final tagRatio = contrast(tag, page);
          if (tagRatio < MinimumTextContrastGuideline.kMinimumRatioNormalText) {
            low.add('$name: tag ${tagRatio.toStringAsFixed(2)}:1');
          }
          await tester.tap(_box);
          await tester.pumpAndSettle();
          final surface = Color.alphaBlend(
            theme.color.background.control.popover,
            page,
          );
          final row = tester.widget<Text>(find.text('Code')).style!.color!;
          final rowRatio = contrast(row, surface);
          if (rowRatio < MinimumTextContrastGuideline.kMinimumRatioNormalText) {
            low.add('$name: row ${rowRatio.toStringAsFixed(2)}:1');
          }
          await tester.pumpWidget(const SizedBox());
        }

        expect(low, isEmpty);
      });

      testWidgets('color-only meaning: each status shows a glyph and its '
          'text, a ticked row its checkbox, and the count its "+N" text, '
          'under high contrast', (tester) async {
        Widget highContrast(Widget child) => StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          highContrast: StratumHighContrastMode.on,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Overlay.wrap(
              child: Center(
                child: SizedBox(width: _parentWidth, child: child),
              ),
            ),
          ),
        );
        for (final (text, glyph, error, success) in [
          ('Bad', '⚠', 'Bad', null),
          ('Good', '✓', null, 'Good'),
        ]) {
          await tester.pumpWidget(
            highContrast(
              StratumTagDropdown<int>(
                semanticLabel: _label,
                options: _skills,
                errorText: error,
                successText: success,
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text(glyph), findsOneWidget);
          expect(find.text(text), findsOneWidget);
        }

        await tester.pumpWidget(
          highContrast(
            const _Holder(options: _five, value: {0, 1, 2, 3, 4}, maxLines: 1),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.textContaining('+'), findsOneWidget);
        await tester.tap(_box);
        await tester.pumpAndSettle();
        final row = tester.widget<MenuItemRow>(_row('Design'));
        expect((row.item as StratumMenuItemCheckbox).value, isTrue);
        expect(
          find.descendant(
            of: _row('Design'),
            matching: find.byType(CustomPaint),
          ),
          findsWidgets,
        );
      });

      testWidgets('pointer and drag: a tap on the field, a row, and a remove '
          'button does each action, so no drag is needed', (tester) async {
        final log = <Set<int>>[];
        await tester.pumpWidget(_host(_Holder(log: log, value: const {0})));

        await tester.tap(_box);
        await tester.pumpAndSettle();
        await tester.tap(_row('Code'));
        await tester.pumpAndSettle();
        await tester.tap(_removeOf('Design'));
        await tester.pumpAndSettle();

        expect(log, [
          {0, 1},
          {1},
        ]);
      });

      testWidgets('theme look: the fill follows the theme with no custom '
          'style', (tester) async {
        Widget field(StratumThemeData theme) => themedHost(
          theme: theme,
          ColoredBox(
            color: theme.color.background.defaults.normal,
            child: const SizedBox(width: _parentWidth, child: _Holder()),
          ),
        );
        await tester.pumpWidget(field(defaultThemeSet.light));
        await tester.pumpAndSettle();
        final light = _fill(tester);

        await tester.pumpWidget(field(defaultThemeSet.dark!));
        await tester.pumpAndSettle();

        expect(_fill(tester), isNot(isSameColorAs(light)));
      });

      testWidgets('keyboard and focus: Down Arrow opens the list, arrows '
          'move between rows, Space ticks and keeps it open, Tab closes it '
          'onto the right item, and Shift+Tab returns to the field', (
        tester,
      ) async {
        final field = FocusNode();
        addTearDown(field.dispose);
        final log = <Set<int>>[];
        await tester.pumpWidget(
          _keyboardHost(
            _Holder(
              log: log,
              focusNode: field,
              rightItem: StratumTextInputRightItem.icon(
                icon: const IconData(0xe001),
                semanticLabel: 'Open',
                onPressed: () {},
              ),
            ),
          ),
        );
        await _tabToField(tester);
        expect(field.hasPrimaryFocus, isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(_hasFocusIn(_row('Design')), isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(_hasFocusIn(_row('Code')), isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pumpAndSettle();
        expect(log, [
          {1},
        ]);
        expect(find.byType(MenuItemRow), findsNWidgets(_skills.length));

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(find.byType(MenuItemRow), findsNothing);
        expect(_hasFocusIn(find.byType(TextInputItem)), isTrue);

        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
        await tester.pumpAndSettle();
        expect(field.hasPrimaryFocus, isTrue);
      });

      testWidgets('contrast and labels: the field, its tags, and its remove '
          'buttons reach the text contrast and carry a label', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(const _Holder(value: {0, 1})));

        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });

      testWidgets('mouse cursor: the box shows the adaptive tap cursor and a '
          'disabled field the forbidden cursor', (tester) async {
        await tester.pumpWidget(
          _host(withCursorSentinel(const _Holder(value: {0}))),
        );
        final box = tester.getRect(_box);
        expect(
          await cursorAt(tester, box.centerRight - const Offset(48, 0)),
          WidgetStateMouseCursor.adaptiveClickable.resolve(const {}),
        );

        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _host(withCursorSentinel(const _Holder(value: {0}, disabled: true))),
        );
        expect(
          await cursorAt(
            tester,
            tester.getRect(_box).centerRight - const Offset(48, 0),
          ),
          SystemMouseCursors.forbidden,
        );
      });

      testWidgets('mouse cursor: a list row and a tag remove button show the '
          'tap cursor of a plain press target', (tester) async {
        Widget host(Widget child) => _host(withCursorSentinel(child));
        final plain = await plainInkWellCursor(tester, host);
        await tester.pumpWidget(host(const _Holder(value: {0, 1})));

        expect(
          await cursorAt(tester, tester.getCenter(_removeOf('Code'))),
          plain,
        );

        await tester.tap(_box);
        await tester.pumpAndSettle();
        expect(
          await cursorAt(tester, tester.getCenter(_row('Research'))),
          plain,
        );
      });

      for (final (name, step) in [
        ('large', WidgetSize.large),
        ('medium', WidgetSize.medium),
        ('small', WidgetSize.small),
      ]) {
        final isLarge = step == WidgetSize.large;
        testWidgets(
          isLarge
              ? 'target size: at large each platform takes its guideline '
                    'around the field box'
              : 'target size: at $name the field box takes the 24 px '
                    'guideline',
          (tester) async {
            final handle = tester.ensureSemantics();
            await tester.pumpWidget(_host(_Holder(size: step)));

            final box = tester.getSize(_box);
            if (isLarge) {
              final minimum = TapTargetSize.minimumFor(defaultTargetPlatform);
              expect(box.height, greaterThanOrEqualTo(minimum.height));
              expect(box.width, greaterThanOrEqualTo(minimum.width));
            }
            await expectLater(
              tester,
              meetsGuideline(
                isLarge
                    ? switch (defaultTargetPlatform) {
                        TargetPlatform.iOS => iOSTapTargetGuideline,
                        TargetPlatform.android => androidTapTargetGuideline,
                        _ => const MinimumTapTargetGuideline(
                          size: Size(24, 24),
                          link: '',
                        ),
                      }
                    : const MinimumTapTargetGuideline(
                        size: Size(24, 24),
                        link: '',
                      ),
              ),
            );
            handle.dispose();
          },
          variant: isLarge
              ? const TargetPlatformVariant({
                  TargetPlatform.iOS,
                  TargetPlatform.android,
                  TargetPlatform.macOS,
                  TargetPlatform.windows,
                  TargetPlatform.linux,
                })
              : const DefaultTestVariant(),
        );
      }
    });

    group('disabled:', () {
      testWidgets('disabled: the whole field fades once at the theme disabled '
          'opacity', (tester) async {
        final ink = fakeTheme.color.text.defaults;
        final icons = fakeTheme.color.icon.defaults;
        const leadIcon = IconData(0xe001);
        Widget field({
          required StratumFieldStyle style,
          Set<int> value = const {},
          bool loading = false,
        }) => _host(
          StratumTagDropdown<int>(
            label: _label,
            helperText: _helper,
            placeholder: _placeholder,
            options: _five,
            value: value,
            style: style,
            isRequired: true,
            loading: loading,
            leftItem: const StratumTextInputLeftItem.icon(icon: leadIcon),
            disabled: true,
          ),
        );
        for (final (style, fill) in [
          (
            StratumFieldStyle.outline,
            fakeTheme.color.background.control.inputOutlined,
          ),
          (
            StratumFieldStyle.shaded,
            fakeTheme.color.background.control.inputShaded,
          ),
        ]) {
          await tester.pumpWidget(field(style: style, value: const {0}));
          await tester.pumpAndSettle();
          final disabledOpacity = StratumThemeApplication.of(
            tester.element(_subject),
          ).opacity.disabled;
          final fadedLayers = find.ancestor(
            of: _box,
            matching: find.byWidgetPredicate(
              (widget) =>
                  (widget is Opacity && widget.opacity < 1) ||
                  (widget is AnimatedOpacity && widget.opacity < 1),
            ),
          );
          expect(fadedLayers, findsOneWidget, reason: style.name);
          expect(
            find.descendant(
              of: find.descendant(
                of: _subject,
                matching: find.byType(StratumDisabled),
              ),
              matching: fadedLayers,
            ),
            findsOneWidget,
          );
          expect(
            tester.widget<AnimatedOpacity>(fadedLayers).opacity,
            disabledOpacity,
          );
          for (final part in [
            _box,
            _tag('Design'),
            find.byIcon(leadIcon),
            find.text(_label),
            find.text(_helper),
            find.byType(StratumCaret),
          ]) {
            expect(_opacityAbove(tester, part), disabledOpacity);
          }
          expect(_fill(tester), isSameColorAs(fill), reason: style.name);
          expect(
            tester.widget<StratumCaret>(find.byType(StratumCaret)).customColor,
            icons.secondary,
          );
          expect(
            tester.widget<Icon>(find.byIcon(leadIcon)).color,
            icons.secondary,
          );

          await tester.pumpWidget(field(style: style));
          await tester.pumpAndSettle();
          for (final words in [_placeholder, _requiredMark]) {
            expect(
              tester.widget<Text>(find.text(words)).style!.color,
              ink.secondary,
              reason: words,
            );
            expect(_opacityAbove(tester, find.text(words)), disabledOpacity);
          }

          await tester.pumpWidget(field(style: style, loading: true));
          expect(
            _opacityAbove(tester, find.byType(StratumSpinnerIndeterminate)),
            disabledOpacity,
          );
        }
      });

      testWidgets('disabled field: each item, tag, tag remove button, and '
          'dropdown item draws at full opacity under the field fade', (
        tester,
      ) async {
        for (final field in [
          ({required bool disabled}) => StratumTagDropdown<int>(
            label: _label,
            helperText: _helper,
            options: _five,
            value: const {0, 1},
            leftItem: const StratumTextInputLeftItem.icon(
              icon: IconData(0xe001),
            ),
            disabled: disabled,
          ),
        ]) {
          Future<List<(String, Color?, double)>> draw(Widget child) async {
            await tester.pumpWidget(_host(child));
            await tester.pumpAndSettle();
            return drawnLook(_subject);
          }

          await tester.pumpWidget(const SizedBox());
          final enabled = await draw(field(disabled: false));

          expect(
            await draw(field(disabled: true)),
            fadedLook(enabled, fakeTheme.opacity.disabled),
          );
          expect(
            await draw(
              StratumDisabled(
                disabled: true,
                dims: false,
                child: field(disabled: false),
              ),
            ),
            enabled,
          );
        }
      });

      testWidgets('the field draws faded, takes no focus, and reads as '
          'disabled', (tester) async {
        final handle = tester.ensureSemantics();
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        await tester.pumpWidget(
          _keyboardHost(
            _Holder(value: const {0}, focusNode: focusNode, disabled: true),
          ),
        );

        expect(_opacityAbove(tester, find.text(_label)), lessThan(1));
        expect(_opacityAbove(tester, _tag('Design')), lessThan(1));
        expect(_fill(tester), fakeTheme.color.background.control.inputOutlined);
        focusNode.requestFocus();
        await tester.pump();
        expect(focusNode.hasFocus, isFalse);
        expect(
          _fieldNode(tester).getSemanticsData().flagsCollection.isEnabled,
          Tristate.isFalse,
        );
        handle.dispose();
      });

      testWidgets('a tap, a remove press, and the keys leave the list closed '
          'and the set whole', (tester) async {
        final log = <Set<int>>[];
        await tester.pumpWidget(
          _keyboardHost(_Holder(log: log, value: const {0, 1}, disabled: true)),
        );

        await tester.tap(_box, warnIfMissed: false);
        await tester.tap(_removeOf('Code'), warnIfMissed: false);
        await tester.pumpAndSettle();
        for (final key in [
          LogicalKeyboardKey.tab,
          LogicalKeyboardKey.enter,
          LogicalKeyboardKey.space,
          LogicalKeyboardKey.arrowDown,
          LogicalKeyboardKey.backspace,
        ]) {
          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();
        }

        expect(find.byType(MenuItemRow), findsNothing);
        expect(log, isEmpty);
        expect(_tags, findsNWidgets(2));
      });

      testWidgets('a disabled field with an error, focused and hovered, '
          'draws the normal look', (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        Widget field({required bool disabled}) => _host(
          StratumTagDropdown<int>(
            semanticLabel: _label,
            options: _skills,
            errorText: 'Required',
            focusNode: focusNode,
            disabled: disabled,
          ),
        );
        await tester.pumpWidget(field(disabled: false));
        focusNode.requestFocus();
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: tester.getCenter(_box));
        addTearDown(mouse.removePointer);
        await tester.pumpAndSettle();

        await tester.pumpWidget(field(disabled: true));
        await tester.pumpAndSettle();

        expect(_fill(tester), fakeTheme.color.background.control.inputOutlined);
        expect(_borderColor(tester), fakeTheme.color.border.defaults.normal);
      });

      testWidgets('a field that turns disabled while open closes its list', (
        tester,
      ) async {
        Widget field({required bool disabled}) => _host(
          StratumTagDropdown<int>(
            semanticLabel: _label,
            options: _skills,
            disabled: disabled,
          ),
        );
        await tester.pumpWidget(field(disabled: false));
        await tester.tap(_box);
        await tester.pumpAndSettle();
        expect(find.byType(MenuItemRow), findsWidgets);

        await tester.pumpWidget(field(disabled: true));
        await tester.pumpAndSettle();

        expect(find.byType(MenuItemRow), findsNothing);
      });
    });

    group('right to left:', () {
      testWidgets('the left item sits at the start and the right item at the '
          'end', (tester) async {
        const icon = IconData(0xe001);
        await tester.pumpWidget(
          themedHost(
            textDirection: TextDirection.rtl,
            SizedBox(
              width: _parentWidth,
              child: _Holder(
                leftItem: const StratumTextInputLeftItem.icon(icon: icon),
                rightItem: StratumTextInputRightItem.button(
                  label: 'Add',
                  onPressed: () {},
                ),
              ),
            ),
          ),
        );

        final box = tester.getRect(_box);
        final left = tester.getCenter(
          find.descendant(of: _subject, matching: find.byIcon(icon)),
        );
        final right = tester.getCenter(
          find.descendant(of: _subject, matching: find.text('Add')),
        );

        expect(left.dx, greaterThan(box.center.dx));
        expect(right.dx, lessThan(box.center.dx));
        expect(
          tester
              .widget<StratumCaret>(
                find.descendant(
                  of: _subject,
                  matching: find.byType(StratumCaret),
                ),
              )
              .direction,
          StratumCaretDirection.down,
          reason: 'the caret glyph does not flip',
        );
      });

      testWidgets('in a 140 px box a long prefix is cut at the start and a '
          'tag stays painted', (tester) async {
        await tester.pumpWidget(
          themedHost(
            textDirection: TextDirection.rtl,
            SizedBox(
              width: _parentWidth,
              child: _Holder(
                customWidth: 140,
                value: const {0, 1, 2},
                leftItem: StratumTextInputLeftItem.prefix('x' * 40),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        final box = tester.getRect(_box);
        final tag = tester.getRect(_visibleFirstTag);
        expect(tag.width, greaterThanOrEqualTo(_leastTagWidth(tester)));
        expect(box.contains(tag.topLeft), isTrue);
        expect(box.contains(tag.bottomRight), isTrue);
        final item = tester.getRect(find.byType(TextInputItem));
        expect(item.left, greaterThanOrEqualTo(tag.right));
        expect(item.right, lessThanOrEqualTo(box.right));
        final prefix = find.descendant(
          of: find.byType(TextInputItem),
          matching: find.text('x' * 40),
        );
        expect(tester.widget<Text>(prefix).overflow, TextOverflow.ellipsis);
        expect(
          tester.renderObject<RenderParagraph>(prefix).didExceedMaxLines,
          isTrue,
        );
      });
    });
  });

  group('StratumTagDropdown shortcut press', () {
    /// The field under a scope whose shortcut runs [onInvoked].
    Widget host({
      required FocusNode focusNode,
      VoidCallback? onInvoked,
      bool loading = false,
      bool reducesMotion = true,
    }) => MediaQuery(
      data: MediaQueryData(disableAnimations: reducesMotion),
      child: _host(
        _declared(
          declared: StratumKeyboardShortcut(
            id: 'find',
            keys: _primaryK,
            onInvoked: onInvoked ?? () {},
          ),
          child: FocusScope(
            autofocus: true,
            child: _Holder(
              focusNode: focusNode,
              loading: loading,
              shortcut: _findShortcut(),
            ),
          ),
        ),
      ),
    );

    /// The border the box draws, then the alpha of its focus ring.
    List<Object?> lookOf(WidgetTester tester) => [
      tester.widget<ContainerLayout>(_box).style!.border,
      focusRingAlpha(tester, _subject),
    ];

    testWidgets('shortcut press: the keys show the focused border and let it '
        'go', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(host(focusNode: focusNode));
      final rest = lookOf(tester);
      focusNode.requestFocus();
      await tester.pump();
      final focused = lookOf(tester);
      expect(focused, isNot(rest));
      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(lookOf(tester), rest);

      await pressCommandK(tester);
      expect(focusNode.hasFocus, isFalse);
      expect(lookOf(tester), focused);

      await tester.pump(const Duration(milliseconds: 100));
      expect(lookOf(tester), rest);
    }, variant: _macOS);

    testWidgets('shortcut press: an action that focuses the field leaves the '
        'border as it is', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        host(
          focusNode: focusNode,
          onInvoked: focusNode.requestFocus,
          reducesMotion: false,
        ),
      );

      await pressCommandK(tester);
      expect(focusNode.hasFocus, isTrue);
      var [border, alpha as double] = lookOf(tester);
      for (var time = 10; time <= 250; time += 10) {
        await tester.pump(const Duration(milliseconds: 10));
        final [nextBorder, nextAlpha as double] = lookOf(tester);
        expect(nextBorder, border, reason: 'the border at $time ms');
        expect(
          nextAlpha,
          greaterThanOrEqualTo(alpha),
          reason: 'the ring at $time ms',
        );
        alpha = nextAlpha;
      }
      expect(alpha, greaterThan(0));
    }, variant: _macOS);

    testWidgets('shortcut press: a loading field shows none', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      var runs = 0;
      await tester.pumpWidget(
        host(focusNode: focusNode, loading: true, onInvoked: () => runs++),
      );
      final rest = lookOf(tester);

      await pressCommandK(tester);

      expect(runs, 1);
      expect(lookOf(tester), rest);
      await tester.pump(const Duration(milliseconds: 100));
    }, variant: _macOS);
  });
}

/// A scaler that grows small sizes more than large ones, as a nonlinear one.
class _GrowSmallScaler extends TextScaler {
  const new();

  @override
  double scale(double fontSize) =>
      fontSize <= 20 ? fontSize * 2 : fontSize + 20;

  @override
  double get textScaleFactor => 2;
}
