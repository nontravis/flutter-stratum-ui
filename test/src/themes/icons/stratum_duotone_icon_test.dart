// A duotone glyph draws its back layer under its front layer at one size, in
// the front color or the caller's second color, at 20 % unless told otherwise.
import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/application/stratum_application.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/icons/stratum_duotone_icon.dart';
import 'package:flutter_stratum_ui/src/themes/theme_controller.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../components/common/fakes/fake_stratum_theme.dart';
import '../theme_runtime_fakes.dart';

const _glyph = PhosphorDuotoneIconData(
  back: IconData(0xE0B1, fontFamily: 'PhosphorDuotoneBack'),
  front: IconData(0xE0B1, fontFamily: 'PhosphorDuotone'),
);
const _boxKey = ValueKey<String>('box');
const _label = 'Notifications';
const _controlLabel = 'Open notifications';
const _frontColor = Color(0xFF3366CC);
const _secondColor = Color(0xFFCC3366);
const _defaultBackAlpha = 0.2;
const _alphaTolerance = 1e-6;
const _minNonTextContrast = 3;

Widget _host(Widget child, {TextDirection direction = TextDirection.ltr}) =>
    Directionality(
      textDirection: direction,
      child: Center(child: child),
    );

Future<void> _pumpApp(
  WidgetTester tester,
  Widget body, {
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  final controller = await StratumThemeController.preload(
    bundle: FakeThemeBundle(),
  );
  addTearDown(controller.dispose);
  await tester.pumpWidget(
    StratumApplication(
      controller: controller,
      appBuilder: (context, stratum) => MaterialApp(
        theme: stratum.theme,
        darkTheme: stratum.darkTheme,
        builder: stratum.builder,
        home: MediaQuery(
          data: MediaQueryData(textScaler: textScaler),
          child: Center(child: body),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Widget _themed(StratumThemeData theme, Widget glyph) => themedHost(
  ColoredBox(color: theme.color.background.defaults.normal, child: glyph),
  theme: theme,
);

Finder _layer(IconData layer) =>
    find.byWidgetPredicate((widget) => widget is Icon && widget.icon == layer);

Color? _painted(WidgetTester tester, IconData layer) => tester
    .widget<RichText>(
      find.descendant(of: _layer(layer), matching: find.byType(RichText)),
    )
    .text
    .style
    ?.color;

double _contrast(Color a, Color b) {
  final lighter = a.computeLuminance() > b.computeLuminance() ? a : b;
  final darker = identical(lighter, a) ? b : a;
  return (lighter.computeLuminance() + 0.05) /
      (darker.computeLuminance() + 0.05);
}

void _expectColor(Color? actual, Color expected) {
  expect(actual, isNotNull);
  expect(actual!.a, closeTo(expected.a, _alphaTolerance));
  expect(actual, isSameColorAs(expected));
}

double _paintedScaleX(WidgetTester tester, IconData layer) {
  final transforms = find.descendant(
    of: _layer(layer),
    matching: find.byType(Transform),
  );
  if (transforms.evaluate().isEmpty) return 1;
  return tester.widget<Transform>(transforms.first).transform.getColumn(0).x;
}

List<SemanticsNode> _subtree(SemanticsNode node) {
  final nodes = <SemanticsNode>[node];
  node.visitChildren((child) {
    nodes.addAll(_subtree(child));
    return true;
  });
  return nodes;
}

List<String> _labelsUnder(SemanticsNode node) => [
  for (final n in _subtree(node))
    if (n.label.isNotEmpty) n.label,
];

int _nodeCount(WidgetTester tester) =>
    tester.semantics.simulatedAccessibilityTraversal().length;

/// A widget test with semantics on; the handle is disposed even when an
/// expectation fails.
void _semanticsTest(
  String description,
  Future<void> Function(WidgetTester) body,
) {
  testWidgets(description, (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await body(tester);
    } finally {
      handle.dispose();
    }
  });
}

void main() {
  group('two layers', () {
    testWidgets('draws the back layer under the front layer at one size', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const StratumDuotoneIcon(_glyph, size: 40)),
      );

      final layers = tester.widgetList<Icon>(find.byType(Icon)).toList();
      expect(layers.map((layer) => layer.icon), [_glyph.back, _glyph.front]);
      expect(tester.getSize(_layer(_glyph.back)), const Size.square(40));
      expect(tester.getSize(_layer(_glyph.front)), const Size.square(40));
      expect(
        tester.getSize(find.byType(StratumDuotoneIcon)),
        const Size.square(40),
      );
    });

    testWidgets(
      'no second color: the back layer takes the front color at 20 %',
      (tester) async {
        await tester.pumpWidget(
          _host(const StratumDuotoneIcon(_glyph, color: _frontColor)),
        );

        _expectColor(_painted(tester, _glyph.front), _frontColor);
        _expectColor(
          _painted(tester, _glyph.back),
          _frontColor.withValues(alpha: _defaultBackAlpha),
        );
      },
    );

    testWidgets('a second color: the back layer takes that color', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          const StratumDuotoneIcon(
            _glyph,
            color: _frontColor,
            secondaryColor: _secondColor,
          ),
        ),
      );

      _expectColor(_painted(tester, _glyph.front), _frontColor);
      _expectColor(
        _painted(tester, _glyph.back),
        _secondColor.withValues(alpha: _defaultBackAlpha),
      );
    });

    final alphaCases = <String, (StratumDuotoneIcon, double)>{
      'a 0.5-alpha front color at the default opacity gives 0.1': (
        StratumDuotoneIcon(_glyph, color: _frontColor.withValues(alpha: 0.5)),
        0.1,
      ),
      'an opaque front color at opacity 0.6 gives 0.6': (
        const StratumDuotoneIcon(
          _glyph,
          color: _frontColor,
          secondaryOpacity: 0.6,
        ),
        0.6,
      ),
      'a 0.5-alpha second color at opacity 0.5 gives 0.25': (
        StratumDuotoneIcon(
          _glyph,
          color: _frontColor,
          secondaryColor: _secondColor.withValues(alpha: 0.5),
          secondaryOpacity: 0.5,
        ),
        0.25,
      ),
    };
    for (final MapEntry(key: name, value: (widget, alpha))
        in alphaCases.entries) {
      testWidgets('secondary opacity multiplies the color alpha: $name', (
        tester,
      ) async {
        await tester.pumpWidget(_host(widget));

        expect(
          _painted(tester, _glyph.back)!.a,
          closeTo(alpha, _alphaTolerance),
        );
      });
    }

    testWidgets('secondary opacity multiplies the color alpha: a 0.5-alpha '
        'inherited color gives 0.1 to the back and 0.5 to the front', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          IconTheme(
            data: IconThemeData(color: _frontColor.withValues(alpha: 0.5)),
            child: const StratumDuotoneIcon(_glyph),
          ),
        ),
      );

      expect(
        _painted(tester, _glyph.back)!.a,
        closeTo(0.5 * _defaultBackAlpha, _alphaTolerance),
      );
      expect(_painted(tester, _glyph.front)!.a, closeTo(0.5, _alphaTolerance));
    });

    for (final opacity in [-0.1, 1.1]) {
      test('a secondary opacity of $opacity, outside 0 to 1, stops a debug '
          'build', () {
        expect(
          () => StratumDuotoneIcon(_glyph, secondaryOpacity: opacity),
          throwsAssertionError,
        );
      });
    }

    for (final glyph in [
      PhosphorIconsDuotone.cellSignalNone,
      PhosphorIconsDuotone.wifiNone,
    ]) {
      testWidgets('a front-only glyph ${glyph.front.codePoint} draws its '
          'front layer at the front color with no error', (tester) async {
        await tester.pumpWidget(
          _host(StratumDuotoneIcon(glyph, color: _frontColor)),
        );

        expect(tester.takeException(), isNull);
        _expectColor(_painted(tester, glyph.front), _frontColor);
      });
    }

    testWidgets('a duotone glyph off the front-only list draws both layers', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const StratumDuotoneIcon(PhosphorIconsDuotone.bell)),
      );

      expect(find.byType(Icon), findsNWidgets(2));
    });
  });

  group('the default look', () {
    testWidgets('a duotone glyph with no color or size draws both layers at '
        '24 px, the front in icon.default.primary, at twice the text scale', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        const StratumDuotoneIcon(_glyph),
        textScaler: const TextScaler.linear(2),
      );

      final primary = defaultThemeSet.light.color.icon.defaults.primary;
      expect(tester.getSize(_layer(_glyph.back)), const Size.square(24));
      expect(tester.getSize(_layer(_glyph.front)), const Size.square(24));
      _expectColor(_painted(tester, _glyph.front), primary);
      _expectColor(
        _painted(tester, _glyph.back),
        primary.withValues(alpha: primary.a * _defaultBackAlpha),
      );
    });

    testWidgets('a nearer icon setting wins over the app default', (
      tester,
    ) async {
      await _pumpApp(
        tester,
        const IconTheme(
          data: IconThemeData(color: _frontColor, size: 32),
          child: StratumDuotoneIcon(_glyph),
        ),
      );

      expect(tester.getSize(_layer(_glyph.front)), const Size.square(32));
      expect(tester.getSize(_layer(_glyph.back)), const Size.square(32));
      _expectColor(_painted(tester, _glyph.front), _frontColor);
    });
  });

  group('under right-to-left text', () {
    testWidgets('a listed duotone glyph flips both layers', (tester) async {
      const glyph = PhosphorIconsDuotone.arrowLeft;
      await tester.pumpWidget(
        _host(const StratumDuotoneIcon(glyph), direction: TextDirection.rtl),
      );

      expect(_paintedScaleX(tester, glyph.back), -1);
      expect(_paintedScaleX(tester, glyph.front), -1);
    });

    testWidgets('a listed duotone glyph draws as drawn under left-to-right '
        'text', (tester) async {
      const glyph = PhosphorIconsDuotone.arrowLeft;
      await tester.pumpWidget(_host(const StratumDuotoneIcon(glyph)));

      expect(_paintedScaleX(tester, glyph.back), 1);
      expect(_paintedScaleX(tester, glyph.front), 1);
    });

    testWidgets('an unlisted duotone glyph flips neither layer', (
      tester,
    ) async {
      const glyph = PhosphorIconsDuotone.bell;
      await tester.pumpWidget(
        _host(const StratumDuotoneIcon(glyph), direction: TextDirection.rtl),
      );

      expect(_paintedScaleX(tester, glyph.back), 1);
      expect(_paintedScaleX(tester, glyph.front), 1);
    });
  });

  _semanticsTest(
    'screen reader: a labeled duotone glyph reads its label once, not once '
    'per layer',
    (tester) async {
      await _pumpApp(
        tester,
        const StratumDuotoneIcon(_glyph, semanticLabel: _label),
      );

      final node = tester.getSemantics(find.bySemanticsLabel(_label));
      expect(node, matchesSemantics(label: _label));
      expect(_labelsUnder(node), [_label]);
    },
  );

  _semanticsTest(
    'screen reader: an unlabeled duotone glyph adds no semantics node',
    (tester) async {
      await _pumpApp(tester, const SizedBox.shrink());
      final without = _nodeCount(tester);
      await _pumpApp(tester, const StratumDuotoneIcon(_glyph));

      expect(_nodeCount(tester), without);
    },
  );

  _semanticsTest(
    'screen reader: an unlabeled duotone glyph in a labeled control reads the '
    "control's label alone",
    (tester) async {
      await _pumpApp(
        tester,
        StratumInkWell(
          onTap: () {},
          semantics: const SemanticsProperties(label: _controlLabel),
          child: const StratumDuotoneIcon(_glyph),
        ),
      );

      final control = tester.getSemantics(find.byType(StratumInkWell));
      expect(_labelsUnder(control), [_controlLabel]);
    },
  );

  testWidgets('contrast and labels: a labeled glyph passes the text '
      'contrast and labeled tap target guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _themed(
        defaultThemeSet.light,
        const StratumDuotoneIcon(_glyph, semanticLabel: _label),
      ),
    );

    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('layers center in a larger box, in both text directions', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        _host(
          const SizedBox.square(
            key: _boxKey,
            dimension: 48,
            child: StratumDuotoneIcon(_glyph),
          ),
          direction: direction,
        ),
      );

      final boxCenter = tester.getCenter(find.byKey(_boxKey));
      for (final layer in tester.widgetList<Icon>(find.byType(Icon))) {
        final center = tester.getCenter(find.byWidget(layer));
        expect(center, boxCenter, reason: '$direction');
      }
    }
  });

  testWidgets('text scale: the glyph holds its size at a 200% text scale '
      'with no overflow', (tester) async {
    await _pumpApp(
      tester,
      const StratumDuotoneIcon(_glyph),
      textScaler: const TextScaler.linear(2),
    );

    expect(tester.takeException(), isNull);
    expect(
      tester.getSize(find.byType(StratumDuotoneIcon)),
      const Size.square(24),
    );
  });

  testWidgets('contrast in every theme: the front layer takes the primary '
      'icon color of each bundled theme and holds the non-text contrast on the '
      'page background', (tester) async {
    final themes = [
      defaultThemeSet.light,
      defaultThemeSet.dark,
      defaultThemeSet.highContrastLight,
      defaultThemeSet.highContrastDark,
    ].nonNulls;
    for (final theme in themes) {
      await tester.pumpWidget(_themed(theme, const StratumDuotoneIcon(_glyph)));

      final front = _painted(tester, _glyph.front);
      _expectColor(front, theme.color.icon.defaults.primary);
      final page = theme.color.background.defaults.normal;
      expect(
        _contrast(Color.alphaBlend(front!, page), page),
        greaterThanOrEqualTo(_minNonTextContrast),
      );
    }
  });

  testWidgets('theme look: the front layer color differs between the light '
      'and dark themes', (tester) async {
    Future<Color?> front(StratumThemeData theme) async {
      await tester.pumpWidget(_themed(theme, const StratumDuotoneIcon(_glyph)));
      return _painted(tester, _glyph.front);
    }

    final light = await front(defaultThemeSet.light);
    final dark = await front(defaultThemeSet.dark!);

    expect(light, isNot(isSameColorAs(dark!)));
  });
}
