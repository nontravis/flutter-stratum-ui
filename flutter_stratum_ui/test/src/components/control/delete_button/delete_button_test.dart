import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/delete_button/stratum_delete_button_type.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button_look.dart';
import 'package:flutter_stratum_ui/src/components/control/button_space.dart';
import 'package:flutter_stratum_ui/src/components/control/delete_button/delete_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../tooltip_test_helpers.dart';

const _label = 'Delete comment';

const List<StratumButtonStyle> _styles = [
  StratumButtonStyle.ghost,
  StratumButtonStyle.outline,
  StratumButtonStyle.shaded,
  StratumButtonStyle.destructive,
];

const List<StratumButtonStyle> _undrawnStyles = [
  StratumButtonStyle.filledBrand,
  StratumButtonStyle.filled,
];

/// The glyph frames under 3:1, each `<theme>/<style>/<state>` with its
/// measured ratio to two decimals: the glyph keeps the design's own negative
/// icon color over its fill, kept as an accepted gap.
const Map<String, double> _acceptedPairs = {
  'light/ghost/pressed': 2.84,
  'light/outline/pressed': 2.84,
  'light/shaded/pressed': 2.84,
  'light/destructive/pressed': 2.84,
  'dark/ghost/hovered': 2.11,
  'dark/ghost/pressed': 2.02,
  'dark/outline/hovered': 2.11,
  'dark/outline/pressed': 2.02,
  'dark/shaded/hovered': 2.11,
  'dark/shaded/pressed': 2.02,
  'dark/destructive/normal': 2.22,
  'dark/destructive/hovered': 2.11,
  'dark/destructive/pressed': 2.02,
  'highContrastLight/ghost/pressed': 2.84,
  'highContrastLight/outline/pressed': 2.84,
  'highContrastLight/shaded/pressed': 2.84,
  'highContrastLight/destructive/pressed': 2.84,
  'highContrastDark/ghost/hovered': 2.11,
  'highContrastDark/ghost/pressed': 2.02,
  'highContrastDark/outline/hovered': 2.11,
  'highContrastDark/outline/pressed': 2.02,
  'highContrastDark/shaded/hovered': 2.11,
  'highContrastDark/shaded/pressed': 2.02,
  'highContrastDark/destructive/normal': 2.22,
  'highContrastDark/destructive/hovered': 2.11,
  'highContrastDark/destructive/pressed': 2.02,
};

const List<FullWidgetState> _states = [
  FullWidgetState.normal,
  FullWidgetState.hovered,
  FullWidgetState.pressed,
];

const Map<StratumDeleteButtonType, IconData> _glyphOf = {
  StratumDeleteButtonType.trash: PhosphorIconsRegular.trash,
  StratumDeleteButtonType.cross: PhosphorIconsRegular.x,
};

Finder get _subject => find.byType(StratumDeleteButton);
Finder get _frame => find.byType(IconButtonFrame);
Finder get _glyph => find.byType(Icon);

Widget _widget({
  String semanticLabel = _label,
  StratumDeleteButtonType type = StratumDeleteButtonType.trash,
  StratumButtonStyle style = StratumButtonStyle.ghost,
  bool showLeadingSpace = true,
  bool showTrailingSpace = false,
  WidgetSize? size,
  double? customSize,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  VoidCallback? onPressed,
  bool pressable = true,
  String? tooltip,
  StratumIconButtonCustomStyle? customStyle,
  ThemeMode? themeMode,
  StratumIconButtonMetrics? metrics,
}) => StratumDeleteButton(
  semanticLabel: semanticLabel,
  type: type,
  style: style,
  showLeadingSpace: showLeadingSpace,
  showTrailingSpace: showTrailingSpace,
  size: size,
  customSize: customSize,
  state: state,
  disabled: disabled,
  themeMode: themeMode,
  onPressed: pressable ? (onPressed ?? () {}) : null,
  tooltip: tooltip,
  customStyle: customStyle,
  metrics: metrics,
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

Iterable<DecoratedBox> _boxes(WidgetTester tester) =>
    tester.widgetList<DecoratedBox>(
      find.descendant(of: _frame, matching: find.byType(DecoratedBox)),
    );

/// The fills the button paints behind its glyph, outermost first.
List<Color> _fills(WidgetTester tester) => [
  for (final box in _boxes(tester))
    if (box.decoration case StyleDecoration(:final color?)) color,
];

/// The color of the border the button paints, or null with no border.
Color? _borderColor(WidgetTester tester) {
  for (final box in _boxes(tester)) {
    if (box.decoration case BoxDecoration(:final border?)) {
      return (border as Border).top.color;
    }
  }
  return null;
}

/// The shadow layers the box paints, drop and inner, empty with none: a
/// ghost box draws its backdrop blur, which paints the bevel as inner layers.
List<BoxShadow> _bevel(WidgetTester tester) => [
  for (final box in _boxes(tester))
    if (box.decoration case StyleDecoration(
      :final dropShadow,
      :final innerShadow,
    )) ...[
      ...?dropShadow,
      ...?innerShadow,
    ],
];

/// The style the button hands its box.
WidgetStyle _boxStyle(WidgetTester tester) => tester
    .widget<ContainerLayout>(
      find.descendant(of: _frame, matching: find.byType(ContainerLayout)),
    )
    .style!;

Color _glyphColor(WidgetTester tester) => tester.widget<Icon>(_glyph).color!;

/// The color of the ring the button's tap surface paints, the last
/// `drawDRRect` under it.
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

/// Every node of the semantics tree, parents first.
List<SemanticsNode> _semanticsNodes(WidgetTester tester) {
  final found = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    found.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!,
  );
  return found;
}

Iterable<SemanticsNode> _buttonNodes(WidgetTester tester) =>
    _semanticsNodes(tester)
        .where((node) => node.getSemanticsData().flagsCollection.isButton);

/// The idle fill, border, and glyph colors [style] draws in [theme].
({Color? fill, Color? border, Color glyph}) _idle(
  StratumButtonStyle style,
  StratumThemeData theme,
) {
  final color = theme.color;
  final pale = color.icon.defaults.secondary;
  return switch (style) {
    StratumButtonStyle.ghost => (fill: null, border: null, glyph: pale),
    StratumButtonStyle.outline => (
      fill: color.background.control.input,
      border: color.border.defaults.normal,
      glyph: pale,
    ),
    StratumButtonStyle.shaded => (
      fill: color.button.shaded.normal,
      border: color.border.control.shaded,
      glyph: pale,
    ),
    StratumButtonStyle.destructive => (
      fill: color.button.destructive.normal,
      border: color.border.control.destructive,
      glyph: color.icon.color.negative,
    ),
    _ => throw ArgumentError.value(style, 'style', 'is not drawn'),
  };
}

/// The destructive glyph, border, hover and press fills, and hover bevel every
/// style draws hovered and pressed in [theme].
({
  Color glyph,
  Color border,
  Color hoverFill,
  Color pressFill,
  List<BoxShadow> bevel,
})
_active(StratumThemeData theme) {
  final color = theme.color;
  final base = color.button.destructive.normal;
  return (
    glyph: color.icon.color.negative,
    border: color.border.control.destructive,
    hoverFill: Color.alphaBlend(color.state.hoverDestructive, base),
    pressFill: Color.alphaBlend(color.state.pressDestructive, base),
    bevel: theme.shadow.hoverDestructive,
  );
}

double _luminanceRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

Future<TestGesture> _hover(WidgetTester tester) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(tester.getCenter(_frame));
  return gesture;
}

Finder get _tooltipBubble => find.byType(StratumSimpleTooltip);

void main() {
  group('StratumDeleteButton', () {
    for (final type in StratumDeleteButtonType.values) {
      testWidgets('the ${type.name} type draws its own glyph', (tester) async {
        await tester.pumpWidget(themedHost(_widget(type: type)));
        expect(tester.widget<Icon>(_glyph).icon, _glyphOf[type]);
      });
    }

    testWidgets('an unset type draws the trash glyph', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumDeleteButton(semanticLabel: _label)),
      );
      expect(tester.widget<Icon>(_glyph).icon, PhosphorIconsRegular.trash);
    });

    for (final style in _styles) {
      testWidgets('${style.name} draws its fill, border, and rest glyph', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_widget(style: style)));
        await tester.pumpAndSettle();
        final look = _idle(style, fakeTheme);
        expect(_fills(tester), [
          if (look.fill != null) isSameColorAs(look.fill!),
        ]);
        expect(
          _borderColor(tester),
          look.border == null ? isNull : isSameColorAs(look.border!),
        );
        expect(_glyphColor(tester), isSameColorAs(look.glyph));
        expect(
          _glyphColor(tester),
          isSameColorAs(
            smallGlyphOf(style, StratumTheme.of(tester.element(_subject))).rest,
          ),
        );
      });
    }

    testWidgets('an unset style draws the ghost look', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumDeleteButton(semanticLabel: _label)),
      );
      await tester.pumpAndSettle();
      expect(_fills(tester), isEmpty);
      expect(_borderColor(tester), isNull);
      expect(
        _glyphColor(tester),
        isSameColorAs(_idle(StratumButtonStyle.ghost, fakeTheme).glyph),
      );
    });

    for (final style in _undrawnStyles) {
      test('the ${style.name} style asserts in debug builds', () {
        expect(
          () => _widget(style: style),
          throwsAssertionNaming('StratumDeleteButton.style'),
        );
      });
    }

    test('an empty semanticLabel asserts in debug builds', () {
      expect(
        () => _widget(semanticLabel: ''),
        throwsAssertionNaming('StratumDeleteButton.semanticLabel'),
      );
    });

    testWidgets('the box is the 40 px medium side whatever the default size', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        final themed = fakeTheme.copyWith(
          defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.huge),
        );
        await tester.pumpWidget(themedHost(_widget(), theme: themed));
        expect(tester.getSize(_frame), const Size.square(40));
        expect(tester.getSize(_glyph), const Size.square(20));
      });
    });

    testWidgets('each size draws its icon button step', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        for (final size in WidgetSize.values) {
          final step = StratumIconButtonMetrics.of(size);
          await tester.pumpWidget(themedHost(_widget(size: size)));
          await tester.pumpAndSettle();
          expect(
            tester.getSize(_frame),
            Size.square(step.side),
            reason: '$size',
          );
          expect(
            tester.getSize(_glyph),
            Size.square(step.glyphSide),
            reason: '$size',
          );
        }
      });
    });

    testWidgets('a custom size of 30 takes the tiny step', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget(customSize: 30)));
        final style = _boxStyle(tester);
        expect(style.width, 30);
        expect(tester.getSize(_glyph), const Size.square(16));
        expect(style.borderRadius, BorderRadius.circular(6));
        expect(style.padding, const EdgeInsets.all(4));
      });
    });

    testWidgets('a custom size of 44 takes the medium step', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget(customSize: 44)));
        expect(tester.getSize(_frame), const Size.square(44));
        expect(tester.getSize(_glyph), const Size.square(20));
      });
    });

    for (final side in [28.0, 52.0]) {
      testWidgets('a custom size of $side sets the side of the box', (
        tester,
      ) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(themedHost(_widget(customSize: side)));
          expect(tester.getSize(_frame), Size.square(side));
        });
      });
    }

    for (final style in _styles) {
      for (final (:leading, :trailing) in [
        (leading: false, trailing: false),
        (leading: true, trailing: false),
        (leading: false, trailing: true),
        (leading: true, trailing: true),
      ]) {
        for (final direction in TextDirection.values) {
          testWidgets(
            '${style.name} with leading $leading and trailing $trailing '
            'draws its space under ${direction.name} text',
            (tester) async {
              await _withTargetPlatform(TargetPlatform.macOS, () async {
                await tester.pumpWidget(
                  themedHost(
                    _widget(
                      style: style,
                      showLeadingSpace: leading,
                      showTrailingSpace: trailing,
                    ),
                    textDirection: direction,
                  ),
                );
                final frame = tester.getRect(_frame);
                final boxed = style != StratumButtonStyle.ghost;
                final spaces = tester
                    .widgetList<ButtonSpace>(find.byType(ButtonSpace))
                    .length;
                expect(
                  spaces,
                  boxed ? [leading, trailing].where((on) => on).length : 0,
                );
                if (!boxed) return;
                final rects = [
                  for (var i = 0; i < spaces; i++)
                    tester.getRect(find.byType(ButtonSpace).at(i)),
                ];
                final leftOfFrame = direction == TextDirection.ltr
                    ? leading
                    : trailing;
                final rightOfFrame = direction == TextDirection.ltr
                    ? trailing
                    : leading;
                expect(
                  rects.any((rect) => rect.right == frame.left),
                  leftOfFrame,
                );
                expect(
                  rects.any((rect) => rect.left == frame.right),
                  rightOfFrame,
                );
                for (final rect in rects) {
                  expect(rect.width, 8);
                }
              });
            },
          );
        }
      }
    }

    for (final type in StratumDeleteButtonType.values) {
      for (final style in _styles) {
        for (final forced in [false, true]) {
          testWidgets(
            '${type.name} ${style.name} draws the destructive hover fill, '
            'negative glyph, border, and bevel under '
            '${forced ? 'a forced state' : 'a pointer'}',
            (tester) async {
              final active = _active(fakeTheme);
              await tester.pumpWidget(
                themedHost(
                  _widget(
                    type: type,
                    style: style,
                    state: forced
                        ? FullWidgetState.hovered
                        : FullWidgetState.normal,
                  ),
                ),
              );
              if (!forced) {
                expect(_bevel(tester), isEmpty);
                await _hover(tester);
              }
              await tester.pumpAndSettle();
              expect(_bevel(tester), active.bevel);
              expect(_fills(tester), [isSameColorAs(active.hoverFill)]);
              expect(_glyphColor(tester), isSameColorAs(active.glyph));
              expect(_borderColor(tester), isSameColorAs(active.border));
              expect(tester.widget<Icon>(_glyph).icon, _glyphOf[type]);
            },
          );
        }

        testWidgets(
          '${type.name} ${style.name} draws the destructive press fill, '
          'negative glyph, and border with no bevel',
          (tester) async {
            final active = _active(fakeTheme);
            await tester.pumpWidget(
              themedHost(
                _widget(
                  type: type,
                  style: style,
                  state: FullWidgetState.pressed,
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(_fills(tester), [isSameColorAs(active.pressFill)]);
            expect(_glyphColor(tester), isSameColorAs(active.glyph));
            expect(_borderColor(tester), isSameColorAs(active.border));
            expect(_bevel(tester), isEmpty);
          },
        );
      }
    }

    for (final (themeName, theme, hover, press) in [
      (
        'light',
        defaultThemeSet.light,
        const Color(0xFFFEDFDF),
        const Color(0xFFFED5D5),
      ),
      (
        'dark',
        defaultThemeSet.dark!,
        const Color(0xFFC50F16),
        const Color(0xFFC71A20),
      ),
    ]) {
      testWidgets(
        'the $themeName theme draws the destructive hover and press fills '
        'its yaml values blend to',
        (tester) async {
          void expectNear(Color actual, Color expected) {
            for (final (a, e) in [
              (actual.r, expected.r),
              (actual.g, expected.g),
              (actual.b, expected.b),
            ]) {
              expect((a - e).abs() * 255, lessThanOrEqualTo(1.01));
            }
          }

          for (final (state, expected) in [
            (FullWidgetState.hovered, hover),
            (FullWidgetState.pressed, press),
          ]) {
            await tester.pumpWidget(
              _pageHost(_widget(state: state), theme: theme),
            );
            await tester.pumpAndSettle();
            expectNear(_fills(tester).single, expected);
          }
        },
      );
    }

    testWidgets(
      'a disabled button dims to the theme opacity and runs nothing',
      (tester) async {
        var presses = 0;
        await tester.pumpWidget(
          themedHost(_widget(disabled: true, onPressed: () => presses++)),
        );
        await tester.pumpAndSettle();
        await tester.tap(_subject, warnIfMissed: false);
        expect(presses, 0);
        final dimming = find
            .descendant(of: _subject, matching: find.byType(AnimatedOpacity))
            .first;
        expect(
          tester.widget<AnimatedOpacity>(dimming).opacity,
          fakeTheme.opacity.disabled,
        );
      },
    );

    testWidgets('a tap runs onPressed once, moves no focus, and announces '
        'nothing', (tester) async {
      final handle = tester.ensureSemantics();
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(onPressed: () => presses++)),
      );
      final focusBefore = FocusManager.instance.primaryFocus;
      await tester.tap(_frame);
      await tester.pump();
      expect(presses, 1);
      expect(FocusManager.instance.primaryFocus, focusBefore);
      expect(
        _semanticsNodes(
          tester,
        ).where((node) => node.getSemanticsData().flagsCollection.isLiveRegion),
        isEmpty,
      );
      handle.dispose();
    });

    for (final (name, key) in [
      ('Enter', LogicalKeyboardKey.enter),
      ('Space', LogicalKeyboardKey.space),
    ]) {
      testWidgets('$name on the focused button runs onPressed once', (
        tester,
      ) async {
        var presses = 0;
        await tester.pumpWidget(
          _keyboardHost(_widget(onPressed: () => presses++)),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        await tester.sendKeyEvent(key);
        await tester.pump();
        expect(presses, 1);
      });
    }

    testWidgets('Escape on the focused button runs nothing', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(onPressed: () => presses++)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(presses, 0);
    });

    testWidgets('one button node reads the label and the glyph adds no node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
      expect(_buttonNodes(tester), hasLength(1));
      expect(
        _semanticsNodes(tester)
            .where((node) => node.getSemanticsData().label.isNotEmpty),
        hasLength(1),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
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

    testWidgets('a null onPressed leaves the idle look under a pointer, takes '
        'no Tab stop, and offers no tap action', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _keyboardHost(
          _widget(style: StratumButtonStyle.outline, pressable: false),
        ),
      );
      final idle = _idle(StratumButtonStyle.outline, fakeTheme);
      await _hover(tester);
      await tester.pumpAndSettle();
      expect(_bevel(tester), isEmpty);
      expect(_fills(tester), [isSameColorAs(idle.fill!)]);
      expect(_glyphColor(tester), isSameColorAs(idle.glyph));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final data = tester
          .getSemantics(find.bySemanticsLabel(_label))
          .getSemanticsData();
      expect(data.hasAction(SemanticsAction.focus), isFalse);
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      handle.dispose();
    });
  });

  group('StratumDeleteButton tooltip', () {
    setUp(() {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
    });

    for (final tooltip in <String?>[null, 'Remove this comment for good', '']) {
      final shown = tooltip ?? _label;
      final what = switch (tooltip) {
        null => 'its name',
        '' => 'an empty text',
        _ => 'a set text',
      };
      testWidgets('screen reader: a pointer rest with $what as the tooltip '
          'reads one button node by its name once', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_widget(tooltip: tooltip)));

        await restOnTooltip(tester, _hover);

        expect(tester.takeException(), isNull);
        if (tooltip == '') {
          expect(_tooltipBubble, findsNothing);
        } else {
          expect(_tooltipBubble, findsOneWidget);
          expect(tooltipBubbleText(shown), findsOneWidget);
          expect(
            tooltipBubbleText(_label),
            tooltip == null ? findsOneWidget : findsNothing,
          );
        }
        expect(_buttonNodes(tester), hasLength(1));
        final readings = tooltipReadings(_semanticsNodes(tester));
        expect(readings, hasLength(1));
        expect(readings.single.label, _label);
        expect(readings.single.tooltip, tooltip ?? '');
        handle.dispose();
      });
    }

    testWidgets('keyboard and focus: the first Escape closes only the tooltip, '
        'the next reaches the surface, and focus stays on the button', (
      tester,
    ) async {
      var surfaceEscapes = 0;
      await tester.pumpWidget(
        escapeOwningHost(_widget(), onEscape: () => surfaceEscapes++),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_tooltipBubble, findsOneWidget);
      final focused = FocusManager.instance.primaryFocus;
      expect(
        focused?.context?.findAncestorWidgetOfExactType<StratumDeleteButton>(),
        isNotNull,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(_tooltipBubble, findsNothing);
      expect(surfaceEscapes, 0);
      expect(FocusManager.instance.primaryFocus, same(focused));

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(surfaceEscapes, 1);
      expect(FocusManager.instance.primaryFocus, same(focused));
    });
  });

  group('StratumDeleteButton accessibility gate', () {
    testWidgets(
      'mouse cursor: the basic cursor on a native desktop, the forbidden '
      'cursor while disabled',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          Future<SystemMouseCursor> cursor({bool disabled = false}) async {
            await tester.pumpWidget(
              themedHost(withCursorSentinel(_widget(disabled: disabled))),
            );
            await tester.pumpAndSettle();
            return cursorAt(tester, tester.getCenter(_subject));
          }

          expect(await cursor(), SystemMouseCursors.basic);
          expect(await cursor(disabled: true), SystemMouseCursors.forbidden);
        });
      },
    );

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
      'keyboard and focus: Tab reaches the button and shows the ring',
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
        'reduced motion: with $source reduced motion one frame after the '
        'pointer arrives the hovered look '
        "${reduced ? 'shows' : 'is still fading in'}",
        (tester) async {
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
              child: themedHost(_widget(style: StratumButtonStyle.outline)),
            ),
          );
          await _hover(tester);
          await tester.pump();
          final hovered = _active(fakeTheme).hoverFill;
          final idle = fakeTheme.color.background.control.input;
          expect(_fills(tester), [isSameColorAs(reduced ? hovered : idle)]);
        },
      );
    }

    testWidgets('text scale: the glyph keeps its side at twice the text size', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: themedHost(_widget()),
          ),
        );
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_glyph), const Size.square(20));
        expect(tester.getSize(_frame), const Size.square(40));
      });
    });

    testWidgets('target size: the target meets the platform size', (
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

    testWidgets('target size: a tiny delete button keeps the platform '
        'target', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(size: WidgetSize.tiny)));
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

    testWidgets(
      'screen reader: one button node reads the label with its enabled state',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_widget()));
        expect(find.bySemanticsLabel(_label), findsOneWidget);
        expect(
          tester.getSemantics(find.bySemanticsLabel(_label)),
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
      },
    );

    testWidgets('screen reader: the disabled button reads disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(disabled: true)));
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(
          label: _label,
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets(
      'contrast in every theme: the glyph meets 3:1 on its fill at rest, '
      'hovered, and pressed in every bundled theme unless the pair is accepted',
      (tester) async {
        final handle = tester.ensureSemantics();
        final themes = {
          'light': defaultThemeSet.light,
          'dark': defaultThemeSet.dark,
          'highContrastLight': defaultThemeSet.highContrastLight,
          'highContrastDark': defaultThemeSet.highContrastDark,
        };
        for (final MapEntry(key: themeName, value: theme) in themes.entries) {
          if (theme == null) fail('The default theme ships no $themeName.');
          final page = theme.color.background.defaults.normal;
          for (final style in _styles) {
            for (final state in _states) {
              await tester.pumpWidget(
                _pageHost(
                  _widget(style: style, state: state),
                  theme: theme,
                ),
              );
              await tester.pumpAndSettle();
              if (state == FullWidgetState.normal) {
                await expectLater(
                  tester,
                  meetsGuideline(textContrastGuideline),
                );
              }
              final fills = _fills(tester);
              final fill = fills.isEmpty
                  ? page
                  : Color.alphaBlend(fills.single, page);
              final glyph = Color.alphaBlend(_glyphColor(tester), fill);
              final ratio = _luminanceRatio(glyph, fill);
              final pair = '$themeName/${style.name}/${state.name}';
              final accepted = _acceptedPairs[pair];
              if (accepted != null) {
                expect(ratio, closeTo(accepted, 0.005), reason: pair);
              } else {
                expect(ratio, greaterThanOrEqualTo(3), reason: pair);
              }
            }
          }
        }
        handle.dispose();
      },
    );

    testWidgets(
      'color-only meaning: the destructive button shows its glyph and name '
      'under high contrast',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _highContrastHost(_widget(style: StratumButtonStyle.destructive)),
        );
        expect(_glyph, findsOneWidget);
        expect(find.bySemanticsLabel(_label), findsOneWidget);
        handle.dispose();
      },
    );

    testWidgets('pointer and drag: a tap and Enter run the same action', (
      tester,
    ) async {
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(onPressed: () => presses++)),
      );
      await tester.tap(_frame);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(presses, 2);
    });

    testWidgets(
      'theme look: the fill differs between the light and dark themes',
      (tester) async {
        Future<Color> fill(StratumThemeData theme) async {
          await tester.pumpWidget(
            _pageHost(_widget(style: StratumButtonStyle.shaded), theme: theme),
          );
          await tester.pumpAndSettle();
          return _fills(tester).single;
        }

        final light = await fill(defaultThemeSet.light);
        expect(await fill(defaultThemeSet.dark!), isNot(isSameColorAs(light)));
      },
    );

    testWidgets(
      'custom style: a foreground replaces the rest and the hovered glyph '
      'color',
      (tester) async {
        const color = Color(0xFF654321);
        for (final state in [FullWidgetState.normal, FullWidgetState.hovered]) {
          await tester.pumpWidget(
            themedHost(
              _widget(
                state: state,
                customStyle: const StratumIconButtonCustomStyle(
                  foreground: color,
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(_glyphColor(tester), isSameColorAs(color));
        }
      },
    );

    testWidgets(
      'custom style: one set field shows and the others keep the theme default',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(
            themedHost(
              _widget(
                customStyle: const StratumIconButtonCustomStyle(side: 64),
              ),
            ),
          );
          expect(tester.getSize(_frame), const Size.square(64));
          expect(tester.getSize(_glyph), const Size.square(20));
          await tester.pumpWidget(
            themedHost(
              _widget(
                customStyle: const StratumIconButtonCustomStyle(
                  foreground: Color(0xFF654321),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(_glyphColor(tester), isSameColorAs(const Color(0xFF654321)));
          expect(tester.getSize(_frame), const Size.square(40));
        });
      },
    );
  });
}
