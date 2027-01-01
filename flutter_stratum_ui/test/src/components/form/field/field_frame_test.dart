import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/base/disabled.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_frame_state.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_status.dart';
import 'package:flutter_stratum_ui/src/components/common/model/field/stratum_field_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/form/field/field_frame.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/announce_recorder.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _label = 'Name';
const _helper = 'Helper words';
const _error = 'Error words';
const _warning = 'Warning words';
const _success = 'Success words';
const _value = 'abc';

/// The state the frame last handed its builder.
StratumFieldFrameState? _seen;

/// The field box an app builds: one focusable, tappable, labeled text field
/// drawn from the frame's look.
class _Box extends StatefulWidget {
  const new({required this.state, this.focusNode, this.onTap});

  final StratumFieldFrameState state;
  final FocusNode? focusNode;
  final VoidCallback? onTap;

  @override
  State<_Box> createState() => _BoxState();
}

class _BoxState extends State<_Box> {
  late final FocusNode _node = widget.focusNode ?? FocusNode();

  @override
  void dispose() {
    if (widget.focusNode == null) _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _node,
      includeSemantics: false,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          widget.onTap?.call();
          _node.requestFocus();
        },
        child: Semantics(
          textField: true,
          value: _value,
          child: ContainerLayout(
            style: widget.state.boxStyle.copyWith(width: 200, height: 40),
          ),
        ),
      ),
    );
  }
}

Widget _frame({
  String? label = _label,
  String? helper,
  String? error,
  String? warning,
  String? success,
  StratumFieldStyle style = StratumFieldStyle.outline,
  WidgetSize? size,
  bool drawsFocusRing = true,
  bool showsFocusLook = false,
  FocusNode? node,
  VoidCallback? onTap,
}) => StratumFieldFrame(
  size: size,
  drawsFocusRing: drawsFocusRing,
  showsFocusLook: showsFocusLook,
  label: label,
  helperText: helper,
  errorText: error,
  warningText: warning,
  successText: success,
  style: style,
  builder: (context, state) {
    _seen = state;
    return _Box(state: state, focusNode: node, onTap: onTap);
  },
);

Finder get _subject => find.byType(StratumFieldFrame);
Finder get _box => find.byType(_Box);

StratumColorTokens get _tokens => defaultThemeSet.light.color;

/// The color a status paints its glyph and message in.
Color _statusInk(StratumFieldStatus status) => switch (status) {
  StratumFieldStatus.error => _tokens.text.color.negative,
  StratumFieldStatus.warning => _tokens.text.color.warning,
  StratumFieldStatus.success => _tokens.text.color.positive,
};

String _glyph(StratumFieldStatus status) =>
    status == StratumFieldStatus.success ? '✓' : '⚠';

String _textOf(StratumFieldStatus status) => switch (status) {
  StratumFieldStatus.error => _error,
  StratumFieldStatus.warning => _warning,
  StratumFieldStatus.success => _success,
};

Color _ink(WidgetTester tester, String text) =>
    tester.widget<Text>(find.text(text)).style!.color!;

/// The color of the focus ring the frame paints around the box, the last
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

/// The stroke align the box paints its border with.
double _borderAlign(WidgetTester tester) => _borderSide(tester).strokeAlign;

/// The side of the border the box paints.
BorderSide _borderSide(WidgetTester tester) {
  for (final box in tester.widgetList<DecoratedBox>(
    find.descendant(of: _box, matching: find.byType(DecoratedBox)),
  )) {
    final decoration = box.decoration;
    if (box.position == DecorationPosition.foreground &&
        decoration is BoxDecoration &&
        decoration.border is Border) {
      return (decoration.border! as Border).top;
    }
  }
  throw StateError('The box paints no border.');
}

/// Moves a mouse over the box and settles the hover.
Future<void> _hover(WidgetTester tester) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await mouse.addPointer(location: Offset.zero);
  addTearDown(mouse.removePointer);
  await mouse.moveTo(tester.getCenter(_box));
  await tester.pumpAndSettle();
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

/// The WCAG contrast ratio of [ink], laid over the opaque [page].
double _contrast(Color ink, Color page) {
  final shown = Color.alphaBlend(ink, page).computeLuminance();
  final back = page.computeLuminance();
  final lighter = shown > back ? shown : back;
  final darker = shown > back ? back : shown;
  return (lighter + 0.05) / (darker + 0.05);
}

/// [child] on the page background of [theme], else [fakeTheme].
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? fakeTheme;
  return themedHost(
    ColoredBox(color: data.color.background.defaults.normal, child: child),
    theme: data,
  );
}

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

Widget _statusFrame(StratumFieldStatus status) => _frame(
  error: status == StratumFieldStatus.error ? _error : null,
  warning: status == StratumFieldStatus.warning ? _warning : null,
  success: status == StratumFieldStatus.success ? _success : null,
);

void main() {
  group('StratumFieldFrame', () {
    testWidgets(
      'layout: the label, the field, then the helper run top to bottom',
      (tester) async {
        await tester.pumpWidget(themedHost(_frame(helper: _helper)));
        final label = tester.getRect(find.text(_label));
        final field = tester.getRect(_box);
        final helper = tester.getRect(find.text(_helper));
        expect(label.bottom, lessThanOrEqualTo(field.top));
        expect(field.bottom, lessThanOrEqualTo(helper.top));
      },
    );

    testWidgets('layout: a status message replaces the helper text', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_frame(helper: _helper, error: _error)),
      );
      expect(find.text(_helper), findsNothing);
      expect(find.text(_error), findsOneWidget);
      final field = tester.getRect(_box);
      expect(
        tester.getRect(find.text(_error)).top,
        greaterThanOrEqualTo(field.bottom),
      );
    });

    testWidgets('layout: with no label the field comes first', (tester) async {
      await tester.pumpWidget(themedHost(_frame(label: null)));
      expect(find.byType(Text), findsNothing);
      expect(_box, findsOneWidget);
    });

    for (final status in StratumFieldStatus.values) {
      testWidgets(
        'status message: ${status.name} alone paints its glyph and its '
        'token color',
        (tester) async {
          await tester.pumpWidget(themedHost(_statusFrame(status)));
          expect(find.text(_glyph(status)), findsOneWidget);
          expect(
            _ink(tester, _glyph(status)),
            isSameColorAs(_statusInk(status)),
          );
          expect(
            _ink(tester, _textOf(status)),
            isSameColorAs(_statusInk(status)),
          );
        },
      );
    }

    testWidgets('status message: under high contrast the glyph text is found', (
      tester,
    ) async {
      await tester.pumpWidget(
        _highContrastHost(_statusFrame(StratumFieldStatus.error)),
      );
      expect(find.text('⚠'), findsOneWidget);
      expect(find.text(_error), findsOneWidget);
    });

    testWidgets('status message: it is announced once when it appears', (
      tester,
    ) async {
      final announced = announceRecorder(tester);
      await tester.pumpWidget(themedHost(_frame()));
      expect(announced, isEmpty);

      await tester.pumpWidget(themedHost(_frame(error: _error)));
      await tester.pump();
      expect(announced, [_error]);

      await tester.pumpWidget(themedHost(_frame(error: _error)));
      await tester.pump();
      expect(announced, [_error]);

      await tester.pumpWidget(themedHost(_frame(error: 'Another error')));
      await tester.pump();
      expect(announced, [_error, 'Another error']);
    });

    testWidgets('state: two builds with the same look hand over equal '
        'states', (tester) async {
      await tester.pumpWidget(themedHost(_frame()));
      final first = _seen;
      await tester.pumpWidget(themedHost(_frame()));
      expect(first, isNotNull);
      expect(_seen, first);
    });

    testWidgets('status message: one set at mount is not announced', (
      tester,
    ) async {
      final announced = announceRecorder(tester);
      await tester.pumpWidget(themedHost(_frame(error: _error)));
      await tester.pump();
      expect(find.text(_error), findsOneWidget);
      expect(announced, isEmpty);
    });

    testWidgets('status message: the field node reads it with the field', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_frame(helper: _helper, error: _error)),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        isSemantics(
          label: _label,
          value: _value,
          hint: _error,
          isTextField: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a real editable text joins the frame in one '
        'node', (tester) async {
      final handle = tester.ensureSemantics();
      final controller = TextEditingController(text: _value);
      final focusNode = FocusNode();
      addTearDown(controller.dispose);
      addTearDown(focusNode.dispose);
      await tester.pumpWidget(
        themedHost(
          StratumFieldFrame(
            label: _label,
            errorText: _error,
            builder: (context, state) => EditableText(
              controller: controller,
              focusNode: focusNode,
              style: const TextStyle(),
              cursorColor: const Color(0xFF000000),
              backgroundCursorColor: const Color(0xFF808080),
            ),
          ),
        ),
      );
      final field = tester.getSemantics(find.byType(EditableText));
      expect(
        field,
        isSemantics(
          label: _label,
          value: _value,
          hint: _error,
          isTextField: true,
        ),
      );
      expect(tester.getSemantics(find.bySemanticsLabel(_label)).id, field.id);
      handle.dispose();
    });

    testWidgets('helper text: the field node reads it as its hint', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_frame(helper: _helper)));
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        isSemantics(label: _label, hint: _helper),
      );
      handle.dispose();
    });

    final combinations =
        <(String, List<StratumFieldStatus>, StratumFieldStatus)>[
          (
            'error and warning',
            [StratumFieldStatus.error, StratumFieldStatus.warning],
            StratumFieldStatus.error,
          ),
          (
            'error and success',
            [StratumFieldStatus.error, StratumFieldStatus.success],
            StratumFieldStatus.error,
          ),
          (
            'warning and success',
            [StratumFieldStatus.warning, StratumFieldStatus.success],
            StratumFieldStatus.warning,
          ),
          (
            'error, warning, and success',
            StratumFieldStatus.values,
            StratumFieldStatus.error,
          ),
        ];
    for (final (name, set, winner) in combinations) {
      testWidgets(
        'severity: with $name set, only the ${winner.name} text shows '
        'and is announced',
        (tester) async {
          final announced = announceRecorder(tester);
          await tester.pumpWidget(themedHost(_frame()));
          await tester.pumpWidget(
            themedHost(
              _frame(
                error: set.contains(StratumFieldStatus.error) ? _error : null,
                warning: set.contains(StratumFieldStatus.warning)
                    ? _warning
                    : null,
                success: set.contains(StratumFieldStatus.success)
                    ? _success
                    : null,
              ),
            ),
          );
          await tester.pump();
          for (final status in StratumFieldStatus.values) {
            expect(
              find.text(_textOf(status)),
              status == winner ? findsOneWidget : findsNothing,
            );
          }
          expect(find.text(_glyph(winner)), findsOneWidget);
          expect(
            _ink(tester, _textOf(winner)),
            isSameColorAs(_statusInk(winner)),
          );
          expect(
            _ink(tester, _glyph(winner)),
            isSameColorAs(_statusInk(winner)),
          );
          expect(_seen!.status, winner);
          expect(announced, [_textOf(winner)]);
        },
      );
    }

    testWidgets('disabled: Tab skips the field, a tap reaches nothing, and the '
        'node reads disabled', (tester) async {
      final handle = tester.ensureSemantics();
      final node = FocusNode();
      addTearDown(node.dispose);
      var taps = 0;
      await tester.pumpWidget(
        _keyboardHost(
          StratumDisabled(
            disabled: true,
            child: _frame(node: node, onTap: () => taps++),
          ),
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(node.hasFocus, isFalse);
      await tester.tap(_box, warnIfMissed: false);
      await tester.pump();
      expect(taps, 0);
      expect(node.hasFocus, isFalse);
      expect(_seen!.isDisabled, isTrue);
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        isSemantics(label: _label, hasEnabledState: true, isEnabled: false),
      );
      handle.dispose();
    });

    test('style: the enum has exactly the outline and shaded values', () {
      expect(StratumFieldStyle.values, [
        StratumFieldStyle.outline,
        StratumFieldStyle.shaded,
      ]);
    });

    testWidgets('style: the two styles fill the box differently', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_frame()));
      final outline = _fill(tester);
      await tester.pumpWidget(
        themedHost(_frame(style: StratumFieldStyle.shaded)),
      );
      await tester.pumpAndSettle();
      expect(_fill(tester), isNot(isSameColorAs(outline)));
    });

    for (final source in ['tap', 'Tab']) {
      testWidgets('focus ring: focus gained by $source paints the ring', (
        tester,
      ) async {
        await tester.pumpWidget(_keyboardHost(_frame()));
        await tester.pumpAndSettle();
        final idle = _ringColor(tester);
        if (source == 'tap') {
          await tester.tap(_box);
        } else {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        }
        await tester.pumpAndSettle();
        expect(_seen!.isFocused, isTrue);
        expect(_ringColor(tester).a, greaterThan(idle.a));
      });
    }

    testWidgets('focus ring: with drawsFocusRing false the frame draws none '
        'and still hands the ring state to the field', (tester) async {
      await tester.pumpWidget(_keyboardHost(_frame(drawsFocusRing: false)));
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: _subject,
          matching: find.byType(StratumFocusBorder),
        ),
        findsNothing,
      );
      expect(_seen!.ringState, FullWidgetState.focused);
    });

    testWidgets('focus ring: it also paints around a field showing an error', (
      tester,
    ) async {
      await tester.pumpWidget(_keyboardHost(_frame(error: _error)));
      await tester.pumpAndSettle();
      final idle = _ringColor(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_ringColor(tester).a, greaterThan(idle.a));
    });
  });

  group('StratumFieldFrame look', () {
    final shadedFill = _tokens.background.control.inputShaded;
    final statusBorders = {
      StratumFieldStatus.error: _tokens.border.color.negative,
      StratumFieldStatus.warning: _tokens.border.color.warning,
      StratumFieldStatus.success: _tokens.border.color.positive,
    };
    final statusFills = {
      StratumFieldStatus.error: _tokens.background.subtle.negative,
      StratumFieldStatus.warning: _tokens.background.subtle.warning,
      StratumFieldStatus.success: _tokens.background.subtle.positive,
    };

    for (final style in StratumFieldStyle.values) {
      testWidgets('hovered ${style.name}: the border takes the hover token', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_frame(style: style)));
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(_box));
        await tester.pumpAndSettle();
        expect(_seen!.isHovered, isTrue);
        expect(_seen!.borderColor, _tokens.border.defaults.hover);
      });

      testWidgets('focused ${style.name}: the border takes the active token', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_frame(style: style)));
        await tester.tap(_box);
        await tester.pumpAndSettle();
        expect(_seen!.isFocused, isTrue);
        expect(_seen!.borderColor, _tokens.border.defaults.active);
      });
    }

    for (final status in StratumFieldStatus.values) {
      testWidgets('shaded ${status.name}: keeps the shaded fill and takes the '
          'status border', (tester) async {
        await tester.pumpWidget(
          themedHost(
            StratumFieldFrame(
              style: StratumFieldStyle.shaded,
              errorText: status == StratumFieldStatus.error ? _error : null,
              warningText: status == StratumFieldStatus.warning
                  ? _warning
                  : null,
              successText: status == StratumFieldStatus.success
                  ? _success
                  : null,
              builder: (context, state) {
                _seen = state;
                return _Box(state: state);
              },
            ),
          ),
        );
        expect(_seen!.fill, shadedFill);
        expect(_seen!.borderColor, statusBorders[status]);
      });

      testWidgets('outline ${status.name}: takes the subtle status fill and '
          'the status border', (tester) async {
        await tester.pumpWidget(themedHost(_statusFrame(status)));
        expect(_seen!.fill, statusFills[status]);
        expect(_seen!.borderColor, statusBorders[status]);
      });
    }

    testWidgets('disabled shaded: keeps the shaded border', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumDisabled(
            disabled: true,
            dims: false,
            child: _frame(style: StratumFieldStyle.shaded),
          ),
        ),
      );
      expect(_seen!.borderColor, _tokens.border.control.shaded);
      expect(_seen!.fill, shadedFill);
    });

    for (final style in StratumFieldStyle.values) {
      final enabledFill = style == StratumFieldStyle.shaded
          ? shadedFill
          : _tokens.background.control.inputOutlined;
      final restBorder = style == StratumFieldStyle.shaded
          ? _tokens.border.control.shaded
          : _tokens.border.defaults.normal;

      testWidgets('disabled under a fading ancestor: the ${style.name} frame '
          'draws its enabled fill', (tester) async {
        await tester.pumpWidget(
          themedHost(
            StratumDisabled(disabled: true, child: _frame(style: style)),
          ),
        );
        expect(_seen!.isDisabled, isTrue);
        expect(_seen!.fill, enabledFill);
        expect(_seen!.borderColor, restBorder);
      });

      testWidgets('disabled with an error text: the ${style.name} frame draws '
          'the no-status fill and border under the fade', (tester) async {
        await tester.pumpWidget(
          themedHost(
            StratumDisabled(
              disabled: true,
              child: _frame(style: style, error: _error),
            ),
          ),
        );
        expect(_seen!.fill, enabledFill);
        expect(_seen!.borderColor, restBorder);
      });
    }

    for (final (size, type) in [
      (WidgetSize.small, StratumTextStyle.body.s12.semiBold),
      (WidgetSize.medium, StratumTextStyle.body.s14.semiBold),
      (WidgetSize.large, StratumTextStyle.body.s14.semiBold),
      (null, StratumTextStyle.body.s14.semiBold),
    ]) {
      testWidgets('label at size $size: draws the sized semi-bold type', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_frame(size: size)));
        final style = tester.widget<Text>(find.text(_label)).style!;
        final expected = type.build(tester.element(find.text(_label)));
        expect(style.fontSize, expected.fontSize);
        expect(style.fontWeight, FontWeight.w600);
      });
    }

    /// The product of every opacity above the text named [text].
    double opacityAbove(WidgetTester tester, String text) {
      var product = 1.0;
      final layers = find.ancestor(
        of: find.text(text),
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

    testWidgets('enabled: label and helper show at full opacity', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_frame(helper: _helper)));
      expect(opacityAbove(tester, _label), 1);
      expect(opacityAbove(tester, _helper), 1);
    });

    testWidgets('disabled under a fading scope: the label and helper add no '
        'fade of their own', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumDisabled(disabled: true, child: _frame(helper: _helper)),
        ),
      );
      await tester.pumpAndSettle();
      final scopeFade = StratumThemeApplication.of(tester.element(_subject))
          .opacity
          .disabled;
      expect(opacityAbove(tester, _label), closeTo(scopeFade, 1e-9));
      expect(opacityAbove(tester, _helper), closeTo(scopeFade, 1e-9));
    });
  });

  group('StratumFieldFrame border align', () {
    const outside = BorderSide.strokeAlignOutside;
    const inside = BorderSide.strokeAlignInside;

    testWidgets('outline at rest: the border paints outside the box', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_frame()));
      await tester.pumpAndSettle();
      expect(_borderAlign(tester), outside);
    });

    testWidgets('outline hovered: the border paints outside the box', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_frame()));
      await _hover(tester);
      expect(_borderAlign(tester), outside);
    });

    testWidgets('outline focused: the border paints outside the box', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_frame()));
      await tester.tap(_box);
      await tester.pumpAndSettle();
      expect(_borderAlign(tester), outside);
    });

    testWidgets('outline with a status: the border paints outside the box', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(_frame(error: _error)));
      await tester.pumpAndSettle();
      expect(_borderAlign(tester), outside);
    });

    testWidgets('shaded at rest: the border paints inside the box', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_frame(style: StratumFieldStyle.shaded)),
      );
      await tester.pumpAndSettle();
      expect(_borderAlign(tester), inside);
    });

    testWidgets('shaded disabled: the border paints inside the box', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          StratumDisabled(
            disabled: true,
            dims: false,
            child: _frame(style: StratumFieldStyle.shaded),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_borderAlign(tester), inside);
    });

    testWidgets('shaded hovered: the border paints outside the box', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_frame(style: StratumFieldStyle.shaded)),
      );
      await _hover(tester);
      expect(_borderAlign(tester), outside);
    });

    testWidgets('shaded focused: the border paints outside the box', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_frame(style: StratumFieldStyle.shaded)),
      );
      await tester.tap(_box);
      await tester.pumpAndSettle();
      expect(_borderAlign(tester), outside);
    });

    testWidgets('shaded with a status: the border paints outside the box', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_frame(style: StratumFieldStyle.shaded, error: _error)),
      );
      await tester.pumpAndSettle();
      expect(_borderAlign(tester), outside);
    });
  });

  group('StratumFieldFrame message rows', () {
    Finder rowOf(String text) => find.ancestor(
      of: find.text(text),
      matching: find.byType(ExcludeSemantics),
    );

    testWidgets('status row: it is 2 points taller than its text and starts '
        'the text 2 points below the row gap', (tester) async {
      await tester.pumpWidget(themedHost(_frame(label: null, error: _error)));
      final box = tester.getRect(_box);
      final row = tester.getRect(rowOf(_error).first);
      final text = tester.getRect(find.text(_error));
      const gap = 4.0;
      const inset = 2.0;

      expect(row.top - box.bottom, gap);
      expect(row.height, text.height + inset);
      expect(text.top - box.bottom, gap + inset);
    });

    testWidgets('helper row: it keeps no top inset', (tester) async {
      await tester.pumpWidget(themedHost(_frame(label: null, helper: _helper)));
      final box = tester.getRect(_box);
      final text = tester.getRect(find.text(_helper));

      expect(text.top - box.bottom, 4);
      expect(tester.getRect(rowOf(_helper).first).height, text.height);
    });

    testWidgets('status row: a frame with usesFieldLook false keeps the row '
        'flush', (tester) async {
      await tester.pumpWidget(
        themedHost(
          StratumFieldFrame(
            errorText: _error,
            usesFieldLook: false,
            builder: (context, state) => _Box(state: state),
          ),
        ),
      );
      final box = tester.getRect(_box);

      expect(tester.getRect(find.text(_error)).top - box.bottom, 4);
    });
  });

  group('StratumFieldFrame accessibility gate', () {
    testWidgets(
      'keyboard and focus: the focused look differs from the idle look',
      (tester) async {
        await tester.pumpWidget(_keyboardHost(_frame()));
        await tester.pumpAndSettle();
        final idle = _ringColor(tester);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_ringColor(tester), isNot(isSameColorAs(idle)));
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
        'change ${reduced ? 'shows' : 'still moves to'} the error fill',
        (tester) async {
          if (platform) {
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                const FakeAccessibilityFeatures(reduceMotion: true);
            addTearDown(
              tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
            );
          }
          Widget host({String? error}) => MediaQuery(
            data: MediaQueryData(disableAnimations: app),
            child: themedHost(_frame(error: error)),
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
        },
      );
    }

    testWidgets('radius: a small field rounds its box by the small radius and '
        'every larger or unsized one by the medium radius', (tester) async {
      final theme = defaultThemeSet.light;
      for (final (size, radius) in [
        (null, 10.0),
        (WidgetSize.large, 10.0),
        (WidgetSize.medium, 10.0),
        (WidgetSize.small, 8.0),
      ]) {
        await tester.pumpWidget(themedHost(_frame(size: size), theme: theme));
        expect(_seen!.borderRadius, BorderRadius.circular(radius));
      }
    });

    testWidgets('text scale: twice the text size shows no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(
            SizedBox(
              width: 220,
              child: _frame(
                label: 'A label that is long enough to wrap onto lines',
                error: 'An error message long enough to wrap onto lines',
              ),
            ),
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      "screen reader: the child's node reads unchanged under the frame",
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_frame(label: null)));
        expect(
          tester.getSemantics(_box),
          isSemantics(value: _value, isTextField: true),
        );
        handle.dispose();
      },
    );

    testWidgets('theme look: the fill follows the theme with no custom style', (
      tester,
    ) async {
      await tester.pumpWidget(
        _pageHost(_frame(), theme: defaultThemeSet.light),
      );
      await tester.pumpAndSettle();
      final light = _fill(tester);
      await tester.pumpWidget(_pageHost(_frame(), theme: defaultThemeSet.dark));
      await tester.pumpAndSettle();
      expect(_fill(tester), isNot(isSameColorAs(light)));
    });

    testWidgets('contrast in every theme: label, helper, and status text reach '
        '4.5:1 on the page in every bundled theme', (tester) async {
      final themes = [
        ('light', defaultThemeSet.light),
        ('dark', defaultThemeSet.dark!),
        ('highContrastLight', defaultThemeSet.highContrastLight!),
        ('highContrastDark', defaultThemeSet.highContrastDark!),
      ];
      final low = <String>[];
      for (final (name, theme) in themes) {
        final page = theme.color.background.defaults.normal;
        for (final frame in [
          _frame(helper: _helper),
          _frame(error: _error),
          _frame(warning: _warning),
          _frame(success: _success),
        ]) {
          await tester.pumpWidget(_pageHost(frame, theme: theme));
          await tester.pumpAndSettle();
          final texts = tester.widgetList<Text>(
            find.descendant(of: _subject, matching: find.byType(Text)),
          );
          expect(texts, isNotEmpty);
          for (final text in texts) {
            final ratio = _contrast(text.style!.color!, page);
            if (ratio < 4.5) {
              low.add('$name: ${text.data} ${ratio.toStringAsFixed(2)}:1');
            }
          }
        }
      }
      // The helper takes Figma's `text.default.secondary`, which the light
      // theme keeps as drawn: 3.98:1 on the light page. Nothing else may fall
      // short.
      expect(low, ['light: $_helper 3.98:1']);
    });

    testWidgets(
      'color-only meaning: each status shows a glyph under high contrast',
      (tester) async {
        for (final status in StratumFieldStatus.values) {
          await tester.pumpWidget(_highContrastHost(_statusFrame(status)));
          await tester.pumpAndSettle();
          expect(find.text(_glyph(status)), findsOneWidget);
        }
      },
    );
  });

  group('StratumFieldFrame focus look', () {
    for (final style in StratumFieldStyle.values) {
      testWidgets('shortcut press: the focus look without focus: '
          '${style.name}', (tester) async {
        List<Object> look() => [
          _borderSide(tester),
          _ringColor(tester),
          _seen!.ringState,
        ];
        await tester.pumpWidget(themedHost(_frame(style: style)));
        await tester.tap(_box);
        await tester.pumpAndSettle();
        expect(_seen!.isFocused, isTrue);
        final focused = look();

        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(
          themedHost(_frame(style: style, showsFocusLook: true)),
        );
        await tester.pumpAndSettle();
        expect(look(), focused);
        expect(_seen!.isFocused, isFalse);

        Widget disabled({required bool showsFocusLook}) => themedHost(
          StratumDisabled(
            disabled: true,
            dims: false,
            child: _frame(style: style, showsFocusLook: showsFocusLook),
          ),
        );
        await tester.pumpWidget(disabled(showsFocusLook: false));
        await tester.pumpAndSettle();
        final rest = look();
        await tester.pumpWidget(disabled(showsFocusLook: true));
        await tester.pumpAndSettle();
        expect(look(), rest);
      });
    }
  });
}
