import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart'
    show DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart'
    show
        TargetPlatform,
        debugDefaultTargetPlatformOverride,
        defaultTargetPlatform;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled, StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/base/stateless_widget.dart';
import 'package:flutter_stratum_ui/src/components/common/button_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/l10n/stratum_labels.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/list_view_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/bottom_actions/stratum_bottom_actions_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_content.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon/stratum_icon_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_look.dart';
import 'package:flutter_stratum_ui/src/components/common/model/scrollbar/stratum_scrollbar_style.dart';
import 'package:flutter_stratum_ui/src/components/common/responsive/window_size_scope.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/control/bottom_actions/bottom_actions.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_item_row.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/menu_surface.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_icon.dart';
import 'package:flutter_stratum_ui/src/components/form/combobox/combobox.dart';
import 'package:flutter_stratum_ui/src/components/form/combobox/combobox_hug.dart'
    show ComboboxBoxMark;
import 'package:flutter_stratum_ui/src/components/form/common/clear_button.dart';
import 'package:flutter_stratum_ui/src/components/form/common/field_target.dart'
    show FieldTarget, FieldTargetHost, RenderFieldTarget, fieldTargetExtent;
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../common/fakes/announce_recorder.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../../common/fakes/late_font_face.dart';

/// A window of the tablet class, whose list the field shows beside it.
const _tablet = Size(800, 600);

const _label = 'City';
const _placeholder = 'Search cities';
const _helper = 'Helper words';
const _error = 'Error words';
const _warning = 'Warning words';
const _success = 'Success words';

const _cities = ['Amsterdam', 'Athens', 'Berlin', 'Bern', 'Bogota', 'Boston'];

/// A component given a window size, a theme mode, or both that shows [child].
class _Given extends StratumStatelessWidget {
  const new({super.windowSize, super.themeMode, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

final StratumLabels _en = lookupStratumLabels(const Locale('en'));

List<String> _matching(String query) => [
  for (final city in _cities)
    if (city.toLowerCase().contains(query.toLowerCase())) city,
];

FutureOr<Iterable<String>> _fromList(String query) =>
    query.isEmpty ? const [] : _matching(query);

FutureOr<Iterable<String>> _allCities(String query) => _cities;

Widget _combobox({
  FutureOr<Iterable<String>> Function(String query)? optionsBuilder,
  String? value,
  ValueChanged<String>? onSelected,
  ValueChanged<String>? onChanged,
  VoidCallback? onCleared,
  StratumIconContent? lead,
  StratumIconStyle leadStyle = StratumIconStyle.ghost,
  WidgetSize? size,
  String? placeholder = _placeholder,
  String? label = _label,
  String? helper,
  String? error,
  String? warning,
  String? success,
  StratumFieldStyle style = StratumFieldStyle.outline,
  bool disabled = false,
  double? customWidth,
  double? customHeight,
}) => StratumCombobox<String>(
  optionsBuilder: optionsBuilder ?? _fromList,
  value: value,
  onSelected: onSelected,
  onChanged: onChanged,
  onCleared: onCleared,
  lead: lead,
  leadStyle: leadStyle,
  size: size,
  placeholder: placeholder,
  label: label,
  helperText: helper,
  errorText: error,
  warningText: warning,
  successText: success,
  style: style,
  disabled: disabled,
  customWidth: customWidth,
  customHeight: customHeight,
);

/// [child] under an app-wide scrollbar [look].
Widget _underLook(StratumScrollbarLook look, Widget child) =>
    StratumComponentDefaults(
      styles: const {},
      parts: {StratumScrollbar: StratumScrollbarStyle(look: look)},
      child: child,
    );

/// The inset the open list's surface leaves around its rows.
double _surfaceGap(WidgetTester tester) {
  final theme = StratumTheme.of(tester.element(_list));
  final step = tester.widget<MenuItemRow>(find.byType(MenuItemRow).first).size;
  return menuSurfacePadding(theme, step);
}

/// A combobox that keeps the option it reports, as a parent does.
Widget _controlled({
  FutureOr<Iterable<String>> Function(String query)? optionsBuilder,
  String? initial,
  List<String>? log,
  VoidCallback? onCleared,
  WidgetSize? size,
}) {
  var current = initial;
  return StatefulBuilder(
    builder: (context, setState) => _combobox(
      optionsBuilder: optionsBuilder,
      value: current,
      onSelected: (next) {
        log?.add(next);
        setState(() => current = next);
      },
      onCleared: onCleared == null
          ? null
          : () {
              onCleared();
              setState(() => current = null);
            },
      size: size,
    ),
  );
}

/// [child] centered under a theme, a text direction, and the overlay the
/// editable text and the list ask for.
Widget _host(
  Widget child, {
  StratumThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) => themedHost(
  Overlay.wrap(child: Center(child: child)),
  theme: theme,
  textDirection: textDirection,
);

/// [child] under the app's default Tab key and text editing keys, in a
/// focused scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child) => _host(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: DefaultTextEditingShortcuts(
        child: FocusScope(autofocus: true, child: child),
      ),
    ),
  ),
);

/// [child] in a light app whose theme set holds the package default's light
/// and dark data.
Widget _lightAppHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Overlay.wrap(child: Center(child: child)),
  ),
);

/// [child] under the package default's high-contrast light theme.
Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Overlay.wrap(child: Center(child: child)),
  ),
);

/// [child] on the page background of [theme], else [fakeTheme].
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return _host(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

/// The body text size of [data]'s Material theme where [context] sits, for
/// [windowSize]; `Theme.of` localizes the text theme, so a test compares one
/// slot's size.
double? _bodySizeOf(
  StratumThemeData data,
  BuildContext context,
  WindowSize windowSize,
) => data
    .toThemeData(
      locale:
          Localizations.maybeLocaleOf(context) ??
          View.of(context).platformDispatcher.locale,
      windowSize: windowSize,
      textScaler: MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling,
    )
    .textTheme
    .bodyMedium
    ?.fontSize;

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

Finder get _subject => find.byType(StratumCombobox<String>);

const _glyphLead = StratumIconContent.icon(PhosphorIconsRegular.mapPin);

Finder get _lead =>
    find.descendant(of: _subject, matching: find.byType(StratumIcon));
Finder get _editable =>
    find.descendant(of: _subject, matching: find.byType(EditableText));

/// The whole field: the input box and the arrow button.
Finder get _box =>
    find.descendant(of: _subject, matching: find.byType(ComboboxBoxMark));

/// The input box, which draws the fill, the border, and the ring.
Finder get _input =>
    find.descendant(of: _subject, matching: find.byType(ContainerLayout)).first;
Finder get _list => find.byType(ListViewLayout);
Finder get _arrow => find.ancestor(
  of: find.descendant(of: _subject, matching: find.byType(StratumCaret)),
  matching: find.byType(StratumInkWell),
);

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

Finder get _spinner => find.byType(StratumSpinnerIndeterminate);
Finder _row(String text) =>
    find.descendant(of: _list, matching: find.text(text));

/// The radio dots the rows draw: one per row that is the pick.
Finder get _dot => find.descendant(
  of: _list,
  matching: find.byWidgetPredicate(
    (w) => w is RadioGroup<bool> && (w.groupValue ?? false),
  ),
);
Finder get _clear => find.byWidgetPredicate(
  (w) => w is Icon && w.icon == PhosphorIconsFill.xCircle,
);

String _text(WidgetTester tester) =>
    tester.widget<EditableText>(_editable).controller.text;

/// Taps the clear button and lets the press land: on web that takes one more
/// event-loop turn, which a pump with no duration never runs.
Future<void> _pressClear(WidgetTester tester) async {
  await tester.tap(_clear);
  await tester.pump(Duration.zero);
}

/// Types [text] into the field, then lets the options settle.
Future<void> _type(WidgetTester tester, String text) async {
  await tester.enterText(_editable, text);
  await _frames(tester);
}

/// Lets the options arrive and the list show, with no time passing.
Future<void> _frames(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump();
  }
}

/// How opaque the list is: every fade above it, multiplied.
double _popupOpacity(WidgetTester tester) {
  var opacity = 1.0;
  for (final fade in tester.widgetList<FadeTransition>(
    find.ancestor(of: _list, matching: find.byType(FadeTransition)),
  )) {
    opacity *= fade.opacity.value;
  }
  for (final fade in tester.widgetList<Opacity>(
    find.ancestor(of: _list, matching: find.byType(Opacity)),
  )) {
    opacity *= fade.opacity;
  }
  return opacity;
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await _frames(tester);
}

/// Presses [key] while Alt is held.
Future<void> _altKey(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
  await tester.sendKeyEvent(key);
  await tester.sendKeyUpEvent(LogicalKeyboardKey.altLeft);
  await _frames(tester);
}

/// The texts the list shows, in order.
List<String> _rows(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(of: _list, matching: find.byType(Text)),
  ))
    text.data!,
];

/// The WCAG contrast ratio of [ink], laid over the opaque [page].
double _contrast(Color ink, Color page) {
  final shown = Color.alphaBlend(ink, page).computeLuminance();
  final back = page.computeLuminance();
  final lighter = shown > back ? shown : back;
  final darker = shown > back ? back : shown;
  return (lighter + 0.05) / (darker + 0.05);
}

/// The fill the box paints, as its decorated box shows it.
Color _fill(WidgetTester tester) {
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: _box, matching: find.byType(DecoratedBox)),
  )) {
    final decoration = box.decoration;
    if (decoration is StyleDecoration && decoration.color != null) {
      return decoration.color!;
    }
  }
  throw StateError('The box paints no fill.');
}

/// The color of the focus ring painted around the box, the last
/// `drawDRRect` under it.
Color _ringColor(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(of: _subject, matching: find.byType(DecoratedBox)).first,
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

/// The ring the row whose text is [text] draws for the keyboard highlight: the
/// outermost one in its Menu row, never the tap surface's own.
Finder _ringOf(String text) => find
    .descendant(
      of: find
          .ancestor(of: _row(text), matching: find.byType(MenuItemRow))
          .first,
      matching: find.byType(StratumFocusBorder),
    )
    .first;

/// The colors of the visible rings the row [text] paints; an idle row paints
/// its ring fully transparent.
List<Color> _rowRings(WidgetTester tester, String text) {
  final rings = <Color>[];
  expect(
    tester.renderObject(_ringOf(text)),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        final color = arguments.whereType<Paint>().single.color;
        if (color.a > 0) rings.add(color);
      }
      return true;
    }),
  );
  return rings;
}

/// Whether the row [text] is the highlighted one.
bool _isHighlighted(WidgetTester tester, String text) =>
    tester
        .widget<MenuItemRow>(
          find
              .ancestor(of: _row(text), matching: find.byType(MenuItemRow))
              .first,
        )
        .isHighlighted ==
    true;

/// Whether the focus border of the row [text] shows its focused ring.
bool _showsRing(WidgetTester tester, String text) =>
    tester.widget<StratumFocusBorder>(_ringOf(text)).state ==
    FullWidgetState.focused;

/// An option type with no value equality: each instance differs.
class _Plain {
  new(this.name);

  final String name;
}

/// [child] under the default English localizations the text selection menu
/// reads its labels from.
Widget _localized(Widget child) => Localizations(
  locale: const Locale('en'),
  delegates: const [
    DefaultWidgetsLocalizations.delegate,
    DefaultMaterialLocalizations.delegate,
    DefaultCupertinoLocalizations.delegate,
  ],
  child: child,
);

void main() {
  test('custom height: a height under 24 px does not build', () {
    expect(() => _combobox(customHeight: 20), throwsAssertionError);
  });

  for (final (size, noIcon, withIcon) in [
    (WidgetSize.large, 18.0, 42.0),
    (WidgetSize.medium, 14.0, 34.0),
    (WidgetSize.small, 10.0, 26.0),
  ]) {
    for (final direction in TextDirection.values) {
      testWidgets('text start: ${size.name} starts the placeholder $noIcon px '
          'in without an icon and $withIcon px in after one, '
          '${direction.name}', (tester) async {
        final isLtr = direction == TextDirection.ltr;
        double textStart() => isLtr
            ? tester.getTopLeft(find.text(_placeholder)).dx -
                  tester.getTopLeft(_box).dx
            : tester.getTopRight(_box).dx -
                  tester.getTopRight(find.text(_placeholder)).dx;

        await tester.pumpWidget(
          _host(_combobox(size: size), textDirection: direction),
        );
        expect(textStart(), noIcon);

        await tester.pumpWidget(
          _host(
            _combobox(size: size, lead: _glyphLead),
            textDirection: direction,
          ),
        );
        await tester.pumpAndSettle();
        expect(textStart(), withIcon);
      });
    }
  }

  group('StratumCombobox disabled look', () {
    final tokens = fakeTheme.color;
    Finder caret() =>
        find.descendant(of: _subject, matching: find.byType(StratumCaret));

    testWidgets('disabled: the whole field fades once at the theme disabled '
        'opacity', (tester) async {
      final ink = tokens.text.defaults;
      Widget field({required StratumFieldStyle style, String? value}) => _host(
        _combobox(
          style: style,
          value: value,
          helper: 'Helper words',
          lead: _glyphLead,
          onCleared: () {},
          disabled: true,
        ),
      );
      for (final (style, fill) in [
        (StratumFieldStyle.outline, tokens.background.control.inputOutlined),
        (StratumFieldStyle.shaded, tokens.background.control.inputShaded),
      ]) {
        await tester.pumpWidget(field(style: style, value: 'Bern'));
        await tester.pumpAndSettle();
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
          fakeTheme.opacity.disabled,
        );
        for (final part in [
          _box,
          _lead,
          _editable,
          caret(),
          find.byType(ClearButton),
          find.text(_label),
          find.text('Helper words'),
        ]) {
          expect(_opacityAbove(tester, part), fakeTheme.opacity.disabled);
        }
        expect(
          tester.widget<ContainerLayout>(_input).style!.backgroundColor,
          fill,
          reason: style.name,
        );
        final editable = tester.widget<EditableText>(_editable);
        expect(editable.style.color, ink.primary);
        expect(editable.cursorColor, ink.primary);
        expect(
          tester.widget<StratumCaret>(caret()).customColor,
          tokens.icon.defaults.secondary,
        );
        expect(
          tester.widget<StratumIcon>(_lead).customStyle?.foreground,
          tokens.icon.defaults.secondary,
        );

        await tester.pumpWidget(field(style: style));
        await tester.pumpAndSettle();
        expect(
          tester.widget<Text>(find.text(_placeholder)).style!.color,
          ink.secondary,
        );
      }
    });

    testWidgets('disabled combobox: the arrow button keeps its rest fill '
        'and secondary caret under the pointer', (tester) async {
      Color? drawn() => tester
          .widget<ContainerLayout>(
            find
                .descendant(of: _arrow, matching: find.byType(ContainerLayout))
                .first,
          )
          .style!
          .backgroundColor;
      Color? caretInk() => tester.widget<StratumCaret>(caret()).customColor;

      for (final style in StratumFieldStyle.values) {
        for (final ownFade in [true, false]) {
          Widget field({required bool disabled}) => _host(
            StratumDisabled(
              disabled: disabled,
              dims: ownFade,
              child: _combobox(style: style),
            ),
          );
          final reason = '${style.name}, ancestor fades: $ownFade';
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(field(disabled: false));
          await tester.pumpAndSettle();
          final rest = drawn();

          await tester.pumpWidget(field(disabled: true));
          await tester.pumpAndSettle();
          expect(drawn(), rest, reason: reason);
          expect(caretInk(), tokens.icon.defaults.secondary, reason: reason);

          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(location: Offset.zero);
          await mouse.moveTo(tester.getCenter(_arrow));
          await tester.pumpAndSettle();
          expect(drawn(), rest, reason: reason);
          await mouse.down(tester.getCenter(_arrow));
          await tester.pump(const Duration(milliseconds: 200));
          expect(drawn(), rest, reason: reason);
          await mouse.up();
          await mouse.removePointer();
        }
      }
    });

    testWidgets('a disabled field inside a disabled card fades once', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          StratumDisabled(
            disabled: true,
            child: _combobox(value: 'Bern', disabled: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(_opacityAbove(tester, _editable), fakeTheme.opacity.disabled);
    });

    testWidgets('toggling disabled keeps the typed text and the open-able '
        'list', (tester) async {
      Widget field({required bool disabled}) =>
          _host(_combobox(disabled: disabled));
      await tester.pumpWidget(field(disabled: false));
      await tester.enterText(_editable, 'Be');
      await _frames(tester);
      expect(_opacityAbove(tester, _editable), 1);

      await tester.pumpWidget(field(disabled: true));
      await tester.pumpAndSettle();
      expect(_text(tester), 'Be');
      expect(_opacityAbove(tester, _editable), fakeTheme.opacity.disabled);

      await tester.pumpWidget(field(disabled: false));
      await tester.pumpAndSettle();
      expect(_text(tester), 'Be');
      expect(_opacityAbove(tester, _editable), 1);
      await tester.tap(_arrow);
      await tester.pumpAndSettle();
      expect(_list, findsOneWidget);
    });

    testWidgets('under a fading ancestor each part takes that one fade and no '
        'ink of its own', (tester) async {
      await tester.pumpWidget(
        _host(
          StratumDisabled(disabled: true, child: _combobox(lead: _glyphLead)),
        ),
      );

      expect(
        tester.widget<Text>(find.text(_placeholder)).style!.color,
        isNot(tokens.text.defaults.tertiary),
      );
      expect(
        tester.widget<StratumCaret>(caret()).customColor,
        tokens.icon.defaults.secondary,
      );
      expect(_opacityAbove(tester, caret()), fakeTheme.opacity.disabled);
      expect(_opacityAbove(tester, _lead), fakeTheme.opacity.disabled);
    });
  });

  for (final style in StratumFieldStyle.values) {
    testWidgets('arrow: the ${style.name} caret takes the secondary icon '
        'ink', (tester) async {
      await tester.pumpWidget(_host(_combobox(style: style)));

      expect(
        tester
            .widget<StratumCaret>(
              find.descendant(
                of: _subject,
                matching: find.byType(StratumCaret),
              ),
            )
            .customColor,
        fakeTheme.color.icon.defaults.secondary,
      );
    });
  }

  testWidgets('caret: it draws 1 point wide', (tester) async {
    await tester.pumpWidget(_host(_combobox()));
    expect(
      tester.state<EditableTextState>(_editable).renderEditable.cursorWidth,
      1,
    );
    expect(
      tester.state<EditableTextState>(_editable).renderEditable.cursorHeight,
      18,
    );
  });

  testWidgets('custom height: 24 px builds and draws a 24 px box', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_combobox(customHeight: 24)));
    expect(tester.getSize(_box).height, 24);
  });

  testWidgets(
    'custom height: at 24 px on Android a spinner, the clear button, and the '
    'arrow fit with tap areas no taller than the box',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        _host(
          _combobox(
            value: 'Bern',
            customHeight: 24,
            onCleared: () {},
            optionsBuilder: (_) => Completer<Iterable<String>>().future,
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

  group('StratumCombobox', () {
    testWidgets('list: typing shows the matching rows and tapping one picks '
        'exactly that one, once', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(_host(_controlled(log: log)));
      await tester.pumpAndSettle();
      expect(_list, findsNothing);

      await _type(tester, 'be');
      expect(_rows(tester), ['Berlin', 'Bern']);

      await tester.tap(_row('Bern'));
      await tester.pump();
      expect(log, ['Bern']);
      expect(_text(tester), 'Bern');
      await tester.pumpAndSettle();
      expect(_list, findsNothing);
      final field = tester.widget<EditableText>(_editable);
      expect(field.focusNode.hasFocus, isTrue);
      expect(
        field.controller.selection,
        const TextSelection.collapsed(offset: 4),
      );
    });

    testWidgets('keys: Enter with the list closed keeps focus in the field', (
      tester,
    ) async {
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await tester.tap(_editable);
      await _type(tester, 'be');
      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_list, findsNothing);

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(tester.widget<EditableText>(_editable).focusNode.hasFocus, isTrue);
      expect(_text(tester), 'be');
    });

    testWidgets('keys: Alt+Down opens a closed list', (tester) async {
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await tester.tap(_editable);
      await _type(tester, 'be');
      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_list, findsNothing);

      await _altKey(tester, LogicalKeyboardKey.arrowDown);
      expect(_rows(tester), ['Berlin', 'Bern']);
      expect(_isHighlighted(tester, 'Berlin'), isTrue);
    });

    testWidgets('keys: Alt+Up closes the list and keeps the text and focus', (
      tester,
    ) async {
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await tester.tap(_editable);
      await _type(tester, 'be');
      expect(_list, findsOneWidget);

      await _altKey(tester, LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(_list, findsNothing);
      expect(_text(tester), 'be');
      expect(tester.widget<EditableText>(_editable).focusNode.hasFocus, isTrue);
    });

    testWidgets('keys: Up Arrow on a closed list opens it with the last row '
        'highlighted', (tester) async {
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await tester.tap(_editable);
      await _type(tester, 'be');
      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_list, findsNothing);

      await _key(tester, LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(_rows(tester), ['Berlin', 'Bern']);
      expect(_isHighlighted(tester, 'Bern'), isTrue);
    });

    testWidgets('list: the row text comes from displayStringForOption', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          StratumCombobox<String>(
            optionsBuilder: _fromList,
            displayStringForOption: (city) => city.toUpperCase(),
            label: _label,
          ),
        ),
      );
      await _type(tester, 'be');
      expect(_rows(tester), ['BERLIN', 'BERN']);
      await tester.tap(_row('BERN'));
      await tester.pump();
      expect(_text(tester), 'BERN');
    });

    testWidgets('no results: text no option matches shows one row read from '
        'the label lookup', (tester) async {
      await tester.pumpWidget(_host(_combobox()));
      await _type(tester, 'zzz');
      expect(_rows(tester), [_en.noResultsLabel]);
    });

    testWidgets('list: tapping the row that is already picked closes the list '
        'and picks nothing again', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(_host(_controlled(log: log)));
      await _type(tester, 'bern');
      await tester.tap(_row('Bern'));
      await _frames(tester);
      expect(log, ['Bern']);

      await tester.tap(_arrow);
      await _frames(tester);
      expect(_list, findsOneWidget);
      await tester.tap(_row('Bern'));
      await _frames(tester);
      await tester.pumpAndSettle();
      expect(_list, findsNothing);
      expect(log, ['Bern']);
    });

    testWidgets('popup fade: a closed list is still painted mid-fade and '
        'gone once the fade settles', (tester) async {
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await tester.tap(_editable);
      await _type(tester, 'be');
      await tester.pumpAndSettle();
      expect(_popupOpacity(tester), 1.0);

      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(_list, findsOneWidget);
      expect(_popupOpacity(tester), allOf(greaterThan(0.0), lessThan(1.0)));

      await tester.pumpAndSettle();
      await tester.pumpAndSettle();
      expect(_list, findsNothing);
    });

    testWidgets('popup fade: under reduced motion a closed list is gone after '
        'one pump', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: _tablet, disableAnimations: true),
          child: _keyboardHost(_controlled()),
        ),
      );
      await tester.tap(_editable);
      await _type(tester, 'be');
      expect(_list, findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(_list, findsNothing);
    });

    testWidgets('popup fade: flipping reduced motion while the list is open '
        'paints one popup', (tester) async {
      Widget host({required bool reduced}) => MediaQuery(
        data: MediaQueryData(size: _tablet, disableAnimations: reduced),
        child: _keyboardHost(_controlled()),
      );
      await tester.pumpWidget(host(reduced: false));
      await tester.tap(_editable);
      await _type(tester, 'be');
      await tester.pumpAndSettle();
      expect(_list, findsOneWidget);

      await tester.pumpWidget(host(reduced: true));
      await _frames(tester);
      expect(_list, findsOneWidget);
      await tester.pumpWidget(host(reduced: false));
      await _frames(tester);
      expect(_list, findsOneWidget);
    });

    testWidgets('failing answer: a builder that throws at once stops the '
        'spinner, shows no rows, and is reported', (tester) async {
      final pending = Completer<Iterable<String>>();
      await tester.pumpWidget(
        _host(
          _combobox(
            optionsBuilder: (query) {
              if (query == 'b') return pending.future;
              if (query == 'be') throw StateError('boom');
              return const <String>[];
            },
          ),
        ),
      );
      await _type(tester, 'b');
      expect(_spinner, findsOneWidget);
      await _type(tester, 'be');
      expect(_spinner, findsNothing);
      expect(_list, findsNothing);
      expect(tester.takeException(), isA<StateError>());
      pending.complete(const []);
      await _frames(tester);
    });

    testWidgets('builder: moving the caret asks once and announces loading '
        'once', (tester) async {
      final announced = announceRecorder(tester);
      var calls = 0;
      final completer = Completer<Iterable<String>>();
      await tester.pumpWidget(
        _host(
          _combobox(
            optionsBuilder: (_) {
              calls++;
              return completer.future;
            },
          ),
        ),
      );
      await tester.tap(_editable);
      await _frames(tester);
      await _type(tester, 'be');
      final asked = calls;

      for (final offset in [0, 1, 2]) {
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: 'be',
            selection: TextSelection.collapsed(offset: offset),
          ),
        );
        await _frames(tester);
      }
      expect(calls, asked);
      expect(announced.where((m) => m == _en.loadingLabel), hasLength(1));
      completer.complete(const []);
      await _frames(tester);
    });

    testWidgets('builder: after a pick a caret move asks nothing and '
        'announces nothing', (tester) async {
      final announced = announceRecorder(tester);
      var calls = 0;
      await tester.pumpWidget(
        _host(
          _controlled(
            optionsBuilder: (query) {
              calls++;
              return _matching(query);
            },
          ),
        ),
      );
      await _type(tester, 'bern');
      await tester.tap(_row('Bern'));
      await _frames(tester);
      await tester.pumpAndSettle();
      final asked = calls;
      final spoken = announced.length;

      for (final offset in [0, 2]) {
        tester.testTextInput.updateEditingValue(
          TextEditingValue(
            text: 'Bern',
            selection: TextSelection.collapsed(offset: offset),
          ),
        );
        await _frames(tester);
      }
      expect(calls, asked);
      expect(announced, hasLength(spoken));
    });

    testWidgets('stale answer: an older answer to the same text as the newest '
        'question leaves the spinner and the announcements alone', (
      tester,
    ) async {
      final announced = announceRecorder(tester);
      final completers = <Completer<Iterable<String>>>[];
      await tester.pumpWidget(
        _host(
          _combobox(
            optionsBuilder: (_) {
              final completer = Completer<Iterable<String>>();
              completers.add(completer);
              return completer.future;
            },
          ),
        ),
      );
      await tester.tap(_editable);
      await _frames(tester);
      final before = completers.length;
      await _type(tester, 'b');
      await _type(tester, 'be');
      await _type(tester, 'b');
      expect(completers.length, before + 3);

      completers[before].complete(['Berlin']);
      await _frames(tester);
      expect(_spinner, findsOneWidget);
      expect(announced.where((m) => m == _en.resultCountLabel(1)), isEmpty);

      completers[before + 2].complete(['Berlin', 'Bern']);
      await _frames(tester);
      expect(_spinner, findsNothing);
      expect(announced.last, _en.resultCountLabel(2));
      completers[before + 1].complete(const []);
      await _frames(tester);
    });

    testWidgets('announcement: refocusing the field with the same list '
        'announces its count again', (tester) async {
      final announced = announceRecorder(tester);
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              _combobox(),
              Focus(
                focusNode: other,
                child: const SizedBox(width: 20, height: 20),
              ),
            ],
          ),
        ),
      );
      await tester.tap(_editable);
      await _frames(tester);
      await _type(tester, 'be');
      expect(
        announced.where((m) => m == _en.resultCountLabel(2)),
        hasLength(1),
      );

      other.requestFocus();
      await _frames(tester);
      await tester.pumpAndSettle();
      await tester.pumpAndSettle();
      expect(_list, findsNothing);
      await tester.tap(_editable);
      await _frames(tester);
      expect(
        announced.where((m) => m == _en.resultCountLabel(2)),
        hasLength(2),
      );
    });

    testWidgets('list: a long answer builds only the rows in view', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _combobox(
            optionsBuilder: (_) => [for (var i = 0; i < 10000; i++) 'City $i'],
          ),
        ),
      );
      await tester.tap(_arrow);
      await _frames(tester);
      final built = find.descendant(
        of: _list,
        matching: find.byType(StratumInkWell),
      );
      expect(built, findsWidgets);
      expect(built.evaluate().length, lessThan(30));
    });

    testWidgets('failing answer: the spinner stops, the list stays closed, and '
        'the error is reported', (tester) async {
      await tester.pumpWidget(
        _host(
          _combobox(
            optionsBuilder: (query) => query.isEmpty
                ? const <String>[]
                : Future<Iterable<String>>.error(StateError('boom')),
          ),
        ),
      );
      await _type(tester, 'be');
      expect(_spinner, findsNothing);
      await tester.pumpAndSettle();
      expect(_list, findsNothing);
      expect(tester.takeException(), isA<StateError>());
    });

    testWidgets('value: a value that changes to null while the user has typed '
        'empties the field', (tester) async {
      await tester.pumpWidget(_host(_combobox(value: 'Berlin')));
      await _type(tester, 'Berl');
      await tester.pumpWidget(_host(_combobox()));
      await _frames(tester);
      expect(_text(tester), '');
    });

    testWidgets('value: a null the parent sets in its own onChanged keeps '
        'what the user is typing', (tester) async {
      String? current = 'Berlin';
      await tester.pumpWidget(
        _host(
          StatefulBuilder(
            builder: (context, setState) => _combobox(
              value: current,
              onChanged: (_) => setState(() => current = null),
            ),
          ),
        ),
      );
      await _type(tester, 'Berl');
      expect(current, isNull);
      expect(_text(tester), 'Berl');
    });

    testWidgets('no results: the row picks nothing', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(_host(_combobox(onSelected: log.add)));
      await _type(tester, 'zzz');
      await tester.tap(_row(_en.noResultsLabel));
      await tester.pump();
      expect(log, isEmpty);
      expect(_text(tester), 'zzz');
    });

    testWidgets('no results: the row reads in the language of the app', (
      tester,
    ) async {
      await tester.pumpWidget(
        Localizations(
          locale: const Locale('th'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: _host(_combobox()),
        ),
      );
      await _type(tester, 'zzz');
      expect(_rows(tester), [
        lookupStratumLabels(const Locale('th')).noResultsLabel,
      ]);
    });

    testWidgets('loading: the spinner takes the arrow slot, the box keeps its '
        'width, and a tap there opens no list', (tester) async {
      final completer = Completer<Iterable<String>>();
      await tester.pumpWidget(
        _host(
          _combobox(
            optionsBuilder: (query) =>
                query.isEmpty ? const ['Bern'] : completer.future,
          ),
        ),
      );
      final idleSlot = tester.getRect(_arrow);

      await tester.tap(_editable);
      await tester.pump();
      await _type(tester, 'b');
      final slot = find.ancestor(
        of: _spinner,
        matching: find.byType(StratumInkWell),
      );
      expect(_arrow, findsNothing);
      expect(tester.getSize(slot).width, idleSlot.width);
      await tester.tapAt(tester.getCenter(slot));
      await _frames(tester);
      expect(_list, findsNothing);

      completer.complete(['Bern']);
      await _frames(tester);
      expect(_spinner, findsNothing);
      expect(_arrow, findsOneWidget);
      final shownBefore = _list.evaluate().isNotEmpty;
      await tester.tap(_arrow);
      await _frames(tester);
      expect(_list.evaluate().isNotEmpty, !shownBefore);
    });

    testWidgets('loading: a field with no custom width keeps the same box '
        'width loading and not loading', (tester) async {
      await tester.pumpWidget(
        _host(
          _controlled(
            initial: 'Bern',
            optionsBuilder: (_) => Completer<Iterable<String>>().future,
          ),
        ),
      );
      final idle = tester.getSize(_box).width;
      await tester.enterText(_editable, 'Berne');
      await tester.enterText(_editable, 'Bern');
      await tester.pump();
      expect(_spinner, findsOneWidget);
      expect(tester.getSize(_box).width, idle);
    });

    testWidgets('loading: right to left, the spinner sits in the arrow slot '
        'at the start side', (tester) async {
      await tester.pumpWidget(
        _host(
          _combobox(
            optionsBuilder: (_) => Completer<Iterable<String>>().future,
          ),
          textDirection: TextDirection.rtl,
        ),
      );
      final editableX = tester.getCenter(_editable).dx;
      await _type(tester, 'b');
      expect(_spinner, findsOneWidget);
      expect(tester.getCenter(_spinner).dx, lessThan(editableX));
    });

    testWidgets('loading: a pending future shows the spinner and announces '
        'the loading label once', (tester) async {
      final announced = announceRecorder(tester);
      final completer = Completer<Iterable<String>>();
      await tester.pumpWidget(
        _host(_combobox(optionsBuilder: (_) => completer.future)),
      );
      expect(_spinner, findsNothing);

      await tester.tap(_editable);
      await tester.pump();
      await _type(tester, 'be');
      expect(_spinner, findsOneWidget);
      expect(announced.where((m) => m == _en.loadingLabel), hasLength(1));

      completer.complete(['Berlin']);
      await _frames(tester);
      expect(_spinner, findsNothing);
      expect(_rows(tester), ['Berlin']);
    });

    testWidgets('loading: the spinner hides from a screen reader', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final completer = Completer<Iterable<String>>();
      await tester.pumpWidget(
        _host(_combobox(optionsBuilder: (_) => completer.future)),
      );
      await _type(tester, 'be');
      expect(
        find.descendant(
          of: find.byType(StratumSpinnerIndeterminate),
          matching: find.byType(ExcludeSemantics),
        ),
        findsWidgets,
      );
      completer.complete(const []);
      await tester.pump();
      handle.dispose();
    });

    testWidgets('stale answer: a slower answer to an older text never '
        'replaces the answer to a newer one', (tester) async {
      final completers = <String, Completer<Iterable<String>>>{};
      await tester.pumpWidget(
        _host(
          _combobox(
            optionsBuilder: (query) =>
                (completers[query] = Completer<Iterable<String>>()).future,
          ),
        ),
      );
      await tester.tap(_editable);
      await tester.pump();
      await _type(tester, 'b');
      await _type(tester, 'be');
      expect(completers.keys, containsAll(['b', 'be']));

      completers['be']!.complete(['Berlin', 'Bern']);
      await _frames(tester);
      expect(_rows(tester), ['Berlin', 'Bern']);

      completers['b']!.complete(_cities);
      await _frames(tester);
      expect(_rows(tester), ['Berlin', 'Bern']);
      expect(_spinner, findsNothing);
    });

    testWidgets('keys: Up and Down move the highlighted row while the field '
        'keeps focus', (tester) async {
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await tester.tap(_editable);
      await _type(tester, 'b');
      expect(_isHighlighted(tester, 'Berlin'), isTrue);

      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_isHighlighted(tester, 'Bern'), isTrue);
      expect(_isHighlighted(tester, 'Berlin'), isFalse);
      expect(tester.widget<EditableText>(_editable).focusNode.hasFocus, isTrue);

      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(_isHighlighted(tester, 'Berlin'), isTrue);
    });

    testWidgets('keys: Enter picks the highlighted row', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(_keyboardHost(_controlled(log: log)));
      await tester.tap(_editable);
      await _type(tester, 'b');
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(log, ['Bern']);
      expect(_text(tester), 'Bern');
      await tester.pumpAndSettle();
      expect(_list, findsNothing);
    });

    testWidgets('pointer: hovering a row moves the highlight to it, and '
        'Enter then picks the hovered row', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(_keyboardHost(_controlled(log: log)));
      await tester.tap(_editable);
      await _type(tester, 'b');
      expect(_isHighlighted(tester, 'Berlin'), isTrue);

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(_row('Bogota')));
      await _frames(tester);
      expect(_isHighlighted(tester, 'Bogota'), isTrue);
      expect(_isHighlighted(tester, 'Berlin'), isFalse);

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(log, ['Bogota']);
    });

    testWidgets('keys: Esc closes the list and keeps the typed text', (
      tester,
    ) async {
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await tester.tap(_editable);
      await _type(tester, 'be');
      expect(_list, findsOneWidget);

      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_list, findsNothing);
      expect(_text(tester), 'be');
    });

    testWidgets('keys: Esc goes to the input method while text is being '
        'composed, so the list stays open', (tester) async {
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await tester.tap(_editable);
      await _type(tester, 'be');
      expect(_list, findsOneWidget);
      final controller = tester.widget<EditableText>(_editable).controller;
      controller.value = controller.value.copyWith(
        composing: const TextRange(start: 0, end: 2),
      );

      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_list, findsOneWidget);
    });

    testWidgets('keys: Down Arrow on the focused field opens a closed list', (
      tester,
    ) async {
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await tester.tap(_editable);
      await _type(tester, 'be');
      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_list, findsNothing);

      await _key(tester, LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_rows(tester), ['Berlin', 'Bern']);
    });

    testWidgets('keys: Down Arrow opens the list of a field that never '
        'changed its text', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [_combobox(optionsBuilder: (_) => _cities)],
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await tester.pump();
      expect(_list, findsOneWidget);
    });

    testWidgets('keys: Tab skips the arrow button and leaves the field', (
      tester,
    ) async {
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              _combobox(),
              Focus(
                focusNode: other,
                child: const SizedBox(width: 20, height: 20),
              ),
            ],
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(tester.widget<EditableText>(_editable).focusNode.hasFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(other.hasFocus, isTrue);
    });

    testWidgets('arrow button: a press opens the list of every option and '
        'a second press closes it', (tester) async {
      await tester.pumpWidget(_host(_combobox(optionsBuilder: (_) => _cities)));
      await tester.tap(_arrow);
      await _frames(tester);
      // The Menu rows are taller, so the last ones wait below the popup's
      // tallest.
      final shown = _rows(tester);
      expect(shown.length, greaterThanOrEqualTo(4));
      expect(shown, _cities.take(shown.length));
      expect(tester.widget<EditableText>(_editable).focusNode.hasFocus, isTrue);

      await tester.tap(_arrow);
      await tester.pump();
      await tester.pumpAndSettle();
      expect(_list, findsNothing);
    });

    testWidgets('leaving: unmatched text stays and picks nothing', (
      tester,
    ) async {
      final log = <String>[];
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              _controlled(log: log),
              Focus(
                focusNode: other,
                child: const SizedBox(width: 20, height: 20),
              ),
            ],
          ),
        ),
      );
      await tester.tap(_editable);
      await _type(tester, 'zzz');
      other.requestFocus();
      await _frames(tester);
      expect(_text(tester), 'zzz');
      expect(log, isEmpty);
      await tester.pumpAndSettle();
      expect(_list, findsNothing);
    });

    testWidgets('announcement: a changed list announces its count and a '
        'change to nothing announces no results', (tester) async {
      final announced = announceRecorder(tester);
      await tester.pumpWidget(_host(_combobox()));
      await tester.tap(_editable);
      await tester.pump();

      await _type(tester, 'b');
      expect(announced, [_en.resultCountLabel(4)]);

      await _type(tester, 'be');
      expect(announced.last, _en.resultCountLabel(2));

      await _type(tester, 'zzz');
      expect(announced.last, _en.noResultsLabel);
      expect(announced, hasLength(3));
    });

    testWidgets('announcement: one match reads as a singular count', (
      tester,
    ) async {
      final announced = announceRecorder(tester);
      await tester.pumpWidget(_host(_combobox()));
      await tester.tap(_editable);
      await tester.pump();
      await _type(tester, 'ath');
      expect(announced, ['1 result']);
    });

    testWidgets('picked: the row shows a radio dot and reads as selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_controlled(initial: 'Bern', optionsBuilder: (_) => _cities)),
      );
      await tester.tap(_arrow);
      await _frames(tester);

      expect(_dot, findsOneWidget);
      expect(
        find.descendant(
          of: find.ancestor(of: _dot, matching: find.byType(MenuItemRow)).first,
          matching: find.text('Bern'),
        ),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(_row('Bern')),
        isSemantics(
          label: 'Bern',
          isSelected: true,
          hasSelectedState: true,
          hasCheckedState: false,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(_row('Bern')).getSemanticsData().role,
        SemanticsRole.none,
      );
      expect(
        tester
            .getSemantics(_row('Berlin'))
            .getSemanticsData()
            .flagsCollection
            .isSelected,
        isNot(isTrue),
      );
      handle.dispose();
    });

    testWidgets('picked: with no pick no row shows a dot', (tester) async {
      await tester.pumpWidget(
        _host(_controlled(optionsBuilder: (_) => _cities)),
      );
      await tester.tap(_arrow);
      await _frames(tester);

      expect(find.byType(MenuItemRow), findsWidgets);
      expect(_dot, findsNothing);
    });

    testWidgets('rows: each option is a radio Menu row on the Menu surface, '
        'and no results is a disabled action row', (tester) async {
      await tester.pumpWidget(
        _host(_controlled(optionsBuilder: (_) => _cities)),
      );
      await tester.tap(_arrow);
      await _frames(tester);

      final rows = tester.widgetList<MenuItemRow>(find.byType(MenuItemRow));
      expect(rows, isNotEmpty);
      for (final row in rows) {
        expect(row.item, isA<StratumMenuItemRadio>());
      }
      final theme = StratumTheme.of(tester.element(_list));
      expect(
        tester.widget<ListViewLayout>(_list).style,
        menuSurfaceStyle(
          tester.element(_list),
          theme,
          tester.widget<MenuItemRow>(find.byType(MenuItemRow).first).size,
          maxHeight: 240,
        ),
      );

      await tester.pumpWidget(_host(_combobox()));
      await _type(tester, 'zzz');
      final empty = tester.widget<MenuItemRow>(find.byType(MenuItemRow));
      expect(empty.item, isA<StratumMenuItemAction>());
      expect((empty.item as StratumMenuItemAction).disabled, isTrue);
    });

    testWidgets('highlight: the highlighted row draws the focus ring while '
        'the keyboard drives focus', (tester) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await tester.tap(_editable);
      await _type(tester, 'b');
      expect(_showsRing(tester, 'Berlin'), isTrue);
      expect(_showsRing(tester, 'Bern'), isFalse);
      expect(_showsRing(tester, 'Bogota'), isFalse);
    });

    testWidgets('highlight: the highlighted row draws no focus ring while '
        'touch drives focus', (tester) async {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await tester.tap(_editable);
      await _type(tester, 'b');
      expect(_isHighlighted(tester, 'Berlin'), isTrue);
      expect(_showsRing(tester, 'Berlin'), isFalse);
    });

    testWidgets('clear: a non-null onCleared shows the button while the field '
        'holds text, and pressing it empties the field', (tester) async {
      var cleared = 0;
      final typed = <String>[];
      await tester.pumpWidget(
        _host(_combobox(onCleared: () => cleared++, onChanged: typed.add)),
      );
      expect(_clear, findsNothing);

      await _type(tester, 'be');
      expect(_clear, findsOneWidget);

      await _pressClear(tester);
      expect(_text(tester), '');
      expect(cleared, 1);
      expect(typed.last, '');
      expect(_clear, findsNothing);
    });

    testWidgets('clear: without onCleared no button shows', (tester) async {
      await tester.pumpWidget(_host(_combobox()));
      await _type(tester, 'be');
      expect(_clear, findsNothing);
    });

    testWidgets('value: a new value from the parent replaces the text', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_combobox(value: 'Berlin')));
      expect(_text(tester), 'Berlin');
      await tester.pumpWidget(_host(_combobox(value: 'Athens')));
      await tester.pump();
      expect(_text(tester), 'Athens');
    });

    testWidgets('value: a value that changes to null empties the field', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_combobox(value: 'Berlin')));
      await tester.pumpWidget(_host(_combobox()));
      await tester.pump();
      expect(_text(tester), '');
    });

    testWidgets('value: a parent that refuses a pick puts its own option '
        'back', (tester) async {
      await tester.pumpWidget(
        _host(_combobox(value: 'Berlin', optionsBuilder: (_) => _cities)),
      );
      await tester.tap(_arrow);
      await _frames(tester);
      await tester.tap(_row('Athens'));
      await _frames(tester);
      expect(_text(tester), 'Berlin');
    });

    testWidgets('value: text typed after a pick stays through a rebuild', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_controlled(initial: 'Berlin')));
      await _type(tester, 'Berl');
      await tester.pumpWidget(_host(_controlled(initial: 'Berlin')));
      await tester.pump();
      expect(_text(tester), 'Berl');
    });

    testWidgets('placeholder: shows while the text is empty and hides once '
        'text is typed', (tester) async {
      await tester.pumpWidget(_host(_combobox()));
      expect(find.text(_placeholder), findsOneWidget);
      await _type(tester, 'b');
      expect(find.text(_placeholder), findsNothing);
    });

    for (final (size, gap) in [
      (WidgetSize.large, 8.0),
      (WidgetSize.medium, 6.0),
      (WidgetSize.small, 4.0),
    ]) {
      testWidgets('lead: a ${size.name} lead sits $gap px before the text', (
        tester,
      ) async {
        await tester.pumpWidget(_host(_combobox(size: size, lead: _glyphLead)));

        final lead = tester.getRect(_lead);
        expect(tester.getRect(_editable).left - lead.right, gap);
      });
    }

    testWidgets('a lead draws before the value at the Icon step of each size', (
      tester,
    ) async {
      const steps = <WidgetSize, (WidgetSize, double)>{
        WidgetSize.large: (WidgetSize.medium, 24),
        WidgetSize.medium: (WidgetSize.small, 20),
        WidgetSize.small: (WidgetSize.tiny, 16),
      };
      for (final MapEntry(key: size, value: (step, side)) in steps.entries) {
        await tester.pumpWidget(_host(_combobox(size: size, lead: _glyphLead)));

        expect(_lead, findsOneWidget, reason: size.name);
        expect(tester.widget<StratumIcon>(_lead).size, step);
        expect(tester.getSize(_lead), Size.square(side), reason: size.name);
        expect(
          tester.getCenter(_lead).dx,
          lessThan(tester.getCenter(_editable).dx),
          reason: size.name,
        );
      }

      await tester.pumpWidget(_host(_combobox(lead: _glyphLead)));
      expect(tester.widget<StratumIcon>(_lead).style, StratumIconStyle.ghost);
      for (final style in StratumIconStyle.values) {
        await tester.pumpWidget(
          _host(_combobox(lead: _glyphLead, leadStyle: style)),
        );
        expect(tester.widget<StratumIcon>(_lead).style, style);
      }
    });

    testWidgets('a country code lead draws as an avatar content', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _combobox(
            lead: const StratumIconContent.circleAvatar(initials: 'TH'),
          ),
        ),
      );

      expect(
        tester.widget<StratumIcon>(_lead).content,
        isA<StratumIconCircleAvatar>(),
      );
      expect(
        find.descendant(of: _lead, matching: find.byType(StratumCircleAvatar)),
        findsOneWidget,
      );
    });

    for (final size in const [
      WidgetSize.small,
      WidgetSize.medium,
      WidgetSize.large,
    ]) {
      testWidgets('narrow width: a ${size.name} field with a lead shows no '
          'overflow at 60 px and down to what its lead and arrow need', (
        tester,
      ) async {
        for (final width in const [60.0, 70.0, 84.0, 120.0]) {
          await tester.pumpWidget(
            _host(
              _combobox(
                value: 'Bern',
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

    testWidgets('narrow width: the lead keeps its step while the text gives '
        'way', (tester) async {
      await tester.pumpWidget(
        _host(
          _combobox(
            value: 'Federal Republic of Germany and its states',
            size: WidgetSize.large,
            lead: _glyphLead,
            customWidth: 140,
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_lead), const Size.square(24));
    });

    testWidgets('a two-letter country code shows its first letter in a medium '
        'and a small field and both letters in a large one', (tester) async {
      const shown = <WidgetSize, String>{
        WidgetSize.small: 'T',
        WidgetSize.medium: 'T',
        WidgetSize.large: 'TH',
      };
      for (final MapEntry(key: size, value: text) in shown.entries) {
        await tester.pumpWidget(
          _host(
            _combobox(
              size: size,
              lead: const StratumIconContent.circleAvatar(initials: 'TH'),
            ),
          ),
        );

        expect(
          find.descendant(of: _lead, matching: find.text(text)),
          findsOneWidget,
          reason: size.name,
        );
      }
    });

    testWidgets('a ghost glyph lead takes the secondary icon token and a '
        'filled lead keeps its colors', (tester) async {
      final icons = defaultThemeSet.light.color.icon.defaults;
      expect(icons.secondary, isNot(icons.primary));
      await tester.pumpWidget(
        _host(_combobox(lead: _glyphLead), theme: defaultThemeSet.light),
      );
      expect(
        tester.widget<StratumIcon>(_lead).customStyle?.foreground,
        icons.secondary,
      );

      for (final style in [StratumIconStyle.subtle, StratumIconStyle.filled]) {
        await tester.pumpWidget(
          _host(
            _combobox(lead: _glyphLead, leadStyle: style),
            theme: defaultThemeSet.light,
          ),
        );
        expect(
          tester.widget<StratumIcon>(_lead).customStyle,
          isNull,
          reason: style.name,
        );
      }
      await tester.pumpWidget(
        _host(
          _combobox(lead: const StratumIconContent.emoji('\u{1F600}')),
          theme: defaultThemeSet.light,
        ),
      );
      expect(tester.widget<StratumIcon>(_lead).customStyle, isNull);
    });

    testWidgets('a disabled field fades its lead by the theme disabled '
        'opacity', (tester) async {
      await tester.pumpWidget(_host(_combobox(lead: _glyphLead)));
      expect(_opacityAbove(tester, _lead), 1);

      await tester.pumpWidget(
        _host(_combobox(lead: _glyphLead, disabled: true)),
      );
      await tester.pumpAndSettle();
      expect(_opacityAbove(tester, _lead), fakeTheme.opacity.disabled);
    });

    testWidgets('a disabled field inside a fading disabled scope fades its '
        'lead once', (tester) async {
      await tester.pumpWidget(
        _host(
          StratumDisabled(
            disabled: true,
            child: _combobox(lead: _glyphLead, disabled: true),
          ),
        ),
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
          _combobox(
            lead: const StratumIconContent.squareAvatar(initials: 'JC'),
          ),
        ),
      );

      expect(find.bySemanticsLabel('JC'), findsNothing);
      expect(tester.widget<StratumIcon>(_lead).label, isNull);

      final editable = tester.widget<EditableText>(_editable).focusNode;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(editable.hasFocus, isTrue);

      final leadBox = tester.getRect(_lead);
      for (final node in editable.nearestScope!.traversalDescendants) {
        expect(leadBox.overlaps(node.rect), isFalse);
      }
      handle.dispose();
    });

    testWidgets('a lead sits on the right under right-to-left text', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_combobox(lead: _glyphLead), textDirection: TextDirection.rtl),
      );

      expect(
        tester.getCenter(_lead).dx,
        greaterThan(tester.getCenter(_editable).dx),
      );
    });

    for (final (size, box) in [
      (WidgetSize.large, 48.0),
      (WidgetSize.medium, 40.0),
      (WidgetSize.small, 32.0),
    ]) {
      testWidgets('size: ${size.name} draws a $box px box', (tester) async {
        await tester.pumpWidget(_host(_combobox(size: size)));
        expect(tester.getSize(_box).height, box);
      });
    }

    for (final (size, start, end, button) in [
      (WidgetSize.large, 18.0, 12.0, 44.0),
      (WidgetSize.medium, 14.0, 10.0, 36.0),
      (WidgetSize.small, 10.0, 8.0, 28.0),
    ]) {
      testWidgets('width: with no custom width a ${size.name} field hugs its '
          'text, its gaps, and its arrow button', (tester) async {
        await tester.pumpWidget(
          _host(_controlled(size: size, initial: 'Bern')),
        );
        final text = tester.getRect(_editable);
        expect(tester.getSize(_box).width, tester.getSize(_subject).width);
        expect(
          tester.getSize(_subject).width,
          start + text.width + end + 1 + button,
        );
      });

      testWidgets('gap: a ${size.name} field leaves $end px after its text', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(_controlled(size: size, initial: 'Bern')),
        );
        expect(
          tester.getRect(_arrow).left - 1 - tester.getRect(_editable).right,
          end,
        );
      });
    }

    testWidgets('width: a longer value widens a field with no custom width', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_controlled(initial: 'Bern')));
      final short = tester.getSize(_subject).width;
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_host(_controlled(initial: 'Bern, Switzerland')));
      expect(tester.getSize(_subject).width, greaterThan(short));
    });

    for (final (size, inset) in [
      (WidgetSize.large, 4.0),
      (WidgetSize.medium, 4.0),
      (WidgetSize.small, 4.0),
    ]) {
      testWidgets('clear: a ${size.name} clear button sits $inset px before '
          'the arrow button', (tester) async {
        await tester.pumpWidget(
          _host(_controlled(size: size, onCleared: () {}, initial: 'Bern')),
        );
        final frame = find
            .ancestor(of: _clear, matching: find.byType(ContainerLayout))
            .first;
        expect(
          tester.getRect(_arrow).left - 1 - tester.getRect(frame).right,
          inset,
        );
      });
    }

    testWidgets('size: the custom width sets the width of the field', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_combobox(customWidth: 360)));
      expect(tester.getSize(_subject).width, 360);
    });

    testWidgets('size: the custom height picks the step that fits it', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_combobox(customHeight: 40)));
      expect(tester.getSize(_box).height, 40);
    });

    testWidgets('list: a field wider than 200 px opens a popup as wide as the '
        'field', (tester) async {
      await tester.pumpWidget(
        _host(_combobox(customWidth: 360, optionsBuilder: (_) => _cities)),
      );
      await tester.tap(_arrow);
      await _frames(tester);
      expect(tester.getSize(_list).width, 360);
    });

    for (final (platform, size, width) in const [
      (TargetPlatform.macOS, WidgetSize.large, 200.0),
      (TargetPlatform.macOS, WidgetSize.medium, 180.0),
      (TargetPlatform.macOS, WidgetSize.small, 160.0),
      (TargetPlatform.iOS, WidgetSize.small, 200.0),
    ]) {
      testWidgets('list: a ${size.name} field narrower than its popup on '
          '${platform.name} opens one ${width.round()} px wide', (
        tester,
      ) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(
          _host(
            _combobox(
              size: size,
              customWidth: 120,
              optionsBuilder: (_) => const ['Bern'],
            ),
          ),
        );
        await _type(tester, 'b');
        expect(tester.getSize(_box).width, 120);
        expect(tester.getSize(_list).width, width);
      });
    }

    testWidgets('list: a small field wider than its least popup sets the '
        'popup width', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        _host(
          _combobox(
            size: WidgetSize.small,
            customWidth: 170,
            optionsBuilder: (_) => const ['Bern'],
          ),
        ),
      );
      await _type(tester, 'b');
      expect(tester.getSize(_list).width, 170);
    });

    testWidgets('list: a long row widens the popup past the field', (
      tester,
    ) async {
      const long = 'A very long city name that runs on and on and on';
      await tester.pumpWidget(
        _host(_combobox(optionsBuilder: (_) => const [long])),
      );
      await _type(tester, 'a');
      expect(tester.getSize(_list).width, greaterThan(200));
      expect(
        tester.getSize(_list).width,
        greaterThan(tester.getSize(_box).width),
      );
    });

    for (final direction in TextDirection.values) {
      testWidgets("list: a popup wider than the field starts at the field's "
          'start edge in ${direction.name}', (tester) async {
        await tester.pumpWidget(
          _host(
            _combobox(optionsBuilder: (_) => const ['Bern']),
            textDirection: direction,
          ),
        );
        await _type(tester, 'b');
        final field = tester.getRect(_box);
        final list = tester.getRect(_list);
        expect(list.width, greaterThan(field.width));
        if (direction == TextDirection.ltr) {
          expect(list.left, field.left);
        } else {
          expect(list.right, field.right);
        }
      });
    }

    testWidgets('list: the popup measures the rows in view, so a long row far '
        'down a 10 000 row answer does not widen it', (tester) async {
      final long = 'A very long city name ${'that runs on ' * 4}';
      await tester.pumpWidget(
        _host(
          _combobox(
            optionsBuilder: (_) => [
              for (var i = 0; i < 10000; i++)
                if (i == 5000) long else '$i',
            ],
          ),
        ),
      );
      await tester.tap(_arrow);
      await _frames(tester);
      expect(tester.getSize(_list).width, tester.getSize(_box).width);
    });

    testWidgets('list: the popup never passes the window edge', (tester) async {
      final long = 'A very long city name ${'that runs on ' * 40}';
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: Size(800, 600)),
          child: themedHost(
            Overlay.wrap(
              child: Align(
                alignment: Alignment.centerRight,
                child: _combobox(optionsBuilder: (_) => [long]),
              ),
            ),
          ),
        ),
      );
      await _type(tester, 'a');
      final rect = tester.getRect(_list);
      expect(rect.right, lessThanOrEqualTo(800));
      expect(rect.left, greaterThanOrEqualTo(0));
    });

    testWidgets('width: a long helper text leaves the box at its content '
        'width', (tester) async {
      await tester.pumpWidget(_host(_controlled(initial: 'Bern')));
      final plain = tester.getSize(_box).width;
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        _host(_combobox(value: 'Bern', helper: 'A helper text ' * 12)),
      );
      expect(tester.getSize(_box).width, plain);
    });

    testWidgets('width: a field with no custom width answers an ancestor that '
        'asks for intrinsic sizes', (tester) async {
      await tester.pumpWidget(
        _host(
          IntrinsicHeight(
            child: IntrinsicWidth(child: _combobox(value: 'Bern')),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_box).width, lessThan(280));
    });

    testWidgets('width: a parent that turns from forcing a width to allowing '
        'one up to it makes the box hug, and back makes it fill', (
      tester,
    ) async {
      Widget under(BoxConstraints constraints) => _host(
        ConstrainedBox(
          constraints: constraints,
          child: _combobox(value: 'Bern'),
        ),
      );
      await tester.pumpWidget(under(const BoxConstraints.tightFor(width: 400)));
      expect(tester.getSize(_box).width, 400);
      await tester.pumpWidget(under(const BoxConstraints(maxWidth: 400)));
      expect(tester.getSize(_box).width, lessThan(400));
      await tester.pumpWidget(under(const BoxConstraints.tightFor(width: 400)));
      expect(tester.getSize(_box).width, 400);
    });

    testWidgets('width: a dry layout answers by the constraints it is given', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_combobox(value: 'Bern')));
      final field = tester.renderObject<RenderBox>(_subject);
      expect(
        field.getDryLayout(const BoxConstraints(maxWidth: 400)).width,
        lessThan(400),
      );
      expect(
        field.getDryLayout(const BoxConstraints.tightFor(width: 400)).width,
        400,
      );
    });

    testWidgets('width: typing widens a field with no custom width', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_controlled()));
      await _type(tester, 'be');
      final short = tester.getSize(_box).width;
      await _type(tester, 'berlin berlin');
      expect(tester.getSize(_box).width, greaterThan(short));
    });
  });

  group('StratumCombobox box parts', () {
    final tokens = fakeTheme.color;
    Finder caretBox() => find
        .ancestor(
          of: find.descendant(
            of: _subject,
            matching: find.byType(StratumCaret),
          ),
          matching: find.byType(ContainerLayout),
        )
        .first;
    Finder ring() => find.descendant(
      of: _subject,
      matching: find.byType(StratumFocusBorder),
    );

    testWidgets('ring: hover and focus ring the main box alone, with a squared '
        'end at the arrow button', (tester) async {
      await tester.pumpWidget(_host(_combobox()));
      await tester.tap(_editable);
      await tester.pumpAndSettle();

      expect(tester.getRect(ring().first), tester.getRect(_input));
      expect(
        tester.getSize(ring().first).width,
        lessThan(tester.getSize(_subject).width),
      );
      final radius = tester
          .widget<StratumFocusBorder>(ring().first)
          .borderRadius!
          .resolve(TextDirection.ltr);
      expect(radius.topRight, Radius.zero);
      expect(radius.topLeft, isNot(Radius.zero));
    });

    for (final style in StratumFieldStyle.values) {
      testWidgets('status: a ${style.name} error colors the main box and '
          'leaves the arrow button at rest', (tester) async {
        await tester.pumpWidget(_host(_combobox(style: style, error: 'Wrong')));
        final main = tester.widget<ContainerLayout>(_input).style!;
        final button = tester.widget<ContainerLayout>(caretBox()).style!;
        final outline = style == StratumFieldStyle.outline;

        expect(main.border!.top.color, tokens.border.color.negative);
        expect(
          button.backgroundColor,
          outline
              ? tokens.background.control.inputOutlined
              : tokens.background.control.inputShaded,
        );
        expect(
          button.border?.top.color,
          outline ? tokens.border.defaults.normal : isNull,
        );
      });
    }

    for (final direction in TextDirection.values) {
      testWidgets('end edge: the outline arrow button strokes its top, end, '
          'and bottom only, so the end stroke of the input box shows between, '
          '${direction.name}', (tester) async {
        await tester.pumpWidget(
          _host(_combobox(error: 'Wrong'), textDirection: direction),
        );
        final border = tester
            .widget<ContainerLayout>(caretBox())
            .style!
            .border!;
        final isLtr = direction == TextDirection.ltr;

        expect(isLtr ? border.left : border.right, BorderSide.none);
        expect(isLtr ? border.right : border.left, isNot(BorderSide.none));
        expect(border.top, isNot(BorderSide.none));
        expect(border.bottom, isNot(BorderSide.none));
        final radius = tester
            .widget<StratumFocusBorder>(ring().first)
            .borderRadius!
            .resolve(direction);
        expect(isLtr ? radius.topRight : radius.topLeft, Radius.zero);
        expect(isLtr ? radius.topLeft : radius.topRight, isNot(Radius.zero));
      });
    }

    testWidgets('end edge: the shaded arrow button has no border and a '
        'translucent fill, so the end stroke of the input box shows through', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_combobox(style: StratumFieldStyle.shaded, error: 'Wrong')),
      );
      final button = tester.widget<ContainerLayout>(caretBox()).style!;

      expect(button.border, isNull);
      expect(button.backgroundColor!.a, lessThan(1));
    });

    for (final style in StratumFieldStyle.values) {
      testWidgets('arrow: the ${style.name} button changes fill on hover and '
          'press', (tester) async {
        await tester.pumpWidget(_host(_combobox(style: style)));
        Color? fill() =>
            tester.widget<ContainerLayout>(caretBox()).style!.backgroundColor;
        final rest = fill();
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: tester.getCenter(caretBox()));
        await tester.pumpAndSettle();
        final hovered = fill();
        await mouse.down(tester.getCenter(caretBox()));
        await tester.pump();
        final pressed = fill();
        await mouse.up();
        await mouse.removePointer();

        expect(hovered, isNot(rest));
        expect(pressed, isNot(hovered));
      });
    }

    testWidgets('divider: the shaded style draws a line before the arrow '
        'button 16 px shorter than the box, and the outline style none', (
      tester,
    ) async {
      Finder divider() => find.descendant(
        of: _subject,
        matching: find.byWidgetPredicate(
          (w) => w is ContainerLayout && w.style?.width == 1,
        ),
      );
      await tester.pumpWidget(
        _host(_combobox(style: StratumFieldStyle.shaded)),
      );
      expect(divider(), findsOneWidget);
      expect(
        tester.getSize(divider()).height,
        tester.getSize(_box).height - 16,
      );
      expect(
        tester.widget<ContainerLayout>(divider()).style!.backgroundColor,
        tokens.border.defaults.normal,
      );

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_host(_combobox()));
      expect(divider(), findsNothing);
    });

    for (final reach in ['focus', 'hover', 'error']) {
      testWidgets('divider: a shaded box with an outside stroke on $reach '
          'leaves the arrow button start to that stroke, with no line over '
          'it', (tester) async {
        Finder divider() => find.descendant(
          of: _subject,
          matching: find.byWidgetPredicate(
            (w) => w is ContainerLayout && w.style?.width == 1,
          ),
        );
        await tester.pumpWidget(
          _host(
            _combobox(
              style: StratumFieldStyle.shaded,
              error: reach == 'error' ? 'Wrong' : null,
            ),
          ),
        );
        if (reach != 'error') expect(divider(), findsOneWidget);
        if (reach == 'focus') await tester.tap(_editable);
        if (reach == 'hover') {
          final mouse = await tester.createGesture(
            kind: PointerDeviceKind.mouse,
          );
          await mouse.addPointer(location: tester.getCenter(_input));
          addTearDown(mouse.removePointer);
        }
        await tester.pumpAndSettle();

        expect(divider(), findsNothing);
      });
    }
  });

  group('StratumCombobox popup placement', () {
    Widget aligned(
      Alignment alignment, {
      FutureOr<Iterable<String>> Function(String query) options = _allCities,
    }) => MediaQuery(
      data: const MediaQueryData(size: Size(800, 600)),
      child: themedHost(
        Overlay.wrap(
          child: Align(
            alignment: alignment,
            child: _combobox(optionsBuilder: options),
          ),
        ),
      ),
    );

    Finder popover() => _list;

    testWidgets('list: the popup opens below the field and draws the popover '
        'surface with no arrow', (tester) async {
      await tester.pumpWidget(_host(_combobox(optionsBuilder: (_) => _cities)));
      await tester.tap(_arrow);
      await tester.pumpAndSettle();

      expect(popover(), findsOneWidget);
      expect(
        tester.getRect(popover()).top,
        greaterThanOrEqualTo(tester.getRect(_box).bottom),
      );
      expect(
        tester.getRect(popover()).width,
        math.max(200, tester.getSize(_box).width),
      );
    });

    testWidgets('list: the popup stays below while it fits there even when '
        'there is more room above', (tester) async {
      await tester.pumpWidget(
        aligned(const Alignment(0, 0.3), options: _fromList),
      );
      await _type(tester, 'be');
      await tester.pumpAndSettle();

      expect(
        tester.getRect(popover()).top,
        greaterThanOrEqualTo(tester.getRect(_box).bottom),
      );
    });

    testWidgets('list: the popup opens above the field when below lacks '
        'room', (tester) async {
      await tester.pumpWidget(aligned(Alignment.bottomCenter));
      await tester.tap(_arrow);
      await tester.pumpAndSettle();

      expect(
        tester.getRect(popover()).bottom,
        lessThanOrEqualTo(tester.getRect(_box).top),
      );
    });

    testWidgets('list: a long list keeps its first row inside the surface '
        'padding of the Menu step and stays within the popup height', (
      tester,
    ) async {
      final many = [for (var i = 0; i < 40; i++) 'City $i'];
      await tester.pumpWidget(_host(_combobox(optionsBuilder: (_) => many)));
      await tester.tap(_arrow);
      await tester.pumpAndSettle();

      final surface = tester.getRect(popover());
      final first = tester.getRect(find.byType(MenuItemRow).first);
      final gap = _surfaceGap(tester);
      expect(first.top - surface.top, gap);
      expect(first.left - surface.left, gap);
      expect(surface.right - first.right, gap);
      expect(surface.height, lessThanOrEqualTo(240));
    });

    for (final (size, padding) in [
      (WidgetSize.large, (StratumTheme t) => t.space.xs2),
      (WidgetSize.medium, (StratumTheme t) => t.space.xs3),
      (WidgetSize.small, (StratumTheme t) => t.space.xs4),
    ]) {
      testWidgets('list: the ${size.name} popup box takes the drawn padding', (
        tester,
      ) async {
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = const Size(800, 844);
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_host(_combobox(size: size)));
        await _type(tester, 'b');

        final style = tester.widget<ListViewLayout>(_list).style!;
        final theme = StratumTheme.of(tester.element(_list));
        expect(style.padding, EdgeInsetsDirectional.all(padding(theme)));
      });
    }

    testWidgets('list: a short list is inset by the surface padding on every '
        'side', (tester) async {
      await tester.pumpWidget(
        _host(_combobox(optionsBuilder: (_) => _cities.take(2))),
      );
      await tester.tap(_arrow);
      await tester.pumpAndSettle();

      final surface = tester.getRect(popover());
      final rows = find.byType(MenuItemRow);
      final first = tester.getRect(rows.first);
      final last = tester.getRect(rows.last);
      final gap = _surfaceGap(tester);
      expect(first.top - surface.top, gap);
      expect(first.left - surface.left, gap);
      expect(surface.right - first.right, gap);
      expect(surface.bottom - last.bottom, gap);
    });

    testWidgets('list: the popup stays 8 px inside the screen edge', (
      tester,
    ) async {
      await tester.pumpWidget(aligned(Alignment.bottomRight));
      await tester.tap(_arrow);
      await tester.pumpAndSettle();

      final rect = tester.getRect(popover());
      expect(rect.right, lessThanOrEqualTo(800 - 8));
      expect(rect.top, greaterThanOrEqualTo(8));
    });

    testWidgets('list: the field keeps focus while the popup is open', (
      tester,
    ) async {
      await tester.pumpWidget(aligned(Alignment.center));
      await tester.tap(_editable);
      await _type(tester, 'be');
      await tester.pumpAndSettle();

      expect(_list, findsOneWidget);
      expect(tester.widget<EditableText>(_editable).focusNode.hasFocus, isTrue);
    });

    testWidgets('popup fade: the popup fades in over 150 ms and out over '
        '75 ms', (tester) async {
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await tester.tap(_editable);
      await _type(tester, 'be');
      await tester.pump(const Duration(milliseconds: 75));
      expect(_popupOpacity(tester), allOf(greaterThan(0.0), lessThan(1.0)));
      await tester.pump(const Duration(milliseconds: 80));
      expect(_popupOpacity(tester), 1.0);

      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pump(const Duration(milliseconds: 80));
      await tester.pump();
      expect(_list, findsNothing);
    });

    testWidgets('reduced motion: the popup shows and goes within one pump on '
        'the popover surface', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(size: _tablet, disableAnimations: true),
          child: _keyboardHost(_controlled()),
        ),
      );
      await tester.tap(_editable);
      await _type(tester, 'be');
      expect(popover(), findsOneWidget);
      expect(_popupOpacity(tester), 1.0);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(popover(), findsNothing);
    });
  });

  group('StratumCombobox highlight reveal', () {
    final many = [for (var i = 0; i < 200; i++) 'City $i'];

    Future<void> open(WidgetTester tester) async {
      await tester.pumpWidget(
        _keyboardHost(_controlled(optionsBuilder: (_) => many)),
      );
      await tester.tap(_editable);
      await _type(tester, 'City');
    }

    void expectHighlightShown(WidgetTester tester, String text) {
      final highlighted = find.byWidgetPredicate(
        (w) => w is MenuItemRow && (w.isHighlighted ?? false),
      );
      expect(highlighted, findsOneWidget);
      expect(
        find.descendant(of: highlighted, matching: find.text(text)),
        findsOneWidget,
      );
      final row = tester.getRect(highlighted);
      final list = tester.getRect(_list);
      expect(row.top, greaterThanOrEqualTo(list.top));
      expect(row.bottom, lessThanOrEqualTo(list.bottom));
    }

    testWidgets('Down then Up the same number of times shows the highlight '
        'again at the top', (tester) async {
      await open(tester);
      for (var i = 0; i < 8; i++) {
        await _key(tester, LogicalKeyboardKey.arrowDown);
      }
      expectHighlightShown(tester, 'City 8');
      for (var i = 0; i < 8; i++) {
        await _key(tester, LogicalKeyboardKey.arrowUp);
      }
      expectHighlightShown(tester, 'City 0');
    });

    testWidgets('rows that slide under a resting pointer while the keys '
        'scroll the list never take the highlight', (tester) async {
      await open(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: tester.getCenter(_list));
      await tester.pump();

      for (var i = 0; i < 20; i++) {
        await _key(tester, LogicalKeyboardKey.arrowDown);
      }

      expectHighlightShown(tester, 'City 20');
    });

    testWidgets('a hovered highlight, then keys back to it, still show the '
        'row', (tester) async {
      await open(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('City 3')));
      await _frames(tester);
      for (var i = 0; i < 30; i++) {
        await _key(tester, LogicalKeyboardKey.arrowDown);
      }
      for (var i = 0; i < 27; i++) {
        await _key(tester, LogicalKeyboardKey.arrowUp);
      }

      expectHighlightShown(tester, 'City 6');
    });

    testWidgets('Up Arrow on a closed list opens it on the last row, shown', (
      tester,
    ) async {
      await open(tester);
      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();

      expectHighlightShown(tester, 'City 199');
    });

    testWidgets('the key that jumps to the last row shows it', (tester) async {
      await open(tester);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();

      expectHighlightShown(tester, 'City 199');
    });

    testWidgets('Page Down moves the highlight past the built rows and shows '
        'it', (tester) async {
      await open(tester);
      for (var i = 0; i < 6; i++) {
        await _key(tester, LogicalKeyboardKey.pageDown);
      }
      await tester.pumpAndSettle();

      final highlighted = find.byWidgetPredicate(
        (w) => w is MenuItemRow && (w.isHighlighted ?? false),
      );
      expect(highlighted, findsOneWidget);
      final row = tester.getRect(highlighted);
      final list = tester.getRect(_list);
      expect(row.top, greaterThanOrEqualTo(list.top));
      expect(row.bottom, lessThanOrEqualTo(list.bottom));
      expect(
        find.descendant(of: highlighted, matching: find.text('City 0')),
        findsNothing,
      );
    });
  });

  group('StratumCombobox accessibility gate', () {
    testWidgets('contrast and labels: the field, the buttons, and the open '
        'list pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _pageHost(
          _controlled(
            onCleared: () {},
            initial: 'Bern',
            optionsBuilder: (_) => _cities,
          ),
        ),
      );
      await tester.tap(_arrow);
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('keyboard and focus: Tab reaches the field with a ring and '
        'Tab again leaves it', (tester) async {
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              _combobox(),
              Focus(
                focusNode: other,
                child: const SizedBox(width: 20, height: 20),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();
      final idle = _ringColor(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_ringColor(tester), isNot(isSameColorAs(idle)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(other.hasFocus, isTrue);
    });

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets('reduced motion: with $source reduced motion one frame '
          'after the change ${reduced ? 'shows' : 'still moves to'} the '
          'error fill', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        Widget host({String? error}) => MediaQuery(
          data: MediaQueryData(disableAnimations: app),
          child: _host(_combobox(error: error)),
        );
        await tester.pumpWidget(host(error: _error));
        await tester.pumpAndSettle();
        final target = _fill(tester);
        await tester.pumpWidget(host());
        await tester.pumpAndSettle();
        await tester.pumpWidget(host(error: _error));
        await tester.pump();
        expect(
          _fill(tester),
          reduced ? isSameColorAs(target) : isNot(isSameColorAs(target)),
        );
      });

      testWidgets('reduced motion: with $source reduced motion the popup '
          'is ${reduced ? 'fully shown after one pump' : 'still fading in'}', (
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
            data: MediaQueryData(size: _tablet, disableAnimations: app),
            child: _host(_combobox(optionsBuilder: (_) => _cities)),
          ),
        );
        await tester.tap(_arrow);
        await _frames(tester);
        expect(_list, findsOneWidget);
        expect(_popupOpacity(tester), reduced ? 1.0 : lessThan(1.0));
        await tester.pumpAndSettle();
      });
    }

    testWidgets('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(
            _combobox(
              customWidth: 220,
              label: 'A label that is long enough to wrap onto lines',
              error: 'An error message long enough to wrap onto lines',
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    for (final (axis, width, height) in [
      ('custom width', 220.0, null),
      ('custom height', null, 40.0),
    ]) {
      testWidgets('text scale: twice the text size with a $axis shows no '
          'overflow and keeps the box size', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: _host(
              _combobox(
                value: 'Bern',
                customWidth: width,
                customHeight: height,
                optionsBuilder: (_) => _cities,
              ),
            ),
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull);
        if (width != null) expect(tester.getSize(_box).width, width);
        if (height != null) {
          expect(tester.getSize(_box).height, greaterThanOrEqualTo(height));
        }
      });
    }

    testWidgets('text scale: twice the text size with a lead and a custom '
        'width shows no overflow and keeps the box width', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: _tablet,
            textScaler: TextScaler.linear(2),
          ),
          child: _host(
            _combobox(
              value: 'Bern',
              lead: _glyphLead,
              customWidth: 220,
              optionsBuilder: (_) => _cities,
            ),
          ),
        ),
      );
      await tester.tap(_arrow);
      await _frames(tester);

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_box).width, 220);
      expect(_lead, findsOneWidget);
    });

    testWidgets('text scale: a long option stays inside the list at twice '
        'the text size', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: _tablet,
            textScaler: TextScaler.linear(2),
          ),
          child: _host(
            _combobox(
              customWidth: 220,
              optionsBuilder: (_) => const [
                'A very long option text that has to wrap or cut',
              ],
            ),
          ),
        ),
      );
      await tester.tap(_arrow);
      await _frames(tester);
      expect(tester.takeException(), isNull);
    });

    testWidgets('right to left: the buttons sit at the left edge', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          _combobox(optionsBuilder: (_) => _cities),
          textDirection: TextDirection.rtl,
        ),
      );
      expect(
        tester.getCenter(_arrow).dx,
        lessThan(tester.getCenter(_editable).dx),
      );
    });

    for (final platform in [
      TargetPlatform.iOS,
      TargetPlatform.android,
      TargetPlatform.macOS,
    ]) {
      for (final step in [
        WidgetSize.large,
        WidgetSize.medium,
        WidgetSize.small,
      ]) {
        testWidgets('target size: at ${step.name} on ${platform.name} the '
            'clear and arrow buttons take the field tap extent inside the '
            'box', (tester) async {
          debugDefaultTargetPlatformOverride = platform;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _host(_controlled(size: step, onCleared: () {}, initial: 'Bern')),
          );
          final box = tester.getRect(_box);
          final host = tester.renderObject<RenderBox>(
            find.byType(FieldTargetHost),
          );
          final origin = tester.getTopLeft(find.byType(FieldTargetHost));
          final extent = fieldTargetExtent(
            step: step,
            platform: platform,
            boxHeight: box.height,
          );
          final targets = [
            find.ancestor(of: _clear, matching: find.byType(FieldTarget)),
            find.ancestor(
              of: find.descendant(
                of: _subject,
                matching: find.byType(StratumCaret),
              ),
              matching: find.byType(FieldTarget),
            ),
          ];
          final drawnRects = [
            for (final target in targets) tester.getRect(target),
          ];
          final areas = [
            for (final target in targets)
              tester
                  .renderObject<RenderFieldTarget>(target)
                  .hitRectIn(host)
                  .shift(origin),
          ];
          for (final (index, target) in targets.indexed) {
            final drawn = drawnRects[index];
            final area = areas[index];
            expect(
              area.width,
              moreOrLessEquals(math.max(extent, drawn.width)),
              reason: 'target $index',
            );
            expect(
              area.height,
              moreOrLessEquals(math.max(extent, drawn.height)),
              reason: 'target $index',
            );
            expect(box.inflate(0.01).expandToInclude(area), box.inflate(0.01));
            for (final point in [
              area.topLeft + const Offset(1, 1),
              area.topRight + const Offset(-1, 1),
              area.bottomLeft + const Offset(1, -1),
              area.bottomRight + const Offset(-1, -1),
            ]) {
              // A point on a neighbor's drawn rect, or nearer a neighbor's
              // center inside both areas, is the neighbor's.
              final isNeighbors = [
                for (var other = 0; other < targets.length; other++)
                  if (other != index)
                    drawnRects[other].contains(point) ||
                        (areas[other].contains(point) &&
                            (drawnRects[other].center - point).distance <
                                (drawn.center - point).distance),
              ].any((taken) => taken);
              if (isNeighbors) continue;
              expect(
                _reaches(tester, target, point),
                isTrue,
                reason: 'target $index $point',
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
          'extended area clears a large field and a tap 1 px above the box '
          'misses', (tester) async {
        debugDefaultTargetPlatformOverride = platform;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        var cleared = 0;
        await tester.pumpWidget(
          _host(
            _controlled(
              size: WidgetSize.large,
              onCleared: () => cleared++,
              initial: 'Bern',
            ),
          ),
        );
        final box = tester.getRect(_box);
        final target = find.ancestor(
          of: _clear,
          matching: find.byType(FieldTarget),
        );
        final area = tester
            .renderObject<RenderFieldTarget>(target)
            .hitRectIn(
              tester.renderObject<RenderBox>(find.byType(FieldTargetHost)),
            )
            .shift(tester.getTopLeft(find.byType(FieldTargetHost)));
        await tester.tapAt(Offset(area.center.dx, box.top - 1));
        await tester.pump(const Duration(milliseconds: 500));
        expect(cleared, 0);
        final point = _outerPoint(area, tester.getRect(target));
        expect(point, isNotNull);
        await tester.tapAt(point!);
        await tester.pump(const Duration(milliseconds: 500));
        expect(cleared, 1);
      });
    }

    testWidgets('target size: right to left, a tap in the extended area of the '
        'clear button clears the field', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      var cleared = 0;
      await tester.pumpWidget(
        _host(
          _controlled(
            size: WidgetSize.large,
            onCleared: () => cleared++,
            initial: 'Bern',
          ),
          textDirection: TextDirection.rtl,
        ),
      );
      final target = find.ancestor(
        of: _clear,
        matching: find.byType(FieldTarget),
      );
      final area = tester
          .renderObject<RenderFieldTarget>(target)
          .hitRectIn(
            tester.renderObject<RenderBox>(find.byType(FieldTargetHost)),
          )
          .shift(tester.getTopLeft(find.byType(FieldTargetHost)));
      final point = _outerPoint(area, tester.getRect(target));
      expect(point, isNotNull);
      await tester.tapAt(point!);
      await tester.pump(const Duration(milliseconds: 500));
      expect(cleared, 1);
    });

    testWidgets('target size: popup rows keep at least 24 px', (tester) async {
      await tester.pumpWidget(
        _host(
          _combobox(size: WidgetSize.small, optionsBuilder: (_) => _cities),
        ),
      );
      await tester.tap(_arrow);
      await _frames(tester);
      for (final city in _cities.take(3)) {
        expect(
          tester
              .getSize(
                find
                    .ancestor(
                      of: _row(city),
                      matching: find.byType(StratumInkWell),
                    )
                    .first,
              )
              .height,
          greaterThanOrEqualTo(24),
        );
      }
    });

    for (final (name, step) in [
      ('large', WidgetSize.large),
      ('medium', WidgetSize.medium),
      ('small', WidgetSize.small),
    ]) {
      final isLarge = step == WidgetSize.large;
      testWidgets(
        isLarge
            ? 'target size: at large each platform takes its guideline around '
                  'the typing field box'
            : 'target size: at $name the typing field takes the 24 px '
                  'guideline',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_host(_combobox(size: step)));

          if (isLarge) {
            final minimum = TapTargetSize.minimumFor(defaultTargetPlatform);
            final box = tester.getSize(_input);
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

    testWidgets('screen reader: a text field with its label, value, and an '
        'expanded state that follows the list', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_controlled(initial: 'Bern', optionsBuilder: (_) => _cities)),
      );
      final closed = tester.getSemantics(_editable);
      expect(
        closed,
        isSemantics(
          label: _label,
          value: 'Bern',
          isTextField: true,
          hasExpandedState: true,
          isExpanded: false,
        ),
      );
      expect(closed.getSemanticsData().role, SemanticsRole.none);

      await tester.tap(_arrow);
      await _frames(tester);
      expect(
        tester.getSemantics(_editable),
        isSemantics(
          label: _label,
          value: 'Bern',
          isTextField: true,
          hasExpandedState: true,
          isExpanded: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the arrow and clear buttons keep their own '
        'named nodes and tap actions', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_controlled(initial: 'Bern', onCleared: () {})),
      );
      expect(
        tester.getSemantics(
          find.bySemanticsLabel(_en.showOptionsLabel(_label)),
        ),
        isSemantics(
          label: _en.showOptionsLabel(_label),
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
          hasExpandedState: true,
          isExpanded: false,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(_en.clearLabel)),
        isSemantics(
          label: _en.clearLabel,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a disabled field reads disabled and takes no '
        'press', (tester) async {
      final handle = tester.ensureSemantics();
      final log = <String>[];
      await tester.pumpWidget(
        _host(
          _combobox(
            disabled: true,
            onSelected: log.add,
            optionsBuilder: (_) => _cities,
          ),
        ),
      );
      expect(
        tester.getSemantics(_editable),
        isSemantics(
          label: _label,
          isTextField: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      await tester.tap(_arrow, warnIfMissed: false);
      await tester.pump();
      await tester.pumpAndSettle();
      expect(_list, findsNothing);
      expect(log, isEmpty);
      handle.dispose();
    });

    testWidgets('screen reader: a status message is the hint the field '
        'reads', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_combobox(placeholder: null, helper: _helper, error: _error)),
      );
      expect(
        tester.getSemantics(_editable),
        isSemantics(
          label: _label,
          hint: _error,
          isTextField: true,
          hasExpandedState: true,
          isExpanded: false,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the placeholder is the hint while the label '
        'stays the name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_combobox()));
      final data = tester.getSemantics(_editable).getSemanticsData();
      expect(data.label, _label);
      expect(data.hint, contains(_placeholder));
      handle.dispose();
    });

    testWidgets('contrast in every theme: the typed text and the rows reach '
        '4.5:1', (tester) async {
      final themes = [
        ('light', defaultThemeSet.light),
        ('dark', defaultThemeSet.dark!),
        ('highContrastLight', defaultThemeSet.highContrastLight!),
        ('highContrastDark', defaultThemeSet.highContrastDark!),
      ];
      final low = <String>[];
      for (final (name, theme) in themes) {
        await tester.pumpWidget(
          _pageHost(_combobox(optionsBuilder: (_) => _cities), theme: theme),
        );
        await tester.pumpAndSettle();
        await tester.tap(_arrow);
        await _frames(tester);
        final typed = tester.widget<EditableText>(_editable).style.color!;
        final page = theme.color.background.defaults.normal;
        final ratio = _contrast(typed, page);
        if (ratio < MinimumTextContrastGuideline.kMinimumRatioNormalText) {
          low.add('$name: typed ${ratio.toStringAsFixed(2)}:1');
        }
        final surface = Color.alphaBlend(
          theme.color.background.control.popover,
          page,
        );
        final row = tester.widget<Text>(_row('Berlin')).style!.color!;
        final rowRatio = _contrast(row, surface);
        if (rowRatio < MinimumTextContrastGuideline.kMinimumRatioNormalText) {
          low.add('$name: row ${rowRatio.toStringAsFixed(2)}:1');
        }
        await tester.pumpWidget(const SizedBox());
      }
      expect(low, isEmpty);
    });

    testWidgets('contrast in every theme: the placeholder, which adds no '
        'semantics node, is read off its painted color', (tester) async {
      final themes = [
        ('light', defaultThemeSet.light),
        ('dark', defaultThemeSet.dark!),
        ('highContrastLight', defaultThemeSet.highContrastLight!),
        ('highContrastDark', defaultThemeSet.highContrastDark!),
      ];
      final low = <String>[];
      for (final (name, theme) in themes) {
        await tester.pumpWidget(
          _pageHost(
            _combobox(
              placeholder: _placeholder,
              optionsBuilder: (_) => _cities,
            ),
            theme: theme,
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
        final ratio = _contrast(ink, under);
        if (ratio < MinimumTextContrastGuideline.kMinimumRatioNormalText) {
          low.add('$name ${ratio.toStringAsFixed(2)}:1');
        }
      }
      // The placeholder takes Figma's `text.default.secondary` as drawn, which
      // the light theme keeps at half. Nothing else may fall short.
      expect(low, ['light 3.98:1']);
    });

    testWidgets('color-only meaning: each status shows a glyph and its text, '
        'the picked row a radio dot, and the highlighted row a painted ring, '
        'under high contrast', (tester) async {
      for (final (text, glyph, error, warning, success) in [
        (_error, '⚠', _error, null, null),
        (_warning, '⚠', null, _warning, null),
        (_success, '✓', null, null, _success),
      ]) {
        await tester.pumpWidget(
          _highContrastHost(
            _combobox(error: error, warning: warning, success: success),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(glyph), findsOneWidget);
        expect(find.text(text), findsOneWidget);
      }
      await tester.pumpWidget(_highContrastHost(_controlled(initial: 'Bern')));
      await tester.tap(_editable);
      await _type(tester, 'be');
      await tester.pumpAndSettle();
      expect(_dot, findsOneWidget);
      expect(
        find.descendant(
          of: find
              .ancestor(of: _row('Bern'), matching: find.byType(MenuItemRow))
              .first,
          matching: _dot,
        ),
        findsOneWidget,
      );
      expect(_rowRings(tester, 'Berlin'), isNotEmpty);
      expect(_rowRings(tester, 'Bern'), isEmpty);
    });

    testWidgets('pointer and drag: a tap on a row, the arrow button, or the '
        'clear button does each action, so no drag is needed', (tester) async {
      final log = <String>[];
      var cleared = 0;
      await tester.pumpWidget(
        _host(
          _controlled(
            log: log,
            onCleared: () => cleared++,
            optionsBuilder: (_) => _cities,
          ),
        ),
      );
      await tester.tap(_arrow);
      await _frames(tester);
      await tester.tap(_row('Berlin'));
      await _frames(tester);
      expect(log, ['Berlin']);
      await _pressClear(tester);
      expect(cleared, 1);
    });

    testWidgets('keyboard: Esc with the list closed reaches the enclosing '
        'scope, and with the list open only closes the list', (tester) async {
      var dismissed = 0;
      await tester.pumpWidget(
        _keyboardHost(
          Actions(
            actions: {
              DismissIntent: CallbackAction<DismissIntent>(
                onInvoke: (_) {
                  dismissed++;
                  return null;
                },
              ),
            },
            child: _controlled(),
          ),
        ),
      );
      await tester.tap(_editable);
      await _key(tester, LogicalKeyboardKey.escape);
      expect(dismissed, 1);
      await _type(tester, 'be');
      expect(_list, findsOneWidget);
      await _key(tester, LogicalKeyboardKey.escape);
      expect(dismissed, 1);
      await tester.pumpAndSettle();
      expect(_list, findsNothing);
      await _key(tester, LogicalKeyboardKey.escape);
      expect(dismissed, 2);
    });

    testWidgets('value: an outside value change or a refused pick never '
        'opens the list', (tester) async {
      await tester.pumpWidget(_keyboardHost(_combobox(value: 'Berlin')));
      await tester.tap(_editable);
      await _frames(tester);
      await _key(tester, LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_list, findsNothing);
      await tester.pumpWidget(_keyboardHost(_combobox(value: 'Bern')));
      await _frames(tester);
      await tester.pumpAndSettle();
      expect(_text(tester), 'Bern');
      expect(_list, findsNothing);

      await tester.pumpWidget(
        _host(_combobox(value: 'Berlin', optionsBuilder: (_) => _cities)),
      );
      await tester.tap(_arrow);
      await _frames(tester);
      await tester.tap(_row('Athens'));
      await _frames(tester);
      await tester.pumpAndSettle();
      expect(_text(tester), 'Berlin');
      expect(_list, findsNothing);
    });

    testWidgets('value: an option type with no value equality keeps the typed '
        'text through a rebuild', (tester) async {
      Widget box() => _host(
        StratumCombobox<_Plain>(
          optionsBuilder: (_) => [_Plain('Berlin')],
          value: _Plain('Berlin'),
          displayStringForOption: (option) => option.name,
        ),
      );
      await tester.pumpWidget(box());
      await tester.enterText(find.byType(EditableText), 'Berl');
      await _frames(tester);
      await tester.pumpWidget(box());
      await _frames(tester);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'Berl',
      );
    });

    testWidgets('clear: a parent that keeps the value gets its text back at '
        'once', (tester) async {
      var cleared = 0;
      await tester.pumpWidget(
        _host(_combobox(value: 'Berlin', onCleared: () => cleared++)),
      );
      await tester.tap(_editable);
      await _frames(tester);
      await _pressClear(tester);
      await _frames(tester);
      expect(cleared, 1);
      expect(_text(tester), 'Berlin');
    });

    testWidgets('theme look: the fill follows the theme with no custom '
        'style', (tester) async {
      await tester.pumpWidget(
        _pageHost(_combobox(), theme: defaultThemeSet.light),
      );
      await tester.pumpAndSettle();
      final light = _fill(tester);
      await tester.pumpWidget(
        _pageHost(_combobox(), theme: defaultThemeSet.dark),
      );
      await tester.pumpAndSettle();
      expect(_fill(tester), isNot(isSameColorAs(light)));
    });
  });

  group('StratumCombobox pointer', () {
    testWidgets('mouse cursor: the box and its text show the text cursor, the '
        'arrow button, the clear button, and a row show the plain ink well '
        'cursor, and a disabled combobox shows the forbidden cursor over the '
        'whole box', (tester) async {
      final plain = await plainInkWellCursor(tester, _host);
      await tester.pumpWidget(
        themedHost(
          withCursorSentinel(
            Overlay.wrap(
              child: Center(child: _combobox(onCleared: () {})),
            ),
          ),
        ),
      );
      await _type(tester, 'be');
      final box = tester.getRect(_box);
      for (final padding in [
        box.topLeft + const Offset(3, 3),
        Offset(box.left + 3, box.center.dy),
        Offset(tester.getCenter(_editable).dx, box.top + 3),
        Offset(tester.getCenter(_editable).dx, box.bottom - 3),
        tester.getCenter(_editable),
      ]) {
        expect(await cursorAt(tester, padding), SystemMouseCursors.text);
      }
      expect(await cursorAt(tester, tester.getCenter(_arrow)), plain);
      expect(await cursorAt(tester, tester.getCenter(_clear)), plain);
      expect(await cursorAt(tester, tester.getCenter(_row('Berlin'))), plain);

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        _host(
          withCursorSentinel(
            _combobox(value: 'Berlin', onCleared: () {}, disabled: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final disabledBox = tester.getRect(_box);
      for (final MapEntry(key: part, value: at) in {
        'box padding': disabledBox.topLeft + const Offset(3, 3),
        'text': tester.getCenter(_editable),
      }.entries) {
        expect(
          await cursorAt(tester, at),
          SystemMouseCursors.forbidden,
          reason: 'disabled $part',
        );
      }
      expect(
        await cursorAt(tester, tester.getCenter(_arrow)),
        SystemMouseCursors.forbidden,
      );
      expect(
        await cursorAt(tester, tester.getCenter(_clear)),
        SystemMouseCursors.forbidden,
      );
    });

    testWidgets('mouse cursor: the lead shows the text cursor, and a '
        'disabled combobox the forbidden cursor', (tester) async {
      await tester.pumpWidget(
        themedHost(
          withCursorSentinel(
            Overlay.wrap(
              child: Center(child: _combobox(lead: _glyphLead)),
            ),
          ),
        ),
      );
      expect(
        await cursorAt(tester, tester.getCenter(_lead)),
        SystemMouseCursors.text,
      );

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        _host(withCursorSentinel(_combobox(lead: _glyphLead, disabled: true))),
      );
      await tester.pumpAndSettle();
      expect(
        await cursorAt(tester, tester.getCenter(_lead)),
        SystemMouseCursors.forbidden,
      );
    });

    testWidgets('click in the box padding focuses the field', (tester) async {
      await tester.pumpWidget(_host(_combobox()));
      final box = tester.getRect(_box);
      await tester.tapAt(box.topLeft + const Offset(3, 3));
      await tester.pump();
      expect(
        tester.state<EditableTextState>(_editable).widget.focusNode.hasFocus,
        isTrue,
      );
    });
  });

  testWidgets('the open list reads the window size where the overlay mounts', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(_Given(windowSize: WindowSize.desktop, child: _combobox())),
    );
    await _type(tester, 'be');

    final row = tester.element(_row('Berlin'));
    expect(WindowSizeScope.of(row), WindowSize.mobile);
    expect(Theme.of(row), same(Theme.of(tester.element(find.byType(_Given)))));
  });

  testWidgets('the open list takes no button size from the bar around the '
      'field', (tester) async {
    await tester.pumpWidget(
      _host(
        StratumBottomActions(
          position: StratumBottomActionsPosition.slot,
          slot: _combobox(),
          size: WidgetSize.huge,
        ),
      ),
    );
    await _type(tester, 'be');

    expect(ButtonSizeScope.maybeOf(tester.element(_editable)), WidgetSize.huge);
    expect(ButtonSizeScope.maybeOf(tester.element(_row('Berlin'))), isNull);
  });

  testWidgets('the open list reads the window size of an application placed '
      'below the overlay', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Overlay.wrap(
          child: StratumThemeApplication(
            themes: StratumThemeSet(light: fakeTheme),
            themeMode: ThemeMode.light,
            child: Center(
              child: _Given(windowSize: WindowSize.desktop, child: _combobox()),
            ),
          ),
        ),
      ),
    );
    await _type(tester, 'be');

    expect(
      WindowSizeScope.of(tester.element(_row('Berlin'))),
      WindowSize.mobile,
    );
  });

  testWidgets('the open list reads the window size where the overlay mounts '
      'after its component is given a window size', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(700, 800);
    addTearDown(tester.view.reset);
    Widget tree(WindowSize? windowSize) =>
        _host(_Given(windowSize: windowSize, child: _combobox()));

    await tester.pumpWidget(tree(null));
    await _type(tester, 'be');
    await tester.pumpWidget(tree(WindowSize.desktop));
    await _frames(tester);

    expect(
      WindowSizeScope.of(tester.element(_row('Berlin'))),
      WindowSize.tablet,
    );
  });

  testWidgets('the open list of a combobox given a dark mode reads that mode', (
    tester,
  ) async {
    await tester.pumpWidget(
      _lightAppHost(_Given(themeMode: ThemeMode.dark, child: _combobox())),
    );
    await _type(tester, 'be');

    final row = tester.element(_row('Berlin'));
    expect(Theme.of(row).brightness, Brightness.dark);
    expect(row.themeData(), same(defaultThemeSet.dark));
  });

  for (final keepsInstance in [false, true]) {
    final which = keepsInstance ? 'the same combobox instance' : 'a combobox';
    testWidgets('the open list of $which follows each new mode its component '
        'is given and stays open with the typed text', (tester) async {
      final combobox = _combobox();
      Widget tree(ThemeMode? mode) => _lightAppHost(
        _Given(themeMode: mode, child: keepsInstance ? combobox : _combobox()),
      );

      await tester.pumpWidget(tree(null));
      await _type(tester, 'be');
      for (final (mode, data, brightness) in [
        (ThemeMode.dark, defaultThemeSet.dark, Brightness.dark),
        (ThemeMode.light, defaultThemeSet.light, Brightness.light),
        (null, defaultThemeSet.light, Brightness.light),
      ]) {
        await tester.pumpWidget(tree(mode));
        await _frames(tester);

        final row = tester.element(_row('Berlin'));
        expect(row.themeData(), same(data));
        expect(Theme.of(row).brightness, brightness);
        expect(_text(tester), 'be');
      }
    });
  }

  testWidgets('the open list of a combobox given a dark mode and a window '
      'size reads the window size where the overlay mounts in that mode', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(400, 800);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _lightAppHost(
        _Given(
          themeMode: ThemeMode.dark,
          windowSize: WindowSize.desktop,
          child: _combobox(),
        ),
      ),
    );
    await _type(tester, 'be');

    final row = tester.element(_row('Berlin'));
    expect(WindowSizeScope.of(row), WindowSize.mobile);
    expect(Theme.of(row).brightness, Brightness.dark);
    expect(row.themeData(), same(defaultThemeSet.dark));
    expect(
      Theme.of(row).textTheme.bodyMedium?.fontSize,
      _bodySizeOf(defaultThemeSet.dark!, row, WindowSize.mobile),
    );
    expect(
      _bodySizeOf(defaultThemeSet.dark!, row, WindowSize.mobile),
      isNot(_bodySizeOf(defaultThemeSet.dark!, row, WindowSize.desktop)),
    );
  });

  testWidgets('the open list of a combobox in an overlay placed inside a '
      'component given a dark mode keeps that mode through a given size '
      'between them', (tester) async {
    await tester.pumpWidget(
      _lightAppHost(
        _Given(
          themeMode: ThemeMode.dark,
          child: Overlay.wrap(
            child: Center(
              child: _Given(windowSize: WindowSize.desktop, child: _combobox()),
            ),
          ),
        ),
      ),
    );
    await _type(tester, 'be');

    final row = tester.element(_row('Berlin'));
    expect(Theme.of(row).brightness, Brightness.dark);
    expect(row.themeData(), same(defaultThemeSet.dark));
  });

  for (final sizeBetween in [false, true]) {
    final where = sizeBetween ? ' through a given size' : '';
    testWidgets('the open list of a combobox in a theme application placed '
        'inside a component given a mode reads that application$where', (
      tester,
    ) async {
      final combobox = sizeBetween
          ? _Given(windowSize: WindowSize.desktop, child: _combobox())
          : _combobox();

      await tester.pumpWidget(
        _lightAppHost(
          _Given(
            themeMode: ThemeMode.light,
            child: StratumThemeApplication(
              themes: defaultThemeSet,
              themeMode: ThemeMode.dark,
              child: combobox,
            ),
          ),
        ),
      );
      await _type(tester, 'be');

      final row = tester.element(_row('Berlin'));
      expect(row.themeData(), same(defaultThemeSet.dark));
      expect(Theme.of(row).brightness, Brightness.dark);
    });
  }

  group('the open list under screen insets', () {
    const insets = EdgeInsets.only(top: 47, bottom: 34);

    Widget insetHost(Widget child) => MediaQuery(
      data: const MediaQueryData(
        size: Size(800, 844),
        padding: insets,
        viewPadding: insets,
      ),
      child: _host(child),
    );

    // The popup's list is the last one in the tree, after any list holding
    // the field.
    Finder popup() => _list.last;
    Finder rows() =>
        find.descendant(of: popup(), matching: find.byType(MenuItemRow));

    Future<void> expectListHugsRows(WidgetTester tester) async {
      await _type(tester, 'b');
      final list = tester.getRect(popup());
      final first = tester.getRect(rows().first);
      final last = tester.getRect(rows().last);
      final theme = StratumTheme.of(tester.element(popup()));
      final step = tester.widget<MenuItemRow>(rows().first).size;
      final inset = menuSurfacePadding(theme, step);
      expect(first.top, list.top + inset);
      expect(list.height, last.bottom - first.top + 2 * inset);
    }

    testWidgets('puts the first row at the surface padding and no blank band '
        'around the rows with the field in the body', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 844);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(insetHost(_combobox()));

      await expectListHugsRows(tester);
    });

    testWidgets('puts the first row at the surface padding and no blank band '
        'around the rows with the field inside a list', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(800, 844);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        insetHost(
          ListViewLayout.builder(
            itemCount: 1,
            itemBuilder: (context, index) => _combobox(),
          ),
        ),
      );

      await expectListHugsRows(tester);
    });
  });

  group('the open list over the keyboard', () {
    const view = Size(800, 844);
    const statusBar = 47.0;
    const keyboard = 300.0;
    const keyboardTop = 844 - keyboard;

    for (final (where, alignment, opensBelow) in [
      ('high above the keyboard', -0.5, true),
      ('just above the keyboard', 0.15, false),
    ]) {
      testWidgets('stays between the status bar and the keyboard with the '
          'field $where', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = view;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: view,
              padding: EdgeInsets.only(top: statusBar),
              viewPadding: EdgeInsets.only(top: statusBar),
              viewInsets: EdgeInsets.only(bottom: keyboard),
            ),
            child: _host(
              Align(
                alignment: Alignment(0, alignment),
                child: SizedBox(width: 300, child: _combobox()),
              ),
            ),
          ),
        );
        await _type(tester, 'b');

        final field = tester.getRect(_editable);
        final list = tester.getRect(_list.last);
        expect(list.height, greaterThan(0));
        expect(list.top, greaterThanOrEqualTo(statusBar));
        expect(list.bottom, lessThanOrEqualTo(keyboardTop));
        if (opensBelow) {
          expect(list.top, greaterThanOrEqualTo(field.bottom));
        } else {
          expect(list.bottom, lessThanOrEqualTo(field.top));
        }
      });
    }
  });

  group('the open list with no given window size', () {
    testWidgets('reads the window size of a scope placed below the app', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(400, 800);
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(size: const Size(1300, 800)),
              child: WindowSizeScope(child: _combobox()),
            ),
          ),
        ),
      );
      await _type(tester, 'be');

      expect(
        WindowSizeScope.of(tester.element(_row('Berlin'))),
        WindowSize.desktop,
      );
    });

    testWidgets('reads the Material theme of a host placed below the app', (
      tester,
    ) async {
      const marker = Color(0xFF123456);
      await tester.pumpWidget(
        _host(
          Builder(
            builder: (context) => Theme(
              data: Theme.of(context).copyWith(primaryColor: marker),
              child: _combobox(),
            ),
          ),
        ),
      );
      await _type(tester, 'be');

      expect(Theme.of(tester.element(_row('Berlin'))).primaryColor, marker);
    });
  });

  group('the open list rows', () {
    // The painted fills that `_ringOf(text)` draws, as their rounded boxes.
    List<RRect> fillOf(WidgetTester tester, String text, Color color) {
      final shapes = <RRect>[];
      final boxes = find.descendant(
        of: _ringOf(text),
        matching: find.byWidgetPredicate(
          (w) => w is DecoratedBox && w.decoration is StyleDecoration,
        ),
      );
      for (final box in tester.widgetList<DecoratedBox>(boxes)) {
        final decoration = box.decoration as StyleDecoration;
        if (decoration.color != color) continue;
        expect(
          tester.renderObject(find.byWidget(box)),
          paints..everything((method, arguments) {
            final paint = arguments.whereType<Paint>().firstOrNull;
            if (paint?.color.toARGB32() != color.toARGB32()) return true;
            if (method == #drawRRect) {
              shapes.add(arguments.whereType<RRect>().single);
            } else if (method == #drawRect) {
              shapes.add(
                RRect.fromRectAndRadius(
                  arguments.whereType<Rect>().single,
                  Radius.zero,
                ),
              );
            }
            return true;
          }),
        );
      }
      return shapes;
    }

    testWidgets('the highlighted row paints the hover tint as a rounded box '
        'with the Menu row radius on every corner', (tester) async {
      await tester.pumpWidget(_keyboardHost(_controlled()));
      await tester.tap(_editable);
      await _type(tester, 'b');

      final theme = StratumTheme.of(tester.element(_list));
      final radius = tester
          .widget<StratumFocusBorder>(_ringOf('Berlin'))
          .borderRadius!
          .resolve(TextDirection.ltr);
      expect(radius.topLeft.x, theme.radius.lg);
      final shapes = fillOf(tester, 'Berlin', theme.color.state.hoverLight);
      expect(shapes, hasLength(1));
      for (final corner in [
        shapes.single.tlRadius,
        shapes.single.trRadius,
        shapes.single.blRadius,
        shapes.single.brRadius,
      ]) {
        expect(corner, radius.topLeft);
      }
    });

    for (final look in StratumScrollbarLook.values) {
      testWidgets('the ${look.name} scrollbar of a scrolling list under macOS '
          'never covers a row', (tester) async {
        final many = [for (var i = 0; i < 40; i++) 'City $i'];
        debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await tester.pumpWidget(
          _host(_underLook(look, _combobox(optionsBuilder: (_) => many))),
        );
        await tester.tap(_arrow);
        await tester.pumpAndSettle();

        final thumbs = <RRect>[];
        final bar = tester.renderObject<RenderBox>(
          find.descendant(
            of: _list,
            matching: find.byWidgetPredicate((w) => w is RawScrollbar),
          ),
        );
        expect(
          bar,
          paints..everything((method, arguments) {
            if (method == #drawRRect) {
              thumbs.add(arguments.whereType<RRect>().single);
            }
            return true;
          }),
        );
        expect(thumbs, isNotEmpty);
        // The bar paints over its list, so the thumb is the last rounded box.
        final thumb = thumbs.last.outerRect.shift(
          bar.localToGlobal(Offset.zero),
        );
        final rows = find.descendant(
          of: _list,
          matching: find.byType(StratumInkWell),
        );
        expect(rows, findsWidgets);
        for (final row in rows.evaluate()) {
          expect(
            tester.getRect(find.byElementPredicate((e) => e == row)).right,
            lessThanOrEqualTo(thumb.left),
          );
        }
      });
    }

    testWidgets('a list wider than its field keeps its rows as wide when the '
        'app-wide scrollbar look grows the end padding while it is open', (
      tester,
    ) async {
      Widget app(StratumScrollbarLook look) => _host(
        _underLook(
          look,
          _combobox(
            optionsBuilder: (_) => const [
              'Krung Thep Maha Nakhon Amon Rattanakosin',
            ],
          ),
        ),
      );
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(app(StratumScrollbarLook.custom));
      await tester.tap(_arrow);
      await tester.pumpAndSettle();
      final list = tester.getSize(_list).width;
      final row = tester.getSize(find.byType(MenuItemRow)).width;
      expect(list, greaterThan(tester.getSize(_box).width));

      await tester.pumpWidget(app(StratumScrollbarLook.windows));
      await tester.pumpAndSettle();

      expect(tester.getSize(find.byType(MenuItemRow)).width, row);
      expect(tester.getSize(_list).width, greaterThan(list));
    });
  });

  group('StratumCombobox touch handles', () {
    const touch = TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    });

    bool handlesShown(WidgetTester tester) =>
        tester
            .state<EditableTextState>(_editable)
            .selectionOverlay
            ?.handlesAreVisible ??
        false;

    Future<void> pumpCombobox(WidgetTester tester, {bool disabled = false}) =>
        tester.pumpWidget(
          _localized(
            _keyboardHost(_combobox(value: 'Berlin', disabled: disabled)),
          ),
        );

    testWidgets('selection: a tap on the text opens the list and draws the '
        'handles', (tester) async {
      await pumpCombobox(tester);
      await tester.tap(_editable);
      await tester.pumpAndSettle();
      expect(_list, findsOneWidget);
      expect(handlesShown(tester), isTrue);
    }, variant: touch);

    testWidgets('selection: a long press on the text draws the handles', (
      tester,
    ) async {
      await pumpCombobox(tester);
      await tester.longPress(_editable);
      await tester.pumpAndSettle();
      expect(handlesShown(tester), isTrue);
    }, variant: touch);

    testWidgets('selection: a text set by the parent after a tap hides the '
        'handles', (tester) async {
      Widget comboboxOf(String value) =>
          _localized(_keyboardHost(_combobox(value: value)));
      await tester.pumpWidget(comboboxOf('Berlin'));
      final render = tester.state<EditableTextState>(_editable).renderEditable;
      final caret = render.getLocalRectForCaret(const TextPosition(offset: 3));
      await tester.tapAt(render.localToGlobal(caret.center));
      await tester.pumpAndSettle();
      expect(handlesShown(tester), isTrue);
      final caretAt = tester
          .widget<EditableText>(_editable)
          .controller
          .selection
          .baseOffset;
      final next = 'x' * caretAt;
      await tester.pumpWidget(comboboxOf(next));
      await tester.pumpAndSettle();
      expect(tester.widget<EditableText>(_editable).controller.text, next);
      expect(handlesShown(tester), isFalse);
    }, variant: touch);

    testWidgets('selection: a keyboard selection after a long press hides '
        'the handles', (tester) async {
      await pumpCombobox(tester);
      await tester.longPress(_editable);
      await tester.pumpAndSettle();
      expect(handlesShown(tester), isTrue);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(handlesShown(tester), isFalse);
    }, variant: touch);

    testWidgets('selection: a mouse drag selection draws no handles', (
      tester,
    ) async {
      await pumpCombobox(tester);
      final start = tester.getTopLeft(_editable) + const Offset(2, 8);
      final gesture = await tester.startGesture(
        start,
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await gesture.moveBy(const Offset(20, 0));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(
        tester.state<EditableTextState>(_editable).selectionOverlay,
        isNotNull,
      );
      expect(
        tester.widget<EditableText>(_editable).controller.selection.isCollapsed,
        isFalse,
      );
      expect(handlesShown(tester), isFalse);
    }, variant: touch);

    testWidgets('selection: a tap on the arrow button draws no handles', (
      tester,
    ) async {
      await pumpCombobox(tester);
      await tester.tap(_arrow);
      await tester.pumpAndSettle();
      expect(_list, findsOneWidget);
      expect(tester.widget<EditableText>(_editable).focusNode.hasFocus, isTrue);
      expect(handlesShown(tester), isFalse);
    }, variant: touch);

    testWidgets('selection: the clear button after a tap on the text draws no '
        'handles', (tester) async {
      await tester.pumpWidget(
        _localized(
          _keyboardHost(
            _controlled(
              initial: 'Berlin',
              onCleared: () {},
              optionsBuilder: _allCities,
            ),
          ),
        ),
      );
      await tester.tap(_editable);
      await tester.pumpAndSettle();
      expect(handlesShown(tester), isTrue);
      await tester.tap(_clear);
      await tester.pumpAndSettle();
      expect(_text(tester), isEmpty);
      expect(handlesShown(tester), isFalse);
    }, variant: touch);

    testWidgets('selection: picking a row after a tap on the text draws no '
        'handles', (tester) async {
      await tester.pumpWidget(
        _localized(
          _keyboardHost(
            _controlled(initial: 'Berlin', optionsBuilder: _allCities),
          ),
        ),
      );
      await tester.tap(_editable);
      await tester.pumpAndSettle();
      expect(handlesShown(tester), isTrue);
      await tester.tap(_row('Bern'));
      await tester.pumpAndSettle();
      expect(_text(tester), 'Bern');
      expect(handlesShown(tester), isFalse);
    }, variant: touch);

    testWidgets('selection: a combobox that turns disabled after a long '
        'press draws no handles', (tester) async {
      await pumpCombobox(tester);
      await tester.longPress(_editable);
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(_editable).showSelectionHandles,
        isTrue,
      );
      await pumpCombobox(tester, disabled: true);
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(_editable).showSelectionHandles,
        isFalse,
      );
    }, variant: touch);

    testWidgets('selection: a combobox under an ancestor that turns disabled '
        'after a long press draws no handles', (tester) async {
      Widget combobox({required bool disabled}) => _localized(
        _keyboardHost(
          StratumDisabledScope(
            disabled: disabled,
            child: _combobox(value: 'Berlin'),
          ),
        ),
      );
      await tester.pumpWidget(combobox(disabled: false));
      await tester.longPress(_editable);
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(_editable).showSelectionHandles,
        isTrue,
      );
      await tester.pumpWidget(combobox(disabled: true));
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(_editable).showSelectionHandles,
        isFalse,
      );
    }, variant: touch);
  });

  testWidgets('an open list follows the width its options draw at once their '
      'Google face registers', (tester) async {
    fakeGoogleFaces();
    final theme = centeredGoogleTheme('Late Combobox');
    Future<double> openWidth() async {
      await tester.pumpWidget(
        _host(
          _combobox(optionsBuilder: (query) => ['i' * 40], customWidth: 200),
          theme: theme,
        ),
      );
      await _type(tester, 'i');
      return tester.getSize(_list).width;
    }

    final before = await openWidth();
    await registerRealFace(tester, 'Late Combobox patched');
    await _frames(tester);
    final after = tester.getSize(_list).width;
    await tester.pumpWidget(const SizedBox());

    expect(after, lessThan(before));
    expect(after, await openWidth());
  });
}
