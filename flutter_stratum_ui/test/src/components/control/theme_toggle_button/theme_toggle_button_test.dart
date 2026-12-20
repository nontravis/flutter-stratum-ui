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
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button_frame.dart';
import 'package:flutter_stratum_ui/src/components/control/theme_toggle_button/next_theme_mode.dart';
import 'package:flutter_stratum_ui/src/components/control/theme_toggle_button/theme_toggle_button.dart';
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

/// The side of the box and of the glyph at each of the three drawn steps.
const List<(WidgetSize, double, double)> _steps = [
  (WidgetSize.small, 32, 16),
  (WidgetSize.medium, 40, 20),
  (WidgetSize.large, 48, 24),
];

const Map<ThemeMode, IconData> _glyphOf = {
  ThemeMode.light: PhosphorIconsRegular.sunDim,
  ThemeMode.dark: PhosphorIconsRegular.moon,
  ThemeMode.system: PhosphorIconsRegular.moonSunAuto,
};

const Map<ThemeMode, ThemeMode> _nextOf = {
  ThemeMode.light: ThemeMode.dark,
  ThemeMode.dark: ThemeMode.system,
  ThemeMode.system: ThemeMode.light,
};

const Map<ThemeMode, String> _englishName = {
  ThemeMode.light: 'Light',
  ThemeMode.dark: 'Dark',
  ThemeMode.system: 'System',
};

const Map<ThemeMode, String> _thaiName = {
  ThemeMode.light: 'สว่าง',
  ThemeMode.dark: 'มืด',
  ThemeMode.system: 'ตามระบบ',
};

const _englishLabel = 'Theme';
const _thaiLabel = 'ธีม';

Finder get _subject => find.byType(StratumThemeToggleButton);
Finder get _frame => find.byType(IconButtonFrame);
Finder get _glyph => find.byType(Icon);

Widget _widget({
  ThemeMode mode = ThemeMode.light,
  ValueChanged<ThemeMode>? onChanged,
  bool pressable = true,
  String? semanticLabel,
  String? lightModeLabel,
  String? darkModeLabel,
  String? systemModeLabel,
  String? tooltip,
  WidgetSize? size,
  StratumButtonStyle style = StratumButtonStyle.ghost,
  double? customSize,
  FullWidgetState state = FullWidgetState.normal,
  bool disabled = false,
  ThemeMode? themeMode,
  StratumIconButtonCustomStyle? customStyle,
  StratumIconButtonMetrics? metrics,
}) => StratumThemeToggleButton(
  mode: mode,
  onChanged: pressable ? (onChanged ?? (_) {}) : null,
  semanticLabel: semanticLabel,
  lightModeLabel: lightModeLabel,
  darkModeLabel: darkModeLabel,
  systemModeLabel: systemModeLabel,
  tooltip: tooltip,
  size: size,
  style: style,
  customSize: customSize,
  state: state,
  disabled: disabled,
  themeMode: themeMode,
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

/// [child] under a bare [Localizations] for [locale].
Widget _localeHost(Locale locale, Widget child) => Localizations(
  locale: locale,
  delegates: const [DefaultWidgetsLocalizations.delegate],
  child: child,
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

/// The label and value the button's one node reads.
({String label, String value}) _read(WidgetTester tester) {
  final data = _buttonNodes(tester).single.getSemanticsData();
  return (label: data.label, value: data.value);
}

Finder get _tooltipBubble => find.byType(StratumSimpleTooltip);

/// Every node a screen reader meets that reads a name, a value, or a tooltip.
List<SemanticsData> _readings(WidgetTester tester) => [
  for (final node in _semanticsNodes(tester))
    if (!node.isMergedIntoParent)
      if (node.getSemanticsData() case final data
          when data.label.isNotEmpty ||
              data.value.isNotEmpty ||
              data.tooltip.isNotEmpty)
        data,
];

void main() {
  group('nextThemeMode', () {
    for (final MapEntry(key: mode, value: next) in _nextOf.entries) {
      test('${mode.name} is followed by ${next.name}', () {
        expect(nextThemeMode(mode), next);
      });
    }
  });

  group('StratumThemeToggleButton', () {
    for (final MapEntry(key: mode, value: glyph) in _glyphOf.entries) {
      testWidgets('the ${mode.name} mode draws its own glyph and no other', (
        tester,
      ) async {
        await tester.pumpWidget(themedHost(_widget(mode: mode)));
        expect(tester.widget<Icon>(_glyph).icon, glyph);
        expect(_glyph, findsOneWidget);
      });

      testWidgets('a tap calls onChanged once with the mode after ${mode.name} '
          'and the glyph stays until the caller rebuilds', (tester) async {
        final received = <ThemeMode>[];
        await tester.pumpWidget(
          themedHost(_widget(mode: mode, onChanged: received.add)),
        );
        await tester.tap(_frame);
        await tester.pumpAndSettle();
        expect(received, [_nextOf[mode]]);
        expect(tester.widget<Icon>(_glyph).icon, glyph);
        expect(_glyph, findsOneWidget);
      });

      for (final (name, key) in [
        ('Enter', LogicalKeyboardKey.enter),
        ('Space', LogicalKeyboardKey.space),
      ]) {
        testWidgets('$name on the focused ${mode.name} button calls onChanged '
            'once with the next mode', (tester) async {
          final received = <ThemeMode>[];
          await tester.pumpWidget(
            _keyboardHost(_widget(mode: mode, onChanged: received.add)),
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          await tester.sendKeyEvent(key);
          await tester.pumpAndSettle();
          expect(received, [_nextOf[mode]]);
          expect(tester.widget<Icon>(_glyph).icon, glyph);
        });
      }
    }

    testWidgets('a caller rebuild to the next mode keeps keyboard focus and '
        'reads the new value', (tester) async {
      final handle = tester.ensureSemantics();
      ThemeMode? received;
      await tester.pumpWidget(
        _keyboardHost(_widget(onChanged: (next) => received = next)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus;
      expect(_read(tester).value, 'Light');
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pump();
      expect(received, ThemeMode.dark);
      await tester.pumpWidget(_keyboardHost(_widget(mode: received!)));
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, same(focused));
      expect(focused?.hasPrimaryFocus, isTrue);
      expect(_read(tester).value, 'Dark');
      expect(tester.widget<Icon>(_glyph).icon, PhosphorIconsRegular.moon);
      handle.dispose();
    });

    for (final (locale, label, names) in [
      (const Locale('en'), _englishLabel, _englishName),
      (const Locale('th'), _thaiLabel, _thaiName),
    ]) {
      for (final mode in ThemeMode.values) {
        testWidgets(
          'under ${locale.languageCode} the ${mode.name} mode reads the '
          'built-in label with its built-in name as value',
          (tester) async {
            final handle = tester.ensureSemantics();
            await tester.pumpWidget(
              themedHost(_localeHost(locale, _widget(mode: mode))),
            );
            expect(
              tester.getSemantics(find.bySemanticsLabel(label)),
              matchesSemantics(
                label: label,
                value: names[mode],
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
      }
    }

    for (final mode in ThemeMode.values) {
      testWidgets('a semanticLabel replaces the label and keeps the '
          '${mode.name} value', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(_widget(mode: mode, semanticLabel: 'App colors')),
        );
        expect(_read(tester), (label: 'App colors', value: _englishName[mode]));
        handle.dispose();
      });

      for (final (prop, target) in [
        ('lightModeLabel', ThemeMode.light),
        ('darkModeLabel', ThemeMode.dark),
        ('systemModeLabel', ThemeMode.system),
      ]) {
        testWidgets('$prop swaps in for the ${target.name} name alone, and '
            '${mode.name} reads '
            '${mode == target ? 'it' : 'its built-in name'}', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(
            themedHost(
              _widget(
                mode: mode,
                lightModeLabel: prop == 'lightModeLabel' ? 'Day' : null,
                darkModeLabel: prop == 'darkModeLabel' ? 'Night' : null,
                systemModeLabel: prop == 'systemModeLabel' ? 'Auto' : null,
              ),
            ),
          );
          final override = switch (target) {
            ThemeMode.light => 'Day',
            ThemeMode.dark => 'Night',
            ThemeMode.system => 'Auto',
          };
          expect(_read(tester), (
            label: _englishLabel,
            value: mode == target ? override : _englishName[mode],
          ));
          handle.dispose();
        });
      }
    }

    testWidgets('a caller mode name reads in place of the Thai name too', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _localeHost(
            const Locale('th'),
            _widget(mode: ThemeMode.dark, darkModeLabel: 'Night'),
          ),
        ),
      );
      expect(_read(tester), (label: _thaiLabel, value: 'Night'));
      handle.dispose();
    });

    for (final prop in [
      'semanticLabel',
      'lightModeLabel',
      'darkModeLabel',
      'systemModeLabel',
    ]) {
      test('an empty $prop asserts in debug builds', () {
        expect(
          () => _widget(
            semanticLabel: prop == 'semanticLabel' ? '' : null,
            lightModeLabel: prop == 'lightModeLabel' ? '' : null,
            darkModeLabel: prop == 'darkModeLabel' ? '' : null,
            systemModeLabel: prop == 'systemModeLabel' ? '' : null,
          ),
          throwsAssertionNaming('StratumThemeToggleButton.$prop'),
        );
      });
    }

    for (final (size, side, glyphSide) in _steps) {
      testWidgets('the ${size.name} size draws a $side px box and a '
          '$glyphSide px glyph', (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          await tester.pumpWidget(themedHost(_widget(size: size)));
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
          await tester.pumpWidget(themedHost(_widget(size: size)));
          expect(tester.getSize(_frame), Size.square(side));
        });
      });
    }

    testWidgets("the tiny and extra tiny sizes keep the small step's radius "
        'and padding', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(themedHost(_widget(size: WidgetSize.small)));
        final small = tester
            .widget<ContainerLayout>(
              find.descendant(
                of: _frame,
                matching: find.byType(ContainerLayout),
              ),
            )
            .style!;
        for (final size in [WidgetSize.tiny, WidgetSize.extraTiny]) {
          await tester.pumpWidget(themedHost(_widget(size: size)));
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
          await tester.pumpWidget(themedHost(_widget(), theme: themed));
          expect(tester.getSize(_frame), Size.square(side), reason: size.name);
        }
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

    testWidgets('metrics set the side and glyph over the step', (tester) async {
      await _withTargetPlatform(TargetPlatform.macOS, () async {
        await tester.pumpWidget(
          themedHost(
            _widget(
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
        expect(
          _glyphColor(tester),
          isSameColorAs(fakeTheme.color.icon.defaults.secondary),
        );
      });
    }

    testWidgets('an unset style draws the ghost look', (tester) async {
      await tester.pumpWidget(themedHost(_widget()));
      await tester.pumpAndSettle();
      expect(_fills(tester), isEmpty);
      expect(_borderColor(tester), isNull);
    });

    for (final style in _undrawnStyles) {
      test('the ${style.name} style asserts in debug builds', () {
        expect(
          () => _widget(style: style),
          throwsAssertionNaming('StratumThemeToggleButton.style'),
        );
      });
    }

    for (final style in _styles) {
      for (final direction in TextDirection.values) {
        final expected = style == StratumButtonStyle.ghost
            ? 'no space'
            : 'one 8 px space at the start';
        testWidgets('${style.name} draws $expected under ${direction.name} '
            'text', (tester) async {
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
            expect(spaces, findsOneWidget);
            final space = tester.getRect(spaces);
            expect(space.width, 8);
            if (direction == TextDirection.ltr) {
              expect(space.right, frame.left);
            } else {
              expect(space.left, frame.right);
            }
          });
        });
      }

      for (final forced in [false, true]) {
        testWidgets(
          '${style.name} draws the active glyph, hover fill, and bevel '
          'under ${forced ? 'a forced state' : 'a pointer'}',
          (tester) async {
            final tiers = _tiers(style, fakeTheme);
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

      testWidgets('${style.name} draws the active glyph and press fill with '
          'no bevel when pressed', (tester) async {
        final tiers = _tiers(style, fakeTheme);
        await tester.pumpWidget(
          themedHost(_widget(style: style, state: FullWidgetState.pressed)),
        );
        await tester.pumpAndSettle();
        expect(_fills(tester), [isSameColorAs(tiers.pressFill)]);
        expect(
          _glyphColor(tester),
          isSameColorAs(fakeTheme.color.icon.defaults.primary),
        );
        expect(_bevel(tester), isEmpty);
      });
    }

    testWidgets('a disabled button dims to the theme opacity and calls '
        'nothing', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        themedHost(_widget(disabled: true, onChanged: (_) => calls++)),
      );
      await tester.pumpAndSettle();
      await tester.tap(_subject, warnIfMissed: false);
      expect(calls, 0);
      final dimming = find
          .descendant(of: _subject, matching: find.byType(AnimatedOpacity))
          .first;
      expect(
        tester.widget<AnimatedOpacity>(dimming).opacity,
        fakeTheme.opacity.disabled,
      );
    });

    testWidgets('Escape on the focused button calls nothing', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        _keyboardHost(_widget(onChanged: (_) => calls++)),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(calls, 0);
    });

    testWidgets('one button node reads the label and value, and the glyph '
        'adds no node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget()));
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

    testWidgets('a null onChanged leaves the idle look under a pointer, takes '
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
      expect(
        _glyphColor(tester),
        isSameColorAs(fakeTheme.color.icon.defaults.secondary),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final data = tester
          .getSemantics(find.bySemanticsLabel(_englishLabel))
          .getSemanticsData();
      expect(data.hasAction(SemanticsAction.focus), isFalse);
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      handle.dispose();
    });

    testWidgets('a forced theme mode draws the fill and glyph of that theme '
        'over the ambient one', (tester) async {
      final dark = defaultThemeSet.dark!;
      await tester.pumpWidget(
        StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: _widget(
                style: StratumButtonStyle.outline,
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
        isSameColorAs(dark.color.icon.defaults.secondary),
      );
    });
  });

  group('StratumThemeToggleButton tooltip', () {
    setUp(() {
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      addTearDown(
        () => FocusManager.instance.highlightStrategy =
            FocusHighlightStrategy.automatic,
      );
    });

    for (final (semanticLabel, name) in <(String?, String)>[
      (null, _englishLabel),
      ('App colors', 'App colors'),
    ]) {
      for (final mode in ThemeMode.values) {
        testWidgets(
          'screen reader: a pointer rest in the ${mode.name} mode shows '
          '${semanticLabel == null ? 'the built-in name' : 'the name set'} '
          'as the tooltip, never the mode, and reads the name then the mode '
          'once',
          (tester) async {
            final handle = tester.ensureSemantics();
            await tester.pumpWidget(
              themedHost(_widget(mode: mode, semanticLabel: semanticLabel)),
            );

            await restOnTooltip(tester, _hover);

            expect(tester.takeException(), isNull);
            expect(_tooltipBubble, findsOneWidget);
            expect(tooltipBubbleText(name), findsOneWidget);
            expect(tooltipBubbleText(_englishName[mode]!), findsNothing);
            expect(_buttonNodes(tester), hasLength(1));
            final readings = _readings(tester);
            expect(readings, hasLength(1));
            expect(readings.single.label, name);
            expect(readings.single.value, _englishName[mode]);
            expect(readings.single.tooltip, '');
            handle.dispose();
          },
        );
      }
    }

    testWidgets('screen reader: the built-in name shows in the Thai tooltip '
        'and the mode stays the value', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(_localeHost(const Locale('th'), _widget())),
      );

      await restOnTooltip(tester, _hover);

      expect(tooltipBubbleText(_thaiLabel), findsOneWidget);
      expect(tooltipBubbleText(_thaiName[ThemeMode.light]!), findsNothing);
      expect(_read(tester), (
        label: _thaiLabel,
        value: _thaiName[ThemeMode.light],
      ));
      handle.dispose();
    });

    testWidgets('screen reader: a set tooltip text replaces the name in the '
        'bubble and reads after the name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _widget(mode: ThemeMode.dark, tooltip: 'Switch the app colors'),
        ),
      );

      await restOnTooltip(tester, _hover);

      expect(_tooltipBubble, findsOneWidget);
      expect(tooltipBubbleText('Switch the app colors'), findsOneWidget);
      expect(tooltipBubbleText(_englishLabel), findsNothing);
      expect(_buttonNodes(tester), hasLength(1));
      final readings = _readings(tester);
      expect(readings, hasLength(1));
      expect(readings.single.label, _englishLabel);
      expect(readings.single.value, 'Dark');
      expect(readings.single.tooltip, 'Switch the app colors');
      handle.dispose();
    });

    testWidgets('screen reader: an empty tooltip text shows no tooltip and '
        'the name and mode still read once', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(tooltip: '')));

      await restOnTooltip(tester, _hover);

      expect(_tooltipBubble, findsNothing);
      expect(_read(tester), (label: _englishLabel, value: 'Light'));
      expect(_readings(tester), hasLength(1));
      handle.dispose();
    });

    testWidgets('keyboard and focus: the first Escape closes only the '
        'tooltip, the next reaches the surface, and focus stays on the '
        'button', (tester) async {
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
            ?.findAncestorWidgetOfExactType<StratumThemeToggleButton>(),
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

  group('StratumThemeToggleButton accessibility gate', () {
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

    for (final mode in ThemeMode.values) {
      testWidgets(
        'contrast and labels: with the ${mode.name} mode text contrast and '
        'labeled tap targets pass',
        (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_pageHost(_widget(mode: mode)));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          handle.dispose();
        },
      );
    }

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
      Future<void> pumpMode(WidgetTester tester, ThemeMode mode) =>
          tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(disableAnimations: app),
              child: themedHost(_widget(mode: mode)),
            ),
          );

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
          final hovered = _tiers(StratumButtonStyle.outline, fakeTheme);
          final idle = fakeTheme.color.background.control.input;
          expect(_fills(tester), [
            isSameColorAs(reduced ? hovered.hoverFill : idle),
          ]);
        },
      );

      testWidgets(
        'reduced motion: with $source reduced motion one frame after the mode '
        'changes the old glyph '
        "${reduced ? 'is gone' : 'is still fading out'}",
        (tester) async {
          if (platform) {
            tester.platformDispatcher.accessibilityFeaturesTestValue =
                const FakeAccessibilityFeatures(reduceMotion: true);
            addTearDown(
              tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
            );
          }
          await pumpMode(tester, ThemeMode.light);
          await pumpMode(tester, ThemeMode.dark);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 1));
          expect(_glyph, reduced ? findsOneWidget : findsNWidgets(2));
          await tester.pumpAndSettle();
          expect(_glyph, findsOneWidget);
          expect(tester.widget<Icon>(_glyph).icon, PhosphorIconsRegular.moon);
        },
      );
    }

    testWidgets(
      'text scale: the glyph and box keep their rects at twice the text size',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          Future<(Rect, Rect)> rects(TextScaler scaler) async {
            await tester.pumpWidget(
              MediaQuery(
                data: MediaQueryData(textScaler: scaler),
                child: themedHost(_widget()),
              ),
            );
            return (tester.getRect(_frame), tester.getRect(_glyph));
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
      'keeps the box and glyph in their rects with no clipping or overflow',
      (tester) async {
        await _withTargetPlatform(TargetPlatform.macOS, () async {
          Future<(Rect, Rect)> rects(TextScaler scaler) async {
            await tester.pumpWidget(
              MediaQuery(
                data: MediaQueryData(textScaler: scaler),
                child: themedHost(_widget(customSize: 44)),
              ),
            );
            return (tester.getRect(_frame), tester.getRect(_glyph));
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

    for (final mode in ThemeMode.values) {
      testWidgets('screen reader: the ${mode.name} mode reads one enabled '
          'button node with the label and the mode name as value', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_widget(mode: mode)));
        expect(
          tester.getSemantics(find.bySemanticsLabel(_englishLabel)),
          matchesSemantics(
            label: _englishLabel,
            value: _englishName[mode],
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
    }

    testWidgets('screen reader: the disabled button reads disabled', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_widget(disabled: true)));
      expect(
        tester.getSemantics(find.bySemanticsLabel(_englishLabel)),
        matchesSemantics(
          label: _englishLabel,
          value: 'Light',
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
      handle.dispose();
    });

    testWidgets(
      'contrast in every theme: the glyph meets 3:1 on its fill at rest, '
      'hovered, and pressed in every bundled theme, and customStyle.foreground '
      'replaces the rest and hovered glyph color',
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
              await tester.pumpWidget(
                _pageHost(
                  _widget(style: style, state: state),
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
                reason: '${style.name} ${state.name} in ${theme.runtimeType}',
              );
            }
          }
        }
        handle.dispose();
      },
    );

    testWidgets(
      'color-only meaning: each mode shows its own glyph shape, under high '
      'contrast too',
      (tester) async {
        final handle = tester.ensureSemantics();
        final shapes = <IconData>{};
        for (final mode in ThemeMode.values) {
          await tester.pumpWidget(_highContrastHost(_widget(mode: mode)));
          await tester.pumpAndSettle();
          shapes.add(tester.widget<Icon>(_glyph).icon!);
          expect(find.bySemanticsLabel(_englishLabel), findsOneWidget);
        }
        expect(shapes, hasLength(3));
        handle.dispose();
      },
    );

    testWidgets('pointer and drag: a tap and Enter run the same action', (
      tester,
    ) async {
      final received = <ThemeMode>[];
      await tester.pumpWidget(_keyboardHost(_widget(onChanged: received.add)));
      await tester.tap(_frame);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(received, [ThemeMode.dark, ThemeMode.dark]);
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
      'color in every style and mode',
      (tester) async {
        const color = Color(0xFF654321);
        for (final style in _styles) {
          for (final mode in ThemeMode.values) {
            for (final state in [
              FullWidgetState.normal,
              FullWidgetState.hovered,
            ]) {
              await tester.pumpWidget(
                themedHost(
                  _widget(
                    style: style,
                    mode: mode,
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
              _widget(
                size: WidgetSize.medium,
                customStyle: const StratumIconButtonCustomStyle(side: 64),
              ),
            ),
          );
          expect(tester.getSize(_frame), const Size.square(64));
          expect(tester.getSize(_glyph), const Size.square(20));
          await tester.pumpWidget(
            themedHost(
              _widget(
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
