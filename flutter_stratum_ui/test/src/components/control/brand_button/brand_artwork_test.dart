import 'package:flutter/semantics.dart';
import 'package:flutter_stratum_ui/src/components/control/brand_button/brand_artwork.dart';
import 'package:flutter_stratum_ui/src/components/control/brand_button/generated/stratum_store_badges.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:vector_graphics/vector_graphics_compat.dart';

import '../../common/fakes/fake_stratum_theme.dart';

const _width = 120.0;
const _height = 40.0;

List<BrandArtworkLayer> _layers({required Color tint}) => [
  (artwork: StratumStoreBadges.appgalleryBrandPlate, tint: tint),
  (artwork: StratumStoreBadges.appgalleryBrandFixed, tint: null),
  (artwork: StratumStoreBadges.appgalleryBrandPrimary, tint: tint),
];

Widget _artwork(List<BrandArtworkLayer> layers) =>
    BrandArtwork(layers: layers, width: _width, height: _height);

Widget _scaledAtOnePixelRatio(Widget child) => Transform.scale(
  scale: 3,
  child: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context).copyWith(devicePixelRatio: 1),
      child: child,
    ),
  ),
);

Iterable<VectorGraphic> _graphics(WidgetTester tester) =>
    tester.widgetList<VectorGraphic>(find.byType(VectorGraphic));

List<SemanticsNode> _semanticsNodes(WidgetTester tester) {
  final nodes = <SemanticsNode>[];
  void visit(SemanticsNode node) {
    nodes.add(node);
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  visit(
    tester
        .renderObject(find.byType(Directionality).first)
        .owner!
        .semanticsOwner!
        .rootSemanticsNode!,
  );
  return nodes;
}

void main() {
  group('BrandArtwork', () {
    testWidgets('an artwork draws at its width and height, unmirrored under '
        'right-to-left text, and adds no node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _artwork(_layers(tint: const Color(0xFF123456))),
          textDirection: TextDirection.rtl,
        ),
      );

      expect(
        tester.getSize(find.byType(BrandArtwork)),
        const Size(_width, _height),
      );
      expect(_graphics(tester), hasLength(3));
      for (final graphic in _graphics(tester)) {
        expect(graphic.width, _width);
        expect(graphic.height, _height);
        expect(graphic.matchTextDirection, isFalse);
        expect(graphic.excludeFromSemantics, isTrue);
      }
      final labeled = _semanticsNodes(tester)
          .where((node) => node.label.isNotEmpty);
      expect(labeled, isEmpty);
      expect(find.semantics.byFlag(SemanticsFlag.isImage), findsNothing);
      handle.dispose();
    });

    testWidgets('draws its layers as vector paths, so a scaled or high '
        'pixel-ratio screen keeps them sharp', (tester) async {
      await tester.pumpWidget(
        themedHost(
          _scaledAtOnePixelRatio(
            _artwork(_layers(tint: const Color(0xFF123456))),
          ),
        ),
      );

      expect(_graphics(tester), hasLength(3));
      for (final graphic in _graphics(tester)) {
        expect(graphic.strategy, RenderingStrategy.picture);
      }
    });

    testWidgets('a tinted layer paints its tint and a fixed layer its own '
        'colors', (tester) async {
      for (final theme in [defaultThemeSet.light, defaultThemeSet.dark!]) {
        final tint = theme.color.text.defaults.primary;
        await tester.pumpWidget(
          themedHost(_artwork(_layers(tint: tint)), theme: theme),
        );

        final filters = [for (final g in _graphics(tester)) g.colorFilter];
        expect(filters[0], ColorFilter.mode(tint, BlendMode.srcIn));
        expect(filters[1], isNull);
        expect(filters[2], ColorFilter.mode(tint, BlendMode.srcIn));
      }
    });
  });
}
