import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/typography/font_metrics_patch.dart';
import 'package:flutter_stratum_ui/src/themes/typography/resolver.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../components/common/fakes/fake_stratum_theme.dart';

// The engine tests below read the Inter fixture from disk, so they skip on
// web, where only the byte test runs.

const _fixture = 'test/fixtures/fonts/Inter-Regular.ttf';
const _unitsPerEm = 2048;
const _plain = 'OpticalPlain';
const _patched = 'OpticalPatched';

/// The size at which one font unit is one pixel.
const _inkSize = 2048.0;

const _os2SxHeight = 86;
const _os2SCapHeight = 88;

/// Registers the Inter fixture twice: as it is, and patched.
Future<void> _register(WidgetTester tester) async {
  await tester.runAsync(() async {
    final source = File(_fixture).readAsBytesSync();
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
  });
}

/// The height of the paragraph [style] draws [text] in, at [scale].
Future<double> _heightOf(
  WidgetTester tester,
  String text,
  TextStyle style, {
  required double scale,
}) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: Align(
          alignment: Alignment.topLeft,
          child: Text(text, style: style),
        ),
      ),
    ),
  );
  return tester
      .renderObject<RenderParagraph>(find.byType(RichText))
      .size
      .height;
}

/// The default theme's style for [recipe], drawn in [family].
TextStyle _resolved(StratumTextStyle recipe, String family, double scale) =>
    TypographyResolver.resolve(
      recipe,
      theme: defaultThemeSet.light,
      locale: const Locale('en'),
      windowSize: WindowSize.mobile,
      textScaler: TextScaler.linear(scale),
    ).copyWith(fontFamily: family, fontFamilyFallback: const []);

/// The rows the ink of [text] in [family] spans at [_inkSize], as edges in
/// pixels from the top of its line box, read from the alpha of a rendered
/// image, and the line box height.
Future<({double top, double bottom, double lineBox})> _ink(
  WidgetTester tester,
  String text,
  String family,
) async {
  final key = GlobalKey();
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(3000, 4000);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: RepaintBoundary(
          key: key,
          child: Text(
            text,
            style: TextStyle(
              fontFamily: family,
              fontSize: _inkSize,
              height: 1.5,
              leadingDistribution: TextLeadingDistribution.even,
              color: const Color(0xFF000000),
            ),
          ),
        ),
      ),
    ),
  );
  final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  final image = (await tester.runAsync(boundary.toImage))!;
  final data = (await tester.runAsync(image.toByteData))!;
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
/// font units, for text drawn in [family].
Future<double> _bandMidAboveCenter(WidgetTester tester, String family) async {
  final cap = await _ink(tester, 'H', family);
  final x = await _ink(tester, 'x', family);
  final baseline = cap.bottom;
  final bandMid = baseline - ((baseline - cap.top) + (baseline - x.top)) / 4;
  return cap.lineBox / 2 - bandMid;
}

/// A font file of three tables, head, hhea, and OS/2, with no glyphs: all
/// the patch reads.
Uint8List _metricsOnlyFont({
  required int ascent,
  required int descent,
  required int cap,
  required int x,
}) {
  const tables = [('head', 56, 60), ('hhea', 36, 116), ('OS/2', 96, 152)];
  final bytes = Uint8List(248);
  final data = ByteData.sublistView(bytes)
    ..setUint32(0, 0x00010000)
    ..setUint16(4, tables.length);
  for (final (i, (tag, length, offset)) in tables.indexed) {
    final record = 12 + i * 16;
    bytes.setAll(record, tag.codeUnits);
    data
      ..setUint32(record + 8, offset)
      ..setUint32(record + 12, length);
  }
  data
    ..setInt16(116 + 4, ascent)
    ..setInt16(116 + 6, descent)
    ..setUint16(152, 4)
    ..setInt16(152 + 68, ascent)
    ..setInt16(152 + 70, descent)
    ..setUint16(152 + 74, ascent)
    ..setUint16(152 + 76, -descent)
    ..setInt16(152 + _os2SxHeight, x)
    ..setInt16(152 + _os2SCapHeight, cap);
  return bytes;
}

void main() {
  test('moves the cap and x band midpoint onto the line box center on every '
      'platform', () {
    final source = _metricsOnlyFont(
      ascent: 1984,
      descent: -494,
      cap: 1490,
      x: 1118,
    );

    final patched = patchFontMetrics(source) as Patched;

    final data = ByteData.sublistView(patched.bytes);
    final ascent = data.getInt16(116 + 4);
    final descent = data.getInt16(116 + 6);
    expect(ascent - descent, 1984 + 494, reason: 'the line box height');
    expect((ascent + descent) / 2, (1490 + 1118) / 4);
  });

  testWidgets('keeps the line box height of patched text at text scale 1 and '
      '2 and at a 56 px size', (tester) async {
    await _register(tester);

    for (final (recipe, scale) in [
      (StratumTextStyle.body.s16, 1.0),
      (StratumTextStyle.body.s16, 2.0),
      (StratumTextStyle.body.s56, 1.0),
    ]) {
      final reason = '${recipe.fontSize} x$scale';
      final plain = await _heightOf(
        tester,
        'Hx',
        _resolved(recipe, _plain, scale),
        scale: scale,
      );
      final patched = await _heightOf(
        tester,
        'Hx',
        _resolved(recipe, _patched, scale),
        scale: scale,
      );

      expect(patched, plain, reason: 'the resolver style, $reason');
    }

    for (final size in [16.0, 56.0, 400.0]) {
      final plain = await _heightOf(
        tester,
        'Hx',
        TextStyle(fontFamily: _plain, fontSize: size),
        scale: 1,
      );
      final patched = await _heightOf(
        tester,
        'Hx',
        TextStyle(fontFamily: _patched, fontSize: size),
        scale: 1,
      );

      expect(patched, plain, reason: 'the font own metrics, $size px');
    }
  }, skip: kIsWeb);

  testWidgets('places the cap and x band midpoint at the line box center', (
    tester,
  ) async {
    await _register(tester);

    final patched = await _bandMidAboveCenter(tester, _patched);
    final plain = await _bandMidAboveCenter(tester, _plain);

    // One font unit is one pixel at the size drawn.
    const oneUnit = _inkSize / _unitsPerEm;
    expect(patched.abs(), lessThanOrEqualTo(oneUnit));
    expect(
      plain.abs(),
      greaterThan(10 * oneUnit),
      reason: 'the unpatched copy sits off center',
    );
  }, skip: kIsWeb);
}
