import 'package:cupertino_ui/cupertino_ui.dart'
    show DefaultCupertinoLocalizations;
import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride, defaultTargetPlatform;
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled, StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/caret.dart';
import 'package:flutter_stratum_ui/src/components/form/number_input/number_input.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'Quantity';
const _helper = 'Helper words';
const _error = 'Error words';
const _warning = 'Warning words';
const _success = 'Success words';

Widget _input({
  num value = 5,
  ValueChanged<num>? onChanged,
  num? min,
  num? max,
  num step = 1,
  bool isLoading = false,
  WidgetSize? size,
  String? label = _label,
  String? helper,
  String? error,
  String? warning,
  String? success,
  StratumFieldStyle style = StratumFieldStyle.outline,
  bool disabled = false,
  bool readOnly = false,
  double? customWidth,
  double? customHeight,
}) => StratumNumberInput(
  value: value,
  onChanged: readOnly ? null : (onChanged ?? (_) {}),
  min: min,
  max: max,
  step: step,
  isLoading: isLoading,
  size: size,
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

/// A number input that keeps the value it reports, as a parent does, and
/// logs each report in [log].
Widget _controlled(
  List<num> log, {
  num value = 5,
  num? min,
  num? max,
  num step = 1,
  bool isLoading = false,
  WidgetSize? size,
  String? label = _label,
  String? error,
  StratumFieldStyle style = StratumFieldStyle.outline,
}) {
  var current = value;
  return StatefulBuilder(
    builder: (context, setState) => _input(
      value: current,
      onChanged: (next) {
        log.add(next);
        setState(() => current = next);
      },
      min: min,
      max: max,
      step: step,
      isLoading: isLoading,
      size: size,
      label: label,
      error: error,
      style: style,
    ),
  );
}

/// [child] centered under a theme, a text direction, and the overlay an
/// editable text asks for.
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

/// [fakeTheme] with its default motion level, which the disabled fade runs on,
/// apart from the `fast` level of a field's own changes.
final StratumThemeData _slowDefault = fakeTheme.copyWith(
  animation: fakeTheme.animation.copyWith(
    defaultLevel: StratumMotionLevel.normal,
  ),
);

/// The motion settings a disabled toggle runs under: whether the app disables
/// animations, and what the platform asks for.
const _motions = [
  ('motion on', false, FakeAccessibilityFeatures()),
  ('app disables animations', true, FakeAccessibilityFeatures()),
  (
    'platform reduces motion',
    false,
    FakeAccessibilityFeatures(reduceMotion: true),
  ),
  (
    'platform disables animations',
    false,
    FakeAccessibilityFeatures(disableAnimations: true),
  ),
];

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

Finder get _subject => find.byType(StratumNumberInput);
Finder get _editable =>
    find.descendant(of: _subject, matching: find.byType(EditableText));
Finder get _box =>
    find.descendant(of: _subject, matching: find.byType(ContainerLayout)).first;
Finder _caret(StratumCaretDirection direction) => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (w) => w is StratumCaret && w.direction == direction,
  ),
);
Finder get _up => _caret(StratumCaretDirection.up);
Finder get _down => _caret(StratumCaretDirection.down);

/// The chip around [glyph]: the nearest layout above the glyph.
Finder _chip(Finder glyph) =>
    find.ancestor(of: glyph, matching: find.byType(ContainerLayout)).first;

/// The opacity the chip around [glyph] dims to: its nearest animated fade.
double _dimOf(WidgetTester tester, Finder glyph) => tester
    .widget<AnimatedOpacity>(
      find.ancestor(of: glyph, matching: find.byType(AnimatedOpacity)).first,
    )
    .opacity;

String _text(WidgetTester tester) =>
    tester.widget<EditableText>(_editable).controller.text;

bool? _hasDecimalKeyboard(WidgetTester tester) =>
    tester.widget<EditableText>(_editable).keyboardType.decimal;

Future<void> _leave(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump();
}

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

/// One text the user enters and what the field then shows and has reported.
class _Edit {
  const new(
    this.typed, {
    required this.shows,
    required this.reports,
    this.parentSets,
  });

  final String typed;
  final String shows;

  /// Every number reported since the field was built.
  final List<num> reports;

  /// A value the parent sets while the field holds focus, before [typed].
  final num? parentSets;
}

/// A field built from [value], [step], [min], and [max], then [edits] in turn.
class _DecimalCase {
  const new(
    this.name, {
    required this.hasDecimalKeyboard,
    required this.edits,
    this.value = 2,
    this.step = 1,
    this.min,
    this.max,
  });

  final String name;
  final num value;
  final num step;
  final num? min;
  final num? max;

  /// The keyboard the field offers before and after every edit.
  final bool hasDecimalKeyboard;

  final List<_Edit> edits;
}

const _decimalCases = [
  _DecimalCase(
    'a whole value, step, and range reject the decimal point',
    hasDecimalKeyboard: false,
    edits: [
      _Edit('1.5', shows: '15', reports: [15]),
    ],
  ),
  _DecimalCase(
    'a fractional step takes one decimal point from a whole value',
    step: 0.1,
    hasDecimalKeyboard: true,
    edits: [
      _Edit('2.5', shows: '2.5', reports: [2.5]),
      _Edit('1.2.3', shows: '1.2', reports: [2.5, 1.2]),
    ],
  ),
  _DecimalCase(
    'a fractional minimum takes the decimal point',
    min: 0.5,
    hasDecimalKeyboard: true,
    edits: [
      _Edit('3.5', shows: '3.5', reports: [3.5]),
    ],
  ),
  _DecimalCase(
    'a fractional maximum takes the decimal point',
    max: 9.5,
    hasDecimalKeyboard: true,
    edits: [
      _Edit('3.5', shows: '3.5', reports: [3.5]),
    ],
  ),
  _DecimalCase(
    'a fractional value keeps a trailing zero without a report',
    value: 2.5,
    hasDecimalKeyboard: false,
    edits: [_Edit('2.50', shows: '2.50', reports: [])],
  ),
  _DecimalCase(
    'a Backspace that makes the value whole keeps the point for the next '
    'digit',
    value: 2.5,
    hasDecimalKeyboard: false,
    edits: [
      _Edit('2.', shows: '2.', reports: [2]),
      _Edit('2.7', shows: '2.7', reports: [2, 2.7]),
    ],
  ),
  _DecimalCase(
    'a whole step and range drop the point once the shown point is gone',
    value: 2.5,
    hasDecimalKeyboard: false,
    edits: [
      _Edit('2.', shows: '2.', reports: [2]),
      _Edit('2', shows: '2', reports: [2]),
      _Edit('2.7', shows: '27', reports: [2, 27]),
    ],
  ),
  _DecimalCase(
    'a fractional value the parent sets after focus takes the point',
    hasDecimalKeyboard: false,
    edits: [
      _Edit('2.57', parentSets: 2.5, shows: '2.57', reports: [2.57]),
    ],
  ),
  _DecimalCase(
    'a comma is the decimal point while the text has no point',
    step: 0.1,
    hasDecimalKeyboard: true,
    edits: [
      _Edit('1,5', shows: '1.5', reports: [1.5]),
      _Edit('2,5,', shows: '2.5', reports: [1.5, 2.5]),
    ],
  ),
  _DecimalCase(
    'a comma beside a point is a grouping mark and is dropped',
    step: 0.1,
    hasDecimalKeyboard: true,
    edits: [
      _Edit('1,000.5', shows: '1000.5', reports: [1000.5]),
      _Edit('1.000,5', shows: '1.0005', reports: [1000.5, 1.0005]),
    ],
  ),
];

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
    expect(() => _input(customHeight: 20), throwsAssertionError);
  });

  for (final (platform, scale) in [
    (TargetPlatform.android, 1.0),
    (TargetPlatform.iOS, 1.0),
    (TargetPlatform.macOS, 1.0),
    (TargetPlatform.android, 2.0),
    (TargetPlatform.iOS, 2.0),
  ]) {
    testWidgets('caret: it paints 18 points times the text scale tall on '
        '${platform.name} at scale $scale', (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        _host(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: _input(size: WidgetSize.medium),
          ),
        ),
      );
      final caret = tester
          .state<EditableTextState>(_editable)
          .renderEditable
          .getLocalRectForCaret(const TextPosition(offset: 0));

      expect(caret.height, closeTo(18 * scale, 0.01));
    });
  }

  for (final (size, height) in [
    (WidgetSize.large, 18.0),
    (WidgetSize.medium, 18.0),
    (WidgetSize.small, 16.0),
  ]) {
    testWidgets(
      'caret: it draws $height points tall at ${size.name}, centered on '
      'the text line',
      (tester) async {
        await tester.pumpWidget(_host(_input(size: size)));
        final editable = tester
            .state<EditableTextState>(_editable)
            .renderEditable;
        final caret = editable.getLocalRectForCaret(
          const TextPosition(offset: 0),
        );

        expect(caret.height, height);
        expect(caret.center.dy, closeTo(editable.size.height / 2, 0.6));
      },
    );
  }

  testWidgets('caret: it draws 1 point wide', (tester) async {
    await tester.pumpWidget(_host(_input()));
    expect(
      tester.state<EditableTextState>(_editable).renderEditable.cursorWidth,
      1,
    );
  });

  testWidgets('custom height: 24 px builds and draws a 24 px box', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_input(customHeight: 24)));
    expect(tester.getSize(_box).height, 24);
  });

  testWidgets('custom height: a shaded 24 px box draws the design chevron in '
      'its chips', (tester) async {
    await tester.pumpWidget(
      _host(_input(customHeight: 24, style: StratumFieldStyle.shaded)),
    );

    expect(tester.getSize(_box).height, 24);
    for (final caret in [_up, _down]) {
      expect(tester.getSize(caret).shortestSide, lessThan(12));
      expect(
        tester.renderObject(
          find.descendant(of: caret, matching: find.byType(CustomPaint)).first,
        ),
        paints..something(
          (method, arguments) =>
              method == #drawPath &&
              (arguments[1] as Paint).strokeWidth == 1 &&
              (arguments[1] as Paint).strokeCap == StrokeCap.butt,
        ),
      );
    }
  });

  for (final style in StratumFieldStyle.values) {
    for (final height in [24.0, 30.0]) {
      testWidgets('custom height: a ${height.toInt()} px ${style.name} box '
          'holds both chips and their press areas apart', (tester) async {
        await tester.pumpWidget(
          _host(_input(customHeight: height, style: style)),
        );
        final box = tester.getRect(_box);
        expect(box.height, height);
        Rect area(Finder glyph) => tester.getRect(
          find.ancestor(of: glyph, matching: find.byType(Listener)).first,
        );
        final up = tester.getRect(_chip(_up));
        final down = tester.getRect(_chip(_down));
        expect(up.top, greaterThanOrEqualTo(box.top));
        expect(down.bottom, lessThanOrEqualTo(box.bottom));
        expect(up.bottom, lessThanOrEqualTo(down.top));
        expect(area(_up).height, up.height);
        expect(area(_down).height, down.height);
        expect(area(_up).bottom, lessThanOrEqualTo(area(_down).top));
      });
    }
  }

  group('StratumNumberInput disabled look', () {
    final tokens = fakeTheme.color;

    testWidgets('disabled: the whole field fades once at the theme disabled '
        'opacity', (tester) async {
      final off = fakeTheme.opacity.disabled;
      for (final (style, fill) in [
        (StratumFieldStyle.outline, tokens.background.control.inputOutlined),
        (StratumFieldStyle.shaded, tokens.background.control.inputShaded),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _host(_input(style: style, helper: _helper, disabled: true)),
        );

        final fadedLayers = find.ancestor(
          of: _box,
          matching: find.byWidgetPredicate(
            (widget) =>
                (widget is Opacity && widget.opacity < 1) ||
                (widget is AnimatedOpacity && widget.opacity < 1),
          ),
        );
        expect(fadedLayers, findsOneWidget);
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
        expect(tester.widget<AnimatedOpacity>(fadedLayers).opacity, off);
        for (final part in [
          _box,
          find.text(_label),
          find.text(_helper),
          _editable,
          _up,
          _down,
        ]) {
          expect(_opacityAbove(tester, part), moreOrLessEquals(off));
        }
        expect(
          tester.widget<ContainerLayout>(_box).style!.backgroundColor,
          fill,
        );
        final editable = tester.widget<EditableText>(_editable);
        expect(editable.style.color, tokens.text.defaults.primary);
        expect(editable.cursorColor, tokens.text.defaults.primary);
        for (final glyph in [_up, _down]) {
          expect(
            tester.widget<StratumCaret>(glyph).customColor,
            tokens.icon.defaults.secondary,
          );
        }
      }
    });

    testWidgets('disabled field: the number buttons show the field fade once, '
        'at a bound too', (tester) async {
      final off = fakeTheme.opacity.disabled;

      await tester.pumpWidget(
        _host(_input(value: 10, max: 10, disabled: true)),
      );
      await tester.pumpAndSettle();
      for (final glyph in [_up, _down]) {
        expect(_dimOf(tester, glyph), 1);
        expect(_opacityAbove(tester, glyph), moreOrLessEquals(off));
      }

      await tester.pumpWidget(_host(_input(value: 10, max: 10)));
      await tester.pumpAndSettle();
      expect(_dimOf(tester, _up), off);
      expect(_dimOf(tester, _down), 1);
    });

    for (final style in StratumFieldStyle.values) {
      for (final (motion, appDisables, platform) in _motions) {
        for (final turns in ['disabled', 'enabled']) {
          testWidgets('the ${style.name} chip at a bound keeps between its two '
              'looks as the field turns $turns, $motion', (tester) async {
            tester.platformDispatcher.accessibilityFeaturesTestValue = platform;
            addTearDown(
              tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
            );
            final off = _slowDefault.opacity.disabled;
            // Two tweens of one timing cross a little above the dim both
            // end on.
            final peak = off + (1 - off) * (1 - off) / 4;
            Widget field({required bool disabled}) => _host(
              MediaQuery(
                data: MediaQueryData(disableAnimations: appDisables),
                child: _input(
                  value: 0,
                  min: 0,
                  style: style,
                  disabled: disabled,
                ),
              ),
              theme: _slowDefault,
            );
            final disabled = turns == 'disabled';
            await tester.pumpWidget(field(disabled: !disabled));
            await tester.pumpAndSettle();

            await tester.pumpWidget(field(disabled: disabled));
            for (var at = 0; at <= 250; at += 25) {
              expect(
                _opacityAbove(tester, _down),
                inInclusiveRange(off - 0.001, peak + 0.001),
                reason: '$at ms',
              );
              await tester.pump(const Duration(milliseconds: 25));
            }
          });
        }
      }
    }

    testWidgets('a disabled field inside a disabled card fades once', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(StratumDisabled(disabled: true, child: _input(disabled: true))),
      );
      await tester.pumpAndSettle();

      expect(
        _opacityAbove(tester, _editable),
        moreOrLessEquals(fakeTheme.opacity.disabled),
      );
    });

    testWidgets('under a fading ancestor the number keeps its usual ink and '
        'takes that one fade', (tester) async {
      await tester.pumpWidget(
        _host(StratumDisabled(disabled: true, child: _input())),
      );

      expect(
        tester.widget<EditableText>(_editable).style.color,
        isNot(tokens.text.defaults.tertiary),
      );
      expect(_opacityAbove(tester, _editable), fakeTheme.opacity.disabled);
      expect(_opacityAbove(tester, _up), fakeTheme.opacity.disabled);
      expect(_opacityAbove(tester, _down), fakeTheme.opacity.disabled);
      expect(
        tester.widget<ContainerLayout>(_box).style!.backgroundColor,
        tokens.background.control.inputOutlined,
      );
    });

    testWidgets('under a fading ancestor the shaded chips take that one fade '
        'and no second one', (tester) async {
      await tester.pumpWidget(
        _host(
          StratumDisabled(
            disabled: true,
            child: _input(style: StratumFieldStyle.shaded),
          ),
        ),
      );

      expect(_opacityAbove(tester, _up), fakeTheme.opacity.disabled);
      expect(_opacityAbove(tester, _down), fakeTheme.opacity.disabled);
    });

    testWidgets('a disabled read-only field fades its chips no more than a '
        'disabled editable one', (tester) async {
      await tester.pumpWidget(_host(_input(readOnly: true, disabled: true)));

      expect(_opacityAbove(tester, _up), fakeTheme.opacity.disabled);
      expect(_opacityAbove(tester, _down), fakeTheme.opacity.disabled);
    });
  });

  group('StratumNumberInput', () {
    testWidgets('steps: a press of the increase chip adds one step, and the '
        'step defaults to 1', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log)));
      await tester.tap(_up);
      await tester.pump();
      expect(log, [6]);
      expect(_text(tester), '6');
    });

    testWidgets('steps: a press of the decrease chip subtracts one step', (
      tester,
    ) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, step: 2)));
      await tester.tap(_down);
      await tester.pump();
      expect(log, [3]);
    });

    testWidgets('steps: a fractional step keeps its decimals', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, value: 0.2, step: 0.1)));
      await tester.tap(_up);
      await tester.pump();
      await tester.tap(_up);
      await tester.pump();
      expect(log, [0.3, 0.4]);
      expect(_text(tester), '0.4');
    });

    testWidgets('steps: the Up and Down keys add and subtract one step', (
      tester,
    ) async {
      final log = <num>[];
      await tester.pumpWidget(_keyboardHost(_controlled(log)));
      await tester.tap(_editable);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect(log, [6, 7, 6]);
    });

    testWidgets('steps: each tick of a held chip adds one step and the '
        'release adds none', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log)));
      final gesture = await tester.startGesture(tester.getCenter(_up));
      await tester.pump(const Duration(milliseconds: 300));
      expect(log, isEmpty);
      await tester.pump(const Duration(milliseconds: 350));
      expect(log, [6, 7, 8]);
      await gesture.up();
      await tester.pump();
      expect(log, [6, 7, 8]);
      await tester.pump(const Duration(seconds: 1));
      expect(log, [6, 7, 8]);
    });

    for (final (moment, held, byAncestor) in [
      ('before the repeat starts', const Duration(milliseconds: 300), false),
      ('while it repeats', const Duration(milliseconds: 650), false),
      ('by an ancestor mid-repeat', const Duration(milliseconds: 650), true),
    ]) {
      testWidgets('hold: a field that turns disabled $moment sends no '
          'further step, also once enabled under the same press', (
        tester,
      ) async {
        final log = <num>[];
        num value = 5;
        var isOff = false;
        late StateSetter rebuild;
        await tester.pumpWidget(
          _host(
            StatefulBuilder(
              builder: (context, setState) {
                rebuild = setState;
                final field = _input(
                  value: value,
                  disabled: !byAncestor && isOff,
                  onChanged: (next) {
                    log.add(next);
                    setState(() => value = next);
                  },
                );
                return byAncestor
                    ? StratumDisabled(disabled: isOff, child: field)
                    : field;
              },
            ),
          ),
        );
        Color? fill() =>
            tester.widget<ContainerLayout>(_chip(_up)).style?.backgroundColor;
        final idle = fill();
        final gesture = await tester.startGesture(tester.getCenter(_up));
        await tester.pump(held);
        expect(fill(), isNot(idle));
        final sent = [...log];

        rebuild(() => isOff = true);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(log, sent);
        expect(fill(), idle);

        rebuild(() => isOff = false);
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(fill(), idle);
        await gesture.up();
        await tester.pump();
        expect(log, sent);
      });
    }

    testWidgets('hold: a field the app removes under a held press sends no '
        'further step and takes the release without an error', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log)));
      final gesture = await tester.startGesture(tester.getCenter(_up));
      await tester.pump(const Duration(milliseconds: 450));
      final sent = [...log];
      expect(sent, isNotEmpty);

      await tester.pumpWidget(_host(const SizedBox()));
      await tester.pump(const Duration(seconds: 1));
      await gesture.up();
      // The tap surface waits this long for a second tap.
      await tester.pump(kDoubleTapTimeout);

      expect(tester.takeException(), isNull);
      expect(log, sent);
    });

    testWidgets('steps: a drag that starts on a chip scrolls and never steps '
        'the value, however long it is held', (tester) async {
      final log = <num>[];
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await tester.pumpWidget(
        _host(
          SizedBox(
            height: 300,
            child: SingleChildScrollView(
              controller: scroll,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [_controlled(log), const SizedBox(height: 1200)],
              ),
            ),
          ),
        ),
      );
      final gesture = await tester.startGesture(tester.getCenter(_up));
      await gesture.moveBy(const Offset(0, -60));
      await gesture.moveBy(const Offset(0, -60));
      await tester.pump(const Duration(seconds: 1));
      await gesture.up();
      await tester.pump();
      expect(log, isEmpty);
      expect(scroll.offset, greaterThan(0));
    });

    testWidgets('steps: a held chip stops at the bound', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, max: 7)));
      final gesture = await tester.startGesture(tester.getCenter(_up));
      await tester.pump(const Duration(seconds: 2));
      await gesture.up();
      await tester.pump();
      expect(log, [6, 7]);
    });

    for (final style in StratumFieldStyle.values) {
      testWidgets('glyph: the ${style.name} chips draw their carets in the '
          'secondary icon ink', (tester) async {
        await tester.pumpWidget(_host(_input(style: style)));

        for (final glyph in [_up, _down]) {
          expect(
            tester.widget<StratumCaret>(glyph).customColor,
            fakeTheme.color.icon.defaults.secondary,
          );
        }
      });
    }

    testWidgets(
      'glyph: each chip draws the 12 px chevron of the design, 7 by 3.5 '
      'along the centerline, 1 px wide, flat-capped',
      (tester) async {
        await tester.pumpWidget(_host(_input()));

        for (final chip in [_up, _down]) {
          final painter =
              tester
                      .widget<CustomPaint>(
                        find.descendant(
                          of: chip,
                          matching: find.byWidgetPredicate(
                            (w) =>
                                w is CustomPaint &&
                                w.foregroundPainter is CaretPainter,
                          ),
                        ),
                      )
                      .foregroundPainter!
                  as CaretPainter;
          expect(painter.side, 12);
        }
        late Path path;
        late Paint paint;
        expect(
          tester.renderObject(
            find.descendant(
              of: _up,
              matching: find.byWidgetPredicate(
                (w) => w is CustomPaint && w.foregroundPainter is CaretPainter,
              ),
            ),
          ),
          paints..something((method, arguments) {
            if (method != #drawPath) return false;
            path = arguments[0] as Path;
            paint = arguments[1] as Paint;
            return true;
          }),
        );
        expect(paint.strokeWidth, 1);
        expect(paint.strokeCap, StrokeCap.butt);
        expect(path.getBounds().width, closeTo(7, 0.001));
        expect(path.getBounds().height, closeTo(3.5, 0.001));
      },
    );

    testWidgets('bounds: at the minimum the decrease chip dims and a press '
        'changes nothing', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, value: 1, min: 1)));
      expect(_opacityAbove(tester, _down), lessThan(1));
      expect(_opacityAbove(tester, _up), 1);
      await tester.tap(_down);
      await tester.pump();
      expect(log, isEmpty);
    });

    testWidgets('controlled: a parent that refuses a step keeps showing its '
        'value', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_input(value: 0, onChanged: log.add)));
      await tester.tap(_up);
      await tester.pump();
      expect(log, [1]);
      expect(_text(tester), '0');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(_text(tester), '0');
    });

    testWidgets('controlled: a number the parent refused is never painted', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_input(value: 0)));
      final painted = <String>[];
      final controller = tester.widget<EditableText>(_editable).controller;
      void record() => painted.add(controller.text);
      controller.addListener(record);
      addTearDown(() => controller.removeListener(record));
      await tester.tap(_up);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(painted, isNot(contains('1')));
      expect(_text(tester), '0');
    });

    testWidgets('controlled: leaving the field after a reset from the parent '
        'keeps the reset', (tester) async {
      final value = ValueNotifier<num>(0);
      addTearDown(value.dispose);
      await tester.pumpWidget(
        _host(
          ValueListenableBuilder<num>(
            valueListenable: value,
            builder: (context, current, _) =>
                _input(value: current, onChanged: (next) => value.value = next),
          ),
        ),
      );
      await tester.enterText(_editable, '7');
      await tester.pump();
      expect(value.value, 7);
      value.value = 0;
      await tester.pump();
      await _leave(tester);
      await tester.pump();
      expect(value.value, 0);
      expect(_text(tester), '0');
    });

    testWidgets('size: a small field rounds its box by the small radius and a '
        'medium one by the medium radius', (tester) async {
      for (final (size, radius) in [
        (WidgetSize.small, 8.0),
        (WidgetSize.medium, 10.0),
      ]) {
        await tester.pumpWidget(_host(_input(size: size)));
        expect(
          tester.widget<ContainerLayout>(_box).style?.borderRadius,
          BorderRadius.circular(radius),
        );
      }
    });

    testWidgets('controlled: a reset from the parent shows the reset value', (
      tester,
    ) async {
      final value = ValueNotifier<num>(0);
      addTearDown(value.dispose);
      await tester.pumpWidget(
        _host(
          ValueListenableBuilder<num>(
            valueListenable: value,
            builder: (context, current, _) =>
                _input(value: current, onChanged: (next) => value.value = next),
          ),
        ),
      );
      await tester.tap(_up);
      await tester.tap(_up);
      await tester.pump();
      expect(_text(tester), '2');
      value.value = 0;
      await tester.pump();
      expect(_text(tester), '0');
    });

    testWidgets('controlled: while the user types, a rebuild keeps the typed '
        'text and the next change of the value waits for the user to '
        'leave', (tester) async {
      final value = ValueNotifier<num>(5);
      addTearDown(value.dispose);
      await tester.pumpWidget(
        _host(
          ValueListenableBuilder<num>(
            valueListenable: value,
            builder: (context, current, _) => _input(
              value: current,
              min: 1,
              max: 100,
              onChanged: (next) => value.value = next,
            ),
          ),
        ),
      );
      await tester.enterText(_editable, '500');
      await tester.pump();
      value.value = 5;
      await tester.pump();
      expect(_text(tester), '500');
      value.value = 7;
      await tester.pump();
      expect(_text(tester), '500');
      await _leave(tester);
      await tester.pump();
      expect(value.value, 100);
      expect(_text(tester), '100');
    });

    testWidgets('read only: without onChanged the chips are unavailable, the '
        'text cannot be edited, and no action steps', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_input(readOnly: true, min: 0, max: 9)));
      expect(tester.widget<EditableText>(_editable).readOnly, isTrue);
      for (final label in ['Increase $_label', 'Decrease $_label']) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
        );
      }
      final data = tester.getSemantics(_editable).getSemanticsData();
      expect(data.hasAction(SemanticsAction.increase), isFalse);
      expect(data.hasAction(SemanticsAction.decrease), isFalse);
      handle.dispose();
    });

    testWidgets('value: a NaN value reports its own debug message', (
      tester,
    ) async {
      final reported = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = previous);
      await tester.pumpWidget(_host(_input(value: double.nan)));
      expect(reported, hasLength(1));
      expect(reported.single.exceptionAsString(), contains('NaN'));
      await tester.pumpWidget(_host(_input(value: double.nan, label: 'Qty')));
      expect(reported, hasLength(1));
    });

    testWidgets('chip look: hover and press paint the drawn chip fills', (
      tester,
    ) async {
      final tokens = fakeTheme.color.button;
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      Color? fillOf(Finder glyph) =>
          tester.widget<ContainerLayout>(_chip(glyph)).style?.backgroundColor;
      for (final (style, idle, hover, press) in [
        (
          StratumFieldStyle.outline,
          null,
          tokens.secondary.hover,
          tokens.secondary.active,
        ),
        (
          StratumFieldStyle.shaded,
          tokens.shaded.normal,
          tokens.shaded.hover,
          tokens.shaded.active,
        ),
      ]) {
        await tester.pumpWidget(_host(_input(style: style)));
        await tester.pumpAndSettle();
        expect(fillOf(_up), idle);
        await mouse.moveTo(tester.getCenter(_up));
        await tester.pumpAndSettle();
        expect(fillOf(_up), hover);
        await mouse.down(tester.getCenter(_up));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(fillOf(_up), press);
        await mouse.up();
        await tester.pumpAndSettle();
        await mouse.moveTo(Offset.zero);
        await tester.pumpAndSettle();
        expect(fillOf(_up), idle);
      }
    });

    testWidgets('bounds: at the maximum the increase chip dims and a press '
        'changes nothing', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, value: 9, max: 9)));
      await tester.tap(_up);
      await tester.pump();
      expect(log, isEmpty);
      expect(_opacityAbove(tester, _up), lessThan(1));
    });

    testWidgets('clamping: leaving with an out-of-range typed value clamps '
        'to the nearest bound and shows no status', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, min: 1, max: 100)));
      await tester.enterText(_editable, '500');
      await tester.pump();
      expect(log, isEmpty);
      await _leave(tester);
      expect(log, [100]);
      expect(_text(tester), '100');
      await tester.enterText(_editable, '0');
      await _leave(tester);
      expect(log, [100, 1]);
      expect(_text(tester), '1');
      expect(find.text('⚠'), findsNothing);
      expect(find.text('✓'), findsNothing);
    });

    testWidgets('keys: Enter clamps the typed number and keeps focus, so the '
        'next Tab reaches the next field', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(
        _keyboardHost(
          ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              _controlled(log, min: 1, max: 100),
              _input(label: 'Second'),
            ],
          ),
        ),
      );
      final first = find.byType(EditableText).first;
      final second = find.byType(EditableText).last;
      await tester.tap(first);
      await tester.enterText(first, '500');
      await tester.pump();
      expect(log, isEmpty);

      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(log, [100]);
      expect(tester.widget<EditableText>(first).controller.text, '100');
      expect(tester.widget<EditableText>(first).focusNode.hasFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(tester.widget<EditableText>(second).focusNode.hasFocus, isTrue);
    });

    testWidgets('clamping: removing a focused field with an out-of-range '
        'typed value raises no error', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, min: 1, max: 100)));
      await tester.enterText(_editable, '500');
      await tester.pump();
      await tester.pumpWidget(_host(const SizedBox()));
      expect(tester.takeException(), isNull);
    });

    testWidgets('clamping: a press inside the box but off the text line keeps '
        'focus and the typed number', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, min: 1, max: 100)));
      await tester.enterText(_editable, '500');
      await tester.pump();
      await tester.tapAt(tester.getTopLeft(_box) + const Offset(3, 2));
      await tester.pump();
      expect(log, isEmpty);
      expect(_text(tester), '500');
      expect(tester.widget<EditableText>(_editable).focusNode.hasFocus, isTrue);
    });

    testWidgets('clamping: an in-range typed value is reported while the '
        'user types', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, min: 1, max: 100)));
      await tester.enterText(_editable, '42');
      await tester.pump();
      expect(log, [42]);
    });

    testWidgets('clamping: leaving an empty field puts the value back', (
      tester,
    ) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log)));
      await tester.enterText(_editable, '');
      await _leave(tester);
      expect(log, isEmpty);
      expect(_text(tester), '5');
    });

    testWidgets('input: letters are filtered', (tester) async {
      await tester.pumpWidget(_host(_input()));
      await tester.enterText(_editable, '1a2b');
      expect(_text(tester), '12');
    });

    for (final decimals in _decimalCases) {
      testWidgets('input: ${decimals.name}', (tester) async {
        final log = <num>[];
        var current = decimals.value;
        late StateSetter setParent;
        await tester.pumpWidget(
          _host(
            StatefulBuilder(
              builder: (context, setState) {
                setParent = setState;
                return _input(
                  value: current,
                  step: decimals.step,
                  min: decimals.min,
                  max: decimals.max,
                  onChanged: (next) {
                    log.add(next);
                    setState(() => current = next);
                  },
                );
              },
            ),
          ),
        );
        expect(_hasDecimalKeyboard(tester), decimals.hasDecimalKeyboard);
        for (final edit in decimals.edits) {
          final parentSets = edit.parentSets;
          if (parentSets != null) {
            await tester.showKeyboard(_editable);
            setParent(() => current = parentSets);
            await tester.pump();
          }
          await tester.enterText(_editable, edit.typed);
          await tester.pump();
          expect(_text(tester), edit.shows, reason: edit.typed);
          expect(log, edit.reports, reason: edit.typed);
          expect(
            _hasDecimalKeyboard(tester),
            decimals.hasDecimalKeyboard,
            reason: edit.typed,
          );
        }
      });
    }

    testWidgets('input: edits that add and remove the point never update the '
        'open keyboard and report no error', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, value: 2.5)));
      await tester.showKeyboard(_editable);
      tester.testTextInput.log.clear();
      for (final typed in ['2.', '2', '2.7', '3', '3.']) {
        await tester.enterText(_editable, typed);
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
      expect(
        tester.testTextInput.log.map((call) => call.method),
        isNot(contains('TextInput.updateConfig')),
      );
    });

    testWidgets('input: a minus sign is accepted only when the minimum '
        'allows a negative value', (tester) async {
      await tester.pumpWidget(_host(_input(min: 0)));
      await tester.enterText(_editable, '-4');
      expect(_text(tester), '4');
      await tester.pumpWidget(_host(_input(min: -10)));
      await tester.enterText(_editable, '-4');
      expect(_text(tester), '-4');
    });

    testWidgets('input: the keyboard is numeric', (tester) async {
      await tester.pumpWidget(_host(_input()));
      expect(
        tester.widget<EditableText>(_editable).keyboardType,
        const TextInputType.numberWithOptions(signed: true),
      );
      await tester.pumpWidget(_host(_input(step: 0.5, min: -1)));
      expect(
        tester.widget<EditableText>(_editable).keyboardType,
        const TextInputType.numberWithOptions(decimal: true, signed: true),
      );
    });

    testWidgets('keyboard: Tab reaches the field as one stop and the chips '
        'take none', (tester) async {
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              _input(),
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
      expect(
        tester.state<EditableTextState>(_editable).widget.focusNode.hasFocus,
        isTrue,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(other.hasFocus, isTrue);
    });

    testWidgets('keyboard: Home and End jump to the minimum and the maximum', (
      tester,
    ) async {
      final log = <num>[];
      await tester.pumpWidget(_keyboardHost(_controlled(log, min: 2, max: 40)));
      await tester.tap(_editable);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      expect(log, [40, 2]);
    });

    testWidgets('keyboard: Page Up and Page Down change the value by ten '
        'steps and stop at the bounds', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(
        _keyboardHost(_controlled(log, min: 0, max: 100, step: 2)),
      );
      await tester.tap(_editable);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      expect(log, [25, 5, 0]);
    });

    testWidgets('keyboard: Up at the maximum changes nothing', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(
        _keyboardHost(_controlled(log, value: 9, max: 9)),
      );
      await tester.tap(_editable);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      expect(log, isEmpty);
    });

    testWidgets('wheel: a scroll over the field leaves the value', (
      tester,
    ) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log)));
      final pointer = TestPointer(1, PointerDeviceKind.mouse);
      await tester.sendEventToBinding(
        pointer.hover(tester.getCenter(_editable)),
      );
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, 120)));
      await tester.sendEventToBinding(pointer.scroll(const Offset(0, -240)));
      await tester.pump();
      expect(log, isEmpty);
      expect(_text(tester), '5');
    });

    testWidgets('loading: the spinner shows and typing and stepping still '
        'change the value', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, isLoading: true)));
      expect(
        find.descendant(
          of: _subject,
          matching: find.byType(StratumSpinnerIndeterminate),
        ),
        findsOneWidget,
      );
      await tester.enterText(_editable, '12');
      await tester.pump();
      await tester.tap(_up);
      await tester.pump();
      expect(log, [12, 13]);
    });

    for (final (label, expected) in [
      (_label, '$_label\nLoading'),
      (null, 'Number\nLoading'),
    ]) {
      testWidgets('UX states: a loading field with label $label reads its '
          'name, then the loading words, and the spinner adds no node', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_host(_input(label: label, isLoading: true)));
        final loading = tester.getSemantics(_editable).label;
        await tester.pumpWidget(_host(_input(label: label)));
        expect(loading, expected);
        expect(
          tester.getSemantics(_editable).label,
          isNot(contains('Loading')),
        );
        handle.dispose();
      });
    }

    testWidgets('loading: no spinner shows when the field is not loading', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_input()));
      expect(
        find.descendant(
          of: _subject,
          matching: find.byType(StratumSpinnerIndeterminate),
        ),
        findsNothing,
      );
    });

    for (final (size, box, width, height) in [
      (WidgetSize.large, 48.0, 32.0, 23.5),
      (WidgetSize.medium, 40.0, 28.0, 19.5),
      (WidgetSize.small, 32.0, 20.0, 15.5),
    ]) {
      testWidgets('size: ${size.name} draws a $box px box with chips that '
          'keep their drawn size', (tester) async {
        await tester.pumpWidget(_host(_input(size: size)));
        expect(tester.getSize(_box), Size(280, box));
        for (final glyph in [_up, _down]) {
          expect(tester.getSize(_chip(glyph)), Size(width, height));
        }
      });
    }

    for (final style in StratumFieldStyle.values) {
      for (final (size, start, end, chips) in [
        (WidgetSize.large, 16.0, 12.0, 32.0),
        (WidgetSize.medium, 12.0, 10.0, 28.0),
        (WidgetSize.small, 8.0, 8.0, 20.0),
      ]) {
        testWidgets('padding: ${style.name} ${size.name} insets the number '
            'from the box start and from the chips', (tester) async {
          await tester.pumpWidget(_host(_input(size: size, style: style)));
          final box = tester.getRect(_box);
          final line = tester.getRect(
            find.ancestor(of: _editable, matching: find.byType(Align)).first,
          );
          expect(line.left - box.left, start);
          final divider = style == StratumFieldStyle.outline ? 1.0 : 0.0;
          expect(box.right - chips - divider - line.right, end);
        });
      }
    }

    for (final (size, width, height) in [
      (WidgetSize.large, 30.0, 21.0),
      (WidgetSize.medium, 26.0, 17.0),
      (WidgetSize.small, 18.0, 13.0),
    ]) {
      testWidgets('shaded chips: ${size.name} draws the drawn chip size '
          'inset by 2 px with a 2 px gap and no divider', (tester) async {
        await tester.pumpWidget(
          _host(_input(size: size, style: StratumFieldStyle.shaded)),
        );
        final box = tester.getRect(_box);
        final up = tester.getRect(_chip(_up));
        final down = tester.getRect(_chip(_down));
        expect(up.size, Size(width, height));
        expect(down.size, Size(width, height));
        expect(up.top - box.top, 2);
        expect(down.top - up.bottom, 2);
        expect(box.right - up.right, 2);
      });
    }

    testWidgets('size: the custom width sets the width of the field', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_input(customWidth: 200)));
      expect(tester.getSize(_box).width, 200);
    });

    testWidgets('size: the custom height picks the step that fits it', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_input(customHeight: 41)));
      expect(tester.getSize(_box).height, 41);
    });

    testWidgets('bounds: a minimum above the maximum asserts', (tester) async {
      expect(
        () => StratumNumberInput(value: 0, min: 5, max: 1),
        throwsAssertionError,
      );
    });

    testWidgets('bounds: a step of zero or less asserts', (tester) async {
      expect(() => StratumNumberInput(value: 0, step: 0), throwsAssertionError);
      expect(
        () => StratumNumberInput(value: 0, step: -1),
        throwsAssertionError,
      );
    });

    testWidgets('bounds: a value outside the range shows the nearest bound '
        'and reports an error in debug', (tester) async {
      final reported = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = previous);
      await tester.pumpWidget(_host(_input(value: 200, min: 0, max: 100)));
      expect(_text(tester), '100');
      expect(reported, hasLength(1));
      await tester.pumpWidget(_host(_input(value: -3, min: 0, max: 100)));
      expect(_text(tester), '0');
      expect(reported, hasLength(2));
    });

    testWidgets('bounds: a value inside the range reports nothing', (
      tester,
    ) async {
      final reported = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = previous);
      await tester.pumpWidget(_host(_input(value: 5, min: 0, max: 100)));
      expect(reported, isEmpty);
    });

    testWidgets('value: a new value from the parent replaces the text', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_input(value: 5)));
      await tester.pumpWidget(_host(_input(value: 8)));
      expect(_text(tester), '8');
    });
  });

  group('StratumNumberInput accessibility gate', () {
    testWidgets('contrast and labels: the typed number and the field label '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_input(helper: _helper)));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('keyboard and focus: a disabled field takes no focus and no '
        'Tab stop', (tester) async {
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              _input(disabled: true),
              Focus(
                focusNode: other,
                child: const SizedBox(width: 20, height: 20),
              ),
            ],
          ),
        ),
      );
      final field = tester.widget<EditableText>(_editable).focusNode
        ..requestFocus();
      await tester.pump();
      expect(field.hasFocus, isFalse);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(field.hasFocus, isFalse);
      expect(other.hasFocus, isTrue);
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
              _input(),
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
          child: _host(_input(error: error)),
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
    }

    testWidgets('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(
            _input(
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
              _input(value: 1234, customWidth: width, customHeight: height),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        if (width != null) expect(tester.getSize(_box).width, width);
        if (height != null) expect(tester.getSize(_box).height, height);
        expect(
          tester.getSize(_editable).height,
          lessThanOrEqualTo(tester.getSize(_box).height),
        );
      });
    }

    testWidgets('text scale: the number stays inside the box at the smallest '
        'size', (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _host(_input(size: WidgetSize.small, value: 1234)),
        ),
      );
      expect(
        tester.getSize(_editable).height,
        lessThanOrEqualTo(tester.getSize(_box).height),
      );
    });

    testWidgets('right to left: the chips sit at the left edge, the text '
        'aligns to the right, and the digits stay left to right', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_input(), textDirection: TextDirection.rtl),
      );
      final editable = tester.widget<EditableText>(_editable);
      expect(editable.textDirection, TextDirection.ltr);
      expect(editable.textAlign, TextAlign.right);
      expect(
        tester.getCenter(_up).dx,
        lessThan(tester.getCenter(_editable).dx),
      );
    });

    for (final style in StratumFieldStyle.values) {
      for (final (size, column, extent) in [
        (WidgetSize.large, 32.0, (ios: 44.0, android: 48.0, other: 24.0)),
        (WidgetSize.medium, 28.0, (ios: 24.0, android: 24.0, other: 24.0)),
        (WidgetSize.small, 20.0, (ios: 24.0, android: 24.0, other: 24.0)),
      ]) {
        testWidgets(
          'target size: ${style.name} ${size.name} chips take their drawn '
          'height by the chip column width inside their own half, and the '
          'typed field meets the platform target',
          (tester) async {
            final handle = tester.ensureSemantics();
            final log = <num>[];
            await tester.pumpWidget(
              _host(_controlled(log, size: size, style: style)),
            );
            final box = tester.getRect(_box);
            Rect hit(Finder glyph) => tester.getRect(
              find.ancestor(of: glyph, matching: find.byType(Listener)).first,
            );
            final up = hit(_up);
            final down = hit(_down);
            for (final (area, glyph) in [(up, _up), (down, _down)]) {
              final drawn = tester.getRect(_chip(glyph));
              expect(area.height, drawn.height);
              expect(drawn.height, lessThan(24));
              expect(area.width, column);
              expect(area.right, box.right);
            }
            expect(up.bottom, lessThanOrEqualTo(box.center.dy));
            expect(down.top, greaterThanOrEqualTo(box.center.dy));
            expect(up.bottom, lessThanOrEqualTo(down.top));
            await tester.tapAt(Offset(up.right - 0.5, up.center.dy));
            await tester.tapAt(Offset(down.right - 0.5, down.center.dy));
            expect(log, [6, 5]);
            final target = switch (defaultTargetPlatform) {
              TargetPlatform.iOS => extent.ios,
              TargetPlatform.android => extent.android,
              _ => extent.other,
            };
            expect(box.height, greaterThanOrEqualTo(target));
            expect(box.width - column, greaterThanOrEqualTo(target));
            expect(
              tester
                  .getSemantics(_editable)
                  .getSemanticsData()
                  .hasAction(SemanticsAction.increase),
              isTrue,
            );
            handle.dispose();
          },
          variant: const TargetPlatformVariant({
            TargetPlatform.android,
            TargetPlatform.iOS,
            TargetPlatform.macOS,
          }),
        );
      }
    }

    for (final (style, inset) in [
      (StratumFieldStyle.outline, 0.0),
      (StratumFieldStyle.shaded, 2.0),
    ]) {
      testWidgets(
        'target size: right to left ${style.name} chips take the column at '
        'the box start edge and the inset takes the press',
        (tester) async {
          final log = <num>[];
          await tester.pumpWidget(
            _host(
              _controlled(log, style: style),
              textDirection: TextDirection.rtl,
            ),
          );
          final box = tester.getRect(_box);
          for (final glyph in [_up, _down]) {
            final area = tester.getRect(
              find.ancestor(of: glyph, matching: find.byType(Listener)).first,
            );
            final drawn = tester.getRect(_chip(glyph));
            expect(area.left, box.left);
            expect(area.width, 28);
            expect(drawn.left - box.left, inset);
            await tester.tapAt(Offset(area.left + 0.5, area.center.dy));
          }
          expect(log, [6, 5]);
        },
      );
    }

    testWidgets('screen reader: an adjustable value with its label, value, '
        'the value an increase gives, and both actions', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_input(value: 5, min: 0, max: 10, helper: _helper)),
      );
      final node = tester.getSemantics(_editable);
      expect(
        node,
        isSemantics(
          label: _label,
          value: '5',
          increasedValue: '6',
          decreasedValue: '4',
          hint: _helper,
          isTextField: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      expect(node.getSemanticsData().role, SemanticsRole.none);
      handle.dispose();
    });

    testWidgets('screen reader: the increase and decrease actions step the '
        'value by one step', (tester) async {
      final handle = tester.ensureSemantics();
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, step: 2)));
      final field = find.semantics.byLabel(_label);
      tester.semantics.increase(field);
      await tester.pump();
      tester.semantics.decrease(find.semantics.byLabel(_label));
      await tester.pump();
      expect(log, [7, 5]);
      handle.dispose();
    });

    testWidgets('screen reader: each chip keeps its own named node and tap '
        'action under the field node', (tester) async {
      final handle = tester.ensureSemantics();
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, min: 0, max: 10)));
      final field = tester.getSemantics(_editable);
      final up = tester.getSemantics(find.bySemanticsLabel('Increase $_label'));
      final down = tester.getSemantics(
        find.bySemanticsLabel('Decrease $_label'),
      );
      expect({up.id, down.id, field.id}, hasLength(3));
      expect(
        up,
        isSemantics(
          label: 'Increase $_label',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(down.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      tester.semantics.tap(find.semantics.byLabel('Increase $_label'));
      await tester.pump();
      expect(log, [6]);
      handle.dispose();
    });

    testWidgets('screen reader: at a bound the chip stays in the tree and '
        'reads unavailable', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_input(value: 0, min: 0, max: 9)));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Decrease $_label')),
        isSemantics(
          label: 'Decrease $_label',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Increase $_label')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: true),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a disabled field reads disabled and its '
        'chips take no press', (tester) async {
      final handle = tester.ensureSemantics();
      final log = <num>[];
      await tester.pumpWidget(
        _host(_input(value: 5, onChanged: log.add, disabled: true)),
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
      await tester.tap(_up, warnIfMissed: false);
      await tester.pump();
      expect(log, isEmpty);
      expect(_text(tester), '5');
      handle.dispose();
    });

    testWidgets('screen reader: a status message is the hint the field '
        'reads', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_input(helper: _helper, error: _error)));
      expect(
        tester.getSemantics(_editable),
        isSemantics(label: _label, hint: _error, isTextField: true),
      );
      handle.dispose();
    });

    testWidgets('contrast in every theme: the typed number reaches 4.5:1', (
      tester,
    ) async {
      final themes = [
        ('light', defaultThemeSet.light),
        ('dark', defaultThemeSet.dark!),
        ('highContrastLight', defaultThemeSet.highContrastLight!),
        ('highContrastDark', defaultThemeSet.highContrastDark!),
      ];
      final low = <String>[];
      for (final (name, theme) in themes) {
        await tester.pumpWidget(_pageHost(_input(), theme: theme));
        await tester.pumpAndSettle();
        final typed = tester.widget<EditableText>(_editable).style.color!;
        final ratio = _contrast(typed, theme.color.background.defaults.normal);
        if (ratio < 4.5) low.add('$name: typed ${ratio.toStringAsFixed(2)}:1');
      }
      expect(low, isEmpty);
    });

    testWidgets('contrast in every theme: the dimmed chip glyph at a bound '
        'and the disabled number are read off their painted colors', (
      tester,
    ) async {
      final themes = [
        ('light', defaultThemeSet.light),
        ('dark', defaultThemeSet.dark!),
        ('highContrastLight', defaultThemeSet.highContrastLight!),
        ('highContrastDark', defaultThemeSet.highContrastDark!),
      ];
      final seen = <String>[];
      for (final (name, theme) in themes) {
        final page = theme.color.background.defaults.normal;
        await tester.pumpWidget(
          _pageHost(
            _input(value: 9, max: 9, style: StratumFieldStyle.shaded),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        final ink = tester.widget<StratumCaret>(_up).customColor!;
        final dim = _opacityAbove(tester, _up);
        final under = Color.alphaBlend(_fill(tester), page);
        final dimmed = ink.withValues(alpha: ink.a * dim);
        final chip = _contrast(dimmed, under);
        if (chip >= _contrast(ink, under)) seen.add('$name chip $chip');
        await tester.pumpWidget(
          _pageHost(_input(disabled: true), theme: theme),
        );
        await tester.pumpAndSettle();
        final typed = tester
            .state<EditableTextState>(_editable)
            .renderEditable
            .text!
            .style!
            .color!;
        final off = theme.opacity.disabled;
        final faded = typed.withValues(alpha: typed.a * off);
        final underOff = Color.alphaBlend(_fill(tester), page);
        final off2 = _contrast(faded, underOff);
        if (off2 >= _contrast(typed, underOff)) seen.add('$name off $off2');
      }
      // An inactive control is exempt from the text contrast floor, so the
      // rule is only that it reads as inactive: its ratio falls below the
      // active one. A failure lists each theme and the ratio it drew.
      expect(seen, isEmpty, reason: 'inactive look no weaker than active');
    });

    testWidgets('color-only meaning: each status shows a glyph and its text '
        'under high contrast', (tester) async {
      for (final (text, glyph, error, warning, success) in [
        (_error, '⚠', _error, null, null),
        (_warning, '⚠', null, _warning, null),
        (_success, '✓', null, null, _success),
      ]) {
        await tester.pumpWidget(
          _highContrastHost(
            _input(error: error, warning: warning, success: success),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(glyph), findsOneWidget);
        expect(find.text(text), findsOneWidget);
      }
    });

    testWidgets('pointer and drag: a single press of a chip or a key steps '
        'the value, so no drag is needed', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log)));
      await tester.tap(_up);
      await tester.pump();
      expect(log, [6]);
    });

    testWidgets('value: no key or chip reports NaN', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(
        _keyboardHost(_input(value: double.nan, onChanged: log.add)),
      );
      tester.takeException();
      await tester.tap(_editable);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.tap(_up);
      await tester.pump();
      expect(log, isEmpty);
    });

    testWidgets('semantics: a field with no label reads the built-in name on '
        'its node and in both chip names', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_input(label: null)));
      expect(tester.getSemantics(_editable).label, 'Number');
      expect(find.bySemanticsLabel('Increase Number'), findsOneWidget);
      expect(find.bySemanticsLabel('Decrease Number'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('clamping: a focus loss while the app is inactive keeps the '
        'typed text and the leave that follows resuming commits it', (
      tester,
    ) async {
      final log = <num>[];
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      await tester.pumpWidget(_host(_controlled(log, min: 1, max: 100)));
      await tester.enterText(_editable, '500');
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await _leave(tester);
      expect(log, isEmpty);
      expect(_text(tester), '500');
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      tester.widget<EditableText>(_editable).focusNode.requestFocus();
      await tester.pump();
      await _leave(tester);
      expect(log, [100]);
      expect(_text(tester), '100');
    });

    testWidgets('steps: a held secondary button never repeats the step', (
      tester,
    ) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log)));
      final gesture = await tester.startGesture(
        tester.getCenter(_up),
        kind: PointerDeviceKind.mouse,
        buttons: kSecondaryMouseButton,
      );
      await tester.pump(const Duration(seconds: 1));
      await gesture.up();
      await tester.pump();
      expect(log, isEmpty);
    });

    testWidgets('theme look: the fill follows the theme with no custom '
        'style', (tester) async {
      await tester.pumpWidget(
        _pageHost(_input(), theme: defaultThemeSet.light),
      );
      await tester.pumpAndSettle();
      final light = _fill(tester);
      await tester.pumpWidget(_pageHost(_input(), theme: defaultThemeSet.dark));
      await tester.pumpAndSettle();
      expect(_fill(tester), isNot(isSameColorAs(light)));
    });
  });

  group('StratumNumberInput pointer', () {
    testWidgets('text cursor: the whole box around the text shows it, the '
        'chips a plain ink well cursor', (tester) async {
      final plain = await plainInkWellCursor(tester, _host);
      await tester.pumpWidget(_host(_input(label: null, onChanged: (_) {})));
      final box = tester.getRect(_box);
      for (final at in [
        box.topLeft + const Offset(3, 3),
        Offset(box.left + 3, box.center.dy),
        Offset(box.left + 20, box.top + 3),
        Offset(box.left + 20, box.bottom - 3),
      ]) {
        expect(await cursorAt(tester, at), SystemMouseCursors.text);
      }
      expect(await cursorAt(tester, tester.getCenter(_chip(_up))), plain);
      expect(await cursorAt(tester, tester.getCenter(_chip(_down))), plain);
    });

    testWidgets('click in the box padding focuses the field', (tester) async {
      await tester.pumpWidget(_host(_input(label: null, onChanged: (_) {})));
      final box = tester.getRect(_box);
      await tester.tapAt(box.topLeft + const Offset(3, 3));
      await tester.pump();
      expect(
        tester.state<EditableTextState>(_editable).widget.focusNode.hasFocus,
        isTrue,
      );
    });

    testWidgets('mouse cursor: a disabled box shows the forbidden cursor', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          withCursorSentinel(
            _input(label: null, onChanged: (_) {}, disabled: true),
          ),
        ),
      );
      final box = tester.getRect(_box);
      for (final at in [
        box.topLeft + const Offset(3, 3),
        tester.getCenter(_editable),
        tester.getCenter(_chip(_up)),
        tester.getCenter(_chip(_down)),
      ]) {
        expect(await cursorAt(tester, at), SystemMouseCursors.forbidden);
      }
    });
  });

  group('StratumNumberInput touch handles', () {
    const touch = TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    });

    Future<void> pumpEditor(
      WidgetTester tester, {
      bool readOnly = false,
      bool disabled = false,
    }) => tester.pumpWidget(
      _localized(
        _keyboardHost(
          _input(value: 12345, readOnly: readOnly, disabled: disabled),
        ),
      ),
    );

    bool handlesShown(WidgetTester tester) =>
        tester
            .state<EditableTextState>(_editable)
            .selectionOverlay
            ?.handlesAreVisible ??
        false;

    EditableTextState editableState(WidgetTester tester) =>
        tester.state<EditableTextState>(_editable);

    testWidgets('selection: a long press on the number draws the handles', (
      tester,
    ) async {
      await pumpEditor(tester);
      await tester.longPress(_editable);
      await tester.pumpAndSettle();
      expect(handlesShown(tester), isTrue);
    }, variant: touch);

    testWidgets('selection: a tap on the number draws the handles', (
      tester,
    ) async {
      await pumpEditor(tester);
      await tester.tap(_editable);
      await tester.pumpAndSettle();
      expect(handlesShown(tester), isTrue);
    }, variant: touch);

    testWidgets('selection: a number set by the parent after a tap hides the '
        'handles', (tester) async {
      Widget editorOf(num value) =>
          _localized(_keyboardHost(_input(value: value)));
      await tester.pumpWidget(editorOf(12345));
      final render = editableState(tester).renderEditable;
      final caret = render.getLocalRectForCaret(const TextPosition(offset: 2));
      await tester.tapAt(render.localToGlobal(caret.center));
      await tester.pumpAndSettle();
      expect(handlesShown(tester), isTrue);
      final caretAt = tester
          .widget<EditableText>(_editable)
          .controller
          .selection
          .baseOffset;
      final next = '9' * caretAt;
      await tester.pumpWidget(editorOf(num.parse(next)));
      await tester.pumpAndSettle();
      expect(_text(tester), next);
      expect(handlesShown(tester), isFalse);
    }, variant: touch);

    testWidgets('selection: a tap on an empty editor draws no handles', (
      tester,
    ) async {
      await pumpEditor(tester);
      await tester.enterText(_editable, '');
      await tester.pump();
      await tester.tap(_editable);
      await tester.pumpAndSettle();
      expect(editableState(tester).selectionOverlay, isNotNull);
      expect(handlesShown(tester), isFalse);
    }, variant: touch);

    testWidgets('selection: a keyboard selection after a long press hides '
        'the handles', (tester) async {
      await pumpEditor(tester);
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
      await pumpEditor(tester);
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
      expect(editableState(tester).selectionOverlay, isNotNull);
      expect(
        tester.widget<EditableText>(_editable).controller.selection.isCollapsed,
        isFalse,
      );
      expect(handlesShown(tester), isFalse);
    }, variant: touch);

    testWidgets('selection: a tap on the number of a read-only editor draws '
        'no handles', (tester) async {
      await pumpEditor(tester, readOnly: true);
      await tester.tap(_editable);
      await tester.pumpAndSettle();
      expect(editableState(tester).selectionOverlay, isNotNull);
      expect(handlesShown(tester), isFalse);
    }, variant: touch);

    testWidgets('selection: an editor that turns read-only after a tap draws '
        'no handles', (tester) async {
      await pumpEditor(tester);
      await tester.tap(_editable);
      await tester.pumpAndSettle();
      expect(handlesShown(tester), isTrue);
      await pumpEditor(tester, readOnly: true);
      await tester.pumpAndSettle();
      expect(handlesShown(tester), isFalse);
    }, variant: touch);

    testWidgets('selection: a press of a step chip after a tap draws no '
        'handles', (tester) async {
      await pumpEditor(tester);
      await tester.tap(_editable);
      await tester.pumpAndSettle();
      expect(handlesShown(tester), isTrue);
      await tester.tap(_up);
      await tester.pumpAndSettle();
      expect(handlesShown(tester), isFalse);
    }, variant: touch);

    testWidgets('selection: an Enter on emptied text after a long press '
        'draws no handles', (tester) async {
      await pumpEditor(tester);
      await tester.enterText(_editable, '');
      await tester.pump();
      await tester.longPress(_editable);
      await tester.pumpAndSettle();
      if (defaultTargetPlatform == TargetPlatform.android) {
        expect(
          tester.widget<EditableText>(_editable).showSelectionHandles,
          isTrue,
        );
      }
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(tester.widget<EditableText>(_editable).controller.text, '12345');
      expect(
        tester.widget<EditableText>(_editable).showSelectionHandles,
        isFalse,
      );
    }, variant: touch);

    testWidgets('selection: a Home key after a tap draws no handles', (
      tester,
    ) async {
      await tester.pumpWidget(
        _localized(_keyboardHost(_input(value: 12345, min: 0, max: 99999))),
      );
      await tester.tap(_editable);
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(_editable).showSelectionHandles,
        isTrue,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(_editable).showSelectionHandles,
        isFalse,
      );
    }, variant: touch);

    testWidgets('selection: an editor that turns disabled after a long press '
        'draws no handles', (tester) async {
      await pumpEditor(tester);
      await tester.longPress(_editable);
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(_editable).showSelectionHandles,
        isTrue,
      );
      await pumpEditor(tester, disabled: true);
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(_editable).showSelectionHandles,
        isFalse,
      );
    }, variant: touch);

    testWidgets('selection: an editor under an ancestor that turns disabled '
        'after a long press draws no handles', (tester) async {
      Widget editor({required bool disabled}) => _localized(
        _keyboardHost(
          StratumDisabledScope(disabled: disabled, child: _input(value: 12345)),
        ),
      );
      await tester.pumpWidget(editor(disabled: false));
      await tester.longPress(_editable);
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(_editable).showSelectionHandles,
        isTrue,
      );
      await tester.pumpWidget(editor(disabled: true));
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(_editable).showSelectionHandles,
        isFalse,
      );
    }, variant: touch);
  });
}
