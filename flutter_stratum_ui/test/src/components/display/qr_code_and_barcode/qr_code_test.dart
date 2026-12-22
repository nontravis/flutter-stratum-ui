import 'package:flutter_stratum_ui/src/components/common/style/style_decoration.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_engine.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_state_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code_painter.dart';
import 'package:flutter_stratum_ui/src/components/feedback/square_skeleton/square_skeleton.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'expired_blur_probe.dart';

const _data = 'https://example.com/ticket/42';
const _quietModules = 4;

Widget _host(
  Widget child, {
  ThemeMode mode = ThemeMode.light,
  double textScale = 1,
}) => MediaQuery(
  data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
  child: StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: mode,
    child: Directionality(textDirection: TextDirection.ltr, child: child),
  ),
);

Finder get _glyph => find.byWidgetPredicate(
  (widget) => widget is CustomPaint && widget.painter is QrCodePainter,
);
Finder get _frame => find.byType(CodeStateFrame);
Finder get _expiredText => find.text('Code expired');
Finder get _errorText => find.text("Can't show code");

StratumTheme _lightTheme(WidgetTester tester) => StratumTheme.of(
  tester.element(find.byType(StratumQrCode)),
  themeMode: ThemeMode.light,
);

/// What the glyph paints: the one path of the matrix in module units, the
/// origin and module size it is moved and scaled to, and its paint.
class _Painted {
  const new(this.path, this.paint, this.origin, this.module);

  final Path path;
  final Paint paint;
  final Offset origin;
  final double module;
}

_Painted _painted(WidgetTester tester) {
  Offset? origin;
  double? module;
  Path? path;
  Paint? paint;
  expect(
    tester.renderObject(_glyph),
    paints..everything((method, arguments) {
      switch (method) {
        case #translate:
          origin = Offset(arguments[0] as double, arguments[1] as double);
        case #scale:
          module = arguments[0] as double;
        case #drawPath:
          path = arguments[0] as Path;
          paint = arguments[1] as Paint;
      }
      return true;
    }),
  );
  return _Painted(path!, paint!, origin!, module!);
}

/// The size [finder] shows on screen, after any scale an ancestor applies.
Size _shown(WidgetTester tester, Finder finder) => Size(
  tester.getBottomRight(finder).dx - tester.getTopLeft(finder).dx,
  tester.getBottomRight(finder).dy - tester.getTopLeft(finder).dy,
);

StyleDecoration _card(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find
                  .descendant(
                    of: find.byType(StratumQrCode),
                    matching: find.byType(DecoratedBox),
                  )
                  .first,
            )
            .decoration
        as StyleDecoration;

void main() {
  group('StratumQrCode', () {
    testWidgets('draws the matrix of the data', (tester) async {
      await tester.pumpWidget(_host(const StratumQrCode(data: _data)));

      final matrix = qrMatrixOf(_data, hasLogo: false)!;
      final drawn = _painted(tester);
      for (var y = 0; y < matrix.size; y++) {
        for (var x = 0; x < matrix.size; x++) {
          expect(
            drawn.path.contains(Offset(x + 0.5, y + 0.5)),
            matrix.isDark(x, y),
            reason: 'module ($x, $y)',
          );
        }
      }
    });

    for (final (name, data) in <(String, String?)>[
      ('null data', null),
      ('empty data', ''),
      ('data longer than a code holds', 'a' * 5000),
    ]) {
      testWidgets('unfit data shows the error look and never throws: $name', (
        tester,
      ) async {
        await tester.pumpWidget(_host(StratumQrCode(data: data)));

        expect(tester.takeException(), isNull);
        expect(_errorText, findsOneWidget);
        expect(_glyph, findsNothing);
      });
    }

    testWidgets('sits on a card with the theme radius and its quiet zone', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const StratumQrCode(data: _data)));

      expect(
        _card(tester).borderRadius,
        BorderRadius.circular(_lightTheme(tester).radius.lg),
      );

      final matrix = qrMatrixOf(_data, hasLogo: false)!;
      final drawn = _painted(tester);
      final side = tester.getSize(_glyph).shortestSide;
      expect(
        drawn.module,
        closeTo(side / (matrix.size + 2 * _quietModules), 1e-9),
      );
      expect(drawn.origin.dx, closeTo(_quietModules * drawn.module, 1e-9));
      expect(drawn.origin.dy, closeTo(_quietModules * drawn.module, 1e-9));
      expect(
        drawn.path.getBounds(),
        Rect.fromLTWH(0, 0, matrix.size.toDouble(), matrix.size.toDouble()),
      );
    });

    testWidgets('card keeps its color under the dark theme', (tester) async {
      await tester.pumpWidget(
        _host(const StratumQrCode(data: _data), mode: ThemeMode.dark),
      );

      final light = _lightTheme(tester);
      expect(_card(tester).color, light.transparent.white.p100);
      expect(
        _painted(tester).paint.color.toARGB32(),
        light.palette.neutral.c950.toARGB32(),
      );
    });

    testWidgets('default size is a 200 px square', (tester) async {
      await tester.pumpWidget(_host(const StratumQrCode(data: _data)));

      expect(tester.getSize(_frame), const Size(200, 200));
    });

    testWidgets('custom size sets both sides', (tester) async {
      await tester.pumpWidget(
        _host(const StratumQrCode(data: _data, customSize: 160)),
      );

      expect(tester.getSize(_frame), const Size(160, 160));
    });

    testWidgets('custom size below the floor draws at the floor', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const StratumQrCode(data: _data, customSize: 80)),
      );

      expect(tester.getSize(_frame), const Size(120, 120));
    });

    testWidgets('keeps its size in a list row', (tester) async {
      await tester.pumpWidget(
        _host(ListView(children: const [StratumQrCode(data: _data)])),
      );

      expect(tester.getSize(_frame), const Size(200, 200));
    });

    testWidgets("stays inside a dialog's bounds", (tester) async {
      await tester.pumpWidget(
        _host(
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: const IntrinsicWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [StratumQrCode(data: _data)],
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final card = _shown(tester, _frame);
      expect(card.width, lessThanOrEqualTo(150));
      expect(card.height, card.width);
    });

    for (final width in [150.0, 100.0]) {
      for (final textScale in [1.0, 2.0]) {
        testWidgets('expired look keeps its Refresh button and text at their '
            'size in a ${width.toInt()} px parent at text scale $textScale', (
          tester,
        ) async {
          await tester.pumpWidget(
            _host(
              Center(
                child: SizedBox(
                  width: width,
                  child: StratumQrCode(
                    data: _data,
                    expired: true,
                    onRefreshPressed: () {},
                  ),
                ),
              ),
              textScale: textScale,
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          for (final finder in [find.byType(StratumButton), _expiredText]) {
            expect(_shown(tester, finder), tester.getSize(finder));
          }
          final button = _shown(tester, find.byType(StratumButton));
          expect(button.width, greaterThanOrEqualTo(48));
          expect(button.height, greaterThanOrEqualTo(48));
        });
      }
    }

    testWidgets('rebuild with the same data does not re-encode', (
      tester,
    ) async {
      QrMatrix drawnMatrix() =>
          (tester.widget<CustomPaint>(_glyph).painter! as QrCodePainter).matrix;

      await tester.pumpWidget(_host(const StratumQrCode(data: _data)));
      final first = drawnMatrix();
      await tester.pumpWidget(
        _host(const StratumQrCode(data: _data, customSize: 160)),
      );

      expect(drawnMatrix(), same(first));
      expect(first, same(qrMatrixOf(_data, hasLogo: false)));
    });

    testWidgets('two paints of one matrix build its path once', (tester) async {
      await tester.pumpWidget(_host(const StratumQrCode(data: _data)));
      final first = _painted(tester).path;
      await tester.pumpWidget(
        _host(const StratumQrCode(data: _data, customSize: 160)),
      );

      expect(_painted(tester).path, same(first));
    });

    testWidgets('paints its glyph on its own layer', (tester) async {
      await tester.pumpWidget(_host(const StratumQrCode(data: _data)));

      expect(tester.renderObject(_glyph).parent!.isRepaintBoundary, isTrue);
    });

    test('a custom size that is not finite stops a debug build', () {
      expect(() => StratumQrCode(customSize: double.nan), throwsAssertionError);
      expect(
        () => StratumQrCode(customSize: double.infinity),
        throwsAssertionError,
      );
    });

    for (final (name, data, customSize) in [
      ('the default size', _data, null),
      ('a large version in a small card', 'x' * 1500, 120.0),
    ]) {
      testWidgets('expired code is blurred by at least one module width at '
          '$name', (tester) async {
        await tester.pumpWidget(
          _host(
            Center(
              child: StratumQrCode(
                data: data,
                expired: true,
                customSize: customSize,
              ),
            ),
          ),
        );

        final blur = find.byType(ExpiredCodeBlur);
        expect(find.descendant(of: blur, matching: _glyph), findsOneWidget);
        final matrix = qrMatrixOf(data, hasLogo: false)!;
        final module =
            tester.getSize(_glyph).width / (matrix.size + 2 * _quietModules);
        expect(expectExpiredBlurPainted(tester), greaterThanOrEqualTo(module));
      });
    }

    testWidgets('loading wins over unfit data and expired dims the code', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const StratumQrCode(loading: true)));

      expect(find.byType(StratumSquareSkeleton), findsOneWidget);
      expect(_errorText, findsNothing);

      await tester.pumpWidget(
        _host(const StratumQrCode(data: _data, expired: true)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Code expired'), findsOneWidget);
      expect(_glyph, findsOneWidget);
    });
  });
}
