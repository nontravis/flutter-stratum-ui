import 'dart:math' as math;

import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/barcode.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/barcode_painter.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_state_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code_painter.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const _data = 'STRATUM-42';
const _longThai =
    'รหัสนี้หมดอายุแล้วกรุณากดปุ่มรีเฟรชเพื่อขอรหัสใหม่อีกครั้งนะคะ';

Widget _host(Widget child, {double textScale = 1}) => MediaQuery(
  data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
  child: StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Center(child: SizedBox(width: 400, child: child)),
    ),
  ),
);

Finder _glyphOf<P extends CustomPainter>() => find.byWidgetPredicate(
  (widget) => widget is CustomPaint && widget.painter is P,
);

Finder get _stateContent => find.byWidgetPredicate(
  (widget) => widget.runtimeType.toString() == '_StateContent',
);

/// The height the state content takes: from its icon to [last], plus the
/// paddings around them.
double _contentHeight(WidgetTester tester, Finder last) {
  final theme = StratumTheme.of(
    tester.element(find.byType(StratumQrCode)),
    themeMode: ThemeMode.light,
  );
  return tester.getBottomLeft(last).dy -
      tester.getTopLeft(find.byType(Icon).first).dy +
      2 * (theme.space.sm + theme.space.xs2);
}

void main() {
  group('code size', () {
    for (final (name, customSize, side) in <(String, double, double)>[
      ('custom size sets the card square', 160, 160),
      ('a custom size below the floor draws the floor', 80, 120),
    ]) {
      testWidgets('custom size sets the QR card square or the floor: $name', (
        tester,
      ) async {
        await tester.pumpWidget(
          _host(StratumQrCode(data: _data, customSize: customSize)),
        );

        expect(tester.getSize(find.byType(CodeStateFrame)), Size(side, side));
        expect(tester.getSize(_glyphOf<QrCodePainter>()), Size(side, side));
      });
    }

    testWidgets('custom height sets the bars and the box grows for the text', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(const StratumBarcode(data: _data, customHeight: 50)),
      );

      expect(tester.getSize(_glyphOf<BarcodePainter>()).height, 50);
      expect(
        tester.getSize(find.byType(CodeStateFrame)).height,
        greaterThan(50),
      );
    });

    testWidgets('the QR error look keeps the card square in a loose parent', (
      tester,
    ) async {
      await tester.pumpWidget(_host(const StratumQrCode()));

      expect(tester.getSize(_stateContent).width, 200 * 0.8);
      expect(
        tester.getSize(find.byType(CodeStateFrame)),
        const Size.square(200),
      );
    });

    testWidgets('the QR error look keeps the card square in a parent wider '
        'than it is high', (tester) async {
      await tester.pumpWidget(
        _host(
          const Center(
            child: SizedBox(
              width: 300,
              height: 150,
              // Short enough that the content does not grow the box.
              child: StratumQrCode(errorText: 'Oops'),
            ),
          ),
        ),
      );

      final box = find
          .ancestor(of: _stateContent, matching: find.byType(ContainerLayout))
          .first;
      expect(
        tester.getSize(find.byType(CodeStateFrame)),
        const Size.square(150),
      );
      expect(tester.getSize(box), const Size.square(150 * 0.8));
    });

    testWidgets('the QR expired look keeps the card square in a loose parent', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          StratumQrCode(data: _data, expired: true, onRefreshPressed: () {}),
        ),
      );
      await tester.pumpAndSettle();

      final content = _contentHeight(tester, find.byType(StratumButton));
      expect(tester.getSize(_stateContent), Size(200, content));
      expect(
        tester.getSize(find.byType(CodeStateFrame)),
        Size(200, math.max(200, content)),
      );
    });

    testWidgets('long QR state text wraps inside the card and the box grows '
        'for it at a large text scale', (tester) async {
      tester.view.physicalSize = const Size(800, 3000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _host(
          StratumQrCode(
            data: _data,
            expired: true,
            expiredText: _longThai,
            refreshLabel: 'รีเฟรช',
            onRefreshPressed: () {},
          ),
          textScale: 2,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final content = _contentHeight(tester, find.byType(StratumButton));
      expect(tester.getSize(_stateContent), Size(200, content));
      expect(
        tester.getSize(find.byType(CodeStateFrame)),
        Size(200, math.max(200, content)),
      );
      expect(content, greaterThan(200));
    });
  });
}
