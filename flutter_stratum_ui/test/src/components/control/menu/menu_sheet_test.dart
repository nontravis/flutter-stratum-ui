import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/foundation.dart'
    show TargetPlatform, ValueListenable, debugDefaultTargetPlatformOverride;
import 'package:flutter/rendering.dart'
    show
        RenderAnimatedOpacity,
        RenderClipRRect,
        RenderObject,
        RenderOpacity,
        RenderParagraph;
import 'package:flutter/semantics.dart'
    show SemanticsAction, SemanticsNode, SemanticsRole;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_corner_bend.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_pages.dart'
    show ModalPageHeaderScope;
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/modal_layout/modal_layout_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/anchored_overlay.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/overlay_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/overlay/tooltip_trigger.dart'
    show TriggerSemantics;
import 'package:flutter_stratum_ui/src/components/common/style/animated_styled_box.dart';
import 'package:flutter_stratum_ui/src/components/common/style/bent_radius.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/modal_page_header.dart'
    show buildModalPageHeader;
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_list.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_more_button.dart'
    show MenuMoreButton;
import 'package:flutter_stratum_ui/src/components/control/menu/menu_presentation.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/navigation/top_navigation/title_top_navigation.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover.dart';
import 'package:flutter_stratum_ui/src/components/overlay/popover/popover_container.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/stratum_text.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/given_theme_mode.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, ThemeMode;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/rendered_pixels.dart';

const _triggerKey = Key('trigger');
const _afterKey = Key('after');

Finder get _trigger => find.byKey(_triggerKey);

/// A phone-sized window, restored when the test ends.
void _phone(WidgetTester tester) => _view(tester, const Size(390, 844));

void _view(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

const _belowKey = Key('below');

/// A scrollbar of [look] that stays in view while its list overflows.
StratumScrollbarStyle _alwaysShown(StratumScrollbarLook look) =>
    StratumScrollbarStyle(
      look: look,
      visibility: StratumScrollbarVisibility.always,
    );

/// A page that pushes [child] over itself once built, so [child] has a page
/// below it.
class _PageBelow extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_PageBelow> createState() => _PageBelowState();
}

class _PageBelowState extends State<_PageBelow> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).push(
        PageRouteBuilder<void>(
          transitionDuration: Duration.zero,
          pageBuilder: (_, _, _) => widget.child,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => const SizedBox(key: _belowKey);
}

Widget _app(
  StratumOverlayController controller, {
  bool disabled = false,
  List<String>? pressed,
  ValueListenable<List<StratumMenuItem>>? liveItems,
  bool hasMenu = true,
  bool fitsWidestRow = false,
  ValueListenable<bool>? isVisible,
  StratumThemeSet? themes,
  StratumMenuStyle? menuStyle,
  String? sheetTitle,
  WidgetSize? size,
  double? customWidth,
  bool reducedMotion = false,
  bool hasAfter = false,
  bool hasPageBelow = false,
  ThemeMode themeMode = ThemeMode.light,
  ThemeMode? menuThemeMode,
  ThemeMode? ancestorThemeMode,
  WindowSize? givenWindowSize,
  StratumHighContrastMode highContrast = StratumHighContrastMode.system,
  double textScale = 1,
  List<StratumKeyboardShortcut>? declared,
  StratumScrollbarStyle? scrollbar,
  TextDirection textDirection = TextDirection.ltr,
}) => WidgetsApp(
  color: const Color(0xFF000000),
  pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
    settings: settings,
    pageBuilder: (context, _, _) => builder(context),
  ),
  builder: (context, child) => StratumThemeApplication(
    themes: themes ?? defaultThemeSet,
    themeMode: themeMode,
    highContrast: highContrast,
    componentPartDefaults: (_) => {StratumScrollbar: ?scrollbar},
    child: Directionality(
      textDirection: textDirection,
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: reducedMotion ? true : null,
          textScaler: textScale == 1 ? null : TextScaler.linear(textScale),
        ),
        child: ModalPageHeaderScope(
          builder: buildModalPageHeader,
          child: _declaring(declared, child!),
        ),
      ),
    ),
  ),
  home: _below(
    hasPageBelow,
    ValueListenableBuilder<bool>(
      valueListenable: isVisible ?? ValueNotifier(hasMenu),
      builder: (context, isShown, _) => !isShown
          ? const SizedBox()
          : Align(
              alignment: Alignment.topLeft,
              child: ValueListenableBuilder<List<StratumMenuItem>?>(
                valueListenable: liveItems ?? ValueNotifier(null),
                builder: (context, live, _) => Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _givenAbove(
                      ancestorThemeMode,
                      _GivenWindow(
                        windowSize: givenWindowSize,
                        child: StratumPopupMenu(
                          triggerLabel: 'Edit',
                          controller: controller,
                          disabled: disabled,
                          fitsWidestRow: fitsWidestRow,
                          menuStyle: menuStyle,
                          sheetTitle: sheetTitle,
                          size: size,
                          customWidth: customWidth,
                          themeMode: menuThemeMode,
                          items:
                              live ??
                              [
                                StratumMenuItem.action(
                                  label: 'Copy',
                                  onPressed: () => pressed?.add('Copy'),
                                ),
                                const StratumMenuItem.action(label: 'Paste'),
                              ],
                          child: StratumInkWell(
                            key: _triggerKey,
                            onTap: () => pressed?.add('trigger'),
                            child: const SizedBox.square(dimension: 48),
                          ),
                        ),
                      ),
                    ),
                    if (hasAfter)
                      StratumInkWell(
                        key: _afterKey,
                        onTap: () {},
                        child: const SizedBox.square(dimension: 48),
                      ),
                  ],
                ),
              ),
            ),
    ),
  ),
);

/// [child] under a scope that declares [declared], none when null.
Widget _declaring(List<StratumKeyboardShortcut>? declared, Widget child) =>
    declared == null
    ? child
    : ShortcutSetup(
        overrides: const {},
        hintVisibility: StratumShortcutHintVisibility.always,
        child: StratumShortcutScope(shortcuts: declared, child: child),
      );

/// A component given a window size that shows [child].
class _GivenWindow extends StratumStatelessWidget {
  const new({super.windowSize, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// [child] under a component that gives its subtree [mode], none when null.
Widget _givenAbove(ThemeMode? mode, Widget child) =>
    mode == null ? child : GivenThemeMode(mode: mode, child: child);

Widget _below(bool hasPageBelow, Widget page) =>
    hasPageBelow ? _PageBelow(child: page) : page;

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

/// The focus node of the open sheet's drag handle.
FocusNode _handleNode(WidgetTester tester) {
  final handle = find.byWidgetPredicate(
    (widget) =>
        widget is ContainerLayout && widget.semantics?.label == 'Dismiss',
  );
  return tester
      .widgetList<Focus>(
        find.descendant(of: handle, matching: find.byType(Focus)),
      )
      .map((focus) => focus.focusNode)
      .whereType<FocusNode>()
      .firstWhere((node) => node.canRequestFocus);
}

/// The WCAG contrast ratio of [front], composited over [back], against it.
double _contrast(Color front, Color back) {
  final over = Color.alphaBlend(front, back).computeLuminance();
  final under = back.computeLuminance();
  final (high, low) = over > under ? (over, under) : (under, over);
  return (high + 0.05) / (low + 0.05);
}

/// The first semantics node under the root that [test] accepts.
SemanticsNode? _findNode(
  WidgetTester tester,
  bool Function(SemanticsNode node) test,
) {
  SemanticsNode? found;
  void visit(SemanticsNode node) {
    if (found != null) return;
    if (test(node)) {
      found = node;
      return;
    }
    node.visitChildren((child) {
      visit(child);
      return found == null;
    });
  }

  visit(
    tester.binding.renderViews.single.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

/// The node that reads [label] under [role].
SemanticsNode _readNode(WidgetTester tester, String label, SemanticsRole role) {
  final node = _findNode(
    tester,
    (node) => node.label == label && node.getSemanticsData().role == role,
  );
  expect(node, isNotNull, reason: 'no $role node reads "$label"');
  return node!;
}

List<StratumMenuItem> _kinds() => [
  const StratumMenuItem.action(label: 'Copy'),
  StratumMenuItem.checkbox(label: 'Core', value: true, onChanged: (_) {}),
  StratumMenuItem.radio(label: 'Newest', value: false, onChanged: (_) {}),
];

ModalLayoutStyle _openedType(WidgetTester tester) =>
    ModalLayoutScope.maybeOf(tester.element(_rowsInSheet))!.style;

/// The opacity [target] paints at now: the product of every opacity layer
/// above its render object.
double _paintedOpacity(WidgetTester tester, Finder target) {
  var opacity = 1.0;
  RenderObject? node = tester.renderObject(target);
  while (node != null) {
    if (node is RenderAnimatedOpacity) opacity *= node.opacity.value;
    if (node is RenderOpacity) opacity *= node.opacity;
    node = node.parent;
  }
  return opacity;
}

Finder get _rowsInSheet => find.descendant(
  of: find.byType(ModalLayout),
  matching: find.byType(MenuList),
);

Finder get _overlayMenu => find.descendant(
  of: find.byType(AnchoredOverlay),
  matching: find.byType(MenuList),
);

void main() {
  group('StratumPopupMenu sheet under the windows scrollbar look', () {
    for (final (platform, direction, isLazy) in const [
      (TargetPlatform.windows, TextDirection.ltr, false),
      (TargetPlatform.windows, TextDirection.rtl, false),
      (TargetPlatform.windows, TextDirection.ltr, true),
      (TargetPlatform.windows, TextDirection.rtl, true),
      (TargetPlatform.android, TextDirection.ltr, false),
      (TargetPlatform.android, TextDirection.ltr, true),
    ]) {
      final isDesktop = platform == TargetPlatform.windows;
      testWidgets('rows of a ${isLazy ? 'lazy' : 'built'} list on '
          '${platform.name}, ${direction.name}, '
          '${isDesktop ? 'end before the bar' : 'keep their own padding'}', (
        tester,
      ) async {
        _view(tester, const Size(500, 800));
        final rows = ValueNotifier<List<StratumMenuItem>>([
          for (var i = 0; i < 40; i++)
            StratumMenuItem.action(label: 'Row $i', onPressed: () {}),
        ]);
        addTearDown(rows.dispose);
        await tester.pumpWidget(
          _app(
            StratumOverlayController(),
            liveItems: rows,
            fitsWidestRow: isLazy,
            textDirection: direction,
            scrollbar: _alwaysShown(StratumScrollbarLook.windows),
          ),
        );
        await tester.tap(_trigger);
        await tester.pumpAndSettle();

        final list = tester.getRect(
          find.descendant(
            of: find.byType(MenuList),
            matching: find.byType(Scrollable),
          ),
        );
        final row = tester.getRect(find.byType(MenuItemRow).first);
        final (start, end) = direction == TextDirection.ltr
            ? (row.left - list.left, list.right - row.right)
            : (list.right - row.right, row.left - list.left);
        expect(
          end,
          isDesktop
              ? StratumScrollbarMetrics.of(StratumScrollbarLook.windows)
                    .barThickness
              : start,
        );
      }, variant: TargetPlatformVariant.only(platform));
    }
  });

  group('PopupMenu below the tablet window size', () {
    testWidgets('a row whose shortcut a screen scope declares draws its caps, '
        'runs the shortcut on a press and closes the sheet', (tester) async {
      _phone(tester);
      final runs = <int>[];
      final shortcut = StratumKeyboardShortcut(
        id: 'copy',
        keys: const [StratumKey.control(), StratumKey.character('C')],
        onInvoked: () => runs.add(1),
      );
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          controller,
          declared: [shortcut],
          liveItems: ValueNotifier([
            StratumMenuItem.action(label: 'Copy', shortcut: shortcut),
            const StratumMenuItem.action(label: 'Paste'),
          ]),
        ),
      );

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(
        find.descendant(
          of: _rowsInSheet,
          matching: find.byType(StratumShortcutGroup),
        ),
        findsOneWidget,
      );

      await tester.tap(find.widgetWithText(MenuItemRow, 'Copy'));
      await tester.pumpAndSettle();

      expect(runs, hasLength(1));
      expect(controller.isOpen, isFalse);
      expect(_rowsInSheet, findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('text scale: at twice the text size a row in the sheet hides '
        'its caps and lays its label over their room', (tester) async {
      _view(tester, const Size(240, 640));
      const label = 'Copy the whole selection';
      final shortcut = StratumKeyboardShortcut(
        id: 'copy',
        keys: const [
          StratumKey.control(),
          StratumKey.shift(),
          StratumKey.character('C'),
        ],
        onInvoked: () {},
      );
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          controller,
          textScale: 2,
          declared: [shortcut],
          liveItems: ValueNotifier([
            StratumMenuItem.action(label: label, shortcut: shortcut),
          ]),
        ),
      );

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(StratumShortcutGroup).hitTestable(), findsNothing);
      final text = find.descendant(
        of: _rowsInSheet,
        matching: find.text(label),
      );
      expect(tester.getSize(text).width, greaterThan(240 / 2));
    });

    testWidgets('the rows inside the sheet are fully opaque on its first '
        'frames, with no menu fade or scale', (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(controller));

      await tester.tap(_trigger);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));

      expect(_rowsInSheet, findsOneWidget);
      expect(_paintedOpacity(tester, _rowsInSheet), 1);
      expect(
        find.ancestor(of: _rowsInSheet, matching: find.byType(ScaleTransition)),
        findsNothing,
      );
    });

    testWidgets(
      'a tap shows the rows in a ModalLayout with no Menu surface around them',
      (tester) async {
        _phone(tester);
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(_app(controller));

        await tester.tap(_trigger);
        await tester.pumpAndSettle();

        expect(_rowsInSheet, findsOneWidget);
        expect(_overlayMenu, findsNothing);
        final theme = StratumTheme.of(tester.element(_rowsInSheet));
        final drawsSurface = tester
            .widgetList<ContainerLayout>(
              find.descendant(
                of: _rowsInSheet,
                matching: find.byType(ContainerLayout),
              ),
            )
            .any((box) => box.style?.dropShadow == theme.shadow.level3);
        expect(drawsSurface, isFalse);
        expect(find.widgetWithText(MenuItemRow, 'Copy'), findsOneWidget);
      },
    );

    for (final (name, menuStyle, expected)
        in <(String, StratumMenuStyle?, ModalLayoutStyle)>[
          (
            'with no sheet type the rows open in a bottom sheet',
            null,
            ModalLayoutStyle.bottomSheet,
          ),
          (
            'a bottom sheet type opens the rows in a bottom sheet',
            StratumMenuStyle.bottomSheet,
            ModalLayoutStyle.bottomSheet,
          ),
          (
            'a floating sheet type opens the rows in a floating sheet',
            StratumMenuStyle.floating,
            ModalLayoutStyle.float,
          ),
        ]) {
      testWidgets(name, (tester) async {
        _phone(tester);
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(_app(controller, menuStyle: menuStyle));

        await tester.tap(_trigger);
        await tester.pumpAndSettle();

        expect(_openedType(tester), expected);
      });
    }

    testWidgets('the sheet stays up and the controller stays open', (
      tester,
    ) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(controller));

      await tester.tap(_trigger);
      await tester.pump();
      await tester.pump();
      await tester.pump();

      expect(controller.isOpen, isTrue);
      expect(_rowsInSheet, findsOneWidget);
      expect(_overlayMenu, findsNothing);
    });

    testWidgets('pointer and drag: a single tap on a row runs its action and '
        'closes the sheet', (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      final pressed = <String>[];
      await tester.pumpWidget(_app(controller, pressed: pressed));
      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(find.byType(ModalLayout), findsOneWidget);
      await tester.tap(find.widgetWithText(MenuItemRow, 'Copy'));
      await tester.pumpAndSettle();

      expect(pressed, ['trigger', 'Copy']);
      expect(controller.isOpen, isFalse);
      expect(find.byType(ModalLayout), findsNothing);
    });

    testWidgets('closing the controller from code closes the sheet', (
      tester,
    ) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(controller));
      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(find.byType(ModalLayout), findsOneWidget);
      controller.close();
      await tester.pumpAndSettle();

      expect(find.byType(ModalLayout), findsNothing);
    });

    testWidgets('removing the menu while its sheet is up closes the sheet', (
      tester,
    ) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(controller));
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsOneWidget);

      await tester.pumpWidget(_app(controller, hasMenu: false));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(ModalLayout), findsNothing);
    });

    testWidgets('a row follows the items the parent passes while the sheet is '
        'up', (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      List<StratumMenuItem> items({required bool value}) => [
        StratumMenuItem.checkbox(
          label: 'Bold',
          value: value,
          onChanged: (_) {},
        ),
      ];
      final live = ValueNotifier(items(value: false));
      addTearDown(live.dispose);
      await tester.pumpWidget(_app(controller, liveItems: live));
      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      live.value = items(value: true);
      await tester.pumpAndSettle();

      final row = tester.widget<MenuItemRow>(
        find.widgetWithText(MenuItemRow, 'Bold'),
      );
      expect((row.item as StratumMenuItemCheckbox).value, isTrue);
    });

    testWidgets('a row that removes the menu closes the sheet with no error', (
      tester,
    ) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      final isVisible = ValueNotifier(true);
      addTearDown(isVisible.dispose);
      final live = ValueNotifier<List<StratumMenuItem>>([
        StratumMenuItem.action(
          label: 'Remove',
          onPressed: () => isVisible.value = false,
        ),
      ]);
      addTearDown(live.dispose);
      await tester.pumpWidget(
        _app(controller, liveItems: live, isVisible: isVisible),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(MenuItemRow, 'Remove'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(ModalLayout), findsNothing);
    });

    testWidgets('opening and closing in one handler leaves no sheet, and a '
        'later opening still works', (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(controller));

      controller
        ..open()
        ..close();
      await tester.pumpAndSettle();

      expect(find.byType(ModalLayout), findsNothing);

      controller.open();
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsOneWidget);
      controller.close();
      await tester.pumpAndSettle();

      expect(find.byType(ModalLayout), findsNothing);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('removing the menu right after opening leaves no sheet', (
      tester,
    ) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      final isVisible = ValueNotifier(true);
      addTearDown(isVisible.dispose);
      await tester.pumpWidget(_app(controller, isVisible: isVisible));

      controller.open();
      isVisible.value = false;
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(ModalLayout), findsNothing);
    });

    testWidgets('a controller swapped in already open shows the sheet', (
      tester,
    ) async {
      _phone(tester);
      final first = StratumOverlayController();
      final second = StratumOverlayController();
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      await tester.pumpWidget(_app(first));
      second.open();

      await tester.pumpWidget(_app(second));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(ModalLayout), findsOneWidget);
    });

    testWidgets('a long list in the sheet builds only the rows near its '
        'viewport', (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      final live = ValueNotifier<List<StratumMenuItem>>([
        for (var i = 0; i < 300; i++) StratumMenuItem.action(label: 'Row $i'),
      ]);
      addTearDown(live.dispose);
      await tester.pumpWidget(
        _app(controller, liveItems: live, fitsWidestRow: true),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(find.byType(MenuItemRow), findsWidgets);
      expect(find.byType(MenuItemRow).evaluate().length, lessThan(60));
    });

    for (final (name, menuStyle, isLazy) in <(String, StratumMenuStyle?, bool)>[
      ('a bottom sheet', null, false),
      ('a floating sheet', StratumMenuStyle.floating, false),
      ('a bottom sheet of a lazy list', null, true),
      ('a floating sheet of a lazy list', StratumMenuStyle.floating, true),
    ]) {
      testWidgets('$name gives rows the sheet body width whatever '
          'customWidth is', (tester) async {
        _phone(tester);
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _app(
            controller,
            menuStyle: menuStyle,
            customWidth: 120,
            fitsWidestRow: isLazy,
          ),
        );

        await tester.tap(_trigger);
        await tester.pumpAndSettle();

        final row = find.widgetWithText(MenuItemRow, 'Copy');
        final sheet = find.byType(ModalLayout);
        final reach = focusBorderOutsideReach(tester.element(sheet));
        final margin = menuStyle == StratumMenuStyle.floating ? 8 : 0;
        expect(
          tester.getSize(row).width,
          tester.getSize(sheet).width - 2 * margin - 2 * reach,
        );
      });
    }

    for (final (name, dismiss)
        in <(String, Future<void> Function(WidgetTester))>[
          (
            'pointer and drag: a scrim tap',
            (tester) => tester.tapAt(const Offset(195, 20)),
          ),
          (
            'keyboard and focus: the system back',
            (tester) => tester.binding.handlePopRoute(),
          ),
          (
            'keyboard and focus: Esc',
            (tester) => tester.sendKeyEvent(LogicalKeyboardKey.escape),
          ),
          (
            'pointer and drag: a drag down',
            (tester) => tester.flingFrom(
              tester.getTopLeft(find.byType(ModalLayout)) +
                  const Offset(195, 12),
              const Offset(0, 600),
              3000,
            ),
          ),
          (
            'pointer and drag: the handle',
            (tester) async {
              final semantics = tester.ensureSemantics();
              final handle = tester.getSemantics(
                find.byWidgetPredicate(
                  (widget) =>
                      widget is ContainerLayout &&
                      widget.semantics?.label == 'Dismiss',
                ),
              );
              tester.semantics.performAction(
                find.semantics.byPredicate((node) => node.id == handle.id),
                SemanticsAction.tap,
              );
              semantics.dispose();
            },
          ),
        ]) {
      testWidgets('$name closes the sheet with no change '
          'and returns focus to the trigger', (tester) async {
        _phone(tester);
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        final pressed = <String>[];
        await tester.pumpWidget(_app(controller, pressed: pressed));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        controller.open();
        await tester.pumpAndSettle();
        expect(find.byType(ModalLayout), findsOneWidget);

        await dismiss(tester);
        await tester.pumpAndSettle();

        expect(find.byType(ModalLayout), findsNothing);
        expect(controller.isOpen, isFalse);
        expect(pressed, isEmpty);
        final focused = FocusManager.instance.primaryFocus?.context;
        expect(focused, isNotNull);
        expect(
          find.descendant(
            of: _trigger,
            matching: find.byWidget(focused!.widget),
          ),
          findsWidgets,
        );
      });
    }

    testWidgets('pointer and drag: a sheet opened by a tap and closed by a '
        'scrim tap returns focus to the trigger', (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(controller));
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsOneWidget);

      await tester.tapAt(const Offset(195, 20));
      await tester.pumpAndSettle();

      expect(find.byType(ModalLayout), findsNothing);
      final focused = FocusManager.instance.primaryFocus?.context;
      expect(focused, isNotNull);
      expect(
        find.descendant(of: _trigger, matching: find.byWidget(focused!.widget)),
        findsWidgets,
      );
    });

    testWidgets('the system back closes only the sheet and keeps the page '
        'below the menu', (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(controller, hasPageBelow: true));
      await tester.pumpAndSettle();
      controller.open();
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(ModalLayout), findsNothing);
      expect(_trigger, findsOneWidget);
      expect(find.byKey(_belowKey, skipOffstage: false), findsOneWidget);
    });

    testWidgets('Esc in a list opened from inside a popover closes only the '
        'list', (tester) async {
      _phone(tester);
      final popover = StratumOverlayController();
      final menu = StratumOverlayController();
      addTearDown(popover.dispose);
      addTearDown(menu.dispose);
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          builder: (context, child) => StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: child!,
            ),
          ),
          home: Align(
            alignment: Alignment.topLeft,
            child: StratumPopoverContainer(
              triggerLabel: 'Filters',
              controller: popover,
              popover: StratumPopover(
                content: StratumPopupMenu(
                  triggerLabel: 'Edit',
                  controller: menu,
                  items: const [StratumMenuItem.action(label: 'Copy')],
                  child: StratumInkWell(
                    key: _triggerKey,
                    onTap: () {},
                    child: const SizedBox.square(dimension: 48),
                  ),
                ),
              ),
              child: const SizedBox.square(dimension: 48),
            ),
          ),
        ),
      );
      popover.open();
      await tester.pumpAndSettle();
      menu.open();
      await tester.pumpAndSettle();
      expect(find.byType(ModalLayout), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.byType(ModalLayout), findsNothing);
      expect(menu.isOpen, isFalse);
      expect(popover.isOpen, isTrue);
      expect(_trigger, findsOneWidget);
    });

    testWidgets('showMenuSheet with an empty semanticsLabel asserts in debug '
        'builds', (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(controller));

      expect(
        () => showMenuSheet(
          tester.element(_trigger),
          semanticsLabel: '',
          builder: (_, _) => const SizedBox(),
        ),
        throwsAssertionNaming('showMenuSheet semanticsLabel'),
      );
    });

    testWidgets('screen reader: the open sheet reads as a route named by the '
        'trigger label', (tester) async {
      final semantics = tester.ensureSemantics();
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(controller));

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      final route = _findNode(tester, (node) {
        final flags = node.getSemanticsData().flagsCollection;
        return flags.scopesRoute && flags.namesRoute;
      });
      expect(route?.label, 'Edit');
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });

    testWidgets('screen reader: the list reads as a menu named by the trigger '
        'label, and each row keeps its menu item role and checked state', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(controller, liveItems: ValueNotifier(_kinds())),
      );

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      _readNode(tester, 'Edit', SemanticsRole.menu);
      final action = _readNode(tester, 'Copy', SemanticsRole.menuItem);
      expect(
        action.getSemanticsData().flagsCollection.isChecked,
        CheckedState.none,
      );
      final checkbox = _readNode(
        tester,
        'Core',
        SemanticsRole.menuItemCheckbox,
      );
      expect(
        checkbox.getSemanticsData().flagsCollection.isChecked,
        CheckedState.isTrue,
      );
      final radio = _readNode(tester, 'Newest', SemanticsRole.menuItemRadio);
      expect(
        radio.getSemanticsData().flagsCollection.isChecked,
        CheckedState.isFalse,
      );
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });

    testWidgets('screen reader: the trigger reads expanded while the sheet is '
        'open and collapsed after it closes', (tester) async {
      final semantics = tester.ensureSemantics();
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(controller));
      // The open sheet hides the trigger from the tree, so the open state
      // reads from the widget that feeds the trigger's node.
      bool? triggerExpanded() => tester
          .widget<TriggerSemantics>(find.byType(TriggerSemantics))
          .isExpanded;
      Tristate readExpanded() => tester
          .getSemantics(_trigger)
          .getSemanticsData()
          .flagsCollection
          .isExpanded;
      expect(triggerExpanded(), isFalse);
      expect(readExpanded(), Tristate.isFalse);

      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      expect(triggerExpanded(), isTrue);

      controller.close();
      await tester.pumpAndSettle();
      expect(triggerExpanded(), isFalse);
      expect(readExpanded(), Tristate.isFalse);
      semantics.dispose();
    });

    testWidgets('a sheet closed before its rows build, with a motion that '
        'enters at once and leaves slowly, ends with no error', (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      final light = defaultThemeSet.light;
      final themes = StratumThemeSet(
        light: light.copyWith(
          animation: light.animation.copyWith(
            normal: const AnimationStyle(
              duration: Duration.zero,
              reverseDuration: Duration(milliseconds: 200),
            ),
          ),
        ),
      );
      await tester.pumpWidget(_app(controller, themes: themes));

      controller
        ..open()
        ..close();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(ModalLayout), findsNothing);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('a disabled trigger opens nothing', (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(controller, disabled: true));

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(find.byType(ModalLayout), findsNothing);
      expect(_overlayMenu, findsNothing);
    });

    testWidgets('resizing to a tablet window keeps the sheet, and closing it '
        'opens nothing else', (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(controller));
      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      _view(tester, const Size(800, 600));
      await tester.pumpAndSettle();

      expect(find.byType(ModalLayout), findsOneWidget);
      expect(_overlayMenu, findsNothing);

      controller.close();
      await tester.pumpAndSettle();

      expect(find.byType(ModalLayout), findsNothing);
      expect(_overlayMenu, findsNothing);
      expect(controller.isOpen, isFalse);
    });

    testWidgets('narrowing to a phone window keeps the anchored menu, and '
        'closing it opens no sheet', (tester) async {
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(controller));
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
      expect(_overlayMenu, findsOneWidget);

      _phone(tester);
      await tester.pumpAndSettle();

      expect(_overlayMenu, findsOneWidget);
      expect(find.byType(ModalLayout), findsNothing);

      controller.close();
      await tester.pumpAndSettle();

      expect(_overlayMenu, findsNothing);
      expect(find.byType(ModalLayout), findsNothing);
      expect(controller.isOpen, isFalse);

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(find.byType(ModalLayout), findsOneWidget);
      expect(_overlayMenu, findsNothing);
    });

    testWidgets('a landscape phone window opens a bottom sheet', (
      tester,
    ) async {
      _view(tester, const Size(844, 390));
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(controller));

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(_openedType(tester), ModalLayoutStyle.bottomSheet);
      expect(_overlayMenu, findsNothing);
    });

    testWidgets('a menu given the mobile window size on a tablet window '
        'opens a bottom sheet', (tester) async {
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(controller, givenWindowSize: WindowSize.mobile),
      );

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(_openedType(tester), ModalLayoutStyle.bottomSheet);
      expect(_overlayMenu, findsNothing);
    });
  });

  group('PopupMenu sheet fill', () {
    for (final (mode, set) in [
      (ThemeMode.light, defaultThemeSet.light),
      (ThemeMode.dark, defaultThemeSet.dark!),
    ]) {
      for (final menuStyle in StratumMenuStyle.values) {
        testWidgets('a ${menuStyle.name} menu sheet fills with the popover '
            'background in ${mode.name}', (tester) async {
          _phone(tester);
          final controller = StratumOverlayController();
          addTearDown(controller.dispose);
          await tester.pumpWidget(
            _app(controller, menuStyle: menuStyle, themeMode: mode),
          );

          await tester.tap(_trigger);
          await tester.pumpAndSettle();

          expect(_sheetFill(tester), set.color.background.control.popover);
        });
      }
    }
  });

  group('PopupMenu sheet one fill', () {
    for (final (name, themeMode, highContrast, set) in [
      (
        'dark',
        ThemeMode.dark,
        StratumHighContrastMode.off,
        defaultThemeSet.dark!,
      ),
      (
        'high contrast dark',
        ThemeMode.dark,
        StratumHighContrastMode.on,
        defaultThemeSet.highContrastDark!,
      ),
      (
        'high contrast light',
        ThemeMode.light,
        StratumHighContrastMode.on,
        defaultThemeSet.highContrastLight!,
      ),
    ]) {
      testWidgets('the title row, a pushed page header, and the sheet show '
          'one fill that keeps their contrast in $name', (tester) async {
        _phone(tester);
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _app(
            controller,
            sheetTitle: 'Settings',
            themeMode: themeMode,
            highContrast: highContrast,
            liveItems: ValueNotifier(const [
              StratumMenuItem.action(
                label: 'Speed',
                submenu: [StratumMenuItem.action(label: 'Normal')],
              ),
            ]),
          ),
        );
        await tester.tap(_trigger);
        await tester.pumpAndSettle();

        final fill = set.color.background.control.popover;
        final title = find.descendant(
          of: find.byType(ModalLayout),
          matching: find.byType(StratumText),
        );
        final titleRow = find.ancestor(
          of: title.first,
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is ContainerLayout && widget.style?.minHeight == 64,
          ),
        );
        expect(_sheetFill(tester), fill);
        expect(
          tester.widget<ContainerLayout>(titleRow).style!.backgroundColor,
          fill,
        );
        expect(
          _contrast(
            tester.widget<StratumText>(title.first).style!.color!,
            fill,
          ),
          greaterThanOrEqualTo(4.5),
        );

        await tester.tap(find.text('Speed'));
        await tester.pumpAndSettle();

        final bar = find.byType(StratumTitleTopNavigation);
        final barBox = find
            .descendant(of: bar, matching: find.byType(ContainerLayout))
            .first;
        expect(
          tester.widget<ContainerLayout>(barBox).style!.backgroundColor,
          fill,
        );
        final heading = find.descendant(of: bar, matching: find.text('Speed'));
        expect(
          _contrast(
            tester.renderObject<RenderParagraph>(heading).text.style!.color!,
            fill,
          ),
          greaterThanOrEqualTo(4.5),
        );
        final back = find.descendant(
          of: find.byType(StratumBackButton),
          matching: find.byType(Icon),
        );
        expect(
          _contrast(IconTheme.of(tester.element(back)).color!, fill),
          greaterThanOrEqualTo(3),
        );
      });
    }
  });

  group('PopupMenu sheet theme mode', () {
    final dark = defaultThemeSet.dark!.color.background.control.popover;
    final light = defaultThemeSet.light.color.background.control.popover;

    testWidgets('a menu given the dark mode draws its sheet dark in a light '
        'app', (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(controller, menuThemeMode: ThemeMode.dark));

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(_sheetFill(tester), dark);
    });

    testWidgets('a menu below a component given the dark mode draws its sheet '
        'dark in a light app', (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(controller, ancestorThemeMode: ThemeMode.dark),
      );

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(_sheetFill(tester), dark);
    });

    testWidgets('a menu given no mode draws its sheet in the app mode', (
      tester,
    ) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(controller));

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(_sheetFill(tester), light);
    });
  });

  group('PopupMenu sheet title', () {
    Finder titleIn(String text) => find.descendant(
      of: find.byType(ModalLayout),
      matching: find.text(text),
    );

    Finder titles() => find.descendant(
      of: find.byType(ModalLayout),
      matching: find.byType(StratumText),
    );

    /// How many heading nodes the open semantics tree holds.
    int headings() => find.semantics
        .byPredicate((node) => node.getSemanticsData().flagsCollection.isHeader)
        .evaluate()
        .length;

    Future<void> open(
      WidgetTester tester, {
      String? sheetTitle,
      double textScale = 1,
    }) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(controller, sheetTitle: sheetTitle, textScale: textScale),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();
    }

    testWidgets('a menu with a sheetTitle shows it above the rows', (
      tester,
    ) async {
      await open(tester, sheetTitle: 'Sort by');

      expect(titleIn('Sort by'), findsOneWidget);
      expect(
        tester.getBottomLeft(titleIn('Sort by')).dy,
        lessThan(tester.getTopLeft(find.byType(MenuItemRow).first).dy),
      );
    });

    testWidgets('screen reader: the sheet title reads as a heading', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await open(tester, sheetTitle: 'Sort by');

      final heading = find.semantics.byPredicate(
        (node) => node.getSemanticsData().flagsCollection.isHeader,
      );
      expect(heading.evaluate().single.label, 'Sort by');
      semantics.dispose();
    });

    for (final (name, title) in <(String, String?)>[
      ('no sheetTitle', null),
      ('an empty sheetTitle', ''),
    ]) {
      testWidgets('a menu with $name shows no title above the rows', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await open(tester, sheetTitle: title);

        expect(titles(), findsNothing);
        expect(headings(), 0);
        semantics.dispose();
      });
    }

    testWidgets('a long title wraps at twice the text size with no overflow', (
      tester,
    ) async {
      const long = 'Sort the list of every saved report by its date';
      await open(tester, sheetTitle: long, textScale: 2);

      expect(tester.takeException(), isNull);
      expect(tester.getSize(titleIn(long)).height, greaterThan(2 * 18 * 2));
      expect(
        tester.getBottomLeft(titleIn(long)).dy,
        lessThan(tester.getTopLeft(find.byType(MenuItemRow).first).dy),
      );
    });
  });

  group('PopupMenu sheet title row', () {
    Finder title() => find.descendant(
      of: find.byType(ModalLayout),
      matching: find.byType(StratumText),
    );

    /// The 40 x 4 handle pill of the open sheet.
    Finder pill() => find.byWidgetPredicate(
      (widget) =>
          widget is ContainerLayout &&
          widget.style?.width == 40 &&
          widget.style?.height == 4,
    );

    /// The top slot's row: the box that holds the title.
    Finder row() => find.ancestor(
      of: title(),
      matching: find.byWidgetPredicate(
        (widget) => widget is ContainerLayout && widget.style?.minHeight == 64,
      ),
    );

    for (final menuStyle in StratumMenuStyle.values) {
      testWidgets('a ${menuStyle.name} sheet draws a 64 high title row padded '
          '12 at the top and 20 at the sides, with the title centred below '
          'the padding, in the sheet fill', (tester) async {
        _phone(tester);
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _app(controller, menuStyle: menuStyle, sheetTitle: 'Sort by'),
        );
        await tester.tap(_trigger);
        await tester.pumpAndSettle();

        final box = tester.getRect(row());
        final text = tester.getRect(title());
        final theme = StratumTheme.of(tester.element(title()));
        expect(box.height, 64);
        expect(text.center.dy, closeTo(box.top + 12 + (64 - 12) / 2, 0.5));
        expect(text.left - box.left, theme.space.lg);
        expect(
          tester.widget<ContainerLayout>(row()).style!.backgroundColor,
          theme.color.background.control.popover,
        );
        expect(
          tester.widget<StratumText>(title()).style!.fontSize,
          StratumTextStyle.header.s20.build(tester.element(title())).fontSize,
        );
        // The handle line is the pill's center; the row starts 4 px below it.
        expect(box.top - tester.getRect(pill()).center.dy, theme.space.xs4);
        final first = tester.getRect(find.byType(MenuItemRow).first);
        expect(
          first.top - box.bottom,
          focusBorderOutsideReach(tester.element(title())),
        );
      });
    }

    testWidgets('a long title at twice the text size grows the row and '
        'wraps with no overflow', (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          controller,
          sheetTitle: 'Sort the list of every saved report by its date',
          textScale: 2,
        ),
      );
      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(tester.getSize(row()).height, greaterThan(64));
      expect(
        tester.getRect(title()).bottom,
        lessThanOrEqualTo(tester.getRect(row()).bottom),
      );
    });
  });

  group('PopupMenu sheet row size', () {
    for (final (name, menuStyle) in <(String, StratumMenuStyle)>[
      ('floating sheet', StratumMenuStyle.floating),
      ('bottom sheet', StratumMenuStyle.bottomSheet),
    ]) {
      testWidgets('a small menu opened as a $name draws large rows', (
        tester,
      ) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        _phone(tester);
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _app(controller, menuStyle: menuStyle, size: WidgetSize.small),
        );

        await tester.tap(_trigger);
        await tester.pumpAndSettle();

        final sizes = tester
            .widgetList<MenuItemRow>(find.byType(MenuItemRow))
            .map((row) => row.size);
        expect(sizes, isNotEmpty);
        expect(sizes, everyElement(WidgetSize.large));
      });
    }

    testWidgets('a small menu opened as a box keeps small rows', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      _view(tester, const Size(1024, 768));
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(controller, size: WidgetSize.small));

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      final sizes = tester
          .widgetList<MenuItemRow>(find.byType(MenuItemRow))
          .map((row) => row.size);
      expect(sizes, isNotEmpty);
      expect(sizes, everyElement(WidgetSize.small));
    });
  });

  group('PopupMenu sheet body padding', () {
    for (final (type, menuStyle, edge) in <(String, StratumMenuStyle, double)>[
      ('floating sheet', StratumMenuStyle.floating, 8),
      ('bottom sheet', StratumMenuStyle.bottomSheet, 0),
    ]) {
      testWidgets('a $type insets its rows from the surface by the body '
          'padding', (tester) async {
        _phone(tester);
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(_app(controller, menuStyle: menuStyle));
        await tester.tap(_trigger);
        await tester.pumpAndSettle();

        final theme = StratumTheme.of(tester.element(_rowsInSheet));
        final layout = tester.getRect(find.byType(ModalLayout));
        final surface = Rect.fromLTRB(
          layout.left + edge,
          layout.top + edge,
          layout.right - edge,
          layout.bottom - edge,
        );
        final first = tester.getRect(find.byType(MenuItemRow).first);
        final last = tester.getRect(find.byType(MenuItemRow).last);
        final isFloating = menuStyle == StratumMenuStyle.floating;
        // The 4 px of the design, lifted to the focus ring's reach so the
        // ring of a row at the edge stays whole.
        final side = focusBorderOutsideReach(tester.element(_rowsInSheet));
        final bottomPadding = isFloating ? theme.space.xl2 : side;
        expect(first.left - surface.left, side);
        expect(surface.right - first.right, side);
        expect(
          first.top - surface.top,
          theme.space.lg + theme.space.xs4 + side,
        );
        expect(surface.bottom - last.bottom, bottomPadding);
      });
    }
  });

  group('PopupMenu sheet list media padding', () {
    testWidgets('a built list in a sheet pads its rows by the system insets '
        'its surface leaves to its content', (tester) async {
      final node = FocusScopeNode();
      addTearDown(node.dispose);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: child!,
          ),
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(padding: const EdgeInsets.only(top: 12, bottom: 40)),
              child: Align(
                alignment: Alignment.topLeft,
                child: MenuList(
                  items: const [
                    StratumMenuItem.action(label: 'Copy'),
                    StratumMenuItem.action(label: 'Paste'),
                  ],
                  size: WidgetSize.medium,
                  scopeNode: node,
                  semanticLabel: 'Edit',
                  onClose: () {},
                  isBare: true,
                  isInSheet: true,
                ),
              ),
            ),
          ),
        ),
      );

      final list = tester.getRect(find.byType(MenuList));

      expect(tester.getRect(_rowNamed('Copy')).top - list.top, 12);
      expect(list.bottom - tester.getRect(_rowNamed('Paste')).bottom, 40);
    });
  });

  group('PopupMenu sheet more page body padding', () {
    for (final (type, menuStyle, edge) in <(String, StratumMenuStyle, double)>[
      ('floating sheet', StratumMenuStyle.floating, 8),
      ('bottom sheet', StratumMenuStyle.bottomSheet, 0),
    ]) {
      testWidgets('a $type insets the content of a more button page from the '
          'surface by the body padding', (tester) async {
        _phone(tester);
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        const content = Key('more-content');
        final live = ValueNotifier<List<StratumMenuItem>>([
          const StratumMenuItem.action(
            label: 'Item',
            morePopover: SizedBox(key: content, height: 40),
            moreButtonLabel: 'More about Item',
          ),
        ]);
        addTearDown(live.dispose);
        await tester.pumpWidget(
          ModalPageHeaderScope(
            builder: buildModalPageHeader,
            child: _app(controller, menuStyle: menuStyle, liveItems: live),
          ),
        );
        await tester.tap(_trigger);
        await tester.pumpAndSettle();
        await tester.tap(find.byType(MenuMoreButton));
        await tester.pumpAndSettle();

        final theme = StratumTheme.of(tester.element(find.byKey(content)));
        final layout = tester.getRect(find.byType(ModalLayout));
        final surface = Rect.fromLTRB(
          layout.left + edge,
          layout.top + edge,
          layout.right - edge,
          layout.bottom - edge,
        );
        final shown = tester.getRect(find.byKey(content));
        final isFloating = menuStyle == StratumMenuStyle.floating;
        final side = focusBorderOutsideReach(
          tester.element(find.byKey(content)),
        );
        final bottomPadding = isFloating ? theme.space.xl2 : side;
        expect(shown.left - surface.left, side);
        expect(surface.right - shown.right, side);
        expect(surface.bottom - shown.bottom, bottomPadding);
      });
    }
  });

  group('PopupMenu sheet accessibility gate', () {
    List<StratumMenuItem> rows() => [
      const StratumMenuItem.action(label: 'Cut', disabled: true),
      const StratumMenuItem.action(label: 'Copy'),
      StratumMenuItem.checkbox(label: 'Core', value: true, onChanged: (_) {}),
      StratumMenuItem.radio(label: 'Newest', value: false, onChanged: (_) {}),
      const StratumMenuItem.action(
        label: 'Delete',
        lead: StratumIconContent.icon(PhosphorIconsRegular.trash),
        isDestructive: true,
      ),
    ];

    Future<StratumOverlayController> open(
      WidgetTester tester, {
      List<StratumMenuItem>? items,
      ThemeMode themeMode = ThemeMode.light,
      StratumHighContrastMode highContrast = StratumHighContrastMode.system,
      double textScale = 1,
      bool byKeyboard = false,
      bool hasAfter = false,
      bool underCursorSentinel = false,
    }) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      final live = ValueNotifier<List<StratumMenuItem>>(items ?? rows());
      addTearDown(live.dispose);
      final app = _app(
        controller,
        liveItems: live,
        themeMode: themeMode,
        highContrast: highContrast,
        textScale: textScale,
        hasAfter: hasAfter,
      );
      await tester.pumpWidget(
        underCursorSentinel ? withCursorSentinel(app) : app,
      );
      if (byKeyboard) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      } else {
        await tester.tap(_trigger);
      }
      await tester.pumpAndSettle();
      return controller;
    }

    testWidgets('screen reader: the scroll area of a built list reads one '
        'child for each row', (tester) async {
      final semantics = tester.ensureSemantics();
      await open(tester);

      final area = _findNode(
        tester,
        (node) => node.getSemanticsData().scrollChildCount != null,
      );

      expect(area, isNotNull);
      expect(area!.getSemanticsData().scrollChildCount, rows().length);
      semantics.dispose();
    });

    Finder row(String label) => find.widgetWithText(MenuItemRow, label);

    /// The color of the focus ring the row paints.
    Color ring(WidgetTester tester, String label) {
      late Color color;
      expect(
        tester.renderObject(
          find
              .descendant(
                of: row(label),
                matching: find.byType(StratumFocusBorder),
              )
              .first,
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

    testWidgets('contrast and labels: the open sheet passes the text contrast '
        'and labeled tap target guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester);

      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('keyboard and focus: opening by the keyboard focuses the first '
        'enabled row, and only that row draws the focus ring', (tester) async {
      await open(tester, byKeyboard: true);

      expect(_hasFocusIn(row('Copy')), isTrue);
      expect(ring(tester, 'Copy'), isNot(isSameColorAs(ring(tester, 'Core'))));
    });

    for (final (name, isBackward) in [('Tab', false), ('Shift+Tab', true)]) {
      testWidgets('keyboard and focus: $name on the focused drag handle moves '
          'focus into the list and keeps the sheet open', (tester) async {
        final controller = await open(tester, byKeyboard: true, hasAfter: true);
        final handle = _handleNode(tester)..requestFocus();
        await tester.pump();
        expect(handle.hasPrimaryFocus, isTrue);

        await _pressTab(tester, isBackward: isBackward);
        await tester.pumpAndSettle();

        expect(find.byType(ModalLayout), findsOneWidget);
        expect(controller.isOpen, isTrue);
        expect(_hasFocusIn(_rowsInSheet), isTrue);
        expect(_hasFocusIn(find.byKey(_afterKey)), isFalse);
      });
    }

    for (final (name, mode, contrast) in [
      ('light', ThemeMode.light, StratumHighContrastMode.off),
      ('dark', ThemeMode.dark, StratumHighContrastMode.off),
      ('high contrast light', ThemeMode.light, StratumHighContrastMode.on),
      ('high contrast dark', ThemeMode.dark, StratumHighContrastMode.on),
    ]) {
      testWidgets('contrast in every theme: the open sheet passes the text '
          'contrast guideline in the $name theme', (tester) async {
        final handle = tester.ensureSemantics();
        await open(tester, themeMode: mode, highContrast: contrast);

        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }

    testWidgets('text scale: at twice the text size the sheet shows no '
        'overflow and its body scrolls to the last row', (tester) async {
      await open(
        tester,
        textScale: 2,
        items: [
          for (var i = 0; i < 30; i++) StratumMenuItem.action(label: 'Row $i'),
        ],
      );

      expect(tester.takeException(), isNull);
      final last = find.text('Row 29').hitTestable();
      expect(last, findsNothing);
      await tester.ensureVisible(find.text('Row 29'));
      await tester.pumpAndSettle();
      expect(last, findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    for (final (platform, guideline) in [
      (TargetPlatform.iOS, iOSTapTargetGuideline),
      (TargetPlatform.android, androidTapTargetGuideline),
    ]) {
      testWidgets('target size: every row of the sheet meets the '
          '${platform.name} tap target guideline', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final handle = tester.ensureSemantics();
        await open(tester);

        await expectLater(tester, meetsGuideline(guideline));
        handle.dispose();
      });
    }

    testWidgets('color-only meaning: a destructive row keeps its verb label '
        'and icon, and a checkbox and a radio row keep their control, under '
        'high contrast', (tester) async {
      await open(tester, highContrast: StratumHighContrastMode.on);

      expect(find.text('Delete'), findsOneWidget);
      expect(
        find.descendant(
          of: row('Delete'),
          matching: find.byIcon(PhosphorIconsRegular.trash),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: row('Core'),
          matching: find.byType(StratumCheckbox),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: row('Newest'),
          matching: find.byType(StratumRadio<bool>),
        ),
        findsOneWidget,
      );
    });

    testWidgets('mouse cursor: an enabled row of the sheet shows the cursor a '
        'plain tap surface shows, a disabled row none of its own', (
      tester,
    ) async {
      final plain = await plainInkWellCursor(tester, themedHost);
      await open(tester, underCursorSentinel: true);

      expect(await cursorAt(tester, tester.getCenter(row('Copy'))), plain);
      expect(
        await cursorAt(tester, tester.getCenter(row('Cut'))),
        sentinelCursor,
      );
    });

    for (final (source, isApp, isPlatform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final isReduced = isApp || isPlatform;
      testWidgets('reduced motion: with $source reduced motion one frame '
          'after the tap the sheet ${isReduced ? 'shows' : 'still moves to'} '
          'its settled place', (tester) async {
        if (isPlatform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        _phone(tester);
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(_app(controller, reducedMotion: isApp));
        await tester.tap(_trigger);
        await tester.pumpAndSettle();
        final target = tester.getRect(find.byType(ModalLayout));
        controller.close();
        await tester.pumpAndSettle();

        await tester.tap(_trigger);
        await tester.pump();
        if (isReduced) expect(_rowsInSheet, findsOneWidget);
        final settled = rectMoreOrLessEquals(target);
        expect(
          tester.getRect(find.byType(ModalLayout)),
          isReduced ? settled : isNot(settled),
        );
      });
    }
  });

  group('PopupMenu below the tablet window size with nested rows', () {
    const submenuRow = StratumMenuItem.action(
      label: 'Share',
      submenu: [StratumMenuItem.action(label: 'Email')],
    );
    for (final (name, rows) in <(String, List<StratumMenuItem>)>[
      ('a submenu row', [submenuRow]),
      (
        'a more-button row',
        [
          const StratumMenuItem.action(
            label: 'Share',
            morePopover: SizedBox(),
            moreButtonLabel: 'More about Share',
          ),
        ],
      ),
      (
        'plain rows with one submenu row',
        [
          const StratumMenuItem.action(label: 'Copy'),
          submenuRow,
          const StratumMenuItem.action(label: 'Paste'),
        ],
      ),
    ]) {
      testWidgets('$name shows the menu in a sheet like any menu', (
        tester,
      ) async {
        _phone(tester);
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _app(controller, liveItems: ValueNotifier(rows)),
        );

        await tester.tap(_trigger);
        await tester.pumpAndSettle();

        expect(find.byType(ModalLayout), findsOneWidget);
        expect(_rowsInSheet, findsOneWidget);
        expect(_overlayMenu, findsNothing);
      });

      testWidgets('$name at the tablet window size keeps the menu anchored '
          'beside its trigger', (tester) async {
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _app(controller, liveItems: ValueNotifier(rows)),
        );

        await tester.tap(_trigger);
        await tester.pumpAndSettle();

        expect(_overlayMenu, findsOneWidget);
        expect(find.byType(ModalLayout), findsNothing);
      });
    }

    testWidgets('a floating menuStyle on plain rows with a submenu row shows '
        'a sheet', (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          controller,
          menuStyle: StratumMenuStyle.floating,
          liveItems: ValueNotifier(const [
            StratumMenuItem.action(label: 'Copy'),
            submenuRow,
          ]),
        ),
      );

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(_rowsInSheet, findsOneWidget);
      expect(_overlayMenu, findsNothing);
    });
  });

  group('PopupMenu at the tablet window size', () {
    testWidgets('the same menu shows anchored beside its trigger', (
      tester,
    ) async {
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(_app(controller));

      await tester.tap(_trigger);
      await tester.pumpAndSettle();

      expect(_overlayMenu, findsOneWidget);
      expect(find.byType(ModalLayout), findsNothing);
    });

    for (final menuStyle in StratumMenuStyle.values) {
      testWidgets('a ${menuStyle.name} menuStyle changes nothing: the menu '
          'still shows anchored beside its trigger', (tester) async {
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(_app(controller, menuStyle: menuStyle));

        await tester.tap(_trigger);
        await tester.pumpAndSettle();

        expect(_overlayMenu, findsOneWidget);
        expect(find.byType(ModalLayout), findsNothing);
      });
    }
  });

  group('MenuList bare', () {
    for (final isLazy in [false, true]) {
      testWidgets('${isLazy ? 'a lazy' : 'a'} list stretches to its parent '
          'with no surface of its own', (tester) async {
        final node = FocusScopeNode();
        addTearDown(node.dispose);
        late StratumTheme theme;
        await tester.pumpWidget(
          WidgetsApp(
            color: const Color(0xFF000000),
            pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
              settings: settings,
              pageBuilder: (context, _, _) => builder(context),
            ),
            builder: (context, child) => StratumThemeApplication(
              themes: defaultThemeSet,
              themeMode: ThemeMode.light,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: child!,
              ),
            ),
            home: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 200,
                height: 300,
                child: Builder(
                  builder: (context) {
                    theme = StratumTheme.of(context);
                    return MenuList(
                      items: const [
                        StratumMenuItem.action(label: 'Copy'),
                        StratumMenuItem.action(label: 'Paste'),
                      ],
                      size: WidgetSize.medium,
                      scopeNode: node,
                      semanticLabel: 'Edit',
                      onClose: () {},
                      isLazy: isLazy,
                      isBare: true,
                    );
                  },
                ),
              ),
            ),
          ),
        );

        expect(tester.getSize(find.byType(MenuList)).width, 200);
        expect(find.widgetWithText(MenuItemRow, 'Paste'), findsOneWidget);
        final drawsSurface = tester
            .widgetList<ContainerLayout>(find.byType(ContainerLayout))
            .any((box) => box.style?.dropShadow == theme.shadow.level3);
        expect(drawsSurface, isFalse);
      });
    }
  });

  group('MenuItemRow at a modal corner', () {
    const boundary = Key('boundary');
    const slotKey = Key('slot');
    const red = Color(0xFFFF0000);

    // A point on the diagonal 4.6 px in from a corner: inside the row's own
    // 12 px corner, outside the larger corner it bends to near the modal's.
    const probe = Offset(4.6, 4.6);

    /// [row] 12 px in from the top-left of a centered modal layout with 40 px
    /// corners.
    Widget inModal(Widget row, {double inset = 0}) => RepaintBoundary(
      key: boundary,
      child: themedHost(
        ModalLayout(
          style: ModalLayoutStyle.modal,
          showClose: false,
          scrollBody: false,
          borderRadius: BorderRadius.circular(40),
          customStyle: const ModalLayoutCustomStyle(
            surface: WidgetStyle(padding: EdgeInsets.all(12)),
          ),
          body: Align(
            alignment: AlignmentDirectional.topStart,
            child: Padding(
              padding: EdgeInsetsDirectional.only(start: inset, top: inset),
              child: SizedBox(width: 200, child: row),
            ),
          ),
        ),
      ),
    );

    MenuItemRow slotRow() => const MenuItemRow(
      item: StratumMenuItem.slot(
        child: SizedBox(
          key: slotKey,
          width: 100,
          height: 40,
          child: ColoredBox(color: red),
        ),
      ),
      size: WidgetSize.medium,
    );

    MenuItemRow actionRow() => const MenuItemRow(
      item: StratumMenuItem.action(label: 'Copy'),
      size: WidgetSize.medium,
      isHighlighted: true,
    );

    Future<Color> pixelAt(WidgetTester tester, Offset at) async {
      final pixels = await pixelsOf(tester, find.byKey(boundary));
      final i = (at.dy.floor() * pixels.width + at.dx.floor()) * 4;
      return Color.fromARGB(
        pixels.rgba[i + 3],
        pixels.rgba[i],
        pixels.rgba[i + 1],
        pixels.rgba[i + 2],
      );
    }

    testWidgets('a slot row clips its child to the bent corner at the '
        'sheet corner and to its own corner elsewhere', (tester) async {
      await tester.pumpWidget(inModal(slotRow()));
      await tester.pump();

      final child = tester.getTopLeft(find.byKey(slotKey));
      expect(await pixelAt(tester, child + const Offset(30, 20)), red);
      expect(await pixelAt(tester, child + probe), isNot(red));
      final topRight = tester.getTopRight(find.byKey(slotKey));
      expect(await pixelAt(tester, topRight + const Offset(-4.6, 4.6)), red);
    });

    testWidgets("a slot row clips its child at the clip's own place, a "
        'padding further in than the row it sits in', (tester) async {
      await tester.pumpWidget(inModal(slotRow()));
      await tester.pump();

      final clip = tester.renderObject<RenderClipRRect>(
        find.byType(BentClipRRect),
      );
      final surface = tester.getRect(
        find
            .descendant(
              of: find.byType(ModalLayout),
              matching: find.byWidgetPredicate(
                (widget) => widget is DecoratedBox,
              ),
            )
            .first,
      );
      final own = clip.borderRadius.resolve(TextDirection.ltr);
      final expected = bendCorners(
        own: own,
        part: tester
            .getRect(find.byType(BentClipRRect))
            .shift(-surface.topLeft),
        shape: ModalShape(
          corners: BorderRadius.circular(40),
          size: surface.size,
        ),
      );
      expect(expected.topLeft, isNot(own.topLeft));

      expect(BentRadius.of(clip)!.resolve(own), expected);
    });

    testWidgets('a highlighted row tints its bent corner at the sheet corner', (
      tester,
    ) async {
      await tester.pumpWidget(inModal(actionRow()));
      await tester.pump(const Duration(seconds: 1));

      final row = tester.getRect(find.byType(MenuItemRow));
      final outside = await pixelAt(tester, row.topLeft + probe);
      final inside = await pixelAt(tester, row.center);
      expect(outside, isNot(inside));
      final topRight = await pixelAt(
        tester,
        row.topRight + const Offset(-4.6, 4.6),
      );
      expect(topRight, inside);
    });

    testWidgets('a pressable slot row clips its child to the bent corner at '
        'the sheet corner', (tester) async {
      await tester.pumpWidget(
        inModal(
          MenuItemRow(
            item: StratumMenuItem.slot(
              onPressed: () {},
              semanticLabel: 'Pick',
              child: const SizedBox(
                key: slotKey,
                width: 100,
                height: 40,
                child: ColoredBox(color: red),
              ),
            ),
            size: WidgetSize.medium,
          ),
        ),
      );
      await tester.pump();

      final child = tester.getTopLeft(find.byKey(slotKey));
      expect(await pixelAt(tester, child + const Offset(30, 20)), red);
      expect(await pixelAt(tester, child + probe), isNot(red));
    });

    testWidgets('a highlighted row bends its focus ring at the sheet corner', (
      tester,
    ) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      // Away from the sheet edges the ring's corner arcs through the diagonal
      // 1 px in from the row's corner; at the sheet corner it bends out to
      // arc through the diagonal 6 px in.
      const near = Offset(1, 1);
      const far = Offset(6, 6);
      await tester.pumpWidget(inModal(actionRow(), inset: 100));
      await tester.pumpAndSettle();
      final away = tester.getRect(find.byType(MenuItemRow)).topLeft;
      final ring = await pixelAt(tester, away + near);

      await tester.pumpWidget(inModal(actionRow()));
      await tester.pumpAndSettle();
      final corner = tester.getRect(find.byType(MenuItemRow)).topLeft;
      expect(await pixelAt(tester, corner + near), isNot(ring));
      expect(await pixelAt(tester, corner + far), ring);
    });

    testWidgets('a slot row outside a modal clips to its own corner', (
      tester,
    ) async {
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundary,
          child: themedHost(
            Align(alignment: AlignmentDirectional.topStart, child: slotRow()),
          ),
        ),
      );
      await tester.pump();

      final child = tester.getTopLeft(find.byKey(slotKey));
      expect(await pixelAt(tester, child + probe), red);
      expect(find.byType(BentClipRRect), findsNothing);
    });
  });

  group('PopupMenu sheet under a nested navigator', () {
    for (final useRoot in [true, false]) {
      testWidgets('a sheet opened with useRootNavigator $useRoot takes focus '
          'on its first row and moves it by Down Arrow', (tester) async {
        _phone(tester);
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(_nestedApp(controller, useRoot: useRoot));
        await tester.pumpAndSettle();

        controller.open();
        await tester.pumpAndSettle();

        expect(find.byType(ModalLayout), findsOneWidget);
        expect(_hasFocusIn(_rowNamed('Copy')), isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();

        expect(_hasFocusIn(_rowNamed('Paste')), isTrue);
        expect(_hasFocusIn(find.byKey(_afterKey)), isFalse);
      });
    }
  });

  group('PopupMenu sheet Tab stops', () {
    for (final useRoot in [true, false]) {
      for (final isLazy in [false, true]) {
        final host =
            'a ${isLazy ? 'lazy' : 'built'} list in a sheet opened '
            'with useRootNavigator $useRoot';

        Future<(StratumOverlayController, List<String>)> open(
          WidgetTester tester, {
          List<StratumMenuItem>? items,
        }) async {
          _phone(tester);
          final controller = StratumOverlayController();
          addTearDown(controller.dispose);
          final pressed = <String>[];
          await tester.pumpWidget(
            _nestedApp(
              controller,
              useRoot: useRoot,
              isLazy: isLazy,
              items: items,
              pressed: pressed,
            ),
          );
          await tester.pumpAndSettle();
          controller.open();
          await tester.pumpAndSettle();
          expect(find.byType(ModalLayout), findsOneWidget);
          return (controller, pressed);
        }

        testWidgets('keyboard and focus: Tab from a row moves to the drag '
            'handle and the sheet stays open, with $host', (tester) async {
          final (controller, pressed) = await open(tester);

          await _pressTab(tester);
          await tester.pumpAndSettle();

          expect(find.byType(ModalLayout), findsOneWidget);
          expect(controller.isOpen, isTrue);
          expect(_handleNode(tester).hasPrimaryFocus, isTrue);
          expect(pressed, isEmpty);
        });

        testWidgets('keyboard and focus: Shift+Tab from a row moves to the '
            'drag handle and the sheet stays open, with $host', (tester) async {
          final (controller, pressed) = await open(tester);

          await _pressTab(tester, isBackward: true);
          await tester.pumpAndSettle();

          expect(find.byType(ModalLayout), findsOneWidget);
          expect(controller.isOpen, isTrue);
          expect(_handleNode(tester).hasPrimaryFocus, isTrue);
          expect(pressed, isEmpty);
        });

        testWidgets('keyboard and focus: Tab from the last stop wraps to the '
            'list and never reaches the page behind, with $host', (
          tester,
        ) async {
          await open(tester);

          await _pressTab(tester);
          await _pressTab(tester);
          await tester.pumpAndSettle();

          expect(_hasFocusIn(_rowsInSheet), isTrue);
          expect(_hasFocusIn(find.byKey(_afterKey)), isFalse);
        });

        testWidgets('keyboard and focus: Shift+Tab from the handle lands on '
            'the row that last held focus, with $host', (tester) async {
          await open(tester);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pump();
          expect(_hasFocusIn(_rowNamed('Cut')), isTrue);

          await _pressTab(tester);
          await _pressTab(tester, isBackward: true);
          await tester.pumpAndSettle();

          expect(_hasFocusIn(_rowNamed('Cut')), isTrue);
        });

        testWidgets('keyboard and focus: a list scope that takes focus with no '
            'row held moves it to the first enabled row, with $host', (
          tester,
        ) async {
          await open(
            tester,
            items: const [
              StratumMenuItem.action(label: 'Cut', disabled: true),
              StratumMenuItem.action(label: 'Copy', disabled: true),
              StratumMenuItem.action(label: 'Paste'),
              StratumMenuItem.action(label: 'Delete'),
            ],
          );

          FocusManager.instance.primaryFocus!.unfocus();
          await tester.pumpAndSettle();

          expect(_hasFocusIn(_rowNamed('Paste')), isTrue);
        });
      }
    }

    for (final isBackward in [false, true]) {
      testWidgets('keyboard and focus: ${isBackward ? 'Shift+Tab' : 'Tab'} '
          'back into a scrolled lazy list lands on the row that last held '
          'focus', (tester) async {
        _phone(tester);
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _nestedApp(
            controller,
            useRoot: true,
            isLazy: true,
            items: [
              for (var i = 0; i < 40; i++)
                StratumMenuItem.action(label: 'Row $i'),
            ],
          ),
        );
        await tester.pumpAndSettle();
        controller.open();
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pumpAndSettle();
        expect(_hasFocusIn(_rowNamed('Row 39')), isTrue);

        await _pressTab(tester);
        await tester.drag(_rowsInSheet, const Offset(0, 4000));
        await tester.pumpAndSettle();
        expect(find.text('Row 39'), findsNothing);
        await _pressTab(tester, isBackward: isBackward);
        await tester.pumpAndSettle();

        expect(_hasFocusIn(_rowNamed('Row 39')), isTrue);
        expect(_hasFocusIn(find.byKey(_afterKey)), isFalse);
      });
    }

    for (final useRoot in [true, false]) {
      testWidgets('keyboard and focus: Shift+Tab back into a lazy list stays '
          'on the row it enters when the row that last held focus turned '
          'disabled and is not built, with useRootNavigator $useRoot', (
        tester,
      ) async {
        _phone(tester);
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        List<StratumMenuItem> rows({required bool isHeldDisabled}) => [
          for (var i = 0; i < 40; i++)
            StratumMenuItem.action(
              label: 'Row $i',
              disabled: isHeldDisabled && i == 30,
            ),
        ];
        final live = ValueNotifier<List<StratumMenuItem>>(
          rows(isHeldDisabled: false),
        );
        addTearDown(live.dispose);
        await tester.pumpWidget(
          _nestedApp(
            controller,
            useRoot: useRoot,
            isLazy: true,
            liveItems: live,
          ),
        );
        await tester.pumpAndSettle();
        controller.open();
        await tester.pumpAndSettle();
        for (var i = 0; i < 30; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pump();
        }
        await tester.pumpAndSettle();
        expect(_hasFocusIn(_rowNamed('Row 30')), isTrue);
        await _pressTab(tester);
        await tester.drag(_rowsInSheet, const Offset(0, 330));
        await tester.pumpAndSettle();
        expect(find.text('Row 30'), findsNothing);
        final scrollable = tester.state<ScrollableState>(
          find
              .descendant(of: _rowsInSheet, matching: find.byType(Scrollable))
              .first,
        );
        final offset = scrollable.position.pixels;

        live.value = rows(isHeldDisabled: true);
        await tester.pumpAndSettle();
        await _pressTab(tester, isBackward: true);
        await tester.pumpAndSettle();

        expect(scrollable.position.pixels, offset);
        expect(
          FocusManager.instance.primaryFocus,
          isNot(isA<FocusScopeNode>()),
        );
        expect(_hasFocusIn(_rowsInSheet), isTrue);
      });
    }

    for (final isBackward in [false, true]) {
      testWidgets('keyboard and focus: ${isBackward ? 'Shift+Tab' : 'Tab'} '
          'back into a lazy list lands on the row that last held focus when '
          'earlier rows that held it are still built', (tester) async {
        _phone(tester);
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _nestedApp(
            controller,
            useRoot: true,
            isLazy: true,
            items: [
              for (var i = 0; i < 40; i++)
                StratumMenuItem.action(label: 'Row $i'),
            ],
          ),
        );
        await tester.pumpAndSettle();
        controller.open();
        await tester.pumpAndSettle();
        for (var i = 0; i < 30; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pump();
        }
        await tester.pumpAndSettle();
        expect(_hasFocusIn(_rowNamed('Row 30')), isTrue);

        await _pressTab(tester);
        await tester.drag(_rowsInSheet, const Offset(0, 330));
        await tester.pumpAndSettle();
        expect(find.text('Row 30'), findsNothing);
        expect(find.text('Row 24'), findsOneWidget);
        await _pressTab(tester, isBackward: isBackward);
        await tester.pumpAndSettle();

        expect(find.text('Row 30'), findsOneWidget);
        expect(_hasFocusIn(_rowNamed('Row 30')), isTrue);
      });
    }

    for (final useRoot in [true, false]) {
      testWidgets('keyboard and focus: Tab and Shift+Tab while the sheet '
          'slides out leave focus on the page behind it and throw nothing, '
          'with useRootNavigator $useRoot', (tester) async {
        _phone(tester);
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(_nestedApp(controller, useRoot: useRoot));
        await tester.pumpAndSettle();
        controller.open();
        await tester.pumpAndSettle();

        controller.close();
        await tester.pump(const Duration(milliseconds: 30));
        expect(find.byType(ModalLayout), findsOneWidget);
        for (final isBackward in [false, true]) {
          await _pressTab(tester, isBackward: isBackward);

          expect(FocusManager.instance.primaryFocus, isNotNull);
          expect(_hasFocusIn(find.byType(ModalLayout)), isFalse);
        }
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byType(ModalLayout), findsNothing);
        expect(FocusManager.instance.primaryFocus?.context?.mounted, isTrue);
      });
    }

    for (final useRoot in [true, false]) {
      group('a list with no row that takes focus in a sheet opened with '
          'useRootNavigator $useRoot', () {
        Future<void> expectTabStaysOnHandle(WidgetTester tester) async {
          for (final isBackward in [false, true, false]) {
            await _pressTab(tester, isBackward: isBackward);
            await tester.pumpAndSettle();

            expect(find.byType(ModalLayout), findsOneWidget);
            expect(_handleNode(tester).hasPrimaryFocus, isTrue);
          }
        }

        for (final (name, items) in <(String, List<StratumMenuItem>)>[
          (
            'every row disabled',
            const [
              StratumMenuItem.action(label: 'Cut', disabled: true),
              StratumMenuItem.action(label: 'Copy', disabled: true),
            ],
          ),
          ('no rows', const []),
        ]) {
          testWidgets('keyboard and focus: opening a list with $name focuses '
              'the drag handle, and Tab and Shift+Tab keep it there', (
            tester,
          ) async {
            _phone(tester);
            final controller = StratumOverlayController();
            addTearDown(controller.dispose);
            await tester.pumpWidget(
              _nestedApp(controller, useRoot: useRoot, items: items),
            );
            await tester.pumpAndSettle();
            controller.open();
            await tester.pumpAndSettle();
            expect(find.byType(ModalLayout), findsOneWidget);

            expect(_handleNode(tester).hasPrimaryFocus, isTrue);
            await expectTabStaysOnHandle(tester);
          });
        }

        for (final (cause, after) in <(String, List<StratumMenuItem>)>[
          ('leave the list', const []),
          (
            'all turn disabled',
            const [
              StratumMenuItem.action(label: 'Copy', disabled: true),
              StratumMenuItem.action(label: 'Paste', disabled: true),
            ],
          ),
        ]) {
          testWidgets(
            'keyboard and focus: when the rows $cause while one holds '
            'focus, focus moves to the drag handle and Tab and Shift+Tab keep '
            'it there',
            (tester) async {
              _phone(tester);
              final controller = StratumOverlayController();
              addTearDown(controller.dispose);
              final live = ValueNotifier<List<StratumMenuItem>>(const [
                StratumMenuItem.action(label: 'Copy'),
                StratumMenuItem.action(label: 'Paste'),
              ]);
              addTearDown(live.dispose);
              await tester.pumpWidget(
                _nestedApp(controller, useRoot: useRoot, liveItems: live),
              );
              await tester.pumpAndSettle();
              controller.open();
              await tester.pumpAndSettle();
              expect(_hasFocusIn(_rowNamed('Copy')), isTrue);

              live.value = after;
              await tester.pumpAndSettle();

              expect(_handleNode(tester).hasPrimaryFocus, isTrue);
              await expectTabStaysOnHandle(tester);
            },
          );
        }
      });
    }

    for (final useRoot in [true, false]) {
      group('a text field row in a sheet opened with useRootNavigator '
          '$useRoot', () {
        const field = StratumMenuItem.textField(semanticLabel: 'Search');
        const rows = [
          field,
          StratumMenuItem.action(label: 'Copy'),
          StratumMenuItem.action(label: 'Paste'),
        ];

        Future<void> open(
          WidgetTester tester, {
          List<StratumMenuItem> items = rows,
        }) async {
          _phone(tester);
          final controller = StratumOverlayController();
          addTearDown(controller.dispose);
          await tester.pumpWidget(
            _nestedApp(controller, useRoot: useRoot, items: items),
          );
          await tester.pumpAndSettle();
          controller.open();
          await tester.pumpAndSettle();
          expect(find.byType(ModalLayout), findsOneWidget);
        }

        Future<void> focusField(WidgetTester tester) async {
          await tester.tap(find.byType(EditableText));
          await tester.pump();
          expect(_fieldNode(tester).hasPrimaryFocus, isTrue);
        }

        for (final isBackward in [false, true]) {
          testWidgets('keyboard and focus: ${isBackward ? 'Shift+Tab' : 'Tab'} '
              'from the field moves to the drag handle and the sheet stays '
              'open', (tester) async {
            await open(tester);
            await focusField(tester);

            await _pressTab(tester, isBackward: isBackward);
            await tester.pumpAndSettle();

            expect(find.byType(ModalLayout), findsOneWidget);
            expect(_handleNode(tester).hasPrimaryFocus, isTrue);
            expect(_hasFocusIn(find.byKey(_afterKey)), isFalse);
          });
        }

        testWidgets('keyboard and focus: Tab back into the list lands on the '
            'field that last held focus', (tester) async {
          await open(tester);
          await focusField(tester);
          await _pressTab(tester);
          await tester.pumpAndSettle();

          await _pressTab(tester);
          await tester.pumpAndSettle();

          expect(_fieldNode(tester).hasPrimaryFocus, isTrue);
        });

        testWidgets('keyboard and focus: Shift+Tab back into the list lands on '
            'the row that last held focus when the field held it before', (
          tester,
        ) async {
          await open(tester);
          await focusField(tester);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pump();
          expect(_hasFocusIn(_rowNamed('Copy')), isTrue);
          await _pressTab(tester);
          await tester.pumpAndSettle();

          await _pressTab(tester, isBackward: true);
          await tester.pumpAndSettle();

          expect(_hasFocusIn(_rowNamed('Copy')), isTrue);
        });

        testWidgets('keyboard and focus: opening focuses the first enabled row '
            'and Up Arrow and Down Arrow from the field move into the rows', (
          tester,
        ) async {
          await open(tester);
          expect(_hasFocusIn(_rowNamed('Copy')), isTrue);
          await focusField(tester);

          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pump();
          expect(_hasFocusIn(_rowNamed('Copy')), isTrue);

          await focusField(tester);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
          await tester.pump();
          expect(_hasFocusIn(_rowNamed('Paste')), isTrue);
        });

        testWidgets('keyboard and focus: Tab from the handle reaches the field '
            'of a list whose only stop is the field', (tester) async {
          await open(tester, items: const [field]);
          _handleNode(tester).requestFocus();
          await tester.pump();
          expect(_handleNode(tester).hasPrimaryFocus, isTrue);

          await _pressTab(tester);
          await tester.pumpAndSettle();

          expect(_fieldNode(tester).hasPrimaryFocus, isTrue);
        });
      });
    }

    for (final isLazy in [false, true]) {
      for (final (cause, after) in <(String, List<StratumMenuItem>)>[
        (
          'leaves',
          [
            const StratumMenuItem.action(label: 'Copy'),
            const StratumMenuItem.action(label: 'Cut'),
          ],
        ),
        (
          'turns disabled in',
          [
            const StratumMenuItem.action(label: 'Copy'),
            const StratumMenuItem.action(label: 'Paste', disabled: true),
            const StratumMenuItem.action(label: 'Cut'),
          ],
        ),
      ]) {
        testWidgets('keyboard and focus: when the focused row $cause a '
            '${isLazy ? 'lazy' : 'built'} list, focus moves to the first '
            'enabled row', (tester) async {
          _phone(tester);
          final controller = StratumOverlayController();
          addTearDown(controller.dispose);
          final live = ValueNotifier<List<StratumMenuItem>>([
            const StratumMenuItem.action(label: 'Copy'),
            const StratumMenuItem.action(label: 'Paste'),
            const StratumMenuItem.action(label: 'Cut'),
          ]);
          addTearDown(live.dispose);
          await tester.pumpWidget(
            _app(controller, liveItems: live, fitsWidestRow: isLazy),
          );
          controller.open();
          await tester.pumpAndSettle();
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pump();
          expect(_hasFocusIn(_rowNamed('Paste')), isTrue);

          live.value = after;
          await tester.pumpAndSettle();

          expect(
            FocusManager.instance.primaryFocus,
            isNot(isA<FocusScopeNode>()),
          );
          expect(_hasFocusIn(_rowNamed('Copy')), isTrue);
        });
      }
    }

    for (final isLazy in [false, true]) {
      testWidgets('keyboard and focus: when rows first take focus in a '
          '${isLazy ? 'lazy' : 'built'} list that had none, focus moves to '
          'the first enabled row', (tester) async {
        _phone(tester);
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        final live = ValueNotifier<List<StratumMenuItem>>([
          const StratumMenuItem.action(label: 'Copy', disabled: true),
          const StratumMenuItem.action(label: 'Paste', disabled: true),
        ]);
        addTearDown(live.dispose);
        await tester.pumpWidget(
          _app(controller, liveItems: live, fitsWidestRow: isLazy),
        );
        controller.open();
        await tester.pumpAndSettle();

        live.value = const [
          StratumMenuItem.action(label: 'Copy', disabled: true),
          StratumMenuItem.action(label: 'Paste'),
        ];
        await tester.pumpAndSettle();

        expect(
          FocusManager.instance.primaryFocus,
          isNot(isA<FocusScopeNode>()),
        );
        expect(_hasFocusIn(_rowNamed('Paste')), isTrue);
      });
    }

    testWidgets('keyboard and focus: Tab from a more button moves to the drag '
        'handle and Shift+Tab returns to that button', (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _nestedApp(
          controller,
          useRoot: true,
          items: const [
            StratumMenuItem.action(
              label: 'Copy',
              morePopover: SizedBox(),
              moreButtonLabel: 'More about Copy',
            ),
            StratumMenuItem.action(label: 'Paste'),
          ],
        ),
      );
      await tester.pumpAndSettle();
      controller.open();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(_hasFocusIn(find.byType(MenuMoreButton)), isTrue);

      await _pressTab(tester);
      await tester.pumpAndSettle();
      expect(_handleNode(tester).hasPrimaryFocus, isTrue);
      expect(find.byType(ModalLayout), findsOneWidget);

      await _pressTab(tester, isBackward: true);
      await tester.pumpAndSettle();
      expect(_hasFocusIn(find.byType(MenuMoreButton)), isTrue);
    });

    for (final isLazy in [false, true]) {
      testWidgets("keyboard and focus: Tab from a heading's more button moves "
          'to the drag handle and Shift+Tab returns to that button, in a '
          '${isLazy ? _scrolledLazyList : 'built list'}', (tester) async {
        _phone(tester);
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _nestedApp(
            controller,
            useRoot: true,
            isLazy: isLazy,
            items: [
              const StratumMenuItem.action(label: 'Copy'),
              _headingWithMore,
              for (var i = 0; i < 40; i++)
                StratumMenuItem.action(label: 'Row $i'),
            ],
          ),
        );
        await tester.pumpAndSettle();
        controller.open();
        await tester.pumpAndSettle();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pumpAndSettle();
        expect(_hasFocusIn(find.byType(MenuMoreButton)), isTrue);

        await _pressTab(tester);
        await tester.pumpAndSettle();
        expect(_handleNode(tester).hasPrimaryFocus, isTrue);
        expect(find.byType(ModalLayout), findsOneWidget);
        if (isLazy) {
          await tester.drag(_rowsInSheet, const Offset(0, -4000));
          await tester.pumpAndSettle();
          expect(find.byType(MenuMoreButton), findsNothing);
        }

        await _pressTab(tester, isBackward: true);
        await tester.pumpAndSettle();
        expect(_hasFocusIn(find.byType(MenuMoreButton)), isTrue);
      });
    }

    testWidgets('keyboard and focus: Shift+Tab back into a lazy list lands on '
        "the heading's more button that last held focus when earlier rows that "
        'held it are still built', (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _nestedApp(
          controller,
          useRoot: true,
          isLazy: true,
          items: [
            for (var i = 0; i < 30; i++)
              StratumMenuItem.action(label: 'Row $i'),
            _headingWithMore,
            for (var i = 30; i < 40; i++)
              StratumMenuItem.action(label: 'Row $i'),
          ],
        ),
      );
      await tester.pumpAndSettle();
      controller.open();
      await tester.pumpAndSettle();
      for (var i = 0; i < 30; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(_hasFocusIn(find.byType(MenuMoreButton)), isTrue);

      await _pressTab(tester);
      await tester.drag(_rowsInSheet, const Offset(0, 400));
      await tester.pumpAndSettle();
      expect(find.byType(MenuMoreButton, skipOffstage: false), findsNothing);
      expect(find.text('Row 22'), findsOneWidget);
      await _pressTab(tester, isBackward: true);
      await tester.pumpAndSettle();

      expect(_hasFocusIn(find.byType(MenuMoreButton)), isTrue);
    });

    for (final (name, held, drags) in <(String, StratumMenuItem, List<double>)>[
      ('row that is built out of view', _heldRow, const [200]),
      (
        "heading's more button that is built out of view",
        _headingWithMore,
        const [200],
      ),
      ('row that left the tree and came back', _heldRow, const [600, -600]),
    ]) {
      testWidgets('keyboard and focus: Shift+Tab back into a lazy list shows '
          'and focuses the last held $name', (tester) async {
        _phone(tester);
        final controller = StratumOverlayController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          _nestedApp(
            controller,
            useRoot: true,
            isLazy: true,
            items: [
              for (var i = 0; i < 30; i++)
                StratumMenuItem.action(label: 'Row $i'),
              held,
              for (var i = 30; i < 40; i++)
                StratumMenuItem.action(label: 'Row $i'),
            ],
          ),
        );
        await tester.pumpAndSettle();
        controller.open();
        await tester.pumpAndSettle();
        for (var i = 0; i < 30; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pump();
        }
        await tester.pumpAndSettle();
        final label = held is StratumMenuItemGroupHeading
            ? 'Favorites'
            : 'Held';

        await _pressTab(tester);
        for (final distance in drags) {
          await tester.drag(_rowsInSheet, Offset(0, distance));
          await tester.pumpAndSettle();
          expect(find.text(label), distance > 0 ? findsNothing : findsOne);
        }
        expect(find.text(label, skipOffstage: false), findsOneWidget);
        await _pressTab(tester, isBackward: true);
        await tester.pumpAndSettle();

        expect(find.text(label), findsOneWidget);
        expect(_hasFocusIn(_rowNamed(label)), isTrue);
        expect(
          tester
              .getRect(_rowsInSheet)
              .contains(tester.getCenter(find.text(label))),
          isTrue,
        );
      });
    }

    testWidgets('keyboard and focus: Tab back into the list lands on the '
        'heading that held focus', (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _nestedApp(
          controller,
          useRoot: true,
          items: const [
            StratumMenuItem.action(label: 'Copy'),
            StratumMenuItem.groupHeading(
              'Favorites',
              submenu: [StratumMenuItem.action(label: 'Mail')],
            ),
            StratumMenuItem.action(label: 'Paste'),
          ],
        ),
      );
      await tester.pumpAndSettle();
      controller.open();
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_hasFocusIn(_rowNamed('Favorites')), isTrue);

      await _pressTab(tester);
      await tester.pumpAndSettle();
      expect(_handleNode(tester).hasPrimaryFocus, isTrue);
      await _pressTab(tester);
      await tester.pumpAndSettle();

      expect(_hasFocusIn(_rowNamed('Favorites')), isTrue);
    });

    testWidgets('keyboard and focus: a sheet with only disabled rows and a '
        "heading's button opens on that button, and Tab into the list lands "
        'there', (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _nestedApp(
          controller,
          useRoot: true,
          items: const [
            StratumMenuItem.action(label: 'Copy', disabled: true),
            _headingWithMore,
          ],
        ),
      );
      await tester.pumpAndSettle();
      controller.open();
      await tester.pumpAndSettle();
      expect(_hasFocusIn(find.byType(MenuMoreButton)), isTrue);

      await _pressTab(tester);
      await tester.pumpAndSettle();
      expect(_handleNode(tester).hasPrimaryFocus, isTrue);
      await _pressTab(tester);
      await tester.pumpAndSettle();

      expect(_hasFocusIn(find.byType(MenuMoreButton)), isTrue);
    });

    testWidgets('keyboard and focus: a sheet with a text field and a '
        "heading's button opens on the field", (tester) async {
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _nestedApp(
          controller,
          useRoot: true,
          items: const [
            _headingWithMore,
            StratumMenuItem.textField(semanticLabel: 'Search'),
          ],
        ),
      );
      await tester.pumpAndSettle();

      controller.open();
      await tester.pumpAndSettle();

      expect(_fieldNode(tester).hasPrimaryFocus, isTrue);
    });

    testWidgets('keyboard and focus: Tab from the field of an anchored menu '
        'closes it and moves focus past the trigger', (tester) async {
      _view(tester, const Size(1024, 768));
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _app(
          controller,
          hasAfter: true,
          liveItems: ValueNotifier([
            const StratumMenuItem.textField(semanticLabel: 'Search'),
            const StratumMenuItem.action(label: 'Copy'),
          ]),
        ),
      );
      controller.open();
      await tester.pumpAndSettle();
      expect(_overlayMenu, findsOneWidget);
      await tester.tap(find.byType(EditableText));
      await tester.pump();
      expect(_fieldNode(tester).hasPrimaryFocus, isTrue);

      await _pressTab(tester);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(_hasFocusIn(find.byKey(_afterKey)), isTrue);
    });

    testWidgets('keyboard and focus: Tab in an anchored menu still closes it '
        'and moves focus past the trigger', (tester) async {
      _view(tester, const Size(1024, 768));
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      final pressed = <String>[];
      await tester.pumpWidget(
        _app(controller, pressed: pressed, hasAfter: true),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      controller.open();
      await tester.pumpAndSettle();
      expect(_overlayMenu, findsOneWidget);
      expect(find.byType(ModalLayout), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(controller.isOpen, isFalse);
      expect(pressed, isEmpty);
      expect(_hasFocusIn(find.byKey(_afterKey)), isTrue);
    });
  });

  group('PopupMenu sheet Tab stops on a desktop platform', () {
    for (final useRoot in [true, false]) {
      for (final isLazy in [false, true]) {
        final host =
            'a ${isLazy ? 'lazy' : 'built'} list in a sheet opened '
            'with useRootNavigator $useRoot';

        Future<void> open(WidgetTester tester) async {
          debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          _phone(tester);
          final controller = StratumOverlayController();
          addTearDown(controller.dispose);
          await tester.pumpWidget(
            _nestedApp(controller, useRoot: useRoot, isLazy: isLazy),
          );
          await tester.pumpAndSettle();
          controller.open();
          await tester.pumpAndSettle();
          expect(find.byType(ModalLayout), findsOneWidget);
        }

        testWidgets('keyboard and focus: Tab from the drag handle lands on the '
            'row that last held focus with no stop around the list, on a '
            'desktop platform, with $host', (tester) async {
          await open(tester);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pump();
          expect(_hasFocusIn(_rowNamed('Paste')), isTrue);

          await _pressTab(tester);
          expect(_handleNode(tester).hasPrimaryFocus, isTrue);
          await _pressTab(tester);

          expect(_hasFocusIn(_rowNamed('Paste')), isTrue);
        });

        testWidgets('keyboard and focus: Shift+Tab from the row that last held '
            'focus lands on the drag handle with no stop around the list, on '
            'a desktop platform, with $host', (tester) async {
          await open(tester);
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pump();

          await _pressTab(tester, isBackward: true);

          expect(_handleNode(tester).hasPrimaryFocus, isTrue);
        });
      }
    }

    testWidgets('keyboard and focus: a long built list in a sheet scrolls a '
        'focused far row into view, on a desktop platform', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      _phone(tester);
      final controller = StratumOverlayController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _nestedApp(
          controller,
          useRoot: true,
          items: [
            for (var i = 0; i < 40; i++)
              StratumMenuItem.action(label: 'Row $i'),
          ],
        ),
      );
      await tester.pumpAndSettle();
      controller.open();
      await tester.pumpAndSettle();
      final scrollable = Scrollable.of(tester.element(_rowNamed('Row 0')));
      expect(scrollable.position.pixels, 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();

      expect(_hasFocusIn(_rowNamed('Row 39')), isTrue);
      expect(scrollable.position.pixels, greaterThan(0));
      expect(
        tester.getRect(_rowNamed('Row 39')).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(ModalLayout)).bottom),
      );

      await tester.drag(_rowNamed('Row 39'), const Offset(0, 4000));
      await tester.pumpAndSettle();

      expect(scrollable.position.pixels, 0);
    });
  });
}

/// The focus node of the open menu's text field.
FocusNode _fieldNode(WidgetTester tester) =>
    tester.widget<EditableText>(find.byType(EditableText)).focusNode;

/// Presses Tab, with Shift held when [isBackward].
Future<void> _pressTab(WidgetTester tester, {bool isBackward = false}) async {
  if (isBackward) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  if (isBackward) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pump();
}

Finder _rowNamed(String label) => find.widgetWithText(MenuItemRow, label);

const _scrolledLazyList = 'lazy list whose heading scrolled out of view';

const _heldRow = StratumMenuItem.action(label: 'Held');

const _headingWithMore = StratumMenuItem.groupHeading(
  'Favorites',
  morePopover: SizedBox(),
  moreButtonLabel: 'More about Favorites',
);

/// A Material app whose home holds a focusable stop beside a nested navigator;
/// the navigator's page holds the menu, which opens its sheet on the root
/// navigator or on the nested one by [useRoot].
Widget _nestedApp(
  StratumOverlayController controller, {
  required bool useRoot,
  bool isLazy = false,
  List<StratumMenuItem>? items,
  ValueListenable<List<StratumMenuItem>>? liveItems,
  List<String>? pressed,
}) => MaterialApp(
  builder: (context, child) => StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: child!,
  ),
  home: Column(
    children: [
      StratumInkWell(
        key: _afterKey,
        onTap: () {},
        child: const SizedBox.square(dimension: 48),
      ),
      Expanded(
        child: Navigator(
          onGenerateRoute: (settings) => PageRouteBuilder<void>(
            settings: settings,
            pageBuilder: (_, _, _) => Align(
              alignment: Alignment.topLeft,
              child: ValueListenableBuilder<List<StratumMenuItem>?>(
                valueListenable: liveItems ?? ValueNotifier(null),
                builder: (context, live, _) => StratumPopupMenu(
                  triggerLabel: 'Edit',
                  controller: controller,
                  useRootNavigator: useRoot,
                  matchesTriggerWidth: isLazy,
                  items:
                      live ??
                      items ??
                      const [
                        StratumMenuItem.action(label: 'Copy'),
                        StratumMenuItem.action(label: 'Paste'),
                        StratumMenuItem.action(label: 'Cut'),
                      ],
                  child: StratumInkWell(
                    key: _triggerKey,
                    onTap: () => pressed?.add('trigger'),
                    child: const SizedBox.square(dimension: 48),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ],
  ),
);

/// The fill of the open sheet's surface: the box that draws its shadow.
Color? _sheetFill(WidgetTester tester) {
  final theme = StratumTheme.of(tester.element(find.byType(ModalLayout)));
  return tester
      .widgetList<AnimatedStyledBox>(
        find.descendant(
          of: find.byType(ModalLayout),
          matching: find.byType(AnimatedStyledBox),
        ),
      )
      .firstWhere((box) => box.style?.dropShadow == theme.shadow.level4)
      .style!
      .backgroundColor;
}
