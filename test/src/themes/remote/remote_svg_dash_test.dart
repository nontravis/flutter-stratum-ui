import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/themes/remote/remote_svg_dash.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_svg_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml_events.dart';

const String _reachRule = 'has a dashed shape past 16,777,216 units';

/// A dashed, stroked path of data [d] with [attributes] added.
String _dashed(String d, {String attributes = ''}) =>
    '<path stroke="#000" stroke-dasharray="1" $attributes d="$d"/>';

/// A 1300 by 400 card outline with corners of radius 16 drawn as arcs.
const String _arcCard =
    'M16 0h1268a16 16 0 0 1 16 16v368a16 16 0 0 1 -16 16h-1268 '
    'a16 16 0 0 1 -16 -16v-368a16 16 0 0 1 16 -16z';

String _svg(String inner, {String viewBox = '0 0 100 100'}) =>
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="$viewBox">$inner</svg>';

const String _far = 'M100000000000000000 0h1000';

const String _farOffset =
    '<filter id="f"><feOffset dx="100000000000000000"/></filter>';

const String _longDashed =
    '<path stroke="#000" stroke-dasharray="1" d="M0 0h10000000000000"/>';

const String _farMasked =
    '<path stroke="#000" stroke-dasharray="1" '
    'd="M100000000000000000 0h10000000000000"/>';

/// A dashed path at the origin used through a chain of [links] groups, each
/// defined before the `<use>` naming it and moving it by 1.
String _useChain(int links) {
  final groups = [
    for (var link = 1; link <= links; link++)
      '<g id="c$link"><use href="#c${link - 1}" transform="translate(1)"/></g>',
  ];
  return '<defs><path id="c0" stroke="#000" stroke-dasharray="1" d="M0 0h1"/>'
      '${groups.join()}</defs><use href="#c$links"/>';
}

/// [uses] copies of a group of [uses] copies, [levels] deep, of a path.
String _expanding({int uses = 10, int levels = 4}) {
  final groups = [
    for (var level = 1; level <= levels; level++)
      '<g id="g$level">${'<use href="#g${level - 1}"/>' * uses}</g>',
  ];
  return '<defs><path id="g0" d="M0 0h1"/>${groups.join()}</defs> '
      '<use href="#g$levels"/>';
}

void main() {
  group('svg dash reach', () {
    const filterOf = '<defs><filter id="f">';
    final rows = <(String, String, bool)>[
      ('a dashed path at x = 1e17', _svg(_dashed('M1e17 0h10')), true),
      (
        'a dashed path under translate(1e17)',
        _svg('<g transform="translate(1e17)">${_dashed('M0 0h10')}</g>'),
        true,
      ),
      ('a dashed path at x = 1e6', _svg(_dashed('M1e6 0h10')), false),
      ('a dashed path at x = 1e9', _svg(_dashed('M1e9 0h10')), true),
      ('a dashed path at x = 1e12', _svg(_dashed('M1e12 0h10')), true),
      (
        'a dashed path of 0.001 at x = 16e6',
        _svg(_dashed('M16000000 0h0.001')),
        false,
      ),
      (
        'a dashed path under scale(1e-12)',
        _svg('<g transform="scale(1e-12)">${_dashed('M0 0h10')}</g>'),
        false,
      ),
      (
        'a dashed path of 17 relative steps of 1e6',
        _svg(_dashed('M0 0${'h1000000' * 17}')),
        true,
      ),
      (
        'a dashed cubic whose control point is at 2e7',
        _svg(_dashed('M0 0C2e7 0 0 0 1 0')),
        true,
      ),
      (
        'a dashed smooth cubic whose reflected control point is at 2e7',
        _svg(_dashed('M1e7 0C1e7 0 0 0 1e7 0S1e7 0 1e7 0')),
        true,
      ),
      (
        'a dashed arc whose radii scale up to reach its end points',
        _svg(_dashed('M0 0 A1e-9 1e6 0 0 1 2e6 0')),
        true,
      ),
      (
        'a dashed arc whose radii already span its end points',
        _svg(_dashed('M0 0 A10 10 0 0 1 20 0')),
        false,
      ),
      (
        'a <use x="2e7"> of a dashed path',
        _svg(
          '<defs>${_dashed('M0 0h10', attributes: 'id="p"')}</defs>'
          '<use href="#p" x="2e7"/>',
        ),
        true,
      ),
      (
        'a <use> under scale(1e6) with x = 20 of a dashed path',
        _svg(
          '<defs>${_dashed('M0 0h10', attributes: 'id="p"')}</defs>'
          '<use href="#p" transform="scale(1e6)" x="20"/>',
        ),
        true,
      ),
      (
        'an undashed path dashed only by the <use> naming it',
        _svg(
          '<defs><path id="p" stroke="#000" d="M1e17 0h10"/></defs> '
          '<use href="#p" stroke-dasharray="1"/>',
        ),
        true,
      ),
      (
        'a dashed path in a mask referenced under translate(1e17)',
        _svg(
          '<defs><mask id="m">${_dashed('M0 0h10')}</mask></defs> '
          '<g transform="translate(1e17)" mask="url(#m)"> '
          '<rect width="1" height="1"/></g>',
        ),
        true,
      ),
      (
        'a dashed path in a pattern filling a shape under translate(1e17)',
        _svg(
          '<defs><pattern id="t" width="1" height="1">${_dashed('M0 0h10')}'
          '</pattern></defs><g transform="translate(1e17)"> '
          '<rect width="1" height="1" fill="url(#t)"/></g>',
        ),
        true,
      ),
      (
        'a dashed path under a filter offset by dx = 2e7',
        _svg(
          '$filterOf<feOffset dx="2e7"/></filter></defs>'
          '${_dashed('M0 0h10', attributes: 'filter="url(#f)"')}',
        ),
        true,
      ),
      (
        'a dashed path under a filter of two offsets of dx = 1e7',
        _svg(
          '$filterOf<feOffset dx="1e7"/><feOffset dx="1e7"/></filter></defs>'
          '${_dashed('M0 0h10', attributes: 'filter="url(#f)"')}',
        ),
        true,
      ),
      (
        'a filtered <use> whose offset its scaled target applies',
        _svg(
          '$filterOf<feOffset dx="2e4"/></filter>'
          '${_dashed('M0 0h10', attributes: 'id="p" transform="scale(1000)"')}'
          '</defs><use href="#p" filter="url(#f)"/>',
        ),
        true,
      ),
      (
        'a dashed circle of r = 1e15% under a viewBox of 100',
        _svg('<circle r="1e15%" stroke="#000" stroke-dasharray="1"/>'),
        true,
      ),
      (
        'a <use x="1%"> of a dashed path under a viewBox 1e30 wide',
        _svg(
          '<defs>${_dashed('M0 0h10', attributes: 'id="p"')}</defs>'
          '<use href="#p" x="1%"/>',
          viewBox: '0 0 1e30 1',
        ),
        true,
      ),
      (
        'a dashed path under a root viewBox that translates it by 2e7',
        _svg(_dashed('M0 0h10'), viewBox: '-2e7 0 100 100'),
        true,
      ),
      (
        'a dashed path inside a nested <svg x="2e7">',
        _svg('<svg x="2e7" viewBox="0 0 10 10">${_dashed('M0 0h10')}</svg>'),
        true,
      ),
      (
        'an undashed path at x = 1e17',
        _svg('<path stroke="#000" d="M1e17 0h10"/>'),
        false,
      ),
      (
        'a dashed text at x = 1e17',
        _svg('<text x="1e17" stroke="#000" stroke-dasharray="1">a</text>'),
        false,
      ),
      (
        'a path at x = 1e17 whose own none stops the dashed group list',
        _svg(
          '<g stroke-dasharray="1"><path stroke="#000" '
          'stroke-dasharray="none" d="M1e17 0h10"/></g>',
        ),
        false,
      ),
      (
        'a path whose own list is zeros under a dashed group, at x = 1e17',
        _svg(
          '<g stroke-dasharray="1 1"><path stroke="#000" '
          'stroke-dasharray="0 0" d="M1e17 0h10"/></g>',
        ),
        true,
      ),
      (
        'a dashed path in a reference cycle of <use transform="scale(2)">',
        _svg(
          '<g id="a">${_dashed('M0 0h1')}'
          '<use href="#a" transform="scale(2)"/></g>',
        ),
        true,
      ),
      (
        'a reference cycle of <use transform="scale(2)"> with no dash',
        _svg(
          '<g id="a"><path stroke="#000" d="M0 0h1"/> '
          '<use href="#a" transform="scale(2)"/></g>',
        ),
        false,
      ),
      (
        'matrix(1 1 0 0 0 0) keeps x = 16e6 inside by its row sums',
        _svg(
          '<g transform="matrix(1 1 0 0 0 0)">${_dashed('M16000000 0h10')}</g>',
        ),
        false,
      ),
      (
        'matrix(1 0 1 0 0 0) adds y = 16e6 to x = 16e6 by its row sums',
        _svg(
          '<g transform="matrix(1 0 1 0 0 0)">'
          '${_dashed('M16000000 16000000h10')}</g>',
        ),
        true,
      ),
      ('a dashed path at x = -1e17', _svg(_dashed('M-1e17 0h10')), true),
      ('a dashed path at y = 1e17', _svg(_dashed('M0 1e17v10')), true),
      (
        'a dashed path under translate(0,-2e7)',
        _svg('<g transform="translate(0,-2e7)">${_dashed('M0 0h10')}</g>'),
        true,
      ),
      (
        'a dashed path under translate(1e7) translate(1e7)',
        _svg(
          '<g transform="translate(1e7) translate(1e7)">'
          '${_dashed('M0 0h10')}</g>',
        ),
        true,
      ),
      (
        'a dashed path under scale(1e4) translate(2e3)',
        _svg(
          '<g transform="scale(1e4) translate(2e3)">${_dashed('M0 0h10')}</g>',
        ),
        true,
      ),
      (
        'a dashed path under translate(2e3) scale(1e4)',
        _svg(
          '<g transform="translate(2e3) scale(1e4)">${_dashed('M0 0h1')}</g>',
        ),
        false,
      ),
      (
        'a dashed path whose implicit line after M reaches 2e7',
        _svg(_dashed('M0 0 2e7 0')),
        true,
      ),
      (
        'a dashed arc whose flags run into its end point at 2e7',
        _svg(_dashed('M0 0a1 1 0 012e7 0')),
        true,
      ),
      (
        'a dashed path under a transform the renderer cannot read',
        _svg('<g transform="wobble(1)">${_dashed('M0 0h10')}</g>'),
        true,
      ),
      for (final value in ['NaN', 'Infinity', '1e400']) ...[
        (
          'a dashed rect at x = $value',
          _svg(
            '<rect x="$value" width="1" height="1" stroke="#000" '
            'stroke-dasharray="1"/>',
          ),
          true,
        ),
        (
          'a dashed path under translate($value)',
          _svg('<g transform="translate($value)">${_dashed('M0 0h10')}</g>'),
          true,
        ),
        (
          'a dashed path under scale($value)',
          _svg('<g transform="scale($value)">${_dashed('M0 0h10')}</g>'),
          true,
        ),
        (
          'a path dashed "$value" at x = 1e17',
          _svg(
            '<path stroke="#000" stroke-dasharray="$value" '
            'd="M1e17 0h10"/>',
          ),
          true,
        ),
        (
          'a path dashed "$value" near the origin',
          _svg('<path stroke="#000" stroke-dasharray="$value" d="M0 0h10"/>'),
          false,
        ),
      ],
      (
        'a path whose own list is none, dashed by the <use> naming it',
        _svg(
          '<defs><path id="p" stroke="#000" stroke-dasharray="none" '
          'd="M1e17 0h10"/></defs><use href="#p" stroke-dasharray="1"/>',
        ),
        true,
      ),
      (
        'a path whose own list is none, used under a dashed group',
        _svg(
          '<defs><path id="p" stroke="#000" stroke-dasharray="none" '
          'd="M1e17 0h10"/></defs><g stroke-dasharray="1"><use href="#p"/></g>',
        ),
        true,
      ),
      (
        'a <use> whose own none stops the list of the dashed <use> naming it',
        _svg(
          '<defs><path id="p" stroke="#000" d="M1e17 0h10"/> '
          '<use id="u" href="#p" stroke-dasharray="none"/></defs> '
          '<use href="#u" stroke-dasharray="1"/>',
        ),
        false,
      ),
      (
        'a dashed <use> of a <use> dashed none of a path dashed none',
        _svg(
          '<defs><path id="p" stroke="#000" stroke-dasharray="none" '
          'd="M1e17 0h10"/> '
          '<use id="u" href="#p" stroke-dasharray="none"/></defs> '
          '<use href="#u" stroke-dasharray="1"/>',
        ),
        false,
      ),
      (
        'a dashed path inside a shrinking <path>, drawn by the group above',
        _svg(
          '<path transform="scale(0.0000000001)" d="M0 0"> '
          '<path stroke="#000" stroke-dasharray="1" d="$_far"/></path>',
          viewBox: '0 0 10 10',
        ),
        true,
      ),
      (
        'a path inside a <path> whose own list is none, under a dashed group',
        _svg(
          '<g stroke-dasharray="1"><path stroke-dasharray="none" d="M0 0"> '
          '<path stroke="#000" d="$_far"/></path></g>',
          viewBox: '0 0 10 10',
        ),
        true,
      ),
      (
        'a path inside a <use> whose own list is none, under a dashed group',
        _svg(
          '<g stroke-dasharray="1"><use stroke-dasharray="none"> '
          '<path stroke="#000" d="$_far"/></use></g>',
          viewBox: '0 0 10 10',
        ),
        true,
      ),
      (
        'a dashed path inside a shrinking <rect>, drawn by the group above',
        _svg(
          '<rect transform="scale(0.0000000001)" width="1" height="1"> '
          '<path stroke="#000" stroke-dasharray="1" d="$_far"/></rect>',
          viewBox: '0 0 10 10',
        ),
        true,
      ),
      (
        'a filtered shrinking <text> offsets before its own transform',
        _svg(
          '<defs>$_farOffset</defs> '
          '<text filter="url(#f)" transform="scale(0.0000000001)">'
          '$_longDashed</text>',
          viewBox: '0 0 10 10',
        ),
        true,
      ),
      (
        'a filtered <use> of a shrinking <text> offsets before its transform',
        _svg(
          '<defs>$_farOffset<text id="t" transform="scale(0.0000000001)">'
          '$_longDashed</text></defs><use href="#t" filter="url(#f)"/>',
          viewBox: '0 0 10 10',
        ),
        true,
      ),
      (
        'a filtered shrinking <tspan> offsets before its own transform',
        _svg(
          '<defs>$_farOffset</defs><text> '
          '<tspan filter="url(#f)" transform="scale(0.0000000001)">'
          '$_longDashed</tspan></text>',
          viewBox: '0 0 10 10',
        ),
        true,
      ),
      (
        'a mask on a shrinking <use> resolves in the use parent context',
        _svg(
          '<g transform="scale(0.0000000001)"><mask id="m">$_farMasked'
          '</mask></g><rect id="r" width="1" height="1"/> '
          '<use href="#r" mask="url(#m)" transform="scale(0.0000000001)"/>',
          viewBox: '0 0 10 10',
        ),
        true,
      ),
      (
        'a pattern on a shrinking <use> resolves in the use parent context',
        _svg(
          '<g transform="scale(0.0000000001)"> '
          '<pattern id="p" width="1" height="1">$_farMasked</pattern></g> '
          '<rect id="r" width="1" height="1"/> '
          '<use href="#r" fill="url(#p)" transform="scale(0.0000000001)"/>',
          viewBox: '0 0 10 10',
        ),
        true,
      ),
      for (final group in ['a', 'text', 'tspan'])
        (
          'a dashed path inside <$group transform="translate(1e17)">',
          _svg(
            '<$group transform="translate(1e17)">${_dashed('M0 0h10')}'
            '</$group>',
          ),
          true,
        ),
      (
        'a dashed path inside a <symbol transform="translate(1e17)"> used',
        _svg(
          '<defs><symbol id="s" transform="translate(1e17)">'
          '${_dashed('M0 0h10')}</symbol></defs><use href="#s"/>',
        ),
        true,
      ),
      (
        'a dashed line to x2 = 2e7',
        _svg('<line x2="2e7" stroke="#000" stroke-dasharray="1"/>'),
        true,
      ),
      for (final name in ['polyline', 'polygon'])
        (
          'a dashed $name through x = 2e7',
          _svg(
            '<$name points="0,0 2e7,0" stroke="#000" stroke-dasharray="1"/>',
          ),
          true,
        ),
      (
        'a dashed ellipse of ry = 2e7',
        _svg('<ellipse rx="1" ry="2e7" stroke="#000" stroke-dasharray="1"/>'),
        true,
      ),
      for (final corner in ['rx', 'ry'])
        (
          'a dashed rect of $corner = 2e7',
          _svg(
            '<rect width="1" height="1" $corner="2e7" stroke="#000" '
            'stroke-dasharray="1"/>',
          ),
          true,
        ),
      (
        'a dashed path under rotate(90 1e7 1e7), moved to x = 2e7',
        _svg('<g transform="rotate(90 1e7 1e7)">${_dashed('M0 0h1')}</g>'),
        true,
      ),
      (
        'a dashed path at y = 2e6 under skewX(1.5)',
        _svg('<g transform="skewX(1.5)">${_dashed('M0 2e6h1')}</g>'),
        true,
      ),
      (
        'a dashed path at x = 2e6 under skewY(1.5)',
        _svg('<g transform="skewY(1.5)">${_dashed('M2e6 0v1')}</g>'),
        true,
      ),
      (
        'a dashed quadratic whose control point is at 2e7',
        _svg(_dashed('M0 0Q2e7 0 0 0')),
        true,
      ),
      (
        'a dashed smooth quadratic whose reflected control point is at 2e7',
        _svg(_dashed('M0 0Q0 0 1e7 0T1e7 0')),
        true,
      ),
      (
        'a dashed path whose close returns to x = 1e7 before a step of 1e7',
        _svg(_dashed('M1e7 0h-2e7zh1e7')),
        true,
      ),
      (
        'a dashed path under a transform given in style',
        _svg('<g style="transform:translate(1e17)">${_dashed('M0 0h10')}</g>'),
        true,
      ),
      (
        'a path dashed by a list given in style, at x = 1e17',
        _svg('<path stroke="#000" style="stroke-dasharray:1" d="M1e17 0h10"/>'),
        true,
      ),
      (
        'a dashed path at the end of a defs-first chain of 70 <use>',
        _svg(_useChain(70)),
        false,
      ),
      (
        'a dashed line across a root width given in em',
        '<svg xmlns="http://www.w3.org/2000/svg" width="1000000em" '
            'height="1em"><line x2="100%" stroke="#000" '
            'stroke-dasharray="1"/></svg>',
        true,
      ),
    ];

    for (final (label, svg, reachesPast) in rows) {
      test('svgDashReachesPast reads $label as $reachesPast', () {
        expect(svgDashReachesPast(svg), reachesPast);
      });
    }

    test('checkSvgFile refuses a dashed shape past the reach', () async {
      final failure = await checkSvgFile(
        'icons/far.svg',
        Uint8List.fromList(utf8.encode(_svg(_dashed('M1e17 0h10')))),
      );

      expect(failure?.message, endsWith(_reachRule));
      expect(failure?.measured, isNull);
    });

    test('checkSvgFile reports the reach before the expansion', () async {
      final svg = _svg('${_expanding()}${_dashed('M1e17 0h10')}');

      expect(svgExpandedElementCount(svg), greaterThan(maxSvgExpandedElements));
      final failure = await checkSvgFile(
        'icons/far.svg',
        Uint8List.fromList(utf8.encode(svg)),
      );

      expect(failure?.message, endsWith(_reachRule));
    });
  });

  group('svg dash work', () {
    const pastCap = maxSvgDashWork + 1;

    /// A stroked path of data [d] dashed by [dashes].
    String path(String d, {String dashes = '1', String attributes = ''}) =>
        '<path stroke="#000" stroke-dasharray="$dashes" $attributes d="$d"/>';

    /// [unit] repeated to fill a 128 KiB file once [around] wraps it.
    String filled(String unit, String Function(String body) around) {
      final room = maxSvgBytes - around('').length;
      return around(unit * (room ~/ unit.length));
    }

    test('4 4 on a 10-unit line under scale(1000000) is past the cap', () {
      final svg = _svg(
        '<g transform="scale(1000000)">${path('M0 0h10', dashes: '4 4')}</g>',
      );

      expect(svgDashWork(svg), pastCap);
    });

    test('3000 on a circle of radius 16000000 is past the cap', () {
      final svg = _svg(
        '<circle stroke="#000" stroke-dasharray="3000" r="16000000"/>',
      );

      expect(svgDashWork(svg), pastCap);
    });

    test('0.02 on a circle of radius 100 counts above the commands the '
        'renderer emits for it', () {
      final svg = _svg(
        '<circle stroke="#000" stroke-dasharray="0.02" cx="50" cy="50" '
        'r="100"/>',
      );

      // The renderer emits 31,635 commands for this circle.
      expect(svgDashWork(svg), greaterThanOrEqualTo(31635));
    });

    test('a cubic whose speed is uneven counts the steps its splits take', () {
      // Small enough that each measure of the curve costs one unit.
      final svg = _svg(path('M0 0 C0 0 0 0 10 0', dashes: '0.01'));
      // The renderer emits 1,834 commands for it, one per step, and measures
      // the rest of the curve once per step plus once before the first.
      const steps = 1834;
      const measures = steps + 1;

      expect(svgDashWork(svg), greaterThanOrEqualTo(steps + measures));
    });

    test(
      'a cubic after lines a zero first dash skips counts from the move',
      () {
        final svg = _svg(
          path(
            'M0 0 L16000000 0 C16000000 0 16000000 0 16000000 0',
            dashes: '0 500',
          ),
        );

        expect(svgDashWork(svg), pastCap);
      },
    );

    test('a cubic after lines skipped past an earlier cubic counts from the '
        'line the dash stopped on', () {
      // The line h1 ends on a boundary followed by two zeros, so the renderer
      // skips the next line and measures the last cubic from x = 1.
      final svg = _svg(
        path(
          'M0 0 C0 0 0 0 0 0 h1 L8000000 0 '
          'C8000000 0 8000000 0 8000000 0',
          dashes: '1 0 0 1001',
        ),
      );

      expect(svgDashWork(svg), pastCap);
    });

    final arcsTheRendererSkips = <(String, String, String)>[
      (
        'an arc of zero radius, drawn as a line',
        'M0 0 L8000000 0 a0 0 0 0 1 1 0 L16000000 0 '
            'C16000000 0 16000000 0 16000000 0',
        '0 500',
      ),
      (
        'an arc too short for its radius, drawn as nothing',
        'M-16000000 -16000000 L0.5 0.5 a2e6 2e6 0 0 0 0 1.0001e-9 '
            'L16000000 16000000 c1 0 1 0 1 0',
        '0 4000000',
      ),
    ];
    for (final (label, d, dashes) in arcsTheRendererSkips) {
      test('a cubic after lines a zero first dash skips counts from the move '
          'across $label', () {
        expect(svgDashWork(_svg(path(d, dashes: dashes))), pastCap);
      });
    }

    test('an own list of zeros under a short group list counts the group '
        'list', () {
      final svg = _svg(
        '<g stroke-dasharray="0.001"> '
        '${path('M0 0h16000000', dashes: '0 0')}</g>',
      );

      expect(svgDashWork(svg), pastCap);
    });

    for (final own in ['NaN', 'Infinity', 'none']) {
      test('a path whose own list is $own, used with a short list, counts '
          'the short one', () {
        final svg = _svg(
          '<defs><path id="p" stroke="#000" stroke-dasharray="$own" '
          'd="M0 0h16000000"/></defs> <use href="#p" stroke-dasharray="0.001"/>',
        );

        expect(svgDashWork(svg), pastCap);
      });
    }

    test('a rounded rect whose top line a zero first dash skips counts its '
        'first corner from the move, an over-count of the 50,623 units the '
        'renderer does', () {
      final svg = _svg(
        '<rect stroke="#000" stroke-dasharray="0 500" width="1000000" '
        'height="1" rx="1"/>',
      );

      expect(svgDashWork(svg), pastCap);
    });

    final ordinaryOutlines = <(String, String)>[
      (
        'a rounded card outline dashed 4 4',
        '<rect stroke="#000" stroke-dasharray="4 4" width="1300" height="400" '
            'rx="16"/>',
      ),
      (
        'a rounded card outline dotted 0 8',
        '<rect stroke="#000" stroke-dasharray="0 8" stroke-linecap="round" '
            'width="1300" height="400" rx="16"/>',
      ),
      (
        'a rounded card outline dotted 0 4',
        '<rect stroke="#000" stroke-dasharray="0 4" stroke-linecap="round" '
            'width="1300" height="400" rx="16"/>',
      ),
      (
        'a circle of radius 100 dotted 0 6',
        '<circle stroke="#000" stroke-dasharray="0 6" stroke-linecap="round" '
            'cx="100" cy="100" r="100"/>',
      ),
      for (final dashes in ['0 4', '0 8'])
        (
          'a path card outline with arc corners dotted $dashes',
          '<path fill="none" stroke="#000" stroke-dasharray="$dashes" '
              'd="$_arcCard"/>',
        ),
    ];
    for (final (label, shape) in ordinaryOutlines) {
      test('$label stays under the cap', () {
        expect(svgDashWork(_svg(shape)), lessThanOrEqualTo(maxSvgDashWork));
      });
    }

    const skippedLine = 'M0 0 L16000000 0 C16000000 0 16000000 0 16000000 0';
    final zeroContexts = <(String, String)>[
      (
        'a <use> list',
        '<defs>${path(skippedLine, dashes: '1000', attributes: 'id="p"')}'
            '</defs> <use href="#p" stroke-dasharray="0 500"/>',
      ),
      (
        'a group list',
        '<g stroke-dasharray="0 500"> '
            '<path stroke="#000" d="$skippedLine"/></g>',
      ),
    ];
    for (final (label, inner) in zeroContexts) {
      test('a cubic after lines a zero first dash from $label skips counts '
          'from the move', () {
        expect(svgDashWork(_svg(inner)), pastCap);
      });
    }

    test('a dashed path used with a shorter list counts the shorter one', () {
      final svg = _svg(
        '<defs><path id="p" stroke="#000" stroke-dasharray="1000" '
        'd="M0 0h16000000"/></defs> <use href="#p" stroke-dasharray="0.0001"/>',
      );

      expect(svgDashWork(svg), pastCap);
    });

    test('a transform whose row sum is below its stretch counts it', () {
      const fixed = 4;
      final line = path('M0 0h1', dashes: '0.001');
      int stepsUnder(String transform) =>
          svgDashWork(_svg('<g transform="$transform">$line</g>')) - fixed;

      expect(
        stepsUnder('matrix(1 1 0 0 0 0)'),
        greaterThanOrEqualTo(math.sqrt2 * stepsUnder('scale(1)')),
      );
    });

    test(
      'an arc counts the radii the renderer scales up to its end points',
      () {
        final svg = _svg(path('M0 0 A1 1 0 0 1 2000 0'));

        // A half circle of radius 1000 is 1000 pi long: 3,142 boundaries of 1.
        expect(svgDashWork(svg), greaterThanOrEqualTo(3142));
      },
    );

    test('an undashed path dashed only by its <use> counts its steps', () {
      final direct = svgDashWork(_svg(path('M0 0h100')));
      final used = svgDashWork(
        _svg(
          '<defs><path id="p" stroke="#000" d="M0 0h100"/></defs> '
          '<use href="#p" stroke-dasharray="1"/>',
        ),
      );

      expect(used, direct);
      expect(used, greaterThanOrEqualTo(100));
    });

    test('a dashed path used 100 times counts 100 times its weight', () {
      final once = svgDashWork(_svg(path('M0 0h10')));
      final used = svgDashWork(
        _svg(
          '<defs>${path('M0 0h10', attributes: 'id="p"')}</defs>'
          '${'<use href="#p"/>' * 100}',
        ),
      );

      expect(used, 100 * once);
    });

    test('a dashed path under a filter of two layers counts twice', () {
      final once = svgDashWork(_svg(path('M0 0h10')));
      final filtered = svgDashWork(
        _svg(
          '<defs><filter id="f"><feOffset result="o"/><feMerge> '
          '<feMergeNode in="o"/><feMergeNode in="SourceGraphic"/></feMerge> '
          '</filter></defs><g filter="url(#f)">${path('M0 0h10')}</g>',
        ),
      );

      expect(filtered, 2 * once);
    });

    test('a 128 KiB path of arcs counts at least 4 fixed units per arc', () {
      const arc = 'a1 1 0 1 1 2 0';
      final svg = filled(
        arc,
        (body) => _svg(path('M0 0$body', dashes: '1000')),
      );
      final arcs = 'a1 '.allMatches(svg).length;

      expect(svgDashWork(svg), greaterThanOrEqualTo(4 * arcs));
    });

    test('a NaN or infinite period counts the fixed part alone', () {
      // A move, a line, and one boundary per value of the doubled list.
      const fixed = 4;

      expect(svgDashWork(_svg(path('M0 0h10', dashes: '1 NaN'))), fixed);
      expect(svgDashWork(_svg(path('M0 0h10', dashes: 'Infinity'))), fixed);
    });

    test('a 128 KiB file of short dashed paths saturates at the cap', () {
      final svg = filled(path('M0 0h100'), _svg);

      expect(svgDashWork(svg), pastCap);
    });

    test('the weighted resolution gives the event loop back', () async {
      final svg = filled(path('M0 0h1', dashes: '1000'), _svg);
      final counter = SvgExpansionCounter();
      final dash = SvgDashCounter();
      for (final event in parseEvents(svg)) {
        counter.feed(event);
        dash.feed(event);
      }
      while (!dash.resolveSteps(svgEventsPerClockCheck)) {}
      var isDone = false;
      bool? wasDoneWhenTimerFired;
      Timer.run(() => wasDoneWhenTimerFired = isDone);

      final work = await resolveSvgExpansion(
        counter,
        weights: dash.weights,
        cap: maxSvgDashWork,
        sliceBudget: Duration.zero,
      );
      isDone = true;

      expect(work, lessThanOrEqualTo(maxSvgDashWork));
      expect(wasDoneWhenTimerFired, isFalse);
    });

    const workRule = 'dashes into more than 65,536 units of work';
    const dashed = 'stroke="#000" stroke-dasharray="1"';
    const shrink = 'scale(0.0000000001)';
    String rootSvg(String rootAttributes, String inner) =>
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10" '
        '$rootAttributes>$inner</svg>';
    final tinyStep = 'M0 0h0.${'0' * 162}1';
    final unboundedFiles = <(String, String, String)>[
      (
        'a far path under a root transform the renderer drops',
        rootSvg(
          'transform="$shrink"',
          '<path $dashed d="M100000000000000000 0h1000"/>',
        ),
        _reachRule,
      ),
      (
        'a long path under a root transform the renderer drops',
        rootSvg('transform="$shrink"', '<path $dashed d="M0 0h16000000"/>'),
        workRule,
      ),
      (
        'a long path under a root style transform the renderer drops',
        rootSvg(
          'style="transform:$shrink"',
          '<path $dashed d="M0 0h16000000"/>',
        ),
        workRule,
      ),
      (
        'a long path used under a root transform the renderer drops',
        rootSvg(
          'transform="$shrink"',
          '<defs><path id="p" $dashed d="M0 0h16000000"/></defs> '
              '<use href="#p"/>',
        ),
        workRule,
      ),
      (
        'a path under a root matrix the renderer drops',
        rootSvg(
          'transform="matrix(0.001 0 0 0.001 0 0)"',
          '<path $dashed d="M0 0h1000000"/>',
        ),
        workRule,
      ),
      (
        'a far path under a nested svg transform the renderer drops',
        _svg(
          '<svg transform="$shrink"> '
          '<path $dashed d="M100000000000000000 0h1000"/></svg>',
        ),
        _reachRule,
      ),
      (
        'a long path under scales whose squares underflow',
        _svg(
          '<path transform="scale(1e-163) scale(1e153) scale(1e10)" $dashed '
          'd="M0 0h16000000"/>',
        ),
        workRule,
      ),
      (
        'a long path under the same scales split over groups',
        _svg(
          '<g transform="matrix(1e-163 0 0 1e-163 0 0)"> '
          '<g transform="scale(1e153)"> '
          '<path transform="scale(1e10)" $dashed d="M0 0h16000000"/> '
          '</g></g>',
        ),
        workRule,
      ),
      (
        'a step whose square underflows, scaled up and used four times',
        _svg(
          '<defs><path id="p" transform="scale(1e150) scale(1e20)" $dashed '
          'd="$tinyStep"/></defs> ${'<use href="#p"/>' * 4}',
        ),
        workRule,
      ),
      (
        'a path under scales whose left-to-right product underflows',
        _svg(
          '<g transform="scale(1e-200) scale(1e-200) scale(1e117)"> '
          '<path transform="scale(1e150) scale(1e150)" $dashed d="M0 0h1"/> '
          '</g>',
        ),
        _reachRule,
      ),
    ];
    for (final (label, svg, rule) in unboundedFiles) {
      test('checkSvgFile refuses $label', () async {
        final failure = await checkSvgFile(
          'icons/tiny.svg',
          Uint8List.fromList(utf8.encode(svg)),
        );

        expect(failure?.message, endsWith(rule));
      });
    }

    test('checkSvgFile passes a line too short for its product to stay '
        'normal', () async {
      final svg = _svg(path('M0 0h0.${'0' * 309}1', dashes: '4 4'));

      expect(
        await checkSvgFile(
          'icons/dot.svg',
          Uint8List.fromList(utf8.encode(svg)),
        ),
        isNull,
      );
    });

    test('checkSvgFile refuses a file past the dash work cap', () async {
      final svg = _svg(
        '<g transform="scale(1000000)">${path('M0 0h10', dashes: '4 4')}</g>',
      );
      final failure = await checkSvgFile(
        'icons/busy.svg',
        Uint8List.fromList(utf8.encode(svg)),
      );

      expect(
        failure?.message,
        endsWith('dashes into more than 65,536 units of work'),
      );
      expect(failure?.measured, isNull);
    });

    /// 40 rects of 4000 by 10 in a group dashed `1 1`, which a stroke would
    /// dash past the cap.
    String longRects(String group, {String rect = '', String root = ''}) =>
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 4000 400" '
        '$root><g fill="#369" $group>'
        '${'<rect width="4000" height="10" $rect/>' * 40}</g></svg>';
    const groupDash = 'stroke-dasharray="1 1"';
    final unstroked = <(String, String)>[
      ('with no stroke anywhere', longRects(groupDash)),
      ('under a group stroke of none', longRects('$groupDash stroke="none"')),
      (
        'under a group stroke of width 0',
        longRects('$groupDash stroke="#000" stroke-width="0"'),
      ),
      (
        'whose own style sets stroke none',
        longRects(
          '',
          rect: 'style="fill:#369;stroke:none;stroke-dasharray:2,1"',
        ),
      ),
      ('under a root dash list with no stroke', longRects('', root: groupDash)),
    ];
    for (final (label, svg) in unstroked) {
      test('checkSvgFile passes dashed shapes the renderer never strokes, '
          '$label', () async {
        expect(
          await checkSvgFile(
            'icons/fills.svg',
            Uint8List.fromList(utf8.encode(svg)),
          ),
          isNull,
        );
      });
    }

    final usedRects = '<use href="#r"/>' * 40;
    final stroked = <(String, String)>[
      ('under a group stroke', longRects('$groupDash stroke="#000"')),
      (
        'whose own width overrides a group stroke of width 0',
        longRects(
          '$groupDash stroke="#000" stroke-width="0"',
          rect: 'stroke-width="1"',
        ),
      ),
      (
        'whose own stroke of none a <use> stroke overrides',
        _svg(
          '<defs><rect id="r" stroke="none" $groupDash width="4000" '
          'height="10"/></defs>${usedRects.replaceAll('/>', ' stroke="#000"/>')}',
        ),
      ),
      (
        'whose own width of 0 a <use> width overrides',
        _svg(
          '<defs><rect id="r" stroke="#000" stroke-width="0" $groupDash '
          'width="4000" height="10"/></defs>'
          '${usedRects.replaceAll('/>', ' stroke-width="1"/>')}',
        ),
      ),
      (
        'whose stroke is a value the renderer may not read',
        longRects('$groupDash stroke="no-such-color"'),
      ),
      (
        'whose stroke width is NaN',
        longRects('$groupDash stroke="#000" stroke-width="NaN"'),
      ),
    ];
    for (final (label, svg) in stroked) {
      test('checkSvgFile weighs dashed shapes a stroke may reach, '
          '$label', () async {
        final failure = await checkSvgFile(
          'icons/strokes.svg',
          Uint8List.fromList(utf8.encode(svg)),
        );

        expect(
          failure?.message,
          endsWith('dashes into more than 65,536 units of work'),
        );
      });
    }
  });

  group('svg dash values', () {
    final readings = <(String, List<double>?, bool)>[
      ('4 4', [4, 4], false),
      ('4,4', [4, 4], false),
      ('4 , 4', [4, 4], false),
      ('1 -1', [1, -1], false),
      ('2pt', [2 * 96 / 72], false),
      ('1em', [14], true),
      ('1ex', [7], true),
      ('1rem', [14], true),
      ('1px', [1], false),
      ('0 0', [0, 0], false),
      ('none', <double>[], false),
      ('', null, false),
      ('1%', null, false),
      ('abc', null, false),
      (', 1', null, false),
      // The renderer strips `em`, then reads 1e-5 and scales it by 14.
      ('1e-5em', [1e-5 * 14], true),
      // double.parse reads a leading plus sign.
      ('+1', [1], false),
      // The renderer splits a leading space into an empty part, which throws.
      (' 1 1', null, false),
      // The point factor scales a value that is already tiny.
      ('1e-30pt', [1e-30 * (96 / 72)], false),
    ];

    for (final (raw, values, isFontRelative) in readings) {
      test('readSvgDashValues reads "$raw" as the renderer does', () {
        final reading = readSvgDashValues(raw);

        expect(reading?.values, values);
        if (values != null) expect(reading!.isFontRelative, isFontRelative);
      });
    }

    test('readSvgDashValues keeps what double.parse reads: NaN, infinity', () {
      expect(readSvgDashValues('-Infinity')!.values, [double.negativeInfinity]);
      expect(readSvgDashValues('NaN')!.values.single.isNaN, isTrue);
      expect(readSvgDashValues('1e400')!.values, [double.infinity]);
    });

    test('readSvgNumber resolves a percentage only against a reference', () {
      expect(readSvgNumber('50%', percentageRef: 200), 100);
      expect(readSvgNumber('50%'), isNull);
      expect(readSvgNumber('50%', percentageRef: double.infinity), isNull);
    });
  });
}
