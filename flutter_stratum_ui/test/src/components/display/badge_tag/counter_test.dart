import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/badge/stratum_badge_color.dart';
import 'package:flutter_stratum_ui/src/components/common/model/chip_style/stratum_chip_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/counter/stratum_counter_variant.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/counter.dart';
import 'package:flutter_stratum_ui/src/themes/config/by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _accessible = Color(0xFF102030);

Finder get _subject => find.byType(StratumCounter);
Finder get _box =>
    find.descendant(of: _subject, matching: find.byType(ContainerLayout));

/// The 19 hues: every [StratumBadgeColor] but black and white.
final Iterable<StratumBadgeColor> _hues = StratumBadgeColor.values.where(
  (color) => color.hue != null,
);

StratumThemeData get _light => defaultThemeSet.light;
StratumColorTokens get _tokens => _light.color;

/// The light theme with the space tokens in [tokens] set to one value each.
StratumThemeData _spaced(Map<String, double> tokens) => _light.copyWith(
  space: {
    ..._light.space,
    for (final MapEntry(:key, :value) in tokens.entries)
      key: StratumByWindowSize.all(StratumDimension.fixed(value)),
  },
);

Widget _counter({
  int count = 3,
  int max = 99,
  StratumCounterVariant variant = StratumCounterVariant.filled,
  StratumBadgeColor color = StratumBadgeColor.brand,
  WidgetSize? size,
  double? customWidth,
  double? customHeight,
  String? semanticsLabel,
  StratumChipStyle? customStyle,
  StratumCounterMetrics? metrics,
  ThemeMode? themeMode,
}) => StratumCounter(
  count: count,
  max: max,
  variant: variant,
  color: color,
  size: size,
  customWidth: customWidth,
  customHeight: customHeight,
  semanticsLabel: semanticsLabel,
  customStyle: customStyle,
  metrics: metrics,
  themeMode: themeMode,
);

/// [child] on the page background of [theme], else the light theme: text
/// contrast reads against the surface an app paints behind the counter.
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? _light;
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
  theme: _light,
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

Widget _scaled(Widget child, {double scale = 2}) => MediaQuery(
  data: MediaQueryData(textScaler: TextScaler.linear(scale)),
  child: _pageHost(child),
);

Iterable<StratumThemeData> get _bundledThemes => [
  defaultThemeSet.light,
  defaultThemeSet.dark,
  defaultThemeSet.highContrastLight,
  defaultThemeSet.highContrastDark,
].nonNulls;

TextStyle _textStyle(WidgetTester tester, String shown) =>
    tester.widget<Text>(find.text(shown)).style!;

/// The font size the theme gives the text style [style].
Future<double?> _fontSizeOf(WidgetTester tester, StratumTextStyle style) async {
  double? resolved;
  await tester.pumpWidget(
    _pageHost(
      Builder(
        builder: (context) {
          resolved = style.build(context).fontSize;
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return resolved;
}

/// Matches a list of painted colors that holds [color].
Matcher _has(Color color) => anyElement(isSameColorAs(color));

/// The visible colors the counter paints with [method], in paint order.
List<Color> _painted(WidgetTester tester, Symbol method) {
  final colors = <Color>[];
  expect(
    tester.renderObject(_subject),
    paints..everything((called, arguments) {
      if (called == method) {
        colors.addAll(arguments.whereType<Paint>().map((paint) => paint.color));
      }
      return true;
    }),
  );
  return colors.where((color) => color.a > 0).toList();
}

List<Color> _fills(WidgetTester tester) => _painted(tester, #drawRRect);

List<Color> _borders(WidgetTester tester) => _painted(tester, #drawDRRect);

void main() {
  group('StratumCounter accessibility gate', () {
    testWidgets('contrast and labels: the passing looks keep text contrast', (
      tester,
    ) async {
      await tester.pumpWidget(
        _pageHost(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _counter(color: StratumBadgeColor.indigo),
              for (final color in [
                StratumBadgeColor.black,
                StratumBadgeColor.white,
              ]) ...[
                _counter(color: color),
                _counter(variant: StratumCounterVariant.outline, color: color),
                _counter(variant: StratumCounterVariant.subtle, color: color),
              ],
            ],
          ),
        ),
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });

    for (final variant in [
      StratumCounterVariant.outline,
      StratumCounterVariant.subtle,
    ]) {
      testWidgets('contrast and labels: exception, customStyle.labelColor '
          'replaces the gray ${variant.name} text and then passes', (
        tester,
      ) async {
        Widget host({StratumChipStyle? style}) => _pageHost(
          _counter(
            variant: variant,
            color: StratumBadgeColor.gray,
            customStyle: style,
          ),
        );
        await tester.pumpWidget(host());
        expect(
          _textStyle(tester, '3').color,
          isSameColorAs(_tokens.text.defaults.secondary),
        );
        await tester.pumpWidget(
          host(style: const StratumChipStyle(labelColor: _accessible)),
        );
        await tester.pumpAndSettle();
        expect(_textStyle(tester, '3').color, isSameColorAs(_accessible));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      });
    }

    testWidgets('contrast and labels: exception, customStyle.labelColor '
        'replaces the filled on-color text and then passes', (tester) async {
      Widget host({StratumChipStyle? style}) =>
          _pageHost(_counter(color: StratumBadgeColor.red, customStyle: style));
      await tester.pumpWidget(host());
      expect(
        _textStyle(tester, '3').color,
        isSameColorAs(_tokens.text.defaults.primaryOnColor),
      );
      await tester.pumpWidget(
        host(style: const StratumChipStyle(labelColor: _accessible)),
      );
      await tester.pumpAndSettle();
      expect(_textStyle(tester, '3').color, isSameColorAs(_accessible));
    });

    testWidgets('keyboard and focus: n/a, a counter only shows a number, so '
        'Tab never lands on it', (tester) async {
      await tester.pumpWidget(_keyboardHost(_counter()));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(FocusManager.instance.primaryFocus, isA<FocusScopeNode>());
    });

    testWidgets('reduced motion: n/a, nothing moves, so no animation runs '
        'with or without it', (tester) async {
      for (final disableAnimations in [false, true]) {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: disableAnimations),
            child: themedHost(_counter(), theme: _light),
          ),
        );
        expect(tester.hasRunningAnimations, isFalse);
        expect(tester.binding.transientCallbackCount, 0);
      }
    });

    testWidgets('text scale: at twice the text size the shown text widens '
        'the box with no overflow, from one digit to a pill', (tester) async {
      for (final (count, shown) in [(7, '7'), (77, '77'), (123, '99+')]) {
        await tester.pumpWidget(_pageHost(_counter(count: count)));
        final unscaled = tester.getSize(_box).width;
        await tester.pumpWidget(_scaled(_counter(count: count)));
        expect(tester.takeException(), isNull, reason: '$count');
        final scaled = tester.getSize(_box);
        expect(scaled.width, greaterThan(unscaled), reason: '$count');
        expect(
          tester.getSize(find.text(shown)).width,
          lessThanOrEqualTo(scaled.width),
          reason: '$count',
        );
      }
    });

    testWidgets('text scale: at twice the text size a one or two digit '
        'counter stays a circle with the digits inside it', (tester) async {
      for (final (count, shown) in [(7, '7'), (77, '77')]) {
        await tester.pumpWidget(_scaled(_counter(count: count)));
        final box = tester.getSize(_box);

        expect(box.width, box.height, reason: '$count');
        expect(
          tester.getSize(find.text(shown)).width,
          lessThan(box.width),
          reason: '$count',
        );
      }
    });

    testWidgets('target size: n/a, a counter takes no tap, so it has no '
        'target', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_counter(), theme: _light));
      final data = tester
          .getSemantics(find.bySemanticsLabel('3'))
          .getSemanticsData();
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      expect(data.hasAction(SemanticsAction.focus), isFalse);
      handle.dispose();
    });

    testWidgets('screen reader: reads the shown text, and a semanticsLabel '
        'replaces it', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themedHost(_counter(count: 120), theme: _light));
      expect(find.bySemanticsLabel('99+'), findsOneWidget);

      await tester.pumpWidget(
        themedHost(
          _counter(count: 3, semanticsLabel: '3 unread messages'),
          theme: _light,
        ),
      );
      expect(find.bySemanticsLabel('3 unread messages'), findsOneWidget);
      expect(find.bySemanticsLabel('3'), findsNothing);
      handle.dispose();
    });

    testWidgets('contrast in every theme: the passing looks keep text '
        'contrast and the exceptions take the escape hatch in each bundled '
        'theme', (tester) async {
      for (final theme in _bundledThemes) {
        await tester.pumpWidget(
          _pageHost(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _counter(color: StratumBadgeColor.indigo),
                for (final color in [
                  StratumBadgeColor.black,
                  StratumBadgeColor.white,
                ]) ...[
                  _counter(color: color),
                  _counter(
                    variant: StratumCounterVariant.outline,
                    color: color,
                  ),
                ],
              ],
            ),
            theme: theme,
          ),
        );
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        for (final variant in [
          StratumCounterVariant.outline,
          StratumCounterVariant.subtle,
        ]) {
          await tester.pumpWidget(
            _pageHost(
              _counter(
                variant: variant,
                color: StratumBadgeColor.gray,
                customStyle: const StratumChipStyle(labelColor: _accessible),
              ),
              theme: theme,
            ),
          );
          await tester.pumpAndSettle();
          expect(_textStyle(tester, '3').color, isSameColorAs(_accessible));
        }
      }
    });

    testWidgets('color-only meaning: the digits show under high contrast', (
      tester,
    ) async {
      await tester.pumpWidget(
        _highContrastHost(
          _counter(variant: StratumCounterVariant.outline, count: 12),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('12'), findsOneWidget);
    });

    testWidgets('pointer and drag: n/a, a counter has no gesture, so a tap '
        'and a drag change nothing', (tester) async {
      await tester.pumpWidget(themedHost(_counter(), theme: _light));
      expect(
        find.descendant(of: _subject, matching: find.byType(Interaction)),
        findsNothing,
      );
      await tester.tap(_subject);
      await tester.drag(_subject, const Offset(40, 0));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('theme look: the fill follows the theme', (tester) async {
      await tester.pumpWidget(_pageHost(_counter(), theme: _light));
      final light = _fills(tester).first;
      await tester.pumpWidget(
        _pageHost(_counter(), theme: defaultThemeSet.dark),
      );
      await tester.pumpAndSettle();
      expect(_fills(tester).first, isNot(isSameColorAs(light)));
    });

    testWidgets('custom style: a box fill shows and the label keeps the theme '
        'default', (tester) async {
      const magenta = Color(0xFFFF00FF);
      await tester.pumpWidget(_pageHost(_counter()));
      final themedLabel = _textStyle(tester, '3').color!;
      await tester.pumpWidget(
        _pageHost(
          _counter(
            customStyle: const StratumChipStyle(
              box: WidgetStyle(backgroundColor: magenta),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_fills(tester), _has(magenta));
      expect(_textStyle(tester, '3').color, isSameColorAs(themedLabel));
    });
  });

  group('StratumCounter', () {
    testWidgets('a count above max shows max plus a plus sign, else the '
        'count', (tester) async {
      Future<void> show(int count, {int max = 99}) =>
          tester.pumpWidget(_pageHost(_counter(count: count, max: max)));

      await show(100);
      expect(find.text('99+'), findsOneWidget);
      await show(99);
      expect(find.text('99'), findsOneWidget);
      await show(5, max: 9);
      expect(find.text('5'), findsOneWidget);
      await show(10, max: 9);
      expect(find.text('9+'), findsOneWidget);
    });

    testWidgets('a negative count shows as given and max 0 asserts', (
      tester,
    ) async {
      await tester.pumpWidget(_pageHost(_counter(count: -3)));
      expect(find.text('-3'), findsOneWidget);
      expect(() => _counter(max: 0), throwsAssertionError);
      expect(() => _counter(semanticsLabel: ''), throwsAssertionError);
    });

    testWidgets('one shown character is a circle, two take no side padding, '
        'and three make a pill', (tester) async {
      for (final size in [
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
      ]) {
        final height = StratumCounterMetrics.of(size).height;
        await tester.pumpWidget(_pageHost(_counter(count: 7, size: size)));
        final circle = tester.getSize(_box);
        expect(circle.width, height, reason: size.name);
        expect(circle.height, height, reason: size.name);

        await tester.pumpWidget(_pageHost(_counter(count: 77, size: size)));
        final two = tester.widget<ContainerLayout>(_box).style!;
        expect(two.padding, isNull, reason: size.name);
        expect(two.minWidth, height, reason: size.name);

        await tester.pumpWidget(_pageHost(_counter(count: 777, size: size)));
        final pill = tester.getSize(_box);
        expect(pill.width, greaterThan(pill.height), reason: size.name);
        expect(pill.height, height, reason: size.name);
        expect(
          tester.widget<ContainerLayout>(_box).style!.padding,
          isNotNull,
          reason: size.name,
        );
      }
    });

    testWidgets('each size reads its font size', (tester) async {
      for (final size in [
        WidgetSize.small,
        WidgetSize.medium,
        WidgetSize.large,
      ]) {
        final named = size == WidgetSize.large
            ? StratumTextStyle.body.s14
            : StratumTextStyle.body.s12;
        for (final variant in StratumCounterVariant.values) {
          await tester.pumpWidget(
            _pageHost(_counter(variant: variant, size: size)),
          );
          final style = _textStyle(tester, '3');
          expect(
            style.fontSize,
            await _fontSizeOf(tester, named),
            reason: size.name,
          );
        }
      }
    });

    for (final (name, theme) in [
      ('light', defaultThemeSet.light),
      ('dark', defaultThemeSet.dark!),
    ]) {
      testWidgets('black maps to the inverse and contrast tokens in the '
          '$name theme', (tester) async {
        final tokens = theme.color;
        Future<void> look(StratumCounterVariant variant) => tester.pumpWidget(
          _pageHost(
            _counter(variant: variant, color: StratumBadgeColor.black),
            theme: theme,
          ),
        );

        await look(StratumCounterVariant.filled);
        expect(_fills(tester), _has(tokens.background.defaults.normalInverse));
        expect(
          _textStyle(tester, '3').color,
          isSameColorAs(tokens.text.defaults.primaryInverse),
        );

        await look(StratumCounterVariant.outline);
        expect(_fills(tester), _has(tokens.background.control.input));
        expect(_borders(tester), _has(tokens.border.defaults.contrast));
        expect(
          _textStyle(tester, '3').color,
          isSameColorAs(tokens.text.defaults.primary),
        );

        await look(StratumCounterVariant.subtle);
        expect(_fills(tester), _has(tokens.button.shaded.normal));
        expect(_borders(tester), _has(tokens.border.control.shaded));
        expect(
          _textStyle(tester, '3').color,
          isSameColorAs(tokens.text.defaults.primary),
        );
      });

      testWidgets('white maps to the normal default tokens when filled and the '
          'on-color tokens otherwise in the $name theme', (tester) async {
        final tokens = theme.color;
        Future<void> look(StratumCounterVariant variant) => tester.pumpWidget(
          _pageHost(
            _counter(variant: variant, color: StratumBadgeColor.white),
            theme: theme,
          ),
        );

        await look(StratumCounterVariant.filled);
        expect(_fills(tester), _has(tokens.background.defaults.normal));
        expect(
          _textStyle(tester, '3').color,
          isSameColorAs(tokens.text.defaults.primary),
        );

        await look(StratumCounterVariant.outline);
        expect(_fills(tester), isEmpty);
        expect(_borders(tester), _has(tokens.border.defaults.onColor));
        expect(
          _textStyle(tester, '3').color,
          isSameColorAs(tokens.text.defaults.primaryOnColor),
        );

        await look(StratumCounterVariant.subtle);
        expect(_fills(tester), _has(tokens.background.subtle.white));
        expect(_borders(tester), _has(tokens.border.control.shadedOnColor));
        expect(
          _textStyle(tester, '3').color,
          isSameColorAs(tokens.text.defaults.primaryOnColor),
        );
      });
    }

    test(
      'the inherited color holds the hue, and black and white hold none',
      () {
        for (final color in StratumBadgeColor.values) {
          expect(
            StratumCounter(count: 3, color: color).color,
            color.hue,
            reason: color.name,
          );
        }
        expect(
          const StratumCounter(count: 3, color: StratumBadgeColor.red).color,
          ColorEnum.red,
        );
        expect(
          const StratumCounter(count: 3, color: StratumBadgeColor.black).color,
          isNull,
        );
        expect(
          const StratumCounter(count: 3, color: StratumBadgeColor.white).color,
          isNull,
        );
      },
    );

    testWidgets('a filled indigo counter shows no text shadow, a filled brand '
        'counter shows it, and an outline counter shows none', (tester) async {
      Future<void> look(
        StratumCounterVariant variant,
        StratumBadgeColor color,
      ) => tester.pumpWidget(
        _pageHost(_counter(variant: variant, color: color)),
      );

      await look(StratumCounterVariant.filled, StratumBadgeColor.indigo);
      expect(_textStyle(tester, '3').shadows ?? const [], isEmpty);
      await look(StratumCounterVariant.filled, StratumBadgeColor.brand);
      expect(_textStyle(tester, '3').shadows, _light.shadow.text);
      await look(StratumCounterVariant.outline, StratumBadgeColor.brand);
      expect(_textStyle(tester, '3').shadows ?? const [], isEmpty);
    });

    testWidgets('a custom box fill is the fill the text shadow is judged '
        'against', (tester) async {
      const black = Color(0xFF000000);
      const white = Color(0xFFFFFFFF);
      Future<void> look(StratumBadgeColor color, Color fill) =>
          tester.pumpWidget(
            _pageHost(
              _counter(
                color: color,
                customStyle: StratumChipStyle(
                  box: WidgetStyle(backgroundColor: fill),
                ),
              ),
            ),
          );

      await look(StratumBadgeColor.brand, black);
      expect(_textStyle(tester, '3').shadows ?? const [], isEmpty);
      await look(StratumBadgeColor.indigo, white);
      expect(_textStyle(tester, '3').shadows, _light.shadow.text);
    });

    group('hue tokens', () {
      // Read by key from the parsed theme, not through the token classes the
      // component reads, so a swapped arm fails.
      Color token(String key) => defaultThemeConfig.color.light[key]!;
      String tokenName(StratumBadgeColor hue) => switch (hue) {
        StratumBadgeColor.red => 'negative',
        StratumBadgeColor.green => 'positive',
        StratumBadgeColor.amber => 'warning',
        _ => hue.name,
      };
      Color hueText(StratumBadgeColor hue) => token(
        hue == StratumBadgeColor.gray
            ? 'text.default.secondary'
            : 'text.color.${tokenName(hue)}',
      );

      testWidgets('a filled counter paints each hue fill and on-color text', (
        tester,
      ) async {
        for (final hue in _hues) {
          await tester.pumpWidget(_pageHost(_counter(color: hue)));
          expect(
            _fills(tester),
            _has(token('background.color.${tokenName(hue)}')),
            reason: hue.name,
          );
          expect(
            _textStyle(tester, '3').color,
            isSameColorAs(token('text.default.primary-on-color')),
            reason: hue.name,
          );
        }
      });

      testWidgets('a subtle counter paints each hue tint and text', (
        tester,
      ) async {
        for (final hue in _hues) {
          await tester.pumpWidget(
            _pageHost(
              _counter(variant: StratumCounterVariant.subtle, color: hue),
            ),
          );
          expect(
            _fills(tester),
            _has(token('background.subtle.${tokenName(hue)}')),
            reason: hue.name,
          );
          expect(
            _textStyle(tester, '3').color,
            isSameColorAs(hueText(hue)),
            reason: hue.name,
          );
        }
      });

      testWidgets('an outline counter paints each hue border and text', (
        tester,
      ) async {
        for (final hue in _hues) {
          await tester.pumpWidget(
            _pageHost(
              _counter(variant: StratumCounterVariant.outline, color: hue),
            ),
          );
          expect(
            _borders(tester),
            _has(token('border.subtle.${tokenName(hue)}')),
            reason: hue.name,
          );
          expect(
            _textStyle(tester, '3').color,
            isSameColorAs(hueText(hue)),
            reason: hue.name,
          );
        }
      });
    });

    testWidgets("custom size sets the chip height and takes the lower step's "
        'parts', (tester) async {
      final smallest = StratumCounterMetrics.of(WidgetSize.small).height;
      for (final (custom, step) in [
        (22.0, WidgetSize.medium),
        (26.0, WidgetSize.large),
        (12.0, WidgetSize.small),
      ]) {
        await tester.pumpWidget(
          themedHost(_counter(count: 123, size: step), theme: _light),
        );
        final stepStyle = _textStyle(tester, '99+');
        final stepBox = tester.widget<ContainerLayout>(_box).style!;
        await tester.pumpWidget(
          themedHost(
            _counter(count: 123, size: WidgetSize.large, customHeight: custom),
            theme: _light,
          ),
        );
        final box = tester.getSize(_box);
        expect(box.height, greaterThanOrEqualTo(custom), reason: '$custom');
        if (custom > smallest) expect(box.height, custom, reason: '$custom');
        final style = _textStyle(tester, '99+');
        expect(style.fontSize, stepStyle.fontSize, reason: '$custom');
        expect(style.fontWeight, stepStyle.fontWeight, reason: '$custom');
        final padding = tester.widget<ContainerLayout>(_box).style!.padding;
        expect(padding, stepBox.padding, reason: '$custom');
        expect(padding, isNotNull, reason: '$custom');
      }
    });

    testWidgets('text scale: at twice the text size a counter reading 99 at a '
        'custom height stays a circle with the digits inside it', (
      tester,
    ) async {
      await tester.pumpWidget(_scaled(_counter(count: 99, customHeight: 22)));
      expect(tester.takeException(), isNull);
      final box = tester.getSize(_box);
      expect(box.height, greaterThanOrEqualTo(22));
      expect(box.width, box.height);
      expect(tester.getSize(find.text('99')).width, lessThan(box.width));
    });

    for (final styleHeight in [20.0, 50.0]) {
      testWidgets('a customStyle box height of $styleHeight wins over '
          'customHeight, shorter or taller', (tester) async {
        await tester.pumpWidget(
          themedHost(
            _counter(
              customHeight: 30,
              customStyle: StratumChipStyle(
                box: WidgetStyle(height: styleHeight),
              ),
            ),
            theme: _light,
          ),
        );
        expect(tester.getSize(_box).height, styleHeight);
      });
    }

    testWidgets('a one-digit counter at a custom height is a circle', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(_counter(count: 7, customHeight: 30), theme: _light),
      );
      final box = tester.getSize(_box);
      expect(box.height, 30);
      expect(box.width, box.height);
    });

    testWidgets('custom width never draws the counter narrower than its '
        'height, centers the digits, and widens for them', (tester) async {
      final height = StratumCounterMetrics.of(WidgetSize.large).height;
      for (final (width, count, scale) in [
        (height / 2, 3, 1.0),
        (height + 40, 3, 1.0),
        (20.0, 123, 2.0),
      ]) {
        final shown = count > 99 ? '99+' : '$count';
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: themedHost(
              _counter(
                count: count,
                size: WidgetSize.large,
                customWidth: width,
              ),
              theme: _light,
            ),
          ),
        );
        expect(tester.takeException(), isNull, reason: '$width $count');
        final box = tester.getRect(_box);
        final digits = tester.getRect(find.text(shown));
        expect(box.width, greaterThanOrEqualTo(box.height), reason: '$width');
        if (count < 10 && width <= height) {
          expect(box.width, height, reason: '$width');
        }
        if (width > height && width > digits.width) {
          expect(box.width, width, reason: '$width');
        }
        if (scale > 1) expect(box.width, greaterThan(width), reason: '$width');
        expect(digits.left, greaterThanOrEqualTo(box.left), reason: '$width');
        expect(digits.right, lessThanOrEqualTo(box.right), reason: '$width');
        expect(digits.center.dx, closeTo(box.center.dx, 0.5), reason: '$width');
      }
    });

    testWidgets("an instance style's min size below a custom size only bounds "
        'it', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _counter(
            count: 123,
            customWidth: 60,
            customHeight: 30,
            customStyle: const StratumChipStyle(
              box: WidgetStyle(minWidth: 10, minHeight: 10),
            ),
          ),
          theme: _light,
        ),
      );
      expect(tester.getSize(_box), const Size(60, 30));
    });

    testWidgets('the pill padding takes the space tokens its design binds', (
      tester,
    ) async {
      final cases = {
        WidgetSize.small: _spaced({'4xs': 3}),
        WidgetSize.medium: _spaced({'3xs': 3, '5xs': 5}),
        WidgetSize.large: _spaced({'2xs': 3, 'zero': 5}),
      };
      final vertical = {
        WidgetSize.small: 0.0,
        WidgetSize.medium: 10.0,
        WidgetSize.large: 10.0,
      };
      for (final MapEntry(key: size, value: theme) in cases.entries) {
        await tester.pumpWidget(
          themedHost(_counter(count: 777, size: size), theme: theme),
        );
        final padding = tester.widget<ContainerLayout>(_box).style!.padding!;
        expect(padding.horizontal, 6, reason: size.name);
        expect(padding.vertical, vertical[size], reason: size.name);
      }
    });

    testWidgets('a forced theme mode draws the fill and number over '
        'the ambient one', (tester) async {
      final light = defaultThemeSet.light.color;
      final dark = defaultThemeSet.dark!.color;
      expect(
        dark.background.color.blue,
        isNot(isSameColorAs(light.background.color.blue)),
      );
      for (final (forced, expected) in [
        (ThemeMode.dark, dark),
        (ThemeMode.light, light),
      ]) {
        await tester.pumpWidget(
          StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: forced == ThemeMode.dark
                ? ThemeMode.light
                : ThemeMode.dark,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: Center(
                child: _counter(
                  color: StratumBadgeColor.blue,
                  themeMode: forced,
                ),
              ),
            ),
          ),
        );
        expect(
          tester.widget<ContainerLayout>(_box).style!.backgroundColor,
          isSameColorAs(expected.background.color.blue),
          reason: forced.name,
        );
      }
    });

    testWidgets('metrics set the height of this counter only', (tester) async {
      final custom = StratumCounterMetrics.of(WidgetSize.large)
          .copyWith(height: 40);
      await tester.pumpWidget(
        _pageHost(
          Column(
            children: [
              _counter(size: WidgetSize.large, metrics: custom),
              _counter(size: WidgetSize.large),
            ],
          ),
        ),
      );
      final heights = tester
          .widgetList<ContainerLayout>(_box)
          .map((box) => tester.getSize(find.byWidget(box)).height)
          .toList();
      expect(heights, [40, StratumCounterMetrics.of(WidgetSize.large).height]);
    });

    testWidgets('a custom height still wins over metrics', (tester) async {
      final custom = StratumCounterMetrics.of(WidgetSize.large)
          .copyWith(height: 40);
      await tester.pumpWidget(
        _pageHost(
          _counter(size: WidgetSize.large, metrics: custom, customHeight: 30),
        ),
      );
      expect(tester.getSize(_box).height, 30);
    });

    testWidgets('a custom style wins over metrics', (tester) async {
      final custom = StratumCounterMetrics.of(WidgetSize.large)
          .copyWith(height: 40);
      await tester.pumpWidget(
        _pageHost(
          _counter(
            size: WidgetSize.large,
            metrics: custom,
            customStyle: const StratumChipStyle(box: WidgetStyle(height: 50)),
          ),
        ),
      );
      expect(tester.getSize(_box).height, 50);
    });
  });
}
