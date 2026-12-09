import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/status_dot/stratum_status_dot_metrics.dart';
import 'package:flutter_stratum_ui/src/components/common/model/widget_style.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/status_dot.dart';
import 'package:flutter_stratum_ui/src/themes/component_defaults.dart';
import 'package:flutter_stratum_ui/src/themes/constant/color.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';

Finder get _subject => find.byType(StratumStatusDot);
Finder get _box =>
    find.descendant(of: _subject, matching: find.byType(ContainerLayout));

StratumThemeData get _light => defaultThemeSet.light;

/// A labeled dot, or the decorative one when [semanticsLabel] is null.
Widget _dot({
  ColorEnum color = ColorEnum.brand,
  WidgetSize? size,
  double? customSize,
  String? semanticsLabel,
  WidgetStyle? customStyle,
  StratumStatusDotMetrics? metrics,
}) => semanticsLabel == null
    ? StratumStatusDot.decorative(
        color: color,
        size: size,
        customSize: customSize,
        customStyle: customStyle,
        metrics: metrics,
      )
    : StratumStatusDot(
        color: color,
        size: size,
        customSize: customSize,
        semanticsLabel: semanticsLabel,
        customStyle: customStyle,
        metrics: metrics,
      );

/// [child] on the page background of [theme], else the light theme.
Widget _pageHost(Widget child, {StratumThemeData? theme}) {
  final data = theme ?? _light;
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

Iterable<StratumThemeData> get _bundledThemes => [
  defaultThemeSet.light,
  defaultThemeSet.dark,
  defaultThemeSet.highContrastLight,
  defaultThemeSet.highContrastDark,
].nonNulls;

/// The token each hue paints, spelled out per the dot's design.
Color _tokenOf(StratumColorTokens c, ColorEnum hue) {
  final icon = c.icon.color;
  return switch (hue) {
    ColorEnum.brand => icon.brand,
    ColorEnum.red => icon.negative,
    ColorEnum.orange => icon.orange,
    ColorEnum.amber => icon.warning,
    ColorEnum.yellow => icon.yellow,
    ColorEnum.lime => icon.lime,
    ColorEnum.green => icon.positive,
    ColorEnum.emerald => icon.emerald,
    ColorEnum.teal => icon.teal,
    ColorEnum.cyan => icon.cyan,
    ColorEnum.sky => icon.sky,
    ColorEnum.blue => icon.blue,
    ColorEnum.indigo => icon.indigo,
    ColorEnum.violet => icon.violet,
    ColorEnum.purple => icon.purple,
    ColorEnum.fuchsia => icon.fuchsia,
    ColorEnum.pink => icon.pink,
    ColorEnum.rose => icon.rose,
    ColorEnum.gray => icon.gray,
  };
}

/// The WCAG contrast ratio of [a] against [b].
double _contrast(Color a, Color b) {
  final first = a.computeLuminance();
  final second = b.computeLuminance();
  return (math.max(first, second) + 0.05) / (math.min(first, second) + 0.05);
}

/// The visible fills the dot paints, in paint order.
List<Color> _fills(WidgetTester tester) {
  final colors = <Color>[];
  expect(
    tester.renderObject(_subject),
    paints..everything((called, arguments) {
      if (called == #drawRRect) {
        colors.addAll(arguments.whereType<Paint>().map((paint) => paint.color));
      }
      return true;
    }),
  );
  return colors.where((color) => color.a > 0).toList();
}

/// A Thai label long enough to wrap at twice the text size.
const _longThaiLabel =
    'กำลังบันทึกข้อมูลการตั้งค่าทั้งหมด'
    'ของบัญชีผู้ใช้งานอย่างปลอดภัยโปรดรอสักครู่';

void main() {
  group('StratumStatusDot accessibility gate', () {
    testWidgets('screen reader: a labeled dot exposes one node read with '
        'its label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_dot(semanticsLabel: 'Online')));
      expect(find.bySemanticsLabel('Online'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('.')), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Online')),
        matchesSemantics(label: 'Online'),
      );
      handle.dispose();
    });

    testWidgets('screen reader: the decorative dot adds no node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_pageHost(_dot()));
      expect(tester.getSemantics(_subject).label, isEmpty);
      expect(find.bySemanticsLabel(RegExp('.')), findsNothing);
      expect(tester.semantics.simulatedAccessibilityTraversal(), isEmpty);
      handle.dispose();
    });

    testWidgets('text scale: at twice the text size the dot keeps its side '
        'with no overflow', (tester) async {
      final side = StratumStatusDotMetrics.of(WidgetSize.medium).side;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _pageHost(_dot()),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_box), Size.square(side));
    });

    testWidgets('text scale: a long Thai label keeps the side at twice the '
        'text size', (tester) async {
      final handle = tester.ensureSemantics();
      final side = StratumStatusDotMetrics.of(WidgetSize.medium).side;
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: _pageHost(_dot(semanticsLabel: _longThaiLabel)),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.bySemanticsLabel(_longThaiLabel), findsOneWidget);
      expect(tester.getSize(_box), Size.square(side));
      handle.dispose();
    });

    testWidgets('contrast in every theme: every hue paints its icon color '
        'token in each bundled theme', (tester) async {
      for (final theme in _bundledThemes) {
        for (final hue in ColorEnum.values) {
          await tester.pumpWidget(_pageHost(_dot(color: hue), theme: theme));
          await tester.pumpAndSettle();
          expect(
            _fills(tester).single,
            isSameColorAs(_tokenOf(theme.color, hue)),
            reason: hue.name,
          );
        }
      }
    });

    testWidgets('contrast in every theme: every hue holds 3 to 1 against the '
        'page background in each bundled theme', (tester) async {
      for (final theme in _bundledThemes) {
        final page = theme.color.background.defaults.normal;
        for (final hue in ColorEnum.values) {
          await tester.pumpWidget(_pageHost(_dot(color: hue), theme: theme));
          await tester.pumpAndSettle();
          final fill = Color.alphaBlend(_fills(tester).single, page);
          expect(
            _contrast(fill, page),
            greaterThanOrEqualTo(3),
            reason: hue.name,
          );
        }
      }
    });

    testWidgets('color-only meaning: under high contrast the dot is a filled '
        'circle and a semanticsLabel names its meaning', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _highContrastHost(
          _dot(color: ColorEnum.green, semanticsLabel: 'Online'),
        ),
      );
      await tester.pumpAndSettle();
      final side = StratumStatusDotMetrics.of(WidgetSize.medium).side;
      expect(tester.getSize(_box), Size.square(side));
      expect(_fills(tester), hasLength(1));
      expect(find.bySemanticsLabel('Online'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('theme look: the fill follows the theme', (tester) async {
      await tester.pumpWidget(_pageHost(_dot(), theme: _light));
      final light = _fills(tester).single;
      await tester.pumpWidget(_pageHost(_dot(), theme: defaultThemeSet.dark));
      await tester.pumpAndSettle();
      expect(_fills(tester).single, isNot(isSameColorAs(light)));
    });

    testWidgets('custom style: a box fill shows and the side keeps the theme '
        'default', (tester) async {
      const magenta = Color(0xFFFF00FF);
      final side = StratumStatusDotMetrics.of(WidgetSize.medium).side;
      await tester.pumpWidget(
        _pageHost(
          _dot(customStyle: const WidgetStyle(backgroundColor: magenta)),
        ),
      );
      expect(_fills(tester).single, isSameColorAs(magenta));
      expect(tester.getSize(_box), Size.square(side));
    });
  });

  group('StratumStatusDot', () {
    testWidgets('the dot is a circle of the theme side at every size', (
      tester,
    ) async {
      final side = StratumStatusDotMetrics.of(WidgetSize.medium).side;
      for (final size in [null, ...WidgetSize.values]) {
        await tester.pumpWidget(_pageHost(_dot(size: size)));
        expect(tester.getSize(_box), Size.square(side), reason: '$size');
      }
      final radius = tester
          .widget<ContainerLayout>(_box)
          .style!
          .borderRadius!
          .resolve(TextDirection.ltr)
          .topLeft
          .x;
      expect(radius, greaterThanOrEqualTo(side / 2));
    });

    for (final side in const [12.0, 6.0]) {
      testWidgets('customSize $side draws the dot as a square of that side', (
        tester,
      ) async {
        await tester.pumpWidget(_pageHost(_dot(customSize: side)));
        expect(tester.takeException(), isNull);
        expect(tester.getSize(_box), Size.square(side));
      });
    }

    testWidgets('custom style: a box width and height win over customSize', (
      tester,
    ) async {
      await tester.pumpWidget(
        _pageHost(
          _dot(
            customSize: 12,
            customStyle: const WidgetStyle(width: 20, height: 18),
          ),
        ),
      );
      expect(tester.getSize(_box), const Size(20, 18));
    });

    testWidgets('the app-wide style of the dot lays under its customStyle', (
      tester,
    ) async {
      const appFill = Color(0xFF112233);
      const ownFill = Color(0xFF445566);
      Widget host(WidgetStyle? own) => themedHost(
        StratumComponentDefaults(
          styles: const {
            StratumStatusDot: WidgetStyle(backgroundColor: appFill, width: 12),
          },
          child: _dot(customStyle: own),
        ),
      );
      await tester.pumpWidget(host(null));
      expect(_fills(tester).single, isSameColorAs(appFill));
      expect(tester.getSize(_box).width, 12);

      await tester.pumpWidget(
        host(const WidgetStyle(backgroundColor: ownFill)),
      );
      expect(_fills(tester).single, isSameColorAs(ownFill));
      expect(tester.getSize(_box).width, 12);
    });

    testWidgets('a semanticsLabel of empty text asserts', (tester) async {
      expect(
        () => _dot(semanticsLabel: ''),
        throwsAssertionNaming('StratumStatusDot.semanticsLabel'),
      );
    });

    testWidgets('metrics set the side of this dot only, labeled or '
        'decorative', (tester) async {
      final custom = StratumStatusDotMetrics.of(WidgetSize.medium)
          .copyWith(side: 12);
      await tester.pumpWidget(
        _pageHost(
          Column(
            children: [
              _dot(metrics: custom, semanticsLabel: 'Online'),
              _dot(metrics: custom),
              _dot(),
            ],
          ),
        ),
      );
      final sides = tester
          .widgetList<ContainerLayout>(_box)
          .map((box) => tester.getSize(find.byWidget(box)))
          .toList();
      expect(sides, [
        const Size.square(12),
        const Size.square(12),
        Size.square(StratumStatusDotMetrics.of(WidgetSize.medium).side),
      ]);
    });

    testWidgets('a custom size still wins over metrics', (tester) async {
      final custom = StratumStatusDotMetrics.of(WidgetSize.medium)
          .copyWith(side: 12);
      await tester.pumpWidget(_pageHost(_dot(metrics: custom, customSize: 20)));
      expect(tester.getSize(_box), const Size.square(20));
    });

    testWidgets('a custom style wins over metrics', (tester) async {
      final custom = StratumStatusDotMetrics.of(WidgetSize.medium)
          .copyWith(side: 12);
      await tester.pumpWidget(
        _pageHost(
          _dot(
            metrics: custom,
            customStyle: const WidgetStyle(width: 30, height: 30),
          ),
        ),
      );
      expect(tester.getSize(_box), const Size.square(30));
    });
  });
}
