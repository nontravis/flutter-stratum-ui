import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/close_drawer_button/stratum_drawer_edge.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button_space.dart';
import 'package:flutter_stratum_ui/src/components/control/close_drawer_button/close_drawer_button.dart';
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

const _label = 'Collapse filters';

const List<StratumButtonStyle> _styles = [
  StratumButtonStyle.ghost,
  StratumButtonStyle.outline,
  StratumButtonStyle.shaded,
];

const List<StratumButtonStyle> _undrawnStyles = [
  StratumButtonStyle.filledBrand,
  StratumButtonStyle.filled,
  StratumButtonStyle.destructive,
];

Finder get _subject => find.byType(StratumCloseDrawerButton);
Finder get _frame => find.byType(IconButtonFrame);
Finder get _glyph => find.byIcon(PhosphorIconsRegular.caretDoubleRight);

Widget _widget({
  String semanticLabel = _label,
  StratumButtonStyle style = StratumButtonStyle.ghost,
  StratumDrawerEdge edge = StratumDrawerEdge.end,
  double? customSize,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  VoidCallback? onPressed,
  bool pressable = true,
  String? tooltip,
  StratumIconButtonCustomStyle? customStyle,
  ThemeMode? themeMode,
  StratumIconButtonMetrics? metrics,
}) => StratumCloseDrawerButton(
  semanticLabel: semanticLabel,
  style: style,
  edge: edge,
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
  final primary = color.icon.defaults.primary.withValues(alpha: 0.8);
  return switch (style) {
    StratumButtonStyle.ghost => (fill: null, border: null, glyph: primary),
    StratumButtonStyle.outline => (
      fill: color.background.control.input,
      border: color.border.defaults.normal,
      glyph: primary,
    ),
    StratumButtonStyle.shaded => (
      fill: color.button.shaded.normal,
      border: color.border.control.shaded,
      glyph: primary,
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
  group('StratumCloseDrawerButton', () {
    for (final style in _styles) {
      testWidgets('${style.name} draws its fill, border, and primary glyph', (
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
        themedHost(const StratumCloseDrawerButton(semanticLabel: _label)),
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
          throwsAssertionNaming('StratumCloseDrawerButton.style'),
        );
      });
    }

    test('an empty semanticLabel asserts in debug builds', () {
      expect(
        () => _widget(semanticLabel: ''),
        throwsAssertionNaming('StratumCloseDrawerButton.semanticLabel'),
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
      for (final direction in TextDirection.values) {
        testWidgets('${style.name} draws its space on the end side under '
            '${direction.name} text', (tester) async {
          await _withTargetPlatform(TargetPlatform.macOS, () async {
            await tester.pumpWidget(
              themedHost(_widget(style: style), textDirection: direction),
            );
            final frame = tester.getRect(_frame);
            final spaces = find.byType(ButtonSpace);
            if (style == StratumButtonStyle.ghost) {
              expect(spaces, findsNothing);
              return;
            }
            final space = tester.getRect(spaces);
            expect(space.width, 8);
            expect(
              direction == TextDirection.ltr
                  ? space.left == frame.right
                  : space.right == frame.left,
              isTrue,
            );
          });
        });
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

    for (final (edge, glyph) in [
      (StratumDrawerEdge.end, PhosphorIconsRegular.caretDoubleRight),
      (StratumDrawerEdge.start, PhosphorIconsRegular.caretDoubleLeft),
    ]) {
      for (final direction in TextDirection.values) {
        testWidgets(
          'the ${edge.name} edge draws its caret, mirrored under rtl text, '
          'so it points toward the edge it collapses into (${direction.name})',
          (tester) async {
            await tester.pumpWidget(
              themedHost(_widget(edge: edge), textDirection: direction),
            );
            expect(find.byIcon(glyph), findsOneWidget);
            final rich = find.descendant(
              of: find.byIcon(glyph),
              matching: find.byType(RichText),
            );
            final scaleX = tester
                .renderObject(rich)
                .getTransformTo(null)
                .entry(0, 0);
            expect(scaleX, direction == TextDirection.rtl ? -1 : 1);
          },
        );
      }
    }

    testWidgets('an unset edge draws the end caret', (tester) async {
      await tester.pumpWidget(
        themedHost(const StratumCloseDrawerButton(semanticLabel: _label)),
      );
      expect(
        find.byIcon(PhosphorIconsRegular.caretDoubleRight),
        findsOneWidget,
      );
    });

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

  group('StratumCloseDrawerButton tooltip', () {
    setUp(() {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
    });

    for (final tooltip in <String?>[null, 'Collapse the filter drawer', '']) {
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
        focused?.context
            ?.findAncestorWidgetOfExactType<StratumCloseDrawerButton>(),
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

  group('StratumCloseDrawerButton accessibility gate', () {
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
      'contrast in every theme: text contrast passes and the glyph meets 3:1 '
      'on its fill in every bundled theme',
      (tester) async {
        final handle = tester.ensureSemantics();
        final themes = [
          defaultThemeSet.light,
          defaultThemeSet.dark,
          defaultThemeSet.highContrastLight,
          defaultThemeSet.highContrastDark,
        ].nonNulls;
        for (final theme in themes) {
          final page = theme.color.background.defaults.normal;
          for (final style in _styles) {
            await tester.pumpWidget(
              _pageHost(_widget(style: style), theme: theme),
            );
            await tester.pumpAndSettle();
            await expectLater(tester, meetsGuideline(textContrastGuideline));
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
      'color-only meaning: the glyph shape shows under high contrast',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _highContrastHost(_widget(style: StratumButtonStyle.outline)),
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
