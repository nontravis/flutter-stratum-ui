import 'package:flutter/foundation.dart' hide IterableFilter;
import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/common/model/icon_logo/stratum_artwork.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_bank_logos.g.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_circle_flags.g.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/generated/stratum_rectangle_flags.g.dart';
import 'package:flutter_stratum_ui/src/components/display/icon_logo/stratum_artwork_image.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:vector_graphics/vector_graphics_compat.dart';

import '../../common/fakes/assertion_matchers.dart';
import '../../common/fakes/fake_stratum_theme.dart';

const _big = 240.0;
const _edgeSide = 64.0;
const _minEdgePartial = 60;
const _ringColorOf = 0.9;
const _channelTolerance = 3;

final GlobalKey _boundary = GlobalKey();

Widget _drawn(Widget child) => RepaintBoundary(key: _boundary, child: child);

Widget _highContrastHost(Widget child) => StratumThemeApplication(
  themes: defaultThemeSet,
  themeMode: ThemeMode.light,
  highContrast: StratumHighContrastMode.on,
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: Center(child: child),
  ),
);

Widget _pageHost(Widget child, StratumThemeData theme) => themedHost(
  ColoredBox(
    color: theme.color.background.defaults.normal,
    child: DefaultTextStyle(
      style: TextStyle(color: theme.color.text.defaults.primary),
      child: child,
    ),
  ),
  theme: theme,
);

Widget _localized(Widget child, Locale locale) => Localizations(
  locale: locale,
  delegates: const [DefaultWidgetsLocalizations.delegate],
  child: child,
);

Widget _row(Widget art) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [art, const Text('Thailand')],
);

Future<Uint8List> _pixels(WidgetTester tester) async {
  final bytes = await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_boundary),
    );
    final image = await boundary.toImage();
    final data = await image.toByteData();
    image.dispose();
    return data!.buffer.asUint8List();
  });
  return bytes!;
}

List<int> _at(Uint8List pixels, int x, int y, {int width = 240}) {
  final i = (y * width + x) * 4;
  return [pixels[i], pixels[i + 1], pixels[i + 2], pixels[i + 3]];
}

Matcher _closeTo(List<int> expected) => predicate<List<int>>((actual) {
  for (var i = 0; i < 4; i++) {
    if ((actual[i] - expected[i]).abs() > _channelTolerance) return false;
  }
  return true;
}, 'within $_channelTolerance of $expected per channel');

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

List<String> _labels(WidgetTester tester) => [
  for (final node in _semanticsNodes(tester))
    if (node.label.isNotEmpty) node.label,
];

Future<Uint8List> _drawnPixels(
  WidgetTester tester,
  StratumArtwork artwork, {
  TextDirection direction = TextDirection.ltr,
  Widget Function(Widget child)? around,
  StratumThemeData? theme,
}) async {
  final art = _drawn(StratumArtworkImage(artwork, size: _big));
  await tester.pumpWidget(
    themedHost(
      around == null ? art : around(art),
      theme: theme,
      textDirection: direction,
    ),
  );
  return _pixels(tester);
}

void main() {
  group('StratumArtworkImage', () {
    testWidgets('draws its artwork as vector paths, so a scaled or high '
        'pixel-ratio screen keeps it sharp', (tester) async {
      await tester.pumpWidget(
        themedHost(
          Transform.scale(
            scale: 3,
            child: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context).copyWith(devicePixelRatio: 1),
                child: const StratumArtworkImage(StratumBankLogos.kbank),
              ),
            ),
          ),
        ),
      );

      expect(
        tester.widget<VectorGraphic>(find.byType(VectorGraphic)).strategy,
        RenderingStrategy.picture,
      );
    });

    testWidgets('a flag or logo with no size draws at 24 px', (tester) async {
      for (final artwork in [
        StratumCircleFlags.thailand,
        StratumRectangleFlags.thailand,
        StratumBankLogos.kbank,
      ]) {
        await tester.pumpWidget(themedHost(StratumArtworkImage(artwork)));

        expect(
          tester.getSize(find.byType(StratumArtworkImage)),
          const Size(24, 24),
          reason: artwork.name,
        );
      }
    });

    testWidgets('a flag or logo scales to the size its caller sets', (
      tester,
    ) async {
      await tester.pumpWidget(
        themedHost(
          const StratumArtworkImage(StratumCircleFlags.thailand, size: 40),
        ),
      );

      expect(
        tester.getSize(find.byType(StratumArtworkImage)),
        const Size(40, 40),
      );
    });

    testWidgets('text scale: twice the text size keeps the size, no overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: themedHost(
            const StratumArtworkImage(StratumCircleFlags.thailand),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(StratumArtworkImage)),
        const Size(24, 24),
      );
    });

    testWidgets('right-to-left text draws the flag as left-to-right does', (
      tester,
    ) async {
      final ltr = await _drawnPixels(tester, StratumCircleFlags.france);
      final rtl = await _drawnPixels(
        tester,
        StratumCircleFlags.france,
        direction: TextDirection.rtl,
      );

      expect(rtl, ltr);
      final left = _at(ltr, 60, 120);
      final right = _at(ltr, 180, 120);
      expect(left[2], greaterThan(left[0]), reason: 'blue band on the left');
      expect(right[0], greaterThan(right[2]), reason: 'red band on the right');
    });

    testWidgets('a nearer icon theme leaves the artwork unchanged', (
      tester,
    ) async {
      final plain = await _drawnPixels(tester, StratumCircleFlags.france);
      final themed = await _drawnPixels(
        tester,
        StratumCircleFlags.france,
        around: (child) => IconTheme(
          data: const IconThemeData(
            color: Color(0xFFFF00FF),
            size: 64,
            opacity: 0.3,
          ),
          child: child,
        ),
      );

      expect(themed, plain);

      await tester.pumpWidget(
        themedHost(
          const IconTheme(
            data: IconThemeData(color: Color(0xFFFF00FF), size: 64),
            child: StratumArtworkImage(StratumCircleFlags.france),
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(StratumArtworkImage)),
        const Size(24, 24),
      );
    });

    testWidgets(
      'an icon theme color in right-to-left text keeps the flag as is',
      (tester) async {
        final plain = await _drawnPixels(tester, StratumCircleFlags.france);
        final both = await _drawnPixels(
          tester,
          StratumCircleFlags.france,
          direction: TextDirection.rtl,
          around: (child) => IconTheme(
            data: const IconThemeData(color: Color(0xFFFF00FF)),
            child: child,
          ),
        );

        expect(both, plain);
      },
    );

    testWidgets('the artwork draws in the first frame it is mounted in', (
      tester,
    ) async {
      for (final artwork in [
        StratumCircleFlags.thailand,
        StratumRectangleFlags.thailand,
        StratumBankLogos.kbank,
      ]) {
        var mounted = false;
        late StateSetter update;
        await tester.pumpWidget(
          themedHost(
            StatefulBuilder(
              key: UniqueKey(),
              builder: (context, setState) {
                update = setState;
                return _drawn(
                  mounted
                      ? StratumArtworkImage(artwork, size: _big)
                      : const SizedBox(width: _big, height: _big),
                );
              },
            ),
          ),
        );
        update(() => mounted = true);
        await tester.pump();

        expect(
          _at(await _pixels(tester), 120, 120)[3],
          255,
          reason: artwork.name,
        );
      }
    });

    testWidgets("a circle flag's round edge is anti-aliased", (tester) async {
      for (final artwork in [
        StratumCircleFlags.thailand,
        StratumCircleFlags.france,
      ]) {
        await tester.pumpWidget(
          themedHost(_drawn(StratumArtworkImage(artwork, size: _edgeSide))),
        );
        final pixels = await _pixels(tester);

        var partial = 0;
        for (var i = 3; i < pixels.length; i += 4) {
          if (pixels[i] > 0 && pixels[i] < 255) partial++;
        }
        expect(partial, greaterThan(_minEdgePartial), reason: artwork.name);
      }
    });

    test('an empty text prop asserts in debug builds', () {
      expect(
        () =>
            StratumArtworkImage(StratumCircleFlags.thailand, semanticLabel: ''),
        throwsAssertionNaming('StratumArtworkImage.semanticLabel'),
      );
    });

    for (final (locale, name) in [
      (const Locale('en'), 'Thailand'),
      (const Locale('th'), 'ไทย'),
    ]) {
      testWidgets('an unlabeled artwork reads its built-in name in '
          '${locale.languageCode}', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          _localized(
            themedHost(const StratumArtworkImage(StratumCircleFlags.thailand)),
            locale,
          ),
        );

        expect(
          tester.getSemantics(find.bySemanticsLabel(name)),
          matchesSemantics(label: name, isImage: true),
        );
        handle.dispose();
      });
    }

    testWidgets('an unlabeled artwork re-reads its name when the locale '
        'switches from en to th', (tester) async {
      final handle = tester.ensureSemantics();
      final art = themedHost(
        const StratumArtworkImage(StratumCircleFlags.thailand),
      );
      await tester.pumpWidget(_localized(art, const Locale('en')));
      expect(_labels(tester), ['Thailand']);

      await tester.pumpWidget(_localized(art, const Locale('th')));
      await tester.pump();

      expect(_labels(tester), ['ไทย']);
      handle.dispose();
    });

    testWidgets('an unlabeled artwork with no Localizations ancestor reads its '
        'name in the platform locale', (tester) async {
      final handle = tester.ensureSemantics();
      tester.platformDispatcher.localeTestValue = const Locale('th');
      addTearDown(tester.platformDispatcher.clearLocaleTestValue);
      await tester.pumpWidget(
        themedHost(const StratumArtworkImage(StratumCircleFlags.thailand)),
      );

      expect(_labels(tester), ['ไทย']);
      handle.dispose();
    });

    testWidgets('a decorative artwork adds no node', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          _row(
            const StratumArtworkImage.decorative(StratumCircleFlags.thailand),
          ),
        ),
      );

      expect(_labels(tester), ['Thailand']);
      expect(find.semantics.byFlag(SemanticsFlag.isImage), findsNothing);
      handle.dispose();
    });

    testWidgets('a labeled artwork reads as an image with its label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumArtworkImage(
            StratumCircleFlags.thailand,
            semanticLabel: 'Thailand',
          ),
        ),
      );

      expect(
        tester.getSemantics(find.bySemanticsLabel('Thailand')),
        matchesSemantics(label: 'Thailand', isImage: true),
      );
      handle.dispose();
    });

    testWidgets('a caller label replaces the built-in name', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        themedHost(
          const StratumArtworkImage(
            StratumCircleFlags.thailand,
            semanticLabel: 'Pay with',
          ),
        ),
      );

      expect(_labels(tester), ['Pay with']);
      handle.dispose();
    });

    testWidgets(
      'screen reader: a labeled artwork is an image, a decorative one silent',
      (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(
          themedHost(
            const StratumArtworkImage(
              StratumBankLogos.kbank,
              semanticLabel: 'Kasikornbank',
            ),
          ),
        );
        final labeled = _semanticsNodes(tester).length;
        expect(
          tester.getSemantics(find.bySemanticsLabel('Kasikornbank')),
          matchesSemantics(label: 'Kasikornbank', isImage: true),
        );

        await tester.pumpWidget(
          themedHost(
            const StratumArtworkImage.decorative(StratumBankLogos.kbank),
          ),
        );

        expect(_labels(tester), isEmpty);
        expect(_semanticsNodes(tester).length, lessThan(labeled));
        handle.dispose();
      },
    );

    testWidgets(
      'contrast and labels: exception, own widget replaces the artwork',
      (tester) async {
        final handle = tester.ensureSemantics();
        final theme = defaultThemeSet.light;
        await tester.pumpWidget(
          _pageHost(
            _row(
              const StratumArtworkImage(
                StratumCircleFlags.thailand,
                semanticLabel: 'Thailand',
              ),
            ),
            theme,
          ),
        );
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        await tester.pumpWidget(
          _pageHost(
            _row(const SizedBox(key: ValueKey('own'), width: 24, height: 24)),
            theme,
          ),
        );

        expect(find.byType(StratumArtworkImage), findsNothing);
        expect(find.byKey(const ValueKey('own')), findsOneWidget);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      },
    );

    testWidgets(
      'contrast in every theme: exception, own widget replaces the artwork',
      (tester) async {
        final handle = tester.ensureSemantics();
        final themes = [
          defaultThemeSet.light,
          defaultThemeSet.dark,
          defaultThemeSet.highContrastLight,
          defaultThemeSet.highContrastDark,
        ].nonNulls;
        for (final theme in themes) {
          await tester.pumpWidget(
            _pageHost(
              _row(const StratumArtworkImage(StratumBankLogos.kbank)),
              theme,
            ),
          );
          await tester.pumpAndSettle();
          await expectLater(tester, meetsGuideline(textContrastGuideline));

          await tester.pumpWidget(
            _pageHost(
              _row(const SizedBox(key: ValueKey('own'), width: 24, height: 24)),
              theme,
            ),
          );
          await tester.pumpAndSettle();
          expect(find.byType(StratumArtworkImage), findsNothing);
          expect(find.byKey(const ValueKey('own')), findsOneWidget);
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        handle.dispose();
      },
    );

    testWidgets(
      'color-only meaning: a labeled artwork keeps its label, high contrast',
      (tester) async {
        final handle = tester.ensureSemantics();
        final plain = await _drawnPixels(tester, StratumCircleFlags.france);
        await tester.pumpWidget(
          _highContrastHost(
            _drawn(
              const StratumArtworkImage(
                StratumCircleFlags.france,
                size: _big,
                semanticLabel: 'France',
              ),
            ),
          ),
        );

        expect(
          tester.getSemantics(find.bySemanticsLabel('France')),
          matchesSemantics(label: 'France', isImage: true),
        );
        expect(await _pixels(tester), plain);
        handle.dispose();
      },
    );

    testWidgets(
      'theme look: artwork colors match under two themes whose tokens differ',
      (tester) async {
        final light = defaultThemeSet.light;
        final dark = defaultThemeSet.dark!;
        expect(
          light.color.background.defaults.normal,
          isNot(dark.color.background.defaults.normal),
        );

        for (final artwork in [
          StratumCircleFlags.france,
          StratumRectangleFlags.france,
          StratumBankLogos.kbank,
        ]) {
          final underLight = await _drawnPixels(tester, artwork, theme: light);
          final underDark = await _drawnPixels(tester, artwork, theme: dark);

          expect(underDark, underLight, reason: artwork.name);
          expect(_at(underLight, 120, 120)[3], 255, reason: artwork.name);
        }
      },
    );

    testWidgets(
      'the flag frame and the bank tile draw the same under each theme '
      'of defaultThemeSet',
      (tester) async {
        final themes = [
          defaultThemeSet.light,
          defaultThemeSet.dark,
          defaultThemeSet.highContrastLight,
          defaultThemeSet.highContrastDark,
        ].nonNulls;
        List<int>? ring;
        List<int>? tile;
        for (final theme in themes) {
          final flag = await _drawnPixels(
            tester,
            StratumCircleFlags.thailand,
            theme: theme,
          );
          final inner = _at(flag, 60, 120);
          final onRing = _at(flag, 2, 120);
          expect(
            onRing,
            _closeTo([
              for (final c in inner.take(3)) (c * _ringColorOf).round(),
              255,
            ]),
          );
          ring ??= onRing;
          expect(onRing, ring);

          final bank = await _drawnPixels(
            tester,
            StratumBankLogos.kbank,
            theme: theme,
          );
          final corner = _at(bank, 24, 24);
          expect(corner[3], 255);
          tile ??= corner;
          expect(corner, tile);
        }
      },
    );
  });
}
