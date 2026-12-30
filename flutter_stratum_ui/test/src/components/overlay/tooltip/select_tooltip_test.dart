import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RendererBinding;
import 'package:flutter/semantics.dart' show SemanticsNode, SemanticsRole;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/button_bar_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart'
    show TapTargetSize;
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/keyboard_shortcuts/shortcut_setup.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_keyboard_shortcut.dart';
import 'package:flutter_stratum_ui/src/components/common/model/keyboard_shortcuts/stratum_shortcut_hint_visibility.dart';
import 'package:flutter_stratum_ui/src/components/common/model/overlay/stratum_overlay_side.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_tooltip/stratum_select_tooltip_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/shortcut/stratum_key.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_group.dart';
import 'package:flutter_stratum_ui/src/components/display/shortcut/shortcut_key_icon.dart';
import 'package:flutter_stratum_ui/src/components/overlay/overlay_bubble_border.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/select_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart'
    show cursorAt, enabledTapCursor, sentinelCursor, withCursorSentinel;
import '../../common/fakes/fake_stratum_theme.dart';

/// The drawn height of the bar body, and of each button inside it.
const _barHeight = 36.0;
const _buttonHeight = 32.0;

/// The touch target of a button, and how far it reaches past the bar.
const _touchTarget = 48.0;
const double _reach = (_touchTarget - _barHeight) / 2;

void _noop() {}

/// The four tap props, each counting its presses in [presses] by name.
Widget _widget({
  List<String>? presses,
  bool cut = true,
  bool copy = true,
  bool paste = true,
  bool selectAll = true,
  StratumOverlaySide? tailSide,
  double tailOffset = 0.5,
  String? label,
  String? cutLabel,
  String? copyLabel,
  String? pasteLabel,
  String? selectAllLabel,
  String? moreLabel,
  ThemeMode? themeMode,
  StratumSelectTooltipLayout layout = StratumSelectTooltipLayout.horizontal,
  VoidCallback? onDismiss,
}) {
  void press(String name) => presses?.add(name);
  return StratumSelectTooltip(
    onCutPressed: cut ? () => press('cut') : null,
    onCopyPressed: copy ? () => press('copy') : null,
    onPastePressed: paste ? () => press('paste') : null,
    onSelectAllPressed: selectAll ? () => press('selectAll') : null,
    tailSide: tailSide,
    tailOffset: tailOffset,
    label: label,
    cutLabel: cutLabel,
    copyLabel: copyLabel,
    pasteLabel: pasteLabel,
    selectAllLabel: selectAllLabel,
    moreLabel: moreLabel,
    themeMode: themeMode,
    layout: layout,
    onDismiss: onDismiss,
  );
}

/// [_widget] drawn as the list.
Widget _list({
  List<String>? presses,
  VoidCallback? onDismiss,
  String? label,
  String? cutLabel,
}) => _widget(
  presses: presses,
  layout: StratumSelectTooltipLayout.vertical,
  onDismiss: onDismiss,
  label: label,
  cutLabel: cutLabel,
  tailSide: null,
);

Finder get _subject => find.byType(StratumSelectTooltip);

Finder get _bar => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is DecoratedBox &&
        widget.decoration is ShapeDecoration &&
        (widget.decoration as ShapeDecoration).shape is OverlayBubbleBorder,
  ),
);

Finder _button(String label) => find.ancestor(
  of: find.descendant(of: _subject, matching: find.text(label)),
  matching: find.byType(StratumButton),
);

/// A row width the four actions overflow, so the row draws its More button.
const _pagedRowWidth = 200.0;

/// The fills with some opacity that [button] paints behind its content.
List<Color> _fills(WidgetTester tester, Finder button) => [
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: button, matching: find.byType(DecoratedBox)),
  ))
    if (box.decoration case StyleDecoration(:final color?) when color.a > 0)
      color,
];

StratumTheme _theme(WidgetTester tester, [ThemeMode? mode]) =>
    StratumTheme.of(tester.element(_subject), themeMode: mode);

/// The color the row's dividers paint in: the divider token of the dark
/// mode the row's buttons draw in, on the tooltip fill.
Color _dividerColor(WidgetTester tester) =>
    _theme(tester, ThemeMode.dark).color.border.defaults.normal;

double _dividerWidth(WidgetTester tester) => _theme(tester).border.md;

/// The global rects of the row's shown buttons, More included, left to right.
List<Rect> _shownItems(WidgetTester tester) => [
  for (final element
      in find
          .descendant(
            of: _subject,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is StratumButton || widget is StratumIconButton,
            ),
          )
          .hitTestable()
          .evaluate())
    tester.getRect(find.byElementPredicate((e) => e == element)),
]..sort((a, b) => a.left.compareTo(b.left));

/// The global rects the tooltip paints in the divider color, left to right.
List<Rect> _dividers(WidgetTester tester) {
  final color = _dividerColor(tester);
  final rects = <Rect>[];
  expect(
    tester.renderObject(_subject),
    paints..everything((method, arguments) {
      if (method == #drawRect &&
          (arguments[1] as Paint).color.toARGB32() == color.toARGB32()) {
        rects.add(arguments[0] as Rect);
      }
      return true;
    }),
  );
  final origin = tester.getTopLeft(_subject);
  return [for (final rect in rects) rect.shift(origin)]
    ..sort((a, b) => a.left.compareTo(b.left));
}

/// Fails unless the row paints one divider in each space between two of
/// [items], centered in it, as tall as the items and one border wide, and
/// none past either end.
void _expectDividersBetween(WidgetTester tester, List<Rect> items) {
  final dividers = _dividers(tester);
  expect(dividers, hasLength(items.length - 1));
  for (var i = 0; i < dividers.length; i++) {
    final divider = dividers[i];
    final space = Rect.fromLTRB(
      items[i].right,
      items[i].top,
      items[i + 1].left,
      items[i].bottom,
    );
    expect(divider.width, _dividerWidth(tester));
    expect(divider.center.dx, closeTo(space.center.dx, 0.01));
    expect(divider.top, space.top);
    expect(divider.bottom, space.bottom);
  }
}

OverlayBubbleBorder _border(WidgetTester tester) =>
    (tester.widget<DecoratedBox>(_bar).decoration as ShapeDecoration).shape
        as OverlayBubbleBorder;

/// [child] under the package default themes, in [mode] and [direction].
Widget _themeHost(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  TextDirection direction = TextDirection.ltr,
  StratumHighContrastMode highContrast = StratumHighContrastMode.off,
}) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: mode,
  highContrast: highContrast,
  child: Directionality(
    textDirection: direction,
    child: Center(child: child),
  ),
);

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child) => _themeHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// [child] on the page background of the bundled theme of [mode] and
/// [highContrast], so text contrast reads against the surface an app paints
/// behind the bar.
Widget _pageHost(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  StratumHighContrastMode highContrast = StratumHighContrastMode.off,
}) => _themeHost(
  Builder(
    builder: (context) => ColoredBox(
      color: StratumTheme.of(context).color.background.defaults.normal,
      child: child,
    ),
  ),
  mode: mode,
  highContrast: highContrast,
);

Finder _row(String label) => find.ancestor(
  of: find.descendant(of: _subject, matching: find.text(label)),
  matching: find.byType(MenuItemRow),
);

/// The label of the list row that holds focus, null when none does.
String? _focusedRow(WidgetTester tester) {
  final focused = FocusManager.instance.primaryFocus?.context;
  if (focused == null) return null;
  for (final label in ['Cut', 'Copy', 'Paste', 'Select all']) {
    final inRow = find.descendant(
      of: find.byElementPredicate((element) => element == focused),
      matching: find.text(label),
    );
    if (inRow.evaluate().isNotEmpty) return label;
  }
  return null;
}

/// The labels of the drawn buttons, in the order they sit across the bar.
List<String> _drawnLabels(WidgetTester tester) {
  final buttons = tester.widgetList<StratumButton>(
    find.descendant(of: _subject, matching: find.byType(StratumButton)),
  );
  final sorted = buttons.toList()
    ..sort(
      (a, b) => tester
          .getTopLeft(find.byWidget(a))
          .dx
          .compareTo(tester.getTopLeft(find.byWidget(b)).dx),
    );
  return [for (final button in sorted) button.label];
}

/// The contrast of every key-cap letter, read from the drawn pixels; the
/// text contrast guideline reads only text in the semantics tree, which a
/// cap hides its glyph from.
final _keyCapContrast = CustomMinimumContrastGuideline(
  finder: find.descendant(
    of: find.byType(StratumShortcutGroup),
    matching: find.byType(RichText),
  ),
  description: 'Key-cap glyphs meet the text contrast minimum',
);

/// A key icon is too thin a stroke for a pixel guideline to read, so it
/// carries the contrast of the letters only by painting in their color.
void _expectIconsInLetterColor(WidgetTester tester) {
  final caps = find.byType(StratumShortcutGroup);
  final letters = tester.widgetList<RichText>(
    find.descendant(of: caps, matching: find.byType(RichText)),
  );
  final icons = tester.widgetList<ShortcutKeyIcon>(
    find.descendant(of: caps, matching: find.byType(ShortcutKeyIcon)),
  );
  expect(letters, hasLength(4));
  expect(icons, hasLength(4));
  expect(
    {for (final icon in icons) icon.style.color},
    {for (final letter in letters) letter.text.style!.color},
  );
}

/// The least contrast text keeps against its fill.
const _textContrast = 4.5;

/// The WCAG contrast ratio of [foreground] over [background], both opaque.
double _contrastOf(Color foreground, Color background) {
  final light = foreground.computeLuminance();
  final dark = background.computeLuminance();
  final (high, low) = light > dark ? (light, dark) : (dark, light);
  return (high + 0.05) / (low + 0.05);
}

/// The fill the bar paints under its actions.
Color _barFill(WidgetTester tester) =>
    (tester.widget<DecoratedBox>(_bar).decoration as ShapeDecoration).color!;

/// The color the drawn text of [label] paints, over [fill].
Color _labelColor(WidgetTester tester, String label, Color fill) {
  final text = tester.widget<RichText>(
    find.descendant(
      of: find.descendant(of: _subject, matching: find.text(label)),
      matching: find.byType(RichText),
    ),
  );
  return Color.alphaBlend(text.text.style!.color!, fill);
}

/// The color of the focus ring the list row of [label] paints.
Color _ring(WidgetTester tester, String label) {
  late Color color;
  expect(
    tester.renderObject(
      find
          .descendant(
            of: _row(label),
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

/// The semantics nodes below [root], depth first.
Iterable<SemanticsNode> _descendants(SemanticsNode root) sync* {
  final children = <SemanticsNode>[];
  root.visitChildren((child) {
    children.add(child);
    return true;
  });
  for (final child in children) {
    yield child;
    yield* _descendants(child);
  }
}

void main() {
  group('StratumSelectTooltip', () {
    testWidgets('only set callbacks draw buttons, in doc order', (
      tester,
    ) async {
      await tester.pumpWidget(_themeHost(_widget()));
      expect(_drawnLabels(tester), ['Cut', 'Copy', 'Paste', 'Select all']);

      await tester.pumpWidget(_themeHost(_widget(cut: false, paste: false)));
      expect(_drawnLabels(tester), ['Copy', 'Select all']);

      await tester.pumpWidget(
        _themeHost(
          _widget(cut: false, copy: false, paste: false, selectAll: false),
        ),
      );
      expect(find.byType(StratumButton), findsNothing);
      expect(tester.getSize(_subject), Size.zero);
    });

    testWidgets('a press runs only the callback of its button', (tester) async {
      final presses = <String>[];
      await tester.pumpWidget(_themeHost(_widget(presses: presses)));
      await tester.tap(_button('Paste'));
      await tester.tap(_button('Cut'));
      expect(presses, ['paste', 'cut']);
    });

    testWidgets('items draw in their order, a custom one under its own label '
        'and a built-in one under the label of its action', (tester) async {
      final presses = <String>[];
      await tester.pumpWidget(
        _themeHost(
          StratumSelectTooltip.items(
            items: [
              StratumSelectTooltipItem(
                action: StratumSelectTooltipAction.custom,
                label: 'Translate',
                onPressed: () => presses.add('translate'),
              ),
              StratumSelectTooltipItem(
                action: StratumSelectTooltipAction.copy,
                onPressed: () => presses.add('copy'),
              ),
            ],
          ),
        ),
      );
      expect(_drawnLabels(tester), ['Translate', 'Copy']);
      await tester.tap(_button('Translate'));
      await tester.tap(_button('Copy'));
      expect(presses, ['translate', 'copy']);
    });

    test('a custom item with no label is refused', () {
      expect(
        () => StratumSelectTooltipItem(
          action: StratumSelectTooltipAction.custom,
          onPressed: _noop,
        ),
        throwsAssertionError,
      );
      expect(
        () => StratumSelectTooltipItem(
          action: StratumSelectTooltipAction.custom,
          label: '',
          onPressed: _noop,
        ),
        throwsAssertionError,
      );
    });

    for (final side in [StratumOverlaySide.bottom, StratumOverlaySide.top]) {
      testWidgets(
        'arrow points ${side == StratumOverlaySide.bottom ? 'down '
                  'above' : 'up below'} the selection',
        (tester) async {
          await tester.pumpWidget(_themeHost(_widget(tailSide: side)));
          expect(_border(tester).tailSide, side);
          expect(
            tester.getSize(_subject).height,
            _barHeight + simpleTooltipTailHeight,
          );
        },
      );
    }

    testWidgets('the default arrow points down, centered on the bar', (
      tester,
    ) async {
      await tester.pumpWidget(
        _themeHost(const StratumSelectTooltip(onCopyPressed: _noop)),
      );
      expect(_border(tester).tailSide, StratumOverlaySide.bottom);
      expect(_border(tester).tailOffset, 0.5);
    });

    testWidgets(
      'an empty label on a built-in action draws its built-in label',
      (tester) async {
        await tester.pumpWidget(
          _themeHost(
            const StratumSelectTooltip.items(
              items: [
                StratumSelectTooltipItem(
                  action: StratumSelectTooltipAction.copy,
                  label: '',
                  onPressed: _noop,
                ),
              ],
            ),
          ),
        );
        expect(_drawnLabels(tester), ['Copy']);
      },
    );

    testWidgets('no arrow draws the bar alone', (tester) async {
      await tester.pumpWidget(_themeHost(_widget()));
      expect(_border(tester).tailSide, isNull);
      expect(tester.getSize(_subject).height, _barHeight);
    });

    testWidgets('takes the theme mode it is given over the ambient one', (
      tester,
    ) async {
      await tester.pumpWidget(_themeHost(_widget()));
      final ambient = _border(tester).side.color;
      await tester.pumpWidget(_themeHost(_widget(themeMode: ThemeMode.dark)));
      expect(_border(tester).side.color, isNot(isSameColorAs(ambient)));
    });

    testWidgets('row in RTL puts the first action at the right end', (
      tester,
    ) async {
      await tester.pumpWidget(
        _themeHost(_widget(), direction: TextDirection.rtl),
      );
      expect(
        tester.getCenter(_button('Cut')).dx,
        greaterThan(tester.getCenter(_button('Select all')).dx),
      );
    });

    testWidgets('bar keeps its drawn height while each hit area is the touch '
        'target', (tester) async {
      final presses = <String>[];
      await tester.pumpWidget(_themeHost(_widget(presses: presses)));
      final bar = tester.getRect(_bar);
      expect(bar.height, _barHeight);
      expect(tester.getSize(_button('Copy')).height, _buttonHeight);

      final x = tester.getCenter(_button('Copy')).dx;
      await tester.tapAt(Offset(x, bar.top - _reach + 1));
      await tester.tapAt(Offset(x, bar.bottom + _reach - 1));
      expect(presses, ['copy', 'copy']);

      await tester.tapAt(Offset(x, bar.top - _reach - 1));
      await tester.tapAt(Offset(x, bar.bottom + _reach + 1));
      expect(presses, ['copy', 'copy']);
    });

    testWidgets('a button keeps the platform tap area unless a scope above '
        'shrink-wraps it', (tester) async {
      const button = StratumButton(label: 'Go', onPressed: _noop);
      await tester.pumpWidget(_themeHost(button));
      final padded = tester.getSize(find.byType(StratumButton)).height;
      await tester.pumpWidget(
        _themeHost(
          const ButtonBarScope(
            tapTargetSize: TapTargetSize.shrinkWrap,
            child: button,
          ),
        ),
      );
      expect(padded, _touchTarget);
      expect(
        tester.getSize(find.byType(StratumButton)).height,
        lessThan(padded),
      );
    });

    testWidgets('a narrow button takes taps up to the touch target wide', (
      tester,
    ) async {
      final presses = <String>[];
      await tester.pumpWidget(
        _themeHost(
          StratumSelectTooltip.items(
            items: [
              StratumSelectTooltipItem(
                action: StratumSelectTooltipAction.custom,
                label: 'X',
                onPressed: () => presses.add('paste'),
              ),
            ],
          ),
        ),
      );
      final button = tester.getRect(_button('X'));
      expect(button.width, lessThan(_touchTarget));
      final y = button.center.dy;
      final spare = (_touchTarget - button.width) / 2;
      await tester.tapAt(Offset(button.left - spare + 1, y));
      await tester.tapAt(Offset(button.right + spare - 1, y));
      expect(presses, ['paste', 'paste']);
    });

    for (final (name, isMore, kind) in [
      ('a pressed action', false, PointerDeviceKind.touch),
      ('a pressed More', true, PointerDeviceKind.touch),
      ('a hovered More', true, PointerDeviceKind.mouse),
    ]) {
      testWidgets('a row button draws no backdrop blur behind its ghost fill: '
          '$name', (tester) async {
        await tester.pumpWidget(
          _themeHost(OverflowBox(maxWidth: _pagedRowWidth, child: _widget())),
        );
        final target = isMore
            ? find
                  .descendant(
                    of: _subject,
                    matching: find.byType(StratumIconButton),
                  )
                  .hitTestable()
            : _button('Cut');
        final gesture = await tester.createGesture(kind: kind);
        addTearDown(gesture.removePointer);
        if (kind == PointerDeviceKind.mouse) {
          await gesture.addPointer(location: tester.getCenter(target));
        } else {
          await gesture.down(tester.getCenter(target));
        }
        await tester.pump();
        await tester.pumpAndSettle();

        expect(_fills(tester, target), isNotEmpty, reason: 'no ghost fill');
        expect(
          find.descendant(of: target, matching: find.byType(BackdropFilter)),
          findsNothing,
        );
        if (kind != PointerDeviceKind.mouse) await gesture.up();
      });
    }

    for (final direction in TextDirection.values) {
      testWidgets('the row draws a divider between each two neighbouring '
          'items and none at its ends: ${direction.name}', (tester) async {
        await tester.pumpWidget(_themeHost(_widget(), direction: direction));

        _expectDividersBetween(tester, _shownItems(tester));
      });
    }

    testWidgets('a paged row draws a divider between each two shown items, '
        'More included', (tester) async {
      await tester.pumpWidget(
        _themeHost(OverflowBox(maxWidth: _pagedRowWidth, child: _widget())),
      );
      final shown = _shownItems(tester);
      expect(
        find
            .descendant(of: _subject, matching: find.byType(StratumIconButton))
            .hitTestable(),
        findsOneWidget,
        reason: 'no More',
      );

      _expectDividersBetween(tester, shown);
    });

    testWidgets('the dividers count in the row width, so a row one pixel '
        'short of them pages', (tester) async {
      await tester.pumpWidget(_themeHost(_widget()));
      final items = _shownItems(tester);
      final itemsWidth = items.fold<double>(0, (sum, r) => sum + r.width);
      final inset =
          tester.getRect(_bar).width - (items.last.right - items.first.left);
      final boundaries = items.length - 1;
      final gaps = boundaries * _theme(tester).space.xs2;
      final dividers = boundaries * _dividerWidth(tester);
      final short = itemsWidth + gaps + dividers + inset - 1;

      await tester.pumpWidget(
        _themeHost(OverflowBox(maxWidth: short, child: _widget())),
      );

      expect(
        find
            .descendant(of: _subject, matching: find.byType(StratumIconButton))
            .hitTestable(),
        findsOneWidget,
        reason: 'the row did not page',
      );
    });
  });

  group('StratumSelectTooltip accessibility gate', () {
    testWidgets(
      'contrast and labels: text contrast and labeled tap targets pass',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_pageHost(_widget()));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets('keyboard and focus: the row takes no Tab stop', (
      tester,
    ) async {
      await tester.pumpWidget(_keyboardHost(_widget()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final focused = FocusManager.instance.primaryFocus?.context;
      final inRow =
          focused != null &&
          find
              .descendant(
                of: _subject,
                matching: find.byElementPredicate(
                  (element) => element == focused,
                ),
              )
              .evaluate()
              .isNotEmpty;
      expect(inRow, isFalse);
    });

    testWidgets(
      'text scale: twice the text size shows no overflow and grows the bar',
      (tester) async {
        Widget host(double scale) => MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: _themeHost(_widget()),
        );
        await tester.pumpWidget(host(1));
        final normal = tester.getSize(_bar).height;
        await tester.pumpWidget(host(2));
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_bar).height, greaterThan(normal));
      },
    );

    final shapes = <String, Widget Function()>{'row': _widget, 'list': _list};
    for (final shape in shapes.entries) {
      testWidgets('target size: on android each ${shape.key} button meets '
          'the platform size', (tester) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_themeHost(shape.value()));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        handle.dispose();
      });
    }

    testWidgets('target size: each button meets the platform size', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_themeHost(_widget()));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the row reads as a group named by the text '
        'actions label, holding one button per action', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_themeHost(_widget()));
      final group = tester.getSemantics(find.bySemanticsLabel('Text actions'));
      expect(group, matchesSemantics(label: 'Text actions'));
      final buttons = _descendants(group)
          .where((node) => node.label.isNotEmpty)
          .map((node) => node.label)
          .toList();
      expect(buttons, ['Cut', 'Copy', 'Paste', 'Select all']);
      for (final label in buttons) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          matchesSemantics(
            label: label,
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
      }
      handle.dispose();
    });

    testWidgets('screen reader: a label prop names the row and each action as '
        'given', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _themeHost(
          _widget(
            label: 'Edit text',
            cutLabel: 'Snip',
            copyLabel: 'Duplicate',
            pasteLabel: 'Insert',
            selectAllLabel: 'Pick everything',
            moreLabel: 'Others',
          ),
        ),
      );
      expect(find.bySemanticsLabel('Edit text'), findsOneWidget);
      expect(_drawnLabels(tester), [
        'Snip',
        'Duplicate',
        'Insert',
        'Pick everything',
      ]);
      for (final label in ['Snip', 'Duplicate', 'Insert', 'Pick everything']) {
        expect(find.bySemanticsLabel(label), findsOneWidget);
      }
      handle.dispose();
    });

    testWidgets('contrast in every theme: text contrast passes in every '
        'bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (mode, highContrast) in [
        (ThemeMode.light, StratumHighContrastMode.off),
        (ThemeMode.dark, StratumHighContrastMode.off),
        (ThemeMode.light, StratumHighContrastMode.on),
        (ThemeMode.dark, StratumHighContrastMode.on),
      ]) {
        await tester.pumpWidget(
          _pageHost(_widget(), mode: mode, highContrast: highContrast),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
      handle.dispose();
    });

    testWidgets('color-only meaning: every action shows its text under high '
        'contrast', (tester) async {
      await tester.pumpWidget(
        _themeHost(_widget(), highContrast: StratumHighContrastMode.on),
      );
      for (final label in ['Cut', 'Copy', 'Paste', 'Select all']) {
        expect(find.text(label), findsOneWidget);
      }
    });

    testWidgets('pointer and drag: each action completes by one tap', (
      tester,
    ) async {
      final presses = <String>[];
      await tester.pumpWidget(_themeHost(_widget(presses: presses)));
      for (final label in ['Cut', 'Copy', 'Paste', 'Select all']) {
        await tester.tap(_button(label));
      }
      expect(presses, ['cut', 'copy', 'paste', 'selectAll']);
    });

    testWidgets('mouse cursor: the buttons show their button cursor and the '
        'bar none of its own', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(_themeHost(withCursorSentinel(_widget())));
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer(location: Offset.zero);
      addTearDown(gesture.removePointer);
      Future<MouseCursor> cursorAt(Offset location) async {
        await gesture.moveTo(location);
        await tester.pump();
        return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(
          1,
        )!;
      }

      final bar = tester.getRect(_bar);
      expect(
        await cursorAt(bar.topLeft + const Offset(0.5, 0.5)),
        sentinelCursor,
      );

      expect(
        await cursorAt(tester.getCenter(_button('Copy'))),
        enabledTapCursor,
      );
    });

    testWidgets('theme look: the stroke follows the theme', (tester) async {
      await tester.pumpWidget(_themeHost(_widget()));
      final light = _border(tester).side.color;
      await tester.pumpWidget(_themeHost(_widget(), mode: ThemeMode.dark));
      expect(_border(tester).side.color, isNot(isSameColorAs(light)));
    });
  });

  group('StratumSelectTooltip list', () {
    testWidgets('keyboard and focus: the list takes focus when it opens, on '
        'its first row', (tester) async {
      await tester.pumpWidget(_keyboardHost(_list()));
      await tester.pumpAndSettle();
      expect(_focusedRow(tester), 'Cut');
    });

    testWidgets('keyboard and focus: the arrow keys move focus to the next '
        'and the previous row', (tester) async {
      await tester.pumpWidget(_keyboardHost(_list()));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_focusedRow(tester), 'Copy');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(_focusedRow(tester), 'Cut');
    });

    testWidgets('keyboard and focus: Enter runs the focused row only', (
      tester,
    ) async {
      final presses = <String>[];
      await tester.pumpWidget(_keyboardHost(_list(presses: presses)));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(presses, ['copy']);
    });

    testWidgets('keyboard and focus: Escape calls onDismiss and runs no '
        'action', (tester) async {
      final presses = <String>[];
      var dismissals = 0;
      await tester.pumpWidget(
        _keyboardHost(_list(presses: presses, onDismiss: () => dismissals++)),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(dismissals, 1);
      expect(presses, isEmpty);
    });

    testWidgets('keyboard and focus: a press runs its action, then '
        'onDismiss', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(
        _themeHost(_list(presses: log, onDismiss: () => log.add('dismiss'))),
      );
      await tester.tap(_row('Paste'));
      await tester.pump();
      expect(log, ['paste', 'dismiss']);
    });

    testWidgets('the primary key with C copies once while the list is open', (
      tester,
    ) async {
      final field = FocusNode();
      addTearDown(field.dispose);
      final presses = <String>[];
      var editorCopies = 0;
      await tester.pumpWidget(
        _keyboardHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Shortcuts(
                shortcuts: const {
                  SingleActivator(LogicalKeyboardKey.keyC, control: true):
                      CopySelectionTextIntent.copy,
                },
                child: Actions(
                  actions: {
                    CopySelectionTextIntent:
                        CallbackAction<CopySelectionTextIntent>(
                          onInvoke: (_) {
                            editorCopies++;
                            return null;
                          },
                        ),
                  },
                  child: Focus(
                    focusNode: field,
                    child: const SizedBox(width: 10, height: 10),
                  ),
                ),
              ),
              // An overlay host parents the list under the field.
              Focus(
                parentNode: field,
                canRequestFocus: false,
                child: _list(presses: presses),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyC);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
      expect(presses.length + editorCopies, 1);
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('screen reader: the list reads as a menu named by the text '
        'actions label, each row ending with its keys on Apple platforms', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_themeHost(_list()));
      final menu = tester.getSemantics(find.bySemanticsLabel('Text actions'));
      expect(
        menu,
        matchesSemantics(label: 'Text actions', hasEnabledState: false),
      );
      expect(
        _descendants(menu).map((node) => node.label).where((l) => l.isNotEmpty),
        [
          'Cut, Command X',
          'Copy, Command C',
          'Paste, Command V',
          'Select all, Command A',
        ],
      );
      handle.dispose();
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('screen reader: the list reads as a menu named by the text '
        'actions label, each row ending with its keys elsewhere', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_themeHost(_list()));
      final menu = tester.getSemantics(find.bySemanticsLabel('Text actions'));
      expect(
        _descendants(menu).map((node) => node.label).where((l) => l.isNotEmpty),
        [
          'Cut, Control X',
          'Copy, Control C',
          'Paste, Control V',
          'Select all, Control A',
        ],
      );
      handle.dispose();
    }, variant: TargetPlatformVariant.only(TargetPlatform.windows));

    testWidgets('screen reader: a label prop names the list and each row as '
        'given', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _themeHost(_list(label: 'Edit text', cutLabel: 'Snip')),
      );
      expect(find.bySemanticsLabel('Edit text'), findsOneWidget);
      expect(find.text('Snip'), findsOneWidget);
      expect(find.text('Cut'), findsNothing);
      handle.dispose();
    });

    for (final platform in [TargetPlatform.macOS, TargetPlatform.android]) {
      testWidgets('target size: on ${platform.name} each list row is 32 px '
          'tall on a bar 148 px wide and 136 px tall, with no arrow', (
        tester,
      ) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(_themeHost(_list()));
        for (final label in ['Cut', 'Copy', 'Paste', 'Select all']) {
          expect(tester.getSize(_row(label)).height, 32);
        }
        expect(tester.getSize(_bar), const Size(148, 136));
        expect(_border(tester).tailSide, isNull);
      });
    }

    testWidgets('text scale: twice the text size shows no overflow and grows '
        'the list in height', (tester) async {
      Widget host(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: _themeHost(_list()),
      );
      await tester.pumpWidget(host(1));
      final normal = tester.getSize(_bar).height;
      await tester.pumpWidget(host(2));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_bar).height, greaterThan(normal));
    });

    /// The list with its key caps shown, on the page background.
    Widget listWithCaps({
      ThemeMode mode = ThemeMode.light,
      StratumHighContrastMode highContrast = StratumHighContrastMode.off,
    }) => _pageHost(
      ShortcutSetup(
        overrides: const {},
        hintVisibility: StratumShortcutHintVisibility.always,
        child: _list(onDismiss: _noop),
      ),
      mode: mode,
      highContrast: highContrast,
    );

    testWidgets('contrast and labels: the list text, its key caps, and its '
        'labeled tap targets pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(listWithCaps());
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      expect(find.byType(StratumShortcutGroup), findsWidgets);
      await expectLater(tester, meetsGuideline(_keyCapContrast));
      _expectIconsInLetterColor(tester);
      handle.dispose();
    });

    testWidgets('contrast in every theme: the list text and its key caps pass '
        'in every bundled theme', (tester) async {
      final handle = tester.ensureSemantics();
      for (final (mode, highContrast) in [
        (ThemeMode.light, StratumHighContrastMode.off),
        (ThemeMode.dark, StratumHighContrastMode.off),
        (ThemeMode.light, StratumHighContrastMode.on),
        (ThemeMode.dark, StratumHighContrastMode.on),
      ]) {
        await tester.pumpWidget(
          listWithCaps(mode: mode, highContrast: highContrast),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        expect(find.byType(StratumShortcutGroup), findsWidgets);
        await expectLater(tester, meetsGuideline(_keyCapContrast));
        _expectIconsInLetterColor(tester);
      }
      handle.dispose();
    });

    testWidgets('contrast in every theme: each list label paints at the text '
        'contrast minimum over the tooltip fill', (tester) async {
      for (final (mode, highContrast) in [
        (ThemeMode.light, StratumHighContrastMode.off),
        (ThemeMode.dark, StratumHighContrastMode.off),
        (ThemeMode.light, StratumHighContrastMode.on),
        (ThemeMode.dark, StratumHighContrastMode.on),
      ]) {
        await tester.pumpWidget(
          listWithCaps(mode: mode, highContrast: highContrast),
        );
        await tester.pumpAndSettle();
        final fill = _barFill(tester);
        for (final label in ['Cut', 'Copy', 'Paste', 'Select all']) {
          expect(
            _contrastOf(_labelColor(tester, label, fill), fill),
            greaterThanOrEqualTo(_textContrast),
            reason:
                '$label in ${mode.name}, high contrast ${highContrast.name}',
          );
        }
      }
    });

    testWidgets('contrast in every theme: the key caps draw glyphs for the '
        'contrast guideline to measure', (tester) async {
      await tester.pumpWidget(listWithCaps());
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(StratumShortcutGroup),
          matching: find.byType(RichText),
        ),
        findsNWidgets(4),
      );
    });

    testWidgets('screen reader: the list holds the menu role and each row the '
        'menu item role', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_themeHost(_list()));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Text actions')),
        matchesSemantics(
          label: 'Text actions',
          role: SemanticsRole.menu,
          hasEnabledState: false,
        ),
      );
      for (final label in ['Cut', 'Copy', 'Paste', 'Select all']) {
        expect(
          tester
              .getSemantics(find.bySemanticsLabel(RegExp('^$label(,|\$)')))
              .getSemanticsData()
              .role,
          SemanticsRole.menuItem,
          reason: label,
        );
      }
      handle.dispose();
    });

    testWidgets('keyboard and focus: the focused list row paints a ring and '
        'the idle rows paint none that matches it', (tester) async {
      await tester.pumpWidget(_keyboardHost(_list()));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(_focusedRow(tester), 'Copy');
      expect(_ring(tester, 'Copy'), isNot(isSameColorAs(_ring(tester, 'Cut'))));
      expect(
        _ring(tester, 'Copy'),
        isNot(isSameColorAs(_ring(tester, 'Paste'))),
      );
    });

    testWidgets('mouse cursor: a list row shows its row cursor and the bar '
        'none of its own', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(_themeHost(withCursorSentinel(_list())));
      final bar = tester.getRect(_bar);
      expect(
        await cursorAt(tester, bar.topLeft + const Offset(0.5, 0.5)),
        sentinelCursor,
      );
      expect(
        await cursorAt(tester, tester.getCenter(_row('Copy'))),
        enabledTapCursor,
      );
    });

    testWidgets('a list from items shows the key caps of the item shortcut '
        'a scope above declares, and declares none itself', (tester) async {
      final shortcut = StratumKeyboardShortcut(
        id: 'translate',
        keys: const [StratumKey.primary(), StratumKey.character('T')],
        onInvoked: _noop,
      );
      await tester.pumpWidget(
        _themeHost(
          ShortcutSetup(
            overrides: const {},
            hintVisibility: StratumShortcutHintVisibility.always,
            child: StratumShortcutScope(
              shortcuts: [shortcut],
              child: StratumSelectTooltip.items(
                layout: StratumSelectTooltipLayout.vertical,
                tailSide: null,
                items: [
                  StratumSelectTooltipItem(
                    action: StratumSelectTooltipAction.custom,
                    label: 'Translate',
                    onPressed: _noop,
                    shortcut: shortcut,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.byType(StratumShortcutGroup), findsOneWidget);
      expect(
        find.descendant(
          of: _subject,
          matching: find.byType(StratumShortcutScope),
        ),
        findsNothing,
      );
    });

    testWidgets('Escape with no onDismiss is left unhandled and reaches an '
        'ancestor', (tester) async {
      var reached = 0;
      await tester.pumpWidget(
        _keyboardHost(
          Focus(
            onKeyEvent: (_, event) {
              if (event is KeyDownEvent &&
                  event.logicalKey == LogicalKeyboardKey.escape) {
                reached++;
              }
              return KeyEventResult.ignored;
            },
            child: _list(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(reached, 1);
    });

    testWidgets('a custom label wider than the column draws with no '
        'overflow', (tester) async {
      await tester.pumpWidget(
        _themeHost(
          const StratumSelectTooltip.items(
            layout: StratumSelectTooltipLayout.vertical,
            tailSide: null,
            items: [
              StratumSelectTooltipItem(
                action: StratumSelectTooltipAction.custom,
                label: 'A very long custom action label that cannot fit',
                onPressed: _noop,
              ),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('a list never pages: a narrow screen keeps every row and '
        'draws no More', (tester) async {
      tester.view.physicalSize = const Size(200, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _themeHost(
          StratumSelectTooltip.items(
            layout: StratumSelectTooltipLayout.vertical,
            tailSide: null,
            items: [
              for (var i = 0; i < 8; i++)
                StratumSelectTooltipItem(
                  action: StratumSelectTooltipAction.custom,
                  label: 'Action $i',
                  onPressed: _noop,
                ),
            ],
          ),
        ),
      );
      expect(find.byType(MenuItemRow), findsNWidgets(8));
      expect(find.text('More'), findsNothing);
    });
  });

  group('StratumSelectTooltip list over a scrolling page', () {
    testWidgets('keyboard and focus: scroll keys in the list leave the page '
        'still', (tester) async {
      final page = ScrollController();
      addTearDown(page.dispose);
      // The page is the primary scroll view above the app, which a page key
      // from the root overlay falls back to once nothing nearer scrolls.
      await tester.pumpWidget(
        PrimaryScrollController(
          controller: page,
          child: MaterialApp(
            home: _themeHost(
              ListViewLayout.builder(
                controller: page,
                itemCount: 30,
                itemBuilder: (_, _) => const SizedBox(height: 100),
              ),
            ),
          ),
        ),
      );
      page.jumpTo(100);
      await tester.pumpAndSettle();
      // The root overlay, where a text field's context menu puts the list.
      final entry = OverlayEntry(
        builder: (_) => _themeHost(_list(onDismiss: _noop)),
      );
      addTearDown(entry.dispose);
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .overlay!
          .insert(entry);
      await tester.pumpAndSettle();
      expect(_focusedRow(tester), 'Cut');

      for (final key in [
        LogicalKeyboardKey.pageDown,
        LogicalKeyboardKey.pageUp,
        LogicalKeyboardKey.home,
        LogicalKeyboardKey.end,
      ]) {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
        expect(page.offset, 100, reason: key.keyLabel);
      }
      entry.remove();
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  });
}
