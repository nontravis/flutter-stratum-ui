// Checks on a device that the engine's own font stack reads the patched
// vertical metrics of a real text font: the painted cap and x band midpoint
// of Inter sits at the line box center, and the line box keeps its height.
// The test registers the bundled Inter file as it is and patched.
//
//   flutter test integration_test/themes/optical_center_test.dart -d <device>
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/themes/typography/font_metrics_patch.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

const _unitsPerEm = 2048;
const _plain = 'OpticalPlain';
const _patched = 'OpticalPatched';

/// The size at which one font unit is one pixel.
const _inkSize = 2048.0;
const _lineHeight = 1.5;

Future<void> _registerInter() async {
  final source = Uint8List.sublistView(
    await rootBundle.load('assets/fonts/Inter-Regular.ttf'),
  );
  final patch = patchFontMetrics(source);
  expect(patch, isA<Patched>());
  for (final (family, bytes) in [
    (_plain, source),
    (_patched, (patch as Patched).bytes),
  ]) {
    await (FontLoader(
      family,
    )..addFont(Future.syncValue(ByteData.sublistView(bytes)))).load();
  }
}

double _heightOf(String family, {required double size, double? height}) {
  final painter = TextPainter(
    text: TextSpan(
      text: 'Hx',
      style: TextStyle(
        fontFamily: family,
        fontSize: size,
        height: height,
        leadingDistribution: TextLeadingDistribution.even,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  final result = painter.height;
  painter.dispose();
  return result;
}

/// The top and bottom edges of the ink of [text] at [_inkSize], in pixels from
/// the top of its line box, and the line box height, from the alpha of a
/// rendered image.
Future<({double top, double bottom, double lineBox})> _ink(
  WidgetTester tester,
  String text,
  String family,
) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: OverflowBox(
        alignment: Alignment.topLeft,
        minWidth: 0,
        minHeight: 0,
        maxWidth: double.infinity,
        maxHeight: double.infinity,
        child: RepaintBoundary(
          key: key,
          child: Text(
            text,
            style: TextStyle(
              fontFamily: family,
              fontSize: _inkSize,
              height: _lineHeight,
              leadingDistribution: TextLeadingDistribution.even,
              color: const Color(0xFF000000),
            ),
          ),
        ),
      ),
    ),
  );
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  final image = await boundary.toImage();
  final data = (await image.toByteData())!;
  final width = image.width;
  final height = image.height;
  image.dispose();
  final coverage = [
    for (var row = 0; row < height; row++)
      [
            for (var column = 0; column < width; column++)
              data.getUint8((row * width + column) * 4 + 3),
          ].reduce((a, b) => a > b ? a : b) /
          255,
  ];
  final first = coverage.indexWhere((c) => c > 0);
  final last = coverage.lastIndexWhere((c) => c > 0);
  return (
    top: first + 1 - coverage[first],
    bottom: last + coverage[last],
    lineBox: boundary.size.height,
  );
}

/// How far the cap and x band midpoint sits above the line box center, in
/// pixels.
Future<double> _bandMidAboveCenter(WidgetTester tester, String family) async {
  final cap = await _ink(tester, 'H', family);
  final x = await _ink(tester, 'x', family);
  final baseline = cap.bottom;
  final bandMid = baseline - ((baseline - cap.top) + (baseline - x.top)) / 4;
  return cap.lineBox / 2 - bandMid;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('places the cap and x band midpoint at the line box center and '
      'keeps the line box height', (tester) async {
    await _registerInter();

    for (final size in [16.0, 56.0, 400.0]) {
      expect(
        _heightOf(_patched, size: size),
        _heightOf(_plain, size: size),
        reason: 'the font own metrics, $size px',
      );
      expect(
        _heightOf(_patched, size: size, height: _lineHeight),
        size * _lineHeight,
        reason: 'a set line height, $size px',
      );
    }

    final oneUnit = _inkSize / _unitsPerEm;
    expect(
      (await _bandMidAboveCenter(tester, _patched)).abs(),
      lessThanOrEqualTo(oneUnit),
    );
    expect(
      (await _bandMidAboveCenter(tester, _plain)).abs(),
      greaterThan(10 * oneUnit),
      reason: 'the unpatched copy sits off center',
    );
  });
}
