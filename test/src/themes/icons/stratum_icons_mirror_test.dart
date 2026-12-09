// Right-to-left text mirrors the listed glyphs in every weight. Inside a
// left-to-right page, it flips only the listed glyphs in that part.
import 'package:flutter_stratum_ui/src/themes/icons/stratum_icons.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// The horizontal scale the icon [key] paints with: -1 mirrored, 1 as drawn.
double _paintedScaleX(WidgetTester tester, Key key) {
  final transforms = find.descendant(
    of: find.byKey(key),
    matching: find.byType(Transform),
  );
  if (transforms.evaluate().isEmpty) return 1;
  final transform = tester.widget<Transform>(transforms.first);
  return transform.transform.getColumn(0).x;
}

Widget _icon(IconData icon, Key key, TextDirection direction) => Directionality(
  textDirection: direction,
  child: Icon(icon, key: key),
);

void main() {
  const listedKey = ValueKey('listed');
  const otherKey = ValueKey('other');

  group('under right-to-left text', () {
    testWidgets('mirrors a listed glyph in every weight', (tester) async {
      for (final icon in [
        StratumIcons.arrowLeft,
        StratumIcons.arrowLeftLight,
        StratumIcons.arrowLeftFill,
      ]) {
        await tester.pumpWidget(_icon(icon, listedKey, TextDirection.rtl));
        expect(_paintedScaleX(tester, listedKey), -1);
      }
    });

    testWidgets('draws a listed glyph as the Figma page draws it under '
        'left-to-right text', (tester) async {
      await tester.pumpWidget(
        _icon(StratumIcons.arrowLeft, listedKey, TextDirection.ltr),
      );
      expect(_paintedScaleX(tester, listedKey), 1);
    });

    for (final direction in TextDirection.values) {
      testWidgets('draws an unlisted glyph as drawn under ${direction.name}', (
        tester,
      ) async {
        await tester.pumpWidget(_icon(StratumIcons.bell, otherKey, direction));
        expect(_paintedScaleX(tester, otherKey), 1);
      });
    }
  });

  group('right-to-left text inside a left-to-right page', () {
    testWidgets('flips only the listed glyph inside that part', (tester) async {
      const insideKey = ValueKey('inside');
      const outsideKey = ValueKey('outside');
      const insideOtherKey = ValueKey('insideOther');
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              Icon(StratumIcons.arrowLeft, key: outsideKey),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Column(
                  children: [
                    Icon(StratumIcons.arrowLeft, key: insideKey),
                    Icon(StratumIcons.bell, key: insideOtherKey),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
      expect(_paintedScaleX(tester, outsideKey), 1);
      expect(_paintedScaleX(tester, insideKey), -1);
      expect(_paintedScaleX(tester, insideOtherKey), 1);
    });

    testWidgets('leaves a listed glyph unflipped in a left-to-right part '
        'inside a right-to-left page', (tester) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.rtl,
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Icon(StratumIcons.arrowLeft, key: listedKey),
          ),
        ),
      );
      expect(_paintedScaleX(tester, listedKey), 1);
    });
  });
}
