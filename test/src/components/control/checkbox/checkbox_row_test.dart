import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/checkbox/stratum_checkbox_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/left_checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/right_checkbox.dart';
import 'package:flutter_stratum_ui/src/components/control/selection_row.dart'
    show SelectionRowDefaults;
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

const _label = 'Accept the terms';
const _helper = 'You can change this later';
const _error = 'Accept the terms to continue';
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
  FeedbackState? feedbackState,
  StratumFieldStyle? style,
  WidgetSize? size = WidgetSize.large,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  ThemeMode? themeMode,
  ValueChanged<bool?>? onChanged = _noop,
  StratumCheckboxCustomStyle? customStyle,
}) => left
    ? StratumLeftCheckbox(
        key: key,
        value: value,
        label: label,
        helperText: helperText,
        errorText: errorText,
        showSplit: showSplit,
        onContentPressed: onContentPressed,
        feedbackState: feedbackState,
        style: style,
        size: size,
        state: state,
        disabled: disabled,
        themeMode: themeMode,
        onChanged: onChanged,
        customStyle: customStyle,
      )
    : StratumRightCheckbox(
        key: key,
        value: value,
        label: label,
        helperText: helperText,
        errorText: errorText,
        showSplit: showSplit,
        onContentPressed: onContentPressed,
        feedbackState: feedbackState,
        style: style,
        size: size,
        state: state,
        disabled: disabled,
        themeMode: themeMode,
        onChanged: onChanged,
        customStyle: customStyle,
      );

Finder get _subject => find.byWidgetPredicate(
  (widget) => widget is StratumLeftCheckbox || widget is StratumRightCheckbox,
);

Finder get _box => find.byType(StratumCheckbox);

Finder get _labelText => find.text(_label);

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

/// The color the text [data] paints.
Color? _textColor(WidgetTester tester, String data) =>
    tester.widget<Text>(find.text(data)).style?.color;

StratumThemeData _themeOf(ThemeMode mode) =>
    mode == ThemeMode.dark ? defaultThemeSet.dark! : defaultThemeSet.light;

/// The painted box: the one square tight-sized box, whose child chain holds
/// the fill and the border.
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

/// The decorated boxes directly inside the drawn box, outermost first.
Iterable<DecoratedBox> _decorations(WidgetTester tester) sync* {
  var node = tester.widget<ConstrainedBox>(_drawnBox).child;
  while (node is DecoratedBox) {
    yield node;
    node = node.child;
  }
}

/// The fill the box paints, or null with none.
Color? _fill(WidgetTester tester) {
  for (final box in _decorations(tester)) {
    if (box.decoration case StyleDecoration(:final color?)) return color;
  }
  return null;
}

/// The border the box paints, or null with none.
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

/// The checkmark of a LARGE box.
Finder get _check => find.byWidgetPredicate(
  (widget) => widget is CustomPaint && widget.size == const Size(12, 9),
);

double _checkOpacity(WidgetTester tester) => _opacityAbove(tester, _check);

/// The two ends of the checkmark's stroke in screen coordinates, in the order
/// it is drawn.
(Offset, Offset) _checkEnds(WidgetTester tester) {
  late Path path;
  expect(
    tester.renderObject(_check),
    paints..something((method, arguments) {
      if (method != #drawPath) return false;
      path = arguments.first as Path;
      return true;
    }),
  );
  final box = tester.renderObject<RenderBox>(_check);
  final metric = path.computeMetrics().first;
  return (
    box.localToGlobal(metric.getTangentForOffset(0)!.position),
    box.localToGlobal(metric.getTangentForOffset(metric.length)!.position),
  );
}

/// The color the checkmark paints.
void _expectCheckColor(WidgetTester tester, Color color) {
  expect(tester.renderObject(_check), paints..path(color: color));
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

/// The row that holds the primary focus, or null with none.
Widget? get _focusedRow =>
    FocusManager.instance.primaryFocus?.context?.findAncestorWhere<Widget>(
      (widget) =>
          widget is StratumLeftCheckbox || widget is StratumRightCheckbox,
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

SemanticsNode _node(WidgetTester tester) =>
    tester.getSemantics(find.bySemanticsLabel(_label));

/// A point in the middle of the row, clear of the label and the box.
Offset _emptyMiddle(WidgetTester tester) {
  final rect = tester.getRect(_subject);
  return Offset(rect.center.dx, rect.center.dy);
}

void main() {
  for (final left in [true, false]) {
    final name = left ? 'StratumLeftCheckbox' : 'StratumRightCheckbox';

    Widget row({
      Key? key,
      bool? value = false,
      String label = _label,
      String? helperText,
      String? errorText,
      bool showSplit = false,
      VoidCallback? onContentPressed,
      FeedbackState? feedbackState,
      StratumFieldStyle? style,
      WidgetSize? size = WidgetSize.large,
      FullWidgetState state = FullWidgetState.normal,
      bool disabled = false,
      ThemeMode? themeMode,
      ValueChanged<bool?>? onChanged = _noop,
      StratumCheckboxCustomStyle? customStyle,
    }) => _row(
      left: left,
      key: key,
      value: value,
      label: label,
      helperText: helperText,
      errorText: errorText,
      showSplit: showSplit,
      onContentPressed: onContentPressed ?? (showSplit ? () {} : null),
      feedbackState: feedbackState,
      style: style,
      size: size,
      state: state,
      disabled: disabled,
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

      testWidgets('a tap on the helper text, the box, and the empty end of '
          'the row each activates the whole row once', (tester) async {
        final calls = <bool?>[];
        await tester.pumpWidget(
          themedHost(row(helperText: _helper, onChanged: calls.add)),
        );

        await tester.tap(find.text(_helper));
        await tester.tap(_drawnBox);
        await tester.tapAt(_emptyMiddle(tester));

        expect(calls, [true, true, true]);
      });

      testWidgets('the box draws no tap surface of its own, so the row holds '
          'one focus ring', (tester) async {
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

      testWidgets('a pointer resting on the label draws the box hovered and a '
          'press on the label draws it pressed', (tester) async {
        await tester.pumpWidget(themedHost(row()));
        final color = fakeTheme.color;

        final mouse = await _mouseAt(tester, tester.getCenter(_labelText));
        await tester.pumpAndSettle();
        expect(
          _fill(tester),
          isSameColorAs(
            Color.alphaBlend(
              color.state.hoverLight,
              color.background.control.input,
            ),
          ),
        );

        await mouse.down(tester.getCenter(_labelText));
        await tester.pumpAndSettle();
        expect(
          _fill(tester),
          isSameColorAs(
            Color.alphaBlend(
              color.state.pressLight,
              color.background.control.input,
            ),
          ),
        );
        await mouse.up();
      });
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
          'and draws the box in its negative look', (tester) async {
        await tester.pumpWidget(
          themedHost(row(helperText: _helper, errorText: _error)),
        );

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
          'negative box and shows no error line', (tester) async {
        await tester.pumpWidget(
          themedHost(row(feedbackState: FeedbackState.negative)),
        );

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
          'between the box and the text when on', (tester) async {
        await tester.pumpWidget(themedHost(row()));
        expect(find.byType(StratumDivider), findsNothing);

        await tester.pumpWidget(themedHost(row(showSplit: true)));
        final divider = tester.getRect(find.byType(StratumDivider));
        final box = tester.getRect(_box);
        final text = tester.getRect(_labelText);

        expect(divider.width, 1);
        expect(divider.height, greaterThan(0));
        if (left) {
          expect(divider.left, greaterThanOrEqualTo(box.right));
          expect(divider.right, lessThanOrEqualTo(text.left));
        } else {
          expect(divider.left, greaterThanOrEqualTo(text.right));
          expect(divider.right, lessThanOrEqualTo(box.left));
        }
      });
    });

    group('$name layout', () {
      for (final size in [
        WidgetSize.large,
        WidgetSize.medium,
        WidgetSize.small,
      ]) {
        for (final scale in [1.0, 2.0]) {
          testWidgets('the ${size.name} box aligns to the first label line at '
              'text scale $scale', (tester) async {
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
              tester.getCenter(_drawnBox).dy,
              moreOrLessEquals(tester.getCenter(_labelText).dy, epsilon: 0.5),
            );
          });
        }
      }

      for (final direction in TextDirection.values) {
        testWidgets('under ${direction.name} the box sits at the '
            '${left ? 'start' : 'end'} of the row, and the checkmark does not '
            'mirror', (tester) async {
          await tester.pumpWidget(
            themedHost(row(value: true), textDirection: direction),
          );
          await tester.pumpAndSettle();

          final boxLeftOfLabel =
              tester.getCenter(_box).dx < tester.getCenter(_labelText).dx;
          expect(boxLeftOfLabel, (direction == TextDirection.ltr) == left);
          final (start, end) = _checkEnds(tester);
          expect(start.dx, lessThan(end.dx));
        });
      }

      testWidgets('a label that wraps keeps the box on its first line', (
        tester,
      ) async {
        const long = 'Accept the terms of use';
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
          tester.getCenter(_drawnBox).dy,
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
        expect(tester.getSize(_drawnBox), const Size.square(20));
      });
    });

    group('$name style and size', () {
      testWidgets('a row that sets neither style nor size draws the outline '
          "look at the theme's default size", (tester) async {
        await tester.pumpWidget(themedHost(row(size: null)));

        expect(tester.getSize(_drawnBox), const Size.square(16));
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
        await tester.pumpAndSettle();
        expect(tester.getSize(_drawnBox), const Size.square(12));

        await tester.pumpWidget(
          host(row(size: null), group: WidgetSize.medium),
        );
        await tester.pumpAndSettle();
        expect(tester.getSize(_drawnBox), const Size.square(16));

        await tester.pumpWidget(
          host(row(size: WidgetSize.large), group: WidgetSize.medium),
        );
        await tester.pumpAndSettle();
        expect(tester.getSize(_drawnBox), const Size.square(20));
      });

      testWidgets('keyboard and focus: the ring around a focused row follows '
          "the row's corner of radius.md and the gap", (tester) async {
        await tester.pumpWidget(_keyboardHost(row()));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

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
        await tester.pumpAndSettle();
        expect(tester.getSize(_drawnBox), const Size.square(12));
        expect(
          _fill(tester),
          isSameColorAs(fakeTheme.color.background.defaults.surfaceStrong),
        );

        await tester.pumpWidget(
          host(row(size: WidgetSize.medium, style: StratumFieldStyle.outline)),
        );
        await tester.pumpAndSettle();
        expect(tester.getSize(_drawnBox), const Size.square(16));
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

      for (final (value, checked, mixed) in [
        (true, true, false),
        (false, false, false),
        (null, false, true),
      ]) {
        testWidgets('screen reader: a row holding $value reads checked, '
            'unchecked, or mixed on its one node, not as a button', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(themedHost(row(value: value)));

          expect(
            _node(tester),
            matchesSemantics(
              label: _label,
              hasCheckedState: true,
              isChecked: checked,
              isCheckStateMixed: mixed,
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
          'own share, and an enabled one dims neither', (tester) async {
        await tester.pumpWidget(themedHost(row(helperText: _helper)));
        expect(_opacityAbove(tester, _labelText), 1);
        expect(_opacityAbove(tester, find.text(_helper)), 1);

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
        await tester.pumpAndSettle();
        expect(_ringColor(tester), isSameColorAs(idle));

        await tester.pumpWidget(_keyboardHost(row()));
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
              child: themedHost(row(value: value)),
            );
            await tester.pumpWidget(host(false));
            await tester.pumpAndSettle();

            await tester.pumpWidget(host(true));
            await tester.pump();

            final end = fakeTheme.color.button.primary.normal;
            expect(
              _fill(tester),
              reduced ? isSameColorAs(end) : isNot(isSameColorAs(end)),
            );
            expect(_checkOpacity(tester), reduced ? 1 : lessThan(1));
          },
        );
      }

      testWidgets('reduced motion: a pointer arriving on the label shows the '
          'hovered fill at once', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: themedHost(row()),
          ),
        );

        await _mouseAt(tester, tester.getCenter(_labelText));
        await tester.pump();

        expect(
          _fill(tester),
          isSameColorAs(
            Color.alphaBlend(
              fakeTheme.color.state.hoverLight,
              fakeTheme.color.background.control.input,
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
            child: themedHost(row(helperText: _helper, errorText: _error)),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(tester.getSize(_drawnBox), const Size.square(20));
      });

      testWidgets('mouse cursor: every part of the row shows the cursor a '
          'plain tap surface shows, a disabled or read-only row the '
          'forbidden cursor', (tester) async {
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
        ]) {
          await tester.pumpWidget(themedHost(withCursorSentinel(widget)));
          for (final part in [_labelText, find.text(_helper), _drawnBox]) {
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
                row(helperText: _helper, errorText: _error),
                theme: theme,
              ),
            );
            await tester.pumpAndSettle();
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
          await tester.pumpAndSettle();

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

      testWidgets('color-only meaning: the error state shows its warning '
          'glyph and line, and a checked row its checkmark, under high '
          'contrast', (tester) async {
        await tester.pumpWidget(
          _highContrastHost(row(value: true, errorText: _error)),
        );
        await tester.pumpAndSettle();

        expect(find.text(_warningGlyph), findsOneWidget);
        expect(find.text(_error), findsOneWidget);
        expect(_checkOpacity(tester), 1);
      });

      testWidgets('pointer and drag: a tap and Space run the same action', (
        tester,
      ) async {
        var calls = 0;
        await tester.pumpWidget(_keyboardHost(row(onChanged: (_) => calls++)));

        await tester.tap(_labelText);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();

        expect(calls, 2);
      });

      testWidgets('theme look: the fill differs between the light and dark '
          'themes', (tester) async {
        Future<Color?> fill(ThemeMode mode) async {
          await tester.pumpWidget(
            _pageHost(row(value: true), theme: _themeOf(mode)),
          );
          await tester.pumpAndSettle();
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
        await tester.pumpAndSettle();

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
        const mark = Color(0xFFFF00FF);
        await tester.pumpWidget(
          themedHost(
            row(
              value: true,
              customStyle: const StratumCheckboxCustomStyle(markColor: mark),
            ),
          ),
        );
        await tester.pumpAndSettle();

        _expectCheckColor(tester, mark);
        expect(
          _fill(tester),
          isSameColorAs(fakeTheme.color.button.primary.normal),
        );
      });
    });

    group('$name split', () {
      Widget split({
        VoidCallback? onContentPressed,
        ValueChanged<bool?>? onChanged = _noop,
        bool disabled = false,
        String? helperText,
        String? errorText,
      }) => SizedBox(
        width: 320,
        child: row(
          showSplit: true,
          onContentPressed: onContentPressed ?? () {},
          onChanged: onChanged,
          disabled: disabled,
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

        await tester.tap(_drawnBox, warnIfMissed: false);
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

      testWidgets('each side draws its own hover and press look', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(split()));
        await tester.pumpAndSettle();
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
        await tester.tap(_drawnBox, warnIfMissed: false);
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

      testWidgets('screen reader: a read-only split row reads the control '
          'side not enabled and the content side enabled', (tester) async {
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
    });
  }
}
