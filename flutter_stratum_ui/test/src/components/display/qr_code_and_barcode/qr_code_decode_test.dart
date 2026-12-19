import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_engine.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/code_state_frame.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code.dart';
import 'package:flutter_stratum_ui/src/components/display/qr_code_and_barcode/qr_code_painter.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:zxing2/qrcode.dart';

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';
import 'qr_version_text.dart';

const _logoSize = 400;

/// Whole device pixels per module, so no module straddles a pixel edge and a
/// decoder's own sampling is the only variable.
const _scanModulePixels = 4;

final GlobalKey _boundary = GlobalKey();

Widget _host(Widget child) => MediaQuery(
  data: const MediaQueryData(),
  child: StratumThemeApplication(
    themes: defaultThemeSet,
    themeMode: ThemeMode.light,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(key: _boundary, child: child),
      ),
    ),
  ),
);

Future<ImageProvider?> _logoOf(
  WidgetTester tester, {
  required bool hasLogo,
}) async => hasLogo
    ? ReadyPicture(await pictureOf(tester, width: _logoSize, height: _logoSize))
    : null;

/// The glyph of an expired code with nothing laid over it: the blur is the
/// only thing that can stop a scanner, where the full widget also hides the
/// middle behind its state text and Refresh button. With [blurred] false the
/// same glyph is the positive control.
Widget _blurredGlyph(
  String data, {
  required bool hasLogo,
  bool blurred = true,
}) {
  final matrix = qrMatrixOf(data, hasLogo: hasLogo)!;
  final glyph = CustomPaint(
    painter: QrCodePainter(
      matrix,
      color: const Color(0xFF000000),
      clearRect: hasLogo ? qrLogoClearRectOf(matrix.size) : null,
    ),
  );
  return ColoredBox(
    color: const Color(0xFFFFFFFF),
    child: SizedBox.square(
      dimension: 200,
      child: ClipRect(
        child: blurred
            ? ExpiredCodeBlur(
                moduleSpan: matrix.size + 2 * qrQuietModules.toDouble(),
                child: glyph,
              )
            : glyph,
      ),
    ),
  );
}

/// Renders [code] inside a 200 px boundary and decodes it with a real decoder;
/// returns the decoded text, or null when the decoder finds no readable code.
Future<String?> _decoded(
  WidgetTester tester,
  Widget code, {
  required double viewRatio,
  double? imageRatio,
}) async {
  tester.view.devicePixelRatio = viewRatio;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_host(code));
  await tester.pumpAndSettle();
  final render = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_boundary),
  );
  expect(render.size.width, 200);
  return tester.runAsync<String?>(() async {
    final image = await render.toImage(pixelRatio: imageRatio ?? viewRatio);
    final bytes = (await image.toByteData(format: ui.ImageByteFormat.rawRgba))!;
    final source = RGBLuminanceSource(
      image.width,
      image.height,
      Int32List.sublistView(bytes),
    );
    try {
      return QRCodeReader().decode(BinaryBitmap(HybridBinarizer(source))).text;
    } on ReaderException {
      return null;
    }
  });
}

void main() {
  group('StratumQrCode decoded by a real decoder', () {
    for (final hasLogo in [false, true]) {
      for (final version
          in hasLogo
              ? [for (var v = 1; v <= 40; v++) v]
              : [1, 2, 5, 9, 11, 40]) {
        testWidgets('a scanner reads the data of a version $version code '
            '${hasLogo ? 'with' : 'without'} a logo', (tester) async {
          final data = qrTextForVersion(version, hasLogo: hasLogo);
          final logo = await _logoOf(tester, hasLogo: hasLogo);
          final text = await _decoded(
            tester,
            StratumQrCode(data: data, logo: logo),
            viewRatio: 1,
            imageRatio: _scanModulePixels * (17 + 4 * version + 8) / 200,
          );
          expect(text, data);
        });
      }
    }

    for (final pixelRatio in [1.0, 3.0]) {
      testWidgets(
        'a scanner reads a version 1 code with a logo at ratio $pixelRatio',
        (tester) async {
          final data = qrTextForVersion(1, hasLogo: true);
          final logo = await _logoOf(tester, hasLogo: true);
          final text = await _decoded(
            tester,
            StratumQrCode(data: data, logo: logo),
            viewRatio: pixelRatio,
          );
          expect(text, data);
        },
      );
    }

    for (final hasLogo in [false, true]) {
      for (final version in [1, 5, 11]) {
        for (final pixelRatio in [1.0, 3.0]) {
          final suffix =
              'version $version code ${hasLogo ? 'with' : 'without'} a logo '
              'at ratio $pixelRatio';
          testWidgets(
            'a scanner reads nothing from the expired look of a $suffix',
            (tester) async {
              final data = qrTextForVersion(version, hasLogo: hasLogo);
              final logo = await _logoOf(tester, hasLogo: hasLogo);
              final live = await _decoded(
                tester,
                StratumQrCode(data: data, logo: logo),
                viewRatio: pixelRatio,
              );
              expect(live, data, reason: 'the same code reads while live');
              final text = await _decoded(
                tester,
                StratumQrCode(
                  data: data,
                  logo: logo,
                  expired: true,
                  onRefreshPressed: () {},
                ),
                viewRatio: pixelRatio,
              );
              expect(text, isNull);
            },
          );

          testWidgets('the expired blur alone stops a scanner on a $suffix', (
            tester,
          ) async {
            final data = qrTextForVersion(version, hasLogo: hasLogo);
            final sharp = await _decoded(
              tester,
              _blurredGlyph(data, hasLogo: hasLogo, blurred: false),
              viewRatio: pixelRatio,
            );
            expect(sharp, data, reason: 'the same glyph reads with no blur');
            final text = await _decoded(
              tester,
              _blurredGlyph(data, hasLogo: hasLogo),
              viewRatio: pixelRatio,
            );
            expect(text, isNull);
          });
        }
      }
    }
  });
}
