import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toggle/stratum_toggle_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_row.dart'
    show SelectionRowDefaults, SelectionRowScope, selectionTileMinSide;
import 'package:flutter_stratum_ui/src/components/control/toggle/card_toggle.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/tile_toggle.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle.dart';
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

const _label = 'Email alerts';
const _helper = 'Tell me when a build finishes';
const _error = 'Could not save, try again';
const _warningGlyph = '⚠';
const ValueKey<String> _iconKey = ValueKey('icon');

/// The Figma side of a tile, which it never draws below.
const double _tileSide = 96;

/// The smallest side that holds the track, the icon, and one label line.
const double _stackedIconFloor = 84;

/// The width of the border a negative card or tile draws.
const double _negativeWidth = 2;

/// The medium track and knob Figma draws inside a card and a tile.
const Size _trackSize = Size(28, 16);
const double _knobSide = 12;

enum _Kind { card, tile }

void _noop(bool? value) {}

Type _typeOf<T>() => T;

Type _staticTypeOf<T>(T value) => T;

Widget _widget(
  _Kind kind, {
  Key? key,
  bool? value = false,
  String label = _label,
  String? helperText,
  String? errorText,
  bool showSplit = false,
  VoidCallback? onContentPressed,
  Widget? icon,
  String? mixedLabel,
  String? loadingLabel,
  FeedbackState? feedbackState,
  StratumFieldStyle? style,
  WidgetSize? size,
  double? customSize,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  bool loading = false,
  ThemeMode? themeMode,
  ValueChanged<bool?>? onChanged = _noop,
  StratumToggleCustomStyle? customStyle,
}) => switch (kind) {
  _Kind.card => StratumCardToggle(
    key: key,
    value: value,
    label: label,
    helperText: helperText,
    errorText: errorText,
    showSplit: showSplit,
    onContentPressed: onContentPressed,
    icon: icon,
    mixedLabel: mixedLabel,
    loadingLabel: loadingLabel,
    feedbackState: feedbackState,
    style: style,
    size: size,
    state: state,
    disabled: disabled,
    loading: loading,
    themeMode: themeMode,
    onChanged: onChanged,
    customStyle: customStyle,
  ),
  _Kind.tile => StratumTileToggle(
    key: key,
    value: value,
    label: label,
    icon: icon,
    mixedLabel: mixedLabel,
    loadingLabel: loadingLabel,
    feedbackState: feedbackState,
    style: style,
    size: size,
    customSize: customSize,
    state: state,
    disabled: disabled,
    loading: loading,
    themeMode: themeMode,
    onChanged: onChanged,
    customStyle: customStyle,
  ),
};

Finder get _subject => find.byWidgetPredicate(
  (widget) => widget is StratumCardToggle || widget is StratumTileToggle,
);

Finder get _toggle => find.byType(StratumToggle);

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

/// [child] read in [locale]'s built-in strings.
Widget _inLocale(Locale locale, Widget child) => themedHost(
  Localizations(
    locale: locale,
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: child,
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

/// The painted track: the outermost tight box wider than it is tall.
Finder get _track => find
    .descendant(
      of: _toggle,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is ConstrainedBox &&
            widget.constraints.isTight &&
            widget.constraints.minWidth > widget.constraints.minHeight,
      ),
    )
    .first;

/// The decorated boxes directly inside the track, outermost first.
Iterable<DecoratedBox> _trackDecorations(WidgetTester tester) sync* {
  var node = tester.widget<ConstrainedBox>(_track).child;
  while (node is DecoratedBox) {
    yield node;
    node = node.child;
  }
}

/// The fill the track paints, or null with none.
Color? _trackFill(WidgetTester tester) {
  for (final box in _trackDecorations(tester)) {
    if (box.decoration case StyleDecoration(:final color?)) return color;
  }
  return null;
}

/// The knob of a medium toggle: the first 12 px tight square in the track.
Finder get _knob => find
    .descendant(
      of: _track,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is ConstrainedBox &&
            widget.constraints ==
                const BoxConstraints.tightFor(
                  width: _knobSide,
                  height: _knobSide,
                ),
      ),
    )
    .first;

/// The color the knob paints.
Color? _knobColor(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: _knob, matching: find.byType(DecoratedBox)).first,
  );
  return (box.decoration as StyleDecoration).color;
}

/// The spinner arc the loading look nests.
Finder get _arc => find.descendant(
  of: _subject,
  matching: find.byType(CircularProgressIndicator),
);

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
      (widget) => widget is StratumCardToggle || widget is StratumTileToggle,
    );

Future<TestGesture> _mouseAt(WidgetTester tester, Offset at) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(at);
  return gesture;
}

/// Lets every fade and slide finish; `pumpAndSettle` never returns while a
/// loading toggle's spinner turns.
Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

SemanticsNode _node(WidgetTester tester) =>
    tester.getSemantics(find.bySemanticsLabel(_label));

/// A point in the surface, clear of the label, the icon, and the track.
Offset _emptyCorner(WidgetTester tester) =>
    _surfaceRect(tester).bottomRight - const Offset(4, 4);

/// A press on the track, moved past the touch slop, where the drag is
/// accepted and starts counting the pointer's moves.
Future<TestGesture> _grabTrack(WidgetTester tester) async {
  final gesture = await tester.startGesture(tester.getCenter(_track));
  await gesture.moveBy(const Offset(20, 0));
  return gesture;
}

double? _labelSize(WidgetTester tester) =>
    tester.widget<Text>(find.text(_label)).style?.fontSize;

/// The size the body text recipe [recipe] resolves to under the app's theme.
double? _bodySize(WidgetTester tester, StratumTextStyle recipe) =>
    recipe.build(tester.element(find.text(_label))).fontSize;

void main() {
  group('value and callback types', () {
    test('the value is a bool? and onChanged takes a bool?, as the bare '
        'toggle does', () {
      const card = StratumCardToggle(
        value: null,
        label: _label,
        onChanged: _noop,
      );
      const tile = StratumTileToggle(
        value: null,
        label: _label,
        onChanged: _noop,
      );

      expect(_staticTypeOf(card.value), _typeOf<bool?>());
      expect(_staticTypeOf(tile.value), _typeOf<bool?>());
      expect(_staticTypeOf(card.onChanged), _typeOf<void Function(bool?)?>());
      expect(_staticTypeOf(tile.onChanged), _typeOf<void Function(bool?)?>());
    });
  });

  for (final kind in _Kind.values) {
    final name = kind == _Kind.card ? 'StratumCardToggle' : 'StratumTileToggle';

    Widget widget({
      Key? key,
      bool? value = false,
      String label = _label,
      String? helperText,
      String? errorText,
      bool showSplit = false,
      VoidCallback? onContentPressed,
      Widget? icon,
      String? mixedLabel,
      String? loadingLabel,
      FeedbackState? feedbackState,
      StratumFieldStyle? style,
      WidgetSize? size,
      double? customSize,
      FullWidgetState state = FullWidgetState.normal,
      bool disabled = false,
      bool loading = false,
      ThemeMode? themeMode,
      ValueChanged<bool?>? onChanged = _noop,
      StratumToggleCustomStyle? customStyle,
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
      mixedLabel: mixedLabel,
      loadingLabel: loadingLabel,
      feedbackState: feedbackState,
      style: style,
      size: size,
      customSize: customSize,
      state: state,
      disabled: disabled,
      loading: loading,
      themeMode: themeMode,
      onChanged: onChanged,
      customStyle: customStyle,
    );

    group('$name target', () {
      for (final (value, next) in [
        (false, true),
        (true, false),
        (null, true),
      ]) {
        testWidgets('a tap on the label of a $name holding $value calls '
            'onChanged once with $next', (tester) async {
          final calls = <bool?>[];
          await tester.pumpWidget(
            themedHost(widget(value: value, onChanged: calls.add)),
          );

          await tester.tap(_labelText);

          expect(calls, [next]);
        });
      }

      testWidgets('a tap on the icon, the track, and the empty part of the '
          'surface each activates the whole $name once', (tester) async {
        final calls = <bool?>[];
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: 320,
              child: widget(icon: _star, onChanged: calls.add),
            ),
          ),
        );

        await tester.tap(find.byKey(_iconKey));
        await tester.tap(_track);
        await tester.tapAt(_emptyCorner(tester));

        expect(calls, [true, true, true]);
      });

      testWidgets('the track draws no tap surface of its own, so the $name '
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

      testWidgets('the $name hands its tap surface to the track only: the '
          'label, helper, error, and divider sit outside that hand-over', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            widget(
              helperText: kind == _Kind.card ? _helper : null,
              errorText: kind == _Kind.card ? _error : null,
              showSplit: kind == _Kind.card,
              onContentPressed: kind == _Kind.card ? () {} : null,
            ),
          ),
        );

        expect(
          find.ancestor(of: _toggle, matching: find.byType(SelectionRowScope)),
          findsOneWidget,
        );
        for (final outside in [
          _labelText,
          if (kind == _Kind.card) ...[
            find.text(_helper),
            find.text(_error),
            find.byType(StratumDivider),
          ],
        ]) {
          expect(
            find.ancestor(
              of: outside,
              matching: find.byType(SelectionRowScope),
            ),
            findsNothing,
          );
        }
      });

      testWidgets('a pointer resting on the label draws the shaded surface '
          'hovered and a press on it draws it pressed', (tester) async {
        await tester.pumpWidget(
          themedHost(widget(style: StratumFieldStyle.shaded)),
        );
        final color = fakeTheme.color;
        final base = color.background.defaults.surfaceLight;

        final mouse = await _mouseAt(tester, tester.getCenter(_labelText));
        await _settle(tester);
        expect(
          _fill(tester),
          isSameColorAs(Color.alphaBlend(color.state.hoverLight, base)),
        );

        await mouse.down(tester.getCenter(_labelText));
        await _settle(tester);
        expect(
          _fill(tester),
          isSameColorAs(Color.alphaBlend(color.state.pressLight, base)),
        );
        await mouse.up();
      });
    });

    group('$name drag', () {
      for (final (value, dx, expected) in <(bool, double, bool?)>[
        (false, 30, true),
        (true, -30, false),
        (false, -30, null),
        (true, 30, null),
      ]) {
        final result = expected == null ? 'never' : 'once with $expected';
        testWidgets('a drag of $dx px on the track of a $name holding $value '
            'calls onChanged $result on release', (tester) async {
          final calls = <bool?>[];
          await tester.pumpWidget(
            themedHost(widget(value: value, onChanged: calls.add)),
          );

          final gesture = await _grabTrack(tester);
          await gesture.moveBy(Offset(dx, 0));
          await tester.pump();
          expect(calls, isEmpty);
          await gesture.up();
          await tester.pump();

          expect(calls, expected == null ? isEmpty : [expected]);
        });
      }

      testWidgets('the knob follows a drag on the track inside the $name', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(widget()));
        await _settle(tester);
        final rest = tester.getRect(_knob);

        final gesture = await _grabTrack(tester);
        await gesture.moveBy(const Offset(6, 0));
        await tester.pump();

        expect(tester.getRect(_knob).left, greaterThan(rest.left));
        await gesture.up();
      });

      testWidgets('a drag that starts on the label calls nothing and leaves '
          'the knob at rest', (tester) async {
        final calls = <bool?>[];
        await tester.pumpWidget(themedHost(widget(onChanged: calls.add)));
        await _settle(tester);
        final rest = tester.getRect(_knob);

        final gesture = await tester.startGesture(tester.getCenter(_labelText));
        await gesture.moveBy(const Offset(20, 0));
        await gesture.moveBy(const Offset(60, 0));
        await tester.pump();
        await gesture.up();
        await _settle(tester);

        expect(calls, isEmpty);
        expect(tester.getRect(_knob), rectMoreOrLessEquals(rest));
      });

      testWidgets('a drag that starts on the track does not also run the '
          '$name tap', (tester) async {
        final calls = <bool?>[];
        await tester.pumpWidget(themedHost(widget(onChanged: calls.add)));

        final gesture = await _grabTrack(tester);
        await gesture.moveBy(const Offset(30, 0));
        await gesture.up();
        await _settle(tester);

        expect(calls, [true]);
      });

      for (final (reason, build) in <(String, Widget Function(List<bool?>))>[
        ('mixed', (calls) => widget(value: null, onChanged: calls.add)),
        ('loading', (calls) => widget(loading: true, onChanged: calls.add)),
        ('disabled', (calls) => widget(disabled: true, onChanged: calls.add)),
        ('read-only', (calls) => widget(onChanged: null)),
      ]) {
        testWidgets('a $reason $name takes no drag on its track', (
          tester,
        ) async {
          final calls = <bool?>[];
          await tester.pumpWidget(themedHost(build(calls)));
          await _settle(tester);
          final rest = tester.getRect(_knob);

          final gesture = await _grabTrack(tester);
          await gesture.moveBy(const Offset(30, 0));
          await tester.pump();
          expect(tester.getRect(_knob), rectMoreOrLessEquals(rest));
          await gesture.up();
          await tester.pump();

          expect(calls, isEmpty);
        });
      }

      testWidgets('under right-to-left a drag toward the start side turns '
          'the $name on and a drag toward the end side does nothing', (
        tester,
      ) async {
        final calls = <bool?>[];
        await tester.pumpWidget(
          themedHost(
            widget(onChanged: calls.add),
            textDirection: TextDirection.rtl,
          ),
        );

        var gesture = await tester.startGesture(tester.getCenter(_track));
        await gesture.moveBy(const Offset(20, 0));
        await gesture.moveBy(const Offset(30, 0));
        await gesture.up();
        await tester.pump();
        expect(calls, isEmpty);

        gesture = await tester.startGesture(tester.getCenter(_track));
        await gesture.moveBy(const Offset(-20, 0));
        await gesture.moveBy(const Offset(-30, 0));
        await gesture.up();
        await tester.pump();

        expect(calls, [true]);
      });

      testWidgets('mouse cursor: the knob of a $name keeps the cursor a plain '
          'tap surface shows while a mouse drags it', (tester) async {
        final plain = await plainInkWellCursor(tester, themedHost);
        await tester.pumpWidget(themedHost(withCursorSentinel(widget())));
        final rest = tester.getRect(_knob);
        expect(
          await cursorWhileMouseDrags(
            tester,
            tester.getCenter(_knob),
            const Offset(4, 0),
            whileHeld: (mouse) async {
              await mouse.moveBy(const Offset(2, 0));
              await tester.pump();
              expect(tester.getRect(_knob).left, greaterThan(rest.left));
            },
          ),
          plain,
        );
      });
    });

    group('$name loading and mixed', () {
      testWidgets('a loading $name refuses a tap on the label, Enter, and '
          'Space but keeps its Tab stop', (tester) async {
        final calls = <bool?>[];
        await tester.pumpWidget(
          _keyboardHost(widget(loading: true, onChanged: calls.add)),
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.tap(_labelText);
        await tester.tap(_track);
        await tester.pump();

        expect(calls, isEmpty);
        expect(_focused, isNotNull);
      });

      testWidgets('a loading $name draws the spinner arc in place of the '
          'knob', (tester) async {
        for (final value in <bool?>[true, null]) {
          await tester.pumpWidget(
            themedHost(widget(value: value, loading: true)),
          );
          await _settle(tester);

          expect(_arc, findsOneWidget);
          expect(_opacityAbove(tester, _knob), 0);
        }
      });

      testWidgets('a loading $name keeps its value for when loading ends', (
        tester,
      ) async {
        final calls = <bool?>[];
        Widget host({required bool loading}) => themedHost(
          widget(value: true, loading: loading, onChanged: calls.add),
        );
        await tester.pumpWidget(host(loading: true));
        await tester.tap(_labelText);

        await tester.pumpWidget(host(loading: false));
        await _settle(tester);

        expect(calls, isEmpty);
        expect(_opacityAbove(tester, _knob), 1);
        await tester.tap(_labelText);
        expect(calls, [false]);
      });

      testWidgets('a mixed $name draws no knob and a tap turns it on', (
        tester,
      ) async {
        final calls = <bool?>[];
        await tester.pumpWidget(
          themedHost(widget(value: null, onChanged: calls.add)),
        );
        await _settle(tester);

        expect(_opacityAbove(tester, _knob), 0);
        await tester.tap(_labelText);
        expect(calls, [true]);
      });

      for (final (locale, partly, saving) in [
        (const Locale('en'), 'Partly on', 'Saving'),
        (const Locale('th'), 'เปิดบางส่วน', 'กำลังบันทึก'),
      ]) {
        testWidgets('screen reader: a mixed $name reads the '
            '${locale.languageCode} built-in $partly as the value of its one '
            'node', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_inLocale(locale, widget(value: null)));

          expect(find.bySemanticsLabel(_label), findsOneWidget);
          expect(
            _node(tester),
            matchesSemantics(
              label: _label,
              value: partly,
              hasToggledState: true,
              hasEnabledState: true,
              isEnabled: true,
              isFocusable: true,
              hasTapAction: true,
              hasFocusAction: true,
            ),
          );
          handle.dispose();
        });

        testWidgets('screen reader: a loading $name reads the '
            '${locale.languageCode} built-in $saving as the value of its one '
            'node and keeps its on state', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _inLocale(locale, widget(value: true, loading: true)),
          );

          expect(find.bySemanticsLabel(_label), findsOneWidget);
          expect(
            _node(tester),
            matchesSemantics(
              label: _label,
              value: saving,
              hasToggledState: true,
              isToggled: true,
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

      testWidgets('screen reader: mixedLabel and loadingLabel replace the '
          'built-in strings on the $name', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            widget(
              value: null,
              mixedLabel: 'Some on',
              loadingLabel: 'Applying',
            ),
          ),
        );
        expect(_node(tester).value, 'Some on');

        await tester.pumpWidget(
          themedHost(
            widget(
              value: null,
              loading: true,
              mixedLabel: 'Some on',
              loadingLabel: 'Applying',
            ),
          ),
        );

        expect(_node(tester).value, 'Applying');
        handle.dispose();
      });

      for (final (prop, build) in <(String, Widget Function())>[
        ('mixedLabel', () => widget(mixedLabel: '')),
        ('loadingLabel', () => widget(loadingLabel: '')),
        ('label', () => widget(label: '')),
      ]) {
        testWidgets('an empty $prop fails a debug assertion naming it', (
          tester,
        ) async {
          expect(build, throwsAssertionNaming(prop));
        });
      }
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
        testWidgets('the ${style.name} icon of a ${value ? 'on' : 'off'} '
            '$name takes its icon token', (tester) async {
          await tester.pumpWidget(
            themedHost(widget(icon: _star, style: style, value: value)),
          );

          expect(_iconColor(tester), isSameColorAs(token(fakeTheme.color)));
        });
      }
    });

    group('$name look', () {
      for (final (style, face, fill, border, width)
          in <
            (
              StratumFieldStyle,
              FullWidgetState,
              Color Function(StratumColorTokens),
              Color Function(StratumColorTokens),
              double Function(StratumThemeData),
            )
          >[
            (
              StratumFieldStyle.outline,
              FullWidgetState.normal,
              (color) => color.background.control.input,
              (color) => color.border.defaults.normal,
              (theme) => theme.border.md,
            ),
            (
              StratumFieldStyle.outline,
              FullWidgetState.hovered,
              (color) => color.background.control.input,
              (color) => color.border.defaults.hover,
              (theme) => theme.border.md,
            ),
            (
              StratumFieldStyle.outline,
              FullWidgetState.pressed,
              (color) => color.background.control.input,
              (color) => color.border.defaults.active,
              (theme) => theme.border.md,
            ),
            (
              StratumFieldStyle.shaded,
              FullWidgetState.normal,
              (color) => color.background.defaults.surfaceLight,
              (color) => color.border.defaults.normal,
              (theme) => theme.border.sm,
            ),
            (
              StratumFieldStyle.shaded,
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
              FullWidgetState.pressed,
              (color) => Color.alphaBlend(
                color.state.pressLight,
                color.background.defaults.surfaceLight,
              ),
              (color) => color.border.defaults.normal,
              (theme) => theme.border.sm,
            ),
          ]) {
        for (final value in [true, false]) {
          testWidgets('a ${style.name} $name holding $value in the '
              '${face.name} state keeps its plain card border and Figma '
              'fill', (tester) async {
            await tester.pumpWidget(
              themedHost(widget(style: style, value: value, state: face)),
            );
            await _settle(tester);

            expect(_fill(tester), isSameColorAs(fill(fakeTheme.color)));
            expect(
              _border(tester)!.color,
              isSameColorAs(border(fakeTheme.color)),
            );
            expect(_border(tester)!.width, width(fakeTheme));
          });
        }
      }

      for (final value in [true, false]) {
        final thick = kind == _Kind.tile || value;
        testWidgets('a negative $name holding $value draws the '
            '${thick ? 'negative' : 'plain'} border', (tester) async {
          await tester.pumpWidget(
            themedHost(
              widget(value: value, feedbackState: FeedbackState.negative),
            ),
          );
          await _settle(tester);

          expect(
            _border(tester)!.color,
            thick
                ? isSameColorAs(fakeTheme.color.border.color.negative)
                : isSameColorAs(fakeTheme.color.border.defaults.normal),
          );
          expect(
            _border(tester)!.width,
            thick ? _negativeWidth : fakeTheme.border.md,
          );
        });
      }

      testWidgets('a negative $name draws its track in the negative look', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            widget(value: true, feedbackState: FeedbackState.negative),
          ),
        );
        await _settle(tester);

        expect(
          tester.widget<StratumToggle>(_toggle).feedbackState,
          FeedbackState.negative,
        );
      });
    });

    group('$name layout', () {
      testWidgets('the surface fill and border change over the fast duration, '
          'not the micro one', (tester) async {
        await tester.pumpWidget(themedHost(widget()));

        final surface = tester
            .widgetList<ContainerLayout>(
              find.descendant(
                of: _subject,
                matching: find.byType(ContainerLayout),
              ),
            )
            .firstWhere((layout) => layout.style?.animationStyle != null);

        expect(
          fakeTheme.animation.fast.duration,
          isNot(fakeTheme.animation.micro.duration),
        );
        expect(
          surface.style?.animationStyle?.duration,
          fakeTheme.animation.fast.duration,
        );
      });

      testWidgets('the track keeps its medium size at every size', (
        tester,
      ) async {
        for (final size in [
          WidgetSize.small,
          WidgetSize.medium,
          WidgetSize.large,
        ]) {
          await tester.pumpWidget(themedHost(widget(size: size, value: true)));
          await _settle(tester);

          expect(tester.getSize(_track), _trackSize);
        }
      });

      for (final direction in TextDirection.values) {
        testWidgets('under ${direction.name} the knob of an on $name rests at '
            'the end of the track', (tester) async {
          await tester.pumpWidget(
            themedHost(widget(value: true), textDirection: direction),
          );
          await _settle(tester);

          final track = tester.getRect(_track);
          final knob = tester.getRect(_knob);
          if (direction == TextDirection.ltr) {
            expect(knob.right, lessThan(track.right));
            expect(knob.center.dx, greaterThan(track.center.dx));
          } else {
            expect(knob.left, greaterThan(track.left));
            expect(knob.center.dx, lessThan(track.center.dx));
          }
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
        await _settle(tester);
        expect(
          _fill(tester),
          isSameColorAs(fakeTheme.color.background.defaults.surfaceLight),
        );
        expect(
          _labelSize(tester),
          _bodySize(tester, StratumTextStyle.body.s12),
        );
        expect(tester.getSize(_track), _trackSize);

        await tester.pumpWidget(
          host(
            widget(size: WidgetSize.medium, style: StratumFieldStyle.outline),
          ),
        );
        await _settle(tester);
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
      for (final (value, toggled) in [(true, true), (false, false)]) {
        testWidgets('screen reader: a $name holding $value reads one switch '
            'node that is ${toggled ? 'on' : 'off'}, not a button', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(themedHost(widget(value: value)));

          expect(find.bySemanticsLabel(_label), findsOneWidget);
          expect(
            _node(tester),
            matchesSemantics(
              label: _label,
              hasToggledState: true,
              isToggled: toggled,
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
              hasToggledState: true,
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
          final calls = <bool?>[];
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
          final calls = <bool?>[];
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
          'its own share, and an enabled or loading one dims none', (
        tester,
      ) async {
        Widget build({
          bool disabled = false,
          bool readOnly = false,
          bool loading = false,
        }) => themedHost(
          widget(
            icon: _star,
            helperText: kind == _Kind.card ? _helper : null,
            disabled: disabled,
            loading: loading,
            onChanged: readOnly ? null : _noop,
          ),
        );
        for (final open in [build(), build(loading: true)]) {
          await tester.pumpWidget(open);
          expect(_opacityAbove(tester, _labelText), 1);
          expect(_opacityAbove(tester, find.byKey(_iconKey)), 1);
        }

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
            'unselected icon and the plain border', (tester) async {
          await tester.pumpWidget(
            themedHost(
              widget(icon: _star, style: style, value: true, disabled: true),
            ),
          );
          await _settle(tester);

          expect(
            _border(tester)!.color,
            isSameColorAs(fakeTheme.color.border.defaults.normal),
          );
          expect(_border(tester)!.width, width(fakeTheme));
          expect(_iconColor(tester), isSameColorAs(token(fakeTheme.color)));
        });
      }

      testWidgets('a blocked $name draws the track in its disabled look', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(widget(value: true, disabled: true)),
        );
        await _settle(tester);

        expect(
          _trackFill(tester),
          isSameColorAs(fakeTheme.color.background.defaults.normalInverse),
        );
      });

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
        await _settle(tester);

        expect(_opacityAbove(tester, _labelText), 1);
        expect(_opacityAbove(tester, find.byKey(_iconKey)), 1);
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
                value: true,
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
          'value changes the knob '
          '${reduced ? 'is at its end' : 'is still sliding'}',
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
            await tester.pumpWidget(host(true));
            await _settle(tester);
            final target = tester.getRect(_knob);

            await tester.pumpWidget(host(false));
            await _settle(tester);
            await tester.pumpWidget(host(true));
            await tester.pump();

            final settled = rectMoreOrLessEquals(target);
            expect(tester.getRect(_knob), reduced ? settled : isNot(settled));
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
        expect(tester.getSize(_track), _trackSize);
      });

      testWidgets('mouse cursor: every part of the $name shows the cursor a '
          'plain tap surface shows, a disabled, read-only, or loading one the '
          'forbidden cursor', (tester) async {
        final plain = await plainInkWellCursor(tester, themedHost);
        Widget build({
          bool disabled = false,
          bool readOnly = false,
          bool loading = false,
        }) => widget(
          icon: _star,
          helperText: kind == _Kind.card ? _helper : null,
          disabled: disabled,
          loading: loading,
          onChanged: readOnly ? null : _noop,
        );
        for (final (subject, cursor) in [
          (build(), plain),
          (build(disabled: true), SystemMouseCursors.forbidden),
          (build(readOnly: true), SystemMouseCursors.forbidden),
          (build(loading: true), SystemMouseCursors.forbidden),
        ]) {
          await tester.pumpWidget(themedHost(withCursorSentinel(subject)));
          for (final part in [
            _labelText,
            find.byKey(_iconKey),
            _track,
            if (kind == _Kind.card) find.text(_helper),
          ]) {
            expect(await cursorAt(tester, tester.getCenter(part)), cursor);
          }
        }
      });

      for (final size in [
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
      ]) {
        testWidgets('target size: every target of the ${size.name} $name '
            'meets the platform size', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(themedHost(widget(icon: _star, size: size)));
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
      }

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
            hasToggledState: true,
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
                  value: true,
                  helperText: kind == _Kind.card ? _helper : null,
                  errorText: kind == _Kind.card ? _error : null,
                ),
                theme: theme,
              ),
            );
            await _settle(tester);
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
                value: true,
                helperText: kind == _Kind.card ? _helper : null,
                errorText: kind == _Kind.card ? _error : null,
              ),
              theme: theme,
            ),
          );
          await _settle(tester);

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

      testWidgets('color-only meaning: on moves the knob, mixed hides it, '
          'loading shows the arc, and the error shows its warning glyph and '
          'line, a negative $name its thicker border, under high contrast', (
        tester,
      ) async {
        await tester.pumpWidget(_highContrastHost(widget()));
        await _settle(tester);
        final off = tester.getRect(_knob).left;

        await tester.pumpWidget(_highContrastHost(widget(value: true)));
        await _settle(tester);
        expect(tester.getRect(_knob).left, greaterThan(off));

        await tester.pumpWidget(_highContrastHost(widget(value: null)));
        await _settle(tester);
        expect(_opacityAbove(tester, _knob), 0);

        await tester.pumpWidget(_highContrastHost(widget(loading: true)));
        await tester.pump();
        expect(_arc, findsOneWidget);

        await tester.pumpWidget(
          _highContrastHost(
            widget(
              value: true,
              errorText: kind == _Kind.card ? _error : null,
              feedbackState: kind == _Kind.tile ? FeedbackState.negative : null,
            ),
          ),
        );
        await _settle(tester);
        if (kind == _Kind.card) {
          expect(find.text(_warningGlyph), findsOneWidget);
          expect(find.text(_error), findsOneWidget);
        }
        expect(_border(tester)!.width, _negativeWidth);
      });

      testWidgets('pointer and drag: a tap, Space, and a drag past half reach '
          'the same value', (tester) async {
        final calls = <bool?>[];
        await tester.pumpWidget(_keyboardHost(widget(onChanged: calls.add)));

        await tester.tap(_labelText);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        await tester.drag(_track, const Offset(30, 0));
        await tester.pump();

        expect(calls, [true, true, true]);
      });

      testWidgets('theme look: the surface border differs between the light '
          'and dark themes', (tester) async {
        Future<Color> border(ThemeMode mode) async {
          await tester.pumpWidget(
            _pageHost(widget(value: true), theme: _themeOf(mode)),
          );
          await _settle(tester);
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
              value: true,
              helperText: kind == _Kind.card ? _helper : null,
              themeMode: ThemeMode.dark,
            ),
            ThemeMode.light,
          ),
        );
        await _settle(tester);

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
        Future<void> pump(StratumToggleCustomStyle? custom) async {
          await tester.pumpWidget(themedHost(widget(customStyle: custom)));
          await _settle(tester);
        }

        await pump(null);
        final themeFill = _trackFill(tester)!;
        final themeKnob = _knobColor(tester)!;

        await pump(
          const StratumToggleCustomStyle(knobColor: Color(0xFF00AA00)),
        );
        expect(_knobColor(tester), isSameColorAs(const Color(0xFF00AA00)));
        expect(_trackFill(tester), isSameColorAs(themeFill));

        await pump(
          const StratumToggleCustomStyle(background: Color(0xFF123456)),
        );
        expect(_trackFill(tester), isSameColorAs(const Color(0xFF123456)));
        expect(_knobColor(tester), isSameColorAs(themeKnob));
      });
    });
  }

  group('StratumCardToggle lines', () {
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
        'and draws the track in its negative look', (tester) async {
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
        tester.widget<StratumToggle>(_toggle).feedbackState,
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
          hasToggledState: true,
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
        'between the text and the track when on', (tester) async {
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
      expect(divider.right, lessThanOrEqualTo(tester.getRect(_track).left));
    });

    for (final direction in TextDirection.values) {
      testWidgets('under ${direction.name} the icon leads, the text follows, '
          'and the track sits at the end', (tester) async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(width: 320, child: _widget(_Kind.card, icon: _star)),
            textDirection: direction,
          ),
        );

        final icon = tester.getCenter(find.byKey(_iconKey)).dx;
        final text = tester.getCenter(_labelText).dx;
        final track = tester.getCenter(_track).dx;
        final ltr = direction == TextDirection.ltr;
        expect(icon < text && text < track, ltr);
        expect(icon > text && text > track, !ltr);
      });
    }

    testWidgets('a label that wraps keeps the track on its first line', (
      tester,
    ) async {
      const long = 'Email alerts for every build that finishes';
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
        tester.getCenter(_track).dy,
        moreOrLessEquals(label.top + oneLine / 2, epsilon: 0.5),
      );
    });

    testWidgets('the label keeps the primary text color whether the card is '
        'on or off', (tester) async {
      for (final value in [true, false]) {
        await tester.pumpWidget(themedHost(_widget(_Kind.card, value: value)));
        await _settle(tester);

        expect(
          _textColor(tester, _label),
          isSameColorAs(fakeTheme.color.text.defaults.primary),
        );
      }
    });
  });

  group('StratumTileToggle lines', () {
    testWidgets('a tile draws only its label: it has no helper or error '
        'line', (tester) async {
      await tester.pumpWidget(themedHost(_widget(_Kind.tile, icon: _star)));

      expect(
        find.descendant(of: _subject, matching: find.byType(Text)),
        findsOneWidget,
      );
      expect(find.text(_warningGlyph), findsNothing);
    });

    testWidgets('the track shows whether the tile is on or off, so no badge '
        'hides or shows', (tester) async {
      for (final value in [true, false]) {
        await tester.pumpWidget(themedHost(_widget(_Kind.tile, value: value)));
        await _settle(tester);

        for (final fade in tester.widgetList<AnimatedOpacity>(
          find.ancestor(of: _track, matching: find.byType(AnimatedOpacity)),
        )) {
          expect(fade.opacity, 1);
        }
        expect(_opacityAbove(tester, _track), 1);
        expect(tester.getSize(_track), _trackSize);
      }
    });

    testWidgets('the track, the icon, and the label stack in that order, '
        'centered on the tile', (tester) async {
      await tester.pumpWidget(themedHost(_widget(_Kind.tile, icon: _star)));
      await _settle(tester);

      final tile = tester.getRect(_subject);
      final track = tester.getRect(_track);
      final icon = tester.getRect(find.byKey(_iconKey));
      final label = tester.getRect(_labelText);
      expect(track.bottom, lessThanOrEqualTo(icon.top));
      expect(icon.bottom, lessThanOrEqualTo(label.top));
      for (final part in [track, icon, label]) {
        expect(part.center.dx, moreOrLessEquals(tile.center.dx, epsilon: 0.5));
      }
    });

    testWidgets('a tile with no icon draws the track over the label with the '
        'Figma gap and sits as Figma centers it, 2 px above the middle', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: _tileSide,
            child: _widget(_Kind.tile, label: 'Wi-Fi'),
          ),
        ),
      );
      await _settle(tester);

      final space = StratumTheme.of(tester.element(_subject)).space;
      final tile = tester.getRect(_subject);
      final track = tester.getRect(_track);
      final label = tester.getRect(find.text('Wi-Fi'));
      expect(
        label.top - track.bottom,
        moreOrLessEquals(space.xs2, epsilon: 0.5),
      );
      expect(
        (track.top + label.bottom) / 2 - tile.top,
        moreOrLessEquals(space.xs4 + (_tileSide - space.xs4) / 2, epsilon: 0.5),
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

    for (final (value, style, token)
        in <(bool, StratumFieldStyle, Color Function(StratumColorTokens))>[
          (false, StratumFieldStyle.outline, (c) => c.text.defaults.secondary),
          (true, StratumFieldStyle.outline, (c) => c.text.defaults.primary),
          (false, StratumFieldStyle.shaded, (c) => c.text.defaults.secondary),
          (true, StratumFieldStyle.shaded, (c) => c.text.defaults.primary),
        ]) {
      testWidgets('the label of an ${value ? 'on' : 'off'} ${style.name} tile '
          'paints its ${value ? 'primary' : 'secondary'} text token', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(_widget(_Kind.tile, value: value, style: style)),
        );
        await _settle(tester);

        expect(
          _textColor(tester, _label),
          isSameColorAs(token(fakeTheme.color)),
        );
      });
    }

    testWidgets('the label of a mixed, loading, or negative off tile keeps '
        'the secondary token, and a blocked off tile draws the primary one '
        'under its dimming', (tester) async {
      for (final subject in [
        _widget(_Kind.tile, value: null),
        _widget(_Kind.tile, loading: true),
        _widget(_Kind.tile, feedbackState: FeedbackState.negative),
      ]) {
        await tester.pumpWidget(themedHost(subject));
        await _settle(tester);
        expect(
          _textColor(tester, _label),
          isSameColorAs(fakeTheme.color.text.defaults.secondary),
        );
      }

      for (final blocked in [
        _widget(_Kind.tile, disabled: true),
        _widget(_Kind.tile, onChanged: null),
      ]) {
        await tester.pumpWidget(themedHost(blocked));
        await _settle(tester);
        expect(
          _textColor(tester, _label),
          isSameColorAs(fakeTheme.color.text.defaults.primary),
        );
        expect(_opacityAbove(tester, _labelText), 0.5);
      }
    });

    testWidgets('a negative tile draws the negative border on or off, and '
        'shows no error line', (tester) async {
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
        await _settle(tester);

        expect(
          _border(tester)!.color,
          isSameColorAs(fakeTheme.color.border.color.negative),
        );
        expect(_border(tester)!.width, _negativeWidth);
        expect(find.text(_warningGlyph), findsNothing);
      }
    });
  });

  group('StratumCardToggle split', () {
    Widget split({
      Key? key,
      bool? value = false,
      VoidCallback? onContentPressed,
      ValueChanged<bool?>? onChanged = _noop,
      bool disabled = false,
      bool loading = false,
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
        loading: loading,
        icon: icon,
        helperText: helperText,
        errorText: errorText,
      ),
    );

    Finder contentSide() =>
        find.ancestor(of: _labelText, matching: find.byType(StratumInkWell));
    Finder controlSide() =>
        find.ancestor(of: _toggle, matching: find.byType(StratumInkWell));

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
      final calls = <bool?>[];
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
      final changes = <bool?>[];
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

    testWidgets('a tap on the track or the empty part of the control side '
        'calls onChanged and never onContentPressed', (tester) async {
      final changes = <bool?>[];
      var presses = 0;
      await tester.pumpWidget(
        themedHost(
          split(onChanged: changes.add, onContentPressed: () => presses++),
        ),
      );

      await tester.tap(_track, warnIfMissed: false);
      final control = tester.getRect(controlSide());
      await tester.tapAt(control.bottomRight - const Offset(4, 4));

      expect(changes, [true, true]);
      expect(presses, 0);
    });

    testWidgets('a drag on the track still calls onChanged once on release '
        'and never onContentPressed', (tester) async {
      final changes = <bool?>[];
      var presses = 0;
      await tester.pumpWidget(
        themedHost(
          split(onChanged: changes.add, onContentPressed: () => presses++),
        ),
      );

      final gesture = await _grabTrack(tester);
      await gesture.moveBy(const Offset(30, 0));
      await gesture.up();
      await tester.pump();

      expect(changes, [true]);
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
      final changes = <bool?>[];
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

    testWidgets('screen reader: the control side reads the switch named by '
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
          hasToggledState: true,
          isToggled: false,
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
      await _settle(tester);
      final state = fakeTheme.color.state;
      expect(overlayOf(tester, contentSide()), isNull);
      expect(overlayOf(tester, controlSide()), isNull);

      final mouse = await _mouseAt(tester, tester.getCenter(_labelText));
      await _settle(tester);
      expect(overlayOf(tester, contentSide()), isSameColorAs(state.hover));
      expect(overlayOf(tester, controlSide()), isNull);

      await mouse.down(tester.getCenter(_labelText));
      await _settle(tester);
      expect(overlayOf(tester, contentSide()), isSameColorAs(state.press));
      expect(overlayOf(tester, controlSide()), isNull);
      await mouse.up();

      await mouse.moveTo(tester.getCenter(_toggle));
      await _settle(tester);
      expect(overlayOf(tester, contentSide()), isNull);
      expect(overlayOf(tester, controlSide()), isSameColorAs(state.hover));
    });

    testWidgets('disabled blocks both sides: no tap, no Tab stop', (
      tester,
    ) async {
      final changes = <bool?>[];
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
      await tester.tap(_track, warnIfMissed: false);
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

      await tester.tap(_track, warnIfMissed: false);
      await tester.tap(_labelText);
      expect(presses, 1);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusedSurface(), tester.widget(contentSide()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusedSurface(), tester.widget(contentSide()));
    });

    testWidgets('loading blocks the control side only: the content side '
        'still calls onContentPressed, the track and Space call nothing', (
      tester,
    ) async {
      final changes = <bool?>[];
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(
          split(
            loading: true,
            onChanged: changes.add,
            onContentPressed: () => presses++,
          ),
        ),
      );

      await tester.tap(_track, warnIfMissed: false);
      await tester.tap(_labelText);
      expect(presses, 1);
      expect(changes, isEmpty);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      expect(focusedSurface(), tester.widget(controlSide()));
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(presses, 1);
      expect(changes, isEmpty);
    });

    testWidgets('screen reader: a read-only split card reads the control side '
        'not enabled and the content side enabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(split(onChanged: null)));

      expect(
        tester.getSemantics(controlSide()),
        matchesSemantics(
          label: _label,
          hasToggledState: true,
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
      'on a read-only, loading, or disabled control side',
      (tester) async {
        final plain = await plainInkWellCursor(tester, themedHost);
        Future<MouseCursor> over(Widget card, Finder part) async {
          await tester.pumpWidget(themedHost(withCursorSentinel(card)));
          return cursorAt(tester, tester.getCenter(part));
        }

        expect(await over(split(), _labelText), plain);
        expect(await over(split(), _toggle), plain);
        for (final blocked in [split(onChanged: null), split(loading: true)]) {
          expect(await over(blocked, _labelText), plain);
          expect(await over(blocked, _toggle), SystemMouseCursors.forbidden);
        }
        expect(
          await over(split(disabled: true), _labelText),
          SystemMouseCursors.forbidden,
        );
        expect(
          await over(split(disabled: true), _toggle),
          SystemMouseCursors.forbidden,
        );
      },
    );
  });

  group('StratumTileToggle square', () {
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

    for (final side in [_stackedIconFloor, 120.0]) {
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
          _widget(_Kind.tile, icon: _star, customSize: _stackedIconFloor - 1),
        ),
      );

      expect(tester.takeException(), isAssertionNaming('customSize'));
    });

    testWidgets('a smaller 2xs space in the theme lowers the side that holds '
        'the icon', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(_Kind.tile, label: 'A', icon: _star, customSize: 76),
          theme: _spaced('2xs', 4),
        ),
      );

      expect(_surfaceRect(tester).size, const Size.square(76));
    });

    testWidgets('a larger 2xs space in the theme raises the side that holds '
        'the icon', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            _Kind.tile,
            label: 'A',
            icon: _star,
            customSize: _stackedIconFloor,
          ),
          theme: _spaced('2xs', 10),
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
