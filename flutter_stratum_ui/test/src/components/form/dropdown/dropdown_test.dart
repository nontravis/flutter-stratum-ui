import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/foundation.dart'
    show
        TargetPlatform,
        debugDefaultTargetPlatformOverride,
        defaultTargetPlatform;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart'
    show RenderBox, RenderObject, RenderParagraph;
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
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/dropdown/stratum_dropdown_option.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_icon.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/form/common/clear_button.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_target.dart'
    show FieldTarget, FieldTargetHost, RenderFieldTarget, fieldTargetExtent;
import 'package:flutter_stratum_ui/src/components/form/dropdown/dropdown.dart';
import 'package:flutter_stratum_ui/src/components/form/text_input/text_input.dart';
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
const _label = 'Country';
const _helper = 'Where you live';
const _placeholder = 'Select a country';
const _requiredMark = '✱';

const List<StratumDropdownOption<String>> _options = [
  StratumDropdownOption(value: 'de', label: 'Germany'),
  StratumDropdownOption(value: 'fr', label: 'France'),
  StratumDropdownOption(value: 'it', label: 'Italy'),
];

/// [child] in a parent [_parentWidth] px wide, at text scale [scale], over a
/// surface that every tap hits, as an app's page is.
Widget _host(Widget child, {double scale = 1, StratumThemeData? theme}) =>
    TapRegionSurface(
      child: ColoredBox(
        color: const Color(0x00000000),
        child: themedHost(
          theme: theme,
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: SizedBox(width: _parentWidth, child: child),
            ),
          ),
        ),
      ),
    );

Finder get _subject =>
    find.byWidgetPredicate((widget) => widget is StratumDropdown);

const _glyphLead = StratumIconContent.icon(PhosphorIconsRegular.gear);

Finder get _lead =>
    find.descendant(of: _subject, matching: find.byType(StratumIcon));

/// The box the field draws: the first container under it.
Finder get _box =>
    find.descendant(of: _subject, matching: find.byType(ContainerLayout)).first;

BoxBorder? _border(WidgetTester tester) =>
    tester.widget<ContainerLayout>(_box).style?.border;

Color? _fill(WidgetTester tester) =>
    tester.widget<ContainerLayout>(_box).style?.backgroundColor;

Color _borderColor(WidgetTester tester) =>
    (_border(tester)! as Border).top.color;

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

Color _paintedTextColor(WidgetTester tester, String text) =>
    tester.renderObject<RenderParagraph>(find.text(text)).text.style!.color!;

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

/// [child] under the app's default Tab keys, in a focused scope so the first
/// Tab press reaches them.
Widget _keyboardHost(Widget child) => Shortcuts(
  shortcuts: WidgetsApp.defaultShortcuts,
  child: Actions(
    actions: WidgetsApp.defaultActions,
    child: FocusScope(autofocus: true, child: _host(child)),
  ),
);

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

/// A dropdown of [options] that holds its own value, as an app does, and
/// logs each value it hears.
class _Holder extends StatefulWidget {
  const new({
    required this.options,
    required this.log,
    this.value,
    this.focusNode,
    this.customWidth,
    this.disabled = false,
    this.shortcut,
  });

  final List<StratumDropdownOption<int>> options;
  final List<int> log;
  final int? value;
  final FocusNode? focusNode;
  final double? customWidth;
  final bool disabled;
  final StratumKeyboardShortcut? shortcut;

  @override
  State<_Holder> createState() => _HolderState();
}

class _HolderState extends State<_Holder> {
  int? _value;

  @override
  void initState() {
    super.initState();
    _value = widget.value;
  }

  @override
  Widget build(BuildContext context) => StratumDropdown<int>(
    label: _label,
    options: widget.options,
    value: _value,
    focusNode: widget.focusNode,
    customWidth: widget.customWidth,
    disabled: widget.disabled,
    shortcut: widget.shortcut,
    onChanged: (next) {
      widget.log.add(next!);
      setState(() => _value = next);
    },
  );
}

/// A clearable dropdown of the three countries that holds its own value, as an
/// app does, and logs each change and clear it hears in order.
class _ClearableHolder extends StatefulWidget {
  const new({
    required this.calls,
    this.value = 1,
    this.focusNode,
    this.size,
    this.clearButtonLabel,
    this.loading = false,
    this.disabled = false,
  });

  final List<String> calls;
  final int? value;
  final FocusNode? focusNode;
  final WidgetSize? size;
  final String? clearButtonLabel;
  final bool loading;
  final bool disabled;

  @override
  State<_ClearableHolder> createState() => _ClearableHolderState();
}

class _ClearableHolderState extends State<_ClearableHolder> {
  int? _value;

  @override
  void initState() {
    super.initState();
    _value = widget.value;
  }

  @override
  Widget build(BuildContext context) => StratumDropdown<int>(
    label: _label,
    options: _numbered(3),
    value: _value,
    focusNode: widget.focusNode,
    size: widget.size,
    isClearable: true,
    clearButtonLabel: widget.clearButtonLabel,
    loading: widget.loading,
    disabled: widget.disabled,
    onChanged: (next) {
      widget.calls.add('changed:$next');
      setState(() => _value = next);
    },
    onCleared: () => widget.calls.add('cleared'),
  );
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

Finder _row(String label) => find.widgetWithText(MenuItemRow, label);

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

Future<void> _tabToField(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  await tester.pumpAndSettle();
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

void _view(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  test('custom height: a height under 24 px does not build', () {
    expect(
      () => StratumDropdown<String>(
        semanticLabel: _label,
        options: _options,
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
        const StratumDropdown<String>(
          semanticLabel: _label,
          options: _options,
          customHeight: 24,
        ),
      ),
    );
    expect(tester.getSize(_box).height, 24);
  });

  testWidgets(
    'custom height: at 24 px on Android the clear button and the arrow fit '
    'with tap areas no taller than the box',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        _host(
          StratumDropdown<String>(
            semanticLabel: _label,
            options: _options,
            value: 'de',
            customHeight: 24,
            isClearable: true,
            onCleared: () {},
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_box).height, 24);
      final host = tester.renderObject<RenderBox>(find.byType(FieldTargetHost));
      final heights = tester
          .renderObjectList<RenderFieldTarget>(find.byType(FieldTarget))
          .map((target) => target.hitRectIn(host).height);
      expect(heights, isNotEmpty);
      expect(heights, everyElement(lessThanOrEqualTo(24)));
    },
  );

  group('StratumDropdown', () {
    testWidgets('frame: the label, helper, and required mark draw around the '
        'box in the outline style', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumDropdown<String>(
            options: _options,
            label: _label,
            helperText: _helper,
            isRequired: true,
            placeholder: _placeholder,
          ),
        ),
      );

      expect(find.text(_label), findsOneWidget);
      expect(find.text(_helper), findsOneWidget);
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
            StratumDropdown<String>(
              semanticLabel: _label,
              options: _options,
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
          const StratumDropdown<String>(
            semanticLabel: _label,
            options: _options,
            style: StratumFieldStyle.shaded,
          ),
        ),
      );

      expect(_fill(tester), fakeTheme.color.button.shaded.normal);
    });

    testWidgets('value: the placeholder shows while no value is picked and '
        'the picked label replaces it', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumDropdown<String>(
            semanticLabel: _label,
            options: _options,
            placeholder: _placeholder,
          ),
        ),
      );
      expect(find.text(_placeholder), findsOneWidget);
      expect(find.text('France'), findsNothing);

      await tester.pumpWidget(
        _host(
          const StratumDropdown<String>(
            semanticLabel: _label,
            options: _options,
            placeholder: _placeholder,
            value: 'fr',
          ),
        ),
      );
      expect(find.text(_placeholder), findsNothing);
      expect(find.text('France'), findsOneWidget);
      expect(find.text(_requiredMark), findsNothing);
    });

    testWidgets('required: the mark hides once a value is picked', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const StratumDropdown<String>(
            semanticLabel: _label,
            options: _options,
            isRequired: true,
            value: 'de',
          ),
        ),
      );

      expect(find.text(_requiredMark), findsNothing);
    });

    for (final (size, height) in [
      (WidgetSize.large, 48.0),
      (WidgetSize.medium, 40.0),
      (WidgetSize.small, 32.0),
    ]) {
      testWidgets('size: ${size.name} draws a $height px box', (tester) async {
        await tester.pumpWidget(
          _host(
            StratumDropdown<String>(
              semanticLabel: _label,
              options: _options,
              size: size,
            ),
          ),
        );

        expect(tester.getSize(_box).height, height);
      });
    }

    for (final (axis, width, height) in [
      ('custom width', 200.0, null),
      ('custom height', null, 40.0),
    ]) {
      testWidgets('text scale: at 200% text with a $axis the field shows no '
          'overflow, closed or open', (tester) async {
        await tester.pumpWidget(
          _host(
            StratumDropdown<String>(
              semanticLabel: _label,
              options: _options,
              value: 'de',
              customWidth: width,
              customHeight: height,
            ),
            scale: 2,
          ),
        );
        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        if (width != null) expect(tester.getSize(_box).width, width);
        if (height != null) {
          expect(tester.getSize(_box).height, greaterThanOrEqualTo(height));
        }
      });
    }

    testWidgets('text scale: at 200% text the box grows taller and no text '
        'clips', (tester) async {
      const field = StratumDropdown<String>(
        semanticLabel: _label,
        options: _options,
        value: 'de',
      );
      await tester.pumpWidget(_host(field));
      final plainHeight = tester.getSize(_box).height;

      await tester.pumpWidget(_host(field, scale: 2));

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_box).height, greaterThan(plainHeight));
      expect(
        tester.getSize(_box).height,
        greaterThanOrEqualTo(tester.getSize(find.text('Germany')).height),
      );
    });

    testWidgets('size: a custom height takes the largest inner step that fits '
        'it', (tester) async {
      await tester.pumpWidget(
        _host(
          const StratumDropdown<String>(
            semanticLabel: _label,
            options: _options,
            value: 'de',
            customHeight: 36,
          ),
        ),
      );

      expect(tester.getSize(_box).height, 36);
      final small = StratumDropdownMetrics.of(WidgetSize.small).textStyle
          .build(tester.element(_box));
      expect(
        tester.widget<Text>(find.text('Germany')).style?.fontSize,
        small.fontSize,
      );
    });

    for (final (customWidth, width) in [
      (null, _parentWidth),
      (200.0, 200.0),
      (400.0, _parentWidth),
    ]) {
      testWidgets('width: a custom width of $customWidth in a $_parentWidth '
          'px parent draws a $width px box', (tester) async {
        await tester.pumpWidget(
          _host(
            StratumDropdown<String>(
              semanticLabel: _label,
              options: _options,
              customWidth: customWidth,
            ),
          ),
        );

        expect(tester.getSize(_box).width, width);
      });
    }

    testWidgets(
      'keyboard and focus: Tab draws the focused look and a blur takes it '
      'away',
      (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        await tester.pumpWidget(
          Shortcuts(
            shortcuts: WidgetsApp.defaultShortcuts,
            child: Actions(
              actions: WidgetsApp.defaultActions,
              child: FocusScope(
                autofocus: true,
                child: _host(
                  StratumDropdown<String>(
                    semanticLabel: _label,
                    options: _options,
                    focusNode: focusNode,
                  ),
                ),
              ),
            ),
          ),
        );
        final idle = _borderColor(tester);
        expect(idle, fakeTheme.color.border.defaults.normal);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(focusNode.hasPrimaryFocus, isTrue);
        expect(_borderColor(tester), fakeTheme.color.border.defaults.active);
        expect(focusRingAlpha(tester, _subject), greaterThan(0));

        focusNode.unfocus();
        await tester.pumpAndSettle();
        expect(_borderColor(tester), idle);
        expect(focusRingAlpha(tester, _subject), 0);
      },
    );

    testWidgets('open: the field keeps its focused look while the list is '
        'open, and focus returns to the field once it closes', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        _host(
          StratumDropdown<String>(
            semanticLabel: _label,
            options: _options,
            focusNode: focusNode,
          ),
        ),
      );
      expect(_borderColor(tester), fakeTheme.color.border.defaults.normal);

      await tester.tap(_box);
      await tester.pumpAndSettle();
      expect(find.byType(MenuItemRow), findsNWidgets(_options.length));
      expect(focusNode.hasPrimaryFocus, isFalse);
      expect(focusNode.hasFocus, isFalse);
      expect(_borderColor(tester), fakeTheme.color.border.defaults.active);
      expect(focusRingAlpha(tester, _subject), greaterThan(0));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(MenuItemRow), findsNothing);
      expect(focusNode.hasFocus, isTrue);
      expect(_borderColor(tester), fakeTheme.color.border.defaults.active);
    });

    testWidgets('frame: the placeholder reads in the secondary text color', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const StratumDropdown<String>(
            semanticLabel: _label,
            options: _options,
            placeholder: _placeholder,
          ),
        ),
      );

      expect(
        _paintedTextColor(tester, _placeholder),
        fakeTheme.color.text.defaults.secondary,
      );
    });

    group('list:', () {
      testWidgets('a tap opens one radio row per option, scrolled to the '
          'picked row', (tester) async {
        final log = <int>[];
        await tester.pumpWidget(
          _host(_Holder(options: _numbered(60), log: log, value: 40)),
        );

        await tester.tap(_box);
        await tester.pumpAndSettle();

        final list = tester.getRect(find.byType(MenuList));
        final picked = tester.getRect(_row('Option 40'));
        expect(list.contains(picked.center), isTrue);
        expect(_hasFocusIn(_row('Option 40')), isTrue);
        expect(log, isEmpty);
      });

      testWidgets('an option in the open list draws its control, then its '
          'icon, then its label', (tester) async {
        await tester.pumpWidget(
          _host(
            const StratumDropdown<String>(
              semanticLabel: _label,
              options: [
                StratumDropdownOption(
                  value: 'de',
                  label: 'Germany',
                  icon: PhosphorIconsRegular.gear,
                ),
              ],
            ),
          ),
        );
        await tester.tap(_box);
        await tester.pumpAndSettle();

        Rect inRow(Finder part) => tester.getRect(
          find.descendant(of: _row('Germany'), matching: part),
        );
        final control = inRow(find.byType(StratumRadio<bool>));
        final icon = inRow(find.byType(StratumIcon));
        final label = inRow(find.text('Germany'));
        expect(control.right, lessThanOrEqualTo(icon.left));
        expect(icon.right, lessThanOrEqualTo(label.left));
      });

      testWidgets('500 options build fewer than 40 rows, with or without a '
          'pick', (tester) async {
        for (final value in [null, 450]) {
          await tester.pumpWidget(
            _host(
              StratumDropdown<int>(
                semanticLabel: _label,
                options: _numbered(500),
                value: value,
              ),
            ),
          );
          await tester.tap(_box);
          await tester.pumpAndSettle();

          expect(find.byType(MenuItemRow).evaluate().length, lessThan(40));
          expect(_row('Option ${value ?? 0}'), findsOneWidget);
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
        }
      });

      for (final (name, key) in [
        ('Enter', LogicalKeyboardKey.enter),
        ('Space', LogicalKeyboardKey.space),
        ('Down Arrow', LogicalKeyboardKey.arrowDown),
      ]) {
        testWidgets('$name opens the list with focus on the picked row', (
          tester,
        ) async {
          await tester.pumpWidget(
            _keyboardHost(
              _Holder(options: _numbered(60), log: const [], value: 33),
            ),
          );
          await _tabToField(tester);

          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();

          expect(_hasFocusIn(_row('Option 33')), isTrue);
        });
      }

      testWidgets('with no pick the list opens with focus on the first '
          'enabled row', (tester) async {
        await tester.pumpWidget(
          _keyboardHost(
            _Holder(
              options: _numbered(5, disabled: {0}),
              log: const [],
            ),
          ),
        );
        await _tabToField(tester);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();

        expect(_hasFocusIn(_row('Option 1')), isTrue);
      });

      testWidgets('reopening while the last list still fades takes focus on '
          'the picked row again', (tester) async {
        await tester.pumpWidget(
          _keyboardHost(
            _Holder(options: _numbered(60), log: const [], value: 33),
          ),
        );
        await _tabToField(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pump(const Duration(milliseconds: 10));
        expect(find.byType(MenuItemRow), findsWidgets);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();

        expect(_hasFocusIn(_row('Option 33')), isTrue);
      });

      for (final (name, described) in [
        ('one row with a description', (int i) => i == 3),
        ('every row with a description', (int i) => true),
      ]) {
        testWidgets('500 options with $name open on the pick 400 without '
            'building the rows before it', (tester) async {
          final options = [
            for (var i = 0; i < 500; i++)
              StratumDropdownOption(
                value: i,
                label: 'Option $i',
                description: described(i) ? 'About option $i' : null,
              ),
          ];
          await tester.pumpWidget(
            _host(_Holder(options: options, log: const [], value: 400)),
          );
          final built = <String>{};
          debugOnRebuildDirtyWidget = (element, _) {
            final widget = element.widget;
            if (widget is MenuItemRow) {
              built.add((widget.item as StratumMenuItemRadio).label);
            }
          };
          addTearDown(() => debugOnRebuildDirtyWidget = null);

          await tester.tap(_box);
          await tester.pumpAndSettle();

          expect(built.length, lessThan(40));
          expect(_hasFocusIn(_row('Option 400')), isTrue);
        });
      }

      testWidgets('a focused row scrolled out of the list keeps focus, so '
          'Down Arrow moves on from it', (tester) async {
        await tester.pumpWidget(
          _keyboardHost(
            _Holder(options: _numbered(500), log: const [], value: 5),
          ),
        );
        await _tabToField(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(_hasFocusIn(_row('Option 5')), isTrue);

        tester
            .state<ScrollableState>(
              find.descendant(
                of: find.byType(MenuList),
                matching: find.byType(Scrollable),
              ),
            )
            .position
            .jumpTo(8000);
        await tester.pumpAndSettle();
        expect(
          find.widgetWithText(MenuItemRow, 'Option 5', skipOffstage: false),
          findsOneWidget,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();

        expect(_hasFocusIn(_row('Option 6')), isTrue);
      });

      testWidgets('rows with descriptions, whose heights differ, still open '
          'on the picked row', (tester) async {
        final options = [
          for (var i = 0; i < 120; i++)
            StratumDropdownOption(
              value: i,
              label: 'Option $i',
              description: i.isEven ? 'About option $i' : null,
            ),
        ];
        await tester.pumpWidget(
          _host(_Holder(options: options, log: const [], value: 100)),
        );

        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(_hasFocusIn(_row('Option 100')), isTrue);
        expect(find.byType(MenuItemRow).evaluate().length, lessThan(40));
      });

      testWidgets('rows with wrapping descriptions fill the list at their own '
          'height under a desktop scrollbar', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final options = [
          for (var i = 0; i < 40; i++)
            StratumDropdownOption(
              value: i,
              label: 'Option $i',
              description: i.isEven
                  ? 'A description long enough to wrap onto a second line '
                        'and then to be cut short by the two line limit'
                  : 'Short $i',
            ),
        ];
        await tester.pumpWidget(
          _host(_Holder(options: options, log: const [], value: 20)),
        );

        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final rows = find.byType(MenuItemRow).evaluate();
        expect(rows, isNotEmpty);
        for (final element in rows) {
          final row = element.widget as MenuItemRow;
          final size = tester.getSize(find.byWidget(row));
          expect(
            MenuItemRow(
              item: row.item,
              size: row.size,
            ).measureHeight(element, size.width),
            moreOrLessEquals(size.height),
          );
        }
      });

      testWidgets('the list opens with a screen reader on and reads its rows', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(_Holder(options: _numbered(500), log: const [], value: 250)),
        );

        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.bySemanticsLabel('Option 250'), findsWidgets);
        handle.dispose();
      });

      testWidgets('rows with and without an icon stand equally high', (
        tester,
      ) async {
        const options = [
          StratumDropdownOption(value: 0, label: 'Plain'),
          StratumDropdownOption(
            value: 1,
            label: 'With icon',
            icon: IconData(0xe000),
          ),
        ];
        await tester.pumpWidget(
          _host(
            const StratumDropdown<int>(semanticLabel: _label, options: options),
          ),
        );

        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(
          tester.getSize(_row('Plain')).height,
          tester.getSize(_row('With icon')).height,
        );
      });

      testWidgets('a picked option that is disabled opens the list on the '
          'first enabled row', (tester) async {
        await tester.pumpWidget(
          _keyboardHost(
            _Holder(
              options: _numbered(5, disabled: {0, 3}),
              log: const [],
              value: 3,
            ),
          ),
        );
        await _tabToField(tester);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();

        expect(_hasFocusIn(_row('Option 1')), isTrue);
      });

      for (final customWidth in [null, 200.0]) {
        testWidgets('width: the list is as wide as its field '
            '(custom width $customWidth)', (tester) async {
          await tester.pumpWidget(
            _host(
              _Holder(
                options: _numbered(5),
                log: const [],
                customWidth: customWidth,
              ),
            ),
          );

          await tester.tap(_box);
          await tester.pumpAndSettle();

          expect(
            tester.getSize(find.byType(MenuList)).width,
            customWidth ?? _parentWidth,
          );
        });
      }

      testWidgets('width: rows that outgrow the window stop at its edge and '
          'scroll inside', (tester) async {
        _view(tester, const Size(800, 600));
        await tester.pumpWidget(
          _host(
            StratumDropdown<int>(
              semanticLabel: _label,
              options: _numbered(500),
            ),
          ),
        );

        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(tester.getSize(find.byType(MenuList)).height, lessThan(600));
        expect(
          find.descendant(
            of: find.byType(MenuList),
            matching: find.byType(Scrollable),
          ),
          findsOneWidget,
        );
      });

      testWidgets('keys: the arrows reach a row the list has not built, '
          'and End reaches the last', (tester) async {
        await tester.pumpWidget(
          _keyboardHost(_Holder(options: _numbered(500), log: const [])),
        );
        await _tabToField(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();

        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pumpAndSettle();

        expect(_hasFocusIn(_row('Option 499')), isTrue);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pumpAndSettle();
        expect(_hasFocusIn(_row('Option 498')), isTrue);
      });

      for (final (name, close) in [
        ('Esc', (WidgetTester t) => t.sendKeyEvent(LogicalKeyboardKey.escape)),
        ('an outside tap', (WidgetTester t) => t.tapAt(const Offset(5, 5))),
        ('Tab', (WidgetTester t) => t.sendKeyEvent(LogicalKeyboardKey.tab)),
      ]) {
        testWidgets('$name closes the list with no change', (tester) async {
          final log = <int>[];
          await tester.pumpWidget(
            _keyboardHost(_Holder(options: _numbered(5), log: log, value: 2)),
          );
          await _tabToField(tester);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pumpAndSettle();
          expect(find.byType(MenuItemRow), findsWidgets);

          await close(tester);
          await tester.pumpAndSettle();

          expect(find.byType(MenuItemRow), findsNothing);
          expect(log, isEmpty);
          expect(find.text('Option 2'), findsOneWidget);
        });
      }
    });

    group('pick:', () {
      testWidgets('a tap on a row closes the list, returns focus, sends the '
          'value once, and shows the label', (tester) async {
        final log = <int>[];
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        await tester.pumpWidget(
          _host(
            _Holder(
              options: _numbered(5),
              log: log,
              value: 1,
              focusNode: focusNode,
            ),
          ),
        );
        await tester.tap(_box);
        await tester.pumpAndSettle();

        await tester.tap(_row('Option 3'));
        await tester.pumpAndSettle();

        expect(find.byType(MenuItemRow), findsNothing);
        expect(focusNode.hasPrimaryFocus, isTrue);
        expect(log, [3]);
        expect(find.text('Option 3'), findsOneWidget);
      });

      testWidgets('Enter on the focused row picks it', (tester) async {
        final log = <int>[];
        await tester.pumpWidget(
          _keyboardHost(_Holder(options: _numbered(5), log: log, value: 1)),
        );
        await _tabToField(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();

        expect(log, [2]);
        expect(find.byType(MenuItemRow), findsNothing);
      });

      testWidgets('the current value closes the list and sends nothing', (
        tester,
      ) async {
        final log = <int>[];
        await tester.pumpWidget(
          _host(_Holder(options: _numbered(5), log: log, value: 1)),
        );
        await tester.tap(_box);
        await tester.pumpAndSettle();

        await tester.tap(_row('Option 1'));
        await tester.pumpAndSettle();

        expect(find.byType(MenuItemRow), findsNothing);
        expect(log, isEmpty);
      });
    });

    group('empty:', () {
      testWidgets('an empty list shows one disabled row with the built-in '
          'text, read by a screen reader', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(const StratumDropdown<int>(label: _label, options: [])),
        );

        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(find.byType(MenuItemRow), findsOneWidget);
        expect(_row('No options'), findsOneWidget);
        final nodes = _nodesLabeled(tester, 'No options');
        expect(nodes, isNotEmpty);
        for (final node in nodes) {
          expect(
            node.getSemanticsData().flagsCollection.isEnabled,
            Tristate.isFalse,
          );
        }
        handle.dispose();
      });

      testWidgets('the row reads in the language of the app', (tester) async {
        await tester.pumpWidget(
          Localizations(
            locale: const Locale('th'),
            delegates: const [DefaultWidgetsLocalizations.delegate],
            child: _host(
              const StratumDropdown<int>(label: _label, options: []),
            ),
          ),
        );

        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(
          _row(lookupStratumLabels(const Locale('th')).noOptionsLabel),
          findsOneWidget,
        );
        expect(_row('No options'), findsNothing);
      });

      testWidgets("the Developer's label replaces the built-in text", (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(
            const StratumDropdown<int>(
              label: _label,
              options: [],
              emptyLabel: 'Nothing here',
            ),
          ),
        );

        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(_row('Nothing here'), findsOneWidget);
        expect(_row('No options'), findsNothing);
      });
    });

    group('loading:', () {
      Finder spinner() => find.descendant(
        of: _subject,
        matching: find.byType(StratumSpinnerIndeterminate),
      );

      testWidgets('the trigger shows the spinner and the list opens with '
          'three loading rows', (tester) async {
        await tester.pumpWidget(
          _host(
            StratumDropdown<int>(
              label: _label,
              options: _numbered(5),
              loading: true,
            ),
          ),
        );
        expect(spinner(), findsOneWidget);

        await tester.tap(_box);
        await tester.pump(const Duration(milliseconds: 400));

        final rows = find.byType(MenuItemRow);
        expect(rows, findsNWidgets(3));
        for (final row in tester.widgetList<MenuItemRow>(rows)) {
          expect(MenuItemRow.isLoading(row.item), isTrue);
        }
        expect(_row('Option 0'), findsNothing);
      });

      testWidgets('the spinner stays until the Developer clears loading', (
        tester,
      ) async {
        Widget field({required bool loading}) => _host(
          StratumDropdown<int>(
            label: _label,
            options: _numbered(5),
            loading: loading,
          ),
        );
        await tester.pumpWidget(field(loading: true));
        await tester.pump(const Duration(seconds: 30));
        expect(spinner(), findsOneWidget);

        await tester.pumpWidget(field(loading: false));
        await tester.pump(const Duration(seconds: 1));

        expect(spinner(), findsNothing);
      });

      testWidgets('the field reads its label then the loading label, with '
          'the spinner out of the tree', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            StratumDropdown<int>(
              label: _label,
              options: _numbered(5),
              loading: true,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(_nodesLabeled(tester, 'Loading'), isEmpty);
        handle.dispose();
      });

      testWidgets('options that arrive while the list is open replace the '
          'loading rows without an error', (tester) async {
        Widget field({required bool loading}) => _host(
          StratumDropdown<int>(
            label: _label,
            options: _numbered(5),
            loading: loading,
          ),
        );
        await tester.pumpWidget(field(loading: true));
        await tester.tap(_box);
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.byType(MenuItemRow), findsNWidgets(3));

        await tester.pumpWidget(field(loading: false));
        await tester.pump(const Duration(milliseconds: 400));

        expect(tester.takeException(), isNull);
        expect(_row('Option 0'), findsOneWidget);
        expect(_row('Option 4'), findsOneWidget);
      });

      testWidgets('options that share a value read the first one as picked '
          'in the field and in the list', (tester) async {
        await tester.pumpWidget(
          _host(
            const StratumDropdown<int>(
              label: _label,
              value: 1,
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
        await tester.pumpAndSettle();

        bool isPicked(String label) =>
            (tester.widget<MenuItemRow>(_row(label)).item
                    as StratumMenuItemRadio)
                .value;
        expect(isPicked('First'), isTrue);
        expect(isPicked('Second'), isFalse);
      });

      testWidgets('an arrow key builds no row again while the placement lays '
          'the list out under two heights', (tester) async {
        await tester.pumpWidget(
          _host(
            StratumDropdown<int>(
              label: _label,
              options: _numbered(11),
              value: 3,
            ),
          ),
        );
        await tester.tap(_box);
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();

        var rowBuilds = 0;
        debugOnRebuildDirtyWidget = (element, builtOnce) {
          if (element.widget is MenuItemRow) rowBuilds++;
        };
        addTearDown(() => debugOnRebuildDirtyWidget = null);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump(const Duration(milliseconds: 16));
        await tester.pump(const Duration(milliseconds: 16));
        debugOnRebuildDirtyWidget = null;
        await tester.sendKeyUpEvent(LogicalKeyboardKey.arrowDown);

        expect(rowBuilds, 0);
      });

      testWidgets('options that arrive while the list is open move focus to '
          'the picked row, and the arrow keys then work', (tester) async {
        Widget field({required bool loading}) => _host(
          StratumDropdown<int>(
            label: _label,
            options: _numbered(5),
            value: 3,
            loading: loading,
          ),
        );
        await tester.pumpWidget(field(loading: true));
        await tester.tap(_box);
        await tester.pump(const Duration(milliseconds: 400));

        await tester.pumpWidget(field(loading: false));
        await tester.pump(const Duration(milliseconds: 400));
        expect(_hasFocusIn(_row('Option 3')), isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump(const Duration(milliseconds: 400));
        expect(_hasFocusIn(_row('Option 4')), isTrue);
      });

      testWidgets('options that arrive with nothing picked move focus to the '
          'first row', (tester) async {
        Widget field({required bool loading}) => _host(
          StratumDropdown<int>(
            label: _label,
            options: _numbered(5),
            loading: loading,
          ),
        );
        await tester.pumpWidget(field(loading: true));
        await tester.tap(_box);
        await tester.pump(const Duration(milliseconds: 400));

        await tester.pumpWidget(field(loading: false));
        await tester.pump(const Duration(milliseconds: 400));

        expect(_hasFocusIn(_row('Option 0')), isTrue);
      });

      testWidgets('the focused row leaving the options moves focus to a '
          'remaining row, and the arrow keys then work', (tester) async {
        Widget field(List<StratumDropdownOption<int>> options) =>
            _host(StratumDropdown<int>(label: _label, options: options));
        await tester.pumpWidget(field(_numbered(5)));
        await tester.tap(_box);
        await tester.pump(const Duration(milliseconds: 400));
        expect(_hasFocusIn(_row('Option 0')), isTrue);

        await tester.pumpWidget(field(_numbered(5).sublist(1)));
        await tester.pump(const Duration(milliseconds: 400));
        expect(_hasFocusIn(_row('Option 1')), isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump(const Duration(milliseconds: 400));
        expect(_hasFocusIn(_row('Option 2')), isTrue);
      });

      testWidgets("the Developer's loading label replaces the built-in "
          'text', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            StratumDropdown<int>(
              label: _label,
              options: _numbered(5),
              loading: true,
              loadingLabel: 'Checking',
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(_nodesLabeled(tester, '$_label\nChecking'), hasLength(1));
        handle.dispose();
      });

      testWidgets('the open list names itself by the field label alone and '
          'its busy run reads the loading label', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            StratumDropdown<int>(
              label: _label,
              options: _numbered(5),
              loading: true,
              loadingLabel: 'Checking',
            ),
          ),
        );

        await tester.tap(_box);
        await tester.pump(const Duration(milliseconds: 400));

        expect(_nodesLabeled(tester, _label), isNotEmpty);
        expect(_nodesLabeled(tester, '$_label\nChecking'), hasLength(1));
        expect(_nodesLabeled(tester, 'Checking'), hasLength(1));
        expect(_nodesLabeled(tester, 'Loading'), isEmpty);
        expect(_nodesLabeled(tester, '$_label\nLoading'), isEmpty);
        handle.dispose();
      });
    });

    group('container:', () {
      const longLabel = 'A country name far too long to fit in this box at all';

      Finder caret() =>
          find.descendant(of: _subject, matching: find.byType(StratumCaret));

      Widget picked(WidgetSize size) => _host(
        StratumDropdown<String>(
          semanticLabel: _label,
          options: const [
            StratumDropdownOption(value: 'long', label: longLabel),
          ],
          value: 'long',
          size: size,
        ),
      );

      for (final (size, gap, end) in [
        (WidgetSize.large, 12.0, 12.0),
        (WidgetSize.medium, 10.0, 6.0),
        (WidgetSize.small, 8.0, 6.0),
      ]) {
        testWidgets('${size.name}: the value ends $gap px before the caret '
            'and the caret ends $end px inside the box', (tester) async {
          await tester.pumpWidget(picked(size));

          expect(
            tester.getTopLeft(caret()).dx -
                tester.getTopRight(find.text(longLabel)).dx,
            closeTo(gap, 0.01),
          );
          expect(
            tester.getTopRight(_box).dx - tester.getTopRight(caret()).dx,
            closeTo(end, 0.01),
          );
        });

        testWidgets('${size.name}: the clear button ends 4 px before the '
            'caret', (tester) async {
          await tester.pumpWidget(
            _host(_ClearableHolder(calls: const [], size: size)),
          );

          expect(
            tester.getTopLeft(caret()).dx -
                tester.getTopRight(find.byType(ClearButton)).dx,
            closeTo(4, 0.01),
          );
        });
      }

      testWidgets('the value reads in the plain primary ink once picked', (
        tester,
      ) async {
        await tester.pumpWidget(picked(WidgetSize.large));

        expect(
          tester.widget<Text>(find.text(longLabel)).style!.color,
          fakeTheme.color.text.defaults.primary,
        );
      });
    });

    group('clear:', () {
      Finder clearButton() => find.byType(ClearButton);

      testWidgets('no clear button shows while the field holds no value', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(const _ClearableHolder(calls: [], value: null)),
        );

        expect(clearButton(), findsNothing);
      });

      testWidgets('one press empties the value, keeps focus on the field, '
          'and reports the empty value then the clear', (tester) async {
        final calls = <String>[];
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        await tester.pumpWidget(
          _host(_ClearableHolder(calls: calls, focusNode: focusNode)),
        );
        expect(find.text('Option 1'), findsOneWidget);

        await tester.tap(clearButton());
        await tester.pumpAndSettle();

        expect(calls, ['changed:null', 'cleared']);
        expect(find.text('Option 1'), findsNothing);
        expect(clearButton(), findsNothing);
        expect(focusNode.hasPrimaryFocus, isTrue);
        expect(find.byType(MenuItemRow), findsNothing);
      });

      testWidgets('a press while the list is open clears the value and leaves '
          'the list as it was', (tester) async {
        final calls = <String>[];
        await tester.pumpWidget(_host(_ClearableHolder(calls: calls)));
        await tester.tap(find.text('Option 1'));
        await tester.pumpAndSettle();
        expect(find.byType(MenuItemRow), findsWidgets);

        await tester.tap(clearButton());
        await tester.pumpAndSettle();

        expect(calls, ['changed:null', 'cleared']);
        expect(find.byType(MenuItemRow), findsWidgets);
      });

      testWidgets('Tab moves past the clear button to the next stop', (
        tester,
      ) async {
        final next = FocusNode();
        final field = FocusNode();
        addTearDown(next.dispose);
        addTearDown(field.dispose);
        await tester.pumpWidget(
          _keyboardHost(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ClearableHolder(calls: const [], focusNode: field),
                Focus(
                  focusNode: next,
                  child: const SizedBox(height: 20, width: 20),
                ),
              ],
            ),
          ),
        );
        await _tabToField(tester);
        expect(field.hasPrimaryFocus, isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        expect(next.hasPrimaryFocus, isTrue);
      });

      for (final (label, expected) in [
        (null, 'Clear $_label'),
        ('Reset', 'Reset $_label'),
      ]) {
        testWidgets('the clear button reads "$expected" to a screen reader', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _host(_ClearableHolder(calls: const [], clearButtonLabel: label)),
          );

          expect(_nodesLabeled(tester, expected), isNotEmpty);
          handle.dispose();
        });
      }

      testWidgets('the clear button hides while the field loads or is '
          'disabled', (tester) async {
        for (final (loading, disabled) in [(true, false), (false, true)]) {
          await tester.pumpWidget(
            _host(
              _ClearableHolder(
                calls: const [],
                loading: loading,
                disabled: disabled,
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 100));

          expect(clearButton(), findsNothing);
        }
      });

      for (final platform in [
        TargetPlatform.iOS,
        TargetPlatform.android,
        TargetPlatform.macOS,
      ]) {
        for (final (name, size) in [
          ('large', WidgetSize.large),
          ('medium', WidgetSize.medium),
          ('small', WidgetSize.small),
        ]) {
          testWidgets('target size: at $name on ${platform.name} the clear '
              'button takes the field tap extent inside the box', (
            tester,
          ) async {
            debugDefaultTargetPlatformOverride = platform;
            addTearDown(() => debugDefaultTargetPlatformOverride = null);
            final handle = tester.ensureSemantics();
            await tester.pumpWidget(
              _host(_ClearableHolder(calls: const [], size: size)),
            );
            final box = tester.getRect(_box);
            final drawn = tester.getRect(clearButton());
            final extent = fieldTargetExtent(
              step: size,
              platform: platform,
              boxHeight: box.height,
            );
            final host = tester.renderObject<RenderBox>(
              find.byType(FieldTargetHost),
            );
            final area = tester
                .renderObject<RenderFieldTarget>(find.byType(FieldTarget))
                .hitRectIn(host)
                .shift(tester.getTopLeft(find.byType(FieldTargetHost)));
            expect(
              area.size,
              Size.square(extent > drawn.width ? extent : drawn.width),
            );
            expect(area.center.dy, moreOrLessEquals(drawn.center.dy));
            expect(box.inflate(0.01).contains(area.topLeft), isTrue);
            expect(box.inflate(0.01).contains(area.bottomRight), isTrue);
            for (final point in [
              area.topLeft + const Offset(1, 1),
              area.topRight + const Offset(-1, 1),
              area.bottomLeft + const Offset(1, -1),
              area.bottomRight + const Offset(-1, -1),
            ]) {
              expect(_reaches(tester, clearButton(), point), isTrue);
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
            'extended area clears a large field and a tap 1 px above the box '
            'misses', (tester) async {
          debugDefaultTargetPlatformOverride = platform;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          final calls = <String>[];
          await tester.pumpWidget(
            _host(_ClearableHolder(calls: calls, size: WidgetSize.large)),
          );
          final box = tester.getRect(_box);
          final area = tester
              .renderObject<RenderFieldTarget>(find.byType(FieldTarget))
              .hitRectIn(
                tester.renderObject<RenderBox>(find.byType(FieldTargetHost)),
              )
              .shift(tester.getTopLeft(find.byType(FieldTargetHost)));
          await tester.tapAt(Offset(area.center.dx, box.top - 1));
          await tester.pump(const Duration(milliseconds: 500));
          expect(calls, isEmpty);
          final point = _outerPoint(area, tester.getRect(clearButton()));
          expect(point, isNotNull);
          await tester.tapAt(point!);
          await tester.pumpAndSettle();
          expect(calls, ['changed:null', 'cleared']);
        });
      }
    });

    group('screen reader:', () {
      testWidgets('the closed trigger reads one button node with its name, '
          'its picked value, and its collapsed state', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(_Holder(options: _numbered(5), log: const [], value: 1)),
        );

        final nodes = _nodesLabeled(tester, _label);
        expect(nodes, hasLength(1));
        final data = nodes.single.getSemanticsData();
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.flagsCollection.isExpanded, Tristate.isFalse);
        expect(data.value, 'Option 1');
        expect(data.hasAction(SemanticsAction.tap), isTrue);
        expect(data.role, isNot(SemanticsRole.comboBox));
        expect(tester.takeException(), isNull);
        handle.dispose();
      });

      testWidgets('a required field reads its one button node as required, an '
          'optional one does not', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            StratumDropdown<int>(
              label: _label,
              options: _numbered(3),
              isRequired: true,
            ),
          ),
        );

        var data = _nodesLabeled(tester, _label).single.getSemanticsData();
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.flagsCollection.isRequired, Tristate.isTrue);

        await tester.pumpWidget(
          _host(StratumDropdown<int>(label: _label, options: _numbered(3))),
        );
        data = _nodesLabeled(tester, _label).single.getSemanticsData();
        expect(data.flagsCollection.isRequired, isNot(Tristate.isTrue));
        handle.dispose();
      });

      testWidgets('the open trigger reads the same node as expanded', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(_Holder(options: _numbered(5), log: const [], value: 1)),
        );

        await tester.tap(_box);
        await tester.pumpAndSettle();

        final data = _nodesLabeled(tester, _label)
            .singleWhere(
              (node) => node.getSemanticsData().flagsCollection.isButton,
            )
            .getSemanticsData();
        expect(data.flagsCollection.isExpanded, Tristate.isTrue);
        expect(data.value, 'Option 1');
        expect(tester.takeException(), isNull);
        handle.dispose();
      });

      testWidgets('a field with no label reads its screen-reader name as the '
          'one node, and a field with no pick reads no value', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            StratumDropdown<int>(
              semanticLabel: 'Sort by',
              options: _numbered(5),
              placeholder: _placeholder,
            ),
          ),
        );

        final nodes = _nodesLabeled(tester, 'Sort by');
        expect(nodes, hasLength(1));
        final data = nodes.single.getSemanticsData();
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.value, isEmpty);
        expect(_nodesLabeled(tester, _placeholder), isEmpty);
        handle.dispose();
      });

      testWidgets('the label names the field when both names are set', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            StratumDropdown<int>(
              label: _label,
              semanticLabel: 'Sort by',
              options: _numbered(5),
            ),
          ),
        );

        expect(_nodesLabeled(tester, _label), hasLength(1));
        expect(_nodesLabeled(tester, 'Sort by'), isEmpty);
        handle.dispose();
      });

      testWidgets('the helper text joins the one node as its hint', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(
            StratumDropdown<int>(
              label: _label,
              helperText: _helper,
              options: _numbered(5),
            ),
          ),
        );

        final data = _nodesLabeled(tester, _label).single.getSemanticsData();
        expect(data.hint, _helper);
        expect(data.flagsCollection.isButton, isTrue);
        handle.dispose();
      });

      testWidgets('the open list reads as a menu whose rows are menu item '
          'radios, the picked row checked and the others not checked', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(_Holder(options: _numbered(3), log: const [], value: 1)),
        );

        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(_nodesWithRole(tester, SemanticsRole.menu), hasLength(1));
        expect(_nodesWithRole(tester, SemanticsRole.comboBox), isEmpty);
        final rows = _nodesWithRole(tester, SemanticsRole.menuItemRadio);
        expect(
          {
            for (final row in rows)
              row.label: row.getSemanticsData().flagsCollection.isChecked,
          },
          {
            'Option 0': CheckedState.isFalse,
            'Option 1': CheckedState.isTrue,
            'Option 2': CheckedState.isFalse,
          },
        );
        expect(tester.takeException(), isNull);
        handle.dispose();
      });

      test(
        'a field with no label and no screen-reader name does not build',
        () {
          expect(
            () => StratumDropdown<int>(options: _numbered(1)),
            throwsAssertionError,
          );
          expect(
            () => StratumDropdown<int>(
              label: '',
              semanticLabel: '',
              options: _numbered(1),
            ),
            throwsAssertionError,
          );
        },
      );
    });

    group('shortcut:', () {
      Widget field({
        int? value,
        StratumShortcutHintVisibility visibility = .always,
        bool shortcutDisabled = false,
        bool disabled = false,
        List<int>? runs,
      }) => _host(
        _declared(
          declared: _findShortcut(runs: runs, disabled: shortcutDisabled),
          visibility: visibility,
          child: _Holder(
            options: _numbered(5),
            log: const [],
            value: value,
            disabled: disabled,
            shortcut: _findShortcut(),
          ),
        ),
      );

      testWidgets('screen reader: the name ends with the key phrase while '
          'the caps show', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(field());

        final nodes = _nodesLabeled(tester, '$_label, Command K');
        expect(nodes, hasLength(1));
        expect(
          nodes.single.getSemanticsData().flagsCollection.isButton,
          isTrue,
        );
        expect(_nodesLabeled(tester, _label), isEmpty);
        handle.dispose();
      }, variant: _macOS);

      testWidgets('screen reader: the name ends with the control key phrase '
          'under Windows', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(field());

        expect(_nodesLabeled(tester, '$_label, Control K'), hasLength(1));
        handle.dispose();
      }, variant: _windows);

      testWidgets('screen reader: the name keeps the key phrase once a value '
          'hides the caps', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(field(value: 1));

        expect(find.byType(StratumShortcutGroup), findsNothing);
        final nodes = _nodesLabeled(tester, '$_label, Command K');
        expect(nodes, hasLength(1));
        expect(nodes.single.getSemanticsData().value, 'Option 1');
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
                child: StratumDropdown<int>(
                  semanticLabel: 'Sort by',
                  options: _numbered(3),
                  disabled: disabled,
                  shortcut: _findShortcut(),
                ),
              ),
            ),
          );

          final flags = _nodesLabeled(
            tester,
            'Sort by, Command K',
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
          'the name holds its key names, also once a value or loading '
          'hides the caps', (tester) async {
        final shown = ShownShortcuts();
        addTearDown(shown.dispose);
        Widget under({int? value, bool loading = false}) => ShownShortcutsScope(
          shortcuts: shown,
          child: _host(
            _declared(
              child: StratumDropdown<int>(
                label: _label,
                options: _numbered(5),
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

        await tester.pumpWidget(under(value: 1));
        await tester.pump();
        expect(shown.shows('find'), isTrue);

        await tester.pumpWidget(under());
        await tester.pump();
        await tester.pumpWidget(under(loading: true));
        await tester.pump();
        expect(shown.shows('find'), isTrue);
      }, variant: _macOS);

      testWidgets('a tap opens the list and runs no shortcut', (tester) async {
        final runs = <int>[];
        await tester.pumpWidget(field(runs: runs));

        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(find.byType(MenuItemRow), findsWidgets);
        expect(runs, isEmpty);
      }, variant: _macOS);

      testWidgets('a tap on dimmed caps opens the list and runs no shortcut', (
        tester,
      ) async {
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

      testWidgets('a disabled field draws the caps in the disabled look', (
        tester,
      ) async {
        await tester.pumpWidget(field(disabled: true));

        expect(
          StratumDisabled.fadesOf(
            tester.element(find.byType(StratumShortcutGroup)),
          ),
          isTrue,
        );
      }, variant: _macOS);
    });

    group('accessibility gate:', () {
      /// [child] on the page background of [theme], else the fake theme's.
      Widget pageHost(Widget child, {StratumThemeData? theme}) {
        final data = theme ?? fakeTheme;
        return _host(
          ColoredBox(
            color: data.color.background.defaults.normal,
            child: child,
          ),
          theme: data,
        );
      }

      testWidgets('contrast and labels: the field, its clear button, and the '
          'open list pass', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(pageHost(const _ClearableHolder(calls: [])));
        await tester.tap(_box);
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });

      for (final (name, size) in [
        ('large', WidgetSize.large),
        ('medium', WidgetSize.medium),
        ('small', WidgetSize.small),
      ]) {
        final isLarge = size == WidgetSize.large;
        testWidgets(
          isLarge
              ? 'target size: at large each platform takes its guideline '
                    'around the field box'
              : 'target size: at $name the field takes the 24 px guideline',
          (tester) async {
            final handle = tester.ensureSemantics();
            await tester.pumpWidget(
              _host(
                StratumDropdown<int>(
                  label: _label,
                  options: _numbered(3),
                  size: size,
                ),
              ),
            );

            if (isLarge) {
              final minimum = TapTargetSize.minimumFor(defaultTargetPlatform);
              final box = tester.getSize(_box);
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
              child: _host(
                StratumDropdown<int>(options: _numbered(5), label: _label),
              ),
            ),
          );

          await tester.tap(_box);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 16));

          expect(_row('Option 0'), findsOneWidget);
          expect(
            _opacityAbove(tester, _row('Option 0')),
            reduced ? 1.0 : lessThan(1.0),
          );
          await tester.pumpAndSettle();
        });
      }

      testWidgets('text scale: twice the text size with a long label, the '
          'clear button, and the open list shows no overflow', (tester) async {
        await tester.pumpWidget(
          _host(
            const _ClearableHolder(calls: [], size: WidgetSize.small),
            scale: 2,
          ),
        );
        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(ClearButton), findsOneWidget);
      });

      testWidgets('text scale: twice the text size with a lead and a custom '
          'width shows no overflow, closed or open', (tester) async {
        await tester.pumpWidget(
          _host(
            StratumDropdown<int>(
              label: _label,
              options: _numbered(3),
              lead: _glyphLead,
              customWidth: 200,
            ),
            scale: 2,
          ),
        );
        await tester.tap(_box);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(_lead, findsOneWidget);
      });

      testWidgets('text scale: twice the text size while the field loads '
          'shows no overflow', (tester) async {
        await tester.pumpWidget(
          _host(const _ClearableHolder(calls: [], loading: true), scale: 2),
        );
        await tester.pump(const Duration(milliseconds: 100));

        expect(tester.takeException(), isNull);
      });

      testWidgets('screen reader: the field reads its name, can focus and '
          'tap, and reports whether the list is open', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(_Holder(options: _numbered(5), log: const [], value: 1)),
        );
        SemanticsNode trigger() => _nodesLabeled(tester, _label).singleWhere(
          (node) =>
              node.getSemanticsData().flagsCollection.isExpanded !=
              Tristate.none,
        );
        var data = trigger().getSemanticsData();
        expect(data.flagsCollection.isExpanded, Tristate.isFalse);
        expect(data.flagsCollection.isFocused, isNot(Tristate.none));
        expect(data.hasAction(SemanticsAction.tap), isTrue);

        await tester.tap(_box);
        await tester.pumpAndSettle();

        data = trigger().getSemanticsData();
        expect(data.flagsCollection.isExpanded, Tristate.isTrue);
        handle.dispose();
      });

      testWidgets('contrast in every theme: the picked text and the rows reach '
          '4.5:1', (tester) async {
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
            pageHost(
              StratumDropdown<int>(
                semanticLabel: _label,
                options: _numbered(5),
                value: 1,
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          final page = theme.color.background.defaults.normal;
          final picked = _paintedTextColor(tester, 'Option 1');
          await tester.tap(_box);
          await tester.pumpAndSettle();
          final pickedRatio = contrast(picked, page);
          if (pickedRatio <
              MinimumTextContrastGuideline.kMinimumRatioNormalText) {
            low.add('$name: picked ${pickedRatio.toStringAsFixed(2)}:1');
          }
          final surface = Color.alphaBlend(
            theme.color.background.control.popover,
            page,
          );
          final row = tester.widget<Text>(find.text('Option 2')).style!.color!;
          final rowRatio = contrast(row, surface);
          if (rowRatio < MinimumTextContrastGuideline.kMinimumRatioNormalText) {
            low.add('$name: row ${rowRatio.toStringAsFixed(2)}:1');
          }
          await tester.pumpWidget(const SizedBox());
        }

        expect(low, isEmpty);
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
            pageHost(
              const StratumDropdown<String>(
                semanticLabel: _label,
                options: _options,
                placeholder: _placeholder,
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          final under = Color.alphaBlend(
            _fill(tester) ?? const Color(0x00000000),
            theme.color.background.defaults.normal,
          );
          final ratio = contrast(
            _paintedTextColor(tester, _placeholder),
            under,
          );
          if (ratio < MinimumTextContrastGuideline.kMinimumRatioNormalText) {
            low.add('$name ${ratio.toStringAsFixed(2)}:1');
          }
        }

        // The placeholder takes Figma's `text.default.secondary` as drawn,
        // which the light theme keeps at half. Nothing else may fall short.
        expect(low, ['light 3.98:1']);
      });

      testWidgets('color-only meaning: each status shows a glyph and its '
          'text, and the picked row a radio dot, under high contrast', (
        tester,
      ) async {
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
        for (final (text, glyph, error, warning, success) in [
          ('Bad', '⚠', 'Bad', null, null),
          ('Careful', '⚠', null, 'Careful', null),
          ('Good', '✓', null, null, 'Good'),
        ]) {
          await tester.pumpWidget(
            highContrast(
              StratumDropdown<int>(
                semanticLabel: _label,
                options: _numbered(3),
                errorText: error,
                warningText: warning,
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
            StratumDropdown<int>(
              semanticLabel: _label,
              options: _numbered(3),
              value: 1,
            ),
          ),
        );
        await tester.tap(_box);
        await tester.pumpAndSettle();
        final picked = tester.widget<MenuItemRow>(_row('Option 1'));
        expect((picked.item as StratumMenuItemRadio).value, isTrue);
        expect(
          find.descendant(
            of: _row('Option 1'),
            matching: find.byType(StratumRadio<bool>),
          ),
          findsOneWidget,
        );
      });

      testWidgets('pointer and drag: a tap on the field, a row, and the '
          'clear button does each action, so no drag is needed', (
        tester,
      ) async {
        final calls = <String>[];
        await tester.pumpWidget(_host(_ClearableHolder(calls: calls)));

        await tester.tap(_box);
        await tester.pumpAndSettle();
        await tester.tap(_row('Option 2'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(ClearButton));
        await tester.pumpAndSettle();

        expect(calls, ['changed:2', 'changed:null', 'cleared']);
      });

      testWidgets('mouse cursor: the box shows the tap cursor, the clear '
          'button its own, and a disabled field the forbidden cursor', (
        tester,
      ) async {
        final plain = await plainInkWellCursor(tester, _host);
        await tester.pumpWidget(
          _host(withCursorSentinel(const _ClearableHolder(calls: []))),
        );
        final box = tester.getRect(_box);

        expect(
          await cursorAt(tester, box.centerLeft + const Offset(12, 0)),
          WidgetStateMouseCursor.adaptiveClickable.resolve(const {}),
        );
        expect(
          await cursorAt(tester, tester.getCenter(find.byType(ClearButton))),
          plain,
        );

        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _host(
            withCursorSentinel(
              const _ClearableHolder(calls: [], disabled: true),
            ),
          ),
        );
        expect(
          await cursorAt(
            tester,
            tester.getRect(_box).centerLeft + const Offset(12, 0),
          ),
          SystemMouseCursors.forbidden,
        );
      });

      testWidgets('mouse cursor: the lead shows the box cursor, and a '
          'disabled field the forbidden cursor', (tester) async {
        await tester.pumpWidget(
          _host(
            withCursorSentinel(
              StratumDropdown<int>(
                label: _label,
                options: _numbered(3),
                lead: _glyphLead,
              ),
            ),
          ),
        );
        expect(
          await cursorAt(tester, tester.getCenter(_lead)),
          WidgetStateMouseCursor.adaptiveClickable.resolve(const {}),
        );

        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _host(
            withCursorSentinel(
              StratumDropdown<int>(
                label: _label,
                options: _numbered(3),
                lead: _glyphLead,
                disabled: true,
              ),
            ),
          ),
        );
        expect(
          await cursorAt(tester, tester.getCenter(_lead)),
          SystemMouseCursors.forbidden,
        );
      });

      testWidgets('theme look: the fill follows the theme with no custom '
          'style', (tester) async {
        await tester.pumpWidget(
          pageHost(
            StratumDropdown<int>(semanticLabel: _label, options: _numbered(3)),
            theme: defaultThemeSet.light,
          ),
        );
        await tester.pumpAndSettle();
        final light = _fill(tester)!;

        await tester.pumpWidget(
          pageHost(
            StratumDropdown<int>(semanticLabel: _label, options: _numbered(3)),
            theme: defaultThemeSet.dark,
          ),
        );
        await tester.pumpAndSettle();

        expect(_fill(tester), isNot(isSameColorAs(light)));
      });
    });

    group('disabled:', () {
      testWidgets('disabled: the whole field fades once at the theme disabled '
          'opacity', (tester) async {
        final ink = fakeTheme.color.text.defaults;
        final icons = fakeTheme.color.icon.defaults;
        Widget field({required StratumFieldStyle style, String? value}) =>
            _host(
              StratumDropdown<String>(
                label: _label,
                helperText: _helper,
                placeholder: _placeholder,
                options: _options,
                value: value,
                style: style,
                isRequired: true,
                lead: _glyphLead,
                disabled: true,
              ),
            );
        for (final (style, fill) in [
          (
            StratumFieldStyle.outline,
            fakeTheme.color.background.control.inputOutlined,
          ),
          (StratumFieldStyle.shaded, fakeTheme.color.button.shaded.normal),
        ]) {
          await tester.pumpWidget(field(style: style, value: 'de'));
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
            _lead,
            find.text('Germany'),
            find.text(_label),
            find.text(_helper),
            find.byType(StratumCaret),
          ]) {
            expect(_opacityAbove(tester, part), disabledOpacity);
          }
          expect(_fill(tester), isSameColorAs(fill), reason: style.name);
          expect(
            tester.widget<Text>(find.text('Germany')).style!.color,
            ink.primary,
          );
          expect(
            tester.widget<StratumCaret>(find.byType(StratumCaret)).customColor,
            icons.secondary,
          );
          expect(
            tester.widget<StratumIcon>(_lead).customStyle?.foreground,
            icons.secondary,
          );

          await tester.pumpWidget(field(style: style));
          await tester.pumpAndSettle();
          expect(
            tester.widget<Text>(find.text(_placeholder)).style!.color,
            ink.secondary,
          );
          final mark = find.text(_requiredMark);
          expect(tester.widget<Text>(mark).style!.color, ink.secondary);
          expect(_opacityAbove(tester, mark), disabledOpacity);
        }
      });

      testWidgets('disabled field: the lead and texts draw at full opacity '
          'under the field fade', (tester) async {
        for (final field in [
          ({required bool disabled}) => StratumDropdown<String>(
            label: _label,
            helperText: _helper,
            options: _options,
            value: 'de',
            lead: _glyphLead,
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
            _Holder(
              options: _numbered(5),
              log: const [],
              focusNode: focusNode,
              disabled: true,
            ),
          ),
        );

        expect(_opacityAbove(tester, find.text(_label)), lessThan(1));
        expect(_fill(tester), fakeTheme.color.background.control.inputOutlined);
        focusNode.requestFocus();
        await tester.pump();
        expect(focusNode.hasFocus, isFalse);
        final data = _nodesLabeled(tester, _label).single.getSemanticsData();
        expect(data.flagsCollection.isEnabled, Tristate.isFalse);
        handle.dispose();
      });

      testWidgets('a screen reader tap leaves the list closed', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _host(_Holder(options: _numbered(5), log: const [], disabled: true)),
        );

        for (final node in _nodesLabeled(tester, _label)) {
          tester.binding.renderViews.first.owner!.semanticsOwner!.performAction(
            node.id,
            SemanticsAction.tap,
          );
        }
        await tester.pumpAndSettle();

        expect(find.byType(MenuItemRow), findsNothing);
        handle.dispose();
      });

      testWidgets('the value fades as a disabled text input fades its own', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(const StratumTextInput(placeholder: 'Pick', disabled: true)),
        );
        await tester.pumpAndSettle();
        final inputFade = _opacityAbove(tester, find.text('Pick'));

        await tester.pumpWidget(
          _host(
            const StratumDropdown<String>(
              semanticLabel: _label,
              options: _options,
              placeholder: 'Pick',
              disabled: true,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(_opacityAbove(tester, find.text('Pick')), inputFade);
      });

      testWidgets('a disabled field with an error, focused and hovered, '
          'draws the normal look', (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        Widget field({required bool disabled}) => _host(
          StratumDropdown<String>(
            semanticLabel: _label,
            options: _options,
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

      testWidgets('toggling disabled keeps the field and its focus', (
        tester,
      ) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        Widget field({required bool disabled}) => _host(
          StratumDropdown<String>(
            semanticLabel: _label,
            options: _options,
            focusNode: focusNode,
            disabled: disabled,
          ),
        );
        await tester.pumpWidget(field(disabled: false));
        final box = tester.element(_box);
        focusNode.requestFocus();
        await tester.pump();

        await tester.pumpWidget(field(disabled: true));
        await tester.pumpWidget(field(disabled: false));

        expect(tester.element(_box), same(box));
      });

      testWidgets('a field that turns disabled while open closes its list', (
        tester,
      ) async {
        Widget field({required bool disabled}) => _host(
          StratumDropdown<String>(
            semanticLabel: _label,
            options: _options,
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

      testWidgets('a tap and the keys leave the list closed', (tester) async {
        await tester.pumpWidget(
          _keyboardHost(
            _Holder(options: _numbered(5), log: const [], disabled: true),
          ),
        );

        await tester.tap(_box, warnIfMissed: false);
        await tester.pumpAndSettle();
        for (final key in [
          LogicalKeyboardKey.tab,
          LogicalKeyboardKey.enter,
          LogicalKeyboardKey.space,
          LogicalKeyboardKey.arrowDown,
        ]) {
          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();
        }

        expect(find.byType(MenuItemRow), findsNothing);
      });
    });

    group('lead:', () {
      Widget field({
        WidgetSize? size,
        StratumIconContent? lead = _glyphLead,
        StratumIconStyle leadStyle = StratumIconStyle.ghost,
        bool disabled = false,
      }) => StratumDropdown<String>(
        semanticLabel: _label,
        options: _options,
        value: 'de',
        size: size,
        lead: lead,
        leadStyle: leadStyle,
        disabled: disabled,
      );

      testWidgets('a lead draws before the value at the Icon step of each '
          'size', (tester) async {
        const steps = <WidgetSize, (WidgetSize, double)>{
          WidgetSize.large: (WidgetSize.medium, 24),
          WidgetSize.medium: (WidgetSize.small, 20),
          WidgetSize.small: (WidgetSize.tiny, 16),
        };
        for (final MapEntry(key: size, value: (step, side)) in steps.entries) {
          await tester.pumpWidget(_host(field(size: size)));

          expect(_lead, findsOneWidget, reason: size.name);
          expect(tester.widget<StratumIcon>(_lead).size, step);
          expect(tester.getSize(_lead), Size.square(side), reason: size.name);
          expect(
            tester.getCenter(_lead).dx,
            lessThan(tester.getCenter(find.text('Germany')).dx),
            reason: size.name,
          );
        }
      });

      for (final size in const [
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
      ]) {
        testWidgets('narrow width: a ${size.name} field with a lead shows no '
            'overflow at 60 px and down to what its lead and caret need', (
          tester,
        ) async {
          for (final width in const [60.0, 70.0, 84.0, 120.0]) {
            await tester.pumpWidget(
              _host(
                StratumDropdown<String>(
                  semanticLabel: _label,
                  options: _options,
                  value: 'de',
                  size: size,
                  lead: _glyphLead,
                  customWidth: width,
                ),
              ),
            );

            expect(tester.takeException(), isNull, reason: '$width px');
            expect(_lead, findsOneWidget, reason: '$width px');
          }
        });
      }

      testWidgets('narrow width: a long value gives way before the lead, which '
          'keeps its step, and ends in an ellipsis', (tester) async {
        await tester.pumpWidget(
          _host(
            const StratumDropdown<String>(
              semanticLabel: _label,
              options: [
                StratumDropdownOption(
                  value: 'de',
                  label: 'Federal Republic of Germany and its states',
                ),
              ],
              value: 'de',
              size: WidgetSize.large,
              lead: _glyphLead,
              customWidth: 140,
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(tester.getSize(_lead), const Size.square(24));
        expect(
          tester
              .renderObject<RenderParagraph>(
                find.text('Federal Republic of Germany and its states'),
              )
              .didExceedMaxLines,
          isTrue,
        );
      });

      testWidgets('a lead draws in its lead style, ghost when unset', (
        tester,
      ) async {
        await tester.pumpWidget(_host(field()));
        expect(tester.widget<StratumIcon>(_lead).style, StratumIconStyle.ghost);

        for (final style in StratumIconStyle.values) {
          await tester.pumpWidget(_host(field(leadStyle: style)));
          expect(tester.widget<StratumIcon>(_lead).style, style);
        }
      });

      testWidgets('a ghost glyph lead takes the secondary icon token and a '
          'filled lead keeps its colors', (tester) async {
        final icons = defaultThemeSet.light.color.icon.defaults;
        expect(icons.secondary, isNot(icons.primary));
        await tester.pumpWidget(_host(field(), theme: defaultThemeSet.light));
        expect(
          tester.widget<StratumIcon>(_lead).customStyle?.foreground,
          icons.secondary,
        );

        for (final style in [
          StratumIconStyle.subtle,
          StratumIconStyle.filled,
        ]) {
          await tester.pumpWidget(
            _host(field(leadStyle: style), theme: defaultThemeSet.light),
          );
          expect(
            tester.widget<StratumIcon>(_lead).customStyle,
            isNull,
            reason: style.name,
          );
        }
        await tester.pumpWidget(
          _host(
            field(lead: const StratumIconContent.emoji('\u{1F600}')),
            theme: defaultThemeSet.light,
          ),
        );
        expect(tester.widget<StratumIcon>(_lead).customStyle, isNull);
      });

      testWidgets('a disabled field fades its lead once', (tester) async {
        await tester.pumpWidget(_host(field(disabled: true)));
        await tester.pumpAndSettle();

        expect(_opacityAbove(tester, _lead), fakeTheme.opacity.disabled);
      });

      testWidgets('a disabled field inside a fading disabled scope fades its '
          'lead once', (tester) async {
        await tester.pumpWidget(
          _host(StratumDisabled(disabled: true, child: field(disabled: true))),
        );
        await tester.pumpAndSettle();

        expect(_opacityAbove(tester, _lead), fakeTheme.opacity.disabled);
      });

      testWidgets('a lead adds no screen-reader node and no Tab stop', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _keyboardHost(
            field(lead: const StratumIconContent.squareAvatar(initials: 'JC')),
          ),
        );

        expect(find.bySemanticsLabel('JC'), findsNothing);
        expect(tester.widget<StratumIcon>(_lead).label, isNull);

        await _tabToField(tester);
        final focused = FocusManager.instance.primaryFocus!.context!;
        expect(_hasFocusIn(_subject), isTrue);
        expect(
          find.descendant(of: _lead, matching: find.byWidget(focused.widget)),
          findsNothing,
        );
        for (final focus in tester.widgetList<Focus>(
          find.descendant(of: _lead, matching: find.byType(Focus)),
        )) {
          expect(focus.canRequestFocus, isFalse);
        }
        handle.dispose();
      });
    });

    group('right to left:', () {
      testWidgets('the lead sits at the right, the caret and the clear button '
          'at the left', (tester) async {
        await tester.pumpWidget(
          themedHost(
            textDirection: TextDirection.rtl,
            SizedBox(
              width: _parentWidth,
              child: StratumDropdown<String>(
                options: _options,
                value: 'de',
                label: _label,
                lead: _glyphLead,
                isClearable: true,
                onChanged: (_) {},
              ),
            ),
          ),
        );

        final box = tester.getRect(_box);
        final icon = tester.getCenter(_lead);
        final clear = tester.getCenter(find.byType(ClearButton));
        final caret = tester.getCenter(
          find.descendant(of: _subject, matching: find.byType(StratumCaret)),
        );

        expect(icon.dx, greaterThan(box.center.dx));
        expect(caret.dx, lessThan(clear.dx));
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
        expect(clear.dx, lessThan(box.center.dx));
      });
    });
  });

  group('StratumDropdown shortcut press', () {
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
            child: StratumDropdown<int>(
              label: _label,
              options: _numbered(3),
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
      _border(tester),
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
