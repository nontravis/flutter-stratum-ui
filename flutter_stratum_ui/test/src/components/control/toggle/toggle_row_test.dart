import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toggle/stratum_toggle_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_row.dart'
    show SelectionRowDefaults, SelectionRowScope;
import 'package:flutter_stratum_ui/src/components/control/toggle/left_toggle.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/right_toggle.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle.dart';
import 'package:flutter_stratum_ui/src/components/display/divider/divider.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/feedback_state.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'Email alerts';
const _helper = 'Tell me when a build finishes';
const _error = 'Could not save, try again';
const _warningGlyph = '⚠';

void _noop(bool? value) {}

Widget _row({
  required bool left,
  Key? key,
  bool? value = false,
  String label = _label,
  String? helperText,
  String? errorText,
  bool showSplit = false,
  VoidCallback? onContentPressed,
  String? mixedLabel,
  String? loadingLabel,
  FeedbackState? feedbackState,
  StratumFieldStyle? style,
  WidgetSize? size = WidgetSize.large,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  bool loading = false,
  ThemeMode? themeMode,
  ValueChanged<bool?>? onChanged = _noop,
  StratumToggleCustomStyle? customStyle,
}) => left
    ? StratumLeftToggle(
        key: key,
        value: value,
        label: label,
        helperText: helperText,
        errorText: errorText,
        showSplit: showSplit,
        onContentPressed: onContentPressed,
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
      )
    : StratumRightToggle(
        key: key,
        value: value,
        label: label,
        helperText: helperText,
        errorText: errorText,
        showSplit: showSplit,
        onContentPressed: onContentPressed,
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
      );

Finder get _subject => find.byWidgetPredicate(
  (widget) => widget is StratumLeftToggle || widget is StratumRightToggle,
);

Finder get _toggle => find.byType(StratumToggle);

Finder get _labelText => find.text(_label);

/// The cell that holds the label, helper, and error, which fills the row
/// beside the track.
Finder get _textCell =>
    find.ancestor(of: _labelText, matching: find.byType(Expanded)).first;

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

/// The color the text [data] paints.
Color? _textColor(WidgetTester tester, String data) =>
    tester.widget<Text>(find.text(data)).style?.color;

StratumThemeData _themeOf(ThemeMode mode) =>
    mode == ThemeMode.dark ? defaultThemeSet.dark! : defaultThemeSet.light;

/// The painted track: the outermost tight box wider than it is tall, whose
/// child chain holds the fill and the border.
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
Iterable<DecoratedBox> _decorations(WidgetTester tester) sync* {
  var node = tester.widget<ConstrainedBox>(_track).child;
  while (node is DecoratedBox) {
    yield node;
    node = node.child;
  }
}

/// The fill the track paints, or null with none.
Color? _fill(WidgetTester tester) {
  for (final box in _decorations(tester)) {
    if (box.decoration case StyleDecoration(:final color?)) return color;
  }
  return null;
}

/// The border the track paints, or null with none.
BorderSide? _border(WidgetTester tester) {
  for (final box in _decorations(tester)) {
    if (box.decoration case BoxDecoration(:final Border border)) {
      return border.top;
    }
  }
  return null;
}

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

/// The knob of a LARGE toggle: the first 16 px tight square inside the track.
Finder get _knob => find
    .descendant(
      of: _track,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is ConstrainedBox &&
            widget.constraints ==
                const BoxConstraints.tightFor(width: 16, height: 16),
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

/// The dash of a LARGE mixed toggle.
Finder get _dash => find.byWidgetPredicate(
  (widget) =>
      widget is ConstrainedBox &&
      widget.constraints == const BoxConstraints.tightFor(width: 10, height: 2),
);

/// The spinner arc the loading look nests.
Finder get _arc => find.descendant(
  of: _subject,
  matching: find.byType(CircularProgressIndicator),
);

/// The corner radius of the inner edge of the ring the row's tap surface
/// paints, the last `drawDRRect`.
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

/// The color of the ring the row's tap surface paints, the last `drawDRRect`.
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

/// The row that holds the primary focus, or null with none.
Widget? get _focusedRow =>
    FocusManager.instance.primaryFocus?.context?.findAncestorWhere<Widget>(
      (widget) => widget is StratumLeftToggle || widget is StratumRightToggle,
    );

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

/// Whether the primary focus sits inside a row.
bool get _focusInside => _focusedRow != null;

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

/// A point in the middle of the row, clear of the label and the track.
Offset _emptyMiddle(WidgetTester tester) => tester.getRect(_subject).center;

/// A press on the track, moved past the touch slop, where the drag is
/// accepted and starts counting the pointer's moves.
Future<TestGesture> _grabTrack(WidgetTester tester) async {
  final gesture = await tester.startGesture(tester.getCenter(_track));
  await gesture.moveBy(const Offset(20, 0));
  return gesture;
}

void main() {
  for (final left in [true, false]) {
    final name = left ? 'StratumLeftToggle' : 'StratumRightToggle';

    Widget row({
      Key? key,
      bool? value = false,
      String label = _label,
      String? helperText,
      String? errorText,
      bool showSplit = false,
      VoidCallback? onContentPressed,
      String? mixedLabel,
      String? loadingLabel,
      FeedbackState? feedbackState,
      StratumFieldStyle? style,
      WidgetSize? size = WidgetSize.large,
      FullWidgetState state = FullWidgetState.normal,
      bool disabled = false,
      bool loading = false,
      ThemeMode? themeMode,
      ValueChanged<bool?>? onChanged = _noop,
      StratumToggleCustomStyle? customStyle,
    }) => _row(
      left: left,
      key: key,
      value: value,
      label: label,
      helperText: helperText,
      errorText: errorText,
      showSplit: showSplit,
      onContentPressed: onContentPressed ?? (showSplit ? () {} : null),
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
    );

    group('$name target', () {
      for (final (value, next) in [
        (false, true),
        (true, false),
        (null, true),
      ]) {
        testWidgets('a tap on the label of a row holding $value calls '
            'onChanged once with $next', (tester) async {
          final calls = <bool?>[];
          await tester.pumpWidget(
            themedHost(row(value: value, onChanged: calls.add)),
          );

          await tester.tap(_labelText);

          expect(calls, [next]);
        });
      }

      testWidgets('a tap on the helper text, the track, and the empty end of '
          'the row each activates the whole row once', (tester) async {
        final calls = <bool?>[];
        await tester.pumpWidget(
          themedHost(row(helperText: _helper, onChanged: calls.add)),
        );

        await tester.tap(find.text(_helper));
        await tester.tap(_track);
        await tester.tapAt(_emptyMiddle(tester));

        expect(calls, [true, true, true]);
      });

      testWidgets('the track draws no tap surface of its own, so the row '
          'holds one focus ring', (tester) async {
        await tester.pumpWidget(_keyboardHost(row()));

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

      testWidgets('the row hands its tap surface to the track only: the label, '
          'helper, error, and divider sit outside that hand-over, so a '
          'control placed there keeps its own tap surface', (tester) async {
        await tester.pumpWidget(
          themedHost(
            row(helperText: _helper, errorText: _error, showSplit: true),
          ),
        );

        expect(
          find.ancestor(of: _toggle, matching: find.byType(SelectionRowScope)),
          findsOneWidget,
        );
        for (final outside in [
          _labelText,
          find.text(_helper),
          find.text(_error),
          find.byType(StratumDivider),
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

      testWidgets('a pointer resting on the label draws the track hovered and '
          'a press on the label draws it pressed', (tester) async {
        await tester.pumpWidget(themedHost(row()));
        final color = fakeTheme.color;

        final mouse = await _mouseAt(tester, tester.getCenter(_labelText));
        await _settle(tester);
        expect(
          _border(tester)!.color,
          isSameColorAs(color.border.defaults.hover),
        );

        await mouse.down(tester.getCenter(_labelText));
        await _settle(tester);
        expect(
          _border(tester)!.color,
          isSameColorAs(color.border.defaults.active),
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
        testWidgets('a drag of $dx px on the track of a row holding $value '
            'calls onChanged $result on release', (tester) async {
          final calls = <bool?>[];
          await tester.pumpWidget(
            themedHost(row(value: value, onChanged: calls.add)),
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

      testWidgets('the knob follows a drag on the track inside the row', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(row()));
        await _settle(tester);
        final rest = tester.getRect(_knob);

        final gesture = await _grabTrack(tester);
        await gesture.moveBy(const Offset(10, 0));
        await tester.pump();

        expect(tester.getRect(_knob).left, greaterThan(rest.left));
        await gesture.up();
      });

      testWidgets('a drag that starts on the label calls nothing and leaves '
          'the knob at rest', (tester) async {
        final calls = <bool?>[];
        await tester.pumpWidget(
          themedHost(row(helperText: _helper, onChanged: calls.add)),
        );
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

      testWidgets('a drag that starts on the track does not also run the row '
          'tap', (tester) async {
        final calls = <bool?>[];
        await tester.pumpWidget(themedHost(row(onChanged: calls.add)));

        final gesture = await _grabTrack(tester);
        await gesture.moveBy(const Offset(30, 0));
        await gesture.up();
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        expect(calls, [true]);
      });

      for (final (reason, build) in <(String, Widget Function(List<bool?>))>[
        ('mixed', (calls) => row(value: null, onChanged: calls.add)),
        ('loading', (calls) => row(loading: true, onChanged: calls.add)),
        ('disabled', (calls) => row(disabled: true, onChanged: calls.add)),
        ('read-only', (calls) => row(onChanged: null)),
      ]) {
        testWidgets('a $reason row takes no drag on its track', (tester) async {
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

      testWidgets('under right-to-left a drag toward the start side turns the '
          'row on and a drag toward the end side does nothing', (tester) async {
        final calls = <bool?>[];
        await tester.pumpWidget(
          themedHost(
            row(onChanged: calls.add),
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

      testWidgets('mouse cursor: the knob of a row keeps the cursor a plain '
          'tap surface shows while a mouse drags it', (tester) async {
        final plain = await plainInkWellCursor(tester, themedHost);
        await tester.pumpWidget(themedHost(withCursorSentinel(row())));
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
      testWidgets('a loading row refuses a tap on the label, Enter, and Space '
          'but keeps its Tab stop', (tester) async {
        final calls = <bool?>[];
        await tester.pumpWidget(
          _keyboardHost(row(loading: true, onChanged: calls.add)),
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.tap(_labelText);
        await tester.tap(_track);
        await tester.pump();

        expect(calls, isEmpty);
        expect(_focusInside, isTrue);
      });

      testWidgets('a loading row draws the spinner arc in place of the knob '
          'and no dash', (tester) async {
        for (final value in <bool?>[true, null]) {
          await tester.pumpWidget(themedHost(row(value: value, loading: true)));
          await _settle(tester);

          expect(_arc, findsOneWidget);
          expect(_opacityAbove(tester, _knob), 0);
          expect(_opacityAbove(tester, _dash), 0);
        }
      });

      testWidgets('a loading row keeps its value for when loading ends', (
        tester,
      ) async {
        final calls = <bool?>[];
        Widget host({required bool loading}) => themedHost(
          row(value: true, loading: loading, onChanged: calls.add),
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

      testWidgets('a mixed row draws the dash and no knob and a tap turns it '
          'on', (tester) async {
        final calls = <bool?>[];
        await tester.pumpWidget(
          themedHost(row(value: null, onChanged: calls.add)),
        );
        await _settle(tester);

        expect(_opacityAbove(tester, _dash), 1);
        expect(_opacityAbove(tester, _knob), 0);
        await tester.tap(_labelText);
        expect(calls, [true]);
      });

      for (final (locale, partly, saving) in [
        (const Locale('en'), 'Partly on', 'Saving'),
        (const Locale('th'), 'เปิดบางส่วน', 'กำลังบันทึก'),
      ]) {
        testWidgets('screen reader: a mixed row reads the '
            '${locale.languageCode} built-in $partly as the value of its one '
            'node', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _inLocale(locale, row(value: null, helperText: _helper)),
          );

          expect(find.bySemanticsLabel(_label), findsOneWidget);
          expect(
            _node(tester),
            matchesSemantics(
              label: _label,
              hint: _helper,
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

        testWidgets('screen reader: a loading row reads the '
            '${locale.languageCode} built-in $saving as the value of its one '
            'node and keeps its on state', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _inLocale(
              locale,
              row(value: true, loading: true, helperText: _helper),
            ),
          );

          expect(find.bySemanticsLabel(_label), findsOneWidget);
          expect(
            _node(tester),
            matchesSemantics(
              label: _label,
              hint: _helper,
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
          'built-in strings on the row', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            row(value: null, mixedLabel: 'Some on', loadingLabel: 'Applying'),
          ),
        );
        expect(_node(tester).value, 'Some on');

        await tester.pumpWidget(
          themedHost(
            row(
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
        ('mixedLabel', () => row(mixedLabel: '')),
        ('loadingLabel', () => row(loadingLabel: '')),
      ]) {
        testWidgets('an empty $prop fails a debug assertion naming it', (
          tester,
        ) async {
          expect(build, throwsAssertionNaming(prop));
        });
      }
    });

    group('$name lines', () {
      testWidgets('a null helperText and errorText show no line and no '
          'warning glyph', (tester) async {
        await tester.pumpWidget(themedHost(row()));

        expect(
          find.descendant(of: _subject, matching: find.byType(Text)),
          findsOneWidget,
        );
        expect(find.text(_warningGlyph), findsNothing);
      });

      testWidgets('a helperText shows its line under the label', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(row(helperText: _helper)));

        expect(find.text(_helper), findsOneWidget);
        expect(
          tester.getRect(find.text(_helper)).top,
          greaterThanOrEqualTo(tester.getRect(_labelText).bottom),
        );
      });

      testWidgets('a non-null errorText shows its line with the warning glyph '
          'and draws the track in its negative look', (tester) async {
        await tester.pumpWidget(
          themedHost(row(helperText: _helper, errorText: _error)),
        );
        await _settle(tester);

        expect(find.text(_error), findsOneWidget);
        expect(find.text(_warningGlyph), findsOneWidget);
        expect(
          tester.getRect(find.text(_error)).top,
          greaterThanOrEqualTo(tester.getRect(find.text(_helper)).bottom),
        );
        expect(
          _border(tester)!.color,
          isSameColorAs(fakeTheme.color.border.color.negative),
        );
      });

      testWidgets('a negative feedbackState with no errorText draws the '
          'negative track and shows no error line', (tester) async {
        await tester.pumpWidget(
          themedHost(row(feedbackState: FeedbackState.negative)),
        );
        await _settle(tester);

        expect(find.text(_warningGlyph), findsNothing);
        expect(
          _border(tester)!.color,
          isSameColorAs(fakeTheme.color.border.color.negative),
        );
      });

      for (final (prop, build) in <(String, Widget Function())>[
        ('label', () => row(label: '')),
        ('helperText', () => row(helperText: '')),
        ('errorText', () => row(errorText: '')),
      ]) {
        testWidgets('an empty $prop fails a debug assertion naming it', (
          tester,
        ) async {
          expect(build, throwsAssertionNaming(prop));
        });
      }

      testWidgets('showSplit is off by default and draws a vertical divider '
          'between the track and the text when on', (tester) async {
        await tester.pumpWidget(themedHost(row()));
        expect(find.byType(StratumDivider), findsNothing);

        await tester.pumpWidget(themedHost(row(showSplit: true)));
        final divider = tester.getRect(find.byType(StratumDivider));
        final track = tester.getRect(_track);
        final text = tester.getRect(_labelText);

        expect(divider.width, 1);
        expect(divider.height, greaterThan(0));
        if (left) {
          expect(divider.left, greaterThanOrEqualTo(track.right));
          expect(divider.right, lessThanOrEqualTo(text.left));
        } else {
          expect(divider.left, greaterThanOrEqualTo(text.right));
          expect(divider.right, lessThanOrEqualTo(track.left));
        }
      });
    });

    group('$name layout', () {
      for (final (size, width, gapOf)
          in <(WidgetSize, double, double Function(StratumTheme))>[
            (WidgetSize.large, 32, (theme) => theme.space.sm),
            (WidgetSize.medium, 28, (theme) => theme.space.xs),
            (WidgetSize.small, 22, (theme) => theme.space.xs2),
          ]) {
        testWidgets('the ${size.name} row draws a $width px track the '
            'size gap from the text cell', (tester) async {
          await tester.pumpWidget(
            themedHost(SizedBox(width: 700, child: row(size: size))),
          );

          final track = tester.getRect(_track);
          final cell = tester.getRect(_textCell);
          final gap = gapOf(StratumTheme.of(tester.element(_subject)));
          expect(track.width, width);
          expect(
            left ? cell.left - track.right : track.left - cell.right,
            moreOrLessEquals(gap),
          );
        });

        for (final scale in [1.0, 2.0]) {
          testWidgets('the ${size.name} track aligns to the first label line '
              'at text scale $scale', (tester) async {
            await tester.pumpWidget(
              MediaQuery(
                data: MediaQueryData(textScaler: TextScaler.linear(scale)),
                child: themedHost(
                  SizedBox(
                    width: 700,
                    child: row(size: size, helperText: _helper),
                  ),
                ),
              ),
            );

            expect(
              tester.getCenter(_track).dy,
              moreOrLessEquals(tester.getCenter(_labelText).dy, epsilon: 0.5),
            );
          });
        }
      }

      testWidgets('the label draws at the medium weight', (tester) async {
        await tester.pumpWidget(themedHost(row(size: WidgetSize.medium)));

        final context = tester.element(_labelText);
        final medium = StratumTextStyle.body.s14.medium.build(context);
        final regular = StratumTextStyle.body.s14.regular.build(context);
        expect(
          tester.widget<Text>(_labelText).style?.fontWeight,
          medium.fontWeight,
        );
        expect(medium.fontWeight, isNot(regular.fontWeight));
      });

      for (final direction in TextDirection.values) {
        testWidgets('under ${direction.name} the track sits at the '
            '${left ? 'start' : 'end'} of the row', (tester) async {
          await tester.pumpWidget(
            themedHost(row(value: true), textDirection: direction),
          );
          await _settle(tester);

          final trackLeftOfLabel =
              tester.getCenter(_track).dx < tester.getCenter(_labelText).dx;
          expect(trackLeftOfLabel, (direction == TextDirection.ltr) == left);
        });

        testWidgets('under ${direction.name} the knob of an on row rests at '
            'the ${direction == TextDirection.ltr ? 'right' : 'left'} end of '
            'the track', (tester) async {
          await tester.pumpWidget(
            themedHost(row(value: true), textDirection: direction),
          );
          await _settle(tester);

          final track = tester.getRect(_track);
          final knob = tester.getRect(_knob);
          if (direction == TextDirection.ltr) {
            expect(knob.right, moreOrLessEquals(track.right - 2));
          } else {
            expect(knob.left, moreOrLessEquals(track.left + 2));
          }
        });
      }

      testWidgets('a label that wraps keeps the track on its first line', (
        tester,
      ) async {
        const long = 'Email alerts about every build';
        Widget host(double width) => themedHost(
          SizedBox(
            width: width,
            child: row(label: long, helperText: _helper),
          ),
        );
        await tester.pumpWidget(host(700));
        final oneLine = tester.getSize(find.text(long)).height;

        await tester.pumpWidget(host(200));
        final label = tester.getRect(find.text(long));

        expect(label.height, greaterThan(oneLine));
        expect(
          tester.getCenter(_track).dy,
          moreOrLessEquals(label.top + oneLine / 2, epsilon: 0.5),
        );
      });

      testWidgets('a narrow row wraps its text at twice the text size and '
          'clips nothing', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              SingleChildScrollView(
                child: SizedBox(
                  width: 180,
                  child: row(
                    label: 'Send me the weekly digest by email',
                    helperText: 'A short summary of what changed this week',
                    errorText: 'Pick at least one way to receive it',
                  ),
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        final rowRect = tester.getRect(_subject);
        for (final text in [
          'Send me the weekly digest by email',
          'A short summary of what changed this week',
          'Pick at least one way to receive it',
        ]) {
          final rect = tester.getRect(find.text(text));
          expect(rect.bottom, lessThanOrEqualTo(rowRect.bottom + 0.01));
          expect(rect.right, lessThanOrEqualTo(rowRect.right + 0.01));
        }
        expect(tester.getSize(_track), const Size(32, 20));
      });
    });

    group('$name style and size', () {
      testWidgets('a row that sets neither style nor size draws the outline '
          "look at the theme's default size", (tester) async {
        await tester.pumpWidget(themedHost(row(size: null)));

        expect(tester.getSize(_track), const Size(28, 16));
        expect(
          _fill(tester),
          isSameColorAs(fakeTheme.color.background.control.input),
        );
      });

      testWidgets("a row that sets no size takes the theme's default size, a "
          "group's size wins over it, and a set size wins over both", (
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

        await tester.pumpWidget(host(row(size: null)));
        await _settle(tester);
        expect(tester.getSize(_track), const Size(22, 12));

        await tester.pumpWidget(
          host(row(size: null), group: WidgetSize.medium),
        );
        await _settle(tester);
        expect(tester.getSize(_track), const Size(28, 16));

        await tester.pumpWidget(
          host(row(size: WidgetSize.large), group: WidgetSize.medium),
        );
        await _settle(tester);
        expect(tester.getSize(_track), const Size(32, 20));
      });

      testWidgets('keyboard and focus: the ring around a focused row follows '
          "the row's corner of radius.md and the gap", (tester) async {
        await tester.pumpWidget(_keyboardHost(row()));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await _settle(tester);

        final radius = StratumTheme.of(tester.element(_subject)).radius.md;
        expect(
          _ringRadius(tester),
          moreOrLessEquals(radius + fakeTheme.focus.outsideGap),
        );
      });

      testWidgets('a row that leaves style and size unset takes the nearest '
          "group's, and a row that sets its own keeps it", (tester) async {
        Widget host(Widget child) => themedHost(
          SelectionRowDefaults(
            style: StratumFieldStyle.shaded,
            size: WidgetSize.small,
            child: child,
          ),
        );

        await tester.pumpWidget(host(row(size: null)));
        await _settle(tester);
        expect(tester.getSize(_track), const Size(22, 12));
        expect(
          _fill(tester),
          isSameColorAs(fakeTheme.color.background.muted.gray),
        );

        await tester.pumpWidget(
          host(row(size: WidgetSize.medium, style: StratumFieldStyle.outline)),
        );
        await _settle(tester);
        expect(tester.getSize(_track), const Size(28, 16));
        expect(
          _fill(tester),
          isSameColorAs(fakeTheme.color.background.control.input),
        );
      });
    });

    group('$name semantics', () {
      testWidgets('screen reader: the label is the one name and the helper '
          'then the error read after it', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(row(helperText: _helper, errorText: _error)),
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

      for (final (value, toggled) in [(true, true), (false, false)]) {
        testWidgets('screen reader: a row holding $value reads one switch '
            'node that is ${toggled ? 'on' : 'off'}, not a button', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(themedHost(row(value: value)));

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
        testWidgets('screen reader: a row $reason reads one labeled node that '
            'is not enabled', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(
              row(
                helperText: _helper,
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
              hint: _helper,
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
        testWidgets('$keyName on the focused row calls onChanged exactly '
            'once', (tester) async {
          final calls = <bool?>[];
          await tester.pumpWidget(_keyboardHost(row(onChanged: calls.add)));
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();

          await tester.sendKeyEvent(key);
          await tester.pump();

          expect(calls, [true]);
        });
      }

      testWidgets('Tab reaches each enabled row once and no more', (
        tester,
      ) async {
        await tester.pumpWidget(
          _keyboardHost(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                row(key: const ValueKey('first')),
                row(key: const ValueKey('second')),
              ],
            ),
          ),
        );

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_focusedRow?.key, const ValueKey('first'));

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_focusedRow?.key, const ValueKey('second'));
      });

      for (final (reason, disabled, onChanged) in [
        ('disabled', true, _noop),
        ('with no onChanged', false, null),
      ]) {
        testWidgets('a row $reason takes no input and no Tab stop', (
          tester,
        ) async {
          final calls = <bool?>[];
          await tester.pumpWidget(
            _keyboardHost(
              row(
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
          expect(_focusInside, isFalse);
        });
      }
    });

    group('$name disabled look', () {
      testWidgets('a blocked row dims its label and its helper each by its '
          'own share, and an enabled or loading one dims neither', (
        tester,
      ) async {
        for (final open in [
          row(helperText: _helper),
          row(helperText: _helper, loading: true),
        ]) {
          await tester.pumpWidget(themedHost(open));
          expect(_opacityAbove(tester, _labelText), 1);
          expect(_opacityAbove(tester, find.text(_helper)), 1);
        }

        for (final blocked in [
          row(helperText: _helper, disabled: true),
          row(helperText: _helper, onChanged: null),
        ]) {
          await tester.pumpWidget(themedHost(blocked));
          expect(_opacityAbove(tester, _labelText), 0.5);
          expect(_opacityAbove(tester, find.text(_helper)), 0.7);
        }
      });

      testWidgets('a row under a disabled ancestor that fades the subtree '
          'dims no text of its own', (tester) async {
        await tester.pumpWidget(
          themedHost(StratumDisabled(disabled: true, child: row())),
        );

        expect(_opacityAbove(tester, _labelText), 1);
      });

      testWidgets('a blocked row draws the track in its disabled look', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(row(value: true, disabled: true)));
        await _settle(tester);

        expect(
          _fill(tester),
          isSameColorAs(fakeTheme.color.background.defaults.normalInverse),
        );
      });
    });

    group('$name accessibility gate', () {
      testWidgets(
        'contrast and labels: text contrast and labeled tap targets pass',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _pageHost(row(helperText: _helper, errorText: _error)),
          );
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        },
      );

      testWidgets('keyboard and focus: Tab reaches the row and shows the ring '
          'only on keyboard focus', (tester) async {
        await tester.pumpWidget(_keyboardHost(row()));
        final idle = _ringColor(tester);

        await tester.tap(_labelText);
        await _settle(tester);
        expect(_ringColor(tester), isSameColorAs(idle));

        await tester.pumpWidget(_keyboardHost(row()));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await _settle(tester);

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
              child: themedHost(row(value: value)),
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
          'hovered border at once', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: themedHost(row()),
          ),
        );

        await _mouseAt(tester, tester.getCenter(_labelText));
        await tester.pump();

        expect(
          _border(tester)!.color,
          isSameColorAs(fakeTheme.color.border.defaults.hover),
        );
      });

      for (final reduced in [false, true]) {
        testWidgets(
          'reduced motion: with ${reduced ? 'reduced' : 'no reduced'} motion '
          'one frame after a drag is released the knob '
          '${reduced ? 'is at its end' : 'is still sliding'}',
          (tester) async {
            final calls = <bool?>[];
            var value = false;
            await tester.pumpWidget(
              MediaQuery(
                data: MediaQueryData(disableAnimations: reduced),
                child: themedHost(
                  StatefulBuilder(
                    builder: (context, setState) => row(
                      value: value,
                      onChanged: (next) {
                        calls.add(next);
                        setState(() => value = next ?? false);
                      },
                    ),
                  ),
                  theme: motionTheme(fast: const Duration(milliseconds: 200)),
                ),
              ),
            );
            await _settle(tester);
            final track = tester.getRect(_track);

            final gesture = await _grabTrack(tester);
            await gesture.moveBy(const Offset(8.4, 0));
            await tester.pump();
            expect(
              tester.getRect(_knob).left,
              moreOrLessEquals(track.left + 2 + 8.4),
            );
            await gesture.up();
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 10));

            final end = rectMoreOrLessEquals(
              Rect.fromLTWH(track.right - 2 - 16, track.top + 2, 16, 16),
            );
            expect(calls, [true]);
            expect(tester.getRect(_knob), reduced ? end : isNot(end));
          },
        );
      }

      testWidgets('text scale: twice the text size shows no overflow', (
        tester,
      ) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(row(helperText: _helper, errorText: _error)),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(tester.getSize(_track), const Size(32, 20));
      });

      testWidgets('mouse cursor: every part of the row shows the cursor a '
          'plain tap surface shows, a disabled, read-only, or loading row '
          'the forbidden cursor', (tester) async {
        final plain = await plainInkWellCursor(tester, themedHost);
        for (final (widget, cursor) in [
          (row(helperText: _helper), plain),
          (
            row(helperText: _helper, disabled: true),
            SystemMouseCursors.forbidden,
          ),
          (
            row(helperText: _helper, onChanged: null),
            SystemMouseCursors.forbidden,
          ),
          (
            row(helperText: _helper, loading: true),
            SystemMouseCursors.forbidden,
          ),
        ]) {
          await tester.pumpWidget(themedHost(withCursorSentinel(widget)));
          for (final part in [_labelText, find.text(_helper), _track]) {
            expect(await cursorAt(tester, tester.getCenter(part)), cursor);
          }
        }
      });

      for (final size in [
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
      ]) {
        testWidgets('target size: every target of the ${size.name} row meets '
            'the platform size', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(themedHost(row(size: size)));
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

      testWidgets('screen reader: the focused row reads focused', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_keyboardHost(row()));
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
                row(helperText: _helper, errorText: _error),
                theme: theme,
              ),
            );
            await _settle(tester);
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          }
          handle.dispose();
        },
      );

      testWidgets('contrast in every theme: the label, helper, and error paint '
          'the text tokens of each bundled theme', (tester) async {
        final themes = [
          defaultThemeSet.light,
          defaultThemeSet.dark,
          defaultThemeSet.highContrastLight,
          defaultThemeSet.highContrastDark,
        ].nonNulls;
        for (final theme in themes) {
          await tester.pumpWidget(
            _pageHost(
              row(helperText: _helper, errorText: _error),
              theme: theme,
            ),
          );
          await _settle(tester);

          expect(
            _textColor(tester, _label),
            isSameColorAs(theme.color.text.defaults.primary),
          );
          expect(
            _textColor(tester, _helper),
            isSameColorAs(theme.color.text.defaults.secondary),
          );
          expect(
            _textColor(tester, _error),
            isSameColorAs(theme.color.text.color.negative),
          );
        }
      });

      testWidgets('color-only meaning: on moves the knob, mixed shows the '
          'dash, loading shows the arc, and the error shows its warning '
          'glyph and line under high contrast', (tester) async {
        await tester.pumpWidget(_highContrastHost(row()));
        await _settle(tester);
        final off = tester.getRect(_knob).left;

        await tester.pumpWidget(_highContrastHost(row(value: true)));
        await _settle(tester);
        expect(tester.getRect(_knob).left, greaterThan(off));

        await tester.pumpWidget(_highContrastHost(row(value: null)));
        await _settle(tester);
        expect(_opacityAbove(tester, _dash), 1);

        await tester.pumpWidget(_highContrastHost(row(loading: true)));
        await tester.pump();
        expect(_arc, findsOneWidget);

        await tester.pumpWidget(_highContrastHost(row(errorText: _error)));
        await _settle(tester);
        expect(find.text(_warningGlyph), findsOneWidget);
        expect(find.text(_error), findsOneWidget);
      });

      testWidgets('pointer and drag: a tap, Space, and a drag past half reach '
          'the same value', (tester) async {
        final calls = <bool?>[];
        await tester.pumpWidget(_keyboardHost(row(onChanged: calls.add)));

        await tester.tap(_labelText);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        await tester.drag(_track, const Offset(30, 0));
        await tester.pump();

        expect(calls, [true, true, true]);
      });

      testWidgets('theme look: the fill differs between the light and dark '
          'themes', (tester) async {
        Future<Color?> fill(ThemeMode mode) async {
          await tester.pumpWidget(
            _pageHost(row(value: true), theme: _themeOf(mode)),
          );
          await _settle(tester);
          return _fill(tester);
        }

        final light = (await fill(ThemeMode.light))!;

        expect(await fill(ThemeMode.dark), isNot(isSameColorAs(light)));
      });

      testWidgets('theme look: a row forced to the dark theme under a light '
          'app paints the text and divider of the dark theme', (tester) async {
        final dark = defaultThemeSet.dark!;
        await tester.pumpWidget(
          _modeHost(
            row(
              helperText: _helper,
              errorText: _error,
              showSplit: true,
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
        expect(
          _textColor(tester, _helper),
          isSameColorAs(dark.color.text.defaults.secondary),
        );
        expect(
          _textColor(tester, _error),
          isSameColorAs(dark.color.text.color.negative),
        );
        expect(
          tester
              .widget<DecoratedBox>(
                find
                    .descendant(
                      of: find.byType(StratumDivider),
                      matching: find.byType(DecoratedBox),
                    )
                    .first,
              )
              .decoration,
          isA<StyleDecoration>().having(
            (decoration) => decoration.color,
            'color',
            isSameColorAs(dark.color.border.defaults.normal),
          ),
        );
      });

      testWidgets('custom style: one set field shows and the others keep the '
          'theme default', (tester) async {
        Future<void> pump(StratumToggleCustomStyle? custom) async {
          await tester.pumpWidget(themedHost(row(customStyle: custom)));
          await _settle(tester);
        }

        await pump(null);
        final themeFill = _fill(tester)!;
        final themeKnob = _knobColor(tester)!;

        await pump(
          const StratumToggleCustomStyle(knobColor: Color(0xFF00AA00)),
        );
        expect(_knobColor(tester), isSameColorAs(const Color(0xFF00AA00)));
        expect(_fill(tester), isSameColorAs(themeFill));

        await pump(
          const StratumToggleCustomStyle(background: Color(0xFF123456)),
        );
        expect(_fill(tester), isSameColorAs(const Color(0xFF123456)));
        expect(_knobColor(tester), isSameColorAs(themeKnob));
      });
    });

    group('$name split', () {
      Widget split({
        VoidCallback? onContentPressed,
        ValueChanged<bool?>? onChanged = _noop,
        bool disabled = false,
        bool loading = false,
        String? helperText,
        String? errorText,
      }) => SizedBox(
        width: 320,
        child: row(
          showSplit: true,
          onContentPressed: onContentPressed ?? () {},
          onChanged: onChanged,
          disabled: disabled,
          loading: loading,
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
          () => _row(left: left, showSplit: true),
          throwsAssertionNaming('onContentPressed'),
        );
      });

      testWidgets('showSplit false with a null onContentPressed builds one '
          'target', (tester) async {
        await tester.pumpWidget(themedHost(row()));

        expect(
          find.descendant(of: _subject, matching: find.byType(StratumInkWell)),
          findsOneWidget,
        );
      });

      testWidgets('a tap on the label, the helper, or the empty part of the '
          'content side calls onContentPressed and never onChanged', (
        tester,
      ) async {
        final changes = <bool?>[];
        var presses = 0;
        await tester.pumpWidget(
          themedHost(
            split(
              helperText: _helper,
              onChanged: changes.add,
              onContentPressed: () => presses++,
            ),
          ),
        );

        await tester.tap(_labelText);
        await tester.tap(find.text(_helper));
        final content = tester.getRect(contentSide());
        await tester.tapAt(content.bottomRight - const Offset(2, 2));

        expect(presses, 3);
        expect(changes, isEmpty);
      });

      testWidgets('a tap on the control or the empty part of the control side '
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
        await tester.tapAt(control.bottomRight - const Offset(2, 2));

        expect(changes.length, 2);
        expect(presses, 0);
      });

      for (final direction in TextDirection.values) {
        testWidgets('under ${direction.name} the sides sit as the row sets '
            'them, the divider between', (tester) async {
          await tester.pumpWidget(
            themedHost(split(), textDirection: direction),
          );

          final content = tester.getRect(contentSide());
          final divider = tester.getRect(find.byType(StratumDivider));
          final control = tester.getRect(controlSide());
          final controlFirst = left == (direction == TextDirection.ltr);
          if (controlFirst) {
            expect(control.right, lessThanOrEqualTo(divider.left));
            expect(divider.right, lessThanOrEqualTo(content.left));
          } else {
            expect(content.right, lessThanOrEqualTo(divider.left));
            expect(divider.right, lessThanOrEqualTo(control.left));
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

        final first = left ? controlSide() : contentSide();
        final second = left ? contentSide() : controlSide();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(focusedSurface(), tester.widget(first));
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(focusedSurface(), tester.widget(second));
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();

        expect(presses, 1);
        expect(changes.length, 1);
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

      testWidgets('screen reader: the control side reads the control named by '
          'the label and the content side a button named by the label, each '
          'with the helper and error after it', (tester) async {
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

      testWidgets('each side draws its own hover and press look', (
        tester,
      ) async {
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

      testWidgets('target size: both sides of a split row meet the platform '
          'size', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(split()));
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

      testWidgets('text scale: a narrow split row at twice the text size shows '
          'no overflow', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(
              SingleChildScrollView(
                child: SizedBox(
                  width: 200,
                  child: row(
                    label: 'Send me the weekly digest by email',
                    helperText: 'A short summary of what changed this week',
                    errorText: 'Pick at least one way to receive it',
                    showSplit: true,
                    onContentPressed: () {},
                  ),
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
      });

      testWidgets('read-only blocks the control side only: the content side '
          'still calls onContentPressed and is the one Tab stop', (
        tester,
      ) async {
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

      testWidgets('screen reader: a read-only split row reads the control '
          'side not enabled and the content side enabled', (tester) async {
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
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();
        expect(changes, isEmpty);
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
    });
  }
}
