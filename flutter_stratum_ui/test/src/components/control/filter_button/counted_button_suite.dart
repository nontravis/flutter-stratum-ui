import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/gestures.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_falmodel/flutter_falmodel.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/button/stratum_button_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_custom_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_button/stratum_icon_button_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/focus_border.dart';
import 'package:flutter_stratum_ui/src/components/control/button_space.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/components/overlay/tooltip/simple_tooltip.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/cursor_probe.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../tooltip_test_helpers.dart';

const _label = 'Filters';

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

const List<FullWidgetState> _states = [
  FullWidgetState.normal,
  FullWidgetState.hovered,
  FullWidgetState.pressed,
];

/// The counter number's ratio on its fill in the bundled light, dark,
/// high-contrast light, and high-contrast dark themes. The light pair is the
/// white on-color text on a filled hue that the design draws, kept as an
/// accepted gap; pinning it makes a token change show up here.
const List<double> _counterNumberRatios = [3.76, 5.25, 3.76, 5.25];

/// The side of the box and of the glyph at each of the three drawn steps.
const List<(WidgetSize, double, double)> _steps = [
  (WidgetSize.small, 32, 16),
  (WidgetSize.medium, 40, 20),
  (WidgetSize.large, 48, 24),
];

/// The parameters of one button under test, with the widgets' own defaults.
class CountedSpec {
  const new({
    this.semanticLabel = _label,
    this.count = 0,
    this.size,
    this.style = StratumButtonStyle.ghost,
    this.showLeadingSpace = true,
    this.showTrailingSpace = false,
    this.customSize,
    this.state = FullWidgetState.normal,
    this.disabled = false,
    this.themeMode,
    this.onPressed,
    this.tooltip,
    this.customStyle,
    this.metrics,
  });

  final String semanticLabel;
  final int count;
  final WidgetSize? size;
  final StratumButtonStyle style;
  final bool showLeadingSpace;
  final bool showTrailingSpace;
  final double? customSize;
  final FullWidgetState state;
  final bool disabled;
  final ThemeMode? themeMode;
  final VoidCallback? onPressed;
  final String? tooltip;
  final StratumIconButtonCustomStyle? customStyle;
  final StratumIconButtonMetrics? metrics;
}

/// How far the counter's top and end edges stand past the glyph's top end
/// corner, as the Figma set draws it: 13 px at the small glyph, else 12 px.
double _counterReachOf(double glyphSide) => glyphSide <= 16 ? 13 : 12;

Finder get _frame => find.byType(IconButtonFrame);
Finder get _glyph => find.byType(Icon);
Finder get _counter => find.byType(StratumCounter);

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

/// The boxes the button paints behind its glyph; the counter's own boxes are
/// not among them.
Iterable<DecoratedBox> _boxes(WidgetTester tester) {
  final counted = tester
      .widgetList<DecoratedBox>(
        find.descendant(of: _counter, matching: find.byType(DecoratedBox)),
      )
      .toSet();
  return tester
      .widgetList<DecoratedBox>(
        find.descendant(of: _frame, matching: find.byType(DecoratedBox)),
      )
      .where((box) => !counted.contains(box));
}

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

/// The shadow layers the box paints, drop and inner, empty with none.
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

Color _glyphColor(WidgetTester tester) => tester.widget<Icon>(_glyph).color!;

/// The color of the ring the button's tap surface paints, the last
/// `drawDRRect` under it.
Color _ringColor(WidgetTester tester, Finder subject) {
  late Color color;
  expect(
    tester.renderObject(
      find.descendant(of: subject, matching: find.byType(StratumFocusBorder)),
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

/// The idle fill and border [style] draws in [theme].
({Color? fill, Color? border}) _idle(
  StratumButtonStyle style,
  StratumThemeData theme,
) {
  final color = theme.color;
  return switch (style) {
    StratumButtonStyle.ghost => (fill: null, border: null),
    StratumButtonStyle.outline => (
      fill: color.background.control.input,
      border: color.border.defaults.normal,
    ),
    StratumButtonStyle.shaded => (
      fill: color.button.shaded.normal,
      border: color.border.control.shaded,
    ),
    _ => throw ArgumentError.value(style, 'style', 'is not drawn'),
  };
}

/// The hover and press fills and hover bevel [style] draws in [theme]: the
/// state tier laid over the idle fill, or alone over none.
({Color hoverFill, Color pressFill, List<BoxShadow> bevel}) _tiers(
  StratumButtonStyle style,
  StratumThemeData theme,
) {
  final fill = _idle(style, theme).fill;
  Color laid(Color tier) => fill == null ? tier : Color.alphaBlend(tier, fill);
  return (
    hoverFill: laid(theme.color.state.hoverLight),
    pressFill: laid(theme.color.state.pressLight),
    bevel: style == StratumButtonStyle.ghost
        ? const []
        : theme.shadow.hoverLight,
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

/// Whether [focus] sits inside the widget [owner] built.
bool _focusIsInside(FocusNode? focus, Element owner) {
  var inside = false;
  focus?.context?.visitAncestorElements((element) {
    inside = element == owner;
    return !inside;
  });
  return inside;
}

/// Registers the tests every counted button holds, under the group
/// `[widgetName]`: [build] makes the button of a [CountedSpec] and [bare] the
/// button with only its label set.
void countedButtonSuite({
  required String widgetName,
  required Type subjectType,
  required IconData glyph,
  required Widget Function(CountedSpec spec) build,
  required Widget Function(String label) bare,
}) {
  final subject = find.byType(subjectType);

  Widget widget({
    String semanticLabel = _label,
    int count = 0,
    WidgetSize? size,
    StratumButtonStyle style = StratumButtonStyle.ghost,
    bool showLeadingSpace = true,
    bool showTrailingSpace = false,
    double? customSize,
    FullWidgetState state = FullWidgetState.normal,
    bool disabled = false,
    ThemeMode? themeMode,
    VoidCallback? onPressed,
    bool pressable = true,
    String? tooltip,
    StratumIconButtonCustomStyle? customStyle,
    StratumIconButtonMetrics? metrics,
  }) => build(
    CountedSpec(
      semanticLabel: semanticLabel,
      count: count,
      size: size,
      style: style,
      showLeadingSpace: showLeadingSpace,
      showTrailingSpace: showTrailingSpace,
      customSize: customSize,
      state: state,
      disabled: disabled,
      themeMode: themeMode,
      onPressed: pressable ? (onPressed ?? () {}) : null,
      tooltip: tooltip,
      customStyle: customStyle,
      metrics: metrics,
    ),
  );

  StratumThemeData themeOf(ThemeMode mode) =>
      mode == ThemeMode.dark ? defaultThemeSet.dark! : defaultThemeSet.light;

  group(widgetName, () {
    testWidgets('it draws its own glyph', (tester) async {
      await tester.pumpWidget(themedHost(widget()));
      expect(tester.widget<Icon>(_glyph).icon, glyph);
    });

    testWidgets('an unset count draws the rest glyph and no counter', (
      tester,
    ) async {
      await tester.pumpWidget(themedHost(bare(_label)));
      await tester.pumpAndSettle();
      final rest = fakeTheme.color.icon.defaults.secondary;
      expect(_glyphColor(tester), isSameColorAs(rest));
      expect(_counter, findsNothing);
    });

    for (final count in [0, -1, -40]) {
      testWidgets(
        'count $count draws the rest glyph, no counter, and no value',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(themedHost(widget(count: count)));
          await tester.pumpAndSettle();
          expect(
            _glyphColor(tester),
            isSameColorAs(fakeTheme.color.icon.defaults.secondary),
          );
          expect(_counter, findsNothing);
          final data = tester
              .getSemantics(find.bySemanticsLabel(_label))
              .getSemanticsData();
          expect(data.value, isEmpty);
          handle.dispose();
        },
      );
    }

    testWidgets('count 3 draws the active glyph and a small filled blue '
        'counter of 3', (tester) async {
      await tester.pumpWidget(themedHost(widget(count: 3)));
      await tester.pumpAndSettle();
      expect(
        _glyphColor(tester),
        isSameColorAs(fakeTheme.color.icon.defaults.primary),
      );
      final counter = tester.widget<StratumCounter>(_counter);
      expect(counter.count, 3);
      expect(counter.variant, StratumCounterVariant.filled);
      expect(counter.badgeColor, StratumBadgeColor.blue);
      expect(counter.size, WidgetSize.small);
      expect(
        find.descendant(of: _counter, matching: find.text('3')),
        findsOneWidget,
      );
    });

    for (final (size, _, glyphSide) in _steps) {
      for (final direction in TextDirection.values) {
        testWidgets('count 3 draws the counter off the top end corner of the '
            '${size.name} glyph in every style under ${direction.name} text', (
          tester,
        ) async {
          await _withTargetPlatform(TargetPlatform.macOS, () async {
            final reach = _counterReachOf(glyphSide);
            for (final style in _styles) {
              await tester.pumpWidget(
                themedHost(
                  widget(count: 3, size: size, style: style),
                  textDirection: direction,
                ),
              );
              final glyphRect = tester.getRect(_glyph);
              final mark = tester.getRect(_counter);
              expect(mark.top, closeTo(glyphRect.top - reach, 0.01));
              if (direction == TextDirection.ltr) {
                expect(mark.right, closeTo(glyphRect.right + reach, 0.01));
              } else {
                expect(mark.left, closeTo(glyphRect.left - reach, 0.01));
              }
            }
          });
        });
      }
    }

    testWidgets('the counter follows the glyph under custom metrics and a '
        'custom size', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        for (final spec in [
          widget(
            count: 3,
            size: WidgetSize.medium,
            metrics: const StratumIconButtonMetrics(side: 56, glyphSide: 28),
          ),
          widget(count: 3, customSize: 52),
        ]) {
          await tester.pumpWidget(themedHost(spec));
          await tester.pumpAndSettle();
          final glyphRect = tester.getRect(_glyph);
          final mark = tester.getRect(_counter);
          final reach = _counterReachOf(glyphRect.width);
          expect(mark.top, closeTo(glyphRect.top - reach, 0.01));
          expect(mark.right, closeTo(glyphRect.right + reach, 0.01));
        }
      });
    });

    testWidgets('the counter follows the box while a custom size animates', (
      tester,
    ) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(widget(count: 3, customSize: 40)));
        await tester.pumpAndSettle();
        await tester.pumpWidget(themedHost(widget(count: 3, customSize: 56)));
        await tester.pump(const Duration(milliseconds: 50));
        final box = tester.getSize(_frame).width;
        expect(box, greaterThan(40));
        expect(box, lessThan(56));
        final glyphRect = tester.getRect(_glyph);
        final mark = tester.getRect(_counter);
        final reach = _counterReachOf(glyphRect.width);
        expect(mark.top, closeTo(glyphRect.top - reach, 0.01));
        expect(mark.right, closeTo(glyphRect.right + reach, 0.01));
        await tester.pumpAndSettle();
      });
    });

    testWidgets('the counter overflows the small box edge and meets the large '
        'box corner', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            widget(
              count: 3,
              size: WidgetSize.small,
              style: StratumButtonStyle.outline,
            ),
          ),
        );
        var box = tester.getRect(_frame);
        var mark = tester.getRect(_counter);
        expect(mark.top, closeTo(box.top - 5, 0.01));
        expect(mark.right, closeTo(box.right + 5, 0.01));
        await tester.pumpWidget(
          themedHost(
            widget(
              count: 3,
              size: WidgetSize.large,
              style: StratumButtonStyle.outline,
            ),
          ),
        );
        await tester.pumpAndSettle();
        box = tester.getRect(_frame);
        mark = tester.getRect(_counter);
        expect(mark.top, closeTo(box.top, 0.01));
        expect(mark.right, closeTo(box.right, 0.01));
      });
    });

    testWidgets('the counter keeps its place on the glyph when a space sits '
        'beside the box', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            widget(
              count: 3,
              style: StratumButtonStyle.outline,
              showTrailingSpace: true,
            ),
          ),
        );
        final glyphRect = tester.getRect(_glyph);
        final reach = _counterReachOf(glyphRect.width);
        expect(
          tester.getRect(_counter).right,
          closeTo(glyphRect.right + reach, 0.01),
        );
        expect(
          tester.getRect(subject).right,
          greaterThan(tester.getRect(_frame).right),
        );
      });
    });

    testWidgets(
      'a count above the counter maximum keeps the box and draws the capped '
      'counter',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(themedHost(widget(count: 3)));
          final frameSize = tester.getSize(_frame);
          final subjectSize = tester.getSize(subject);
          final targetSize = tester
              .getSemantics(find.bySemanticsLabel(_label))
              .rect
              .size;
          await tester.pumpWidget(themedHost(widget(count: 1000)));
          expect(tester.getSize(_frame), frameSize);
          expect(tester.getSize(subject), subjectSize);
          expect(
            tester.getSemantics(find.bySemanticsLabel(_label)).rect.size,
            targetSize,
          );
          expect(
            find.descendant(of: _counter, matching: find.text('99+')),
            findsOneWidget,
          );
          expect(find.text('1000'), findsNothing);
        });
        handle.dispose();
      },
    );

    testWidgets('a count change keeps the button and its focus', (
      tester,
    ) async {
      await tester.pumpWidget(_keyboardHost(widget()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus;
      final element = tester.element(_frame);
      await tester.pumpWidget(_keyboardHost(widget(count: 3)));
      await tester.pump();
      expect(tester.element(_frame), same(element));
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(focused?.hasPrimaryFocus, isTrue);
    });

    for (final (size, side, glyphSide) in _steps) {
      testWidgets('the ${size.name} size draws a $side px box and a '
          '$glyphSide px glyph', (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(themedHost(widget(size: size)));
          expect(tester.getSize(_frame), Size.square(side));
          expect(tester.getSize(_glyph), Size.square(glyphSide));
        });
      });
    }

    for (final (size, side) in [
      (WidgetSize.extraTiny, 32.0),
      (WidgetSize.tiny, 32.0),
      (WidgetSize.huge, 48.0),
      (WidgetSize.extraHuge, 48.0),
    ]) {
      testWidgets('the undrawn ${size.name} size takes the nearest drawn '
          'step, a $side px box', (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(themedHost(widget(size: size)));
          expect(tester.getSize(_frame), Size.square(side));
        });
      });
    }

    testWidgets("the tiny and extra tiny sizes keep the small step's radius "
        'and padding', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(widget(size: WidgetSize.small)));
        final small = tester
            .widget<ContainerLayout>(
              find.descendant(
                of: _frame,
                matching: find.byType(ContainerLayout),
              ),
            )
            .style!;
        for (final size in [WidgetSize.tiny, WidgetSize.extraTiny]) {
          await tester.pumpWidget(themedHost(widget(size: size)));
          final style = tester
              .widget<ContainerLayout>(
                find.descendant(
                  of: _frame,
                  matching: find.byType(ContainerLayout),
                ),
              )
              .style!;
          expect(style.borderRadius, small.borderRadius);
          expect(style.padding, small.padding);
        }
      });
    });

    testWidgets('an unset size draws the theme default size', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        for (final (size, side, _) in _steps) {
          final themed = fakeTheme.copyWith(
            defaultWidgetSize: StratumByWindowSize.all(size),
          );
          await tester.pumpWidget(const SizedBox());
          await tester.pumpWidget(themedHost(bare(_label), theme: themed));
          expect(tester.getSize(_frame), Size.square(side), reason: size.name);
        }
      });
    });

    for (final side in [28.0, 52.0]) {
      testWidgets('a custom size of $side sets the side of the box', (
        tester,
      ) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(themedHost(widget(customSize: side)));
          expect(tester.getSize(_frame), Size.square(side));
        });
      });
    }

    testWidgets('metrics set the side and glyph over the step', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            widget(
              size: WidgetSize.medium,
              metrics: const StratumIconButtonMetrics(side: 56, glyphSide: 28),
            ),
          ),
        );
        expect(tester.getSize(_frame), const Size.square(56));
        expect(tester.getSize(_glyph), const Size.square(28));
      });
    });

    for (final style in _styles) {
      testWidgets('${style.name} draws its fill, border, and rest glyph', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(widget(style: style)));
        await tester.pumpAndSettle();
        final look = _idle(style, fakeTheme);
        expect(_fills(tester), [
          if (look.fill != null) isSameColorAs(look.fill!),
        ]);
        expect(
          _borderColor(tester),
          look.border == null ? isNull : isSameColorAs(look.border!),
        );
        expect(
          _glyphColor(tester),
          isSameColorAs(fakeTheme.color.icon.defaults.secondary),
        );
      });
    }

    testWidgets('an unset style draws the ghost look', (tester) async {
      await tester.pumpWidget(themedHost(bare(_label)));
      await tester.pumpAndSettle();
      expect(_fills(tester), isEmpty);
      expect(_borderColor(tester), isNull);
    });

    for (final style in _undrawnStyles) {
      test('the ${style.name} style asserts in debug builds', () {
        expect(
          () => widget(style: style),
          throwsAssertionNaming('$widgetName.style'),
        );
      });
    }

    test('an empty semanticLabel asserts in debug builds', () {
      expect(
        () => widget(semanticLabel: ''),
        throwsAssertionNaming('$widgetName.semanticLabel'),
      );
    });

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
                    widget(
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

    for (final count in [0, 3]) {
      for (final style in _styles) {
        for (final forced in [false, true]) {
          testWidgets(
            'count $count ${style.name} draws the active glyph, hover fill, '
            'and bevel under ${forced ? 'a forced state' : 'a pointer'}',
            (tester) async {
              final tiers = _tiers(style, fakeTheme);
              await tester.pumpWidget(
                themedHost(
                  widget(
                    count: count,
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
              expect(_bevel(tester), tiers.bevel);
              expect(_fills(tester), [isSameColorAs(tiers.hoverFill)]);
              expect(
                _glyphColor(tester),
                isSameColorAs(fakeTheme.color.icon.defaults.primary),
              );
              final border = _idle(style, fakeTheme).border;
              expect(
                _borderColor(tester),
                border == null ? isNull : isSameColorAs(border),
              );
            },
          );
        }

        testWidgets(
          'count $count ${style.name} draws the active glyph and press fill '
          'with no bevel when pressed',
          (tester) async {
            final tiers = _tiers(style, fakeTheme);
            await tester.pumpWidget(
              themedHost(
                widget(
                  count: count,
                  style: style,
                  state: FullWidgetState.pressed,
                ),
              ),
            );
            await tester.pumpAndSettle();
            expect(_fills(tester), [isSameColorAs(tiers.pressFill)]);
            expect(
              _glyphColor(tester),
              isSameColorAs(fakeTheme.color.icon.defaults.primary),
            );
            expect(_bevel(tester), isEmpty);
          },
        );
      }
    }

    testWidgets('a disabled button dims with its counter to the theme '
        'opacity and runs nothing', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        themedHost(
          widget(count: 3, disabled: true, onPressed: () => presses++),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(subject, warnIfMissed: false);
      expect(presses, 0);
      final dimming = find
          .descendant(of: subject, matching: find.byType(AnimatedOpacity))
          .first;
      expect(
        tester.widget<AnimatedOpacity>(dimming).opacity,
        fakeTheme.opacity.disabled,
      );
      expect(find.descendant(of: dimming, matching: _counter), findsOneWidget);
    });

    testWidgets('a tap runs onPressed once', (tester) async {
      var presses = 0;
      await tester.pumpWidget(themedHost(widget(onPressed: () => presses++)));
      await tester.tap(_frame);
      await tester.pump();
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
          _keyboardHost(widget(count: 3, onPressed: () => presses++)),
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
        _keyboardHost(widget(onPressed: () => presses++)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(presses, 0);
    });

    testWidgets('one button node reads the label and value, and the glyph '
        'and counter add no node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(widget(count: 3)));
      expect(_buttonNodes(tester), hasLength(1));
      expect(
        _semanticsNodes(tester).where((node) {
          final data = node.getSemanticsData();
          return data.label.isNotEmpty || data.value.isNotEmpty;
        }),
        hasLength(1),
      );
      handle.dispose();
    });

    testWidgets('a null onPressed leaves the idle look under a pointer, '
        'takes no Tab stop, and offers no tap action', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _keyboardHost(
          widget(style: StratumButtonStyle.outline, pressable: false),
        ),
      );
      final idle = _idle(StratumButtonStyle.outline, fakeTheme);
      await _hover(tester);
      await tester.pumpAndSettle();
      expect(_bevel(tester), isEmpty);
      expect(_fills(tester), [isSameColorAs(idle.fill!)]);
      expect(
        _glyphColor(tester),
        isSameColorAs(fakeTheme.color.icon.defaults.secondary),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final data = tester
          .getSemantics(find.bySemanticsLabel(_label))
          .getSemanticsData();
      expect(data.hasAction(SemanticsAction.focus), isFalse);
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      handle.dispose();
    });

    testWidgets('a forced theme mode draws the fill and glyph of that theme '
        'over the ambient one', (tester) async {
      final dark = themeOf(ThemeMode.dark);
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: widget(
                style: StratumButtonStyle.outline,
                count: 3,
                themeMode: ThemeMode.dark,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        _fills(tester).single,
        isSameColorAs(dark.color.background.control.input),
      );
      expect(
        _glyphColor(tester),
        isSameColorAs(dark.color.icon.defaults.primary),
      );
      expect(
        tester
            .widget<ContainerLayout>(
              find
                  .descendant(
                    of: _counter,
                    matching: find.byType(ContainerLayout),
                  )
                  .first,
            )
            .style!
            .backgroundColor,
        isSameColorAs(dark.color.background.color.blue),
      );
    });

    testWidgets('the counter stack does not clip, so the focus ring and '
        'bevel paint outside the box', (tester) async {
      await tester.pumpWidget(themedHost(widget(count: 3)));
      final stack = tester.widget<Stack>(
        find.ancestor(of: _counter, matching: find.byType(Stack)).first,
      );
      expect(stack.clipBehavior, Clip.none);
    });
  });

  group('$widgetName tooltip', () {
    setUp(() {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
    });

    for (final (count, tooltip) in <(int, String?)>[
      (3, null),
      (3, 'Narrow the list'),
      (3, ''),
      (0, null),
      (0, 'Narrow the list'),
      (0, ''),
    ]) {
      final shown = tooltip ?? _label;
      final what = switch (tooltip) {
        null => 'its name',
        '' => 'an empty text',
        _ => 'a set text',
      };
      testWidgets(
        'screen reader: with count $count, a pointer rest with $what as the '
        'tooltip reads one button node by its name, then the count, and the '
        'counter adds no node',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(widget(count: count, tooltip: tooltip)),
          );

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
            expect(
              find.descendant(
                of: _tooltipBubble,
                matching: find.text('$count'),
              ),
              findsNothing,
            );
          }
          expect(_buttonNodes(tester), hasLength(1));
          final readings = tooltipReadings(_semanticsNodes(tester));
          expect(readings, hasLength(1));
          expect(readings.single.label, _label);
          expect(readings.single.value, count == 0 ? '' : '$count');
          expect(readings.single.tooltip, tooltip ?? '');
          handle.dispose();
        },
      );
    }

    testWidgets(
      'keyboard and focus: the first Escape closes only the tooltip, the '
      'next reaches the surface, and focus stays on the button',
      (tester) async {
        var surfaceEscapes = 0;
        await tester.pumpWidget(
          escapeOwningHost(widget(), onEscape: () => surfaceEscapes++),
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_tooltipBubble, findsOneWidget);
        final focused = FocusManager.instance.primaryFocus;
        expect(_focusIsInside(focused, tester.element(subject)), isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(_tooltipBubble, findsNothing);
        expect(surfaceEscapes, 0);
        expect(FocusManager.instance.primaryFocus, same(focused));

        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(surfaceEscapes, 1);
        expect(FocusManager.instance.primaryFocus, same(focused));
      },
    );
  });

  group('$widgetName accessibility gate', () {
    testWidgets(
      'mouse cursor: the basic cursor on a native desktop, the forbidden '
      'cursor while disabled',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          Future<SystemMouseCursor> cursor({bool disabled = false}) async {
            await tester.pumpWidget(
              themedHost(
                withCursorSentinel(widget(count: 3, disabled: disabled)),
              ),
            );
            await tester.pumpAndSettle();
            return cursorAt(tester, tester.getCenter(subject));
          }

          expect(await cursor(), SystemMouseCursors.basic);
          expect(await cursor(disabled: true), SystemMouseCursors.forbidden);
        });
      },
    );

    for (final count in [0, 3]) {
      testWidgets(
        'contrast and labels: with count $count text contrast and labeled '
        'tap targets pass',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_pageHost(widget(count: count)));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        },
      );
    }

    testWidgets(
      'keyboard and focus: Tab reaches the button and shows the ring',
      (tester) async {
        await tester.pumpWidget(_keyboardHost(widget(count: 3)));
        final idle = _ringColor(tester, subject);
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        expect(_ringColor(tester, subject), isNot(isSameColorAs(idle)));
        expect(
          _ringColor(tester, subject),
          isSameColorAs(fakeTheme.focus.outsideColor),
        );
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
              child: themedHost(widget(style: StratumButtonStyle.outline)),
            ),
          );
          await _hover(tester);
          await tester.pump();
          final hovered = _tiers(StratumButtonStyle.outline, fakeTheme);
          final idle = fakeTheme.color.background.control.input;
          expect(_fills(tester), [
            isSameColorAs(reduced ? hovered.hoverFill : idle),
          ]);
        },
      );
    }

    testWidgets(
      'text scale: the glyph, box, and counter keep their rects at twice '
      'the text size',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          Future<(Rect, Rect, Rect)> rects(TextScaler scaler) async {
            await tester.pumpWidget(
              MediaQuery(
                data: MediaQueryData(textScaler: scaler),
                child: themedHost(widget(count: 3)),
              ),
            );
            return (
              tester.getRect(_frame),
              tester.getRect(_glyph),
              tester.getRect(_counter),
            );
          }

          final plain = await rects(TextScaler.noScaling);
          final scaled = await rects(const TextScaler.linear(2));
          expect(tester.takeException(), isNull);
          expect(scaled, plain);
        });
      },
    );

    testWidgets(
      'text scale: twice the text size at a custom size between two steps '
      'keeps the box, glyph, and counter in their rects with no clipping or '
      'overflow',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          Future<(Rect, Rect, Rect)> rects(TextScaler scaler) async {
            await tester.pumpWidget(
              MediaQuery(
                data: MediaQueryData(textScaler: scaler),
                child: themedHost(widget(count: 3, customSize: 44)),
              ),
            );
            return (
              tester.getRect(_frame),
              tester.getRect(_glyph),
              tester.getRect(_counter),
            );
          }

          final plain = await rects(TextScaler.noScaling);
          final scaled = await rects(const TextScaler.linear(2));
          expect(tester.takeException(), isNull);
          expect(tester.getSize(_frame), const Size.square(44));
          expect(scaled, plain);
          expect(plain.$1.contains(plain.$2.topLeft), isTrue);
          expect(plain.$1.contains(plain.$2.bottomRight), isTrue);
        });
      },
    );

    testWidgets('target size: the target meets the platform size', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(widget(count: 3)));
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
      'screen reader: one button node reads the label, the count as its '
      'value, and its enabled state',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(widget(count: 3)));
        expect(find.bySemanticsLabel(_label), findsOneWidget);
        expect(
          tester.getSemantics(find.bySemanticsLabel(_label)),
          matchesSemantics(
            label: _label,
            value: '3',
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

    testWidgets(
      'screen reader: a count of 1000 reads its own number as the value',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(widget(count: 1000)));
        expect(
          tester
              .getSemantics(find.bySemanticsLabel(_label))
              .getSemanticsData()
              .value,
          '1000',
        );
        handle.dispose();
      },
    );

    testWidgets('screen reader: the disabled button reads disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(widget(count: 3, disabled: true)));
      expect(
        tester.getSemantics(find.bySemanticsLabel(_label)),
        matchesSemantics(
          label: _label,
          value: '3',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets(
      'contrast in every theme: the glyph meets 3:1 on its fill at rest, '
      'hovered, and pressed in every bundled theme, with and without a count',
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
            for (final state in _states) {
              for (final count in [0, 3]) {
                await tester.pumpWidget(
                  _pageHost(
                    widget(style: style, state: state, count: count),
                    theme: theme,
                  ),
                );
                await tester.pumpAndSettle();
                final fills = _fills(tester);
                final fill = fills.isEmpty
                    ? page
                    : Color.alphaBlend(fills.single, page);
                final glyph = Color.alphaBlend(_glyphColor(tester), fill);
                expect(
                  _luminanceRatio(glyph, fill),
                  greaterThanOrEqualTo(3),
                  reason:
                      '${style.name} ${state.name} count $count in '
                      '${theme.runtimeType}',
                );
              }
            }
          }
        }
        handle.dispose();
      },
    );

    testWidgets(
      'contrast in every theme: the counter number keeps its measured ratio '
      'on the counter fill, the light pair being the accepted design look',
      (tester) async {
        final themes = [
          defaultThemeSet.light,
          defaultThemeSet.dark,
          defaultThemeSet.highContrastLight,
          defaultThemeSet.highContrastDark,
        ].nonNulls;
        for (final (index, theme) in themes.indexed) {
          await tester.pumpWidget(_pageHost(widget(count: 3), theme: theme));
          await tester.pumpAndSettle();
          final number = tester
              .widget<Text>(
                find.descendant(of: _counter, matching: find.byType(Text)),
              )
              .style!
              .color!;
          final fill = [
            for (final box in tester.widgetList<DecoratedBox>(
              find.descendant(
                of: _counter,
                matching: find.byType(DecoratedBox),
              ),
            ))
              if (box.decoration case StyleDecoration(:final color?)) color,
          ].single;
          expect(
            _luminanceRatio(number, fill),
            closeTo(_counterNumberRatios[index], 0.005),
            reason: 'the counter in bundled theme $index',
          );
        }
      },
    );

    testWidgets(
      'color-only meaning: an active count shows the counter number, and '
      'the glyph and name show under high contrast',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_highContrastHost(widget(count: 3)));
        expect(
          find.descendant(of: _counter, matching: find.text('3')),
          findsOneWidget,
        );
        expect(_glyph, findsOneWidget);
        expect(find.bySemanticsLabel(_label), findsOneWidget);
        handle.dispose();
      },
    );

    testWidgets('pointer and drag: a tap, a tap on the counter, and Enter '
        'run the same action', (tester) async {
      var presses = 0;
      await tester.pumpWidget(
        _keyboardHost(widget(count: 3, onPressed: () => presses++)),
      );
      await tester.tap(_frame);
      await tester.tap(_counter, warnIfMissed: false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(presses, 3);
    });

    testWidgets(
      'theme look: the fill differs between the light and dark themes',
      (tester) async {
        Future<Color> fill(StratumThemeData theme) async {
          await tester.pumpWidget(
            _pageHost(widget(style: StratumButtonStyle.shaded), theme: theme),
          );
          await tester.pumpAndSettle();
          return _fills(tester).single;
        }

        final light = await fill(defaultThemeSet.light);
        expect(await fill(defaultThemeSet.dark!), isNot(isSameColorAs(light)));
      },
    );

    testWidgets(
      'custom style: a foreground replaces the rest, the active count, and '
      'the hovered glyph color in every style',
      (tester) async {
        const color = Color(0xFF654321);
        for (final style in _styles) {
          for (final count in [0, 3]) {
            for (final state in [
              FullWidgetState.normal,
              FullWidgetState.hovered,
            ]) {
              await tester.pumpWidget(
                themedHost(
                  widget(
                    style: style,
                    count: count,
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
          }
        }
      },
    );

    testWidgets(
      'custom style: one set field shows and the others keep the theme default',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(
            themedHost(
              widget(
                size: WidgetSize.medium,
                customStyle: const StratumIconButtonCustomStyle(side: 64),
              ),
            ),
          );
          expect(tester.getSize(_frame), const Size.square(64));
          expect(tester.getSize(_glyph), const Size.square(20));
          await tester.pumpWidget(
            themedHost(
              widget(
                size: WidgetSize.medium,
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
