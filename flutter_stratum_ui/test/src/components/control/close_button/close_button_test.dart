import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button_space.dart';
import 'package:flutter_stratum_ui/src/components/control/close_button/close_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../tooltip_test_helpers.dart';

const _label = 'Close filters';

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

/// The destructive glyph frames under 3:1, each `<theme>/<style>/<frame>` with
/// its measured ratio to two decimals: the glyph keeps the design's own
/// negative icon color over the destructive fill, kept as an accepted gap.
const Map<String, double> _acceptedPairs = {
  'light/destructive/pressed': 2.84,
  'dark/destructive/hovered': 2.11,
  'dark/destructive/pressed': 2.02,
  'dark/destructive/rest': 2.22,
  'highContrastLight/destructive/pressed': 2.84,
  'highContrastDark/destructive/hovered': 2.11,
  'highContrastDark/destructive/pressed': 2.02,
  'highContrastDark/destructive/rest': 2.22,
};

Finder get _subject => find.byType(StratumCloseButton);
Finder get _frame => find.byType(IconButtonFrame);
Finder get _glyph => find.byIcon(PhosphorIconsRegular.x);

Widget _widget({
  String semanticLabel = _label,
  StratumButtonStyle style = StratumButtonStyle.ghost,
  bool showLeadingSpace = true,
  bool showTrailingSpace = false,
  double? customSize,
  WidgetSize size = WidgetSize.medium,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  VoidCallback? onPressed,
  bool pressable = true,
  String? tooltip,
  StratumIconButtonCustomStyle? customStyle,
  ThemeMode? themeMode,
  StratumIconButtonMetrics? metrics,
}) => StratumCloseButton(
  semanticLabel: semanticLabel,
  style: style,
  showLeadingSpace: showLeadingSpace,
  showTrailingSpace: showTrailingSpace,
  customSize: customSize,
  size: size,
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

/// The drop layers the box paints, empty with none.
List<BoxShadow> _bevel(WidgetTester tester) => [
  for (final box in _boxes(tester))
    if (box.decoration case StyleDecoration(:final dropShadow?)) ...dropShadow,
];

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
  final pale = color.icon.defaults.secondary.withValues(alpha: 0.5);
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

/// The glyph, hover and press tiers, and hover bevel [style] draws hovered
/// and pressed in [theme].
({Color glyph, Color hover, Color press, List<BoxShadow> bevel}) _active(
  StratumButtonStyle style,
  StratumThemeData theme,
) {
  final state = theme.color.state;
  final shadow = theme.shadow;
  final dark = theme.color.icon.defaults.primary.withValues(alpha: 0.8);
  return switch (style) {
    StratumButtonStyle.ghost => (
      glyph: dark,
      hover: state.hoverLight,
      press: state.pressLight,
      bevel: const <BoxShadow>[],
    ),
    StratumButtonStyle.outline => (
      glyph: dark,
      hover: state.hoverLight,
      press: state.pressLight,
      bevel: shadow.hoverLight,
    ),
    StratumButtonStyle.shaded => (
      glyph: dark,
      hover: state.hoverLight,
      press: state.pressLight,
      bevel: shadow.hoverLight,
    ),
    StratumButtonStyle.destructive => (
      glyph: theme.color.icon.color.negative,
      hover: state.hoverDestructive,
      press: state.pressDestructive,
      bevel: shadow.hoverDestructive,
    ),
    _ => throw ArgumentError.value(style, 'style', 'is not drawn'),
  };
}

double _luminanceRatio(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final lighter = la > lb ? la : lb;
  final darker = la > lb ? lb : la;
  return (lighter + 0.05) / (darker + 0.05);
}

/// [tier] laid over [idle], or alone over no fill.
Color _laid(Color tier, Color? idle) =>
    idle == null ? tier : Color.alphaBlend(tier, idle);

Future<TestGesture> _hover(WidgetTester tester) async {
  final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
  await gesture.addPointer(location: Offset.zero);
  addTearDown(gesture.removePointer);
  await gesture.moveTo(tester.getCenter(_frame));
  return gesture;
}

Finder get _tooltipBubble => find.byType(StratumSimpleTooltip);

void main() {
  group('StratumCloseButton', () {
    for (final style in _styles) {
      testWidgets('${style.name} draws its fill, border, and pale glyph', (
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
      });
    }

    testWidgets('an unset style draws the ghost look', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumCloseButton(semanticLabel: _label)),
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
          throwsAssertionNaming('StratumCloseButton.style'),
        );
      });
    }

    test('an empty semanticLabel asserts in debug builds', () {
      expect(
        () => _widget(semanticLabel: ''),
        throwsAssertionNaming('StratumCloseButton.semanticLabel'),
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

    for (final style in _styles) {
      for (final forced in [false, true]) {
        testWidgets(
          '${style.name} draws the active glyph, hover fill, and bevel of its '
          'hovered frame under ${forced ? 'a forced state' : 'a pointer'}',
          (tester) async {
            final active = _active(style, fakeTheme);
            final idle = _idle(style, fakeTheme).fill;
            await tester.pumpWidget(
              themedHost(
                _widget(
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
            expect(_fills(tester), [isSameColorAs(_laid(active.hover, idle))]);
            expect(_glyphColor(tester), isSameColorAs(active.glyph));
          },
        );
      }

      testWidgets(
        '${style.name} draws the active glyph and press fill of its pressed '
        'frame with no bevel',
        (tester) async {
          final active = _active(style, fakeTheme);
          final idle = _idle(style, fakeTheme).fill;
          await tester.pumpWidget(
            themedHost(_widget(style: style, state: FullWidgetState.pressed)),
          );
          await tester.pumpAndSettle();
          expect(_fills(tester), [isSameColorAs(_laid(active.press, idle))]);
          expect(_glyphColor(tester), isSameColorAs(active.glyph));
          expect(_bevel(tester), isEmpty);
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

    testWidgets('a tap runs onPressed once', (tester) async {
      var presses = 0;
      await tester.pumpWidget(themedHost(_widget(onPressed: () => presses++)));
      await tester.tap(_frame);
      expect(presses, 1);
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

    testWidgets('destructive draws the negative glyph on the destructive fill '
        'in the normal, hovered, and pressed frames', (tester) async {
      final color = fakeTheme.color;
      for (final (state, fill) in [
        (FullWidgetState.normal, color.button.destructive.normal),
        (
          FullWidgetState.hovered,
          _laid(color.state.hoverDestructive, color.button.destructive.normal),
        ),
        (
          FullWidgetState.pressed,
          _laid(color.state.pressDestructive, color.button.destructive.normal),
        ),
      ]) {
        await tester.pumpWidget(
          themedHost(
            _widget(style: StratumButtonStyle.destructive, state: state),
          ),
        );
        await tester.pumpAndSettle();
        expect(_glyphColor(tester), isSameColorAs(color.icon.color.negative));
        expect(_fills(tester), [isSameColorAs(fill)]);
      }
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

  group('StratumCloseButton size', () {
    testWidgets('the tiny size draws a 24 px box with a 16 px glyph, 4 px '
        'padding, and the extra small radius', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            _widget(size: WidgetSize.tiny, style: StratumButtonStyle.outline),
          ),
        );
        expect(tester.getSize(_frame), const Size.square(24));
        expect(tester.getSize(_glyph), const Size.square(16));
        final style = tester
            .widget<ContainerLayout>(
              find.descendant(
                of: _frame,
                matching: find.byType(ContainerLayout),
              ),
            )
            .style!;
        expect(style.padding, const EdgeInsets.all(4));
        expect(style.borderRadius, BorderRadius.circular(6));
        expect(tester.getSize(_subject).width, 32);
      });
    });

    for (final (size, side) in [
      (WidgetSize.extraTiny, 24.0),
      (WidgetSize.small, 24.0),
      (WidgetSize.large, 40.0),
    ]) {
      testWidgets(
        'the undrawn ${size.name} size takes the nearest drawn step',
        (tester) async {
          await _withTargetPlatform(TargetPlatform.macOS, () async {
            await tester.pumpWidget(themedHost(_widget(size: size)));
            expect(tester.getSize(_frame), Size.square(side));
          });
        },
      );
    }

    testWidgets('a tiny theme default keeps the unset size at medium', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        final themed = fakeTheme.copyWith(
          defaultWidgetSize: const StratumByWindowSize.all(WidgetSize.tiny),
        );
        await tester.pumpWidget(
          themedHost(
            const StratumCloseButton(semanticLabel: _label),
            theme: themed,
          ),
        );
        expect(tester.getSize(_frame), const Size.square(40));
      });
    });

    testWidgets('a custom size keeps the medium glyph whatever the size', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(_widget(size: WidgetSize.tiny, customSize: 28)),
        );
        expect(tester.getSize(_frame), const Size.square(28));
        expect(tester.getSize(_glyph), const Size.square(20));
      });
    });

    for (final (platform, reaches) in [
      (TargetPlatform.iOS, 1),
      (TargetPlatform.android, 1),
      (TargetPlatform.macOS, 0),
    ]) {
      testWidgets('target size: a press 20 px above the middle of a tiny close '
          'button on ${platform.name} runs it $reaches times', (tester) async {
        var presses = 0;
        await _withTargetPlatform(platform, () async {
          await tester.pumpWidget(
            themedHost(
              _widget(size: WidgetSize.tiny, onPressed: () => presses++),
            ),
          );
          final middle = tester.getCenter(_subject);
          await tester.tapAt(middle - const Offset(0, 20));
          expect(presses, reaches);
          await tester.tapAt(middle);
          expect(presses, reaches + 1);
        });
      });
    }
  });

  group('StratumCloseButton tooltip', () {
    setUp(() {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
    });

    for (final tooltip in <String?>[null, 'Dismiss the filter panel', '']) {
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
        focused?.context?.findAncestorWidgetOfExactType<StratumCloseButton>(),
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

  group('StratumCloseButton accessibility gate', () {
    testWidgets('mouse cursor: the enabled tap cursor, the '
        'forbidden cursor while disabled', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        Future<SystemMouseCursor> cursor({bool disabled = false}) async {
          await tester.pumpWidget(
            themedHost(withCursorSentinel(_widget(disabled: disabled))),
          );
          await tester.pumpAndSettle();
          return cursorAt(tester, tester.getCenter(_subject));
        }

        expect(await cursor(), enabledTapCursor);
        expect(await cursor(disabled: true), SystemMouseCursors.forbidden);
      });
    });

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
          final hovered = _laid(
            fakeTheme.color.state.hoverLight,
            fakeTheme.color.background.control.input,
          );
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
      'contrast in every theme: text contrast passes and the glyph meets '
      '3:1 on its fill in every bundled theme unless the pair is accepted',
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
            await tester.pumpWidget(
              _pageHost(_widget(style: style), theme: theme),
            );
            await tester.pumpAndSettle();
            await expectLater(tester, meetsGuideline(textContrastGuideline));
            if (style == StratumButtonStyle.destructive) {
              final fill = _idle(style, theme).fill!;
              final active = _active(style, theme);
              for (final (frame, tier, glyph) in [
                ('rest', null, _idle(style, theme).glyph),
                ('hovered', active.hover, active.glyph),
                ('pressed', active.press, active.glyph),
              ]) {
                final under = tier == null
                    ? fill
                    : Color.alphaBlend(tier, fill);
                final ratio = _luminanceRatio(
                  Color.alphaBlend(glyph, under),
                  under,
                );
                final pair = '$themeName/destructive/$frame';
                final accepted = _acceptedPairs[pair];
                if (accepted != null) {
                  expect(ratio, closeTo(accepted, 0.005), reason: pair);
                } else {
                  expect(ratio, greaterThanOrEqualTo(3), reason: pair);
                }
              }
              continue;
            }
            final idle = _idle(style, theme).fill;
            final fill = idle == null ? page : Color.alphaBlend(idle, page);
            final glyph = Color.alphaBlend(_glyphColor(tester), fill);
            expect(
              _luminanceRatio(glyph, fill),
              greaterThanOrEqualTo(3),
              reason: '${style.name} in ${theme.runtimeType}',
            );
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
