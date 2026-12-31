import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_engine.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code_painter.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../themes/guarded_picture_fixtures.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

const _data = 'https://example.com/ticket/42';
const _paddingModules = 1;
const _logoShare = 0.2;
const _versionOneLogoShare = 0.1;

Widget _host(Widget child) => MediaQuery(
  data: const MediaQueryData(),
  child: StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: Directionality(textDirection: TextDirection.ltr, child: child),
  ),
);

Finder get _glyph => find.byWidgetPredicate(
  (widget) => widget is CustomPaint && widget.painter is QrCodePainter,
);

Path _painted(WidgetTester tester) {
  Path? path;
  expect(
    tester.renderObject(_glyph),
    paints..everything((method, arguments) {
      if (method == #drawPath) path = arguments[0] as Path;
      return true;
    }),
  );
  return path!;
}

void main() {
  group('StratumQrCode logo', () {
    testWidgets('logo sits at the center and its padding holds no module', (
      tester,
    ) async {
      final logo = ReadyPicture(
        await pictureOf(tester, width: 400, height: 400),
      );
      await tester.pumpWidget(_host(StratumQrCode(data: _data, logo: logo)));

      final shown = find.byType(Image);
      expect(shown, findsOneWidget);
      expect(tester.getCenter(shown), tester.getCenter(_glyph));

      final matrix = qrMatrixOf(_data, hasLogo: true)!;
      final side = tester.getSize(_glyph).shortestSide;
      final module = side / (matrix.size + 2 * qrQuietModules);
      final padded = Rect.fromCenter(
        center: tester.getCenter(shown) - tester.getTopLeft(_glyph),
        width: tester.getSize(shown).width,
        height: tester.getSize(shown).height,
      ).inflate(_paddingModules * module);
      final path = _painted(tester);
      var skipped = 0;
      for (var y = 0; y < matrix.size; y++) {
        for (var x = 0; x < matrix.size; x++) {
          final cell = Rect.fromLTWH(
            (x + qrQuietModules) * module,
            (y + qrQuietModules) * module,
            module,
            module,
          );
          final underLogo = cell.overlaps(padded);
          if (underLogo && matrix.isDark(x, y)) skipped++;
          expect(
            path.contains(Offset(x + 0.5, y + 0.5)),
            matrix.isDark(x, y) && !underLogo,
            reason: 'module ($x, $y)',
          );
        }
      }
      expect(skipped, greaterThan(0));
    });

    testWidgets('a logo takes 40 px of a 200 px card', (tester) async {
      final logo = ReadyPicture(
        await pictureOf(tester, width: 400, height: 400),
      );
      await tester.pumpWidget(
        _host(
          Center(
            child: StratumQrCode(data: _data, logo: logo),
          ),
        ),
      );

      expect(tester.getSize(_glyph), const Size.square(200));
      final shown = tester.getSize(find.byType(Image));
      expect(shown.width, closeTo(40, 1e-6));
      expect(shown.height, closeTo(40, 1e-6));
    });

    testWidgets('a logo over the cap shrinks to the cap', (tester) async {
      final logo = ReadyPicture(
        await pictureOf(tester, width: 400, height: 400),
      );
      await tester.pumpWidget(_host(StratumQrCode(data: _data, logo: logo)));

      final side = tester.getSize(_glyph).shortestSide;
      final cap = _logoShare * side;
      expect(tester.getSize(find.byType(Image)).width, closeTo(cap, 1e-6));
      expect(tester.getSize(find.byType(Image)).height, closeTo(cap, 1e-6));
    });

    testWidgets('a version 1 logo shrinks to its lower cap', (tester) async {
      final logo = ReadyPicture(
        await pictureOf(tester, width: 400, height: 400),
      );
      await tester.pumpWidget(_host(StratumQrCode(data: 'a', logo: logo)));

      final matrix = qrMatrixOf('a', hasLogo: true)!;
      expect(matrix.size, 21);
      final side = tester.getSize(_glyph).shortestSide;
      expect(
        tester.getSize(find.byType(Image)).width,
        closeTo(_versionOneLogoShare * side, 1e-6),
      );
    });

    testWidgets('a logo over the decode budget is never decoded and the code '
        'draws without it', (tester) async {
      var grants = 0;
      final logo = overBudgetPicture(onGranted: () => grants++);

      await tester.pumpWidget(_host(StratumQrCode(data: _data, logo: logo)));
      await letPicturesLoad(tester);

      expect(grants, 0);
      expect(find.byType(RawImage), findsNothing);
      expect(_painted(tester).getBounds().isEmpty, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      "an app's evict of the logo reaches the picture the code drew",
      (tester) async {
        final logo = ReadyPicture(await pictureOf(tester));
        await tester.pumpWidget(_host(StratumQrCode(data: _data, logo: logo)));

        expect(await logo.evict(), isTrue);
      },
    );

    testWidgets('a logo raises the encode level', (tester) async {
      final logo = ReadyPicture(await pictureOf(tester));
      QrMatrix drawnMatrix() =>
          (tester.widget<CustomPaint>(_glyph).painter! as QrCodePainter).matrix;

      await tester.pumpWidget(_host(StratumQrCode(data: _data, logo: logo)));
      expect(drawnMatrix(), same(qrMatrixOf(_data, hasLogo: true)));

      await tester.pumpWidget(_host(const StratumQrCode(data: _data)));
      expect(drawnMatrix(), same(qrMatrixOf(_data, hasLogo: false)));
      expect(find.byType(Image), findsNothing);
    });
  });
}
