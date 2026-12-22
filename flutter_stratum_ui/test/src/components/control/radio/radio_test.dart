import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio_group.dart';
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

const _label = 'Express shipping';

/// The value the lone radio of [_radio] holds, so a group value of this
/// selects it.
const _value = 1;

Finder get _subject => find.byType(StratumRadio<int>).first;

StratumRadio<int> _radio({
  int value = _value,
  String? semanticLabel = _label,
  FeedbackState? feedbackState,
  StratumFieldStyle style = StratumFieldStyle.outline,
  WidgetSize? size = WidgetSize.large,
  double? customSize,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  ThemeMode? themeMode,
  StratumRadioMetrics? metrics,
  StratumRadioCustomStyle? customStyle,
}) => StratumRadio<int>(
  value: value,
  semanticLabel: semanticLabel,
  feedbackState: feedbackState,
  style: style,
  size: size,
  customSize: customSize,
  state: state,
  disabled: disabled,
  themeMode: themeMode,
  metrics: metrics,
  customStyle: customStyle,
);

Widget _inGroup(Widget child, {int? group, ValueChanged<int?>? onChanged}) =>
    RadioGroup<int>(
      groupValue: group,
      onChanged: onChanged ?? (_) {},
      child: child,
    );

/// One radio under a group whose value is [group].
Widget _widget({
  int? group,
  ValueChanged<int?>? onChanged,
  StratumRadio<int>? radio,
}) => _inGroup(radio ?? _radio(), group: group, onChanged: onChanged);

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

/// Three radios holding 1, 2, and 3 under a group that keeps its own value
/// and records each change, with the radios holding [disabled] values
/// disabled, those holding [fenced] values under a disabled ancestor, and
/// those holding [lifted] values under the same ancestor, switched off.
class _Question extends StatefulWidget {
  const new({
    this.changes,
    this.initial,
    this.disabled = const {},
    this.fenced = const {},
    this.lifted = const {},
  });

  final List<int?>? changes;
  final int? initial;
  final Set<int> disabled;
  final Set<int> fenced;
  final Set<int> lifted;

  @override
  State<_Question> createState() => _QuestionState();
}

class _QuestionState extends State<_Question> {
  late int? _group = widget.initial;

  @override
  Widget build(BuildContext context) => _inGroup(
    Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final value in const [1, 2, 3])
          _fence(
            value,
            _radio(
              value: value,
              semanticLabel: 'Option $value',
              disabled: widget.disabled.contains(value),
            ),
          ),
      ],
    ),
    group: _group,
    onChanged: (value) {
      widget.changes?.add(value);
      setState(() => _group = value);
    },
  );

  Widget _fence(int value, Widget radio) =>
      widget.fenced.contains(value) || widget.lifted.contains(value)
      ? StratumDisabled(
          disabled: widget.fenced.contains(value),
          dims: false,
          child: radio,
        )
      : radio;
}

/// The value of the radio that holds the primary focus, null with none.
int? get _focusedValue => FocusManager.instance.primaryFocus?.context
    ?.findAncestorWidgetOfExactType<StratumRadio<int>>()
    ?.value;

/// The painted circle: the first square tight-sized box, whose child chain
/// holds the fill and the border.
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

/// The decorated boxes directly inside the drawn circle, outermost first.
Iterable<DecoratedBox> _decorations(WidgetTester tester) sync* {
  var node = tester.widget<ConstrainedBox>(_drawnBox).child;
  while (node is DecoratedBox) {
    yield node;
    node = node.child;
  }
}

/// The fill the circle paints, or null with none.
Color? _fill(WidgetTester tester) {
  for (final box in _decorations(tester)) {
    if (box.decoration case StyleDecoration(:final color?)) return color;
  }
  return null;
}

/// The border the circle paints, or null with none.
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

/// The knob of a LARGE radio.
Finder get _knob => find.byWidgetPredicate(
  (widget) =>
      widget is ConstrainedBox &&
      widget.constraints == const BoxConstraints.tightFor(width: 8, height: 8),
);

double _knobOpacity(WidgetTester tester) => _opacityAbove(tester, _knob);

/// The color of the knob.
Color? _knobColor(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: _knob, matching: find.byType(DecoratedBox)).first,
  );
  return (box.decoration as StyleDecoration).color;
}

/// The color of the ring the radio's tap surface paints, the last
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
  group('StratumRadio selection', () {
    testWidgets('a radio holding the group value reads selected and draws its '
        'knob', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(group: _value)));
      await tester.pumpAndSettle();

      expect(_knobOpacity(tester), 1);
      expect(
        _fill(tester),
        isSameColorAs(fakeTheme.color.button.primary.normal),
      );
      expect(
        _node(tester),
        matchesSemantics(
          label: _label,
          hasCheckedState: true,
          isChecked: true,
          isInMutuallyExclusiveGroup: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('a radio holding another value than the group reads not '
        'selected and draws no knob', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(group: 2)));
      await tester.pumpAndSettle();

      expect(_knobOpacity(tester), 0);
      expect(
        _fill(tester),
        isSameColorAs(fakeTheme.color.background.control.input),
      );
      handle.dispose();
    });

    testWidgets('a tap on an unselected radio calls the group onChanged with '
        'its value', (tester) async {
      final calls = <int?>[];
      await tester.pumpWidget(
        themedHost(_widget(group: 2, onChanged: calls.add)),
      );

      await tester.tap(_subject);

      expect(calls, [_value]);
    });

    testWidgets('a tap on the selected radio reports nothing', (tester) async {
      final calls = <int?>[];
      await tester.pumpWidget(
        themedHost(_widget(group: _value, onChanged: calls.add)),
      );

      await tester.tap(_subject);

      expect(calls, isEmpty);
    });

    testWidgets('a radio under no group fails a debug assertion naming the '
        'missing group', (tester) async {
      await tester.pumpWidget(themedHost(_radio()));

      expect(tester.takeException(), isAssertionNaming('RadioGroup<int>'));
    });

    testWidgets('a radio follows the group when its value changes', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(group: 2)));
      await tester.pumpAndSettle();
      expect(_knobOpacity(tester), 0);

      await tester.pumpWidget(themedHost(_widget(group: _value)));
      await tester.pumpAndSettle();

      expect(_knobOpacity(tester), 1);
    });
  });

  group('StratumRadio keyboard', () {
    testWidgets('Tab enters the group on the selected radio', (tester) async {
      await tester.pumpWidget(_keyboardHost(const _Question(initial: 2)));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(_focusedValue, 2);
    });

    testWidgets('Tab enters the group on the first enabled radio when none is '
        'selected', (tester) async {
      await tester.pumpWidget(_keyboardHost(const _Question(disabled: {1})));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(_focusedValue, 2);
    });

    testWidgets('Tab passes over the unselected radios', (tester) async {
      await tester.pumpWidget(_keyboardHost(const _Question(initial: 1)));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(_focusedValue, 1);
    });

    for (final (name, key, expected) in [
      ('ArrowRight', LogicalKeyboardKey.arrowRight, [2, 3, 1]),
      ('ArrowDown', LogicalKeyboardKey.arrowDown, [2, 3, 1]),
      ('ArrowLeft', LogicalKeyboardKey.arrowLeft, [3, 2, 1]),
      ('ArrowUp', LogicalKeyboardKey.arrowUp, [3, 2, 1]),
    ]) {
      testWidgets('$name moves the selection and the focus through the radios '
          'and wraps at the ends', (tester) async {
        final changes = <int?>[];
        await tester.pumpWidget(
          _keyboardHost(_Question(changes: changes, initial: 1)),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();

        for (var step = 0; step < expected.length; step++) {
          await tester.sendKeyEvent(key);
          await tester.pump();
          expect(_focusedValue, expected[step]);
        }

        expect(changes, expected);
      });
    }

    testWidgets('an arrow key skips a disabled radio', (tester) async {
      final changes = <int?>[];
      await tester.pumpWidget(
        _keyboardHost(
          _Question(changes: changes, initial: 1, disabled: const {2}),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();

      expect(_focusedValue, 3);
      expect(changes, [3]);
    });

    testWidgets('Space on the focused unselected radio selects it exactly '
        'once', (tester) async {
      final changes = <int?>[];
      await tester.pumpWidget(_keyboardHost(_Question(changes: changes)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(changes, [1]);
    });

    testWidgets('Space on the selected radio reports nothing', (tester) async {
      final changes = <int?>[];
      await tester.pumpWidget(
        _keyboardHost(_Question(changes: changes, initial: 2)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(changes, isEmpty);
    });

    testWidgets('a disabled radio takes no input and no Tab stop', (
      tester,
    ) async {
      final calls = <int?>[];
      await tester.pumpWidget(
        _keyboardHost(
          _widget(radio: _radio(disabled: true), onChanged: calls.add),
        ),
      );

      await tester.tap(_subject, warnIfMissed: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(calls, isEmpty);
      expect(_focusedValue, isNull);
    });

    testWidgets('Tab enters the group on the first enabled radio when the '
        'selected one is disabled', (tester) async {
      await tester.pumpWidget(
        _keyboardHost(const _Question(initial: 1, disabled: {1})),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(_focusedValue, 2);
    });

    testWidgets('an arrow key moves among the enabled radios when the selected '
        'one is disabled', (tester) async {
      final changes = <int?>[];
      await tester.pumpWidget(
        _keyboardHost(
          _Question(changes: changes, initial: 1, disabled: const {1}),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();

      expect(changes, [3, 2]);
      expect(_focusedValue, 2);
    });

    for (final (name, question) in <(String, _Question Function(bool))>[
      (
        'its own disabled flag',
        (off) => _Question(initial: 2, disabled: off ? const {2} : const {}),
      ),
      (
        'a disabled ancestor',
        (off) => _Question(
          initial: 2,
          fenced: off ? const {2} : const {},
          lifted: off ? const {} : const {2},
        ),
      ),
    ]) {
      testWidgets('a radio enabled again after $name takes Tab and the arrow '
          'keys', (tester) async {
        await tester.pumpWidget(_keyboardHost(question(true)));
        await tester.pumpWidget(_keyboardHost(question(false)));

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_focusedValue, 2);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pump();

        expect(_focusedValue, 2);
      });
    }

    testWidgets('an arrow key skips a radio under a disabled ancestor', (
      tester,
    ) async {
      final changes = <int?>[];
      await tester.pumpWidget(
        _keyboardHost(
          _Question(changes: changes, initial: 1, fenced: const {2}),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();

      expect(_focusedValue, 3);
      expect(changes, [3]);
    });
  });

  group('StratumRadio look', () {
    final color = fakeTheme.color;
    // (style, forced state, selected, size, fill, border color)
    final rows =
        <(StratumFieldStyle, FullWidgetState, bool, WidgetSize, Color, Color?)>[
          (
            StratumFieldStyle.outline,
            FullWidgetState.normal,
            false,
            WidgetSize.large,
            color.background.control.input,
            color.border.defaults.contrast,
          ),
          (
            StratumFieldStyle.outline,
            FullWidgetState.normal,
            true,
            WidgetSize.large,
            color.button.primary.normal,
            null,
          ),
          (
            StratumFieldStyle.outline,
            FullWidgetState.hovered,
            false,
            WidgetSize.medium,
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
            WidgetSize.small,
            Color.alphaBlend(color.state.hover, color.button.primary.normal),
            null,
          ),
          (
            StratumFieldStyle.outline,
            FullWidgetState.pressed,
            false,
            WidgetSize.large,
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
            WidgetSize.medium,
            Color.alphaBlend(color.state.press, color.button.primary.normal),
            null,
          ),
          (
            StratumFieldStyle.outline,
            FullWidgetState.pressed,
            true,
            WidgetSize.large,
            color.button.primary.normal,
            null,
          ),
          (
            StratumFieldStyle.shaded,
            FullWidgetState.normal,
            false,
            WidgetSize.large,
            color.background.defaults.surfaceStrong,
            color.border.control.shaded,
          ),
          (
            StratumFieldStyle.shaded,
            FullWidgetState.normal,
            true,
            WidgetSize.large,
            color.button.filled.normal,
            null,
          ),
          (
            StratumFieldStyle.shaded,
            FullWidgetState.hovered,
            true,
            WidgetSize.large,
            Color.alphaBlend(
              color.state.hoverReverse,
              color.button.filled.normal,
            ),
            null,
          ),
          (
            StratumFieldStyle.shaded,
            FullWidgetState.hovered,
            false,
            WidgetSize.large,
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
            WidgetSize.large,
            Color.alphaBlend(
              color.state.pressReverse,
              color.button.filled.normal,
            ),
            null,
          ),
          (
            StratumFieldStyle.shaded,
            FullWidgetState.pressed,
            false,
            WidgetSize.large,
            Color.alphaBlend(
              color.state.pressLight,
              color.background.defaults.surfaceStrong,
            ),
            color.border.control.shaded,
          ),
        ];
    for (final (style, state, selected, size, fill, border) in rows) {
      testWidgets('the ${style.name} ${state.name} ${size.name} radio '
          '${selected ? 'selected' : 'unselected'} draws its fill and border', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              group: selected ? _value : null,
              radio: _radio(style: style, state: state, size: size),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(_fill(tester), isSameColorAs(fill));
        expect(
          _border(tester)?.color,
          border == null ? isNull : isSameColorAs(border),
        );
        expect(_border(tester)?.width, border == null ? isNull : 1);
      });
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
      for (final selected in [false, true]) {
        testWidgets(
          'a negative feedbackState draws the negative ${style.name} look on '
          'a ${selected ? 'selected' : 'unselected'} radio',
          (tester) async {
            await tester.pumpWidget(
              themedHost(
                _widget(
                  group: selected ? _value : null,
                  radio: _radio(
                    style: style,
                    feedbackState: FeedbackState.negative,
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();

            if (selected) {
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
        themedHost(
          _widget(radio: _radio(feedbackState: FeedbackState.warning)),
        ),
      );
      await tester.pumpAndSettle();

      expect(_fill(tester), isSameColorAs(color.background.control.input));
      expect(
        _border(tester)!.color,
        isSameColorAs(color.border.defaults.contrast),
      );
    });

    testWidgets('a custom size between two steps draws that circle with the '
        'knob of the lower step', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(group: _value, radio: _radio(size: null, customSize: 18)),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.getSize(_drawnBox), const Size.square(18));
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ConstrainedBox &&
              widget.constraints ==
                  const BoxConstraints.tightFor(width: 6, height: 6),
        ),
        findsOneWidget,
      );
    });

    for (final (size, side, knob) in [
      (WidgetSize.large, 20.0, 8.0),
      (WidgetSize.medium, 16.0, 6.0),
      (WidgetSize.small, 12.0, 4.0),
    ]) {
      testWidgets('the ${size.name} size draws a $side px circle and a $knob '
          'px knob', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              group: _value,
              radio: _radio(size: size),
            ),
          ),
        );

        expect(tester.getSize(_drawnBox), Size.square(side));
        expect(
          tester.getSize(
            find.descendant(
              of: _subject,
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is ConstrainedBox &&
                    widget.constraints ==
                        BoxConstraints.tightFor(width: knob, height: knob),
              ),
            ),
          ),
          Size.square(knob),
        );
      });
    }

    testWidgets('metrics replace the side and the knob of the step', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            group: _value,
            radio: _radio(
              metrics: const StratumRadioMetrics(side: 30, knob: 14),
            ),
          ),
        ),
      );

      expect(tester.getSize(_drawnBox), const Size.square(30));
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is ConstrainedBox &&
              widget.constraints ==
                  const BoxConstraints.tightFor(width: 14, height: 14),
        ),
        findsOneWidget,
      );
    });

    testWidgets("the circle takes the theme's full radius", (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      final radius = StratumTheme.of(tester.element(_subject)).radius;

      final box = _decorations(tester)
          .map((box) => box.decoration)
          .whereType<StyleDecoration>()
          .first;

      expect(box.borderRadius, BorderRadius.circular(radius.full));
    });
  });

  group('StratumRadio knob', () {
    final dark = defaultThemeSet.dark!;
    final color = dark.color;
    for (final (style, face, onColor) in [
      (StratumFieldStyle.outline, FeedbackState.negative, true),
      (StratumFieldStyle.outline, null, true),
      (StratumFieldStyle.shaded, FeedbackState.negative, true),
      (StratumFieldStyle.shaded, null, false),
    ]) {
      testWidgets('the ${style.name} knob under ${face?.name ?? 'no'} feedback '
          'paints its ${onColor ? 'on-color' : 'inverse'} color', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              group: _value,
              radio: _radio(style: style, feedbackState: face),
            ),
            theme: dark,
          ),
        );
        await tester.pumpAndSettle();

        expect(
          _knobColor(tester),
          onColor
              ? color.icon.defaults.primaryOnColor
              : color.icon.defaults.primaryInverse,
        );
      });
    }

    testWidgets('a disabled knob paints its inverse color', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _widget(group: _value, radio: _radio(disabled: true)),
          theme: dark,
        ),
      );
      await tester.pumpAndSettle();

      expect(_knobColor(tester), color.icon.defaults.primaryInverse);
    });
  });

  group('StratumRadio disabled look', () {
    testWidgets('a disabled radio draws its own disabled look and no dimming '
        'of its own', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(radio: _radio(disabled: true))),
      );
      await tester.pumpAndSettle();

      expect(_boxOpacity(tester), 0.7);
      for (final dimming in tester.widgetList<AnimatedOpacity>(
        find.descendant(of: _subject, matching: find.byType(AnimatedOpacity)),
      )) {
        expect(dimming.opacity, 1);
      }
    });

    for (final (style, selected, opacity) in [
      (StratumFieldStyle.outline, true, 0.2),
      (StratumFieldStyle.outline, false, 0.7),
      (StratumFieldStyle.shaded, true, 0.2),
      (StratumFieldStyle.shaded, false, 0.5),
    ]) {
      testWidgets('the disabled ${style.name} radio '
          '${selected ? 'selected' : 'unselected'} draws at $opacity '
          'opacity', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              group: selected ? _value : null,
              radio: _radio(style: style, disabled: true),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(_boxOpacity(tester), opacity);
      });
    }

    testWidgets('a disabled outline radio unselected draws no fill and the '
        'contrast border', (tester) async {
      await tester.pumpWidget(
        themedHost(_widget(radio: _radio(disabled: true))),
      );
      await tester.pumpAndSettle();

      expect(_fill(tester), isNull);
      expect(
        _border(tester)!.color,
        isSameColorAs(fakeTheme.color.border.defaults.contrast),
      );
    });

    testWidgets('a disabled radio selected draws the inverse fill', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_widget(group: _value, radio: _radio(disabled: true))),
      );
      await tester.pumpAndSettle();

      expect(
        _fill(tester),
        isSameColorAs(fakeTheme.color.background.defaults.normalInverse),
      );
    });

    testWidgets('a radio under a disabled ancestor that does not fade draws '
        'the disabled look and takes no input', (tester) async {
      final calls = <int?>[];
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
      testWidgets('a radio with disabled $disabled under a fading ancestor '
          'draws the normal look under the ancestor fade', (tester) async {
        await tester.pumpWidget(
          themedHost(
            StratumDisabled(
              disabled: true,
              child: _widget(radio: _radio(disabled: disabled)),
            ),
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

  group('StratumRadio look precedence', () {
    final color = fakeTheme.color;
    final negativeFill = Color.alphaBlend(
      color.background.subtle.negative,
      color.background.control.input,
    );

    for (final state in [FullWidgetState.hovered, FullWidgetState.pressed]) {
      testWidgets('a negative radio forced ${state.name} keeps the negative '
          'look', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              radio: _radio(
                state: state,
                feedbackState: FeedbackState.negative,
              ),
            ),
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

    testWidgets('a disabled negative radio draws the disabled look', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _widget(
            radio: _radio(
              disabled: true,
              feedbackState: FeedbackState.negative,
            ),
          ),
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

  group('StratumRadio target', () {
    for (final (platform, minimum) in [
      (TargetPlatform.iOS, 44.0),
      (TargetPlatform.android, 48.0),
      (TargetPlatform.macOS, 24.0),
    ]) {
      testWidgets(
        'the hit area grows to the platform minimum on ${platform.name} '
        'around an unchanged circle',
        (tester) async {
          await _withTargetPlatform(platform, () async {
            final calls = <int?>[];
            await tester.pumpWidget(
              themedHost(
                _widget(
                  radio: _radio(size: WidgetSize.small),
                  onChanged: calls.add,
                ),
              ),
            );
            final center = tester.getCenter(_subject);

            expect(tester.getSize(_subject), Size.square(minimum));
            expect(tester.getSize(_drawnBox), const Size.square(12));
            await tester.tapAt(center + Offset(minimum / 2 - 1, 0));
            expect(calls, [_value]);
            await tester.tapAt(center + Offset(minimum / 2 + 2, 0));
            expect(calls, [_value]);
          });
        },
      );
    }
  });

  group('StratumRadio semantics', () {
    for (final (group, checked) in [(_value, true), (2, false)]) {
      testWidgets(
        'screen reader: a radio ${checked ? 'selected' : 'unselected'}'
        ' reads one labeled node in a mutually exclusive group',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(themedHost(_widget(group: group)));

          expect(find.bySemanticsLabel(_label), findsOneWidget);
          expect(
            _node(tester),
            matchesSemantics(
              label: _label,
              hasCheckedState: true,
              isChecked: checked,
              isInMutuallyExclusiveGroup: true,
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

    testWidgets('screen reader: a disabled radio reads one labeled node that '
        'is not enabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_widget(radio: _radio(disabled: true))),
      );

      expect(find.bySemanticsLabel(_label), findsOneWidget);
      expect(
        _node(tester),
        matchesSemantics(
          label: _label,
          hasCheckedState: true,
          isInMutuallyExclusiveGroup: true,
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
          () => _radio(semanticLabel: label),
          throwsAssertionNaming('semanticLabel'),
        );
      });
    }
  });

  group('StratumRadio accessibility gate', () {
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
      'keyboard and focus: Tab reaches the radio and shows the ring',
      (tester) async {
        await tester.pumpWidget(_keyboardHost(_widget()));
        final idle = _ringColor(tester);

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();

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
        'reduced motion: with $source reduced motion one frame after the group '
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
          Widget host(int? group) => MediaQuery(
            data: MediaQueryData(disableAnimations: app),
            child: themedHost(_widget(group: group)),
          );
          await tester.pumpWidget(host(2));
          await tester.pumpAndSettle();

          await tester.pumpWidget(host(_value));
          await tester.pump();

          final end = fakeTheme.color.button.primary.normal;
          expect(
            _fill(tester),
            reduced ? isSameColorAs(end) : isNot(isSameColorAs(end)),
          );
          expect(_knobOpacity(tester), reduced ? 1 : lessThan(1));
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
      Widget host(int? group) =>
          themedHost(_widget(group: group), theme: theme);
      await tester.pumpWidget(host(2));
      await tester.pumpAndSettle();
      final start = _fill(tester)!;
      final end = theme.color.button.primary.normal;

      await tester.pumpWidget(host(_value));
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

    testWidgets('text scale: twice the text size at a custom size shows no '
        'overflow', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(_widget(radio: _radio(size: null, customSize: 32))),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(tester.getSize(_drawnBox), const Size.square(32));
    });

    testWidgets('mouse cursor: the circle shows the cursor a plain tap surface '
        'shows, a disabled or read-only one the forbidden cursor', (
      tester,
    ) async {
      final plain = await plainInkWellCursor(tester, themedHost);
      for (final (widget, cursor) in [
        (_widget(radio: _radio()), plain),
        (_widget(radio: _radio(disabled: true)), SystemMouseCursors.forbidden),
        (
          StratumRadioGroup<int>(
            groupValue: _value,
            onChanged: null,
            groupLabel: _label,
            children: [_radio()],
          ),
          SystemMouseCursors.forbidden,
        ),
      ]) {
        await tester.pumpWidget(themedHost(withCursorSentinel(widget)));
        expect(
          await cursorAt(tester, tester.getCenter(_drawnBox.first)),
          cursor,
        );
      }
    });

    testWidgets('custom style: one set field shows and the others keep the '
        'theme default', (tester) async {
      Future<void> pump({
        int? group,
        StratumRadioCustomStyle? custom,
        bool disabled = false,
        FullWidgetState state = FullWidgetState.normal,
        FeedbackState? feedbackState,
      }) async {
        await tester.pumpWidget(
          themedHost(
            _widget(
              group: group,
              radio: _radio(
                customStyle: custom,
                disabled: disabled,
                state: state,
                feedbackState: feedbackState,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await pump();
      final themeFill = _fill(tester)!;
      final themeBorder = _border(tester)!.color;

      await pump(
        custom: const StratumRadioCustomStyle(background: Color(0xFF123456)),
      );
      expect(_fill(tester), isSameColorAs(const Color(0xFF123456)));
      expect(_border(tester)!.color, isSameColorAs(themeBorder));

      await pump(
        custom: const StratumRadioCustomStyle(borderColor: Color(0xFF654321)),
      );
      expect(_border(tester)!.color, isSameColorAs(const Color(0xFF654321)));
      expect(_fill(tester), isSameColorAs(themeFill));

      await pump(
        group: _value,
        custom: const StratumRadioCustomStyle(borderColor: Color(0xFF654321)),
      );
      expect(_border(tester)!.color, isSameColorAs(const Color(0xFF654321)));

      await pump(group: _value);
      final themeKnob = _knobColor(tester);
      await pump(
        group: _value,
        custom: const StratumRadioCustomStyle(knobColor: Color(0xFF00AA00)),
      );
      expect(_knobColor(tester), isSameColorAs(const Color(0xFF00AA00)));
      expect(_knobColor(tester), isNot(isSameColorAs(themeKnob!)));

      const background = Color(0xFF123456);
      const custom = StratumRadioCustomStyle(background: background);
      for (final group in [_value, null]) {
        await pump(group: group, disabled: true, custom: custom);
        expect(_fill(tester), isSameColorAs(background));
        await pump(
          group: group,
          feedbackState: FeedbackState.negative,
          custom: custom,
        );
        expect(_fill(tester), isSameColorAs(background));
      }

      final state = fakeTheme.color.state;
      for (final (group, forced, tint) in [
        (null, FullWidgetState.hovered, state.hoverLight),
        (null, FullWidgetState.pressed, state.pressLight),
        (_value, FullWidgetState.hovered, state.hover),
      ]) {
        await pump(group: group, state: forced, custom: custom);
        expect(
          _fill(tester),
          isSameColorAs(Color.alphaBlend(tint, background)),
        );
      }

      await tester.pumpWidget(
        themedHost(
          _widget(
            group: _value,
            radio: _radio(
              size: WidgetSize.medium,
              state: FullWidgetState.pressed,
              customStyle: custom,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _fill(tester),
        isSameColorAs(Color.alphaBlend(state.press, background)),
      );

      await pump(
        feedbackState: FeedbackState.negative,
        custom: const StratumRadioCustomStyle(borderColor: Color(0xFF654321)),
      );
      expect(_border(tester)!.color, isSameColorAs(const Color(0xFF654321)));
      expect(_border(tester)!.width, fakeTheme.border.lg);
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

    testWidgets('screen reader: the focused radio reads focused', (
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
          hasCheckedState: true,
          isInMutuallyExclusiveGroup: true,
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

    testWidgets('color-only meaning: selected shows the knob under high '
        'contrast', (tester) async {
      await tester.pumpWidget(_highContrastHost(_widget(group: _value)));
      await tester.pumpAndSettle();

      expect(_knobOpacity(tester), 1);
    });

    testWidgets('color-only meaning: the negative state draws a thicker border '
        'under high contrast', (tester) async {
      await tester.pumpWidget(_highContrastHost(_widget()));
      await tester.pumpAndSettle();
      final normal = _border(tester)!.width;

      await tester.pumpWidget(
        _highContrastHost(
          _widget(radio: _radio(feedbackState: FeedbackState.negative)),
        ),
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
          _pageHost(_widget(group: _value), theme: _themeOf(mode)),
        );
        await tester.pumpAndSettle();
        return _fill(tester);
      }

      final light = (await fill(ThemeMode.light))!;

      expect(await fill(ThemeMode.dark), isNot(isSameColorAs(light)));
    });
  });

  group('StratumRadio layout', () {
    testWidgets('keeps its box under a parent that stretches it', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_widget(group: _value)));
      final box = tester.getSize(_drawnBox);

      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 300,
            child: ColumnLayout(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [_widget(group: _value)],
            ),
          ),
        ),
      );

      expect(tester.getSize(_drawnBox), box);
      expect(box.width, lessThan(300));
    });
  });
}
