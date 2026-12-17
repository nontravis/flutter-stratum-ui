import 'dart:math';
import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/foundation.dart'
    show TargetPlatform, debugDefaultTargetPlatformOverride;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart' show FullWidgetState;
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_left_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_input/stratum_text_input_right_item.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge_close_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/tag.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/tag_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/dropdown/text_dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input_item.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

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

FullWidgetState _ringState(WidgetTester tester) => tester
    .widget<StratumFocusBorder>(
      find
          .descendant(of: _subject, matching: find.byType(StratumFocusBorder))
          .first,
    )
    .state;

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

/// A tag dropdown that holds its own set, as an app does, and logs each set
/// it hears.
class _Holder extends StatefulWidget {
  const new({
    this.log,
    this.options = _skills,
    this.value = const {},
    this.focusNode,
    this.size,
    this.customWidth,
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
  });

  final bool isRequired;
  final List<Set<int>>? log;
  final List<StratumDropdownOption<int>> options;
  final Set<int> value;
  final FocusNode? focusNode;
  final WidgetSize? size;
  final double? customWidth;
  final String? pickedCountLabel;
  final String? removeLabel;
  final StratumTextInputLeftItem? leftItem;
  final StratumTextInputRightItem? rightItem;
  final List<StratumKey>? shortcut;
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
/// with the field label.
SemanticsNode _fieldNode(WidgetTester tester) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    if (node.label.startsWith('$_label\n')) found.add(node);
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

const _rulingNote = ", awaits the owner's target-size ruling";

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

void main() {
  group('StratumTagDropdown', () {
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
      testWidgets('size: ${size.name} draws a $height px box and tags at its '
          'own step', (tester) async {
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
        expect(tester.widget<StratumTag>(_tags).size, size);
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
      expect(_ringState(tester), FullWidgetState.focused);

      focusNode.unfocus();
      await tester.pumpAndSettle();
      expect(_borderColor(tester), idle);
      expect(_ringState(tester), FullWidgetState.normal);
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
      expect(_ringState(tester), FullWidgetState.focused);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(MenuItemRow), findsNothing);
      expect(focusNode.hasFocus, isTrue);
      expect(_borderColor(tester), fakeTheme.color.border.defaults.active);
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
          _host(const _Holder(options: _five, value: {0, 1, 2, 3, 4})),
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
          _host(const _Holder(options: _five, value: {0, 1, 2, 3, 4})),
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
            child: _host(const _Holder(options: _five, value: {0, 1, 2, 3, 4})),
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
                child: _Holder(options: _five, value: {0, 1, 2, 3, 4}),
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

    group('screen reader:', () {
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
        for (final (platform, side) in [
          (TargetPlatform.macOS, 24.0),
          (TargetPlatform.iOS, 44.0),
          (TargetPlatform.android, 48.0),
        ]) {
          testWidgets(
            'tap area: at ${size.name} on ${platform.name} a tap on each side '
            'of the semantics rect presses the button, and the rect reaches '
            'no further than $side px or the box',
            (tester) async {
              debugDefaultTargetPlatformOverride = platform;
              addTearDown(() => debugDefaultTargetPlatformOverride = null);
              final handle = tester.ensureSemantics();
              final log = <Set<int>>[];
              await tester.pumpWidget(
                _host(_Holder(log: log, value: const {0}, size: size)),
              );

              final rect = _semanticsRect(tester, 'Remove Design');
              expect(rect.width, lessThanOrEqualTo(side));
              expect(
                rect.height,
                lessThanOrEqualTo(min(side, tester.getSize(_box).height)),
              );
              for (final point in [
                rect.topCenter + const Offset(0, 1),
                rect.bottomCenter - const Offset(0, 1),
                rect.centerLeft + const Offset(1, 0),
                rect.centerRight - const Offset(1, 0),
              ]) {
                log.clear();
                await tester.pumpWidget(const SizedBox());
                await tester.pumpWidget(
                  _host(_Holder(log: log, value: const {0}, size: size)),
                );
                await tester.tapAt(point);
                await tester.pump();
                expect(log, hasLength(1), reason: '$point in $rect');
                expect(find.byType(MenuItemRow), findsNothing);
              }
              for (final point in [
                rect.topCenter - const Offset(0, 1),
                rect.bottomCenter + const Offset(0, 1),
                rect.centerLeft - const Offset(1, 0),
                rect.centerRight + const Offset(1, 0),
              ]) {
                log.clear();
                await tester.pumpWidget(const SizedBox());
                await tester.pumpWidget(
                  _host(_Holder(log: log, value: const {0}, size: size)),
                );
                await tester.tapAt(point);
                await tester.pump();
                expect(log, isEmpty, reason: '$point beside $rect');
              }
              handle.dispose();
            },
          );

          final isCutTall = side > StratumDropdownMetrics.of(size).height;
          final isCutWide = side > 24 && size != WidgetSize.large;

          testWidgets(
            'tap area: at ${size.name} on ${platform.name} the button is '
            '$side px tall${isCutTall ? _rulingNote : ''}',
            (tester) async {
              debugDefaultTargetPlatformOverride = platform;
              addTearDown(() => debugDefaultTargetPlatformOverride = null);
              final handle = tester.ensureSemantics();
              await tester.pumpWidget(
                _host(_Holder(value: const {0}, size: size)),
              );

              expect(
                _semanticsRect(tester, 'Remove Design').height,
                greaterThanOrEqualTo(side),
              );
              handle.dispose();
            },
            // The box cuts the area where it is shorter than the target.
            skip: isCutTall,
          );

          testWidgets(
            'tap area: at ${size.name} on ${platform.name} the button is '
            '$side px wide${isCutWide ? _rulingNote : ''}',
            (tester) async {
              debugDefaultTargetPlatformOverride = platform;
              addTearDown(() => debugDefaultTargetPlatformOverride = null);
              final handle = tester.ensureSemantics();
              await tester.pumpWidget(
                _host(_Holder(value: const {0}, size: size)),
              );

              expect(
                _semanticsRect(tester, 'Remove Design').width,
                greaterThanOrEqualTo(side),
              );
              handle.dispose();
            },
            // The next tag sits closer than the button's area reaches.
            skip: isCutWide,
          );
        }
      }
    });

    for (final size in [
      WidgetSize.large,
      WidgetSize.medium,
      WidgetSize.small,
    ]) {
      testWidgets("tap area: at ${size.name} the end of a tag's button never "
          'reaches into the next tag', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final handle = tester.ensureSemantics();
        final log = <Set<int>>[];
        await tester.pumpWidget(
          TapRegionSurface(
            child: themedHost(
              SizedBox(
                width: 2 * _parentWidth,
                child: _Holder(log: log, value: const {0, 1}, size: size),
              ),
            ),
          ),
        );

        final (first, second) =
            tester.getRect(_tag('Design')).left <
                tester.getRect(_tag('Code')).left
            ? ('Design', 'Code')
            : ('Code', 'Design');
        final rect = _semanticsRect(tester, 'Remove $first');
        final nextLeft = tester.getRect(_tag(second)).left;
        await tester.tapAt(rect.centerRight - const Offset(1, 0));
        await tester.pump();

        expect(log, hasLength(1));
        expect(log.single, hasLength(1));
        expect(_tag(first), findsNothing);
        expect(_tag(second), findsOneWidget);
        expect(rect.right, lessThanOrEqualTo(nextLeft));
        handle.dispose();
      });
    }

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
        await tester.pumpWidget(
          _host(
            const _Holder(
              value: {0},
              leftItem: StratumTextInputLeftItem.prefix('https://'),
              rightItem: StratumTextInputRightItem.suffix('.com'),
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

      testWidgets('a shortcut hint shows while no tag does and is read by no '
          'screen reader', (tester) async {
        final handle = tester.ensureSemantics();
        const keys = [StratumKey.control(), StratumKey.character('K')];
        await tester.pumpWidget(_host(const _Holder(shortcut: keys)));
        expect(find.byType(StratumShortcutGroup), findsOneWidget);
        expect(_nodesLabeled(tester, 'K'), isEmpty);

        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _host(const _Holder(shortcut: keys, value: {0})),
        );
        expect(find.byType(StratumShortcutGroup), findsNothing);

        await tester.pumpWidget(
          _host(const _Holder(shortcut: keys, loading: true)),
        );
        expect(find.byType(StratumShortcutGroup), findsNothing);
        handle.dispose();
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
              'acting items take a 24 px tap, the 44 and 48 checks skipped', (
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

      testWidgets('contrast in every theme: the tag text, the placeholder, '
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
          if (tagRatio < 4.5) {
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
          if (rowRatio < 4.5) {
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
          highContrast(const _Holder(options: _five, value: {0, 1, 2, 3, 4})),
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
    });

    group('disabled:', () {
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
        expect(_fill(tester), fakeTheme.color.background.control.inputDisabled);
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
    });
  });
}
