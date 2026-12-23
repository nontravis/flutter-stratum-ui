import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/checkbox/stratum_checkbox_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_card.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox_tile.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_row.dart'
    show SelectionRowDefaults, selectionTileMinSide;
import 'package:flutter_stratum_ui/src/components/display/divider/divider.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'Business plan';
const _helper = 'Adds shared folders and a team billing page';
const _error = 'Pick at least one plan';
const _warningGlyph = '⚠';
const ValueKey<String> _iconKey = ValueKey('icon');

/// The Figma side of a tile, which it never draws below.
const double _tileSide = 96;

/// The inset of the tile's badge from its top and end edges.
const double _badgeInset = 6;

/// The width of a border drawn when a card or tile is selected.
const double _selectedWidth = 2;

enum _Kind { card, tile }

void _noop(bool value) {}

Type _typeOf<T>() => T;

Type _staticTypeOf<T>(T value) => T;

Widget _widget(
  _Kind kind, {
  Key? key,
  bool value = false,
  String label = _label,
  String? helperText,
  String? errorText,
  bool showSplit = false,
  VoidCallback? onContentPressed,
  Widget? icon,
  FeedbackState? feedbackState,
  StratumFieldStyle? style,
  WidgetSize? size,
  double? customSize,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  ThemeMode? themeMode,
  ValueChanged<bool>? onChanged = _noop,
  StratumCheckboxCustomStyle? customStyle,
}) => switch (kind) {
  _Kind.card => StratumCheckboxCard(
    key: key,
    value: value,
    label: label,
    helperText: helperText,
    errorText: errorText,
    showSplit: showSplit,
    onContentPressed: onContentPressed,
    icon: icon,
    feedbackState: feedbackState,
    style: style,
    size: size,
    state: state,
    disabled: disabled,
    themeMode: themeMode,
    onChanged: onChanged,
    customStyle: customStyle,
  ),
  _Kind.tile => StratumCheckboxTile(
    key: key,
    value: value,
    label: label,
    icon: icon,
    feedbackState: feedbackState,
    style: style,
    size: size,
    customSize: customSize,
    state: state,
    disabled: disabled,
    themeMode: themeMode,
    onChanged: onChanged,
    customStyle: customStyle,
  ),
};

Finder get _subject => find.byWidgetPredicate(
  (widget) => widget is StratumCheckboxCard || widget is StratumCheckboxTile,
);

Finder get _box => find.byType(StratumCheckbox);

Finder get _labelText => find.text(_label);

/// The test theme with its `space.<token>` set to [value].
StratumThemeData _spaced(String token, double value) => fakeTheme.copyWith(
  space: {
    ...fakeTheme.space,
    token: StratumByWindowSize.all(StratumDimension.fixed(value)),
  },
);

Widget get _star => const SizedBox(key: _iconKey, width: 8, height: 8);

/// [child] on the page background of [theme], else [fakeTheme]: contrast
/// reads against the surface an app paints behind the widget.
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

/// [child] under the app's default Tab and activation keys, in a focused
/// scope so the first Tab press reaches the keys.
Widget _keyboardHost(Widget child) => themedHost(
  Shortcuts(
    shortcuts: WidgetsApp.defaultShortcuts,
    child: Actions(
      actions: WidgetsApp.defaultActions,
      child: FocusScope(autofocus: true, child: child),
    ),
  ),
);

/// [child] under the package default's high-contrast light theme.
Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

/// [child] under the package default's themes, in [mode].
Widget _modeHost(Widget child, ThemeMode mode) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: mode,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

StratumThemeData _themeOf(ThemeMode mode) =>
    mode == ThemeMode.dark ? defaultThemeSet.dark! : defaultThemeSet.light;

/// The color the text [data] paints.
Color? _textColor(WidgetTester tester, String data) =>
    tester.widget<Text>(find.text(data)).style?.color;

/// The boxes of the card or tile's surface, outermost first.
Iterable<DecoratedBox> _boxes(WidgetTester tester) =>
    tester.widgetList<DecoratedBox>(
      find.descendant(of: _subject, matching: find.byType(DecoratedBox)),
    );

/// The painted surface of the card or tile: a tight parent sizes the widget
/// itself, but never the surface a tile draws.
Rect _surfaceRect(WidgetTester tester) => tester.getRect(
  find
      .descendant(
        of: _subject,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox && widget.decoration is StyleDecoration,
        ),
      )
      .first,
);

/// The fill the surface paints, or null with none.
Color? _fill(WidgetTester tester) {
  for (final box in _boxes(tester)) {
    if (box.decoration case StyleDecoration(:final color?)) return color;
  }
  return null;
}

/// The border the surface paints, or null with none.
BorderSide? _border(WidgetTester tester) {
  for (final box in _boxes(tester)) {
    if (box.decoration case BoxDecoration(:final Border border)) {
      return border.top;
    }
  }
  return null;
}

/// The painted box of the nested checkbox: the one square tight-sized box.
Finder get _drawnBox => find
    .descendant(
      of: _box,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is ConstrainedBox &&
            widget.constraints.isTight &&
            widget.constraints.minWidth == widget.constraints.minHeight,
      ),
    )
    .first;

/// The product of the opacities above [target], which must be in the tree.
double _opacityAbove(WidgetTester tester, Finder target) {
  expect(target, findsOneWidget);
  var product = 1.0;
  for (final opacity in tester.widgetList<Opacity>(
    find.ancestor(of: target, matching: find.byType(Opacity)),
  )) {
    product *= opacity.opacity;
  }
  return product;
}

/// The opacity of the tile's badge, which a hidden badge sets to 0 while the
/// checkbox stays in the tree.
double _badgeOpacity(WidgetTester tester) => tester
    .widget<AnimatedOpacity>(
      find.ancestor(of: _box, matching: find.byType(AnimatedOpacity)).first,
    )
    .opacity;

/// The checkmark of the nested checkbox.
Finder get _check => find.descendant(
  of: _box,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is CustomPaint &&
        widget.painter != null &&
        widget.size.width > 0,
  ),
);

/// The color the checkmark paints.
void _expectCheckColor(WidgetTester tester, Color color) {
  expect(tester.renderObject(_check.first), paints..path(color: color));
}

/// The theme color the icon [_iconKey] is told to draw in.
Color? _iconColor(WidgetTester tester) =>
    IconTheme.of(tester.element(find.byKey(_iconKey))).color;

/// The color of the ring the tap surface paints, the last `drawDRRect`.
Color _ringColor(WidgetTester tester) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(of: _subject, matching: find.byType(StratumFocusBorder)),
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

/// The corner radius of the inner edge of the ring the tap surface paints.
double _ringRadius(WidgetTester tester) {
  late double radius;
  expect(
    tester.renderObject(
      find.descendant(of: _subject, matching: find.byType(StratumFocusBorder)),
    ),
    paints..everything((method, arguments) {
      if (method == #drawDRRect) {
        radius = arguments.whereType<RRect>().last.tlRadiusX;
      }
      return true;
    }),
  );
  return radius;
}

extension on BuildContext {
  /// The nearest ancestor widget that satisfies [test], or null.
  T? findAncestorWhere<T extends Widget>(bool Function(Widget) test) {
    T? found;
    visitAncestorElements((element) {
      if (test(element.widget)) {
        found = element.widget as T;
        return false;
      }
      return true;
    });
    return found;
  }
}

/// The card or tile that holds the primary focus, or null with none.
Widget? get _focused =>
    FocusManager.instance.primaryFocus?.context?.findAncestorWhere<Widget>(
      (widget) =>
          widget is StratumCheckboxCard || widget is StratumCheckboxTile,
    );

Future<TestGesture> _mouseAt(WidgetTester tester, Offset at) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(at);
  return gesture;
}

SemanticsNode _node(WidgetTester tester) =>
    tester.getSemantics(find.bySemanticsLabel(_label));

void main() {
  group('value and callback types', () {
    test('the value is a bool and onChanged takes a bool, so a null value '
        'does not compile', () {
      const card = StratumCheckboxCard(
        value: false,
        label: _label,
        onChanged: _noop,
      );
      const tile = StratumCheckboxTile(
        value: false,
        label: _label,
        onChanged: _noop,
      );

      expect(_staticTypeOf(card.value), bool);
      expect(_staticTypeOf(tile.value), bool);
      expect(_staticTypeOf(card.onChanged), _typeOf<void Function(bool)?>());
      expect(_staticTypeOf(tile.onChanged), _typeOf<void Function(bool)?>());
    });
  });

  for (final kind in _Kind.values) {
    final name = kind == _Kind.card
        ? 'StratumCheckboxCard'
        : 'StratumCheckboxTile';

    Widget widget({
      Key? key,
      bool value = false,
      String label = _label,
      String? helperText,
      String? errorText,
      bool showSplit = false,
      VoidCallback? onContentPressed,
      Widget? icon,
      FeedbackState? feedbackState,
      StratumFieldStyle? style,
      WidgetSize? size,
      double? customSize,
      FullWidgetState state = FullWidgetState.normal,
      bool disabled = false,
      ThemeMode? themeMode,
      ValueChanged<bool>? onChanged = _noop,
      StratumCheckboxCustomStyle? customStyle,
    }) => _widget(
      kind,
      key: key,
      value: value,
      label: label,
      helperText: helperText,
      errorText: errorText,
      showSplit: showSplit,
      onContentPressed: onContentPressed,
      icon: icon,
      feedbackState: feedbackState,
      style: style,
      size: size,
      customSize: customSize,
      state: state,
      disabled: disabled,
      themeMode: themeMode,
      onChanged: onChanged,
      customStyle: customStyle,
    );

    group('$name target', () {
      for (final (value, next) in [(false, true), (true, false)]) {
        testWidgets('a tap on the label of a $name holding $value calls '
            'onChanged once with $next', (tester) async {
          final calls = <bool>[];
          await tester.pumpWidget(
            themedHost(widget(value: value, onChanged: calls.add)),
          );

          await tester.tap(_labelText);

          expect(calls, [next]);
        });
      }

      testWidgets('a tap on the icon, the checkbox, and the empty part of the '
          'surface each activates the whole $name once', (tester) async {
        final calls = <bool>[];
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: 320,
              child: widget(icon: _star, value: true, onChanged: calls.add),
            ),
          ),
        );

        await tester.tap(find.byKey(_iconKey));
        await tester.tap(_drawnBox, warnIfMissed: false);
        final rect = _surfaceRect(tester);
        await tester.tapAt(rect.bottomRight - const Offset(4, 4));

        expect(calls, [false, false, false]);
      });

      testWidgets('the checkbox draws no tap surface of its own, so the $name '
          'holds one focus ring', (tester) async {
        await tester.pumpWidget(_keyboardHost(widget()));

        expect(
          find.descendant(
            of: _subject,
            matching: find.byType(StratumFocusBorder),
          ),
          findsOneWidget,
        );
        expect(
          find.descendant(of: _subject, matching: find.byType(StratumInkWell)),
          findsOneWidget,
        );
      });

      testWidgets('a pointer resting on the label draws the shaded surface '
          'hovered and a press on it draws it pressed', (tester) async {
        await tester.pumpWidget(
          themedHost(widget(style: StratumFieldStyle.shaded)),
        );
        final color = fakeTheme.color;
        final base = color.background.defaults.surfaceLight;

        final mouse = await _mouseAt(tester, tester.getCenter(_labelText));
        await tester.pumpAndSettle();
        expect(
          _fill(tester),
          isSameColorAs(Color.alphaBlend(color.state.hoverLight, base)),
        );

        await mouse.down(tester.getCenter(_labelText));
        await tester.pumpAndSettle();
        expect(
          _fill(tester),
          isSameColorAs(Color.alphaBlend(color.state.pressLight, base)),
        );
        await mouse.up();
      });
    });

    group('$name icon', () {
      testWidgets('a null icon shows none and a widget shows', (tester) async {
        await tester.pumpWidget(themedHost(widget()));
        expect(find.byKey(_iconKey), findsNothing);

        await tester.pumpWidget(themedHost(widget(icon: _star)));
        expect(find.byKey(_iconKey), findsOneWidget);
        expect(tester.getSize(find.byKey(_iconKey)), const Size.square(24));
      });

      testWidgets('the icon reads nothing to a screen reader', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            widget(
              icon: Semantics(label: 'Star', child: const _IconProbe()),
            ),
          ),
        );

        expect(find.bySemanticsLabel('Star'), findsNothing);
        handle.dispose();
      });

      for (final (style, value, token)
          in <(StratumFieldStyle, bool, Color Function(StratumColorTokens))>[
            (
              StratumFieldStyle.outline,
              false,
              (color) => color.icon.defaults.tertiary,
            ),
            (
              StratumFieldStyle.outline,
              true,
              (color) => color.icon.defaults.primary,
            ),
            (
              StratumFieldStyle.shaded,
              false,
              (color) => color.icon.defaults.secondary,
            ),
            (
              StratumFieldStyle.shaded,
              true,
              (color) => color.icon.defaults.primary,
            ),
          ]) {
        testWidgets('the ${style.name} icon of a ${value ? '' : 'un'}checked '
            '$name takes its icon token', (tester) async {
          await tester.pumpWidget(
            themedHost(widget(icon: _star, style: style, value: value)),
          );

          expect(_iconColor(tester), isSameColorAs(token(fakeTheme.color)));
        });
      }
    });

    group('$name look', () {
      for (final (style, value, face, fill, border, width)
          in <
            (
              StratumFieldStyle,
              bool,
              FullWidgetState,
              Color Function(StratumColorTokens),
              Color Function(StratumColorTokens),
              double Function(StratumThemeData),
            )
          >[
            (
              StratumFieldStyle.outline,
              false,
              FullWidgetState.normal,
              (color) => color.background.control.input,
              (color) => color.border.defaults.normal,
              (theme) => theme.border.md,
            ),
            (
              StratumFieldStyle.outline,
              false,
              FullWidgetState.hovered,
              (color) => color.background.control.input,
              (color) => color.border.defaults.hover,
              (theme) => theme.border.md,
            ),
            (
              StratumFieldStyle.outline,
              false,
              FullWidgetState.pressed,
              (color) => color.background.control.input,
              (color) => color.border.defaults.active,
              (theme) => theme.border.md,
            ),
            (
              StratumFieldStyle.outline,
              true,
              FullWidgetState.normal,
              (color) => color.background.control.input,
              (color) => color.button.primary.normal,
              (theme) => _selectedWidth,
            ),
            (
              StratumFieldStyle.outline,
              true,
              FullWidgetState.hovered,
              (color) => color.background.control.input,
              (color) => color.button.primary.hover,
              (theme) => _selectedWidth,
            ),
            (
              StratumFieldStyle.outline,
              true,
              FullWidgetState.pressed,
              (color) => color.background.control.input,
              (color) => color.button.primary.active,
              (theme) => _selectedWidth,
            ),
            (
              StratumFieldStyle.shaded,
              false,
              FullWidgetState.normal,
              (color) => color.background.defaults.surfaceLight,
              (color) => color.border.defaults.normal,
              (theme) => theme.border.sm,
            ),
            (
              StratumFieldStyle.shaded,
              false,
              FullWidgetState.hovered,
              (color) => Color.alphaBlend(
                color.state.hoverLight,
                color.background.defaults.surfaceLight,
              ),
              (color) => color.border.defaults.normal,
              (theme) => theme.border.sm,
            ),
            (
              StratumFieldStyle.shaded,
              true,
              FullWidgetState.pressed,
              (color) => Color.alphaBlend(
                color.state.pressLight,
                color.background.defaults.surfaceLight,
              ),
              (color) => color.border.color.black,
              (theme) => _selectedWidth,
            ),
          ]) {
        testWidgets('a ${style.name} $name holding $value in the ${face.name} '
            'state draws its Figma fill and border', (tester) async {
          await tester.pumpWidget(
            themedHost(widget(style: style, value: value, state: face)),
          );
          await tester.pumpAndSettle();

          expect(_fill(tester), isSameColorAs(fill(fakeTheme.color)));
          expect(
            _border(tester)!.color,
            isSameColorAs(border(fakeTheme.color)),
          );
          expect(_border(tester)!.width, width(fakeTheme));
        });
      }

      for (final value in [true, false]) {
        final negative = kind == _Kind.tile || value;
        testWidgets('a negative $name holding $value draws the '
            '${negative ? 'negative' : 'plain'} border', (tester) async {
          await tester.pumpWidget(
            themedHost(
              widget(value: value, feedbackState: FeedbackState.negative),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            _border(tester)!.color,
            negative
                ? isSameColorAs(fakeTheme.color.border.color.negative)
                : isSameColorAs(fakeTheme.color.border.defaults.normal),
          );
        });
      }

      testWidgets('a negative $name draws its checkbox in the negative look', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            widget(value: true, feedbackState: FeedbackState.negative),
          ),
        );
        await tester.pumpAndSettle();

        final box = tester.widget<StratumCheckbox>(_box);
        expect(box.feedbackState, FeedbackState.negative);
      });
    });

    group('$name layout', () {
      testWidgets('the checkbox keeps its medium box at every size', (
        tester,
      ) async {
        for (final size in [
          WidgetSize.small,
          WidgetSize.medium,
          WidgetSize.large,
        ]) {
          await tester.pumpWidget(themedHost(widget(size: size, value: true)));
          await tester.pumpAndSettle();

          expect(tester.getSize(_drawnBox), const Size.square(16));
        }
      });

      for (final direction in TextDirection.values) {
        testWidgets('under ${direction.name} the checkmark does not mirror', (
          tester,
        ) async {
          await tester.pumpWidget(
            themedHost(widget(value: true), textDirection: direction),
          );
          await tester.pumpAndSettle();

          late Path path;
          expect(
            tester.renderObject(_check.first),
            paints..something((method, arguments) {
              if (method != #drawPath) return false;
              path = arguments.first as Path;
              return true;
            }),
          );
          final metric = path.computeMetrics().first;
          expect(
            metric.getTangentForOffset(0)!.position.dx,
            lessThan(metric.getTangentForOffset(metric.length)!.position.dx),
          );
        });
      }

      testWidgets('a narrow $name wraps its text at twice the text size and '
          'clips nothing', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              SingleChildScrollView(
                child: SizedBox(
                  width: 200,
                  child: widget(
                    label: 'Send me the weekly digest by email',
                    icon: _star,
                    helperText: kind == _Kind.card
                        ? 'A short summary of what changed this week'
                        : null,
                    errorText: kind == _Kind.card
                        ? 'Pick at least one way to receive it'
                        : null,
                  ),
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        final rect = tester.getRect(_subject);
        for (final text in [
          'Send me the weekly digest by email',
          if (kind == _Kind.card) ...[
            'A short summary of what changed this week',
            'Pick at least one way to receive it',
          ],
        ]) {
          final textRect = tester.getRect(find.text(text));
          expect(textRect.bottom, lessThanOrEqualTo(rect.bottom + 0.01));
          expect(textRect.right, lessThanOrEqualTo(rect.right + 0.01));
        }
      });

      if (kind == _Kind.card) {
        testWidgets('a $name takes the width its parent gives', (tester) async {
          await tester.pumpWidget(
            themedHost(SizedBox(width: 320, child: widget())),
          );

          expect(tester.getSize(_subject).width, 320);
        });
      }
    });

    group('$name style and size', () {
      testWidgets('a $name that sets neither style nor size draws the '
          "outline look at the theme's default size", (tester) async {
        await tester.pumpWidget(themedHost(widget()));

        expect(
          _fill(tester),
          isSameColorAs(fakeTheme.color.background.control.input),
        );
        expect(
          _labelSize(tester),
          _bodySize(tester, StratumTextStyle.body.s14),
        );
      });

      testWidgets("a $name that sets no size takes the theme's default size, "
          "a group's size wins over it, and a set size wins over both", (
        tester,
      ) async {
        final small = fakeTheme.copyWith(
          defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.small),
        );
        Widget host(Widget child, {WidgetSize? group}) => themedHost(
          group == null
              ? child
              : SelectionRowDefaults(size: group, child: child),
          theme: small,
        );

        await tester.pumpWidget(host(widget()));
        expect(
          _labelSize(tester),
          _bodySize(tester, StratumTextStyle.body.s12),
        );

        await tester.pumpWidget(host(widget(), group: WidgetSize.medium));
        expect(
          _labelSize(tester),
          _bodySize(tester, StratumTextStyle.body.s14),
        );

        await tester.pumpWidget(
          host(widget(size: WidgetSize.small), group: WidgetSize.large),
        );
        expect(
          _labelSize(tester),
          _bodySize(tester, StratumTextStyle.body.s12),
        );
      });

      testWidgets('a $name that leaves style and size unset takes the nearest '
          "group's, and one that sets its own keeps it", (tester) async {
        Widget host(Widget child) => themedHost(
          SelectionRowDefaults(
            style: StratumFieldStyle.shaded,
            size: WidgetSize.small,
            child: child,
          ),
        );

        await tester.pumpWidget(host(widget()));
        await tester.pumpAndSettle();
        expect(
          _fill(tester),
          isSameColorAs(fakeTheme.color.background.defaults.surfaceLight),
        );
        expect(
          _labelSize(tester),
          _bodySize(tester, StratumTextStyle.body.s12),
        );

        await tester.pumpWidget(
          host(
            widget(size: WidgetSize.medium, style: StratumFieldStyle.outline),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          _fill(tester),
          isSameColorAs(fakeTheme.color.background.control.input),
        );
        expect(
          _labelSize(tester),
          _bodySize(tester, StratumTextStyle.body.s14),
        );
      });

      testWidgets('the label draws the semi-bold body text', (tester) async {
        await tester.pumpWidget(themedHost(widget()));

        final recipe = StratumTextStyle.body.s14
            .weight(FontWeight.w600)
            .build(tester.element(_labelText));
        final style = tester.widget<Text>(_labelText).style!;
        expect(style.fontWeight, recipe.fontWeight);
        expect(style.fontSize, recipe.fontSize);
      });

      testWidgets('keyboard and focus: the ring around a focused $name '
          "follows the surface's corner of radius.md and the gap", (
        tester,
      ) async {
        await tester.pumpWidget(_keyboardHost(widget()));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        final radius = StratumTheme.of(tester.element(_subject)).radius.md;
        expect(
          _ringRadius(tester),
          moreOrLessEquals(radius + fakeTheme.focus.outsideGap),
        );
      });
    });

    group('$name semantics', () {
      for (final (value, checked) in [(true, true), (false, false)]) {
        testWidgets('screen reader: a $name holding $value reads its label '
            'as one node, checked $checked, not as a button', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(themedHost(widget(value: value)));

          expect(find.bySemanticsLabel(_label), findsOneWidget);
          expect(
            _node(tester),
            matchesSemantics(
              label: _label,
              hasCheckedState: true,
              isChecked: checked,
              hasEnabledState: true,
              isEnabled: true,
              isFocusable: true,
              hasTapAction: true,
              hasFocusAction: true,
            ),
          );
          handle.dispose();
        });
      }

      for (final (reason, disabled, onChanged) in [
        ('disabled', true, _noop),
        ('with no onChanged', false, null),
      ]) {
        testWidgets('screen reader: a $name $reason reads one labeled node '
            'that is not enabled', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(
              widget(
                disabled: disabled,
                onChanged: onChanged == null ? null : _noop,
              ),
            ),
          );

          expect(find.bySemanticsLabel(_label), findsOneWidget);
          expect(
            _node(tester),
            matchesSemantics(
              label: _label,
              hasCheckedState: true,
              hasEnabledState: true,
              isEnabled: false,
            ),
          );
          handle.dispose();
        });
      }
    });

    group('$name keyboard', () {
      for (final (keyName, key) in [
        ('Enter', LogicalKeyboardKey.enter),
        ('Space', LogicalKeyboardKey.space),
      ]) {
        testWidgets('$keyName on the focused $name calls onChanged exactly '
            'once', (tester) async {
          final calls = <bool>[];
          await tester.pumpWidget(_keyboardHost(widget(onChanged: calls.add)));
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();

          await tester.sendKeyEvent(key);
          await tester.pump();

          expect(calls, [true]);
        });
      }

      testWidgets('Tab reaches each enabled $name once and no more', (
        tester,
      ) async {
        await tester.pumpWidget(
          _keyboardHost(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                widget(key: const ValueKey('first')),
                widget(key: const ValueKey('second')),
              ],
            ),
          ),
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_focused?.key, const ValueKey('first'));

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_focused?.key, const ValueKey('second'));
      });

      for (final (reason, disabled, onChanged) in [
        ('disabled', true, _noop),
        ('with no onChanged', false, null),
      ]) {
        testWidgets('a $name $reason takes no input and no Tab stop', (
          tester,
        ) async {
          final calls = <bool>[];
          await tester.pumpWidget(
            _keyboardHost(
              widget(
                disabled: disabled,
                onChanged: onChanged == null ? null : calls.add,
              ),
            ),
          );

          await tester.tap(_labelText, warnIfMissed: false);
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.sendKeyEvent(LogicalKeyboardKey.space);
          await tester.pump();

          expect(calls, isEmpty);
          expect(_focused, isNull);
        });
      }
    });

    group('$name disabled look', () {
      testWidgets('a blocked $name dims its label, helper, and icon each by '
          'its own share, and an enabled one dims none', (tester) async {
        Widget build({bool disabled = false, bool readOnly = false}) =>
            themedHost(
              widget(
                icon: _star,
                helperText: kind == _Kind.card ? _helper : null,
                disabled: disabled,
                onChanged: readOnly ? null : _noop,
              ),
            );
        await tester.pumpWidget(build());
        expect(_opacityAbove(tester, _labelText), 1);
        expect(_opacityAbove(tester, find.byKey(_iconKey)), 1);

        for (final blocked in [build(disabled: true), build(readOnly: true)]) {
          await tester.pumpWidget(blocked);
          expect(_opacityAbove(tester, _labelText), 0.5);
          expect(_opacityAbove(tester, find.byKey(_iconKey)), 0.5);
          if (kind == _Kind.card) {
            expect(_opacityAbove(tester, find.text(_helper)), 0.7);
          }
        }
      });

      for (final (style, token, width)
          in <
            (
              StratumFieldStyle,
              Color Function(StratumColorTokens),
              double Function(StratumThemeData),
            )
          >[
            (
              StratumFieldStyle.outline,
              (color) => color.icon.defaults.tertiary,
              (theme) => theme.border.md,
            ),
            (
              StratumFieldStyle.shaded,
              (color) => color.icon.defaults.secondary,
              (theme) => theme.border.sm,
            ),
          ]) {
        testWidgets('a disabled ${style.name} $name holding true draws the '
            'unselected border and icon', (tester) async {
          await tester.pumpWidget(
            themedHost(
              widget(icon: _star, style: style, value: true, disabled: true),
            ),
          );
          await tester.pumpAndSettle();

          expect(
            _border(tester)!.color,
            isSameColorAs(fakeTheme.color.border.defaults.normal),
          );
          expect(_border(tester)!.width, width(fakeTheme));
          expect(_iconColor(tester), isSameColorAs(token(fakeTheme.color)));
        });
      }

      testWidgets('a $name under a disabled ancestor that fades the subtree '
          'dims no part of its own', (tester) async {
        await tester.pumpWidget(
          themedHost(
            StratumDisabled(
              disabled: true,
              child: widget(icon: _star, value: true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(_opacityAbove(tester, _labelText), 1);
        expect(_opacityAbove(tester, find.byKey(_iconKey)), 1);
        expect(
          _border(tester)!.color,
          isSameColorAs(fakeTheme.color.button.primary.normal),
        );
      });
    });

    group('$name accessibility gate', () {
      testWidgets(
        'contrast and labels: text contrast and labeled tap targets pass',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _pageHost(
              widget(
                icon: _star,
                helperText: kind == _Kind.card ? _helper : null,
                errorText: kind == _Kind.card ? _error : null,
              ),
            ),
          );
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        },
      );

      testWidgets('keyboard and focus: Tab reaches the $name and shows the '
          'ring only on keyboard focus', (tester) async {
        await tester.pumpWidget(_keyboardHost(widget()));
        final idle = _ringColor(tester);

        await tester.tap(_labelText);
        await tester.pumpAndSettle();
        expect(_ringColor(tester), isSameColorAs(idle));

        await tester.pumpWidget(_keyboardHost(widget()));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

        expect(_ringColor(tester), isNot(isSameColorAs(idle)));
        expect(_ringColor(tester), isSameColorAs(fakeTheme.focus.outsideColor));
      });

      for (final (source, app, platform) in [
        ('no', false, false),
        ('app', true, false),
        ('platform', false, true),
      ]) {
        final reduced = app || platform;
        testWidgets(
          'reduced motion: with $source reduced motion one frame after the '
          'value changes the end look '
          '${reduced ? 'shows' : 'is still fading in'}',
          (tester) async {
            if (platform) {
              tester.platformDispatcher.accessibilityFeaturesTestValue =
                  const FakeAccessibilityFeatures(reduceMotion: true);
              addTearDown(
                tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
              );
            }
            Widget host(bool value) => MediaQuery(
              data: MediaQueryData(disableAnimations: app),
              child: themedHost(widget(value: value)),
            );
            await tester.pumpWidget(host(false));
            await tester.pumpAndSettle();

            await tester.pumpWidget(host(true));
            await tester.pump();

            final end = fakeTheme.color.button.primary.normal;
            expect(
              _border(tester)!.color,
              reduced ? isSameColorAs(end) : isNot(isSameColorAs(end)),
            );
            expect(
              _opacityAbove(tester, _check.first),
              reduced ? 1 : lessThan(1),
            );
          },
        );
      }

      testWidgets('reduced motion: a pointer arriving on the label shows the '
          'hovered fill at once', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: themedHost(widget(style: StratumFieldStyle.shaded)),
          ),
        );

        await _mouseAt(tester, tester.getCenter(_labelText));
        await tester.pump();

        expect(
          _fill(tester),
          isSameColorAs(
            Color.alphaBlend(
              fakeTheme.color.state.hoverLight,
              fakeTheme.color.background.defaults.surfaceLight,
            ),
          ),
        );
      });

      testWidgets('text scale: twice the text size shows no overflow', (
        tester,
      ) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              widget(
                icon: _star,
                helperText: kind == _Kind.card ? _helper : null,
                errorText: kind == _Kind.card ? _error : null,
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(tester.getSize(_drawnBox), const Size.square(16));
      });

      testWidgets('mouse cursor: every part of the $name shows the cursor a '
          'plain tap surface shows, a disabled or read-only one the '
          'forbidden cursor', (tester) async {
        final plain = await plainInkWellCursor(tester, themedHost);
        Widget build({bool disabled = false, bool readOnly = false}) => widget(
          icon: _star,
          helperText: kind == _Kind.card ? _helper : null,
          disabled: disabled,
          onChanged: readOnly ? null : _noop,
        );
        for (final (subject, cursor) in [
          (build(), plain),
          (build(disabled: true), SystemMouseCursors.forbidden),
          (build(readOnly: true), SystemMouseCursors.forbidden),
        ]) {
          await tester.pumpWidget(themedHost(withCursorSentinel(subject)));
          for (final part in [
            _labelText,
            find.byKey(_iconKey),
            if (kind == _Kind.card) find.text(_helper),
          ]) {
            expect(await cursorAt(tester, tester.getCenter(part)), cursor);
          }
        }
      });

      testWidgets('target size: every target of the $name meets the platform '
          'size', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(widget(icon: _star)));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(
          tester,
          meetsGuideline(
            const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
          ),
        );
        handle.dispose();
      });

      testWidgets('screen reader: the focused $name reads focused', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_keyboardHost(widget()));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();

        expect(
          _node(tester),
          matchesSemantics(
            label: _label,
            hasCheckedState: true,
            hasEnabledState: true,
            isEnabled: true,
            isFocusable: true,
            isFocused: true,
            hasTapAction: true,
            hasFocusAction: true,
          ),
        );
        handle.dispose();
      });

      testWidgets(
        'contrast in every theme: text contrast passes in every bundled theme',
        (tester) async {
          final handle = tester.ensureSemantics();
          final themes = [
            defaultThemeSet.light,
            defaultThemeSet.dark,
            defaultThemeSet.highContrastLight,
            defaultThemeSet.highContrastDark,
          ].nonNulls;
          for (final theme in themes) {
            await tester.pumpWidget(
              _pageHost(
                widget(
                  helperText: kind == _Kind.card ? _helper : null,
                  errorText: kind == _Kind.card ? _error : null,
                ),
                theme: theme,
              ),
            );
            await tester.pumpAndSettle();
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          }
          handle.dispose();
        },
      );

      testWidgets('contrast in every theme: the label, helper, and error '
          'paint the text tokens of each bundled theme', (tester) async {
        final themes = [
          defaultThemeSet.light,
          defaultThemeSet.dark,
          defaultThemeSet.highContrastLight,
          defaultThemeSet.highContrastDark,
        ].nonNulls;
        for (final theme in themes) {
          await tester.pumpWidget(
            _pageHost(
              widget(
                helperText: kind == _Kind.card ? _helper : null,
                errorText: kind == _Kind.card ? _error : null,
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();

          expect(
            _textColor(tester, _label),
            isSameColorAs(theme.color.text.defaults.primary),
          );
          if (kind == _Kind.card) {
            expect(
              _textColor(tester, _helper),
              isSameColorAs(theme.color.text.defaults.secondary),
            );
            expect(
              _textColor(tester, _error),
              isSameColorAs(theme.color.text.color.negative),
            );
          }
        }
      });

      testWidgets('color-only meaning: a selected $name shows its checkmark '
          'and thicker border, and the error its glyph and line, under high '
          'contrast', (tester) async {
        await tester.pumpWidget(
          _highContrastHost(
            widget(
              value: true,
              errorText: kind == _Kind.card ? _error : null,
              feedbackState: kind == _Kind.tile ? FeedbackState.negative : null,
            ),
          ),
        );
        await tester.pumpAndSettle();

        if (kind == _Kind.card) {
          expect(find.text(_warningGlyph), findsOneWidget);
          expect(find.text(_error), findsOneWidget);
        }
        expect(_opacityAbove(tester, _check.first), 1);
        expect(_border(tester)!.width, _selectedWidth);
      });

      testWidgets('pointer and drag: a tap and Space run the same action', (
        tester,
      ) async {
        var calls = 0;
        await tester.pumpWidget(
          _keyboardHost(widget(onChanged: (_) => calls++)),
        );

        await tester.tap(_labelText);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();

        expect(calls, 2);
      });

      testWidgets('theme look: the border differs between the light and dark '
          'themes', (tester) async {
        Future<Color> border(ThemeMode mode) async {
          await tester.pumpWidget(
            _pageHost(widget(value: true), theme: _themeOf(mode)),
          );
          await tester.pumpAndSettle();
          return _border(tester)!.color;
        }

        final light = await border(ThemeMode.light);

        expect(await border(ThemeMode.dark), isNot(isSameColorAs(light)));
      });

      testWidgets('theme look: a $name forced to the dark theme under a light '
          'app paints the text of the dark theme', (tester) async {
        final dark = defaultThemeSet.dark!;
        await tester.pumpWidget(
          _modeHost(
            widget(
              helperText: kind == _Kind.card ? _helper : null,
              themeMode: ThemeMode.dark,
            ),
            ThemeMode.light,
          ),
        );
        await tester.pumpAndSettle();

        expect(
          _textColor(tester, _label),
          isSameColorAs(dark.color.text.defaults.primary),
        );
        if (kind == _Kind.card) {
          expect(
            _textColor(tester, _helper),
            isSameColorAs(dark.color.text.defaults.secondary),
          );
        }
      });

      testWidgets('custom style: one set field shows and the others keep the '
          'theme default', (tester) async {
        const mark = Color(0xFFFF00FF);
        await tester.pumpWidget(
          themedHost(
            widget(
              value: true,
              customStyle: const StratumCheckboxCustomStyle(markColor: mark),
            ),
          ),
        );
        await tester.pumpAndSettle();

        _expectCheckColor(tester, mark);
        expect(
          tester.widget<DecoratedBox>(_drawnFill(tester)).decoration,
          isA<StyleDecoration>().having(
            (decoration) => decoration.color,
            'color',
            isSameColorAs(fakeTheme.color.button.primary.normal),
          ),
        );
      });
    });
  }

  group('StratumCheckboxCard lines', () {
    testWidgets('a null helperText and errorText show no line and no warning '
        'glyph', (tester) async {
      await tester.pumpWidget(themedHost(_widget(_Kind.card)));

      expect(
        find.descendant(of: _subject, matching: find.byType(Text)),
        findsOneWidget,
      );
      expect(find.text(_warningGlyph), findsNothing);
    });

    testWidgets('a helperText shows its line under the label', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(_Kind.card, helperText: _helper)),
      );

      expect(
        tester.getRect(find.text(_helper)).top,
        greaterThanOrEqualTo(tester.getRect(_labelText).bottom),
      );
    });

    testWidgets('a non-null errorText shows its line with the warning glyph '
        'and draws the checkbox in its negative look', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(_Kind.card, helperText: _helper, errorText: _error)),
      );

      expect(find.text(_error), findsOneWidget);
      expect(find.text(_warningGlyph), findsOneWidget);
      expect(
        tester.getRect(find.text(_error)).top,
        greaterThanOrEqualTo(tester.getRect(find.text(_helper)).bottom),
      );
      expect(
        tester.widget<StratumCheckbox>(_box).feedbackState,
        FeedbackState.negative,
      );
    });

    testWidgets('a negative feedbackState with no errorText shows no error '
        'line', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(_Kind.card, feedbackState: FeedbackState.negative)),
      );

      expect(find.text(_warningGlyph), findsNothing);
    });

    testWidgets('screen reader: the helper then the error read after the '
        'label on the same node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(_Kind.card, helperText: _helper, errorText: _error)),
      );

      expect(find.bySemanticsLabel(_label), findsOneWidget);
      expect(
        _node(tester),
        matchesSemantics(
          label: _label,
          hint: '$_helper\n$_error',
          hasCheckedState: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    for (final (prop, build) in <(String, Widget Function())>[
      ('label', () => _widget(_Kind.card, label: '')),
      ('helperText', () => _widget(_Kind.card, helperText: '')),
      ('errorText', () => _widget(_Kind.card, errorText: '')),
    ]) {
      testWidgets('an empty $prop fails a debug assertion naming it', (
        tester,
      ) async {
        expect(build, throwsAssertionNaming(prop));
      });
    }

    testWidgets('showSplit is off by default and draws a vertical divider '
        'between the text and the checkbox when on', (tester) async {
      await tester.pumpWidget(themedHost(_widget(_Kind.card)));
      expect(find.byType(StratumDivider), findsNothing);

      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 320,
            child: _widget(
              _Kind.card,
              showSplit: true,
              onContentPressed: () {},
            ),
          ),
        ),
      );
      final divider = tester.getRect(find.byType(StratumDivider));

      expect(divider.width, 1);
      expect(
        divider.left,
        greaterThanOrEqualTo(tester.getRect(_labelText).right),
      );
      expect(divider.right, lessThanOrEqualTo(tester.getRect(_box).left));
    });

    for (final direction in TextDirection.values) {
      testWidgets('under ${direction.name} the icon leads, the text follows, '
          'and the checkbox sits at the end', (tester) async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(width: 320, child: _widget(_Kind.card, icon: _star)),
            textDirection: direction,
          ),
        );

        final icon = tester.getCenter(find.byKey(_iconKey)).dx;
        final text = tester.getCenter(_labelText).dx;
        final box = tester.getCenter(_box).dx;
        final ltr = direction == TextDirection.ltr;
        expect(icon < text && text < box, ltr);
        expect(icon > text && text > box, !ltr);
      });
    }

    testWidgets('a label that wraps keeps the checkbox on its first line', (
      tester,
    ) async {
      const long = 'Business plan for growing teams';
      Widget host(double width) => themedHost(
        SizedBox(
          width: width,
          child: _widget(_Kind.card, label: long, helperText: _helper),
        ),
      );
      await tester.pumpWidget(host(700));
      final oneLine = tester.getSize(find.text(long)).height;

      await tester.pumpWidget(host(180));
      final label = tester.getRect(find.text(long));

      expect(label.height, greaterThan(oneLine));
      expect(
        tester.getCenter(_drawnBox).dy,
        moreOrLessEquals(label.top + oneLine / 2, epsilon: 0.5),
      );
    });
  });

  group('StratumCheckboxTile lines', () {
    testWidgets('a tile draws only its label: it has no helper or error '
        'line', (tester) async {
      await tester.pumpWidget(themedHost(_widget(_Kind.tile, icon: _star)));

      expect(
        find.descendant(of: _subject, matching: find.byType(Text)),
        findsOneWidget,
      );
      expect(find.text(_warningGlyph), findsNothing);
    });

    testWidgets('the label is centered under the icon', (tester) async {
      await tester.pumpWidget(themedHost(_widget(_Kind.tile, icon: _star)));

      final tile = tester.getRect(_subject);
      expect(
        tester.getCenter(find.byKey(_iconKey)).dx,
        moreOrLessEquals(tile.center.dx, epsilon: 0.5),
      );
      expect(
        tester.getCenter(_labelText).dx,
        moreOrLessEquals(tile.center.dx, epsilon: 0.5),
      );
      expect(
        tester.getRect(find.byKey(_iconKey)).bottom,
        lessThanOrEqualTo(tester.getRect(_labelText).top),
      );
    });

    testWidgets('a tile is square at its Figma side and never stretches to a '
        'wider parent', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(_Kind.tile, label: 'A', icon: _star)),
      );
      expect(_surfaceRect(tester).size, const Size.square(_tileSide));

      await tester.pumpWidget(
        themedHost(
          SizedBox(width: 200, child: _widget(_Kind.tile, label: 'A')),
        ),
      );
      expect(_surfaceRect(tester).size, const Size.square(_tileSide));
    });

    testWidgets('a tile with a customSize is square at that side, in a wide '
        'parent too', (tester) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 400,
            child: _widget(_Kind.tile, label: 'A', customSize: 120),
          ),
        ),
      );

      expect(_surfaceRect(tester).size, const Size.square(120));
    });

    testWidgets('a tile in a parent narrower than its Figma side takes the '
        'parent width, keeps its height, and lays out without error', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: _tileSide / 2,
            child: _widget(_Kind.tile, label: 'A', icon: _star),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_subject), const Size(_tileSide / 2, _tileSide));
    });

    testWidgets('a tile grows taller for wrapped text and clips nothing', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: _tileSide,
            child: _widget(
              _Kind.tile,
              label: 'Weekly digest sent by email',
              icon: _star,
            ),
          ),
        ),
      );

      final tile = tester.getRect(_subject);
      expect(tile.height, greaterThan(_tileSide));
      expect(
        tester.getRect(find.text('Weekly digest sent by email')).bottom,
        lessThanOrEqualTo(tile.bottom),
      );
    });

    for (final (value, shown) in [(true, true), (false, false)]) {
      testWidgets('a tile holding $value ${shown ? 'shows' : 'hides'} its '
          'checkbox badge', (tester) async {
        await tester.pumpWidget(
          themedHost(_widget(_Kind.tile, value: value, icon: _star)),
        );
        await tester.pumpAndSettle();

        expect(_badgeOpacity(tester), shown ? 1 : 0);
      });
    }

    testWidgets('a hidden badge still reads checked state and the label to a '
        'screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(_Kind.tile)));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel(_label), findsOneWidget);
      expect(
        _node(tester),
        matchesSemantics(
          label: _label,
          hasCheckedState: true,
          isChecked: false,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    for (final direction in TextDirection.values) {
      testWidgets('under ${direction.name} the badge sits at the top end of '
          'the tile', (tester) async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(width: 160, child: _widget(_Kind.tile, value: true)),
            textDirection: direction,
          ),
        );
        await tester.pumpAndSettle();

        final tile = _surfaceRect(tester);
        final badge = tester.getRect(_drawnBox);
        expect(badge.top, tile.top + _badgeInset);
        if (direction == TextDirection.ltr) {
          expect(badge.right, tile.right - _badgeInset);
        } else {
          expect(badge.left, tile.left + _badgeInset);
        }
      });
    }

    testWidgets('a negative tile draws the negative border selected or '
        'not, and shows no error line', (tester) async {
      for (final value in [true, false]) {
        await tester.pumpWidget(
          themedHost(
            _widget(
              _Kind.tile,
              value: value,
              feedbackState: FeedbackState.negative,
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          _border(tester)!.color,
          isSameColorAs(fakeTheme.color.border.color.negative),
        );
        expect(_border(tester)!.width, _selectedWidth);
        expect(find.text(_warningGlyph), findsNothing);
      }
    });

    for (final scale in [1.0, 2.0]) {
      testWidgets('a ticked tile with a long label and no icon keeps its text '
          'clear of the badge at text scale $scale', (tester) async {
        const long = 'Weekly digest sent by email every Monday morning';
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: themedHost(
              SingleChildScrollView(
                child: SizedBox(
                  width: _tileSide,
                  child: _widget(_Kind.tile, value: true, label: long),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final text = tester.getRect(find.text(long));
        expect(text.overlaps(tester.getRect(_drawnBox)), isFalse);
        expect(
          text.top,
          greaterThanOrEqualTo(tester.getRect(_drawnBox).bottom),
        );
      });
    }

    testWidgets('a one-line tile with an icon keeps its Figma height', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: _tileSide,
            child: _widget(_Kind.tile, label: 'Wi-Fi', icon: _star),
          ),
        ),
      );

      expect(tester.getSize(_subject).height, _tileSide);
    });

    testWidgets('an empty label fails a debug assertion naming it', (
      tester,
    ) async {
      expect(
        () => _widget(_Kind.tile, label: ''),
        throwsAssertionNaming('label'),
      );
    });
  });

  group('StratumCheckboxCard split', () {
    Widget split({
      Key? key,
      bool value = false,
      VoidCallback? onContentPressed,
      ValueChanged<bool>? onChanged = _noop,
      bool disabled = false,
      Widget? icon,
      String? helperText,
      String? errorText,
    }) => SizedBox(
      width: 320,
      child: _widget(
        _Kind.card,
        key: key,
        value: value,
        showSplit: true,
        onContentPressed: onContentPressed ?? () {},
        onChanged: onChanged,
        disabled: disabled,
        icon: icon,
        helperText: helperText,
        errorText: errorText,
      ),
    );

    Finder contentSide() =>
        find.ancestor(of: _labelText, matching: find.byType(StratumInkWell));
    Finder controlSide() =>
        find.ancestor(of: _box, matching: find.byType(StratumInkWell));

    /// The overlay color below the tap surface [side], null with none.
    Color? overlayOf(WidgetTester tester, Finder side) {
      final overlay = find
          .descendant(
            of: find.descendant(of: side, matching: find.byType(InkWell)),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is DecoratedBox &&
                  widget.position == DecorationPosition.foreground,
            ),
          )
          .first;
      final color =
          (tester.widget<DecoratedBox>(overlay).decoration as BoxDecoration)
              .color;
      return color == null || color.a == 0 ? null : color;
    }

    /// The tap surface that holds the primary focus, or null with none.
    StratumInkWell? focusedSurface() => FocusManager
        .instance
        .primaryFocus
        ?.context
        ?.findAncestorWidgetOfExactType<StratumInkWell>();

    testWidgets('showSplit true with a null onContentPressed fails a debug '
        'assertion naming it', (tester) async {
      expect(
        () => _widget(_Kind.card, showSplit: true),
        throwsAssertionNaming('onContentPressed'),
      );
    });

    testWidgets('showSplit false with a null onContentPressed builds one '
        'target that calls onChanged', (tester) async {
      final calls = <bool>[];
      await tester.pumpWidget(
        themedHost(_widget(_Kind.card, onChanged: calls.add)),
      );

      await tester.tap(_labelText);

      expect(
        find.descendant(of: _subject, matching: find.byType(StratumInkWell)),
        findsOneWidget,
      );
      expect(calls, [true]);
    });

    testWidgets('a tap on the icon, label, helper, or empty part of the '
        'content side calls onContentPressed and never onChanged', (
      tester,
    ) async {
      final changes = <bool>[];
      var presses = 0;
      await tester.pumpWidget(
        themedHost(
          split(
            icon: _star,
            helperText: _helper,
            onChanged: changes.add,
            onContentPressed: () => presses++,
          ),
        ),
      );

      await tester.tap(find.byKey(_iconKey));
      await tester.tap(_labelText);
      await tester.tap(find.text(_helper));
      final content = tester.getRect(contentSide());
      await tester.tapAt(content.bottomRight - const Offset(4, 4));

      expect(presses, 4);
      expect(changes, isEmpty);
    });

    testWidgets('a tap on the checkbox or the empty part of the control side '
        'calls onChanged and never onContentPressed', (tester) async {
      final changes = <bool>[];
      var presses = 0;
      await tester.pumpWidget(
        themedHost(
          split(onChanged: changes.add, onContentPressed: () => presses++),
        ),
      );

      await tester.tap(_drawnBox, warnIfMissed: false);
      final control = tester.getRect(controlSide());
      await tester.tapAt(control.bottomRight - const Offset(4, 4));

      expect(changes, [true, true]);
      expect(presses, 0);
    });

    for (final direction in TextDirection.values) {
      testWidgets('under ${direction.name} the content side leads, the divider '
          'follows, and the control side sits at the end', (tester) async {
        await tester.pumpWidget(themedHost(split(), textDirection: direction));

        final content = tester.getRect(contentSide());
        final divider = tester.getRect(find.byType(StratumDivider));
        final control = tester.getRect(controlSide());
        if (direction == TextDirection.ltr) {
          expect(content.right, lessThanOrEqualTo(divider.left));
          expect(divider.right, lessThanOrEqualTo(control.left));
        } else {
          expect(control.right, lessThanOrEqualTo(divider.left));
          expect(divider.right, lessThanOrEqualTo(content.left));
        }
      });
    }

    testWidgets('each side takes its own Tab stop and Space calls its own '
        'action', (tester) async {
      final changes = <bool>[];
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(
          split(onChanged: changes.add, onContentPressed: () => presses++),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusedSurface(), tester.widget(contentSide()));
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(presses, 1);
      expect(changes, isEmpty);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusedSurface(), tester.widget(controlSide()));
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(presses, 1);
      expect(changes, [true]);
    });

    testWidgets('each side holds its own focus ring', (tester) async {
      await tester.pumpWidget(_keyboardHost(split()));

      expect(
        find.descendant(
          of: _subject,
          matching: find.byType(StratumFocusBorder),
        ),
        findsNWidgets(2),
      );
    });

    testWidgets('screen reader: the control side reads the checkbox named by '
        'the label with the helper and error after it, the content side a '
        'button named by the label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(split(helperText: _helper, errorText: _error)),
      );

      expect(find.bySemanticsLabel(_label), findsNWidgets(2));
      expect(
        tester.getSemantics(controlSide()),
        matchesSemantics(
          label: _label,
          hint: '$_helper\n$_error',
          hasCheckedState: true,
          isChecked: false,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(
        tester.getSemantics(contentSide()),
        matchesSemantics(
          label: _label,
          hint: '$_helper\n$_error',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('each side draws its own hover and press look', (tester) async {
      await tester.pumpWidget(themedHost(split()));
      final state = fakeTheme.color.state;
      expect(overlayOf(tester, contentSide()), isNull);
      expect(overlayOf(tester, controlSide()), isNull);

      final mouse = await _mouseAt(tester, tester.getCenter(_labelText));
      await tester.pumpAndSettle();
      expect(overlayOf(tester, contentSide()), isSameColorAs(state.hover));
      expect(overlayOf(tester, controlSide()), isNull);

      await mouse.down(tester.getCenter(_labelText));
      await tester.pumpAndSettle();
      expect(overlayOf(tester, contentSide()), isSameColorAs(state.press));
      expect(overlayOf(tester, controlSide()), isNull);
      await mouse.up();

      await mouse.moveTo(tester.getCenter(_box));
      await tester.pumpAndSettle();
      expect(overlayOf(tester, contentSide()), isNull);
      expect(overlayOf(tester, controlSide()), isSameColorAs(state.hover));
    });

    testWidgets('disabled blocks both sides: no tap, no Tab stop', (
      tester,
    ) async {
      final changes = <bool>[];
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(
          split(
            disabled: true,
            onChanged: changes.add,
            onContentPressed: () => presses++,
          ),
        ),
      );

      await tester.tap(_labelText, warnIfMissed: false);
      await tester.tap(_drawnBox, warnIfMissed: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(changes, isEmpty);
      expect(presses, 0);
      expect(focusedSurface(), isNull);
    });

    testWidgets('read-only blocks the control side only: the content side '
        'still calls onContentPressed and is the one Tab stop', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(
          split(onChanged: null, onContentPressed: () => presses++),
        ),
      );

      await tester.tap(_drawnBox, warnIfMissed: false);
      await tester.tap(_labelText);
      expect(presses, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusedSurface(), tester.widget(contentSide()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusedSurface(), tester.widget(contentSide()));
    });

    testWidgets('screen reader: a read-only split card reads the control side '
        'not enabled and the content side enabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(split(onChanged: null)));

      expect(
        tester.getSemantics(controlSide()),
        matchesSemantics(
          label: _label,
          hasCheckedState: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      expect(
        tester.getSemantics(contentSide()),
        matchesSemantics(
          label: _label,
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('target size: both sides of a split card meet the platform '
        'size', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(split(icon: _star)));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      handle.dispose();
    });

    testWidgets('text scale: a narrow split card at twice the text size shows '
        'no overflow and keeps both sides inside the card', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(
            SingleChildScrollView(
              child: SizedBox(
                width: 200,
                child: _widget(
                  _Kind.card,
                  label: 'Send me the weekly digest by email',
                  helperText: 'A short summary of what changed this week',
                  errorText: 'Pick at least one way to receive it',
                  showSplit: true,
                  onContentPressed: () {},
                  icon: _star,
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final card = tester.getRect(_subject);
      final sides = find.descendant(
        of: _subject,
        matching: find.byType(StratumInkWell),
      );
      expect(sides, findsNWidgets(2));
      for (final side in [sides.at(0), sides.at(1)]) {
        final rect = tester.getRect(side);
        expect(rect.left, greaterThanOrEqualTo(card.left - 0.01));
        expect(rect.right, lessThanOrEqualTo(card.right + 0.01));
        expect(rect.bottom, lessThanOrEqualTo(card.bottom + 0.01));
      }
      expect(
        tester
            .getRect(find.text('A short summary of what changed this week'))
            .bottom,
        lessThanOrEqualTo(card.bottom + 0.01),
      );
    });

    testWidgets(
      'mouse cursor: a split card shows a plain tap surface cursor on '
      'the content side and on an enabled control side, the forbidden cursor '
      'on a read-only or disabled control side',
      (tester) async {
        final plain = await plainInkWellCursor(tester, themedHost);
        Future<MouseCursor> over(Widget card, Finder part) async {
          await tester.pumpWidget(themedHost(withCursorSentinel(card)));
          return cursorAt(tester, tester.getCenter(part));
        }

        expect(await over(split(), _labelText), plain);
        expect(await over(split(), _box), plain);
        expect(await over(split(onChanged: null), _labelText), plain);
        expect(
          await over(split(onChanged: null), _box),
          SystemMouseCursors.forbidden,
        );
        expect(
          await over(split(disabled: true), _labelText),
          SystemMouseCursors.forbidden,
        );
        expect(
          await over(split(disabled: true), _box),
          SystemMouseCursors.forbidden,
        );
      },
    );
  });

  group('StratumCheckboxTile square', () {
    testWidgets('a tile grows taller than its side only when its text cannot '
        'fit, at twice the text size, and clips nothing', (tester) async {
      const long = 'Weekly digest sent by email every Monday';
      Widget host(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: themedHost(
          SingleChildScrollView(
            child: _widget(_Kind.tile, label: long, customSize: 120),
          ),
        ),
      );
      await tester.pumpWidget(host(1));
      expect(_surfaceRect(tester).width, 120);
      expect(_surfaceRect(tester).height, greaterThanOrEqualTo(120));

      await tester.pumpWidget(host(2));
      final tile = _surfaceRect(tester);
      expect(tile.width, 120);
      expect(tile.height, greaterThan(120));
      expect(
        tester.getRect(find.text(long)).bottom,
        lessThanOrEqualTo(tile.bottom),
      );
    });

    testWidgets('a short label at the one-line scale keeps the tile square '
        'at its customSize', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(_Kind.tile, label: 'Wi-Fi', customSize: 140)),
      );

      expect(_surfaceRect(tester).size, const Size.square(140));
    });
    testWidgets('a tile at the smallest side stays square with a one-line '
        'label', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(_Kind.tile, label: 'A', customSize: selectionTileMinSide),
        ),
      );

      expect(
        _surfaceRect(tester).size,
        const Size.square(selectionTileMinSide),
      );
    });

    testWidgets('a customSize below the smallest side fails a debug assertion '
        'naming it', (tester) async {
      expect(
        () => _widget(_Kind.tile, customSize: selectionTileMinSide - 1),
        throwsAssertionNaming('customSize'),
      );
    });

    for (final side in [_tileSide, 120.0]) {
      testWidgets('a tile with an icon stays square at a customSize of $side', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            _widget(_Kind.tile, label: 'A', icon: _star, customSize: side),
          ),
        );

        expect(_surfaceRect(tester).size, Size.square(side));
      });
    }

    testWidgets('a customSize below the side that holds the icon fails a '
        'debug assertion naming it', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(_Kind.tile, icon: _star, customSize: selectionTileMinSide),
        ),
      );

      expect(tester.takeException(), isAssertionNaming('customSize'));
    });

    testWidgets('a smaller 4xs space in the theme lowers the side that '
        'holds the icon', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(_Kind.tile, label: 'A', icon: _star, customSize: 92),
          theme: _spaced('4xs', 0),
        ),
      );

      expect(_surfaceRect(tester).size, const Size.square(92));
    });

    testWidgets('a larger 4xs space in the theme raises the side that '
        'holds the icon', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(_Kind.tile, label: 'A', icon: _star, customSize: _tileSide),
          theme: _spaced('4xs', 10),
        ),
      );

      expect(tester.takeException(), isAssertionNaming('customSize'));
    });
  });
}

/// A small box that stands for an icon with a semantics label of its own.
class _IconProbe extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const SizedBox.square(dimension: 8);
}

double? _labelSize(WidgetTester tester) =>
    tester.widget<Text>(find.text(_label)).style?.fontSize;

/// The size the body text recipe [recipe] resolves to under the app's theme.
double? _bodySize(WidgetTester tester, StratumTextStyle recipe) =>
    recipe.build(tester.element(find.text(_label))).fontSize;

/// The decorated box of the nested checkbox that holds its fill.
Finder _drawnFill(WidgetTester tester) =>
    find.descendant(of: _drawnBox, matching: find.byType(DecoratedBox)).first;
