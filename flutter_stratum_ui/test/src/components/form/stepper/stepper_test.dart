import 'package:cupertino_ui/cupertino_ui.dart'
    show DefaultCupertinoLocalizations;
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart'
    show StratumDisabled, StratumDisabledScope;
import 'package:flutter_stratum_ui/src/components/common/layout/column_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/row_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/components/form/stepper/stepper.dart';
import 'package:flutter_stratum_ui/src/themes/animation.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _unit = 'guests';
const _error = 'Error words';
const _warning = 'Warning words';
const _success = 'Success words';

Widget _stepper({
  num value = 3,
  ValueChanged<num>? onChanged,
  num? min,
  num? max,
  num step = 1,
  String? unit = _unit,
  String? label,
  VoidCallback? onRemovePressed,
  WidgetSize? size,
  String? error,
  String? warning,
  String? success,
  StratumFieldStyle style = StratumFieldStyle.outline,
  bool disabled = false,
  bool readOnly = false,
  double? customWidth,
  double? customHeight,
}) => StratumStepper(
  value: value,
  onChanged: readOnly ? null : (onChanged ?? (_) {}),
  min: min,
  max: max,
  step: step,
  unit: unit,
  label: label,
  onRemovePressed: onRemovePressed,
  size: size,
  errorText: error,
  warningText: warning,
  successText: success,
  style: style,
  disabled: disabled,
  customWidth: customWidth,
  customHeight: customHeight,
);

/// A stepper that keeps the value it reports, as a parent does, and logs each
/// report in [log].
Widget _controlled(
  List<num> log, {
  num value = 3,
  num? min,
  num? max,
  num step = 1,
  String? unit = _unit,
  VoidCallback? onRemovePressed,
  WidgetSize? size,
  StratumFieldStyle style = StratumFieldStyle.outline,
}) {
  var current = value;
  return StatefulBuilder(
    builder: (context, setState) => _stepper(
      value: current,
      onChanged: (next) {
        log.add(next);
        setState(() => current = next);
      },
      min: min,
      max: max,
      step: step,
      unit: unit,
      onRemovePressed: onRemovePressed,
      size: size,
      style: style,
    ),
  );
}

/// [child] centered under a theme and a text direction.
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

Finder get _subject => find.byType(StratumStepper);
Finder _glyph(IconData icon) => find.descendant(
  of: _subject,
  matching: find.byWidgetPredicate(
    (widget) => widget is Icon && widget.icon == icon,
  ),
);

Finder get _plus => _glyph(PhosphorIconsRegular.plus);
Finder get _minus => _glyph(PhosphorIconsRegular.minus);
Finder get _trash => _glyph(PhosphorIconsRegular.trash);

/// The button around [glyph]: the nearest layout above the glyph.
Finder _button(Finder glyph) =>
    find.ancestor(of: glyph, matching: find.byType(ContainerLayout)).first;

/// The frame, whose node holds the adjustable value.
Finder get _frame => find.byType(StratumFieldFrame);

Finder get _editable =>
    find.descendant(of: _subject, matching: find.byType(EditableText));

/// The number cell: the nearest layout above the number.
Finder get _cell =>
    find.ancestor(of: _editable, matching: find.byType(ContainerLayout)).first;

String _text(WidgetTester tester) =>
    tester.widget<EditableText>(_editable).controller.text;

TextSelection _selection(WidgetTester tester) =>
    tester.widget<EditableText>(_editable).controller.selection;

FocusNode _focusNode(WidgetTester tester) =>
    tester.widget<EditableText>(_editable).focusNode;

Future<void> _leave(WidgetTester tester) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump();
}

/// The fill a button paints, from its layout style.
Color? _fillOf(WidgetTester tester, Finder glyph) =>
    tester.widget<ContainerLayout>(_button(glyph)).style?.backgroundColor;

/// The opacity the button around [glyph] dims to: the nearest animated fade
/// around its fill box.
double _opacityOf(WidgetTester tester, Finder glyph) => tester
    .widget<AnimatedOpacity>(
      find
          .ancestor(of: _button(glyph), matching: find.byType(AnimatedOpacity))
          .first,
    )
    .opacity;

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
    find.descendant(of: _subject, matching: find.byType(DecoratedBox)),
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
  group('StratumStepper disabled look', () {
    final tokens = fakeTheme.color;

    testWidgets('disabled: the whole field fades once at the theme disabled '
        'opacity', (tester) async {
      final off = fakeTheme.opacity.disabled;
      for (final style in StratumFieldStyle.values) {
        final outline = style == StratumFieldStyle.outline;
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _host(_stepper(style: style, min: 3, error: _error, disabled: true)),
        );

        final box = outline
            ? find
                  .descendant(of: _subject, matching: find.byType(RowLayout))
                  .first
            : _cell;
        final fadedLayers = find.ancestor(
          of: box,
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
        // The minus button sits at its bound and takes no second fade.
        for (final part in [
          box,
          find.textContaining(_error),
          _editable,
          _minus,
          _plus,
        ]) {
          expect(_opacityAbove(tester, part), moreOrLessEquals(off));
        }
        final fill = outline
            ? tester.widget<RowLayout>(box).style!.backgroundColor
            : tester.widget<ContainerLayout>(box).style!.backgroundColor;
        expect(
          fill,
          outline
              ? tokens.background.control.inputOutlined
              : tokens.background.control.inputShaded,
        );
        final editable = tester.widget<EditableText>(_editable);
        expect(editable.style.color, tokens.text.defaults.primary);
        expect(editable.cursorColor, tokens.text.defaults.primary);
        for (final glyph in [_minus, _plus]) {
          expect(
            tester.widget<Icon>(glyph).color,
            tokens.icon.defaults.primary,
          );
          expect(
            _fillOf(tester, glyph),
            outline
                ? tokens.background.control.inputOutlined
                : tokens.button.shaded.normal,
          );
        }
      }
    });

    for (final style in StratumFieldStyle.values) {
      for (final (motion, appDisables, platform) in _motions) {
        for (final turns in ['disabled', 'enabled']) {
          testWidgets('the ${style.name} button at a bound keeps between its '
              'two looks as the stepper turns $turns, $motion', (tester) async {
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
                child: _stepper(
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
                _opacityAbove(tester, _minus),
                inInclusiveRange(off - 0.001, peak + 0.001),
                reason: '$at ms',
              );
              await tester.pump(const Duration(milliseconds: 25));
            }
          });
        }
      }
    }

    testWidgets('disabled: in the dark theme the buttons rest on the enabled '
        'fill of their style', (tester) async {
      final dark = defaultThemeSet.dark!;
      for (final (style, rest) in [
        (
          StratumFieldStyle.outline,
          dark.color.background.control.inputOutlined,
        ),
        (StratumFieldStyle.shaded, dark.color.button.shaded.normal),
      ]) {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          _host(_stepper(style: style, disabled: true), theme: dark),
        );

        expect(_fillOf(tester, _minus), rest);
        expect(_fillOf(tester, _plus), rest);
      }
    });

    testWidgets('disabled field: the number buttons show the field fade once, '
        'at a bound too', (tester) async {
      final off = fakeTheme.opacity.disabled;

      await tester.pumpWidget(_host(_stepper(max: 3, disabled: true)));
      await tester.pumpAndSettle();
      for (final glyph in [_plus, _minus]) {
        expect(_opacityOf(tester, glyph), 1);
        expect(_opacityAbove(tester, glyph), moreOrLessEquals(off));
      }

      await tester.pumpWidget(_host(_stepper(max: 3)));
      await tester.pumpAndSettle();
      expect(_opacityOf(tester, _plus), off);
      expect(_opacityOf(tester, _minus), 1);
    });

    testWidgets('under a fading ancestor the number keeps its usual ink and '
        'takes that one fade', (tester) async {
      await tester.pumpWidget(
        _host(StratumDisabled(disabled: true, child: _stepper())),
      );

      expect(
        tester.widget<EditableText>(_editable).style.color,
        isNot(tokens.text.defaults.tertiary),
      );
      expect(_opacityAbove(tester, _editable), fakeTheme.opacity.disabled);
      expect(_opacityAbove(tester, _plus), fakeTheme.opacity.disabled);
      expect(_opacityAbove(tester, _minus), fakeTheme.opacity.disabled);
      expect(
        tester
            .widget<RowLayout>(
              find
                  .descendant(of: _subject, matching: find.byType(RowLayout))
                  .first,
            )
            .style!
            .backgroundColor,
        tokens.background.control.inputOutlined,
      );
    });

    testWidgets('under a fading ancestor a button at its limit takes that one '
        'fade, not a second', (tester) async {
      await tester.pumpWidget(
        _host(StratumDisabled(disabled: true, child: _stepper(min: 3))),
      );

      expect(_opacityAbove(tester, _minus), fakeTheme.opacity.disabled);
      expect(_opacityAbove(tester, _plus), fakeTheme.opacity.disabled);
    });
  });

  group('StratumStepper', () {
    testWidgets('typing: a click on the number places the caret and '
        'focuses, and typing 12 then Enter reports 12 and keeps focus', (
      tester,
    ) async {
      final log = <num>[];
      await tester.pumpWidget(
        _keyboardHost(_controlled(log, value: 7, min: 0, max: 100)),
      );
      await tester.tap(_editable);
      await tester.pump();
      expect(_focusNode(tester).hasPrimaryFocus, isTrue);
      expect(_selection(tester).isValid, isTrue);
      await tester.enterText(_editable, '12');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(log, [12]);
      expect(_text(tester), '12');
      expect(_focusNode(tester).hasPrimaryFocus, isTrue);
    });

    testWidgets('typing: leaving commits the typed number and an '
        'out-of-range one clamps to the nearest bound', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, min: 1, max: 100)));
      await tester.enterText(_editable, '500');
      await tester.pump();
      expect(log, isEmpty);
      expect(_text(tester), '500');
      await _leave(tester);
      expect(log, [100]);
      expect(_text(tester), '100');
      await tester.enterText(_editable, '0');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pump();
      expect(log, [100, 1]);
      expect(_text(tester), '1');
    });

    testWidgets('typing: the decimal and separator rules of a number field '
        'hold', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, value: 2, step: 0.5)));
      await tester.enterText(_editable, '1,5a');
      await tester.pump();
      expect(_text(tester), '1.5');
      expect(log, [1.5]);
      await tester.pumpWidget(_host(_controlled(log, value: 2)));
      await tester.enterText(_editable, '-1.5');
      await tester.pump();
      expect(_text(tester), '-15');
    });

    testWidgets('number: a fractional value keeps its decimals and a whole '
        'one shows none', (tester) async {
      await tester.pumpWidget(_host(_stepper(value: 2.5, step: 0.5)));
      expect(find.text('2.5'), findsOneWidget);
      await tester.pumpWidget(_host(_stepper(value: 4.0)));
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('steps: a press of the plus button adds one step, and the '
        'step defaults to 1', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log)));
      await tester.tap(_plus);
      await tester.pump();
      expect(log, [4]);
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('steps: a press of the minus button subtracts one step', (
      tester,
    ) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, step: 2)));
      await tester.tap(_minus);
      await tester.pump();
      expect(log, [1]);
    });

    testWidgets('steps: a fractional step keeps its decimals', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, value: 0.2, step: 0.1)));
      await tester.tap(_plus);
      await tester.pump();
      await tester.tap(_plus);
      await tester.pump();
      expect(log, [0.3, 0.4]);
    });

    testWidgets('steps: a parent that refuses a step keeps showing its '
        'value', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_stepper(value: 3, onChanged: log.add)));
      await tester.tap(_plus);
      await tester.pump();
      expect(log, [4]);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('bounds: at the minimum the minus button dims and a press '
        'changes nothing', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, value: 1, min: 1)));
      await tester.pumpAndSettle();
      expect(_opacityOf(tester, _minus), lessThan(1));
      expect(_opacityOf(tester, _plus), 1);
      await tester.tap(_minus);
      await tester.pump();
      expect(log, isEmpty);
      await tester.tap(_plus);
      await tester.pump();
      expect(log, [2]);
    });

    testWidgets('bounds: at the maximum the plus button dims and a press '
        'changes nothing', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, value: 9, max: 9)));
      await tester.pumpAndSettle();
      expect(_opacityOf(tester, _plus), lessThan(1));
      expect(_opacityOf(tester, _minus), 1);
      await tester.tap(_plus);
      await tester.pump();
      expect(log, isEmpty);
    });

    testWidgets('bounds: a disabled stepper takes no press on either button '
        'and its buttons dim once', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(
        _host(_stepper(onChanged: log.add, disabled: true, min: 0, max: 9)),
      );
      await tester.pumpAndSettle();
      await tester.tap(_plus, warnIfMissed: false);
      await tester.tap(_minus, warnIfMissed: false);
      await tester.pump();
      expect(log, isEmpty);
      // Each button sits under the field's one fade.
      expect(_opacityAbove(tester, _plus), fakeTheme.opacity.disabled);
      expect(_opacityAbove(tester, _minus), fakeTheme.opacity.disabled);
    });

    testWidgets('bounds: a null bound leaves that side open', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, value: 0, max: 1)));
      await tester.tap(_minus);
      await tester.pump();
      expect(log, [-1]);
    });

    testWidgets('read only: without onChanged both buttons are unavailable '
        'and no key or action steps', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_keyboardHost(_stepper(readOnly: true)));
      for (final label in ['Increase $_unit', 'Decrease $_unit']) {
        expect(
          tester.getSemantics(find.bySemanticsLabel(label)),
          isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
        );
      }
      final data = tester.getSemantics(_frame).getSemanticsData();
      expect(data.hasAction(SemanticsAction.increase), isFalse);
      expect(data.hasAction(SemanticsAction.decrease), isFalse);
      handle.dispose();
    });

    testWidgets('read only: a press on the number, Delete, and Backspace '
        'change nothing and open no text input', (tester) async {
      final log = <num>[];
      var removed = 0;
      await tester.pumpWidget(
        _keyboardHost(
          StratumStepper(
            value: 1,
            min: 1,
            unit: _unit,
            onRemovePressed: () => removed++,
          ),
        ),
      );
      await tester.tap(_editable, kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(tester.testTextInput.hasAnyClients, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      await tester.pump();
      expect(_text(tester), '1');
      expect(removed, 0);
      expect(log, isEmpty);
    });

    testWidgets('hold: each tick of a held button adds one step and the '
        'release adds none', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log)));
      final gesture = await tester.startGesture(tester.getCenter(_plus));
      await tester.pump(const Duration(milliseconds: 300));
      expect(log, isEmpty);
      await tester.pump(const Duration(milliseconds: 350));
      expect(log, [4, 5, 6]);
      await gesture.up();
      await tester.pump();
      expect(log, [4, 5, 6]);
      await tester.pump(const Duration(seconds: 1));
      expect(log, [4, 5, 6]);
    });

    testWidgets('hold: a held minus button repeats down and stops at the '
        'minimum', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, min: 1)));
      final gesture = await tester.startGesture(tester.getCenter(_minus));
      await tester.pump(const Duration(seconds: 2));
      await gesture.up();
      await tester.pump();
      expect(log, [2, 1]);
    });

    for (final (moment, held, byAncestor) in [
      ('before the repeat starts', const Duration(milliseconds: 300), false),
      ('while it repeats', const Duration(milliseconds: 650), false),
      ('by an ancestor mid-repeat', const Duration(milliseconds: 650), true),
    ]) {
      testWidgets('hold: a stepper that turns disabled $moment sends no '
          'further step, also once enabled under the same press', (
        tester,
      ) async {
        final log = <num>[];
        num value = 3;
        var isOff = false;
        late StateSetter rebuild;
        await tester.pumpWidget(
          _host(
            StatefulBuilder(
              builder: (context, setState) {
                rebuild = setState;
                final field = _stepper(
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
        Color? fill() => _fillOf(tester, _plus);
        final idle = fill();
        final gesture = await tester.startGesture(tester.getCenter(_plus));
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

    testWidgets('hold: a stepper the app removes under a held press sends no '
        'further step and takes the release without an error', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log)));
      final gesture = await tester.startGesture(tester.getCenter(_plus));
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

    testWidgets('hold: a drag that starts on a button scrolls and never '
        'steps the value, however long it is held', (tester) async {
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
      final gesture = await tester.startGesture(tester.getCenter(_plus));
      await gesture.moveBy(const Offset(0, -60));
      await gesture.moveBy(const Offset(0, -60));
      await tester.pump(const Duration(seconds: 1));
      await gesture.up();
      await tester.pump();
      expect(log, isEmpty);
      expect(scroll.offset, greaterThan(0));
    });

    testWidgets('delete: with onRemovePressed and the value at the minimum '
        'the minus button draws the trash and a press removes once with no '
        'step', (tester) async {
      final log = <num>[];
      var removed = 0;
      await tester.pumpWidget(
        _host(
          _controlled(log, value: 1, min: 1, onRemovePressed: () => removed++),
        ),
      );
      expect(_trash, findsOneWidget);
      expect(_minus, findsNothing);
      await tester.tap(_trash);
      await tester.pump();
      expect(removed, 1);
      expect(log, isEmpty);
    });

    testWidgets('delete: a held trash button removes once, never repeating', (
      tester,
    ) async {
      var removed = 0;
      await tester.pumpWidget(
        _host(
          _controlled([], value: 1, min: 1, onRemovePressed: () => removed++),
        ),
      );
      final gesture = await tester.startGesture(tester.getCenter(_trash));
      await tester.pump(const Duration(seconds: 2));
      await gesture.up();
      await tester.pump();
      expect(removed, 1);
    });

    testWidgets('delete: holding the minus down to the minimum never removes '
        'on the release', (tester) async {
      final log = <num>[];
      var removed = 0;
      await tester.pumpWidget(
        _host(
          _controlled(log, value: 2, min: 1, onRemovePressed: () => removed++),
        ),
      );
      final gesture = await tester.startGesture(tester.getCenter(_minus));
      await tester.pump(const Duration(seconds: 2));
      await gesture.up();
      await tester.pump();
      expect(log, [1]);
      expect(removed, 0);
    });

    testWidgets('delete: above the minimum the minus button keeps its '
        'minus and the trash shows again at the minimum', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(
        _host(_controlled(log, value: 2, min: 1, onRemovePressed: () {})),
      );
      expect(_minus, findsOneWidget);
      expect(_trash, findsNothing);
      await tester.tap(_minus);
      await tester.pump();
      expect(_trash, findsOneWidget);
    });

    testWidgets('delete: without onRemovePressed the value at the minimum '
        'keeps the dimmed minus', (tester) async {
      await tester.pumpWidget(_host(_stepper(value: 1, min: 1)));
      expect(_minus, findsOneWidget);
      expect(_trash, findsNothing);
    });

    testWidgets('delete: the trash reads as a removal of the target and '
        'never as a decrease', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_stepper(value: 1, min: 1, onRemovePressed: () {})),
      );
      final node = tester.getSemantics(find.bySemanticsLabel('Remove $_unit'));
      expect(
        node,
        isSemantics(
          label: 'Remove $_unit',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(find.bySemanticsLabel(RegExp('Decrease')), findsNothing);
      handle.dispose();
    });

    testWidgets('delete: the trash draws in the negative icon color', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_stepper(value: 1, min: 1, onRemovePressed: () {})),
      );
      expect(
        tester.widget<Icon>(_trash).color,
        fakeTheme.color.icon.color.negative,
      );
    });

    testWidgets('keyboard: Tab reaches the stepper as one stop and the '
        'buttons take none', (tester) async {
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              _stepper(),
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
      expect(_focusNode(tester).hasPrimaryFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(other.hasFocus, isTrue);
    });

    testWidgets('keyboard: the Up and Down keys add and subtract one step', (
      tester,
    ) async {
      final log = <num>[];
      await tester.pumpWidget(_keyboardHost(_controlled(log)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect(log, [4, 5, 4]);
    });

    testWidgets('keyboard: Left and Right move the caret in the number and '
        'change no value, while Up and Down still step', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_keyboardHost(_controlled(log, value: 123)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_selection(tester), const TextSelection.collapsed(offset: 3));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(_selection(tester), const TextSelection.collapsed(offset: 1));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(_selection(tester), const TextSelection.collapsed(offset: 2));
      expect(log, isEmpty);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(log, [124]);
    });

    testWidgets('keyboard: Home and End jump to the minimum and the maximum', (
      tester,
    ) async {
      final log = <num>[];
      await tester.pumpWidget(_keyboardHost(_controlled(log, min: 2, max: 40)));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      expect(log, [40, 2]);
    });

    testWidgets('keyboard: Page Up and Page Down change the value by ten '
        'steps and stop at the bounds', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(
        _keyboardHost(_controlled(log, value: 50, min: 0, max: 100, step: 2)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.pageUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      expect(log, [70, 50, 30, 10, 0]);
    });

    testWidgets('keyboard: Up at the maximum and Down at the minimum change '
        'nothing', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(
        _keyboardHost(_controlled(log, value: 9, min: 9, max: 9)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      expect(log, isEmpty);
    });

    testWidgets('keyboard: a disabled stepper takes no focus', (tester) async {
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              _stepper(disabled: true),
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
      expect(other.hasFocus, isTrue);
    });

    testWidgets('right to left: the minus button sits on the right and the '
        'plus button on the left', (tester) async {
      await tester.pumpWidget(
        _host(_stepper(), textDirection: TextDirection.ltr),
      );
      final minusLeft = tester.getCenter(_minus).dx;
      final plusLeft = tester.getCenter(_plus).dx;
      expect(minusLeft, lessThan(plusLeft));
      await tester.pumpWidget(
        _host(_stepper(), textDirection: TextDirection.rtl),
      );
      expect(
        tester.getCenter(_minus).dx,
        greaterThan(tester.getCenter(_plus).dx),
      );
    });

    testWidgets('width: a long number widens the box past its size minimum '
        'and nothing clips', (tester) async {
      await tester.pumpWidget(_host(_stepper(value: 1000000000000)));
      expect(tester.getSize(_frame).width, greaterThan(120));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(_host(_stepper(value: 3)));
      expect(tester.getSize(_frame).width, 120);
    });

    testWidgets('width: a long number never pushes a button off the box', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(_stepper(value: 1000000000000, size: WidgetSize.small)),
      );
      final box = tester.getRect(_frame);
      expect(box.contains(tester.getRect(_minus).center), isTrue);
      expect(box.contains(tester.getRect(_plus).center), isTrue);
    });

    testWidgets('status: each status text shows in the status row with its '
        'glyph', (tester) async {
      for (final (text, glyph, error, warning, success) in [
        (_error, '⚠', _error, null, null),
        (_warning, '⚠', null, _warning, null),
        (_success, '✓', null, null, _success),
      ]) {
        await tester.pumpWidget(
          _host(_stepper(error: error, warning: warning, success: success)),
        );
        expect(find.text(glyph), findsOneWidget);
        expect(find.text(text), findsOneWidget);
      }
    });

    testWidgets('status: no status text shows no status row', (tester) async {
      await tester.pumpWidget(_host(_stepper()));
      expect(find.text('⚠'), findsNothing);
      expect(find.text('✓'), findsNothing);
    });

    for (final (size, box, width, button) in [
      (WidgetSize.large, 48.0, 150.0, 40.0),
      (WidgetSize.medium, 40.0, 120.0, 32.0),
      (WidgetSize.small, 32.0, 88.0, 24.0),
    ]) {
      testWidgets('size: ${size.name} draws a $width by $box px box with '
          '$button px wide buttons', (tester) async {
        await tester.pumpWidget(_host(_stepper(size: size)));
        expect(tester.getSize(_frame), Size(width, box));
        for (final glyph in [_plus, _minus]) {
          expect(tester.getSize(_button(glyph)), Size(button, box));
        }
      });
    }

    testWidgets('size: the custom width sets the least width of the box', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_stepper(customWidth: 240)));
      expect(tester.getSize(_frame).width, 240);
      await tester.pumpWidget(_host(_stepper(customWidth: 60)));
      expect(tester.getSize(_frame).width, greaterThanOrEqualTo(60));
      expect(tester.takeException(), isNull);
    });

    testWidgets('size: with a custom width the number cell fills the space '
        'between the buttons in both styles', (tester) async {
      for (final (style, gap) in [
        (StratumFieldStyle.outline, 1.0),
        (StratumFieldStyle.shaded, 4.0),
      ]) {
        await tester.pumpWidget(
          _host(_stepper(style: style, customWidth: 240)),
        );
        final cell = tester.getRect(
          find
              .ancestor(
                of: find.text('3'),
                matching: find.byType(ContainerLayout),
              )
              .first,
        );
        expect(cell.left, tester.getRect(_button(_minus)).right + gap);
        expect(cell.right, tester.getRect(_button(_plus)).left - gap);
      }
    });

    testWidgets('size: the custom height picks the step and the buttons '
        'follow the step', (tester) async {
      await tester.pumpWidget(_host(_stepper(customHeight: 41)));
      expect(tester.getSize(_frame).height, 41);
      expect(tester.getSize(_button(_plus)).width, 32);
    });

    testWidgets('size: a small box rounds its corners by the small radius '
        'and a medium one by the medium radius', (tester) async {
      for (final (size, radius) in [
        (WidgetSize.small, 8.0),
        (WidgetSize.medium, 10.0),
      ]) {
        await tester.pumpWidget(_host(_stepper(size: size)));
        final styled = tester
            .widgetList<RowLayout>(
              find.descendant(of: _subject, matching: find.byType(RowLayout)),
            )
            .map((row) => row.style?.borderRadius)
            .whereType<BorderRadius>();
        expect(styled, contains(BorderRadius.circular(radius)));
      }
    });

    testWidgets('cursor: the number cell shows the text cursor, an enabled '
        'button the cursor a plain ink well shows, and a disabled one the '
        'forbidden cursor', (tester) async {
      final plain = await plainInkWellCursor(tester, _host);
      await tester.pumpWidget(_host(_stepper(max: 3, customWidth: 240)));
      final cell = tester.getRect(_cell);
      for (final at in [
        cell.center,
        Offset(cell.left + 3, cell.center.dy),
        Offset(cell.right - 3, cell.top + 3),
      ]) {
        expect(await cursorAt(tester, at), SystemMouseCursors.text);
      }
      expect(await cursorAt(tester, tester.getCenter(_minus)), plain);
      expect(
        await cursorAt(tester, tester.getCenter(_plus)),
        SystemMouseCursors.forbidden,
      );
    });

    testWidgets('mouse cursor: a disabled stepper shows the forbidden cursor '
        'over its whole box', (tester) async {
      await tester.pumpWidget(
        _host(withCursorSentinel(_stepper(disabled: true, customWidth: 240))),
      );
      final cell = tester.getRect(_cell);
      for (final at in [
        cell.center,
        Offset(cell.left + 3, cell.center.dy),
        tester.getCenter(_minus),
        tester.getCenter(_plus),
        tester.getTopLeft(_subject) + const Offset(3, 3),
      ]) {
        expect(await cursorAt(tester, at), SystemMouseCursors.forbidden);
      }
    });

    testWidgets('focus: a first mouse press on a button focuses the number '
        'while another field holds the focus, and a touch on a button leaves '
        'the focus and the on-screen keyboard alone', (tester) async {
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              _stepper(),
              Focus(
                focusNode: other,
                child: const SizedBox(width: 20, height: 20),
              ),
            ],
          ),
        ),
      );
      other.requestFocus();
      await tester.pump();
      await tester.tap(_plus);
      await tester.pump();
      expect(other.hasPrimaryFocus, isTrue);
      expect(tester.testTextInput.isVisible, isFalse);
      await tester.tap(_plus, kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(_focusNode(tester).hasPrimaryFocus, isTrue);
      other.requestFocus();
      await tester.pump();
      await tester.tap(_editable, kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(_focusNode(tester).hasPrimaryFocus, isTrue);
    });

    testWidgets('focus: a mouse press on a button while the number holds '
        'the focus keeps the focus, so the keys still step', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(
        TapRegionSurface(child: _keyboardHost(_controlled(log))),
      );
      await tester.tap(_editable, kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(_focusNode(tester).hasPrimaryFocus, isTrue);
      await tester.tap(_plus, kind: PointerDeviceKind.mouse);
      await tester.pump();
      expect(_focusNode(tester).hasPrimaryFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(log, [4, 5]);
    });

    testWidgets('look: hover and press paint the drawn button fills in both '
        'styles', (tester) async {
      final tokens = fakeTheme.color;
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      for (final (style, idle) in [
        (StratumFieldStyle.outline, tokens.background.control.inputOutlined),
        (StratumFieldStyle.shaded, tokens.button.shaded.normal),
      ]) {
        await tester.pumpWidget(_host(_stepper(style: style)));
        await tester.pumpAndSettle();
        expect(_fillOf(tester, _plus), isSameColorAs(idle));
        await mouse.moveTo(tester.getCenter(_plus));
        await tester.pumpAndSettle();
        expect(
          _fillOf(tester, _plus),
          isSameColorAs(Color.alphaBlend(tokens.state.hoverLight, idle)),
        );
        await mouse.down(tester.getCenter(_plus));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          _fillOf(tester, _plus),
          isSameColorAs(Color.alphaBlend(tokens.state.pressLight, idle)),
        );
        await mouse.up();
        await tester.pumpAndSettle();
        await mouse.moveTo(Offset.zero);
        await tester.pumpAndSettle();
        expect(_fillOf(tester, _plus), isSameColorAs(idle));
      }
    });

    testWidgets('value: a NaN value reports its own debug message', (
      tester,
    ) async {
      final reported = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = previous);
      await tester.pumpWidget(_host(_stepper(value: double.nan)));
      expect(reported, hasLength(1));
      expect(reported.single.exceptionAsString(), contains('NaN'));
    });

    testWidgets('bounds: a minimum above the maximum asserts', (tester) async {
      expect(
        () => StratumStepper(value: 0, min: 5, max: 1),
        throwsAssertionError,
      );
      expect(() => const StratumStepper(value: 0, min: 5), returnsNormally);
      expect(() => const StratumStepper(value: 0, max: 1), returnsNormally);
    });

    testWidgets('bounds: a step of zero or less asserts', (tester) async {
      expect(() => StratumStepper(value: 0, step: 0), throwsAssertionError);
      expect(() => StratumStepper(value: 0, step: -1), throwsAssertionError);
    });

    testWidgets('bounds: a value outside the range shows the nearest bound '
        'and reports an error in debug', (tester) async {
      final reported = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = previous);
      await tester.pumpWidget(_host(_stepper(value: 200, min: 0, max: 100)));
      expect(find.text('100'), findsOneWidget);
      expect(reported, hasLength(1));
      await tester.pumpWidget(_host(_stepper(value: -3, min: 0, max: 100)));
      expect(find.text('0'), findsOneWidget);
      expect(reported, hasLength(2));
    });

    testWidgets('bounds: a value inside the range reports nothing', (
      tester,
    ) async {
      final reported = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = reported.add;
      addTearDown(() => FlutterError.onError = previous);
      await tester.pumpWidget(_host(_stepper(value: 5, min: 0, max: 100)));
      expect(reported, isEmpty);
    });

    testWidgets('value: a new value from the parent replaces the number', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_stepper(value: 5)));
      await tester.pumpWidget(_host(_stepper(value: 8)));
      expect(find.text('8'), findsOneWidget);
    });
  });

  group('StratumStepper accessibility gate', () {
    testWidgets('contrast and labels: the number and the named buttons '
        'pass', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_stepper()));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('keyboard and focus: Tab reaches the stepper with a ring and '
        'Tab again leaves it', (tester) async {
      final other = FocusNode();
      addTearDown(other.dispose);
      await tester.pumpWidget(
        _keyboardHost(
          ColumnLayout(
            mainAxisSize: MainAxisSize.min,
            children: [
              _stepper(),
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
          child: _host(_stepper(error: error)),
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
            _stepper(
              value: 123456,
              error: 'An error message long enough to wrap onto lines',
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    for (final size in [
      WidgetSize.small,
      WidgetSize.medium,
      WidgetSize.large,
    ]) {
      testWidgets(
        'text scale: the number lays out on one line with no truncation at '
        '${size.name} at twice the text size',
        (tester) async {
          await tester.pumpWidget(
            MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(2)),
              child: _host(_stepper(size: size, value: 1234)),
            ),
          );
          expect(_text(tester), '1234');
          final number = tester.state<EditableTextState>(_editable);
          final editable = number.renderEditable;
          expect(editable.maxLines, 1);
          expect(
            editable.size.width,
            closeTo(editable.getMaxIntrinsicWidth(double.infinity), 0.01),
          );
        },
      );
    }

    testWidgets('target size: the buttons keep their drawn size, under the '
        'platform minimum by design, each meets 24 by 24, and the keys are '
        'the equivalent control', (tester) async {
      final handle = tester.ensureSemantics();
      final log = <num>[];
      await tester.pumpWidget(
        _keyboardHost(_controlled(log, size: WidgetSize.small)),
      );
      await expectLater(
        tester,
        meetsGuideline(
          const MinimumTapTargetGuideline(size: Size(24, 24), link: ''),
        ),
      );
      for (final glyph in [_plus, _minus]) {
        expect(tester.getSize(_button(glyph)), const Size(24, 32));
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      expect(log, [4]);
      handle.dispose();
    });

    testWidgets('caret: it draws 1 point wide', (tester) async {
      await tester.pumpWidget(_host(_stepper()));
      expect(
        tester.state<EditableTextState>(_editable).renderEditable.cursorWidth,
        1,
      );
    });

    testWidgets('border align: the shaded number cell draws its border inside '
        'at rest and outside with a status', (tester) async {
      double align() =>
          tester.widget<ContainerLayout>(_cell).style!.border!.top.strokeAlign;

      await tester.pumpWidget(_host(_stepper(style: StratumFieldStyle.shaded)));
      await tester.pumpAndSettle();
      expect(align(), BorderSide.strokeAlignInside);

      await tester.pumpWidget(
        _host(_stepper(style: StratumFieldStyle.shaded, error: _error)),
      );
      await tester.pumpAndSettle();
      expect(align(), BorderSide.strokeAlignOutside);
    });

    testWidgets('border align: the outline box draws its border outside', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_stepper()));
      await tester.pumpAndSettle();
      final box = tester
          .widgetList<RowLayout>(
            find.descendant(of: _subject, matching: find.byType(RowLayout)),
          )
          .map((layout) => layout.style?.border)
          .whereType<Border>()
          .first;
      expect(box.top.strokeAlign, BorderSide.strokeAlignOutside);
    });

    testWidgets('focus ring: the outline style rings the whole box and the '
        'shaded style rings the number cell alone', (tester) async {
      for (final style in StratumFieldStyle.values) {
        await tester.pumpWidget(_keyboardHost(_stepper(style: style)));
        await tester.pumpAndSettle();
        final ring = find.ancestor(
          of: find.text('3'),
          matching: find.byType(StratumFocusBorder),
        );
        expect(ring, findsOneWidget, reason: style.name);
        final cell = tester.getRect(
          find
              .ancestor(
                of: find.text('3'),
                matching: find.byType(ContainerLayout),
              )
              .first,
        );
        final box = Rect.fromLTRB(
          tester.getRect(_button(_minus)).left,
          cell.top,
          tester.getRect(_button(_plus)).right,
          cell.bottom,
        );
        expect(
          tester.getRect(ring),
          style == StratumFieldStyle.outline ? box : cell,
          reason: style.name,
        );
        expect(
          tester.widget<StratumFocusBorder>(ring).borderRadius,
          BorderRadius.circular(10),
          reason: style.name,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(
          tester.widget<StratumFocusBorder>(ring).state,
          FullWidgetState.focused,
          reason: style.name,
        );
      }
      await tester.pumpWidget(
        _host(
          _stepper(style: StratumFieldStyle.shaded, size: WidgetSize.small),
        ),
      );
      expect(
        tester
            .widget<StratumFocusBorder>(
              find.ancestor(
                of: find.text('3'),
                matching: find.byType(StratumFocusBorder),
              ),
            )
            .borderRadius,
        BorderRadius.circular(8),
      );
    });

    testWidgets('screen reader: an adjustable value with the unit in its '
        'value and in the value an increase or a decrease gives', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_stepper(value: 3, min: 0, max: 10)));
      final node = tester.getSemantics(_frame);
      expect(
        node,
        isSemantics(
          value: '3 $_unit',
          increasedValue: '4 $_unit',
          decreasedValue: '2 $_unit',
          isFocusable: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      expect(node.getSemanticsData().role, SemanticsRole.none);
      handle.dispose();
    });

    testWidgets('screen reader: the number reads as a text field with the '
        'label, the value with the unit, and increase and decrease '
        'actions', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(_stepper(label: 'Adults', value: 3, min: 0, max: 10)),
      );
      expect(
        tester.getSemantics(_editable),
        isSemantics(
          label: 'Adults',
          value: '3 $_unit',
          increasedValue: '4 $_unit',
          decreasedValue: '2 $_unit',
          isTextField: true,
          hasIncreaseAction: true,
          hasDecreaseAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a selection set past the number text, as '
        'the value with the unit would allow, clamps to the text and raises '
        'no error', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_keyboardHost(_controlled(<num>[], value: 3)));
      await tester.tap(_editable, kind: PointerDeviceKind.mouse);
      await tester.pump();
      final node = tester.getSemantics(_editable);
      expect(node, isSemantics(value: '3 $_unit', isTextField: true));
      const valueLength = '3 $_unit'.length;
      node.owner!.performAction(node.id, SemanticsAction.setSelection, {
        'base': 0,
        'extent': valueLength,
      });
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(
        _selection(tester),
        const TextSelection(baseOffset: 0, extentOffset: 1),
      );
      node.owner!.performAction(node.id, SemanticsAction.setSelection, {
        'base': valueLength,
        'extent': valueLength,
      });
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(_selection(tester), const TextSelection.collapsed(offset: 1));
      final atEnd = tester.getSemantics(_editable).getSemanticsData();
      expect(
        atEnd.hasAction(SemanticsAction.moveCursorForwardByCharacter),
        isFalse,
      );
      expect(atEnd.textSelection, const TextSelection.collapsed(offset: 1));
      handle.dispose();
    });

    testWidgets('screen reader: a label names the value node and fills the '
        'target in every button name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          _stepper(label: 'Adults', value: 1, min: 1, onRemovePressed: () {}),
        ),
      );
      expect(
        tester.getSemantics(_frame),
        isSemantics(label: 'Adults', value: '1 $_unit', isFocusable: true),
      );
      expect(find.bySemanticsLabel('Remove Adults'), findsOneWidget);
      await tester.pumpWidget(_host(_stepper(label: 'Adults', value: 3)));
      expect(find.bySemanticsLabel('Increase Adults'), findsOneWidget);
      expect(find.bySemanticsLabel('Decrease Adults'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('read only: delete mode leaves the trash unavailable and a '
        'press removes nothing', (tester) async {
      final handle = tester.ensureSemantics();
      var removed = 0;
      await tester.pumpWidget(
        _host(
          _stepper(
            readOnly: true,
            value: 1,
            min: 1,
            onRemovePressed: () => removed++,
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Remove $_unit')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      await tester.tap(_trash, warnIfMissed: false);
      await tester.pump();
      expect(removed, 0);
      handle.dispose();
    });

    testWidgets('screen reader: with no label and no unit the value is the '
        'bare number, and the node and both buttons read the built-in name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_stepper(value: 3, unit: null)));
      expect(
        tester.getSemantics(_frame),
        isSemantics(
          label: 'Number',
          value: '3',
          increasedValue: '4',
          decreasedValue: '2',
        ),
      );
      expect(find.bySemanticsLabel('Increase Number'), findsOneWidget);
      expect(find.bySemanticsLabel('Decrease Number'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('screen reader: the increase and decrease actions step the '
        'value by one step', (tester) async {
      final handle = tester.ensureSemantics();
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, step: 2)));
      tester.semantics.increase(find.semantics.byValue('3 $_unit'));
      await tester.pump();
      tester.semantics.decrease(find.semantics.byValue('5 $_unit'));
      await tester.pump();
      expect(log, [5, 3]);
      handle.dispose();
    });

    testWidgets('screen reader: each button keeps its own named node and tap '
        'action beside the value node', (tester) async {
      final handle = tester.ensureSemantics();
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log, min: 0, max: 10)));
      final field = tester.getSemantics(_frame);
      final up = tester.getSemantics(find.bySemanticsLabel('Increase $_unit'));
      final down = tester.getSemantics(
        find.bySemanticsLabel('Decrease $_unit'),
      );
      expect({up.id, down.id, field.id}, hasLength(3));
      expect(
        up,
        isSemantics(
          label: 'Increase $_unit',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      expect(down.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      tester.semantics.tap(find.semantics.byLabel('Increase $_unit'));
      await tester.pump();
      expect(log, [4]);
      handle.dispose();
    });

    testWidgets('screen reader: at a bound the button stays in the tree and '
        'reads unavailable while the other stays active', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_stepper(value: 0, min: 0, max: 9)));
      expect(
        tester.getSemantics(find.bySemanticsLabel('Decrease $_unit')),
        isSemantics(
          label: 'Decrease $_unit',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Increase $_unit')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: true),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a disabled stepper reads disabled and its '
        'buttons take no press', (tester) async {
      final handle = tester.ensureSemantics();
      final log = <num>[];
      await tester.pumpWidget(
        _host(_stepper(onChanged: log.add, disabled: true)),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Increase $_unit')),
        isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
      expect(
        tester.getSemantics(_frame),
        isSemantics(value: '3 $_unit', hasEnabledState: true, isEnabled: false),
      );
      await tester.tap(_plus, warnIfMissed: false);
      await tester.pump();
      expect(log, isEmpty);
      handle.dispose();
    });

    testWidgets('screen reader: a status message is the hint the stepper '
        'reads', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_stepper(error: _error)));
      expect(tester.getSemantics(_frame), isSemantics(hint: _error));
      handle.dispose();
    });

    testWidgets('contrast in every theme: the number reaches 4.5:1', (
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
        await tester.pumpWidget(_pageHost(_stepper(), theme: theme));
        await tester.pumpAndSettle();
        final typed = tester.widget<EditableText>(_editable).style.color!;
        final ratio = _contrast(typed, theme.color.background.defaults.normal);
        if (ratio < 4.5) low.add('$name: number ${ratio.toStringAsFixed(2)}:1');
      }
      expect(low, isEmpty);
    });

    testWidgets('color-only meaning: each status shows a glyph and its text '
        'under high contrast, and the trash shows a glyph beside its '
        'color', (tester) async {
      for (final (text, glyph, error, warning, success) in [
        (_error, '⚠', _error, null, null),
        (_warning, '⚠', null, _warning, null),
        (_success, '✓', null, null, _success),
      ]) {
        await tester.pumpWidget(
          _highContrastHost(
            _stepper(error: error, warning: warning, success: success),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(glyph), findsOneWidget);
        expect(find.text(text), findsOneWidget);
      }
      await tester.pumpWidget(
        _highContrastHost(_stepper(value: 1, min: 1, onRemovePressed: () {})),
      );
      await tester.pumpAndSettle();
      expect(_trash, findsOneWidget);
    });

    testWidgets('pointer and drag: a single press of a button or a key steps '
        'the value, so no drag is needed', (tester) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log)));
      await tester.tap(_plus);
      await tester.pump();
      expect(log, [4]);
    });

    testWidgets('keyboard: in delete mode Delete and Backspace edit the '
        'number and remove only once the number text is empty, and no arrow '
        'key removes', (tester) async {
      final log = <num>[];
      var removed = 0;
      await tester.pumpWidget(
        _keyboardHost(
          _controlled(log, value: 1, min: 1, onRemovePressed: () => removed++),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.pageDown);
      expect(removed, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      await tester.pump();
      expect(_text(tester), '');
      expect(removed, 0);
      await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      expect(removed, 1);
      await tester.sendKeyEvent(LogicalKeyboardKey.delete);
      expect(removed, 2);
      expect(log, isEmpty);
    });

    testWidgets('keyboard: Delete and Backspace do nothing above the minimum '
        'or without onRemovePressed or when read only', (tester) async {
      var removed = 0;
      for (final stepper in [
        _stepper(value: 2, min: 1, onRemovePressed: () => removed++),
        _stepper(value: 1, min: 1),
        _stepper(
          readOnly: true,
          value: 1,
          min: 1,
          onRemovePressed: () => removed++,
        ),
      ]) {
        await tester.pumpWidget(_keyboardHost(stepper));
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.delete);
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
      }
      expect(removed, 0);
    });

    testWidgets('screen reader: the value node offers the remove action in '
        'delete mode only', (tester) async {
      final handle = tester.ensureSemantics();
      var removed = 0;
      await tester.pumpWidget(
        _host(_stepper(value: 1, min: 1, onRemovePressed: () => removed++)),
      );
      final node = tester.getSemantics(_frame);
      final ids = node.getSemanticsData().customSemanticsActionIds ?? <int>[];
      expect(
        [for (final id in ids) CustomSemanticsAction.getAction(id)?.label],
        ['Remove $_unit'],
      );
      node.owner!.performAction(
        node.id,
        SemanticsAction.customAction,
        CustomSemanticsAction.getIdentifier(
          const CustomSemanticsAction(label: 'Remove $_unit'),
        ),
      );
      expect(removed, 1);
      await tester.pumpWidget(
        _host(_stepper(value: 2, min: 1, onRemovePressed: () => removed++)),
      );
      final above = tester.getSemantics(_frame);
      expect(above.getSemanticsData().customSemanticsActionIds, isEmpty);
      handle.dispose();
    });

    testWidgets('steps: a held secondary button never repeats the step', (
      tester,
    ) async {
      final log = <num>[];
      await tester.pumpWidget(_host(_controlled(log)));
      final gesture = await tester.startGesture(
        tester.getCenter(_plus),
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
        _pageHost(_stepper(), theme: defaultThemeSet.light),
      );
      await tester.pumpAndSettle();
      final light = _fill(tester);
      await tester.pumpWidget(
        _pageHost(_stepper(), theme: defaultThemeSet.dark),
      );
      await tester.pumpAndSettle();
      expect(_fill(tester), isNot(isSameColorAs(light)));
    });
  });

  group('StratumStepper touch handles', () {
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
          _stepper(value: 12345, readOnly: readOnly, disabled: disabled),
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
      expect(_selection(tester).isCollapsed, isFalse);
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

    testWidgets('selection: a press of a step button after a tap draws no '
        'handles', (tester) async {
      await pumpEditor(tester);
      await tester.tap(_editable);
      await tester.pumpAndSettle();
      expect(handlesShown(tester), isTrue);
      await tester.tap(_plus);
      await tester.pumpAndSettle();
      expect(handlesShown(tester), isFalse);
    }, variant: touch);

    testWidgets('selection: a mouse press on a step button draws no handles', (
      tester,
    ) async {
      await tester.pumpWidget(
        _localized(_keyboardHost(_stepper(value: 12345, max: 12345))),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(_plus),
        kind: PointerDeviceKind.mouse,
      );
      await gesture.up();
      await tester.pumpAndSettle();
      expect(_focusNode(tester).hasFocus, isTrue);
      expect(handlesShown(tester), isFalse);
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
          StratumDisabledScope(
            disabled: disabled,
            child: _stepper(value: 12345),
          ),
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
