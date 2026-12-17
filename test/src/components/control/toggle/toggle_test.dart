import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toggle/stratum_toggle_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/toggle/stratum_toggle_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/toggle.dart';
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

const _label = 'Dark mode';

void _noop(bool? value) {}

Finder get _subject => find.byType(StratumToggle);

Widget _widget({
  bool? value = false,
  bool loading = false,
  ValueChanged<bool?>? onChanged = _noop,
  String? semanticLabel = _label,
  String? mixedLabel,
  String? loadingLabel,
  StratumFieldStyle style = StratumFieldStyle.outline,
  FeedbackState? feedbackState,
  WidgetSize? size = WidgetSize.large,
  double? customWidth,
  double? customHeight,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  ThemeMode? themeMode,
  StratumToggleMetrics? metrics,
  StratumToggleCustomStyle? customStyle,
}) => StratumToggle(
  value: value,
  loading: loading,
  semanticLabel: semanticLabel,
  mixedLabel: mixedLabel,
  loadingLabel: loadingLabel,
  style: style,
  feedbackState: feedbackState,
  size: size,
  customWidth: customWidth,
  customHeight: customHeight,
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

/// [child] read in [locale]'s built-in strings.
Widget _inLocale(Locale locale, Widget child) => themedHost(
  Localizations(
    locale: locale,
    delegates: const [DefaultWidgetsLocalizations.delegate],
    child: child,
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

/// The painted track: the outermost tight box wider than it is tall, whose
/// child chain holds the fill and the border.
Finder get _track => find
    .descendant(
      of: _subject,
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

double _trackOpacity(WidgetTester tester) => _opacityAbove(tester, _track);

/// The knob of a [side] px circle: the first such tight square inside the
/// track, which comes before the spinner of the same side.
Finder _knobOf(double side) => find
    .descendant(
      of: _track,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is ConstrainedBox &&
            widget.constraints ==
                BoxConstraints.tightFor(width: side, height: side),
      ),
    )
    .first;

/// The knob of a LARGE toggle.
Finder get _knob => _knobOf(16);

/// The share of the knob's own fade, without the track's.
double _knobOpacity(WidgetTester tester, {Finder? knob}) =>
    _opacityAbove(tester, knob ?? _knob) / _trackOpacity(tester);

/// The color the knob paints.
Color? _knobColor(WidgetTester tester, {Finder? knob}) {
  final box = tester.widget<DecoratedBox>(
    find
        .descendant(of: knob ?? _knob, matching: find.byType(DecoratedBox))
        .first,
  );
  return (box.decoration as StyleDecoration).color;
}

/// The dash of a LARGE mixed toggle.
Finder get _dash => find.byWidgetPredicate(
  (widget) =>
      widget is ConstrainedBox &&
      widget.constraints == const BoxConstraints.tightFor(width: 10, height: 2),
);

double _dashOpacity(WidgetTester tester) => _opacityAbove(tester, _dash);

/// The color of the dash.
Color? _dashColor(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: _dash, matching: find.byType(DecoratedBox)).first,
  );
  return (box.decoration as StyleDecoration).color;
}

/// The spinner arc the loading look nests.
Finder get _arc => find.descendant(
  of: _subject,
  matching: find.byType(CircularProgressIndicator),
);

/// The color of the ring the toggle's tap surface paints, the last
/// `drawDRRect`.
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

/// Whether the primary focus sits inside a toggle.
bool get _focusInside =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<StratumToggle>() !=
    null;

Future<TestGesture> _hover(WidgetTester tester) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(tester.getCenter(_subject));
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

void main() {
  group('StratumToggle value', () {
    for (final (value, next) in [(false, true), (true, false), (null, true)]) {
      testWidgets('a tap on a toggle holding $value calls onChanged with '
          '$next', (tester) async {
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
      testWidgets('$name on the focused toggle calls onChanged exactly once', (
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
      'a toggle with no onChanged takes no input and reads not enabled',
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
            hasToggledState: true,
            hasEnabledState: true,
            isEnabled: false,
          ),
        );
        handle.dispose();
      },
    );

    testWidgets('a disabled toggle takes no input and no Tab stop', (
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

    testWidgets('an enabled toggle takes a Tab stop', (tester) async {
      await tester.pumpWidget(_keyboardHost(_widget()));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(_focusInside, isTrue);
    });

    testWidgets('a loading toggle refuses a tap, Enter, and Space but keeps '
        'its Tab stop', (tester) async {
      final calls = <bool?>[];
      await tester.pumpWidget(
        _keyboardHost(_widget(loading: true, onChanged: calls.add)),
      );

      await tester.tap(_subject);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(calls, isEmpty);
      expect(_focusInside, isTrue);
    });

    testWidgets('a loading toggle keeps its value for when loading ends', (
      tester,
    ) async {
      final calls = <bool?>[];
      Widget host({required bool loading}) => themedHost(
        _widget(value: true, loading: loading, onChanged: calls.add),
      );
      await tester.pumpWidget(host(loading: true));
      await tester.tap(_subject);

      await tester.pumpWidget(host(loading: false));
      await _settle(tester);

      expect(calls, isEmpty);
      expect(_knobOpacity(tester), 1);
      expect(tester.getRect(_knob).right, tester.getRect(_track).right - 2);
      await tester.tap(_subject);
      expect(calls, [false]);
    });
  });

  group('StratumToggle switch', () {
    testWidgets('an off toggle rests its knob at the start and an on toggle '
        'at the end', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      await _settle(tester);
      final track = tester.getRect(_track);
      expect(tester.getRect(_knob).left, track.left + 2);
      expect(tester.getRect(_knob).center.dy, track.center.dy);

      await tester.pumpWidget(themedHost(_widget(value: true)));
      await _settle(tester);

      expect(tester.getRect(_knob).right, track.right - 2);
      expect(tester.getRect(_knob).center.dy, track.center.dy);
    });

    testWidgets('the knob rests at the start and the end of a right-to-left '
        'toggle mirrored', (tester) async {
      Widget host(bool value) =>
          themedHost(_widget(value: value), textDirection: TextDirection.rtl);
      await tester.pumpWidget(host(false));
      await _settle(tester);
      final track = tester.getRect(_track);
      expect(tester.getRect(_knob).right, track.right - 2);

      await tester.pumpWidget(host(true));
      await _settle(tester);

      expect(tester.getRect(_knob).left, track.left + 2);
    });

    testWidgets('a mixed toggle draws the dash and no knob', (tester) async {
      await tester.pumpWidget(themedHost(_widget(value: null)));
      await _settle(tester);

      expect(_dashOpacity(tester), 1);
      expect(_knobOpacity(tester), 0);
    });

    for (final value in [true, false]) {
      testWidgets('a toggle holding $value draws the knob and no dash', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_widget(value: value)));
        await _settle(tester);

        expect(_knobOpacity(tester), greaterThan(0));
        expect(_dashOpacity(tester), 0);
        expect(_arc, findsNothing);
      });
    }

    testWidgets('a loading toggle draws the spinner arc and neither knob nor '
        'dash', (tester) async {
      await tester.pumpWidget(themedHost(_widget(loading: true)));
      await _settle(tester);

      expect(_arc, findsOneWidget);
      expect(_knobOpacity(tester), 0);
      expect(_dashOpacity(tester), 0);
    });

    testWidgets('a loading mixed toggle draws the spinner arc and no dash', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(value: null, loading: true)));
      await _settle(tester);

      expect(_arc, findsOneWidget);
      expect(_dashOpacity(tester), 0);
    });

    for (final (size, side, stroke) in [
      (WidgetSize.large, 16.0, 1.5),
      (WidgetSize.medium, 14.0, 1.0),
      (WidgetSize.small, 12.0, 1.0),
    ]) {
      testWidgets('the ${size.name} loading toggle nests the spinner arc in a '
          '$side px box of ${stroke}px stroke', (tester) async {
        await tester.pumpWidget(themedHost(_widget(size: size, loading: true)));

        final arc = tester.widget<CircularProgressIndicator>(_arc);
        expect(tester.getSize(_arc), Size.square(side));
        expect(arc.strokeWidth, stroke);
        expect(arc.padding, const EdgeInsets.all(2));
      });
    }
  });

  group('StratumToggle look', () {
    final color = fakeTheme.color;
    // (style, forced state, value, loading, fill, border color)
    final rows =
        <(StratumFieldStyle, FullWidgetState, bool?, bool, Color, Color?)>[
          (
            StratumFieldStyle.outline,
            FullWidgetState.normal,
            false,
            false,
            color.background.control.input,
            color.border.defaults.contrast,
          ),
          (
            StratumFieldStyle.outline,
            FullWidgetState.normal,
            null,
            false,
            color.background.control.input,
            color.border.defaults.contrast,
          ),
          (
            StratumFieldStyle.outline,
            FullWidgetState.normal,
            false,
            true,
            color.background.control.input,
            color.border.defaults.contrast,
          ),
          (
            StratumFieldStyle.outline,
            FullWidgetState.normal,
            true,
            false,
            color.button.primary.normal,
            null,
          ),
          (
            StratumFieldStyle.outline,
            FullWidgetState.hovered,
            false,
            false,
            color.background.control.input,
            color.border.defaults.hover,
          ),
          (
            StratumFieldStyle.outline,
            FullWidgetState.hovered,
            null,
            false,
            color.background.control.input,
            color.border.defaults.hover,
          ),
          (
            StratumFieldStyle.outline,
            FullWidgetState.hovered,
            false,
            true,
            color.background.control.input,
            color.border.defaults.hover,
          ),
          (
            StratumFieldStyle.outline,
            FullWidgetState.hovered,
            true,
            false,
            Color.alphaBlend(color.state.hover, color.button.primary.normal),
            null,
          ),
          (
            StratumFieldStyle.outline,
            FullWidgetState.pressed,
            false,
            false,
            color.background.control.input,
            color.border.defaults.active,
          ),
          (
            StratumFieldStyle.outline,
            FullWidgetState.pressed,
            false,
            true,
            color.background.control.input,
            color.border.defaults.active,
          ),
          (
            StratumFieldStyle.outline,
            FullWidgetState.pressed,
            true,
            false,
            Color.alphaBlend(color.state.press, color.button.primary.normal),
            null,
          ),
          (
            StratumFieldStyle.shaded,
            FullWidgetState.normal,
            false,
            false,
            color.background.muted.gray,
            color.border.control.shaded,
          ),
          (
            StratumFieldStyle.shaded,
            FullWidgetState.normal,
            null,
            false,
            color.background.muted.gray,
            color.border.control.shaded,
          ),
          (
            StratumFieldStyle.shaded,
            FullWidgetState.normal,
            true,
            false,
            color.button.filled.normal,
            null,
          ),
          (
            StratumFieldStyle.shaded,
            FullWidgetState.hovered,
            false,
            false,
            Color.alphaBlend(
              color.state.hoverLight,
              color.background.muted.gray,
            ),
            color.border.control.shaded,
          ),
          (
            StratumFieldStyle.shaded,
            FullWidgetState.hovered,
            null,
            false,
            Color.alphaBlend(
              color.state.hoverLight,
              color.background.muted.gray,
            ),
            color.border.control.shaded,
          ),
          (
            StratumFieldStyle.shaded,
            FullWidgetState.hovered,
            false,
            true,
            color.background.muted.gray,
            color.border.control.shaded,
          ),
          (
            StratumFieldStyle.shaded,
            FullWidgetState.hovered,
            true,
            false,
            Color.alphaBlend(
              color.state.hoverReverse,
              color.button.filled.normal,
            ),
            null,
          ),
          (
            StratumFieldStyle.shaded,
            FullWidgetState.pressed,
            false,
            false,
            Color.alphaBlend(
              color.state.pressLight,
              color.background.muted.gray,
            ),
            color.border.control.shaded,
          ),
          (
            StratumFieldStyle.shaded,
            FullWidgetState.pressed,
            true,
            false,
            Color.alphaBlend(
              color.state.pressReverse,
              color.button.filled.normal,
            ),
            null,
          ),
        ];
    for (final (style, state, value, loading, fill, border) in rows) {
      testWidgets('the ${style.name} ${state.name} toggle holding $value'
          '${loading ? ' while loading' : ''} draws its fill and border', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            _widget(style: style, state: state, value: value, loading: loading),
          ),
        );
        await _settle(tester);

        expect(_fill(tester), isSameColorAs(fill));
        expect(
          _border(tester)?.color,
          border == null ? isNull : isSameColorAs(border),
        );
        expect(_border(tester)?.width, border == null ? isNull : 1);
      });
    }

    testWidgets('a resting pointer shows the hovered border and a press the '
        'pressed border', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final gesture = await _hover(tester);
      await _settle(tester);
      expect(
        _border(tester)!.color,
        isSameColorAs(color.border.defaults.hover),
      );

      await gesture.down(tester.getCenter(_subject));
      // The drag next to the tap holds the press back by the tap-down delay.
      await _settle(tester);
      await _settle(tester);

      expect(
        _border(tester)!.color,
        isSameColorAs(color.border.defaults.active),
      );
      await gesture.up();
    });

    for (final style in StratumFieldStyle.values) {
      for (final value in <bool?>[false, true, null]) {
        testWidgets(
          'a negative feedbackState draws the negative ${style.name} look on '
          'a toggle holding $value',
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
            await _settle(tester);

            if (value == true) {
              expect(_fill(tester), isSameColorAs(color.icon.color.negative));
              expect(_border(tester), isNull);
              return;
            }
            final outline = style == StratumFieldStyle.outline;
            expect(
              _border(tester)!.color,
              isSameColorAs(
                outline
                    ? color.border.color.negative
                    : color.border.subtle.negative,
              ),
            );
            expect(_border(tester)!.width, fakeTheme.border.lg);
            expect(
              _fill(tester),
              isSameColorAs(
                outline
                    ? color.background.control.input
                    : color.background.subtle.negative,
              ),
            );
          },
        );
      }
    }

    testWidgets('a negative loading toggle draws the negative look', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _widget(loading: true, feedbackState: FeedbackState.negative),
        ),
      );
      await _settle(tester);

      expect(
        _border(tester)!.color,
        isSameColorAs(color.border.color.negative),
      );
    });

    testWidgets('a feedbackState other than negative draws the normal look', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_widget(feedbackState: FeedbackState.warning)),
      );
      await _settle(tester);

      expect(_fill(tester), isSameColorAs(color.background.control.input));
      expect(
        _border(tester)!.color,
        isSameColorAs(color.border.defaults.contrast),
      );
    });

    for (final (size, width, height) in [
      (WidgetSize.large, 32.0, 20.0),
      (WidgetSize.medium, 28.0, 16.0),
      (WidgetSize.small, 22.0, 12.0),
    ]) {
      testWidgets('the ${size.name} size draws a ${width}x$height px track '
          'fully rounded', (tester) async {
        await tester.pumpWidget(themedHost(_widget(size: size)));

        expect(tester.getSize(_track), Size(width, height));
        final track = _decorations(tester)
            .map((box) => box.decoration)
            .whereType<StyleDecoration>()
            .first;
        expect(
          track.borderRadius,
          BorderRadius.circular(
            StratumTheme.of(tester.element(_subject)).radius.full,
          ),
        );
      });
    }

    testWidgets('a custom width sets the track length and a custom height '
        'picks the inner step', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(size: null, customWidth: 40, customHeight: 18, value: true),
        ),
      );
      await _settle(tester);

      expect(tester.getSize(_track), const Size(40, 18));
      expect(tester.getSize(_knobOf(12)), const Size.square(12));
      expect(
        tester.getRect(_knobOf(12)).right,
        tester.getRect(_track).right - 3,
      );
    });

    testWidgets('a custom height below the knob draws a track as tall as the '
        'knob and no layout error', (tester) async {
      await tester.pumpWidget(themedHost(_widget(customHeight: 6)));

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_track).height, 8);
      expect(tester.getRect(_knobOf(8)).height, 8);
    });

    testWidgets('a custom width below the track height draws a track as wide '
        'as it is tall', (tester) async {
      await tester.pumpWidget(themedHost(_widget(customWidth: 8)));

      final track = find
          .descendant(
            of: _subject,
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is ConstrainedBox &&
                  widget.constraints ==
                      const BoxConstraints.tightFor(width: 20, height: 20),
            ),
          )
          .first;
      expect(tester.getSize(track), const Size.square(20));
    });

    testWidgets('metrics replace the track and knob of the step', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            value: true,
            metrics: StratumToggleMetrics.of(WidgetSize.large)
                .copyWith(width: 50, height: 30, knob: 24),
          ),
        ),
      );

      expect(tester.getSize(_track), const Size(50, 30));
      expect(tester.getSize(_knobOf(24)), const Size.square(24));
    });
  });

  group('StratumToggle marks', () {
    final dark = defaultThemeSet.dark!;
    final color = dark.color;

    Future<void> pump(
      WidgetTester tester, {
      required StratumFieldStyle style,
      bool? value = false,
      FeedbackState? feedbackState,
      FullWidgetState state = FullWidgetState.normal,
      bool disabled = false,
      bool loading = false,
      WidgetSize size = WidgetSize.large,
    }) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            style: style,
            value: value,
            feedbackState: feedbackState,
            state: state,
            disabled: disabled,
            loading: loading,
            size: size,
          ),
          theme: dark,
        ),
      );
      await _settle(tester);
    }

    // (style, value, feedback, disabled, knob color)
    final knobRows = <(StratumFieldStyle, bool, FeedbackState?, bool, Color)>[
      (
        StratumFieldStyle.outline,
        true,
        null,
        false,
        color.icon.defaults.primaryOnColor,
      ),
      (
        StratumFieldStyle.outline,
        false,
        null,
        false,
        color.icon.defaults.primary,
      ),
      (
        StratumFieldStyle.outline,
        false,
        FeedbackState.negative,
        false,
        color.icon.color.negative,
      ),
      (
        StratumFieldStyle.outline,
        true,
        FeedbackState.negative,
        false,
        color.icon.defaults.primaryOnColor,
      ),
      (
        StratumFieldStyle.outline,
        true,
        null,
        true,
        color.icon.defaults.primaryInverse,
      ),
      (
        StratumFieldStyle.outline,
        false,
        null,
        true,
        color.icon.defaults.primary,
      ),
      (
        StratumFieldStyle.shaded,
        true,
        null,
        false,
        color.icon.defaults.primaryInverse,
      ),
      (
        StratumFieldStyle.shaded,
        false,
        null,
        false,
        color.icon.defaults.primaryOnColor,
      ),
      (
        StratumFieldStyle.shaded,
        true,
        FeedbackState.negative,
        false,
        color.icon.defaults.primaryOnColor,
      ),
      (
        StratumFieldStyle.shaded,
        false,
        FeedbackState.negative,
        false,
        color.icon.color.negative,
      ),
      (
        StratumFieldStyle.shaded,
        true,
        null,
        true,
        color.icon.defaults.primaryInverse,
      ),
      (
        StratumFieldStyle.shaded,
        false,
        null,
        true,
        color.icon.defaults.primaryOnColor,
      ),
    ];
    for (final (style, value, face, disabled, expected) in knobRows) {
      testWidgets('the ${style.name} knob of a toggle holding $value under '
          '${face?.name ?? 'no'} feedback${disabled ? ' while disabled' : ''} '
          'paints its token color', (tester) async {
        await pump(
          tester,
          style: style,
          value: value,
          feedbackState: face,
          disabled: disabled,
        );

        expect(_knobColor(tester), isSameColorAs(expected));
      });
    }

    // (state, step, knob opacity) of an off outline toggle
    for (final (state, size, opacity) in [
      (FullWidgetState.normal, WidgetSize.large, 0.5),
      (FullWidgetState.normal, WidgetSize.medium, 0.5),
      (FullWidgetState.normal, WidgetSize.small, 0.5),
      (FullWidgetState.hovered, WidgetSize.large, 0.7),
      (FullWidgetState.hovered, WidgetSize.medium, 0.6),
      (FullWidgetState.hovered, WidgetSize.small, 0.7),
      (FullWidgetState.pressed, WidgetSize.large, 1.0),
    ]) {
      testWidgets('the off outline ${size.name} knob at rest ${state.name} '
          'draws at $opacity opacity', (tester) async {
        await pump(
          tester,
          style: StratumFieldStyle.outline,
          state: state,
          size: size,
        );
        final side = StratumToggleMetrics.of(size).knob;

        expect(_knobOpacity(tester, knob: _knobOf(side)), opacity);
      });
    }

    testWidgets('the off outline knob under negative feedback and an off '
        'shaded knob draw at full opacity', (tester) async {
      await pump(
        tester,
        style: StratumFieldStyle.outline,
        feedbackState: FeedbackState.negative,
      );
      expect(_knobOpacity(tester), 1);

      await pump(tester, style: StratumFieldStyle.shaded);
      expect(_knobOpacity(tester), 1);
    });

    testWidgets('a disabled off outline knob draws at half opacity under the '
        'track fade', (tester) async {
      await pump(tester, style: StratumFieldStyle.outline, disabled: true);

      expect(_knobOpacity(tester), 0.5);
    });

    // (style, value, feedback, disabled, dash color)
    final dashRows = <(StratumFieldStyle, FeedbackState?, bool, Color)>[
      (StratumFieldStyle.outline, null, false, color.icon.defaults.primary),
      (
        StratumFieldStyle.outline,
        FeedbackState.negative,
        false,
        color.icon.color.negative,
      ),
      (StratumFieldStyle.outline, null, true, color.icon.defaults.tertiary),
      (
        StratumFieldStyle.shaded,
        null,
        false,
        color.icon.defaults.primaryOnColor,
      ),
      (
        StratumFieldStyle.shaded,
        FeedbackState.negative,
        false,
        color.icon.color.negative,
      ),
      (
        StratumFieldStyle.shaded,
        null,
        true,
        color.icon.defaults.primaryOnColor,
      ),
    ];
    for (final (style, face, disabled, expected) in dashRows) {
      testWidgets('the ${style.name} dash under ${face?.name ?? 'no'} '
          'feedback${disabled ? ' while disabled' : ''} paints its token '
          'color', (tester) async {
        await pump(
          tester,
          style: style,
          value: null,
          feedbackState: face,
          disabled: disabled,
        );

        expect(_dashColor(tester), isSameColorAs(expected));
      });
    }

    for (final (size, negativeIsRed) in [
      (WidgetSize.large, true),
      (WidgetSize.medium, false),
      (WidgetSize.small, false),
    ]) {
      testWidgets('the outline ${size.name} dash under negative feedback '
          'paints ${negativeIsRed ? 'the negative' : 'the primary'} icon '
          'color as Figma draws it', (tester) async {
        await pump(
          tester,
          style: StratumFieldStyle.outline,
          value: null,
          feedbackState: FeedbackState.negative,
          size: size,
        );
        final dash = find.byWidgetPredicate(
          (widget) =>
              widget is ConstrainedBox &&
              widget.constraints ==
                  BoxConstraints.tightFor(
                    width: StratumToggleMetrics.of(size).mixedLength,
                    height: 2,
                  ),
        );
        final box = tester.widget<DecoratedBox>(
          find.descendant(of: dash, matching: find.byType(DecoratedBox)).first,
        );

        expect(
          (box.decoration as StyleDecoration).color,
          isSameColorAs(
            negativeIsRed
                ? color.icon.color.negative
                : color.icon.defaults.primary,
          ),
        );
      });
    }

    // (style, feedback, disabled, arc color)
    final arcRows = <(StratumFieldStyle, FeedbackState?, bool, Color)>[
      (StratumFieldStyle.outline, null, false, color.icon.defaults.tertiary),
      (
        StratumFieldStyle.outline,
        FeedbackState.negative,
        false,
        color.icon.color.negative,
      ),
      (StratumFieldStyle.outline, null, true, color.icon.defaults.tertiary),
      (
        StratumFieldStyle.shaded,
        null,
        false,
        color.icon.defaults.primaryOnColor,
      ),
      (
        StratumFieldStyle.shaded,
        FeedbackState.negative,
        false,
        color.icon.color.negative,
      ),
      (
        StratumFieldStyle.shaded,
        null,
        true,
        color.icon.defaults.primaryOnColor,
      ),
    ];
    for (final (style, face, disabled, expected) in arcRows) {
      testWidgets('the ${style.name} spinner arc under ${face?.name ?? 'no'} '
          'feedback${disabled ? ' while disabled' : ''} paints its token '
          'color', (tester) async {
        await pump(
          tester,
          style: style,
          feedbackState: face,
          disabled: disabled,
          loading: true,
        );

        final arc = tester.widget<CircularProgressIndicator>(_arc);
        expect(arc.valueColor!.value, isSameColorAs(expected));
      });
    }

    for (final (source, app, platform) in [
      ('no', false, false),
      ('app', true, false),
      ('platform', false, true),
    ]) {
      final reduced = app || platform;
      testWidgets('the spinner arc with $source reduced motion '
          '${reduced ? 'holds a still partial arc' : 'spins'}', (tester) async {
        if (platform) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(reduceMotion: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: app),
            child: themedHost(_widget(loading: true)),
          ),
        );

        final arc = tester.widget<CircularProgressIndicator>(_arc);
        expect(arc.value, reduced ? isNotNull : isNull);
      });
    }
  });

  group('StratumToggle disabled look', () {
    testWidgets('a disabled toggle draws its own disabled look and no '
        'dimming of its own', (tester) async {
      await tester.pumpWidget(themedHost(_widget(disabled: true)));
      await _settle(tester);

      expect(_trackOpacity(tester), 0.7);
      for (final dimming in tester.widgetList<AnimatedOpacity>(
        find.descendant(of: _subject, matching: find.byType(AnimatedOpacity)),
      )) {
        expect(dimming.opacity, 1);
      }
    });

    for (final (style, value, loading, opacity) in [
      (StratumFieldStyle.outline, true, false, 0.2),
      (StratumFieldStyle.outline, false, false, 0.7),
      (StratumFieldStyle.outline, null, false, 0.7),
      (StratumFieldStyle.outline, true, true, 0.7),
      (StratumFieldStyle.shaded, true, false, 0.2),
      (StratumFieldStyle.shaded, false, false, 0.5),
      (StratumFieldStyle.shaded, null, false, 0.5),
      (StratumFieldStyle.shaded, true, true, 0.5),
    ]) {
      testWidgets('the disabled ${style.name} toggle holding $value'
          '${loading ? ' while loading' : ''} draws at $opacity opacity', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              style: style,
              value: value,
              loading: loading,
              disabled: true,
            ),
          ),
        );
        await _settle(tester);

        expect(_trackOpacity(tester), opacity);
      });
    }

    testWidgets('a disabled outline toggle holding false draws the input fill '
        'and the contrast border', (tester) async {
      await tester.pumpWidget(themedHost(_widget(disabled: true)));
      await _settle(tester);

      expect(
        _fill(tester),
        isSameColorAs(fakeTheme.color.background.control.input),
      );
      expect(
        _border(tester)!.color,
        isSameColorAs(fakeTheme.color.border.defaults.contrast),
      );
    });

    for (final (style, fill) in [
      (
        StratumFieldStyle.outline,
        fakeTheme.color.background.defaults.normalInverse,
      ),
      (StratumFieldStyle.shaded, fakeTheme.color.button.filled.normal),
    ]) {
      testWidgets('a disabled ${style.name} toggle holding true draws its '
          'own fill', (tester) async {
        await tester.pumpWidget(
          themedHost(_widget(style: style, value: true, disabled: true)),
        );
        await _settle(tester);

        expect(_fill(tester), isSameColorAs(fill));
        expect(_border(tester), isNull);
      });
    }

    testWidgets('a toggle with no onChanged draws the disabled look', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(onChanged: null)));
      await _settle(tester);

      expect(_trackOpacity(tester), 0.7);
    });

    testWidgets('a toggle under a disabled ancestor that does not fade draws '
        'the disabled look and takes no input', (tester) async {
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
      await _settle(tester);

      await tester.tap(_subject, warnIfMissed: false);

      expect(_trackOpacity(tester), 0.7);
      expect(calls, isEmpty);
    });

    for (final disabled in [false, true]) {
      testWidgets('a toggle with disabled $disabled under a fading ancestor '
          'draws the normal look under the ancestor fade', (tester) async {
        await tester.pumpWidget(
          themedHost(
            StratumDisabled(disabled: true, child: _widget(disabled: disabled)),
          ),
        );
        await _settle(tester);

        expect(_trackOpacity(tester), 1);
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

  group('StratumToggle look precedence', () {
    final color = fakeTheme.color;

    for (final state in [FullWidgetState.hovered, FullWidgetState.pressed]) {
      testWidgets('a negative toggle forced ${state.name} keeps the negative '
          'look', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(state: state, feedbackState: FeedbackState.negative),
          ),
        );
        await _settle(tester);

        expect(
          _border(tester)!.color,
          isSameColorAs(color.border.color.negative),
        );
      });
    }

    testWidgets('a disabled negative toggle draws the disabled look', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _widget(disabled: true, feedbackState: FeedbackState.negative),
        ),
      );
      await _settle(tester);

      expect(_trackOpacity(tester), 0.7);
      expect(
        _border(tester)!.color,
        isSameColorAs(color.border.defaults.contrast),
      );
    });

    testWidgets('a pointer tap shows no focus ring', (tester) async {
      await tester.pumpWidget(_keyboardHost(_widget()));
      final idle = _ringColor(tester);

      await tester.tap(_subject);
      await _settle(tester);

      expect(_ringColor(tester), isSameColorAs(idle));
    });
  });

  group('StratumToggle target', () {
    for (final (platform, minimum) in [
      (TargetPlatform.iOS, 44.0),
      (TargetPlatform.android, 48.0),
      (TargetPlatform.macOS, 24.0),
    ]) {
      testWidgets(
        'the hit area grows to the platform minimum on ${platform.name} '
        'around an unchanged track',
        (tester) async {
          await _withTargetPlatform(platform, () async {
            final calls = <bool?>[];
            await tester.pumpWidget(
              themedHost(_widget(size: WidgetSize.small, onChanged: calls.add)),
            );
            final center = tester.getCenter(_subject);

            expect(tester.getSize(_subject), Size.square(minimum));
            expect(tester.getSize(_track), const Size(22, 12));
            await tester.tapAt(center + Offset(minimum / 2 - 1, 0));
            expect(calls, [true]);
            await tester.tapAt(center + Offset(minimum / 2 + 2, 0));
            expect(calls, [true]);
          });
        },
      );
    }
  });

  group('StratumToggle semantics', () {
    for (final (value, toggled) in [(true, true), (false, false)]) {
      testWidgets('screen reader: a toggle holding $value reads one labeled '
          'switch node that is ${toggled ? 'on' : 'off'}', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_widget(value: value)));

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

    for (final (locale, partly, saving) in [
      (const Locale('en'), 'Partly on', 'Saving'),
      (const Locale('th'), 'เปิดบางส่วน', 'กำลังบันทึก'),
    ]) {
      testWidgets(
        'screen reader: a mixed toggle reads the ${locale.languageCode} '
        'built-in $partly as its value',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_inLocale(locale, _widget(value: null)));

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
        },
      );

      testWidgets(
        'screen reader: a loading toggle reads the ${locale.languageCode} '
        'built-in $saving as its value and keeps its on state',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            _inLocale(locale, _widget(value: true, loading: true)),
          );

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
        },
      );
    }

    testWidgets('screen reader: mixedLabel and loadingLabel replace the '
        'built-in strings', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _widget(value: null, mixedLabel: 'Some on', loadingLabel: 'Applying'),
        ),
      );
      expect(_node(tester).value, 'Some on');

      await tester.pumpWidget(
        themedHost(
          _widget(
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

    testWidgets('screen reader: a toggle holding a value and not loading reads '
        'no value text', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(value: true, mixedLabel: 'Some on')),
      );

      expect(_node(tester).value, isEmpty);
      handle.dispose();
    });

    testWidgets('screen reader: a disabled toggle reads one labeled node that '
        'is not enabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(disabled: true)));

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

    for (final label in <String?>[null, '']) {
      testWidgets('an ${label == null ? 'null' : 'empty'} semanticLabel fails '
          'a debug assertion naming it', (tester) async {
        expect(
          () => _widget(semanticLabel: label),
          throwsAssertionNaming('semanticLabel'),
        );
      });
    }

    for (final (prop, build) in <(String, Widget Function())>[
      ('mixedLabel', () => _widget(mixedLabel: '')),
      ('loadingLabel', () => _widget(loadingLabel: '')),
    ]) {
      testWidgets('an empty $prop fails a debug assertion naming it', (
        tester,
      ) async {
        expect(build, throwsAssertionNaming(prop));
      });
    }
  });

  group('StratumToggle accessibility gate', () {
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

    testWidgets(
      'keyboard and focus: Tab reaches the toggle and shows the ring',
      (tester) async {
        await tester.pumpWidget(_keyboardHost(_widget()));
        final idle = _ringColor(tester);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await _settle(tester);

        expect(_ringColor(tester), isNot(isSameColorAs(idle)));
        expect(_ringColor(tester), isSameColorAs(fakeTheme.focus.outsideColor));
      },
    );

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
            child: themedHost(_widget(value: value)),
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

    testWidgets('reduced motion: a pointer arriving shows the hovered border '
        'at once', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: themedHost(_widget()),
        ),
      );

      await _hover(tester);
      await tester.pump();

      expect(
        _border(tester)!.color,
        isSameColorAs(fakeTheme.color.border.defaults.hover),
      );
    });

    testWidgets('a value change slides the knob over the fast level on the '
        'easeInOutSine curve and ends on its last frame', (tester) async {
      final theme = motionTheme(fast: const Duration(milliseconds: 200));
      Widget host(bool value) =>
          themedHost(_widget(value: value), theme: theme);
      await tester.pumpWidget(host(false));
      await _settle(tester);
      final start = tester.getRect(_knob).left;

      await tester.pumpWidget(host(true));
      await tester.pump(const Duration(milliseconds: 50));
      final travelled = tester.getRect(_knob).left - start;
      await tester.pump(const Duration(milliseconds: 151));

      final travel = tester.getRect(_track).right - 2 - 16 - start;
      expect(travelled, closeTo(travel * (1 - 0.7071067811865476) / 2, 0.3));
      expect(tester.getRect(_knob).left - start, closeTo(travel, 0.01));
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
      expect(tester.getSize(_track), const Size(32, 20));
    });

    testWidgets('mouse cursor: the track shows the cursor a plain tap surface '
        'shows, a disabled, read-only, or loading one the forbidden cursor', (
      tester,
    ) async {
      final plain = await plainInkWellCursor(tester, themedHost);
      for (final (toggle, cursor) in [
        (_widget(), plain),
        (_widget(disabled: true), SystemMouseCursors.forbidden),
        (_widget(onChanged: null), SystemMouseCursors.forbidden),
        (_widget(loading: true), SystemMouseCursors.forbidden),
      ]) {
        await tester.pumpWidget(themedHost(withCursorSentinel(toggle)));
        expect(await cursorAt(tester, tester.getCenter(_subject)), cursor);
      }
    });

    testWidgets('custom style: one set field shows and the others keep the '
        'theme default', (tester) async {
      Future<void> pump({
        bool? value = false,
        bool loading = false,
        bool disabled = false,
        FeedbackState? feedbackState,
        StratumToggleCustomStyle? custom,
      }) async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              value: value,
              loading: loading,
              disabled: disabled,
              feedbackState: feedbackState,
              customStyle: custom,
            ),
          ),
        );
        await _settle(tester);
      }

      await pump();
      final themeFill = _fill(tester)!;
      final themeBorder = _border(tester)!.color;
      final themeKnob = _knobColor(tester)!;

      await pump(
        custom: const StratumToggleCustomStyle(background: Color(0xFF123456)),
      );
      expect(_fill(tester), isSameColorAs(const Color(0xFF123456)));
      expect(_border(tester)!.color, isSameColorAs(themeBorder));
      expect(_knobColor(tester), isSameColorAs(themeKnob));

      await pump(
        custom: const StratumToggleCustomStyle(borderColor: Color(0xFF654321)),
      );
      expect(_border(tester)!.color, isSameColorAs(const Color(0xFF654321)));
      expect(_fill(tester), isSameColorAs(themeFill));

      await pump(
        value: true,
        custom: const StratumToggleCustomStyle(borderColor: Color(0xFF654321)),
      );
      expect(_border(tester)!.color, isSameColorAs(const Color(0xFF654321)));

      await pump(
        custom: const StratumToggleCustomStyle(knobColor: Color(0xFF00AA00)),
      );
      expect(_knobColor(tester), isSameColorAs(const Color(0xFF00AA00)));
      expect(_fill(tester), isSameColorAs(themeFill));

      await pump(value: null);
      final themeDash = _dashColor(tester)!;
      await pump(
        value: null,
        custom: const StratumToggleCustomStyle(markColor: Color(0xFF00AA00)),
      );
      expect(_dashColor(tester), isSameColorAs(const Color(0xFF00AA00)));
      expect(_dashColor(tester), isNot(isSameColorAs(themeDash)));
      expect(_fill(tester), isNot(isSameColorAs(const Color(0xFF00AA00))));

      await pump(loading: true);
      final themeArc = tester
          .widget<CircularProgressIndicator>(_arc)
          .valueColor!
          .value!;
      await pump(
        loading: true,
        custom: const StratumToggleCustomStyle(markColor: Color(0xFF00AA00)),
      );
      expect(
        tester.widget<CircularProgressIndicator>(_arc).valueColor!.value,
        isSameColorAs(const Color(0xFF00AA00)),
      );
      expect(themeArc, isNot(isSameColorAs(const Color(0xFF00AA00))));

      for (final (:value, :disabled, :feedbackState) in [
        (value: true, disabled: true, feedbackState: null),
        (value: false, disabled: true, feedbackState: null),
        (value: true, disabled: false, feedbackState: FeedbackState.negative),
        (value: false, disabled: false, feedbackState: FeedbackState.negative),
      ]) {
        await pump(
          value: value,
          disabled: disabled,
          feedbackState: feedbackState,
          custom: const StratumToggleCustomStyle(background: Color(0xFF123456)),
        );
        expect(_fill(tester), isSameColorAs(const Color(0xFF123456)));
      }
    });

    testWidgets('text scale: twice the text size at a custom width shows no '
        'overflow', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(_widget(size: null, customWidth: 30)),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_track).width, 30);
    });

    testWidgets('text scale: twice the text size at a custom height shows no '
        'overflow', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(_widget(size: null, customHeight: 18)),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_track).height, 18);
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

    testWidgets('screen reader: the focused toggle reads focused', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_keyboardHost(_widget()));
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
          await tester.pumpWidget(_pageHost(_widget(), theme: theme));
          await _settle(tester);
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        handle.dispose();
      },
    );

    testWidgets('color-only meaning: on moves the knob, mixed shows the dash, '
        'and loading shows the arc under high contrast', (tester) async {
      await tester.pumpWidget(_highContrastHost(_widget()));
      await _settle(tester);
      final off = tester.getRect(_knob).left;

      await tester.pumpWidget(_highContrastHost(_widget(value: true)));
      await _settle(tester);
      expect(tester.getRect(_knob).left, greaterThan(off));

      await tester.pumpWidget(_highContrastHost(_widget(value: null)));
      await _settle(tester);
      expect(_dashOpacity(tester), 1);

      await tester.pumpWidget(_highContrastHost(_widget(loading: true)));
      await tester.pump();
      expect(_arc, findsOneWidget);
    });

    testWidgets('color-only meaning: the negative state draws a thicker '
        'border under high contrast', (tester) async {
      await tester.pumpWidget(_highContrastHost(_widget()));
      await _settle(tester);
      final normal = _border(tester)!.width;

      await tester.pumpWidget(
        _highContrastHost(_widget(feedbackState: FeedbackState.negative)),
      );
      await _settle(tester);

      expect(_border(tester)!.width, greaterThan(normal));
    });

    testWidgets('pointer and drag: a tap, Space, and a drag past half reach '
        'the same value', (tester) async {
      final calls = <bool?>[];
      await tester.pumpWidget(_keyboardHost(_widget(onChanged: calls.add)));

      await tester.tap(_subject);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      await tester.drag(_subject, const Offset(30, 0));
      await tester.pump();

      expect(calls, [true, true, true]);
    });

    testWidgets('theme look: the fill differs between the light and dark '
        'themes', (tester) async {
      Future<Color?> fill(ThemeMode mode) async {
        await tester.pumpWidget(
          _pageHost(_widget(value: true), theme: _themeOf(mode)),
        );
        await _settle(tester);
        return _fill(tester);
      }

      final light = (await fill(ThemeMode.light))!;

      expect(await fill(ThemeMode.dark), isNot(isSameColorAs(light)));
    });
  });
  group('StratumToggle drag', () {
    testWidgets('mouse cursor: the knob keeps the cursor a plain tap surface '
        'shows while a mouse drags it', (tester) async {
      final plain = await plainInkWellCursor(tester, themedHost);
      await tester.pumpWidget(themedHost(withCursorSentinel(_widget())));
      final rest = tester.getRect(_knob);
      expect(
        await cursorWhileMouseDrags(
          tester,
          tester.getCenter(_subject),
          const Offset(20, 0),
          whileHeld: (mouse) async {
            await mouse.moveBy(const Offset(10, 0));
            await tester.pump();
            expect(tester.getRect(_knob).left, greaterThan(rest.left));
          },
        ),
        plain,
      );
    });

    /// A toggle that keeps the value it reports, as an app does.
    Widget holding(List<bool?> calls, {bool initial = false}) {
      var value = initial;
      return StatefulBuilder(
        builder: (context, setState) => _widget(
          value: value,
          onChanged: (next) {
            calls.add(next);
            setState(() => value = next ?? false);
          },
        ),
      );
    }

    Future<TestGesture> press(WidgetTester tester) =>
        tester.startGesture(tester.getCenter(_subject));

    /// A press moved past the touch slop, where the drag is accepted and
    /// starts counting the pointer's moves.
    Future<TestGesture> grab(WidgetTester tester) async {
      final gesture = await press(tester);
      await gesture.moveBy(const Offset(20, 0));
      return gesture;
    }

    for (final (value, dx, expected) in <(bool, double, bool?)>[
      (false, 30, true),
      (true, -30, false),
      (false, -30, null),
      (true, 30, null),
    ]) {
      final result = expected == null ? 'never' : 'once with $expected';
      testWidgets('a drag of $dx px on a toggle holding $value calls '
          'onChanged $result on release', (tester) async {
        final calls = <bool?>[];
        await tester.pumpWidget(
          themedHost(_widget(value: value, onChanged: calls.add)),
        );

        final gesture = await grab(tester);
        await gesture.moveBy(Offset(dx, 0));
        await tester.pump();
        expect(calls, isEmpty);
        await gesture.up();
        await tester.pump();

        expect(calls, expected == null ? isEmpty : [expected]);
      });
    }

    testWidgets('a drag stopped short of half calls nothing and the knob '
        'returns to its side', (tester) async {
      final calls = <bool?>[];
      await tester.pumpWidget(themedHost(_widget(onChanged: calls.add)));
      await _settle(tester);
      final rest = tester.getRect(_knob);

      final gesture = await grab(tester);
      await gesture.moveBy(const Offset(30, 0));
      await gesture.moveBy(const Offset(-26, 0));
      await tester.pump();
      expect(tester.getRect(_knob), isNot(rectMoreOrLessEquals(rest)));
      await gesture.up();
      await _settle(tester);

      expect(calls, isEmpty);
      expect(tester.getRect(_knob), rectMoreOrLessEquals(rest));
    });

    testWidgets('a drag back and forth calls onChanged once, on release, '
        'only when the side changed', (tester) async {
      final calls = <bool?>[];
      await tester.pumpWidget(themedHost(_widget(onChanged: calls.add)));

      final gesture = await grab(tester);
      await gesture.moveBy(const Offset(30, 0));
      await gesture.moveBy(const Offset(-30, 0));
      await gesture.moveBy(const Offset(30, 0));
      await tester.pump();
      expect(calls, isEmpty);
      await gesture.up();
      await tester.pump();

      expect(calls, [true]);
    });

    testWidgets('the knob follows the pointer along the track with no lag', (
      tester,
    ) async {
      final theme = motionTheme(fast: const Duration(milliseconds: 200));
      await tester.pumpWidget(themedHost(_widget(), theme: theme));
      await _settle(tester);
      final track = tester.getRect(_track);

      final gesture = await grab(tester);
      await gesture.moveBy(const Offset(6, 0));
      await tester.pump();

      expect(tester.getRect(_knob).left, closeTo(track.left + 2 + 6, 0.01));
      await gesture.moveBy(const Offset(3, 0));
      await tester.pump();
      expect(tester.getRect(_knob).left, closeTo(track.left + 2 + 9, 0.01));
      await gesture.up();
    });

    testWidgets('the knob stops at the two ends of the track however far '
        'the pointer goes', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      await _settle(tester);
      final track = tester.getRect(_track);

      final gesture = await grab(tester);
      await gesture.moveBy(const Offset(200, 0));
      await tester.pump();
      expect(tester.getRect(_knob).right, closeTo(track.right - 2, 0.01));
      await gesture.moveBy(const Offset(-400, 0));
      await tester.pump();
      expect(tester.getRect(_knob).left, closeTo(track.left + 2, 0.01));
      await gesture.up();
    });

    testWidgets('a drag settles the knob on the side the app keeps', (
      tester,
    ) async {
      final calls = <bool?>[];
      await tester.pumpWidget(themedHost(holding(calls)));
      await _settle(tester);

      await tester.drag(_subject, const Offset(30, 0));
      await _settle(tester);

      expect(calls, [true]);
      expect(
        tester.getRect(_knob).right,
        closeTo(tester.getRect(_track).right - 2, 0.01),
      );
    });

    for (final (name, build) in <(String, Widget Function(List<bool?>))>[
      ('a mixed', (calls) => _widget(value: null, onChanged: calls.add)),
      ('a loading', (calls) => _widget(loading: true, onChanged: calls.add)),
      ('a disabled', (calls) => _widget(disabled: true, onChanged: calls.add)),
      ('a read-only', (calls) => _widget(onChanged: null)),
    ]) {
      testWidgets('$name toggle takes no drag', (tester) async {
        final calls = <bool?>[];
        await tester.pumpWidget(themedHost(build(calls)));
        await _settle(tester);
        final rest = tester.getRect(_knob);

        final gesture = await press(tester);
        await gesture.moveBy(const Offset(30, 0));
        await tester.pump();
        expect(tester.getRect(_knob), rectMoreOrLessEquals(rest));
        await gesture.up();
        await tester.pump();

        expect(calls, isEmpty);
      });
    }

    testWidgets('a drag that starts in the grown target outside the drawn '
        'track moves the knob', (tester) async {
      final calls = <bool?>[];
      await tester.pumpWidget(themedHost(_widget(onChanged: calls.add)));
      final track = tester.getRect(_track);
      final target = tester.getRect(_subject);
      expect(target.height, greaterThan(track.height));

      final gesture = await tester.startGesture(
        Offset(track.center.dx, (track.bottom + target.bottom) / 2),
      );
      await gesture.moveBy(const Offset(20, 0));
      await gesture.moveBy(const Offset(30, 0));
      await gesture.up();
      await tester.pump();

      expect(calls, [true]);
    });

    testWidgets('a toggle with no track to travel takes no drag', (
      tester,
    ) async {
      final calls = <bool?>[];
      await tester.pumpWidget(
        themedHost(_widget(customWidth: 10, onChanged: calls.add)),
      );

      await tester.drag(_subject, const Offset(30, 0));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(calls, isEmpty);
    });

    for (final (name, build) in <(String, Widget Function(List<bool?>, bool))>[
      (
        'its own disabled flag',
        (calls, off) => _widget(disabled: off, onChanged: calls.add),
      ),
      (
        'a disabled ancestor',
        (calls, off) => StratumDisabled(
          disabled: off,
          child: _widget(onChanged: calls.add),
        ),
      ),
    ]) {
      testWidgets('a drag cut short by $name leaves the knob on its side '
          'when input returns', (tester) async {
        final calls = <bool?>[];
        Widget app({required bool off}) => themedHost(build(calls, off));
        await tester.pumpWidget(app(off: false));
        await _settle(tester);
        final rest = tester.getRect(_knob);

        final gesture = await grab(tester);
        await gesture.moveBy(const Offset(30, 0));
        await tester.pump();
        await tester.pumpWidget(app(off: true));
        await tester.pumpWidget(app(off: false));
        await _settle(tester);
        await gesture.up();
        await _settle(tester);

        expect(tester.getRect(_knob), rectMoreOrLessEquals(rest));
        expect(calls, isEmpty);
      });
    }

    testWidgets('a toggle that stops taking a drag keeps its focus', (
      tester,
    ) async {
      Widget host({required bool loading}) =>
          _keyboardHost(_widget(loading: loading));
      await tester.pumpWidget(host(loading: false));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      await tester.pumpWidget(host(loading: true));
      await tester.pump();

      expect(_focusInside, isTrue);
    });

    for (final (kind, dx, tapWins) in <(PointerDeviceKind, double, bool)>[
      (PointerDeviceKind.mouse, 0.5, true),
      (PointerDeviceKind.mouse, 1.5, false),
      (PointerDeviceKind.mouse, 2.5, false),
      (PointerDeviceKind.mouse, 5, false),
      (PointerDeviceKind.mouse, -8, false),
      (PointerDeviceKind.touch, 5, true),
      (PointerDeviceKind.touch, 17, true),
    ]) {
      testWidgets('a ${kind.name} press that moves $dx px and lifts '
          '${tapWins ? 'toggles once through the tap' : 'toggles nothing'}', (
        tester,
      ) async {
        final calls = <bool?>[];
        await tester.pumpWidget(themedHost(_widget(onChanged: calls.add)));
        final gesture = await tester.createGesture(kind: kind);
        await gesture.addPointer(location: Offset.zero);
        addTearDown(gesture.removePointer);
        await gesture.moveTo(tester.getCenter(_subject));

        await gesture.down(tester.getCenter(_subject));
        await gesture.moveBy(Offset(dx, 0));
        await gesture.up();
        await tester.pump();

        expect(calls, tapWins ? [true] : isEmpty);
      });
    }

    for (final (kind, out, tapWins) in <(PointerDeviceKind, double, bool)>[
      (PointerDeviceKind.touch, 25, false),
      (PointerDeviceKind.touch, 10, true),
      (PointerDeviceKind.mouse, 5, false),
    ]) {
      testWidgets('a ${kind.name} press that moves $out px out and back to '
          'its start ${tapWins ? 'toggles once through the tap' : 'toggles '
                    'nothing'}', (tester) async {
        final calls = <bool?>[];
        await tester.pumpWidget(themedHost(_widget(onChanged: calls.add)));
        final gesture = await tester.createGesture(kind: kind);
        await gesture.addPointer(location: Offset.zero);
        addTearDown(gesture.removePointer);
        await gesture.moveTo(tester.getCenter(_subject));

        await gesture.down(tester.getCenter(_subject));
        await gesture.moveBy(Offset(out, 0));
        await gesture.moveBy(Offset(-out, 0));
        await gesture.up();
        await tester.pump();

        expect(calls, tapWins ? [true] : isEmpty);
      });
    }

    testWidgets('the first touch update after the drag is accepted moves the '
        'knob by the pointer delta and not by the slop', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      await _settle(tester);
      final rest = tester.getRect(_knob);

      final gesture = await press(tester);
      await gesture.moveBy(const Offset(20, 0));
      await tester.pump();
      expect(tester.getRect(_knob), rectMoreOrLessEquals(rest));
      await gesture.moveBy(const Offset(4, 0));
      await tester.pump();

      expect(tester.getRect(_knob).left, closeTo(rest.left + 4, 0.01));
      await gesture.up();
    });

    testWidgets('a drag mirrors in a right-to-left layout', (tester) async {
      final calls = <bool?>[];
      await tester.pumpWidget(
        themedHost(
          _widget(onChanged: calls.add),
          textDirection: TextDirection.rtl,
        ),
      );
      await _settle(tester);
      final track = tester.getRect(_track);

      final away = await grab(tester);
      await away.moveBy(const Offset(30, 0));
      await away.up();
      await tester.pump();
      expect(calls, isEmpty);

      final gesture = await grab(tester);
      await gesture.moveBy(const Offset(-6, 0));
      await tester.pump();
      expect(tester.getRect(_knob).right, closeTo(track.right - 2 - 6, 0.01));
      await gesture.moveBy(const Offset(-20, 0));
      await gesture.up();
      await tester.pump();

      expect(calls, [true]);
    });

    for (final reduced in [false, true]) {
      testWidgets(
        'with ${reduced ? 'reduced' : 'no reduced'} motion one frame '
        'after release the knob ${reduced ? 'is at its end' : 'is sliding'}',
        (tester) async {
          final calls = <bool?>[];
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: themedHost(
                holding(calls),
                theme: motionTheme(fast: const Duration(milliseconds: 200)),
              ),
            ),
          );
          await _settle(tester);
          final track = tester.getRect(_track);

          final gesture = await grab(tester);
          await gesture.moveBy(const Offset(8.4, 0));
          await tester.pump();
          expect(
            tester.getRect(_knob).left,
            closeTo(track.left + 2 + 8.4, 0.01),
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

    testWidgets('a drag that starts on the toggle moves the knob and not the '
        'list around it', (tester) async {
      final calls = <bool?>[];
      final controller = ScrollController();
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        themedHost(
          SizedBox(
            height: 100,
            width: 300,
            child: ListView(
              controller: controller,
              scrollDirection: Axis.horizontal,
              children: [
                const SizedBox(width: 400),
                SizedBox(
                  width: 60,
                  child: Center(child: _widget(onChanged: calls.add)),
                ),
                const SizedBox(width: 400),
              ],
            ),
          ),
        ),
      );
      await tester.drag(find.byType(ListView), const Offset(-50, 0));
      await tester.pump();
      expect(controller.offset, greaterThan(0));
      controller.jumpTo(380);
      await tester.pump();

      await tester.drag(_subject, const Offset(30, 0));
      await tester.pump();

      expect(calls, [true]);
      expect(controller.offset, 380);
    });
  });

  group('StratumToggle layout', () {
    testWidgets('keeps its box under a parent that stretches it', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget()));
      final box = tester.getSize(_track);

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

      expect(tester.getSize(_track), box);
      expect(box.width, lessThan(300));
    });
  });
}
