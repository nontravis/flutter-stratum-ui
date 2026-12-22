import 'dart:convert';

import 'package:flutter_stratum_ui/src/themes/remote/remote_svg_rules.dart';

/// One svg file the parity test counts and compiles.
///
/// [refused] is whether the expansion count passes the cap, so the install
/// refuses the file; the test compiles only a file that is not refused.
/// [drawsNothing] marks a compiled file the renderer draws nothing for, such as
/// a cycle that resolves empty; every other compiled file must draw.
class SvgReferenceVariant {
  const new(
    this.name,
    this.svg, {
    this.refused = false,
    this.drawsNothing = false,
  });

  final String name;
  final String svg;
  final bool refused;
  final bool drawsNothing;
}

const String _path = '<path d="M0 0h1v1z"/>';
const String _evenOddPath = '<path d="M0 0h1v1z" clip-rule="evenodd"/>';
final String _unreferenced = _join([
  '<linearGradient id="g"><stop offset="0"/><stop offset="1"/>',
  '</linearGradient>',
]);

String _root(String body, {String rootAttributes = ''}) => _join([
  '<svg xmlns="http://www.w3.org/2000/svg" ',
  'xmlns:xlink="http://www.w3.org/1999/xlink" ',
  'viewBox="0 0 100 100"$rootAttributes>$body</svg>',
]);

String _paths(int count, [String attributes = '']) => [
  for (var i = 0; i < count; i++)
    '<path d="M${i % 97} ${(i ~/ 97) % 97}h1v1z"$attributes/>',
].join();

/// Paths whose clip rule alternates, so a clip of them cannot merge.
String _alternatingPaths(int count) => [
  for (var i = 0; i < count; i++)
    if (i.isEven) _path else _evenOddPath,
].join();

String _uses(String id, int count, [String attributes = '']) => [
  for (var i = 0; i < count; i++)
    '<use href="#$id" x="${i % 97}" y="${i ~/ 97}"$attributes/>',
].join();

String _repeat(String text, int count) => text * count;

String _join(List<String> parts) => parts.join();

const List<String> _filterPrimitives = [
  '<feGaussianBlur stdDeviation="1"/>',
  '<feOffset dx="1" dy="1"/>',
  '<feGaussianBlur stdDeviation="2" in="SourceAlpha"/>',
  '<feOffset dx="2" dy="2" in="SourceAlpha"/>',
];

String _mergeFilter(String id, int nodes) => _join([
  '<filter id="$id"><feMerge>',
  '${_repeat('<feMergeNode in="SourceGraphic"/>', nodes)}</feMerge></filter>',
]);

/// A filter whose merge nodes each read the one before twice.
String _doublingFilter(String id, int levels) {
  final filter = StringBuffer(
    '<filter id="$id"><feOffset dx="1" result="r0"/>',
  );
  for (var i = 1; i <= levels; i++) {
    filter.write(
      _join([
        '<feMerge result="r$i"><feMergeNode in="r${i - 1}"/>',
        '<feMergeNode in="r${i - 1}"/></feMerge>',
      ]),
    );
  }
  filter.write('</filter>');
  return filter.toString();
}

String _fanOut(
  int paths,
  int uses, {
  String pathAttributes = '',
  String defsBefore = '',
}) => _root(
  _join([
    '<defs>$defsBefore<g id="a">${_paths(paths, pathAttributes)}</g></defs>',
    _uses('a', uses),
  ]),
);

/// The most paths a fan-out of [uses] copies can hold within the size cap.
int _mostFanOutPaths(int uses) {
  var low = 0;
  var high = 20000;
  while (low < high) {
    final middle = (low + high + 1) ~/ 2;
    if (utf8.encode(_fanOut(middle, uses)).length <= maxSvgBytes) {
      low = middle;
    } else {
      high = middle - 1;
    }
  }
  return low;
}

SvgReferenceVariant _nestedFanOut(int paths, int fan) => SvgReferenceVariant(
  'nested fan-out $paths x $fan^3',
  _root(
    _join([
      '<defs><g id="a">${_paths(paths)}</g>',
      '<g id="b">${_uses('a', fan)}</g>',
      '<g id="c">${_uses('b', fan)}</g></defs>',
      _uses('c', fan),
    ]),
  ),
  refused: true,
);

SvgReferenceVariant _chain(int depth, int paths) {
  final defs = StringBuffer('<g id="g0">${_paths(paths)}</g>');
  for (var i = 1; i < depth; i++) {
    defs.write('<g id="g$i"><use href="#g${i - 1}"/>${_paths(paths)}</g>');
  }
  return SvgReferenceVariant(
    'chain of $depth groups x $paths paths',
    _root('<defs>$defs</defs><use href="#g${depth - 1}"/>'),
  );
}

SvgReferenceVariant _cycle(int paths) => SvgReferenceVariant(
  'cycle a-b-a x $paths paths',
  _root(
    _join([
      '<defs><g id="a"><use href="#b"/>${_paths(paths)}</g>',
      '<g id="b"><use href="#a"/>${_paths(paths)}</g></defs>',
      '<use href="#a"/>',
    ]),
  ),
);

SvgReferenceVariant _flatAtSizeCap() {
  var low = 0;
  var high = 20000;
  while (low < high) {
    final middle = (low + high + 1) ~/ 2;
    if (utf8.encode(_root(_paths(middle))).length <= maxSvgBytes) {
      low = middle;
    } else {
      high = middle - 1;
    }
  }
  return SvgReferenceVariant('flat file at the size cap', _root(_paths(low)));
}

final String _clipAndMaskDefs = _join([
  '<clipPath id="c"><rect width="50" height="50"/></clipPath>',
  '<mask id="m"><rect width="100" height="100" fill="#fff"/></mask>',
]);
const String _layered = ' opacity=".5" clip-path="url(#c)" mask="url(#m)"';

SvgReferenceVariant _layeredFanOut(
  int paths,
  int uses, {
  bool refused = false,
}) => SvgReferenceVariant(
  'layered fan-out $paths x $uses',
  _fanOut(paths, uses, pathAttributes: _layered, defsBefore: _clipAndMaskDefs),
  refused: refused,
);

/// A frame of [paths] paths under [clips] nested groups, each clipped by one
/// rect, as a design tool exports a clipped frame.
SvgReferenceVariant _clippedFrame(int paths, int clips) => SvgReferenceVariant(
  '$paths paths under $clips nested clips of one rect',
  _root(
    _join([
      '<defs>',
      for (var i = 0; i < clips; i++)
        '<clipPath id="c$i"><rect width="50" height="50"/></clipPath>',
      '</defs>',
      for (var i = 0; i < clips; i++) '<g clip-path="url(#c$i)">',
      _paths(paths),
      _repeat('</g>', clips),
    ]),
  ),
);

SvgReferenceVariant _small(
  String name,
  String body, {
  String rootAttributes = '',
  bool refused = false,
  bool drawsNothing = false,
}) => SvgReferenceVariant(
  name,
  _root(body, rootAttributes: rootAttributes),
  refused: refused,
  drawsNothing: drawsNothing,
);

/// The generated files and the small files each count rule must not
/// undercount.
///
/// A dashed shape that is both filled and stroked draws twice per element;
/// that bounded constant stays outside the count, so no case holds one.
List<SvgReferenceVariant> svgReferenceVariants() => [
  SvgReferenceVariant('fan-out 100 x 999', _fanOut(100, 999), refused: true),
  SvgReferenceVariant('fan-out 1000 x 999', _fanOut(1000, 999), refused: true),
  SvgReferenceVariant(
    'fan-out at the size cap x 999',
    _fanOut(_mostFanOutPaths(999), 999),
    refused: true,
  ),
  SvgReferenceVariant(
    'fan-out 1000 x 1001',
    _fanOut(1000, 1001),
    refused: true,
  ),
  _nestedFanOut(1000, 9),
  _chain(60, 50),
  _cycle(100),
  _flatAtSizeCap(),
  _layeredFanOut(20, 45),
  _layeredFanOut(100, 999, refused: true),
  _small(
    'use copies of one group',
    '<defs><g id="a">${_paths(100)}</g></defs>${_uses('a', 50)}',
  ),
  _small(
    'use holding both href and xlink:href',
    _join([
      '<defs><g id="a">${_paths(100)}</g><g id="b">${_paths(10)}</g></defs>',
      _repeat('<use href="#a" xlink:href="#b"/>', 20),
      _repeat('<use xlink:href="#a" href="#b"/>', 20),
    ]),
  ),
  _small(
    'use naming an id the file lacks',
    '${_paths(100)}${_repeat('<use href="#missing"/>', 30)}',
  ),
  _small(
    'url reference naming an id the file lacks',
    '${_paths(100)}${_repeat('<g mask="url(#missing)">$_path</g>', 30)}',
  ),
  _small(
    'one id held by several groups',
    _join([
      '<defs><g id="a">${_paths(5)}</g><g id="a">${_paths(300)}</g>',
      '<g id="a">${_paths(20)}</g></defs>${_uses('a', 15)}',
    ]),
  ),
  _small(
    'one id held by a mask and a group',
    _join([
      '<mask id="m">${_paths(5)}</mask><g id="m">${_paths(300)}</g>',
      _repeat('<g mask="url(#m)">$_path</g>', 15),
    ]),
  ),
  _small(
    'clip-path of 50 paths on 50 paths',
    _join([
      '<clipPath id="c">${_paths(50)}</clipPath>',
      '<g clip-path="url(#c)">${_paths(50)}</g>',
    ]),
  ),
  _small(
    'clip-path of alternating clip rules on 50 paths',
    _join([
      '<clipPath id="c">${_alternatingPaths(50)}</clipPath>',
      '<g clip-path="url(#c)">${_paths(50)}</g>',
    ]),
  ),
  _clippedFrame(2000, 1),
  _clippedFrame(700, 2),
  _clippedFrame(300, 3),
  _small(
    'clip-path of 100 alternating clip rules on 100 paths',
    _join([
      '<clipPath id="c">${_alternatingPaths(100)}</clipPath>',
      '<g clip-path="url(#c)">${_paths(100)}</g>',
    ]),
    refused: true,
  ),
  _small(
    'clip-path of evenodd paths on 100 paths',
    _join([
      '<clipPath id="c">${_repeat(_evenOddPath, 20)}</clipPath>',
      '<g clip-path="url(#c)">${_paths(100)}</g>',
    ]),
  ),
  _small(
    'clip-path whose groups set alternating clip rules on 100 paths',
    _join([
      '<clipPath id="c" clip-rule="evenodd">',
      _repeat('<g clip-rule="evenodd">$_path</g><g>$_path</g>', 20),
      '</clipPath><g clip-path="url(#c)">${_paths(100)}</g>',
    ]),
  ),
  _small(
    'clip-path whose use names an evenodd path on 100 paths',
    _join([
      '<defs><g id="e">$_evenOddPath</g></defs>',
      '<clipPath id="c">$_path<use href="#e"/>$_path</clipPath>',
      '<g clip-path="url(#c)">${_paths(100)}</g>',
    ]),
  ),
  _small(
    'clip-path whose style and attribute clip rules disagree on 100 paths',
    _join([
      '<clipPath id="c">',
      _repeat(
        _join([
          '<path d="M0 0h1v1z" clip-rule="evenodd" style="clip-rule:nonzero"/>',
          '<path d="M0 0h1v1z" style="clip-rule:nonzero" clip-rule="evenodd"/>',
        ]),
        10,
      ),
      '</clipPath><g clip-path="url(#c)">${_paths(100)}</g>',
    ]),
  ),
  _small(
    'clip-path of 4 paths on 3 paths',
    _join([
      '<clipPath id="c">${_paths(4)}</clipPath>',
      '<g clip-path="url(#c)">${_paths(3)}</g>',
    ]),
  ),
  _small(
    'nested clip-paths',
    _join([
      '<clipPath id="c">${_alternatingPaths(10)}</clipPath>',
      '<clipPath id="d">${_alternatingPaths(10)}</clipPath>',
      '<g clip-path="url(#c)"><g clip-path="url(#d)">${_paths(10)}</g></g>',
    ]),
  ),
  _small(
    'clip-path of use copies on 30 paths',
    _join([
      '<defs><g id="p">${_alternatingPaths(10)}</g></defs>',
      '<clipPath id="c">${_repeat('<use href="#p"/>', 5)}</clipPath>',
      '<g clip-path="url(#c)">${_paths(30)}</g>',
    ]),
  ),
  _small(
    'clip-path of defs, mask, pattern, and symbol paths',
    _join([
      '<clipPath id="c"><defs>${_alternatingPaths(20)}</defs>',
      '<mask>${_alternatingPaths(20)}</mask>',
      '<pattern>${_alternatingPaths(20)}</pattern>',
      '<symbol>${_alternatingPaths(20)}</symbol></clipPath>',
      '<g clip-path="url(#c)">${_paths(20)}</g>',
    ]),
  ),
  _small(
    'clip-path on a group that use copies',
    _join([
      '<clipPath id="c">${_alternatingPaths(10)}</clipPath>',
      '<defs><g id="a" clip-path="url(#c)">${_paths(20)}</g></defs>',
      _uses('a', 10),
    ]),
  ),
  _small(
    'clip-path on a child of a group that use copies',
    _join([
      '<clipPath id="c">${_alternatingPaths(10)}</clipPath>',
      '<defs><g id="a"><g clip-path="url(#c)">${_paths(20)}</g></g></defs>',
      _uses('a', 10),
    ]),
  ),
  _small(
    'clip-path on the use element',
    _join([
      '<clipPath id="c">${_alternatingPaths(10)}</clipPath>',
      '<defs><g id="a">${_paths(20)}</g></defs>',
      _uses('a', 10, ' clip-path="url(#c)"'),
    ]),
  ),
  _small(
    'clip-path whose use copies a clipped group',
    _join([
      '<defs><g id="a">${_alternatingPaths(40)}',
      '<g clip-path="url(#c)">${_paths(40)}</g></g></defs>',
      '<clipPath id="c"><use href="#a"/></clipPath><use href="#a"/>',
    ]),
  ),
  _small(
    'clip-path whose use copies a group that is also drawn',
    _join([
      '<defs><g id="a">${_alternatingPaths(20)}',
      '<g clip-path="url(#c)">${_paths(10)}</g></g></defs>',
      '<clipPath id="c"><use href="#a"/></clipPath>${_uses('a', 3)}',
    ]),
  ),
  _small(
    'clip-path whose use copies its own group',
    _join([
      '<defs><g id="a">${_alternatingPaths(20)}<use href="#a"/></g></defs>',
      '<clipPath id="c"><use href="#a"/><use href="#a"/></clipPath>',
      '<g clip-path="url(#c)">${_paths(20)}</g>',
    ]),
  ),
  _small(
    'clip-path whose use copies a group of use copies',
    _join([
      '<defs><g id="b">${_alternatingPaths(10)}</g>',
      '<g id="a"><use href="#b"/><use href="#b"/></g></defs>',
      '<clipPath id="c"><use href="#a"/><use href="#a"/></clipPath>',
      '<g clip-path="url(#c)">${_paths(20)}</g>',
    ]),
  ),
  _small(
    'clip-path with an empty id',
    _join([
      '<clipPath id="">${_alternatingPaths(50)}</clipPath>',
      '<g clip-path="url(#)">${_paths(50)}</g>',
    ]),
  ),
  _small(
    'clip-path and mask on one group',
    _join([
      '<clipPath id="c">${_alternatingPaths(10)}</clipPath>',
      '<mask id="m">${_paths(100)}</mask>',
      '<g clip-path="url(#c)" mask="url(#m)">${_paths(50)}</g>',
    ]),
  ),
  _small(
    'clip-path and pattern fill on one group',
    _join([
      '<pattern id="pt" width="1" height="1">${_paths(50)}</pattern>',
      '<clipPath id="c">${_alternatingPaths(10)}</clipPath>',
      '<g clip-path="url(#c)" fill="url(#pt)">${_paths(20)}</g>',
    ]),
  ),
  _small(
    'mask on 50 groups of one path',
    _join([
      '<mask id="m">${_paths(100)}</mask>',
      _repeat('<g mask="url(#m)">$_path</g>', 50),
    ]),
  ),
  _small(
    'mask on a group that use copies',
    _join([
      '<mask id="m">${_paths(100)}</mask>',
      '<defs><g id="a" mask="url(#m)">${_paths(5)}</g></defs>',
      _uses('a', 20),
    ]),
  ),
  _small(
    'mask holding a use of itself',
    _join([
      '<mask id="m">${_paths(200)}<use href="#m"/></mask>',
      '<g mask="url(#m)">$_path</g>',
    ]),
  ),
  _small(
    'mask holding a use of itself, small',
    '<mask id="m">$_path<use href="#m"/></mask><g mask="url(#m)"/>',
    drawsNothing: true,
  ),
  _small(
    'mask of 5 paths on 3 groups',
    _join([
      '<mask id="m">${_paths(5)}</mask>',
      _repeat('<g mask="url(#m)">$_path</g>', 3),
    ]),
  ),
  _small(
    'pattern fill on 20 paths',
    _join([
      '<pattern id="p" width="1" height="1">${_paths(50)}</pattern>',
      _repeat('<path fill="url(#p)" d="M0 0h1v1z"/>', 20),
    ]),
  ),
  _small(
    'pattern fill on a group that use copies',
    _join([
      '<pattern id="p" width="1" height="1">${_paths(50)}</pattern>',
      '<defs><g id="a" fill="url(#p)">${_paths(5)}</g></defs>',
      _uses('a', 20),
    ]),
  ),
  _small(
    'pattern fill on a child of a group that use copies',
    _join([
      '<pattern id="p" width="1" height="1">${_paths(50)}</pattern>',
      '<defs><g id="a"><g fill="url(#p)">${_paths(5)}</g></g></defs>',
      _uses('a', 20),
    ]),
  ),
  _small(
    'pattern fill on a group of 50 paths',
    _join([
      '<pattern id="p" width="1" height="1">${_paths(50)}</pattern>',
      '<g fill="url(#p)">${_paths(50)}</g>',
    ]),
  ),
  _small(
    'gradient fill on 100 paths',
    '$_unreferenced${_repeat('<path fill="url(#g)" d="M0 0h1v1z"/>', 100)}',
  ),
  _small(
    'filter of 20 merge nodes on a group of 100 paths',
    _join([
      '<defs>${_mergeFilter('f', 20)}</defs>',
      '<g filter="url(#f)">${_paths(100)}</g>',
    ]),
  ),
  _small(
    'filter of 20 merge nodes on each of 100 paths',
    _join([
      '<defs>${_mergeFilter('f', 20)}</defs>',
      _repeat('<path filter="url(#f)" d="M0 0h1v1z"/>', 100),
    ]),
  ),
  _small(
    'filter of 10 doubling merges on one path',
    _join([
      '<defs>${_doublingFilter('f', 10)}</defs>',
      '<path filter="url(#f)" d="M0 0h1v1z"/>',
    ]),
  ),
  _small(
    'filter of 4 doubling merges on 100 paths',
    _join([
      '<defs>${_doublingFilter('f', 4)}</defs>',
      '<g filter="url(#f)">${_paths(100)}</g>',
    ]),
  ),
  _small(
    'filter of 5 doubling merges on 100 paths',
    _join([
      '<defs>${_doublingFilter('f', 5)}</defs>',
      '<g filter="url(#f)">${_paths(100)}</g>',
    ]),
  ),
  _small(
    'two-layer filter on 8 nested groups',
    _join([
      '<defs>${_mergeFilter('f', 2)}</defs>',
      '${_repeat('<g filter="url(#f)">', 8)}$_path${_repeat('</g>', 8)}',
    ]),
  ),
  _small(
    'filter of 20 merge nodes on a text of 10 runs',
    _join([
      '<defs>${_mergeFilter('f', 20)}</defs>',
      '<text filter="url(#f)">${_repeat('x<!---->', 10)}</text>',
    ]),
  ),
  _small(
    'filter of 20 merge nodes on a use of 50 paths',
    _join([
      '<defs>${_mergeFilter('f', 20)}<g id="a">${_paths(50)}</g></defs>',
      _uses('a', 5, ' filter="url(#f)"'),
    ]),
  ),
  _small(
    'filter with one blur on a group of 100 paths',
    _join([
      '<defs><filter id="f"><feGaussianBlur stdDeviation="1"/></filter></defs>',
      '<g filter="url(#f)">${_paths(100)}</g>',
    ]),
  ),
  _small(
    'filter with 1 to 4 primitives on 100 paths',
    [
      for (var count = 1; count <= 4; count++)
        _join([
          '<filter id="f$count">',
          ..._filterPrimitives.take(count),
          '</filter><g filter="url(#f$count)">${_paths(100)}</g>',
        ]),
    ].join(),
  ),
  _small(
    'filter named by a style value',
    _join([
      '<defs>${_mergeFilter('f', 20)}</defs>',
      '<g style="filter:url(#f)">${_paths(100)}</g>',
    ]),
  ),
  _small(
    'filter that comes after the group it filters',
    '<g filter="url(#f)">${_paths(100)}</g><defs>${_mergeFilter('f', 20)}</defs>',
  ),
  _small(
    'filter id held twice, the larger last',
    _join([
      '<defs>${_mergeFilter('f', 2)}${_mergeFilter('f', 30)}</defs>',
      '<g filter="url(#f)">${_paths(100)}</g>',
    ]),
  ),
  _small(
    'filter with an empty id',
    _join([
      '<defs>${_mergeFilter('', 20)}</defs>',
      '<g filter="url(#)">${_paths(100)}</g>',
    ]),
  ),
  _small(
    'filter without an id named by url(#null)',
    _join([
      '<defs><filter><feMerge>${_repeat('<feMergeNode/>', 20)}</feMerge>',
      '</filter></defs><g filter="url(#null)">${_paths(100)}</g>',
    ]),
  ),
  _small(
    'filter with the id inherit named by url(#null)',
    _join([
      '<defs><filter id="inherit"><feMerge>${_repeat('<feMergeNode/>', 20)}',
      '</feMerge></filter></defs><g filter="url(#null)">${_paths(100)}</g>',
    ]),
  ),
  _small(
    'filter merges that read implicit result names',
    _join([
      '<defs><filter id="f"><feOffset dx="1"/>',
      '<feMerge><feMergeNode in="implicit_result_0"/>',
      '<feMergeNode in="implicit_result_0"/></feMerge>',
      '<feMerge><feMergeNode in="implicit_result_1"/>',
      '<feMergeNode in="implicit_result_1"/></feMerge>',
      '<feMerge><feMergeNode in="implicit_result_2"/>',
      '<feMergeNode in="implicit_result_2"/></feMerge>',
      '</filter></defs><g filter="url(#f)">${_paths(100)}</g>',
    ]),
  ),
  _small(
    'filter merges named by style values',
    _join([
      '<defs><filter id="f"><feMerge style="result:a"><feMergeNode/>',
      '<feMergeNode/></feMerge><feMerge><feMergeNode style="in:a"/>',
      '<feMergeNode style="in:a"/><feMergeNode style="in:a"/></feMerge>',
      '</filter></defs><g filter="url(#f)">${_paths(50)}</g>',
    ]),
  ),
  _small(
    'filter merges that read their default input',
    _join([
      '<defs><filter id="f"><feOffset dx="1"/><feMerge><feMergeNode/>',
      '<feMergeNode/></feMerge><feMerge><feMergeNode/><feMergeNode/>',
      '<feMergeNode/></feMerge></filter></defs>',
      '<g filter="url(#f)">${_paths(100)}</g>',
    ]),
  ),
  _small(
    'filter merge that reads a result named later',
    _join([
      '<defs><filter id="f"><feMerge result="z"><feMergeNode in="y"/>',
      '<feMergeNode in="y"/></feMerge><feMerge result="y"><feMergeNode/>',
      '<feMergeNode/></feMerge><feOffset in="z" dx="1"/></filter></defs>',
      '<g filter="url(#f)">${_paths(100)}</g>',
    ]),
  ),
  _small(
    'filter on a tspan',
    _join([
      '<defs>${_mergeFilter('f', 20)}</defs><text>a<tspan filter="url(#f)">',
      '${_repeat('x<!---->', 10)}</tspan></text>',
    ]),
  ),
  _small(
    'filter on a symbol that use copies',
    _join([
      '<defs>${_mergeFilter('f', 20)}</defs>',
      '<symbol id="s" filter="url(#f)">${_paths(20)}</symbol>',
      _uses('s', 5),
    ]),
  ),
  _small(
    'filter on a mask',
    _join([
      '<defs>${_mergeFilter('f', 20)}</defs>',
      '<mask id="m" filter="url(#f)">${_paths(20)}</mask>',
      _repeat('<g mask="url(#m)">$_path</g>', 5),
    ]),
  ),
  _small(
    'filter inside a pattern tile',
    _join([
      '<defs>${_mergeFilter('f', 20)}</defs>',
      '<pattern id="pt" width="1" height="1">',
      '<g filter="url(#f)">${_paths(20)}</g></pattern>',
      _repeat('<path fill="url(#pt)" d="M0 0h1v1z"/>', 5),
    ]),
  ),
  _small(
    'filter on a group a clip-path use copies',
    _join([
      '<defs>${_mergeFilter('f', 20)}',
      '<g id="a" filter="url(#f)">${_alternatingPaths(20)}</g></defs>',
      '<clipPath id="c"><use href="#a"/></clipPath>',
      '<g clip-path="url(#c)">${_paths(20)}</g>',
    ]),
  ),
  _small(
    'filter and clip-path on one group',
    _join([
      '<defs>${_mergeFilter('f', 10)}</defs>',
      '<clipPath id="c">${_alternatingPaths(10)}</clipPath>',
      '<g filter="url(#f)" clip-path="url(#c)">${_paths(20)}</g>',
    ]),
  ),
  _small(
    'text of 50 runs copied by 20 uses',
    _join([
      '<defs><g id="a"><text>${_repeat('x<!---->', 50)}</text></g></defs>',
      _uses('a', 20),
    ]),
  ),
  _small(
    'text of 300 runs copied by 10 uses',
    _join([
      '<defs><g id="a"><text>${_repeat('x<!---->', 300)}</text></g></defs>',
      _uses('a', 10),
    ]),
  ),
  _small(
    'text with tspans',
    '<text>a<tspan>b</tspan>c<tspan>d<tspan>e</tspan></tspan></text>',
  ),
  _small(
    'text with cdata runs',
    '<text><![CDATA[a]]><!-- c --><![CDATA[b]]></text>',
  ),
  _small(
    'use named by a style value',
    _join([
      '<defs><g id="a">${_paths(100)}</g></defs>',
      _repeat('<use style="href:#a"/>', 30),
    ]),
  ),
  _small(
    'id set by a style value',
    '<defs><g style="id:a">${_paths(100)}</g></defs>${_uses('a', 30)}',
  ),
  _small(
    'id with surrounding spaces',
    '<defs><g id=" a ">${_paths(100)}</g></defs>${_uses('a', 30)}',
  ),
  for (final paths in [100, 5000]) ...[
    _small(
      'id with a space named by a mask, $paths paths',
      _join([
        '<defs><g id="a b">${_paths(paths)}</g></defs>',
        _repeat('<g mask="url(#a b)">$_path</g>', 30),
      ]),
      refused: paths > 1000,
    ),
    _small(
      'id with a closing parenthesis named by a mask, $paths paths',
      _join([
        '<defs><g id="a)">${_paths(paths)}</g></defs>',
        _repeat('<g mask="url(#a))">$_path</g>', 30),
      ]),
      refused: paths > 1000,
    ),
    _small(
      'mask on a group of $paths paths',
      _join([
        '<defs><g id="a">${_paths(paths)}</g></defs>',
        _repeat('<g mask="url(#a)">$_path</g>', 30),
      ]),
      refused: paths > 1000,
    ),
    _small(
      'id inherit named by url(#null), $paths paths',
      _join([
        '<defs id="d"><g id="inherit">${_paths(paths)}</g></defs>',
        _repeat('<use href="#null"/>', 30),
      ]),
      rootAttributes: ' id="r"',
      refused: paths > 1000,
    ),
    _small(
      'style id inherit:x named by url(#null), $paths paths',
      _join([
        '<defs id="d"><g style="id:inherit:x">${_paths(paths)}</g></defs>',
        _repeat('<use href="#null"/>', 30),
      ]),
      rootAttributes: ' id="r"',
      refused: paths > 1000,
    ),
  ],
  _small(
    'use named by null beside flat paths',
    '${_paths(100)}${_repeat('<use href="#null"/>', 30)}',
    refused: true,
  ),
  _small(
    'use named by null beside a group',
    '<g>${_paths(100)}</g>${_repeat('<use href="#null"/>', 30)}',
    refused: true,
  ),
  _small(
    'mask named by null beside a group',
    '<g>${_paths(100)}</g>${_repeat('<g mask="url(#null)">$_path</g>', 30)}',
    refused: true,
  ),
  _small(
    'use named by null beside a defs group',
    _join([
      '<defs><g>${_paths(100)}</g></defs>',
      _repeat('<use href="#null"/>', 30),
    ]),
    refused: true,
  ),
  _small(
    'group holding a use of itself',
    '<g id="a">$_path<use href="#a"/></g>',
  ),
  _small(
    'group holding paths then uses of itself',
    '<g id="a">${_paths(100)}${_repeat('<use href="#a"/>', 3)}</g>',
  ),
  _small(
    'use of a child that holds a use of its parent',
    _join([
      '<defs><g id="e"><g id="f">${_paths(100)}',
      '${_repeat('<use href="#e"/>', 3)}</g></g></defs><use href="#f"/>',
    ]),
  ),
  _small(
    'groups with opacity, one path each',
    _repeat('<g opacity="0.5">$_path</g>', 1000),
  ),
  _small(
    'groups with a blend mode, one path each',
    _repeat('<g style="mix-blend-mode:multiply">$_path</g>', 1000),
  ),
  _small('plain groups, one path each', _repeat('<g>$_path</g>', 1000)),
];
