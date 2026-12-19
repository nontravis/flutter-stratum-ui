import 'dart:convert';

import 'package:flutter_stratum_ui/src/themes/remote/remote_svg_dash.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_svg_rules.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vector_graphics_compiler/vector_graphics_compiler.dart';

import 'support/renderer_dash_work.dart';
import 'support/svg_dash_variants.dart';

/// The paths the renderer strokes, one per stroked draw command.
///
/// Measured per draw, not per distinct path: `instructions.paths` holds each
/// distinct path once, so it misses a `<use>` repeated at one place and filter
/// layers with a zero offset.
List<Path> _strokedDraws(String svg) {
  final instructions = parseWithoutOptimizers(svg);
  return [
    for (final command in instructions.commands)
      if (command.type == DrawCommandType.path &&
          command.paintId != null &&
          instructions.paints[command.paintId!].stroke != null)
        instructions.paths[command.objectId!],
  ];
}

final RegExp _dashLists = RegExp('stroke-dasharray="[^"]*"');

int _strokedCommands(String svg) =>
    _strokedDraws(svg).fold(0, (sum, path) => sum + path.commands.length);

/// Whether the renderer dashes a stroke of [svg]: its stroked draws hold more
/// commands than the same file with every dash list removed.
bool _rendererDashes(String svg) =>
    _strokedCommands(svg) > _strokedCommands(svg.replaceAll(_dashLists, ''));

String _inRoot(String body) =>
    '<svg xmlns="http://www.w3.org/2000/svg" '
    'xmlns:xlink="http://www.w3.org/1999/xlink" viewBox="0 0 100 100">'
    '$body</svg>';

/// A stroked path at x = [x] with [attributes] added.
String _shapeAt(String x, [String attributes = '']) =>
    '<path stroke="#000"$attributes d="M$x 0h10"/>';

const String _listOne = ' stroke-dasharray="1"';
const String _listNone = ' stroke-dasharray="none"';
const String _listZeros = ' stroke-dasharray="0 0"';
const String _nearX = '10';
const String _farX = '100000000000000000';

typedef _PrecedenceRow = (
  String name,
  String Function(String x) build,
  String Function(String x) control,
);

/// A `<use>` naming a shape whose own list is [own].
String _usedShape(String x, String own, String use) =>
    '<defs>${_shapeAt(x, '$own id="p"')}</defs><use href="#p"$use/>';

/// A `<use>` naming a shape whose own list is set, the control of every row
/// that draws its shape through a `<use>`.
String _usedDashedShape(String x) => _usedShape(x, _listOne, '');

/// A `<use>` with the list [use] naming the container [container] whose own
/// list is [own], holding a shape whose own list is [child]; a nested `<svg>`
/// carries the viewBox the renderer needs to read it.
String _usedContainer(
  String container,
  String x, {
  String own = '',
  String use = '',
  String child = '',
}) {
  final viewBox = container == 'svg' ? ' viewBox="0 0 100 100"' : '';
  return '<defs><$container$viewBox id="g"$own>${_shapeAt(x, child)}'
      '</$container></defs> '
      '<use href="#g"$use/>';
}

/// Each way a `<use>` names a shape with the id `p`, as the renderer reads it.
const List<(String, String)> _referenceForms = [
  ('an xlink:href', '<use xlink:href="#p"/>'),
  ('an href in a style declaration', '<use style="href:#p"/>'),
];

/// Each way an element draws a mask or pattern with the id `m`.
const List<(String, String, String)> _paintForms = [
  ('a mask attribute', 'mask', '<rect width="1" height="1" mask="url(#m)"/>'),
  (
    'a mask in a style declaration',
    'mask',
    '<rect width="1" height="1" style="mask:url(#m)"/>',
  ),
  (
    'a fill in a style declaration',
    'pattern',
    '<rect width="1" height="1" style="fill:url(#m)"/>',
  ),
  (
    'a stroke paint',
    'pattern',
    '<rect width="1" height="1" stroke="url(#m)"/>',
  ),
];

List<_PrecedenceRow> _precedenceRows() => [
  (
    'an own none under a dashed group',
    (x) => '<g$_listOne>${_shapeAt(x, _listNone)}</g>',
    (x) => _shapeAt(x, _listOne),
  ),
  (
    'an own list of zeros under a dashed group',
    (x) => '<g$_listOne>${_shapeAt(x, _listZeros)}</g>',
    (x) => _shapeAt(x, _listOne),
  ),
  (
    'a group whose own list is none inside a dashed group',
    (x) => '<g$_listOne><g$_listNone>${_shapeAt(x)}</g></g>',
    (x) => _shapeAt(x, _listOne),
  ),
  (
    'a <use> list over a shape whose own list is none',
    (x) => _usedShape(x, _listNone, _listOne),
    _usedDashedShape,
  ),
  (
    'a <use> none over a shape with its own list',
    (x) => _usedShape(x, _listOne, _listNone),
    _usedDashedShape,
  ),
  (
    'a <use> with no list over a shape with its own list',
    (x) => _usedShape(x, _listOne, ''),
    _usedDashedShape,
  ),
  (
    'a <use> with no list over a shape whose own list is none',
    (x) => _usedShape(x, _listNone, ''),
    _usedDashedShape,
  ),
  (
    'a <use> with no list under a dashed group over a shape dashed none',
    (x) =>
        '<defs>${_shapeAt(x, '$_listNone id="p"')}</defs>'
        '<g$_listOne><use href="#p"/></g>',
    _usedDashedShape,
  ),
  (
    'a <use> of zeros over a shape with its own list',
    (x) => _usedShape(x, _listOne, _listZeros),
    _usedDashedShape,
  ),
  (
    'a <use> of zeros under a dashed group over a shape dashed none',
    (x) =>
        '<defs>${_shapeAt(x, '$_listNone id="p"')}</defs>'
        '<g$_listOne><use href="#p"$_listZeros/></g>',
    _usedDashedShape,
  ),
  (
    'a <use> of a <use> whose own list is none, under a dashed <use>',
    (x) =>
        '<defs>${_shapeAt(x, ' id="p"')}<use id="u" href="#p"$_listNone/> '
        '</defs><use href="#u"$_listOne/>',
    (x) =>
        '<defs>${_shapeAt(x, '$_listOne id="p"')}<use id="u" href="#p"/> '
        '</defs><use href="#u"/>',
  ),
  (
    'a dashed <use> of a <use> with no list, over a shape with no list',
    (x) =>
        '<defs>${_shapeAt(x, ' id="p"')}<use id="u" href="#p"/></defs> '
        '<use href="#u"$_listOne/>',
    (x) =>
        '<defs>${_shapeAt(x, '$_listOne id="p"')}<use id="u" href="#p"/> '
        '</defs><use href="#u"/>',
  ),
  for (final container in ['g', 'symbol', 'a', 'text', 'tspan', 'svg']) ...[
    (
      'a <use> none naming a <$container> with its own list',
      (x) => _usedContainer(container, x, own: _listOne, use: _listNone),
      (x) => _usedContainer(container, x, child: _listOne),
    ),
    (
      'a <use> list naming a <$container> whose own list is none',
      (x) => _usedContainer(container, x, own: _listNone, use: _listOne),
      (x) => _usedContainer(container, x, child: _listOne),
    ),
    (
      'a <use> list naming a <$container> with no list',
      (x) => _usedContainer(container, x, use: _listOne),
      (x) => _usedContainer(container, x, child: _listOne),
    ),
    (
      'a <use> list naming a <$container> whose own list is zeros',
      (x) => _usedContainer(container, x, own: _listZeros, use: _listOne),
      (x) => _usedContainer(container, x, child: _listOne),
    ),
    // The renderer draws no shape a used nested <svg> holds, so only the
    // rows on the container's own list are checked for it.
    if (container != 'svg')
      (
        'a <use> list naming a <$container> over a shape dashed none',
        (x) => _usedContainer(container, x, use: _listOne, child: _listNone),
        (x) => _usedContainer(container, x, child: _listOne),
      ),
  ],
  (
    'a shape with no list in a mask a dashed group references',
    (x) =>
        '<defs><mask id="m">${_shapeAt(x)}</mask></defs> '
        '<g$_listOne mask="url(#m)"><rect width="1" height="1"/></g>',
    (x) =>
        '<defs><mask id="m">${_shapeAt(x, _listOne)}</mask></defs> '
        '<g mask="url(#m)"><rect width="1" height="1"/></g>',
  ),
  (
    'a shape with no list in a mask a dashed rect references',
    (x) =>
        '<defs><mask id="m">${_shapeAt(x)}</mask></defs> '
        '<rect width="1" height="1"$_listOne mask="url(#m)"/>',
    (x) =>
        '<defs><mask id="m">${_shapeAt(x, _listOne)}</mask></defs> '
        '<rect width="1" height="1" mask="url(#m)"/>',
  ),
  (
    'a shape with no list in a pattern filling a shape in a dashed group',
    (x) =>
        '<defs><pattern id="t" width="1" height="1">${_shapeAt(x)}</pattern> '
        '</defs><g$_listOne><rect width="1" height="1" fill="url(#t)"/></g>',
    (x) =>
        '<defs><pattern id="t" width="1" height="1">${_shapeAt(x, _listOne)}'
        '</pattern></defs><rect width="1" height="1" fill="url(#t)"/>',
  ),
  (
    'a shape with no list in a mask held by a dashed group',
    (x) =>
        '<g$_listOne><mask id="m">${_shapeAt(x)}</mask></g> '
        '<rect width="1" height="1" mask="url(#m)"/>',
    (x) =>
        '<defs><mask id="m">${_shapeAt(x, _listOne)}</mask></defs> '
        '<rect width="1" height="1" mask="url(#m)"/>',
  ),
  (
    'a shape nested in a <path> dashed none under a dashed group',
    (x) => '<g$_listOne><path$_listNone d="M0 0">${_shapeAt(x)}</path></g>',
    (x) => _shapeAt(x, _listOne),
  ),
  (
    'a shape nested in a <use> dashed none under a dashed group',
    (x) => '<g$_listOne><use$_listNone>${_shapeAt(x)}</use></g>',
    (x) => _shapeAt(x, _listOne),
  ),
  (
    'a shape with no list in a <symbol> held by a dashed group, used',
    (x) =>
        '<g$_listOne><symbol id="s">${_shapeAt(x)}</symbol></g> '
        '<use href="#s"/>',
    (x) => _usedContainer('symbol', x, child: _listOne),
  ),
  (
    'a shape with no list in a <pattern> held by a dashed group, filling',
    (x) =>
        '<g$_listOne><pattern id="t" width="1" height="1">${_shapeAt(x)}'
        '</pattern></g><rect width="1" height="1" fill="url(#t)"/>',
    (x) =>
        '<defs><pattern id="t" width="1" height="1">${_shapeAt(x, _listOne)}'
        '</pattern></defs><rect width="1" height="1" fill="url(#t)"/>',
  ),
  for (final (form, draw) in _referenceForms)
    (
      'a dashed shape in <defs> drawn through $form',
      (x) => '<defs>${_shapeAt(x, '$_listOne id="p"')}</defs>$draw',
      (x) => '<defs>${_shapeAt(x, '$_listOne id="p"')}</defs>$draw',
    ),
  for (final (form, holder, draw) in _paintForms)
    (
      'a dashed shape in a <$holder> drawn through $form',
      (x) =>
          '<defs><$holder id="m" width="1" height="1">'
          '${_shapeAt(x, _listOne)}</$holder></defs>$draw',
      (x) =>
          '<defs><$holder id="m" width="1" height="1">'
          '${_shapeAt(x, _listOne)}</$holder></defs>$draw',
    ),
  (
    'a shape in <defs> inside a dashed group, drawn by a plain <use>',
    (x) =>
        '<g$_listOne><defs>${_shapeAt(x, ' id="p"')}</defs></g>'
        '<use href="#p"/>',
    _usedDashedShape,
  ),
  (
    'a shape inside a dashed group in <defs>, drawn by a plain <use>',
    (x) =>
        '<defs><g$_listOne>${_shapeAt(x, ' id="p"')}</g></defs>'
        '<use href="#p"/>',
    _usedDashedShape,
  ),
];

void main() {
  final ordinary = svgDashVariants().where((v) => !v.refused).toList();

  group('a shape is dashed exactly when the renderer dashes it', () {
    for (final (name, build, control) in _precedenceRows()) {
      test(name, () {
        final far = svgDashReachesPast(_inRoot(build(_farX)));
        if (!_rendererDashes(_inRoot(control(_nearX)))) {
          expect(far, isTrue, reason: 'the oracle cannot see this content');
          return;
        }

        expect(far, _rendererDashes(_inRoot(build(_nearX))));
      });
    }
  });

  group('the oracle counts what the renderer emits', () {
    for (final variant in ordinary) {
      test('the oracle emitted command count matches the renderer: '
          '${variant.name}', () {
        final dashed = _strokedDraws(variant.svg);
        final plain = _strokedDraws(variant.build(null));

        expect(dashed, variant.drawsNothing ? isEmpty : isNotEmpty);
        expect(dashed.length, plain.length);
        for (var i = 0; i < dashed.length; i++) {
          final work = rendererDashWork(plain[i], variant.intervals);
          expect(work.emitted, dashed[i].commands.length);
          expect(work.boundaries, lessThanOrEqualTo(work.emitted));
        }
      });
    }
  });

  for (final variant in svgDashVariants()) {
    if (variant.refused) {
      test('a hostile dashed file is refused with its rule, never compiled: '
          '${variant.name}', () async {
        final failure = await checkSvgFile('a.svg', utf8.encode(variant.svg));

        expect(failure, isNotNull);
        expect(failure!.message, contains(variant.rule));
      });
      continue;
    }
    test('the dash work count is never below what the renderer does: '
        '${variant.name}', () async {
      final failure = await checkSvgFile('a.svg', utf8.encode(variant.svg));
      expect(failure, isNull, reason: 'the install passes the file');

      final dashed = _strokedDraws(variant.svg);
      final plain = _strokedDraws(variant.build(null));
      var renderer = 0;
      for (var i = 0; i < dashed.length; i++) {
        final work = rendererDashWork(plain[i], variant.intervals);
        renderer += dashed[i].commands.length + work.measureUnits;
      }

      expect(svgDashWork(variant.svg), greaterThanOrEqualTo(renderer));
    }, timeout: const Timeout(Duration(minutes: 2)));

    test('an ordinary dashed file passes the reach rule and the renderer '
        'draws it within the reach: ${variant.name}', () {
      expect(svgDashReachesPast(variant.svg), isFalse);

      for (final path in _strokedDraws(variant.build(null))) {
        final bounds = path.bounds();
        for (final edge in [
          bounds.left,
          bounds.top,
          bounds.right,
          bounds.bottom,
        ]) {
          expect(edge.abs(), lessThanOrEqualTo(maxSvgDashReach));
        }
      }
    });
  }
}
