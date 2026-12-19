import 'package:flutter/semantics.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/animations/screen_transition.dart'
    show durationOf;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/interaction.dart';
import 'package:flutter_stratum_ui/src/components/common/model/select_background/stratum_select_background_style.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/select_background.dart';
import 'package:flutter_stratum_ui/src/extensions/context_extension.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_stratum_theme.dart';

void _noop() {}

const _childKey = Key('child');

/// A 120 x 40 child that reads [label].
Widget _row([String label = 'Row']) => Semantics(
  label: label,
  child: const SizedBox(key: _childKey, width: 120, height: 40),
);

Widget _background({
  bool isSelected = true,
  StratumSelectBackgroundStyle? style,
  ColorEnum? color,
  WidgetStyle? customStyle,
  Widget? child,
}) {
  final content = child ?? _row();
  return style == null
      ? StratumSelectBackground(
          isSelected: isSelected,
          color: color,
          customStyle: customStyle,
          child: content,
        )
      : StratumSelectBackground(
          isSelected: isSelected,
          style: style,
          color: color,
          customStyle: customStyle,
          child: content,
        );
}

/// A focusable box labeled [label], standing in for an app's control.
Widget _button(String label) => ContainerLayout(
  style: const WidgetStyle(width: 48, height: 48),
  interaction: const Interaction(onTap: _noop),
  semantics: SemanticsProperties(label: label),
);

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

/// The fading layer that holds the surface.
Finder get _fade => find.descendant(
  of: find.byType(StratumSelectBackground),
  matching: find.byWidgetPredicate(
    (widget) => widget is AnimatedOpacity && widget.child is ContainerLayout,
  ),
);

/// The fade's own layer.
Finder get _fadeLayer =>
    find.descendant(of: _fade, matching: find.byType(FadeTransition)).first;

/// The box the surface paints its fill and border in.
Finder get _box =>
    find.descendant(of: _fade, matching: find.byType(DecoratedBox)).first;

/// The opacity the surface has now.
double _opacity(WidgetTester tester) =>
    tester.widget<FadeTransition>(_fadeLayer).opacity.value;

/// Every canvas call the surface's box makes, as the method and its
/// arguments.
List<({Symbol method, List<dynamic> arguments})> _calls(WidgetTester tester) {
  final calls = <({Symbol method, List<dynamic> arguments})>[];
  expect(
    tester.renderObject(_box),
    paints..everything((method, arguments) {
      calls.add((method: method, arguments: arguments));
      return true;
    }),
  );
  return calls;
}

/// The filled rounded rect the surface paints, and its color.
({RRect shape, Color color}) _fill(WidgetTester tester) {
  for (final call in _calls(tester)) {
    if (call.method != #drawRRect) continue;
    final paint = call.arguments.whereType<Paint>().single;
    if (paint.style == PaintingStyle.fill) {
      return (shape: call.arguments.first as RRect, color: paint.color);
    }
  }
  throw StateError('The surface painted no fill.');
}

/// The ring the surface paints around its fill, or null when it paints none.
({RRect outer, RRect inner, Color color})? _border(WidgetTester tester) {
  for (final call in _calls(tester)) {
    if (call.method != #drawDRRect) continue;
    return (
      outer: call.arguments[0] as RRect,
      inner: call.arguments[1] as RRect,
      color: call.arguments.whereType<Paint>().single.color,
    );
  }
  return null;
}

/// The theme's default motion duration, as the surface reads it.
Duration _themeDuration(WidgetTester tester) {
  final animation = StratumThemeApplication.maybeOf(
    tester.element(find.byType(StratumSelectBackground)),
  )!.animation;
  return durationOf(animation.defaultStyle);
}

bool _focused(WidgetTester tester, String label) => isSemantics(isFocused: true)
    .matches(
      tester.getSemantics(find.bySemanticsLabel(label)),
      <dynamic, dynamic>{},
    );

/// The medium corner radius the surface's own theme resolves.
Radius _mediumRadius(WidgetTester tester) => Radius.circular(
  tester.element(find.byType(StratumSelectBackground)).theme.radius.md,
);

/// Whether the child's semantics node reads selected.
bool _readsSelected(WidgetTester tester) =>
    tester
        .getSemantics(find.bySemanticsLabel('Row'))
        .getSemanticsData()
        .flagsCollection
        .isSelected ==
    Tristate.isTrue;

void main() {
  group('StratumSelectBackground', () {
    final theme = defaultThemeSet.light;

    testWidgets('an unselected item shows no surface', (tester) async {
      await tester.pumpWidget(themedHost(_background(isSelected: false)));
      expect(_opacity(tester), 0);
      expect(tester.renderObject(_fadeLayer), paintsNothing);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets(
      'a selected brand surface fills a rounded box behind the child',
      (tester) async {
        await tester.pumpWidget(
          themedHost(_background(color: ColorEnum.brand), theme: theme),
        );
        final fill = _fill(tester);
        expect(fill.color, isSameColorAs(theme.color.background.subtle.brand));
        expect(fill.shape.tlRadius, _mediumRadius(tester));
        expect(tester.getRect(_box), tester.getRect(find.byKey(_childKey)));
        expect(fill.shape.outerRect.size, tester.getSize(_box));
        expect(_opacity(tester), 1);
      },
    );

    testWidgets('a gray surface fills with the press tone', (tester) async {
      await tester.pumpWidget(
        themedHost(_background(color: ColorEnum.gray), theme: theme),
      );
      expect(_fill(tester).color, isSameColorAs(theme.color.state.press));
    });

    testWidgets('a solid surface draws a one-pixel shaded control border', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          _background(style: StratumSelectBackgroundStyle.solid),
          theme: theme,
        ),
      );
      final fill = _fill(tester).shape;
      final border = _border(tester)!;
      expect(border.color, isSameColorAs(theme.color.border.control.shaded));
      expect(border.outer, fill);
      expect(border.inner, fill.deflate(1));
    });

    testWidgets(
      'an outline surface draws a one-pixel brand border outside its box',
      (tester) async {
        await tester.pumpWidget(
          themedHost(
            _background(style: StratumSelectBackgroundStyle.outline),
            theme: theme,
          ),
        );
        final fill = _fill(tester).shape;
        final border = _border(tester)!;
        expect(border.color, isSameColorAs(theme.color.border.color.brand));
        expect(border.inner, fill);
        expect(border.outer, fill.inflate(1));
      },
    );

    testWidgets('a surface with no style draws the solid look', (tester) async {
      await tester.pumpWidget(themedHost(_background(), theme: theme));
      expect(
        _border(tester)!.color,
        isSameColorAs(theme.color.border.control.shaded),
      );
    });

    testWidgets('a null color draws the brand fill', (tester) async {
      await tester.pumpWidget(themedHost(_background(), theme: theme));
      expect(
        _fill(tester).color,
        isSameColorAs(theme.color.background.subtle.brand),
      );
    });

    testWidgets('a color other than brand or gray fails an assertion in a '
        'debug build', (tester) async {
      await tester.pumpWidget(
        themedHost(_background(color: ColorEnum.red), theme: theme),
      );
      expect(tester.takeException(), isA<AssertionError>());
    });

    testWidgets("the child keeps a tight parent's size", (tester) async {
      await tester.pumpWidget(
        themedHost(
          Center(
            child: SizedBox(
              width: 160,
              height: 48,
              child: _background(
                child: const SizedBox(key: _childKey, width: 40, height: 20),
              ),
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byKey(_childKey)), const Size(160, 48));
    });

    test('the fill mapping gives the brand fill for every color but gray', () {
      final colors = defaultThemeSet.light.color;
      for (final color in ColorEnum.values) {
        expect(
          selectBackgroundFill(colors, color),
          color == ColorEnum.gray
              ? colors.state.press
              : colors.background.subtle.brand,
          reason: color.name,
        );
      }
      expect(
        selectBackgroundFill(colors, null),
        colors.background.subtle.brand,
      );
    });

    testWidgets(
      "the surface's opacity rises over the theme duration when the item "
      'becomes selected',
      (tester) async {
        await tester.pumpWidget(
          themedHost(_background(isSelected: false), theme: theme),
        );
        final duration = _themeDuration(tester);
        expect(duration, greaterThan(Duration.zero));
        await tester.pumpWidget(
          themedHost(_background(isSelected: true), theme: theme),
        );
        await tester.pump();
        await tester.pump(duration ~/ 2);
        expect(_opacity(tester), allOf(greaterThan(0), lessThan(1)));
        await tester.pump(duration);
        expect(_opacity(tester), 1);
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
        'change the surface ${reduced ? 'is fully shown' : 'still fades in'}',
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
            child: themedHost(_background(isSelected: selected), theme: theme),
          );
          await tester.pumpWidget(host(selected: false));
          await tester.pumpWidget(host(selected: true));
          await tester.pump();
          expect(_opacity(tester), reduced ? 1 : lessThan(1));
          await tester.pumpAndSettle();
          await tester.pumpWidget(host(selected: false));
          await tester.pump();
          expect(_opacity(tester), reduced ? 0 : greaterThan(0));
        },
      );
    }

    testWidgets(
      'screen reader: the child node reads selected while selected and '
      'unchanged otherwise',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(themedHost(_background(isSelected: false)));
        final before = tester
            .getSemantics(find.bySemanticsLabel('Row'))
            .getSemanticsData();
        expect(_readsSelected(tester), isFalse);
        expect(before.flagsCollection.isSelected, Tristate.none);

        await tester.pumpWidget(themedHost(_background(isSelected: true)));
        await tester.pumpAndSettle();
        final selected = tester
            .getSemantics(find.bySemanticsLabel('Row'))
            .getSemanticsData();
        expect(_readsSelected(tester), isTrue);
        expect(selected.label, before.label);
        handle.dispose();
      },
    );

    testWidgets(
      'keyboard and focus: Tab order and key handling match the bare child',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _keyboardHost(
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _background(child: _button('First')),
                _button('Second'),
              ],
            ),
          ),
        );
        for (final label in ['First', 'Second']) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          expect(_focused(tester, label), isTrue, reason: label);
        }
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
        expect(_focused(tester, 'Second'), isFalse);
        handle.dispose();
      },
    );

    testWidgets(
      'custom style: a set fill replaces the color fill and the radius keeps '
      "the theme's",
      (tester) async {
        const fill = Color(0xFF123456);
        await tester.pumpWidget(
          themedHost(
            _background(customStyle: const WidgetStyle(backgroundColor: fill)),
            theme: theme,
          ),
        );
        final painted = _fill(tester);
        expect(painted.color, isSameColorAs(fill));
        expect(painted.shape.tlRadius, _mediumRadius(tester));
        expect(
          _border(tester)!.color,
          isSameColorAs(theme.color.border.control.shaded),
        );
      },
    );

    testWidgets(
      'contrast and labels: a text child on each selected fill passes text '
      'contrast',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final color in [ColorEnum.brand, ColorEnum.gray]) {
          await tester.pumpWidget(_textHost(theme, color: color));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        handle.dispose();
      },
    );

    testWidgets(
      'contrast in every theme: a text child on each selected fill passes in '
      'every bundled theme',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final bundled in [
          defaultThemeSet.light,
          defaultThemeSet.dark!,
          defaultThemeSet.highContrastLight!,
          defaultThemeSet.highContrastDark!,
        ]) {
          for (final color in [ColorEnum.brand, ColorEnum.gray]) {
            await tester.pumpWidget(_textHost(bundled, color: color));
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          }
        }
        handle.dispose();
      },
    );

    testWidgets(
      'color-only meaning: a selected item keeps its selected flag, and '
      'outline its border shape, under high contrast',
      (tester) async {
        final handle = tester.ensureSemantics();
        final contrast = defaultThemeSet.highContrastLight!;
        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(highContrast: true),
            child: themedHost(
              _background(style: StratumSelectBackgroundStyle.outline),
              theme: contrast,
            ),
          ),
        );
        expect(_readsSelected(tester), isTrue);
        final fill = _fill(tester).shape;
        final border = _border(tester)!;
        expect(border.color, isSameColorAs(contrast.color.border.color.brand));
        expect(border.outer, fill.inflate(1));
        handle.dispose();
      },
    );

    testWidgets('text scale: the surface follows its child at twice the text '
        'size', (tester) async {
      Widget host(double scale) => MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: themedHost(_background(child: const Text('A long item'))),
      );
      await tester.pumpWidget(host(1));
      final normal = _fill(tester).shape.outerRect;
      await tester.pumpWidget(host(2));
      expect(tester.takeException(), isNull);
      final scaled = _fill(tester).shape.outerRect;
      expect(scaled.height, greaterThan(normal.height));
      expect(scaled.size, tester.getSize(find.text('A long item')));
    });

    testWidgets('theme look: the fill follows the theme', (tester) async {
      await tester.pumpWidget(
        themedHost(_background(), theme: defaultThemeSet.light),
      );
      final light = _fill(tester).color;
      await tester.pumpWidget(
        themedHost(_background(), theme: defaultThemeSet.dark),
      );
      expect(_fill(tester).color, isNot(isSameColorAs(light)));
    });

    testWidgets(
      'right to left: the surface and its border cover the child box',
      (tester) async {
        await tester.pumpWidget(
          themedHost(
            _background(style: StratumSelectBackgroundStyle.outline),
            textDirection: TextDirection.rtl,
          ),
        );
        final fill = _fill(tester).shape;
        expect(tester.getRect(_box), tester.getRect(find.byKey(_childKey)));
        expect(fill.outerRect.size, tester.getSize(_box));
        expect(_border(tester)!.outer, fill.inflate(1));
      },
    );

    testWidgets(
      'a selection that flips back mid-fade settles on the latest value and '
      'shows no surface',
      (tester) async {
        await tester.pumpWidget(
          themedHost(_background(isSelected: false), theme: theme),
        );
        final duration = _themeDuration(tester);
        await tester.pumpWidget(
          themedHost(_background(isSelected: true), theme: theme),
        );
        await tester.pump();
        await tester.pump(duration ~/ 2);
        expect(_opacity(tester), greaterThan(0));
        await tester.pumpWidget(
          themedHost(_background(isSelected: false), theme: theme),
        );
        await tester.pump();
        await tester.pump(duration);
        await tester.pumpAndSettle();
        expect(_opacity(tester), 0);
        expect(tester.renderObject(_fadeLayer), paintsNothing);
      },
    );
  });
}

/// A text child in [color]'s selected surface, on the page fill of [theme],
/// in the theme's own text color.
Widget _textHost(StratumThemeData theme, {required ColorEnum color}) =>
    themedHost(
      SizedBox.expand(
        child: ColoredBox(
          color: theme.color.background.defaults.normal,
          child: Center(
            child: StratumSelectBackground(
              isSelected: true,
              color: color,
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  'Selected item',
                  style: TextStyle(
                    fontSize: 16,
                    color: theme.color.text.defaults.primary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      theme: theme,
    );
