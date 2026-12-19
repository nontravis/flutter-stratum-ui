import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/checkbox/stratum_checkbox_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/checkbox/stratum_checkbox_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/checkbox/checkbox.dart';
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

const _label = 'Select Invoice 42';

void _noop(bool? value) {}

Finder get _subject => find.byType(StratumCheckbox);

Widget _widget({
  bool? value = false,
  ValueChanged<bool?>? onChanged = _noop,
  String? semanticLabel = _label,
  StratumFieldStyle style = StratumFieldStyle.outline,
  FeedbackState? feedbackState,
  WidgetSize? size = WidgetSize.large,
  double? customSize,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  ThemeMode? themeMode,
  StratumCheckboxMetrics? metrics,
  StratumCheckboxCustomStyle? customStyle,
}) => StratumCheckbox(
  value: value,
  semanticLabel: semanticLabel,
  style: style,
  feedbackState: feedbackState,
  size: size,
  customSize: customSize,
  state: state,
  disabled: disabled,
  themeMode: themeMode,
  onChanged: onChanged,
  metrics: metrics,
  customStyle: customStyle,
);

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

/// Runs [body] with [defaultTargetPlatform] overridden to [platform],
/// restored before this returns.
Future<void> _withTargetPlatform(
  TargetPlatform platform,
  Future<void> Function() body,
) async {
  debugDefaultTargetPlatformOverride = platform;
  try {
    await body();
  } finally {
    debugDefaultTargetPlatformOverride = null;
  }
}

StratumThemeData _themeOf(ThemeMode mode) =>
    mode == ThemeMode.dark ? defaultThemeSet.dark! : defaultThemeSet.light;

/// The painted box: the one square tight-sized box, whose child chain holds
/// the fill and the border.
Finder get _drawnBox => find
    .descendant(
      of: _subject,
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

double _boxOpacity(WidgetTester tester) => _opacityAbove(tester, _drawnBox);

/// The checkmark of a LARGE box.
Finder get _check => find.byWidgetPredicate(
  (widget) => widget is CustomPaint && widget.size == const Size(12, 9),
);

/// The dash of a LARGE mixed box.
Finder get _dash => find.byWidgetPredicate(
  (widget) =>
      widget is ConstrainedBox &&
      widget.constraints == const BoxConstraints.tightFor(width: 10, height: 2),
);

double _checkOpacity(WidgetTester tester) => _opacityAbove(tester, _check);

double _dashOpacity(WidgetTester tester) => _opacityAbove(tester, _dash);

/// The color the checkmark paints.
void _expectCheckColor(WidgetTester tester, Color color) {
  expect(tester.renderObject(_check), paints..path(color: color));
}

/// The color of the dash.
Color? _dashColor(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: _dash, matching: find.byType(DecoratedBox)).first,
  );
  return (box.decoration as StyleDecoration).color;
}

/// The color of the ring the box's tap surface paints, the last `drawDRRect`.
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

/// Whether the primary focus sits inside a checkbox.
bool get _focusInside =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<StratumCheckbox>() !=
    null;

Future<TestGesture> _hover(WidgetTester tester) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(tester.getCenter(_subject));
  return gesture;
}

SemanticsNode _node(WidgetTester tester) =>
    tester.getSemantics(find.bySemanticsLabel(_label));

void main() {
  group('StratumCheckbox value', () {
    for (final (value, next) in [(false, true), (true, false), (null, true)]) {
      testWidgets('a tap on a box holding $value calls onChanged with $next', (
        tester,
      ) async {
        final calls = <bool?>[];
        await tester.pumpWidget(
          themedHost(_widget(value: value, onChanged: calls.add)),
        );

        await tester.tap(_subject);

        expect(calls, [next]);
      });
    }

    for (final (name, key) in [
      ('Enter', LogicalKeyboardKey.enter),
      ('Space', LogicalKeyboardKey.space),
    ]) {
      testWidgets('$name on the focused box calls onChanged exactly once', (
        tester,
      ) async {
        final calls = <bool?>[];
        await tester.pumpWidget(_keyboardHost(_widget(onChanged: calls.add)));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();

        await tester.sendKeyEvent(key);
        await tester.pump();

        expect(calls, [true]);
      });
    }

    testWidgets(
      'a box with no onChanged takes no input and reads not enabled',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_keyboardHost(_widget(onChanged: null)));

        await tester.tap(_subject);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();

        expect(_focusInside, isFalse);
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
      },
    );

    testWidgets('a disabled box takes no input and no Tab stop', (
      tester,
    ) async {
      final calls = <bool?>[];
      await tester.pumpWidget(
        _keyboardHost(_widget(disabled: true, onChanged: calls.add)),
      );

      await tester.tap(_subject, warnIfMissed: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(calls, isEmpty);
      expect(_focusInside, isFalse);
    });

    testWidgets('an enabled box takes a Tab stop', (tester) async {
      await tester.pumpWidget(_keyboardHost(_widget()));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(_focusInside, isTrue);
    });

    testWidgets('a mixed box draws the dash and no checkmark', (tester) async {
      await tester.pumpWidget(themedHost(_widget(value: null)));
      await tester.pumpAndSettle();

      expect(_dashOpacity(tester), 1);
      expect(_checkOpacity(tester), 0);
    });

    testWidgets('a checked box draws the checkmark and no dash', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(value: true)));
      await tester.pumpAndSettle();

      expect(_checkOpacity(tester), 1);
      expect(_dashOpacity(tester), 0);
    });

    testWidgets('an unchecked box draws neither mark', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      await tester.pumpAndSettle();

      expect(_checkOpacity(tester), 0);
      expect(_dashOpacity(tester), 0);
    });
  });

  group('StratumCheckbox look', () {
    final color = fakeTheme.color;
    // (style, forced state, value, fill, border color)
    final rows = <(StratumFieldStyle, FullWidgetState, bool?, Color, Color?)>[
      (
        StratumFieldStyle.outline,
        FullWidgetState.normal,
        false,
        color.background.control.input,
        color.border.defaults.contrast,
      ),
      (
        StratumFieldStyle.outline,
        FullWidgetState.normal,
        null,
        color.background.control.input,
        color.border.defaults.contrast,
      ),
      (
        StratumFieldStyle.outline,
        FullWidgetState.normal,
        true,
        color.button.primary.normal,
        null,
      ),
      (
        StratumFieldStyle.outline,
        FullWidgetState.hovered,
        false,
        Color.alphaBlend(
          color.state.hoverLight,
          color.background.control.input,
        ),
        color.border.defaults.hover,
      ),
      (
        StratumFieldStyle.outline,
        FullWidgetState.hovered,
        true,
        Color.alphaBlend(color.state.hover, color.button.primary.normal),
        null,
      ),
      (
        StratumFieldStyle.outline,
        FullWidgetState.pressed,
        null,
        Color.alphaBlend(
          color.state.pressLight,
          color.background.control.input,
        ),
        color.border.defaults.active,
      ),
      (
        StratumFieldStyle.outline,
        FullWidgetState.pressed,
        true,
        Color.alphaBlend(color.state.press, color.button.primary.normal),
        null,
      ),
      (
        StratumFieldStyle.shaded,
        FullWidgetState.normal,
        false,
        color.background.defaults.surfaceStrong,
        color.border.control.shaded,
      ),
      (
        StratumFieldStyle.shaded,
        FullWidgetState.normal,
        true,
        color.button.filled.normal,
        color.border.control.shaded,
      ),
      (
        StratumFieldStyle.shaded,
        FullWidgetState.hovered,
        true,
        Color.alphaBlend(color.state.hoverReverse, color.button.filled.normal),
        color.border.control.shaded,
      ),
      (
        StratumFieldStyle.shaded,
        FullWidgetState.hovered,
        false,
        Color.alphaBlend(
          color.state.hoverLight,
          color.background.defaults.surfaceStrong,
        ),
        color.border.control.shaded,
      ),
      (
        StratumFieldStyle.shaded,
        FullWidgetState.pressed,
        true,
        Color.alphaBlend(color.state.pressReverse, color.button.filled.normal),
        color.border.control.shaded,
      ),
      (
        StratumFieldStyle.shaded,
        FullWidgetState.pressed,
        null,
        Color.alphaBlend(
          color.state.pressLight,
          color.background.defaults.surfaceStrong,
        ),
        color.border.control.shaded,
      ),
    ];
    for (final (style, state, value, fill, border) in rows) {
      testWidgets(
        'the ${style.name} ${state.name} box holding $value draws its fill and '
        'border',
        (tester) async {
          await tester.pumpWidget(
            themedHost(_widget(style: style, state: state, value: value)),
          );
          await tester.pumpAndSettle();

          expect(_fill(tester), isSameColorAs(fill));
          expect(
            _border(tester)?.color,
            border == null ? isNull : isSameColorAs(border),
          );
          expect(_border(tester)?.width, border == null ? isNull : 1);
        },
      );
    }

    testWidgets('a resting pointer shows the hovered fill and a press the '
        'pressed fill', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final gesture = await _hover(tester);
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

      await gesture.down(tester.getCenter(_subject));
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
      await gesture.up();
    });

    for (final style in StratumFieldStyle.values) {
      for (final value in <bool?>[false, true, null]) {
        testWidgets(
          'a negative feedbackState draws the negative ${style.name} look on a '
          'box holding $value',
          (tester) async {
            await tester.pumpWidget(
              themedHost(
                _widget(
                  style: style,
                  value: value,
                  feedbackState: FeedbackState.negative,
                ),
              ),
            );
            await tester.pumpAndSettle();

            if (value == true) {
              expect(_fill(tester), isSameColorAs(color.icon.color.negative));
              expect(_border(tester), isNull);
              return;
            }
            expect(
              _border(tester)!.color,
              isSameColorAs(color.border.color.negative),
            );
            expect(_border(tester)!.width, fakeTheme.border.lg);
            final base = style == StratumFieldStyle.outline
                ? Color.alphaBlend(
                    color.background.subtle.negative,
                    color.background.control.input,
                  )
                : color.background.defaults.surfaceStrong;
            expect(_fill(tester), isSameColorAs(base));
          },
        );
      }
    }

    testWidgets('a feedbackState other than negative draws the normal look', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_widget(feedbackState: FeedbackState.warning)),
      );
      await tester.pumpAndSettle();

      expect(_fill(tester), isSameColorAs(color.background.control.input));
      expect(
        _border(tester)!.color,
        isSameColorAs(color.border.defaults.contrast),
      );
    });

    testWidgets('a custom size between two steps draws that box with the '
        'mark of the lower step', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(size: null, customSize: 18, value: true)),
      );
      await tester.pumpAndSettle();

      expect(tester.getSize(_drawnBox), const Size.square(18));
      expect(
        find.byWidgetPredicate(
          (widget) => widget is CustomPaint && widget.size == const Size(10, 7),
        ),
        findsOneWidget,
      );
    });

    for (final (size, side) in [
      (WidgetSize.large, 20.0),
      (WidgetSize.medium, 16.0),
      (WidgetSize.small, 12.0),
    ]) {
      testWidgets('the ${size.name} size draws a $side px box', (tester) async {
        await tester.pumpWidget(themedHost(_widget(size: size)));

        expect(tester.getSize(_drawnBox), Size.square(side));
      });
    }

    testWidgets('metrics replace the side and the mark of the step', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            value: true,
            metrics: const StratumCheckboxMetrics(
              side: 30,
              markWidth: 20,
              markHeight: 14,
              mixedLength: 16,
            ),
          ),
        ),
      );

      expect(tester.getSize(_drawnBox), const Size.square(30));
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint && widget.size == const Size(20, 14),
        ),
        findsOneWidget,
      );
    });
  });

  group('StratumCheckbox marks', () {
    final dark = defaultThemeSet.dark!;
    final color = dark.color;
    for (final (style, face, onColor) in [
      (StratumFieldStyle.outline, FeedbackState.negative, true),
      (StratumFieldStyle.outline, null, true),
      (StratumFieldStyle.shaded, FeedbackState.negative, true),
      (StratumFieldStyle.shaded, null, false),
    ]) {
      testWidgets('the ${style.name} checkmark under ${face?.name ?? 'no'} '
          'feedback paints its ${onColor ? 'on-color' : 'inverse'} color', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            _widget(style: style, value: true, feedbackState: face),
            theme: dark,
          ),
        );
        await tester.pumpAndSettle();

        _expectCheckColor(
          tester,
          onColor
              ? color.icon.defaults.primaryOnColor
              : color.icon.defaults.primaryInverse,
        );
      });
    }

    testWidgets('a disabled checkmark paints its inverse color', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_widget(value: true, disabled: true), theme: dark),
      );
      await tester.pumpAndSettle();

      _expectCheckColor(tester, color.icon.defaults.primaryInverse);
    });

    testWidgets('the dash paints the primary icon color and the tertiary one '
        'while disabled', (tester) async {
      await tester.pumpWidget(themedHost(_widget(value: null), theme: dark));
      await tester.pumpAndSettle();
      expect(_dashColor(tester), color.icon.defaults.primary);

      await tester.pumpWidget(
        themedHost(_widget(value: null, disabled: true), theme: dark),
      );
      await tester.pumpAndSettle();

      expect(_dashColor(tester), color.icon.defaults.tertiary);
    });

    for (final (size, token) in [
      (WidgetSize.large, 'xs'),
      (WidgetSize.medium, 'xs'),
      (WidgetSize.small, 'xs2'),
    ]) {
      testWidgets("the ${size.name} box takes the theme's radius.$token", (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_widget(size: size)));
        final radius = StratumTheme.of(tester.element(_subject)).radius;

        final box = _decorations(tester)
            .map((box) => box.decoration)
            .whereType<StyleDecoration>()
            .first;

        expect(
          box.borderRadius,
          BorderRadius.circular(token == 'xs' ? radius.xs : radius.xs2),
        );
      });
    }
  });

  group('StratumCheckbox disabled look', () {
    testWidgets('a disabled box draws its own disabled look and no dimming '
        'of its own', (tester) async {
      await tester.pumpWidget(themedHost(_widget(disabled: true)));
      await tester.pumpAndSettle();

      expect(_boxOpacity(tester), 0.7);
      for (final dimming in tester.widgetList<AnimatedOpacity>(
        find.descendant(of: _subject, matching: find.byType(AnimatedOpacity)),
      )) {
        expect(dimming.opacity, 1);
      }
    });

    for (final (style, value, opacity) in [
      (StratumFieldStyle.outline, true, 0.2),
      (StratumFieldStyle.outline, false, 0.7),
      (StratumFieldStyle.outline, null, 0.7),
      (StratumFieldStyle.shaded, true, 0.2),
      (StratumFieldStyle.shaded, false, 0.5),
      (StratumFieldStyle.shaded, null, 0.5),
    ]) {
      testWidgets('the disabled ${style.name} box holding $value draws at '
          '$opacity opacity', (tester) async {
        await tester.pumpWidget(
          themedHost(_widget(style: style, value: value, disabled: true)),
        );
        await tester.pumpAndSettle();

        expect(_boxOpacity(tester), opacity);
      });
    }

    testWidgets('a disabled outline box holding false draws no fill and the '
        'contrast border', (tester) async {
      await tester.pumpWidget(themedHost(_widget(disabled: true)));
      await tester.pumpAndSettle();

      expect(_fill(tester), isNull);
      expect(
        _border(tester)!.color,
        isSameColorAs(fakeTheme.color.border.defaults.contrast),
      );
    });

    testWidgets('a disabled box holding true draws the inverse fill', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(value: true, disabled: true)));
      await tester.pumpAndSettle();

      expect(
        _fill(tester),
        isSameColorAs(fakeTheme.color.background.defaults.normalInverse),
      );
    });

    testWidgets('a box with no onChanged draws the disabled look', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(onChanged: null)));
      await tester.pumpAndSettle();

      expect(_boxOpacity(tester), 0.7);
    });

    testWidgets('a box under a disabled ancestor that does not fade draws the '
        'disabled look and takes no input', (tester) async {
      final calls = <bool?>[];
      await tester.pumpWidget(
        themedHost(
          StratumDisabled(
            disabled: true,
            dims: false,
            child: _widget(onChanged: calls.add),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(_subject, warnIfMissed: false);

      expect(_boxOpacity(tester), 0.7);
      expect(calls, isEmpty);
    });

    for (final disabled in [false, true]) {
      testWidgets('a box with disabled $disabled under a fading ancestor draws '
          'the normal look under the ancestor fade', (tester) async {
        await tester.pumpWidget(
          themedHost(
            StratumDisabled(disabled: true, child: _widget(disabled: disabled)),
          ),
        );
        await tester.pumpAndSettle();

        expect(_boxOpacity(tester), 1);
        expect(
          _fill(tester),
          isSameColorAs(fakeTheme.color.background.control.input),
        );
        final fade = tester.widget<AnimatedOpacity>(
          find
              .descendant(
                of: find.byType(StratumDisabled).first,
                matching: find.byType(AnimatedOpacity),
              )
              .first,
        );
        expect(fade.opacity, fakeTheme.opacity.disabled);
      });
    }
  });

  group('StratumCheckbox look precedence', () {
    final color = fakeTheme.color;
    final negativeFill = Color.alphaBlend(
      color.background.subtle.negative,
      color.background.control.input,
    );

    for (final state in [FullWidgetState.hovered, FullWidgetState.pressed]) {
      testWidgets('a negative box forced ${state.name} keeps the negative '
          'look', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(state: state, feedbackState: FeedbackState.negative),
          ),
        );
        await tester.pumpAndSettle();

        expect(_fill(tester), isSameColorAs(negativeFill));
        expect(
          _border(tester)!.color,
          isSameColorAs(color.border.color.negative),
        );
      });
    }

    testWidgets('a disabled negative box draws the disabled look', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _widget(disabled: true, feedbackState: FeedbackState.negative),
        ),
      );
      await tester.pumpAndSettle();

      expect(_boxOpacity(tester), 0.7);
      expect(_fill(tester), isNull);
      expect(
        _border(tester)!.color,
        isSameColorAs(color.border.defaults.contrast),
      );
    });

    testWidgets('a pointer tap shows no focus ring', (tester) async {
      await tester.pumpWidget(_keyboardHost(_widget()));
      final idle = _ringColor(tester);

      await tester.tap(_subject);
      await tester.pumpAndSettle();

      expect(_ringColor(tester), isSameColorAs(idle));
    });
  });

  group('StratumCheckbox target', () {
    for (final (platform, minimum) in [
      (TargetPlatform.iOS, 44.0),
      (TargetPlatform.android, 48.0),
      (TargetPlatform.macOS, 24.0),
    ]) {
      testWidgets(
        'the hit area grows to the platform minimum on ${platform.name} '
        'around an unchanged box',
        (tester) async {
          await _withTargetPlatform(platform, () async {
            final calls = <bool?>[];
            await tester.pumpWidget(
              themedHost(_widget(size: WidgetSize.small, onChanged: calls.add)),
            );
            final center = tester.getCenter(_subject);

            expect(tester.getSize(_subject), Size.square(minimum));
            expect(tester.getSize(_drawnBox), const Size.square(12));
            await tester.tapAt(center + Offset(minimum / 2 - 1, 0));
            expect(calls, [true]);
            await tester.tapAt(center + Offset(minimum / 2 + 2, 0));
            expect(calls, [true]);
          });
        },
      );
    }
  });

  group('StratumCheckbox semantics', () {
    for (final (value, checked, mixed) in [
      (true, true, false),
      (false, false, false),
      (null, false, true),
    ]) {
      testWidgets('screen reader: a box holding $value reads one labeled node '
          'with its checked state', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_widget(value: value)));

        expect(find.bySemanticsLabel(_label), findsOneWidget);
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

    testWidgets('screen reader: a disabled box reads one labeled node that is '
        'not enabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(disabled: true)));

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

    for (final label in <String?>[null, '']) {
      testWidgets('an ${label == null ? 'null' : 'empty'} semanticLabel fails '
          'a debug assertion naming it', (tester) async {
        expect(
          () => _widget(semanticLabel: label),
          throwsAssertionNaming('semanticLabel'),
        );
      });
    }
  });

  group('StratumCheckbox accessibility gate', () {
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

    testWidgets('keyboard and focus: Tab reaches the box and shows the ring', (
      tester,
    ) async {
      await tester.pumpWidget(_keyboardHost(_widget()));
      final idle = _ringColor(tester);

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
        'reduced motion: with $source reduced motion one frame after the value '
        'changes the end look ${reduced ? 'shows' : 'is still fading in'}',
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
            child: themedHost(_widget(value: value)),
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

    testWidgets('reduced motion: a pointer arriving shows the hovered fill at '
        'once', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: themedHost(_widget()),
        ),
      );

      await _hover(tester);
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

    testWidgets('a value change fades over the micro level and ends on its '
        'last frame', (tester) async {
      final theme = motionTheme(fast: const Duration(milliseconds: 200));
      Widget host(bool value) =>
          themedHost(_widget(value: value), theme: theme);
      await tester.pumpWidget(host(false));
      await tester.pumpAndSettle();
      final start = _fill(tester)!;
      final end = theme.color.button.primary.normal;

      await tester.pumpWidget(host(true));
      await tester.pump(const Duration(milliseconds: 20));
      final middle = _fill(tester)!;
      await tester.pump(const Duration(milliseconds: 30));

      expect(middle, isNot(isSameColorAs(start)));
      expect(middle, isNot(isSameColorAs(end)));
      expect(_fill(tester), isSameColorAs(end));
    });

    testWidgets('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(_widget()),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_drawnBox), const Size.square(20));
    });

    testWidgets('mouse cursor: the box shows the cursor a plain tap surface '
        'shows, a disabled or read-only one the forbidden cursor', (
      tester,
    ) async {
      final plain = await plainInkWellCursor(tester, themedHost);
      for (final (box, cursor) in [
        (_widget(), plain),
        (_widget(disabled: true), SystemMouseCursors.forbidden),
        (_widget(onChanged: null), SystemMouseCursors.forbidden),
      ]) {
        await tester.pumpWidget(themedHost(withCursorSentinel(box)));
        expect(await cursorAt(tester, tester.getCenter(_subject)), cursor);
      }
    });

    testWidgets('custom style: one set field shows and the others keep the '
        'theme default', (tester) async {
      Future<void> pump({
        bool? value = false,
        bool disabled = false,
        FullWidgetState state = FullWidgetState.normal,
        FeedbackState? feedbackState,
        StratumCheckboxCustomStyle? custom,
      }) async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              value: value,
              disabled: disabled,
              state: state,
              feedbackState: feedbackState,
              customStyle: custom,
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pump();
      final themeFill = _fill(tester);
      final themeBorder = _border(tester)!.color;

      await pump(
        custom: const StratumCheckboxCustomStyle(background: Color(0xFF123456)),
      );
      expect(_fill(tester), isSameColorAs(const Color(0xFF123456)));
      expect(_border(tester)!.color, isSameColorAs(themeBorder));

      await pump(
        custom: const StratumCheckboxCustomStyle(
          borderColor: Color(0xFF654321),
        ),
      );
      expect(_border(tester)!.color, isSameColorAs(const Color(0xFF654321)));
      expect(_fill(tester), isSameColorAs(themeFill!));

      await pump(
        value: true,
        custom: const StratumCheckboxCustomStyle(
          borderColor: Color(0xFF654321),
        ),
      );
      expect(_border(tester)!.color, isSameColorAs(const Color(0xFF654321)));

      await pump(
        value: true,
        custom: const StratumCheckboxCustomStyle(markColor: Color(0xFF00AA00)),
      );
      _expectCheckColor(tester, const Color(0xFF00AA00));

      await pump(
        value: null,
        custom: const StratumCheckboxCustomStyle(markColor: Color(0xFF00AA00)),
      );
      expect(_dashColor(tester), isSameColorAs(const Color(0xFF00AA00)));

      const background = Color(0xFF123456);
      const custom = StratumCheckboxCustomStyle(background: background);
      for (final value in [true, false]) {
        await pump(value: value, disabled: true, custom: custom);
        expect(_fill(tester), isSameColorAs(background));
        await pump(
          value: value,
          feedbackState: FeedbackState.negative,
          custom: custom,
        );
        expect(_fill(tester), isSameColorAs(background));
      }

      final state = fakeTheme.color.state;
      for (final (value, forced, tint) in [
        (false, FullWidgetState.hovered, state.hoverLight),
        (false, FullWidgetState.pressed, state.pressLight),
        (true, FullWidgetState.hovered, state.hover),
        (true, FullWidgetState.pressed, state.press),
      ]) {
        await pump(value: value, state: forced, custom: custom);
        expect(
          _fill(tester),
          isSameColorAs(Color.alphaBlend(tint, background)),
        );
      }

      await pump(
        feedbackState: FeedbackState.negative,
        custom: const StratumCheckboxCustomStyle(
          borderColor: Color(0xFF654321),
        ),
      );
      expect(_border(tester)!.color, isSameColorAs(const Color(0xFF654321)));
      expect(_border(tester)!.width, fakeTheme.border.lg);
    });

    testWidgets('text scale: twice the text size at a custom size shows no '
        'overflow', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(_widget(size: null, customSize: 18)),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_drawnBox), const Size.square(18));
    });

    testWidgets('target size: every target meets the platform size', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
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

    testWidgets('screen reader: the focused box reads focused', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_keyboardHost(_widget()));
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
          await tester.pumpWidget(_pageHost(_widget(), theme: theme));
          await tester.pumpAndSettle();
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        handle.dispose();
      },
    );

    testWidgets('color-only meaning: checked shows the checkmark and mixed '
        'the dash under high contrast', (tester) async {
      await tester.pumpWidget(_highContrastHost(_widget(value: true)));
      await tester.pumpAndSettle();
      expect(_checkOpacity(tester), 1);

      await tester.pumpWidget(_highContrastHost(_widget(value: null)));
      await tester.pumpAndSettle();
      expect(_dashOpacity(tester), 1);
    });

    testWidgets('color-only meaning: the negative state draws a thicker border '
        'under high contrast', (tester) async {
      await tester.pumpWidget(_highContrastHost(_widget()));
      await tester.pumpAndSettle();
      final normal = _border(tester)!.width;

      await tester.pumpWidget(
        _highContrastHost(_widget(feedbackState: FeedbackState.negative)),
      );
      await tester.pumpAndSettle();

      expect(_border(tester)!.width, greaterThan(normal));
    });

    testWidgets('pointer and drag: a tap and Space run the same action', (
      tester,
    ) async {
      var calls = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(onChanged: (_) => calls++)),
      );

      await tester.tap(_subject);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(calls, 2);
    });

    testWidgets('theme look: the fill differs between the light and dark '
        'themes', (tester) async {
      Future<Color?> fill(ThemeMode mode) async {
        await tester.pumpWidget(
          _pageHost(_widget(value: true), theme: _themeOf(mode)),
        );
        await tester.pumpAndSettle();
        return _fill(tester);
      }

      final light = (await fill(ThemeMode.light))!;

      expect(await fill(ThemeMode.dark), isNot(isSameColorAs(light)));
    });
  });

  group('StratumCheckbox layout', () {
    testWidgets('keeps its box under a parent that stretches it', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget()));
      final box = tester.getSize(_drawnBox);

      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 300,
            child: ColumnLayout(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [_widget()],
            ),
          ),
        ),
      );

      expect(tester.getSize(_drawnBox), box);
      expect(box.width, lessThan(300));
    });
  });
}
