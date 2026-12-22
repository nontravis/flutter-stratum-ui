// Each name in the icon set draws the shape of its Figma glyph file, in each
// of the six weights. Run from the package root: it reads `assets/` and
// `tools/icons/`.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

const _package = 'flutter_stratum_ui';
const _families = [
  'Thin',
  'Light',
  'Regular',
  'Bold',
  'Fill',
  'Duotone',
  'DuotoneBack',
];
const _monoWeights = ['thin', 'light', 'regular', 'bold', 'fill'];
const List<String> _weights = [..._monoWeights, 'duotone'];
const _svgDir = 'tools/icons/svg';

// The opacity Figma gives the back layer of a duotone file.
const _backOpacityAttribute = ' opacity="0.2"';

// The drawn square, in logical pixels, large enough that the stroke widths of
// two weights differ by more than the one pixel of slack of the check.
const _side = 192;

// A pixel counts as ink from this level, and as near ink from the lower one.
const _inkLevel = 128;
const _nearInkLevel = 48;

// The share of the inked pixels that may sit away from the other drawing's
// ink, per side: font ink the SVG lacks, and SVG ink the font lacks. Text
// rendering thickens strokes a little, so the check judges where the ink
// sits, not how thick it is.
const _maxExtraInk = 0.01;
const _maxMissingInk = 0.01;

const _boundaryKey = ValueKey<String>('boundary');
const _loadingKey = ValueKey<String>('loading');
const _loadStep = Duration(milliseconds: 20);
const _loadSteps = 250;

/// One sampled set with its six constants.
final class _Sample {
  const new(
    this.name, {
    required this.thin,
    required this.light,
    required this.regular,
    required this.bold,
    required this.fill,
    required this.duotone,
  });

  final String name;
  final IconData thin;
  final IconData light;
  final IconData regular;
  final IconData bold;
  final IconData fill;
  final PhosphorDuotoneIconData duotone;

  IconData of(String weight) => switch (weight) {
    'thin' => thin,
    'light' => light,
    'regular' => regular,
    'bold' => bold,
    _ => fill,
  };
}

const _samples = <_Sample>[
  _Sample(
    'bell',
    thin: PhosphorIconsThin.bell,
    light: PhosphorIconsLight.bell,
    regular: PhosphorIconsRegular.bell,
    bold: PhosphorIconsBold.bell,
    fill: PhosphorIconsFill.bell,
    duotone: PhosphorIconsDuotone.bell,
  ),
  _Sample(
    'line-logo',
    thin: PhosphorIconsThin.lineLogo,
    light: PhosphorIconsLight.lineLogo,
    regular: PhosphorIconsRegular.lineLogo,
    bold: PhosphorIconsBold.lineLogo,
    fill: PhosphorIconsFill.lineLogo,
    duotone: PhosphorIconsDuotone.lineLogo,
  ),
  _Sample(
    'moon-sun-auto',
    thin: PhosphorIconsThin.moonSunAuto,
    light: PhosphorIconsLight.moonSunAuto,
    regular: PhosphorIconsRegular.moonSunAuto,
    bold: PhosphorIconsBold.moonSunAuto,
    fill: PhosphorIconsFill.moonSunAuto,
    duotone: PhosphorIconsDuotone.moonSunAuto,
  ),
  _Sample(
    'number-group',
    thin: PhosphorIconsThin.numberGroup,
    light: PhosphorIconsLight.numberGroup,
    regular: PhosphorIconsRegular.numberGroup,
    bold: PhosphorIconsBold.numberGroup,
    fill: PhosphorIconsFill.numberGroup,
    duotone: PhosphorIconsDuotone.numberGroup,
  ),
  _Sample(
    'x-square',
    thin: PhosphorIconsThin.xSquare,
    light: PhosphorIconsLight.xSquare,
    regular: PhosphorIconsRegular.xSquare,
    bold: PhosphorIconsBold.xSquare,
    fill: PhosphorIconsFill.xSquare,
    duotone: PhosphorIconsDuotone.xSquare,
  ),
  _Sample(
    'arrow-u-down-left',
    thin: PhosphorIconsThin.arrowUDownLeft,
    light: PhosphorIconsLight.arrowUDownLeft,
    regular: PhosphorIconsRegular.arrowUDownLeft,
    bold: PhosphorIconsBold.arrowUDownLeft,
    fill: PhosphorIconsFill.arrowUDownLeft,
    duotone: PhosphorIconsDuotone.arrowUDownLeft,
  ),
  _Sample(
    'text-h-one',
    thin: PhosphorIconsThin.textHOne,
    light: PhosphorIconsLight.textHOne,
    regular: PhosphorIconsRegular.textHOne,
    bold: PhosphorIconsBold.textHOne,
    fill: PhosphorIconsFill.textHOne,
    duotone: PhosphorIconsDuotone.textHOne,
  ),
  _Sample(
    'address-book',
    thin: PhosphorIconsThin.addressBook,
    light: PhosphorIconsLight.addressBook,
    regular: PhosphorIconsRegular.addressBook,
    bold: PhosphorIconsBold.addressBook,
    fill: PhosphorIconsFill.addressBook,
    duotone: PhosphorIconsDuotone.addressBook,
  ),
  _Sample(
    'check-circle',
    thin: PhosphorIconsThin.checkCircle,
    light: PhosphorIconsLight.checkCircle,
    regular: PhosphorIconsRegular.checkCircle,
    bold: PhosphorIconsBold.checkCircle,
    fill: PhosphorIconsFill.checkCircle,
    duotone: PhosphorIconsDuotone.checkCircle,
  ),
  _Sample(
    'gear',
    thin: PhosphorIconsThin.gear,
    light: PhosphorIconsLight.gear,
    regular: PhosphorIconsRegular.gear,
    bold: PhosphorIconsBold.gear,
    fill: PhosphorIconsFill.gear,
    duotone: PhosphorIconsDuotone.gear,
  ),
  _Sample(
    'heart',
    thin: PhosphorIconsThin.heart,
    light: PhosphorIconsLight.heart,
    regular: PhosphorIconsRegular.heart,
    bold: PhosphorIconsBold.heart,
    fill: PhosphorIconsFill.heart,
    duotone: PhosphorIconsDuotone.heart,
  ),
  _Sample(
    'x',
    thin: PhosphorIconsThin.x,
    light: PhosphorIconsLight.x,
    regular: PhosphorIconsRegular.x,
    bold: PhosphorIconsBold.x,
    fill: PhosphorIconsFill.x,
    duotone: PhosphorIconsDuotone.x,
  ),
  _Sample(
    'bicycle',
    thin: PhosphorIconsThin.bicycle,
    light: PhosphorIconsLight.bicycle,
    regular: PhosphorIconsRegular.bicycle,
    bold: PhosphorIconsBold.bicycle,
    fill: PhosphorIconsFill.bicycle,
    duotone: PhosphorIconsDuotone.bicycle,
  ),
];

_Sample _sample(String name) => _samples.firstWhere((s) => s.name == name);

Future<void> _loadFonts() async {
  for (final family in _families) {
    final loader = FontLoader('packages/$_package/Phosphor$family')
      ..addFont(
        Future.syncValue(
          ByteData.sublistView(
            File('assets/fonts/icons/Phosphor$family.otf').readAsBytesSync(),
          ),
        ),
      );
    await loader.load();
  }
}

Widget _frame(Widget glyph) => Directionality(
  textDirection: TextDirection.ltr,
  child: Align(
    alignment: Alignment.topLeft,
    child: RepaintBoundary(
      key: _boundaryKey,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: SizedBox.square(dimension: _side.toDouble(), child: glyph),
      ),
    ),
  ),
);

Widget _fontGlyph(IconData icon) =>
    Icon(icon, size: _side.toDouble(), color: const Color(0xFF000000));

// A duotone glyph, both layers in opaque black: the check judges where each
// layer's ink sits, so the back layer must not fade out of it.
Widget _duotoneGlyph(PhosphorDuotoneIconData glyph) =>
    Stack(children: [_fontGlyph(glyph.back), _fontGlyph(glyph.front)]);

Widget _svgGlyph(String path) => SvgPicture.file(
  File(path),
  width: _side.toDouble(),
  height: _side.toDouble(),
  placeholderBuilder: (_) => const SizedBox(key: _loadingKey),
);

Widget _svgTextGlyph(String svg) => SvgPicture.string(
  svg,
  width: _side.toDouble(),
  height: _side.toDouble(),
  placeholderBuilder: (_) => const SizedBox(key: _loadingKey),
);

/// [svg] with its last piece cut off: the last `path` element of a file with
/// several, else the last subpath of its path data, the data up to the second
/// to last `z`.
String _withoutLastSubpath(String svg) {
  final elements = RegExp(r'<path\b[^>]*/>').allMatches(svg).toList();
  if (elements.length > 1) {
    return svg.replaceRange(elements.last.start, elements.last.end, '');
  }
  final data = RegExp(' d="([^"]*)"').firstMatch(svg)!;
  final path = data[1]!;
  final cut = path.lastIndexOf(RegExp('[zZ]'), path.length - 2);
  expect(cut, greaterThan(0), reason: 'the path has one subpath only');
  return svg.replaceFirst(path, path.substring(0, cut + 1));
}

/// The ink of [glyph] over white, 0 to 255 per pixel, once it has loaded.
Future<Uint8List> _ink(WidgetTester tester, Widget glyph) async {
  await tester.pumpWidget(_frame(glyph));
  for (var i = 0; i < _loadSteps && tester.any(find.byKey(_loadingKey)); i++) {
    await tester.runAsync(() => Future<void>.delayed(_loadStep));
    await tester.pump();
  }
  expect(find.byKey(_loadingKey), findsNothing, reason: 'glyph never loaded');
  final rgba = await tester.runAsync(() async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.byKey(_boundaryKey),
    );
    final image = await boundary.toImage();
    return (await image.toByteData())!.buffer.asUint8List();
  });
  return Uint8List.fromList([
    for (var i = 0; i < rgba!.length; i += 4) 255 - rgba[i],
  ]);
}

/// Whether [ink] has a near-ink pixel within one pixel of ([x], [y]).
bool _hasInkNear(Uint8List ink, int x, int y) {
  for (var ny = y - 1; ny <= y + 1; ny++) {
    for (var nx = x - 1; nx <= x + 1; nx++) {
      final inside = nx >= 0 && nx < _side && ny >= 0 && ny < _side;
      if (inside && ink[ny * _side + nx] >= _nearInkLevel) return true;
    }
  }
  return false;
}

/// How far a font glyph and an SVG drawing of one glyph differ, as shares of
/// the pixels either one inks.
final class _Gap {
  const new(this.extra, this.missing);

  /// Ink of the font glyph with no ink of the SVG within one pixel.
  final double extra;

  /// Ink of the SVG with no ink of the font glyph within one pixel.
  final double missing;

  @override
  String toString() => 'extra $extra, missing $missing';
}

/// The [_Gap] between the font ink [font] and the SVG ink [svg]; both shares
/// are 1 when neither drawing has ink.
_Gap _gap(Uint8List font, Uint8List svg) {
  var extra = 0;
  var missing = 0;
  var drawn = 0;
  for (var y = 0; y < _side; y++) {
    for (var x = 0; x < _side; x++) {
      final i = y * _side + x;
      final inFont = font[i] >= _inkLevel;
      final inSvg = svg[i] >= _inkLevel;
      if (inFont || inSvg) drawn++;
      if (inFont && !_hasInkNear(svg, x, y)) extra++;
      if (inSvg && !_hasInkNear(font, x, y)) missing++;
    }
  }
  return drawn == 0 ? const _Gap(1, 1) : _Gap(extra / drawn, missing / drawn);
}

/// Whether [gap] is within both thresholds.
bool _sameShape(_Gap gap) =>
    gap.extra < _maxExtraInk && gap.missing < _maxMissingInk;

/// The [_Gap] between the font glyph [icon] and the SVG file [svg].
Future<_Gap> _gapTo(WidgetTester tester, IconData icon, String svg) async {
  final font = await _ink(tester, _fontGlyph(icon));
  final drawn = await _ink(tester, _svgGlyph('$_svgDir/$svg.svg'));
  return _gap(font, drawn);
}

/// The [_Gap] between the two layers of [glyph] and the SVG file [svg], whose
/// back layer is drawn at full opacity.
Future<_Gap> _duotoneGapTo(
  WidgetTester tester,
  PhosphorDuotoneIconData glyph,
  String svg,
) async {
  final font = await _ink(tester, _duotoneGlyph(glyph));
  final text = File('$_svgDir/$svg.svg').readAsStringSync();
  final drawn = await _ink(
    tester,
    _svgTextGlyph(text.replaceAll(_backOpacityAttribute, '')),
  );
  return _gap(font, drawn);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFonts();
  });

  group('each sampled set', () {
    for (final sample in _samples) {
      for (final weight in _monoWeights) {
        testWidgets('${sample.name} draws its $weight SVG', (tester) async {
          final gap = await _gapTo(
            tester,
            sample.of(weight),
            '${sample.name}-$weight',
          );
          expect(_sameShape(gap), isTrue, reason: '$gap');
        });
      }

      testWidgets('${sample.name} draws both layers of its duotone SVG', (
        tester,
      ) async {
        final gap = await _duotoneGapTo(
          tester,
          sample.duotone,
          '${sample.name}-duotone',
        );
        expect(_sameShape(gap), isTrue, reason: '$gap');
      });
    }
  });

  group('a duotone glyph holds both layers at one codepoint', () {
    for (final sample in _samples) {
      test('${sample.name} names the back and front fonts', () {
        final glyph = sample.duotone;
        expect(glyph.back.codePoint, glyph.front.codePoint);
        expect(glyph.back.fontFamily, 'PhosphorDuotoneBack');
        expect(glyph.front.fontFamily, 'PhosphorDuotone');
        expect(glyph.back.fontPackage, _package);
        expect(glyph.front.fontPackage, _package);
      });
    }
  });

  // A set whose fill variant matches its regular one draws that same
  // shape under its fill name.
  group('a set whose fill matches its regular', () {
    for (final sample in _samples.where(
      (s) => s.name == 'moon-sun-auto' || s.name == 'number-group',
    )) {
      testWidgets('${sample.name} fill draws the regular SVG', (tester) async {
        final gap = await _gapTo(tester, sample.fill, '${sample.name}-regular');
        expect(_sameShape(gap), isTrue, reason: '$gap');
      });
    }
  });

  // line-logo uses even-odd fill, and its holes must stay open.
  testWidgets('line-logo keeps its holes open', (tester) async {
    final gap = await _gapTo(
      tester,
      PhosphorIconsRegular.lineLogo,
      'line-logo-regular',
    );
    expect(_sameShape(gap), isTrue, reason: '$gap');
  });

  // Controls: the check must fail a wrong glyph, or a pass proves nothing.
  group('the shape check fails', () {
    // A font weight built from another weight's SVG. The sets differ visibly
    // between the weights compared; moon-sun-auto and number-group hold the
    // same shape in regular and fill, so only regular against light
    // applies to them.
    for (final MapEntry(key: name, value: pairs) in {
      'heart': [
        ('regular', 'light'),
        ('regular', 'fill'),
        ('light', 'fill'),
        ('thin', 'bold'),
      ],
      'gear': [
        ('regular', 'light'),
        ('regular', 'fill'),
        ('light', 'fill'),
        ('thin', 'bold'),
      ],
      'moon-sun-auto': [('regular', 'light')],
      'number-group': [('regular', 'light')],
    }.entries) {
      for (final (drawn, svg) in pairs) {
        testWidgets('the $drawn glyph of $name against its $svg SVG', (
          tester,
        ) async {
          final gap = await _gapTo(
            tester,
            _sample(name).of(drawn),
            '$name-$svg',
          );
          expect(_sameShape(gap), isFalse, reason: '$gap');
        });
      }
    }

    // A glyph with one subpath too many or too few; the SVG side is cut.
    for (final name in ['number-group', 'line-logo']) {
      testWidgets('a glyph with a subpath too many: $name', (tester) async {
        final full = File('$_svgDir/$name-regular.svg').readAsStringSync();
        final font = await _ink(tester, _fontGlyph(_sample(name).regular));
        final cut = await _ink(
          tester,
          _svgTextGlyph(_withoutLastSubpath(full)),
        );
        expect(_sameShape(_gap(font, cut)), isFalse);
      });

      testWidgets('a glyph with a subpath missing: $name', (tester) async {
        final full = File('$_svgDir/$name-regular.svg').readAsStringSync();
        final cut = await _ink(
          tester,
          _svgTextGlyph(_withoutLastSubpath(full)),
        );
        final drawn = await _ink(tester, _svgTextGlyph(full));
        expect(_sameShape(_gap(cut, drawn)), isFalse);
      });
    }

    // A duotone glyph drawn from its front layer alone.
    testWidgets('a duotone glyph without its back layer', (tester) async {
      final front = await _ink(
        tester,
        _fontGlyph(_sample('bell').duotone.front),
      );
      final text = File('$_svgDir/bell-duotone.svg').readAsStringSync();
      final both = await _ink(
        tester,
        _svgTextGlyph(text.replaceAll(_backOpacityAttribute, '')),
      );
      expect(_sameShape(_gap(front, both)), isFalse);
    });

    // Each side of the check has its own threshold: number-group loses its
    // last subpath with ink, so the font side of the first case and the SVG
    // side of the second each carry the whole gap.
    testWidgets('on extra font ink alone', (tester) async {
      final full = File('$_svgDir/number-group-regular.svg').readAsStringSync();
      final font = await _ink(
        tester,
        _fontGlyph(PhosphorIconsRegular.numberGroup),
      );
      final cut = await _ink(tester, _svgTextGlyph(_withoutLastSubpath(full)));
      final gap = _gap(font, cut);
      expect(gap.extra, greaterThanOrEqualTo(_maxExtraInk));
      expect(gap.missing, lessThan(_maxMissingInk));
    });

    testWidgets('on missing font ink alone', (tester) async {
      final full = File('$_svgDir/number-group-regular.svg').readAsStringSync();
      final cut = await _ink(tester, _svgTextGlyph(_withoutLastSubpath(full)));
      final drawn = await _ink(tester, _svgTextGlyph(full));
      final gap = _gap(cut, drawn);
      expect(gap.missing, greaterThanOrEqualTo(_maxMissingInk));
      expect(gap.extra, lessThan(_maxExtraInk));
    });
  });

  // The all-glyph check: tagged so the default run skips it, and
  // `-P all-glyphs` (dart_test.yaml) runs it.
  testWidgets(
    'every glyph draws its SVG',
    (tester) async {
      final codepoints = jsonDecode(
        File('tools/icons/codepoints.json').readAsStringSync(),
      ) as Map<String, Object?>;
      // Every glyph file of the source folder, whatever codepoints.json holds.
      final keys = [
        for (final file in Directory(_svgDir).listSync().whereType<File>())
          if (file.path.endsWith('.svg'))
            file.uri.pathSegments.last.replaceFirst(RegExp(r'\.svg$'), ''),
      ]..sort();
      expect(keys, isNotEmpty);
      final failures = <String>[];
      var checked = 0;
      for (final key in keys) {
        final weight = _weights.where((w) => key.endsWith('-$w')).firstOrNull;
        if (weight == null) {
          failures.add('$key: no weight suffix');
          continue;
        }
        final set = key.substring(0, key.length - weight.length - 1);
        final value = codepoints[set];
        if (value == null) {
          failures.add('$key: no codepoint in codepoints.json');
          continue;
        }
        final family = _families[_weights.indexOf(weight)];
        IconData icon(String fontFamily) => IconData(
          // A run-time IconData is fine in a test: the rule protects a release
          // build's icon tree shaking, which no test goes through.
          // ignore: non_const_argument_for_const_parameter
          value as int,
          // A run-time IconData is fine in a test, as for the codepoint above.
          // ignore: non_const_argument_for_const_parameter
          fontFamily: fontFamily,
          fontPackage: _package,
        );
        final gap = weight == 'duotone'
            ? await _duotoneGapTo(
                tester,
                PhosphorDuotoneIconData(
                  back: icon('PhosphorDuotoneBack'),
                  front: icon('PhosphorDuotone'),
                ),
                key,
              )
            : await _gapTo(tester, icon('Phosphor$family'), key);
        if (!_sameShape(gap)) failures.add('$key: $gap');
        checked++;
      }
      expect(failures, isEmpty);
      expect(checked, keys.length, reason: 'a glyph file went unchecked');
    },
    tags: 'icons-golden',
    timeout: const Timeout(Duration(minutes: 60)),
  );
}
