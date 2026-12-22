import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/barcode.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/barcode_painter.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code_painter.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _data = 'STRATUM-42';
const _brandColor = Color(0xFFFF00FF);
const _barcodeWidth = 320.0;
const _sampleStep = 0.5;

/// A theme set whose dark data repaints every neutral and brand shade in a
/// brand color, so a code that read the current theme would draw it.
StratumThemeSet get _brandedSet {
  final palette = StratumPaletteTokens.fromMap({
    for (final MapEntry(:key, :value) in defaultThemeConfig.palette.entries)
      key: key.startsWith('neutral.') || key.startsWith('brand.')
          ? _brandColor
          : value,
  });
  return StratumThemeSet(
    light: defaultThemeSet.light,
    dark: defaultThemeSet.light.copyWith(palette: palette),
  );
}

Widget _host(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  StratumThemeSet? themes,
  TextDirection direction = TextDirection.ltr,
}) => MediaQuery(
  data: const MediaQueryData(),
  child: StratumThemeApplication(
    themes: themes ?? defaultThemeSet,
    themeMode: mode,
    child: Directionality(
      textDirection: direction,
      child: Center(
        child: SizedBox(width: _barcodeWidth, child: child),
      ),
    ),
  ),
);

Finder get _qrGlyph => find.byWidgetPredicate(
  (widget) => widget is CustomPaint && widget.painter is QrCodePainter,
);
Finder get _barGlyph => find.byWidgetPredicate(
  (widget) => widget is CustomPaint && widget.painter is BarcodePainter,
);

/// What a glyph paints: where it is moved and scaled to, its color, and a
/// sampled grid of which points of its path are filled.
class _Painted {
  const new(this.origin, this.scale, this.color, this.fill);

  final Offset origin;
  final Offset scale;
  final Color color;
  final String fill;
}

_Painted _painted(WidgetTester tester, Finder glyph) {
  var origin = Offset.zero;
  var scale = const Offset(1, 1);
  late Path path;
  late Paint paint;
  expect(
    tester.renderObject(glyph),
    paints..everything((method, arguments) {
      switch (method) {
        case #translate:
          origin = Offset(arguments[0] as double, arguments[1] as double);
        case #scale:
          final sx = arguments[0] as double;
          scale = Offset(sx, arguments[1] as double? ?? sx);
        case #drawPath:
          path = arguments[0] as Path;
          paint = arguments[1] as Paint;
      }
      return true;
    }),
  );
  return _Painted(origin, scale, paint.color, _sampled(path));
}

String _sampled(Path path) {
  final bounds = path.getBounds();
  final fill = StringBuffer();
  for (
    var y = bounds.top + _sampleStep / 2;
    y < bounds.bottom;
    y += _sampleStep
  ) {
    for (
      var x = bounds.left + _sampleStep / 2;
      x < bounds.right;
      x += _sampleStep
    ) {
      fill.write(path.contains(Offset(x, y)) ? '1' : '0');
    }
    fill.write('\n');
  }
  return '$bounds\n$fill';
}

/// The fill of the white card: the color of the outermost styled box of
/// [code].
Color? _cardFill(WidgetTester tester, Finder code) =>
    (tester
                .widget<DecoratedBox>(
                  find
                      .descendant(of: code, matching: find.byType(DecoratedBox))
                      .first,
                )
                .decoration
            as StyleDecoration)
        .color;

Matrix4 _toScreen(WidgetTester tester, Finder glyph) =>
    tester.renderObject(glyph).getTransformTo(null);

void _expectSamePainted(_Painted rtl, _Painted ltr) {
  expect(rtl.origin, ltr.origin);
  expect(rtl.scale, ltr.scale);
  expect(rtl.color, ltr.color);
  expect(rtl.fill, ltr.fill);
}

void main() {
  group('code colors', () {
    testWidgets('colors stay fixed under the dark theme and a brand color for '
        'a QR code', (tester) async {
      final light = defaultThemeSet.light;
      await tester.pumpWidget(
        _host(
          const StratumQrCode(data: _data),
          mode: ThemeMode.dark,
          themes: _brandedSet,
        ),
      );

      expect(
        _painted(tester, _qrGlyph).color.toARGB32(),
        light.palette.neutral.c950.toARGB32(),
      );
      expect(
        _cardFill(tester, find.byType(StratumQrCode)),
        light.transparent.white.p100,
      );
    });

    testWidgets('colors stay fixed under the dark theme and a brand color for '
        'a barcode', (tester) async {
      final light = defaultThemeSet.light;
      await tester.pumpWidget(
        _host(
          const StratumBarcode(data: _data),
          mode: ThemeMode.dark,
          themes: _brandedSet,
        ),
      );

      expect(
        _painted(tester, _barGlyph).color.toARGB32(),
        light.palette.neutral.c950.toARGB32(),
      );
      expect(
        _cardFill(tester, find.byType(StratumBarcode)),
        light.transparent.white.p100,
      );
    });
  });

  group('code direction', () {
    for (final (name, code, glyph) in <(String, Widget, Finder)>[
      ('QR code', const StratumQrCode(data: _data), _qrGlyph),
      ('barcode', const StratumBarcode(data: _data), _barGlyph),
    ]) {
      testWidgets('the glyph draws the same under right-to-left: $name', (
        tester,
      ) async {
        await tester.pumpWidget(_host(code));
        final ltr = _painted(tester, glyph);
        final ltrRect = tester.getRect(glyph);
        final ltrToScreen = _toScreen(tester, glyph);

        await tester.pumpWidget(_host(code, direction: TextDirection.rtl));

        _expectSamePainted(_painted(tester, glyph), ltr);
        expect(tester.getRect(glyph), ltrRect);
        expect(_toScreen(tester, glyph), ltrToScreen);
      });
    }

    for (final (name, code, glyph) in <(String, Widget, Finder)>[
      (
        'QR code',
        StratumQrCode(data: _data, expired: true, onRefreshPressed: () {}),
        _qrGlyph,
      ),
      (
        'barcode',
        StratumBarcode(data: _data, expired: true, onRefreshPressed: () {}),
        _barGlyph,
      ),
    ]) {
      testWidgets("an expired code's button and text mirror under "
          'right-to-left: $name', (tester) async {
        final icon = find.byIcon(PhosphorIconsRegular.arrowClockwise);
        final label = find.text('Refresh');
        await tester.pumpWidget(_host(code));
        await tester.pumpAndSettle();
        expect(tester.getCenter(icon).dx, lessThan(tester.getCenter(label).dx));
        final ltrGlyph = tester.getRect(glyph);

        await tester.pumpWidget(_host(code, direction: TextDirection.rtl));
        await tester.pumpAndSettle();

        expect(find.byType(StratumButton), findsOneWidget);
        expect(
          tester.getCenter(icon).dx,
          greaterThan(tester.getCenter(label).dx),
        );
        expect(tester.getRect(glyph), ltrGlyph);
      });
    }
  });
}
