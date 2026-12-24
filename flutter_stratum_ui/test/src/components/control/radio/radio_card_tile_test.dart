import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/radio/stratum_radio_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio_card.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio_group.dart';
import 'package:flutter_stratum_ui/src/components/control/radio/radio_tile.dart';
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
const _error = 'Pick one plan';
const _warningGlyph = '⚠';
const ValueKey<String> _iconKey = ValueKey('icon');

/// The value the subject of [_widget] holds, so a group value of this selects
/// it.
const _value = 1;

/// A group value the subject of [_widget] does not hold.
const _other = 2;

/// The Figma side of a tile, which it never draws below.
const double _tileSide = 96;

/// The inset of the tile's badge from its top and end edges.
const double _badgeInset = 6;

/// The width of a border drawn when a card or tile is selected.
const double _selectedWidth = 2;

/// The space Figma draws between a card's label and helper.
const double _helperGap = 2;

enum _Kind { card, tile }

void _noop(int? value) {}

Widget _widget(
  _Kind kind, {
  Key? key,
  int value = _value,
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
  StratumRadioCustomStyle? customStyle,
}) => switch (kind) {
  _Kind.card => StratumRadioCard<int>(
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
    customStyle: customStyle,
  ),
  _Kind.tile => StratumRadioTile<int>(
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
    customStyle: customStyle,
  ),
};

/// [child] under a group holding [group], which reports each pick to
/// [onChanged].
Widget _inGroup(
  Widget child, {
  int? group = _other,
  ValueChanged<int?>? onChanged,
}) => RadioGroup<int>(
  groupValue: group,
  onChanged: onChanged ?? _noop,
  child: child,
);

bool _isSubject(Widget widget) =>
    widget is StratumRadioCard<int> || widget is StratumRadioTile<int>;

int _valueOf(Widget subject) => switch (subject) {
  StratumRadioCard<int>(:final value) => value,
  StratumRadioTile<int>(:final value) => value,
  _ => throw ArgumentError.value(subject, 'subject', 'is not a card or tile'),
};

Finder get _subject => find.byWidgetPredicate(_isSubject).first;

Finder get _radio => find.byType(StratumRadio<int>).first;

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

/// The painted circle of the nested radio: the one square tight-sized box.
Finder get _drawnBox => find
    .descendant(
      of: _radio,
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
/// radio stays in the tree.
double _badgeOpacity(WidgetTester tester) => tester
    .widget<AnimatedOpacity>(
      find.ancestor(of: _radio, matching: find.byType(AnimatedOpacity)).first,
    )
    .opacity;

/// The knob of the nested MEDIUM radio.
Finder get _knob => find.descendant(
  of: _radio,
  matching: find.byWidgetPredicate(
    (widget) =>
        widget is ConstrainedBox &&
        widget.constraints ==
            BoxConstraints.tightFor(
              width: StratumRadioMetrics.of(WidgetSize.medium).knob,
              height: StratumRadioMetrics.of(WidgetSize.medium).knob,
            ),
  ),
);

double _knobOpacity(WidgetTester tester) => _opacityAbove(tester, _knob);

/// The color of the knob.
Color? _knobColor(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: _knob, matching: find.byType(DecoratedBox)).first,
  );
  return (box.decoration as StyleDecoration).color;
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

double? _labelSize(WidgetTester tester) =>
    tester.widget<Text>(find.text(_label)).style?.fontSize;

/// The size the body text recipe [recipe] resolves to under the app's theme.
double? _bodySize(WidgetTester tester, StratumTextStyle recipe) =>
    recipe.build(tester.element(find.text(_label))).fontSize;

/// The value of the card or tile that holds the primary focus, null with none.
int? get _focusedValue {
  Widget? found;
  FocusManager.instance.primaryFocus?.context?.visitAncestorElements((element) {
    if (_isSubject(element.widget)) {
      found = element.widget;
      return false;
    }
    return true;
  });
  final subject = found;
  return subject == null ? null : _valueOf(subject);
}

Future<TestGesture> _mouseAt(WidgetTester tester, Offset at) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(at);
  return gesture;
}

SemanticsNode _node(WidgetTester tester) =>
    tester.getSemantics(find.bySemanticsLabel(_label));

/// A card, a tile, and a card holding 1, 2, and 3 under one group that keeps
/// its own value and records each change, with the subjects holding
/// [disabled] values disabled.
class _Question extends StatefulWidget {
  const new({this.changes, this.initial, this.disabled = const {}});

  final List<int?>? changes;
  final int? initial;
  final Set<int> disabled;

  @override
  State<_Question> createState() => _QuestionState();
}

class _QuestionState extends State<_Question> {
  late int? _group = widget.initial;

  @override
  Widget build(BuildContext context) => _inGroup(
    Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (value, kind) in [
          (1, _Kind.card),
          (2, _Kind.tile),
          (3, _Kind.card),
        ])
          _widget(
            kind,
            value: value,
            label: 'Option $value',
            disabled: widget.disabled.contains(value),
          ),
      ],
    ),
    group: _group,
    onChanged: (value) {
      widget.changes?.add(value);
      setState(() => _group = value);
    },
  );
}

void main() {
  for (final kind in _Kind.values) {
    final name = kind == _Kind.card ? 'StratumRadioCard' : 'StratumRadioTile';

    Widget widget({
      Key? key,
      int value = _value,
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
      StratumRadioCustomStyle? customStyle,
      bool selected = false,
      ValueChanged<int?>? onChanged,
    }) => _inGroup(
      _widget(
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
        customStyle: customStyle,
      ),
      group: selected ? _value : _other,
      onChanged: onChanged,
    );

    group('$name group', () {
      testWidgets('a $name outside a group fails a debug assertion naming '
          'the group', (tester) async {
        await tester.pumpWidget(themedHost(_widget(kind)));

        expect(
          tester.takeException(),
          isA<AssertionError>().having(
            (error) => error.message,
            'message',
            contains('RadioGroup<int>'),
          ),
        );
      });

      testWidgets('an empty label fails a debug assertion naming it', (
        tester,
      ) async {
        expect(() => _widget(kind, label: ''), throwsAssertionNaming('label'));
      });
    });

    group('$name target', () {
      testWidgets('a tap on the label of an unselected $name reports its '
          'value to the group once', (tester) async {
        final calls = <int?>[];
        await tester.pumpWidget(themedHost(widget(onChanged: calls.add)));

        await tester.tap(_labelText);

        expect(calls, [_value]);
      });

      testWidgets('a tap on the selected $name reports nothing', (
        tester,
      ) async {
        final calls = <int?>[];
        await tester.pumpWidget(
          themedHost(widget(selected: true, onChanged: calls.add)),
        );

        await tester.tap(_labelText);

        expect(calls, isEmpty);
      });

      testWidgets('a tap on the icon, the radio, and the empty part of the '
          'surface each activates the whole $name once', (tester) async {
        final calls = <int?>[];
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: 320,
              child: widget(icon: _star, onChanged: calls.add),
            ),
          ),
        );

        await tester.tap(find.byKey(_iconKey));
        await tester.tap(_drawnBox, warnIfMissed: false);
        final rect = _surfaceRect(tester);
        await tester.tapAt(rect.bottomRight - const Offset(4, 4));

        expect(calls, [_value, _value, _value]);
      });

      testWidgets('the radio draws no tap surface of its own, so the $name '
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

      for (final (style, selected, token)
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
        testWidgets(
          'a ${style.name} $name ${selected ? 'selected' : 'unselected'} '
          'draws its icon in its Figma token',
          (tester) async {
            await tester.pumpWidget(
              themedHost(widget(icon: _star, style: style, selected: selected)),
            );
            await tester.pumpAndSettle();

            expect(_iconColor(tester), isSameColorAs(token(fakeTheme.color)));
          },
        );
      }
    });

    group('$name look', () {
      for (final (style, selected, face, fill, border, width)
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
        testWidgets(
          'a ${style.name} $name ${selected ? 'selected' : 'unselected'} in '
          'the ${face.name} state draws its Figma fill and border',
          (tester) async {
            await tester.pumpWidget(
              themedHost(widget(style: style, selected: selected, state: face)),
            );
            await tester.pumpAndSettle();

            expect(_fill(tester), isSameColorAs(fill(fakeTheme.color)));
            expect(
              _border(tester)!.color,
              isSameColorAs(border(fakeTheme.color)),
            );
            expect(_border(tester)!.width, width(fakeTheme));
          },
        );
      }

      for (final selected in [true, false]) {
        final negative = kind == _Kind.tile || selected;
        testWidgets('a negative $name ${selected ? 'selected' : 'unselected'} '
            'draws the ${negative ? 'negative' : 'plain'} border', (
          tester,
        ) async {
          await tester.pumpWidget(
            themedHost(
              widget(selected: selected, feedbackState: FeedbackState.negative),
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

      testWidgets('a negative $name draws its radio in the negative look', (
        tester,
      ) async {
        await tester.pumpWidget(
          themedHost(
            widget(selected: true, feedbackState: FeedbackState.negative),
          ),
        );
        await tester.pumpAndSettle();

        final radio = tester.widget<StratumRadio<int>>(_radio);
        expect(radio.feedbackState, FeedbackState.negative);
      });
    });

    group('$name layout', () {
      if (kind == _Kind.card) {
        testWidgets('the helper sits 2 px under the label at every size', (
          tester,
        ) async {
          for (final size in [
            WidgetSize.large,
            WidgetSize.medium,
            WidgetSize.small,
          ]) {
            await tester.pumpWidget(
              themedHost(widget(size: size, helperText: _helper)),
            );

            expect(
              tester.getRect(find.text(_helper)).top -
                  tester.getRect(_labelText).bottom,
              moreOrLessEquals(_helperGap, epsilon: 0.01),
            );
          }
        });
      }

      testWidgets('the radio keeps its medium circle at every size', (
        tester,
      ) async {
        for (final size in [
          WidgetSize.small,
          WidgetSize.medium,
          WidgetSize.large,
        ]) {
          await tester.pumpWidget(
            themedHost(widget(size: size, selected: true)),
          );
          await tester.pumpAndSettle();

          expect(tester.getSize(_drawnBox), const Size.square(16));
        }
      });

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
          'outline look', (tester) async {
        await tester.pumpWidget(themedHost(widget()));

        expect(
          _fill(tester),
          isSameColorAs(fakeTheme.color.background.control.input),
        );
      });

      testWidgets('a $name that leaves style unset takes the nearest '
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

        await tester.pumpWidget(host(widget(style: StratumFieldStyle.outline)));
        await tester.pumpAndSettle();
        expect(
          _fill(tester),
          isSameColorAs(fakeTheme.color.background.control.input),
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

      testWidgets('the label draws the semi-bold body text', (tester) async {
        await tester.pumpWidget(themedHost(widget(size: WidgetSize.medium)));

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
      for (final selected in [true, false]) {
        testWidgets('screen reader: a $name ${selected ? '' : 'un'}selected '
            'reads its label as one node, selected or not in a mutually '
            'exclusive group, not as a button', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(themedHost(widget(selected: selected)));
          await tester.pumpAndSettle();

          expect(find.bySemanticsLabel(_label), findsOneWidget);
          expect(
            _node(tester),
            matchesSemantics(
              label: _label,
              hasCheckedState: true,
              isChecked: selected,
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
      }

      testWidgets('screen reader: a disabled $name reads one labeled node '
          'that is not enabled', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(widget(disabled: true)));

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
    });

    group('$name keyboard', () {
      for (final (keyName, key) in [
        ('Enter', LogicalKeyboardKey.enter),
        ('Space', LogicalKeyboardKey.space),
      ]) {
        testWidgets('$keyName on the focused unselected $name reports its '
            'value exactly once', (tester) async {
          final calls = <int?>[];
          await tester.pumpWidget(_keyboardHost(widget(onChanged: calls.add)));
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();

          await tester.sendKeyEvent(key);
          await tester.pump();

          expect(calls, [_value]);
        });
      }

      testWidgets('a disabled $name takes no input and no Tab stop', (
        tester,
      ) async {
        final calls = <int?>[];
        await tester.pumpWidget(
          _keyboardHost(widget(disabled: true, onChanged: calls.add)),
        );

        await tester.tap(_labelText, warnIfMissed: false);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();

        expect(calls, isEmpty);
        expect(_focusedValue, isNull);
      });
    });

    group('$name disabled look', () {
      testWidgets('a disabled $name dims its label, helper, and icon each by '
          'its own share, and an enabled one dims none', (tester) async {
        Widget build({bool disabled = false}) => themedHost(
          widget(
            icon: _star,
            helperText: kind == _Kind.card ? _helper : null,
            disabled: disabled,
          ),
        );
        await tester.pumpWidget(build());
        expect(_opacityAbove(tester, _labelText), 1);
        expect(_opacityAbove(tester, find.byKey(_iconKey)), 1);

        await tester.pumpWidget(build(disabled: true));
        expect(_opacityAbove(tester, _labelText), 0.5);
        expect(_opacityAbove(tester, find.byKey(_iconKey)), 0.5);
        if (kind == _Kind.card) {
          expect(_opacityAbove(tester, find.text(_helper)), 0.7);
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
        testWidgets('a disabled ${style.name} $name selected draws the '
            'unselected border and icon', (tester) async {
          await tester.pumpWidget(
            themedHost(
              widget(icon: _star, style: style, selected: true, disabled: true),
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
    });

    group('$name under a fading ancestor', () {
      testWidgets('a $name under a disabled ancestor that fades the subtree '
          'dims no part of its own', (tester) async {
        await tester.pumpWidget(
          themedHost(
            StratumDisabled(
              disabled: true,
              child: widget(icon: _star, selected: true),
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
          'selection changes the end look '
          '${reduced ? 'shows' : 'is still fading in'}',
          (tester) async {
            if (platform) {
              tester.platformDispatcher.accessibilityFeaturesTestValue =
                  const FakeAccessibilityFeatures(reduceMotion: true);
              addTearDown(
                tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
              );
            }
            Widget host({required bool selected}) => MediaQuery(
              data: MediaQueryData(disableAnimations: app),
              child: themedHost(widget(selected: selected)),
            );
            await tester.pumpWidget(host(selected: false));
            await tester.pumpAndSettle();

            await tester.pumpWidget(host(selected: true));
            await tester.pump();

            final end = fakeTheme.color.button.primary.normal;
            expect(
              _border(tester)!.color,
              reduced ? isSameColorAs(end) : isNot(isSameColorAs(end)),
            );
            expect(_knobOpacity(tester), reduced ? 1 : lessThan(1));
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
        Widget build({bool disabled = false, bool readOnly = false}) {
          final helperText = kind == _Kind.card ? _helper : null;
          if (!readOnly) {
            return widget(
              icon: _star,
              helperText: helperText,
              disabled: disabled,
            );
          }
          return StratumRadioGroup<int>(
            groupValue: _other,
            onChanged: null,
            groupLabel: 'Shipping plan',
            children: [_widget(kind, icon: _star, helperText: helperText)],
          );
        }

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

      testWidgets('color-only meaning: a selected $name shows its knob and '
          'thicker border, and the error its glyph and line, under high '
          'contrast', (tester) async {
        await tester.pumpWidget(
          _highContrastHost(
            widget(
              selected: true,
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
        expect(_knobOpacity(tester), 1);
        expect(_border(tester)!.width, _selectedWidth);
      });

      testWidgets('pointer and drag: a tap and Space run the same action', (
        tester,
      ) async {
        final calls = <int?>[];
        await tester.pumpWidget(_keyboardHost(widget(onChanged: calls.add)));

        await tester.tap(_labelText);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pump();

        expect(calls, [_value, _value]);
      });

      testWidgets('theme look: the border differs between the light and dark '
          'themes', (tester) async {
        Future<Color> border(ThemeMode mode) async {
          await tester.pumpWidget(
            _pageHost(widget(selected: true), theme: _themeOf(mode)),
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
        const knob = Color(0xFFFF00FF);
        await tester.pumpWidget(
          themedHost(
            widget(
              selected: true,
              customStyle: const StratumRadioCustomStyle(knobColor: knob),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(_knobColor(tester), isSameColorAs(knob));
        expect(
          _border(tester)!.color,
          isSameColorAs(fakeTheme.color.button.primary.normal),
        );
      });
    });
  }

  group('StratumRadioCard lines', () {
    Widget card({String? helperText, String? errorText, bool split = false}) =>
        themedHost(
          _inGroup(
            _widget(
              _Kind.card,
              helperText: helperText,
              errorText: errorText,
              showSplit: split,
              onContentPressed: split ? () {} : null,
              icon: _star,
            ),
          ),
        );

    testWidgets('a null helperText and errorText show no line and no warning '
        'glyph', (tester) async {
      await tester.pumpWidget(card());

      expect(find.text(_helper), findsNothing);
      expect(find.text(_warningGlyph), findsNothing);
    });

    testWidgets('the helper then the error show under the label, the error '
        'with a warning glyph and a hint to a screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(card(helperText: _helper, errorText: _error));

      expect(find.text(_warningGlyph), findsOneWidget);
      expect(
        tester.getRect(find.text(_helper)).top,
        greaterThanOrEqualTo(tester.getRect(_labelText).bottom),
      );
      expect(
        tester.getRect(find.text(_error)).top,
        greaterThanOrEqualTo(tester.getRect(find.text(_helper)).bottom),
      );
      expect(
        _node(tester),
        matchesSemantics(
          label: _label,
          hint: '$_helper\n$_error',
          hasCheckedState: true,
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

    testWidgets('an error line draws the radio in the negative look', (
      tester,
    ) async {
      await tester.pumpWidget(card(errorText: _error));

      expect(
        tester.widget<StratumRadio<int>>(_radio).feedbackState,
        FeedbackState.negative,
      );
    });

    testWidgets('a negative feedbackState with no errorText shows no error '
        'line', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _inGroup(_widget(_Kind.card, feedbackState: FeedbackState.negative)),
        ),
      );

      expect(find.text(_warningGlyph), findsNothing);
    });

    testWidgets('showSplit is off by default and draws a vertical divider '
        'between the text and the radio when on', (tester) async {
      await tester.pumpWidget(card());
      expect(find.byType(StratumDivider), findsNothing);

      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 320,
            child: _inGroup(
              _widget(_Kind.card, showSplit: true, onContentPressed: () {}),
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
      expect(divider.right, lessThanOrEqualTo(tester.getRect(_radio).left));
    });

    for (final (prop, build) in <(String, void Function())>[
      ('helperText', () => _widget(_Kind.card, helperText: '')),
      ('errorText', () => _widget(_Kind.card, errorText: '')),
    ]) {
      testWidgets('an empty $prop fails a debug assertion naming it', (
        tester,
      ) async {
        expect(build, throwsAssertionNaming(prop));
      });
    }

    for (final direction in TextDirection.values) {
      testWidgets('under ${direction.name} the icon leads, the text follows, '
          'and the radio sits at the end', (tester) async {
        await tester.pumpWidget(
          themedHost(
            SizedBox(
              width: 320,
              child: _inGroup(_widget(_Kind.card, icon: _star)),
            ),
            textDirection: direction,
          ),
        );

        final icon = tester.getCenter(find.byKey(_iconKey)).dx;
        final text = tester.getCenter(_labelText).dx;
        final radio = tester.getCenter(_radio).dx;
        final ltr = direction == TextDirection.ltr;
        expect(icon < text && text < radio, ltr);
        expect(icon > text && text > radio, !ltr);
      });
    }

    testWidgets('a label that wraps keeps the radio on its first line', (
      tester,
    ) async {
      const long = 'Business plan for growing teams';
      Widget host(double width) => themedHost(
        SizedBox(
          width: width,
          child: _inGroup(
            _widget(_Kind.card, label: long, helperText: _helper),
          ),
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

  testWidgets('the tile badge fade keeps the theme curve and never falls back '
      'to a linear one', (tester) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: themedHost(_inGroup(_widget(_Kind.tile))),
      ),
    );

    final fade = tester.widget<AnimatedOpacity>(
      find
          .descendant(
            of: find.descendant(
              of: find.byType(StratumRadioTile<int>),
              matching: find.byType(PositionedDirectional),
            ),
            matching: find.byType(AnimatedOpacity),
          )
          .first,
    );

    expect(fade.curve, isNot(Curves.linear));
  });

  group('StratumRadioTile lines', () {
    Widget tile({
      int value = _value,
      bool selected = false,
      FeedbackState? feedbackState,
      Widget? icon,
      String label = _label,
      TextDirection direction = TextDirection.ltr,
    }) => themedHost(
      SizedBox(
        width: 160,
        child: _inGroup(
          _widget(
            _Kind.tile,
            value: value,
            label: label,
            icon: icon,
            feedbackState: feedbackState,
          ),
          group: selected ? value : _other + value,
        ),
      ),
      textDirection: direction,
    );

    testWidgets('a tile draws only its label: it has no helper or error '
        'line', (tester) async {
      await tester.pumpWidget(tile(icon: _star));

      expect(
        find.descendant(of: _subject, matching: find.byType(Text)),
        findsOneWidget,
      );
      expect(find.text(_warningGlyph), findsNothing);
    });

    testWidgets('the label is centered under the icon', (tester) async {
      await tester.pumpWidget(tile(icon: _star));

      final rect = _surfaceRect(tester);
      expect(
        tester.getCenter(find.byKey(_iconKey)).dx,
        moreOrLessEquals(rect.center.dx, epsilon: 0.5),
      );
      expect(
        tester.getCenter(_labelText).dx,
        moreOrLessEquals(rect.center.dx, epsilon: 0.5),
      );
      expect(
        tester.getRect(find.byKey(_iconKey)).bottom,
        lessThanOrEqualTo(tester.getRect(_labelText).top),
      );
    });

    testWidgets('a tile is square at its Figma side and never stretches to a '
        'wider parent', (tester) async {
      await tester.pumpWidget(
        themedHost(_inGroup(_widget(_Kind.tile, label: 'A', icon: _star))),
      );
      expect(_surfaceRect(tester).size, const Size.square(_tileSide));

      await tester.pumpWidget(
        themedHost(
          SizedBox(
            width: 200,
            child: _inGroup(_widget(_Kind.tile, label: 'A')),
          ),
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
            child: _inGroup(_widget(_Kind.tile, label: 'A', customSize: 120)),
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
            child: _inGroup(_widget(_Kind.tile, label: 'A', icon: _star)),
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
            child: _inGroup(
              _widget(
                _Kind.tile,
                label: 'Weekly digest sent by email',
                icon: _star,
              ),
            ),
          ),
        ),
      );

      final rect = tester.getRect(_subject);
      expect(rect.height, greaterThan(_tileSide));
      expect(
        tester.getRect(find.text('Weekly digest sent by email')).bottom,
        lessThanOrEqualTo(rect.bottom),
      );
    });

    for (final selected in [true, false]) {
      testWidgets('a tile ${selected ? '' : 'un'}selected '
          '${selected ? 'shows' : 'hides'} its radio badge and the badge '
          'follows the group value', (tester) async {
        await tester.pumpWidget(tile(selected: selected, icon: _star));
        await tester.pumpAndSettle();

        expect(_badgeOpacity(tester), selected ? 1 : 0);
        expect(_knobOpacity(tester), selected ? 1 : 0);
      });
    }

    testWidgets('a hidden badge still reads selected state and the label to a '
        'screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(tile());
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel(_label), findsOneWidget);
      expect(
        _node(tester),
        matchesSemantics(
          label: _label,
          hasCheckedState: true,
          isChecked: false,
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

    for (final direction in TextDirection.values) {
      testWidgets('under ${direction.name} the badge sits at the top end of '
          'the tile', (tester) async {
        await tester.pumpWidget(tile(selected: true, direction: direction));
        await tester.pumpAndSettle();

        final rect = _surfaceRect(tester);
        final badge = tester.getRect(_drawnBox);
        expect(badge.top, rect.top + _badgeInset);
        if (direction == TextDirection.ltr) {
          expect(badge.right, rect.right - _badgeInset);
        } else {
          expect(badge.left, rect.left + _badgeInset);
        }
      });
    }

    testWidgets('a negative tile draws the negative border selected or not, '
        'and shows no error line', (tester) async {
      for (final selected in [true, false]) {
        await tester.pumpWidget(
          tile(selected: selected, feedbackState: FeedbackState.negative),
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
      testWidgets('a selected tile with a long label and no icon keeps its '
          'text clear of the badge at text scale $scale', (tester) async {
        const long = 'Weekly digest sent by email every Monday morning';
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: themedHost(
              SingleChildScrollView(
                child: SizedBox(
                  width: _tileSide,
                  child: _inGroup(
                    _widget(_Kind.tile, label: long),
                    group: _value,
                  ),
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
  });

  group('cards and tiles in one group', () {
    testWidgets('Tab enters the group on the selected subject and passes '
        'over the others', (tester) async {
      await tester.pumpWidget(_keyboardHost(const _Question(initial: 2)));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focusedValue, 2);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_focusedValue, isNot(1));
      expect(_focusedValue, isNot(3));
    });

    testWidgets('Tab enters the group on the first enabled subject when none '
        'is selected', (tester) async {
      await tester.pumpWidget(_keyboardHost(const _Question(disabled: {1})));

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(_focusedValue, 2);
    });

    for (final (keyName, key, expected) in [
      ('ArrowRight', LogicalKeyboardKey.arrowRight, [2, 3, 1]),
      ('ArrowDown', LogicalKeyboardKey.arrowDown, [2, 3, 1]),
      ('ArrowLeft', LogicalKeyboardKey.arrowLeft, [3, 2, 1]),
      ('ArrowUp', LogicalKeyboardKey.arrowUp, [3, 2, 1]),
    ]) {
      testWidgets('$keyName moves the selection and the focus across the '
          'card and the tile and wraps at the ends', (tester) async {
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

    testWidgets('an arrow key skips a disabled tile', (tester) async {
      final changes = <int?>[];
      await tester.pumpWidget(
        _keyboardHost(
          _Question(changes: changes, initial: 1, disabled: const {2}),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();

      expect(_focusedValue, 3);
      expect(changes, [3]);
    });

    testWidgets('a tap on another subject moves the selection and shows its '
        'own badge only', (tester) async {
      final changes = <int?>[];
      await tester.pumpWidget(
        themedHost(_Question(changes: changes, initial: 1)),
      );

      await tester.tap(find.text('Option 2'));
      await tester.pumpAndSettle();

      expect(changes, [2]);
      final tile = find.byType(StratumRadioTile<int>);
      expect(
        tester
            .widget<AnimatedOpacity>(
              find
                  .descendant(of: tile, matching: find.byType(AnimatedOpacity))
                  .first,
            )
            .opacity,
        1,
      );
    });

    testWidgets('Space on the focused unselected subject selects it exactly '
        'once', (tester) async {
      final changes = <int?>[];
      await tester.pumpWidget(_keyboardHost(_Question(changes: changes)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(changes, [1]);
    });
  });

  group('StratumRadioCard split', () {
    Widget split({
      Key? key,
      bool selected = false,
      VoidCallback? onContentPressed,
      ValueChanged<int?>? onChanged,
      bool disabled = false,
      Widget? icon,
      String? helperText,
      String? errorText,
    }) => SizedBox(
      width: 320,
      child: _inGroup(
        _widget(
          _Kind.card,
          key: key,
          showSplit: true,
          onContentPressed: onContentPressed ?? () {},
          disabled: disabled,
          icon: icon,
          helperText: helperText,
          errorText: errorText,
        ),
        group: selected ? _value : _other,
        onChanged: onChanged,
      ),
    );

    Finder contentSide() =>
        find.ancestor(of: _labelText, matching: find.byType(StratumInkWell));
    Finder controlSide() =>
        find.ancestor(of: _radio, matching: find.byType(StratumInkWell));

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
        'target that reports the pick', (tester) async {
      final calls = <int?>[];
      await tester.pumpWidget(
        themedHost(_inGroup(_widget(_Kind.card), onChanged: calls.add)),
      );

      await tester.tap(_labelText);

      expect(
        find.descendant(of: _subject, matching: find.byType(StratumInkWell)),
        findsOneWidget,
      );
      expect(calls, [_value]);
    });

    testWidgets('a tap on the icon, label, helper, or empty part of the '
        'content side calls onContentPressed and never reports a pick', (
      tester,
    ) async {
      final picks = <int?>[];
      var presses = 0;
      await tester.pumpWidget(
        themedHost(
          split(
            icon: _star,
            helperText: _helper,
            onChanged: picks.add,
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
      expect(picks, isEmpty);
    });

    testWidgets('a tap on the radio or the empty part of the control side '
        'reports the pick and never calls onContentPressed', (tester) async {
      final picks = <int?>[];
      var presses = 0;
      await tester.pumpWidget(
        themedHost(
          split(onChanged: picks.add, onContentPressed: () => presses++),
        ),
      );

      await tester.tap(_radio, warnIfMissed: false);
      final control = tester.getRect(controlSide());
      await tester.tapAt(control.bottomRight - const Offset(4, 4));

      expect(picks, [_value, _value]);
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
      final picks = <int?>[];
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(
          split(onChanged: picks.add, onContentPressed: () => presses++),
        ),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusedSurface(), tester.widget(contentSide()));
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(presses, 1);
      expect(picks, isEmpty);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(focusedSurface(), tester.widget(controlSide()));
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(presses, 1);
      expect(picks, [_value]);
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

    testWidgets('screen reader: the control side reads the radio named by the '
        'label with the helper and error after it, the content side a button '
        'named by the label', (tester) async {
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
          isInMutuallyExclusiveGroup: true,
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

      await mouse.moveTo(tester.getCenter(_radio));
      await tester.pumpAndSettle();
      expect(overlayOf(tester, contentSide()), isNull);
      expect(overlayOf(tester, controlSide()), isSameColorAs(state.hover));
    });

    testWidgets('disabled blocks both sides: no tap, no Tab stop', (
      tester,
    ) async {
      final picks = <int?>[];
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(
          split(
            disabled: true,
            onChanged: picks.add,
            onContentPressed: () => presses++,
          ),
        ),
      );

      await tester.tap(_labelText, warnIfMissed: false);
      await tester.tap(_radio, warnIfMissed: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();

      expect(picks, isEmpty);
      expect(presses, 0);
      expect(focusedSurface(), isNull);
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
                child: _inGroup(
                  _widget(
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
      'both sides and the forbidden cursor on both while disabled',
      (tester) async {
        final plain = await plainInkWellCursor(tester, themedHost);
        Future<MouseCursor> over(Widget card, Finder part) async {
          await tester.pumpWidget(themedHost(withCursorSentinel(card)));
          return cursorAt(tester, tester.getCenter(part));
        }

        expect(await over(split(), _labelText), plain);
        expect(await over(split(), _radio), plain);
        expect(
          await over(split(disabled: true), _labelText),
          SystemMouseCursors.forbidden,
        );
        expect(
          await over(split(disabled: true), _radio),
          SystemMouseCursors.forbidden,
        );
      },
    );

    group('in one StratumRadioGroup', () {
      Widget threeCards({
        ValueChanged<int?>? onChanged,
        Set<int> disabled = const {},
      }) => _keyboardHost(
        StratumRadioGroup<int>(
          groupValue: 2,
          onChanged: onChanged ?? _noop,
          groupLabel: 'Plan',
          children: [
            for (final value in [1, 2, 3])
              _widget(
                _Kind.card,
                value: value,
                label: 'Option $value',
                showSplit: true,
                onContentPressed: () {},
                disabled: disabled.contains(value),
              ),
          ],
        ),
      );

      /// The value of the card and whether its control side holds the focus.
      (int?, bool) focusedSide(WidgetTester tester) {
        final surface = focusedSurface();
        final control =
            surface != null &&
            tester.any(
              find.descendant(
                of: find.byWidget(surface),
                matching: find.byType(StratumRadio<int>),
              ),
            );
        return (_focusedValue, control);
      }

      testWidgets('Tab visits every content side, and a radio side only on '
          'the selected card', (tester) async {
        await tester.pumpWidget(threeCards());

        final visited = <(int?, bool)>[];
        for (var stop = 0; stop < 4; stop++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          visited.add(focusedSide(tester));
        }

        expect(visited, [(1, false), (2, false), (2, true), (3, false)]);
      });

      testWidgets('an arrow key on the selected radio side moves the pick to '
          'the next card', (tester) async {
        final picks = <int?>[];
        await tester.pumpWidget(threeCards(onChanged: picks.add));

        for (var stop = 0; stop < 3; stop++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        }
        await tester.pump();
        expect(focusedSide(tester), (2, true));
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();

        expect(picks, [3]);
      });

      testWidgets('an arrow key on a content side picks nothing', (
        tester,
      ) async {
        final picks = <int?>[];
        await tester.pumpWidget(threeCards(onChanged: picks.add));

        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(focusedSide(tester), (2, false));
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();

        expect(picks, isEmpty);
      });
    });
  });

  group('StratumRadioTile square', () {
    testWidgets('a tile grows taller than its side only when its text cannot '
        'fit, at twice the text size, and clips nothing', (tester) async {
      const long = 'Weekly digest sent by email every Monday';
      Widget host(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: themedHost(
          SingleChildScrollView(
            child: _inGroup(_widget(_Kind.tile, label: long, customSize: 120)),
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
        themedHost(
          _inGroup(_widget(_Kind.tile, label: 'Wi-Fi', customSize: 140)),
        ),
      );

      expect(_surfaceRect(tester).size, const Size.square(140));
    });
    testWidgets('a tile at the smallest side stays square with a one-line '
        'label', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _inGroup(
            _widget(_Kind.tile, label: 'A', customSize: selectionTileMinSide),
          ),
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
            _inGroup(
              _widget(_Kind.tile, label: 'A', icon: _star, customSize: side),
            ),
          ),
        );

        expect(_surfaceRect(tester).size, Size.square(side));
      });
    }

    testWidgets('a customSize below the side that holds the icon fails a '
        'debug assertion naming it', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _inGroup(
            _widget(_Kind.tile, icon: _star, customSize: selectionTileMinSide),
          ),
        ),
      );

      expect(tester.takeException(), isAssertionNaming('customSize'));
    });

    testWidgets('a smaller 4xs space in the theme lowers the side that '
        'holds the icon', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _inGroup(
            _widget(_Kind.tile, label: 'A', icon: _star, customSize: 92),
          ),
          theme: _spaced('4xs', 0),
        ),
      );

      expect(_surfaceRect(tester).size, const Size.square(92));
    });

    testWidgets('a larger 4xs space in the theme raises the side that '
        'holds the icon', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _inGroup(
            _widget(_Kind.tile, label: 'A', icon: _star, customSize: _tileSide),
          ),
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
