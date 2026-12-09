/// The rule text of each failure a refused variant breaks.
abstract final class SvgDashRule {
  static const String negative = 'has a negative stroke-dasharray value';
  static const String tiny = 'has a stroke-dasharray value below 1/1,048,576';
  static const String reach = 'has a dashed shape past 16,777,216 units';
  static const String work = 'dashes into more than 65,536 units of work';
  static const String filterLayers = 'has a filter of more than 5,800 layers';
}

/// One svg file the parity test checks, named by what it is.
///
/// [build] writes the file with [dash] as the dash list of each dashed shape,
/// or with no dash list when it gets null; a variant draws every shape as a
/// stroke with no fill, so the twin without a dash list draws the same strokes
/// the renderer then dashes. A refused variant carries the [rule] it breaks and
/// is never compiled. [drawsNothing] marks a compiled file the renderer draws
/// no stroke for, such as a shape under a nested `<svg>`, which it drops.
class SvgDashVariant {
  const new(
    this.name,
    this.dash,
    this.build, {
    this.rule,
    this.drawsNothing = false,
  });

  final String name;
  final String dash;
  final String Function(String? dash) build;
  final String? rule;
  final bool drawsNothing;

  bool get refused => rule != null;

  String get svg => build(dash);

  /// The dash list as the renderer reads it: split on spaces and commas.
  List<double> get intervals =>
      dash.split(RegExp('[ ,]+')).map(double.parse).toList();
}

String _root(String body, {String attributes = ''}) =>
    '<svg xmlns="http://www.w3.org/2000/svg" '
    'xmlns:xlink="http://www.w3.org/1999/xlink" '
    'viewBox="0 0 100 100"$attributes>$body</svg>';

String _attribute(String? dash) =>
    dash == null ? '' : ' stroke-dasharray="$dash"';

const String _stroke = ' fill="none" stroke="#000"';

String _path(String? dash, String d, [String extra = '']) =>
    '<path$_stroke${_attribute(dash)}$extra d="$d"/>';

SvgDashVariant _one(
  String name,
  String dash,
  String Function(String? dash) shape, {
  String? rule,
  bool drawsNothing = false,
}) => SvgDashVariant(
  name,
  dash,
  (d) => _root(shape(d)),
  rule: rule,
  drawsNothing: drawsNothing,
);

SvgDashVariant _onPath(
  String name,
  String dash,
  String d, {
  String extra = '',
  String? rule,
}) => _one(name, dash, (d0) => _path(d0, d, extra), rule: rule);

const String _far = 'M100000000000000000 0h1000';
const String _farNear = 'M100000000000000000 0h10000000000000';
const String _tiny = 'scale(0.0000000001)';

String _doublingFilter(int levels) {
  final filter = StringBuffer('<filter id="f"><feOffset dx="1" result="r0"/>');
  for (var i = 1; i <= levels; i++) {
    filter.write(
      '<feMerge result="r$i"><feMergeNode in="r${i - 1}"/> '
      '<feMergeNode in="r${i - 1}"/></feMerge>',
    );
  }
  return '$filter</filter>';
}

String _steps(int count, String step) => 'M0 0${step * count}';

/// [shape] inside [levels] nested groups, each with the transform [transform].
String _nested(int levels, String transform, String shape) =>
    '${'<g transform="$transform">' * levels}$shape${'</g>' * levels}';

/// An arc of radius 1.3e-6 at x = 16e6, whose cubics float32 rounding places
/// about half a unit away from its end points.
const String _farTinyArc = 'a.0000013 .0000013 0 0 1 .0000026 0';

/// The same, at radius 1.7e-6, which rounds to another gap.
const String _farTinyArcWider = 'a.0000017 .0000017 0 0 1 .0000034 0';

/// An arc of radius 1e46, past float32 range, under a shrinking transform.
const String _float32Arc =
    'M0 0a100000000e38 100000000e38 0 0 1 1e35 0 '
    'L160000000000000e38 160000000000000e38c1 0 1 0 1 0';

/// Every ordinary dashed file, all passing the install, and every hostile one,
/// each refused with its rule.
List<SvgDashVariant> svgDashVariants() => [..._ordinary(), ..._hostile()];

/// A `<use>` with the list [dash] naming a path whose own list is [own]; with
/// no [dash], neither carries a list.
String _usedWithOwnList(String? dash, String own) =>
    '<defs>${_path(dash == null ? null : own, 'M10 10h80v60', ' id="p"')}'
    '</defs><use href="#p"${_attribute(dash)}/>';

List<SvgDashVariant> _ordinary() => [
  _one(
    'dash 2 2 on a use replacing the coarser own list 8 8 of its path',
    '2 2',
    (d) => _usedWithOwnList(d, '8 8'),
  ),
  _one(
    'dash 8 8 on a use replacing the finer own list 2 2 of its path',
    '8 8',
    (d) => _usedWithOwnList(d, '2 2'),
  ),
  _one(
    'dash 4 4 on a rect',
    '4 4',
    (d) =>
        '<rect$_stroke${_attribute(d)} x="10" y="10" width="80" height="60"/>',
  ),
  _one(
    'dash 4 4 on a rounded rect',
    '4 4',
    (d) =>
        '<rect$_stroke${_attribute(d)} x="10" y="10" width="80" height="60" '
        'rx="8"/>',
  ),
  _one(
    'dash 4 4 on a rounded card outline of 1300 by 400',
    '4 4',
    (d) => '<rect$_stroke${_attribute(d)} width="1300" height="400" rx="16"/>',
  ),
  _one(
    'dash 0 8 on a rounded card outline of 1300 by 400',
    '0 8',
    (d) => '<rect$_stroke${_attribute(d)} width="1300" height="400" rx="16"/>',
  ),
  _one(
    'dash 0 4 on a rounded card outline of 1300 by 400',
    '0 4',
    (d) => '<rect$_stroke${_attribute(d)} width="1300" height="400" rx="16"/>',
  ),
  _one(
    'dash 0 6 on a circle of radius 100',
    '0 6',
    (d) => '<circle$_stroke${_attribute(d)} cx="100" cy="100" r="100"/>',
  ),
  for (final dash in ['0 4', '0 8'])
    _onPath(
      'dash $dash on a path card outline of 1300 by 400 with arc corners',
      dash,
      'M16 0h1268a16 16 0 0 1 16 16v368a16 16 0 0 1 -16 16h-1268 '
          'a16 16 0 0 1 -16 -16v-368a16 16 0 0 1 16 -16z',
    ),
  _one(
    'dash 4 4 on a circle',
    '4 4',
    (d) => '<circle$_stroke${_attribute(d)} cx="50" cy="50" r="40"/>',
  ),
  _one(
    'dash 4 4 on an ellipse',
    '4 4',
    (d) => '<ellipse$_stroke${_attribute(d)} cx="50" cy="50" rx="40" ry="20"/>',
  ),
  _one(
    'dash 4 4 on a polyline',
    '4 4',
    (d) =>
        '<polyline$_stroke${_attribute(d)} points="10,10 90,20 20,80 80,90"/>',
  ),
  _one(
    'dash 4 4 on a polygon',
    '4 4',
    (d) => '<polygon$_stroke${_attribute(d)} points="10,10 90,20 20,80"/>',
  ),
  _one(
    'dash 4 4 on a line',
    '4 4',
    (d) => '<line$_stroke${_attribute(d)} x1="5" y1="5" x2="95" y2="60"/>',
  ),
  _onPath('dash 4 4 on a cubic', '4 4', 'M10 10 C30 90 70 -40 90 50'),
  _onPath('dash 4 4 on an arc', '4 4', 'M10 50 A40 20 0 0 1 90 50'),
  _onPath('dash 4 4 on a quadratic', '4 4', 'M10 50 Q50 -40 90 50 T 90 90'),
  _onPath(
    'dash 4 4 on a closed shape of two subpaths',
    '4 4',
    'M10 10h30v30h-30z M60 60h30v30h-30z',
  ),
  _onPath('dash 1000 on a line ending at x 16e6', '1000', 'M0 0h16000000'),
  _onPath('dash 1 2 3 on a line', '1 2 3', 'M0 0h100v50'),
  _onPath('dash 0 1 on a line', '0 1', 'M0 0h100v50'),
  _onPath('dash 0 4 on a cubic', '0 4', 'M10 10 C30 90 70 -40 90 50'),
  _onPath(
    'dash 0 500 on a line followed by a cubic',
    '0 500',
    'M0 0L100 0 C100 0 100 0 100 0',
  ),
  _one(
    'dash 0 500 on a rounded rect',
    '0 500',
    (d) =>
        '<rect$_stroke${_attribute(d)} x="1" y="1" width="90" height="60" '
        'rx="1"/>',
  ),
  _onPath('dash 8 on a cubic of 1000 units', '8', 'M0 0 C0 0 0 0 1000 0'),
  _onPath('dash 0.01 on a cubic of 10 units', '0.01', 'M0 0 C0 0 0 0 10 0'),
  _onPath('dash 3 on a long uneven cubic', '3', 'M0 0 C0 0 0 0 400 0'),
  _one(
    'dash 2 on a circle of radius 100',
    '2',
    (d) => '<circle$_stroke${_attribute(d)} cx="50" cy="50" r="100"/>',
  ),
  _one(
    'dash 4 4 on a circle of radius 100',
    '4 4',
    (d) => '<circle$_stroke${_attribute(d)} cx="50" cy="50" r="100"/>',
  ),
  _one(
    'dash 4 4 on a path of a use',
    '4 4',
    (d) =>
        '<defs>${_path(d, 'M10 10 C30 90 70 -40 90 50', ' id="p"')}</defs>'
        '<use href="#p"/><use href="#p" x="3" y="3"/>',
  ),
  _one(
    'dash 4 4 on the use of an undashed path',
    '4 4',
    (d) =>
        '<defs>${_path(null, 'M10 10h80v50', ' id="p"')}</defs>'
        '<use href="#p"${_attribute(d)}/>',
  ),
  _one(
    'dash 4 4 on a group around a path',
    '4 4',
    (d) => '<g${_attribute(d)}>${_path(null, 'M10 10h80v50')}</g>',
  ),
  _one(
    'dash 4 4 on a path under a nested svg viewBox',
    '4 4',
    (d) =>
        '<svg viewBox="0 0 10 10" width="100" height="100">'
        '${_path(d, 'M1 1h8v5')}</svg>',
    drawsNothing: true,
  ),
  _one(
    'dash 4 4 on a path under a filter offset',
    '4 4',
    (d) =>
        '<defs><filter id="f"><feOffset dx="5" dy="5"/></filter></defs>'
        '${_path(d, 'M10 10h80v50', ' filter="url(#f)"')}',
  ),
  _one(
    'dash 4 4 on a path under a filter of two offset layers',
    '4 4',
    (d) =>
        '<defs><filter id="f"><feOffset dx="5" dy="5" result="a"/> '
        '<feOffset dx="0" dy="0" in="SourceGraphic" result="b"/> '
        '<feMerge><feMergeNode in="a"/><feMergeNode in="b"/></feMerge> '
        '</filter></defs>${_path(d, 'M10 10h80v50', ' filter="url(#f)"')}',
  ),
  _onPath(
    'dash 4 4 under scale 3',
    '4 4',
    'M10 10h30v30',
    extra: ' transform="scale(3)"',
  ),
  _onPath(
    'dash 4 4 under rotate and skew',
    '4 4',
    'M10 10h30v30',
    extra: ' transform="rotate(30) skewX(20)"',
  ),
  _onPath(
    'dash 4 4 under a flattening matrix',
    '4 4',
    'M0 0h100v100',
    extra: ' transform="matrix(1 1 0 0 0 0)"',
  ),
  _one(
    'dash 4 4 on a rect under 9 nested groups of scale 2',
    '4 4',
    (d) => _nested(
      9,
      'scale(2)',
      '<rect$_stroke${_attribute(d)} width="10" height="10"/>',
    ),
  ),
  _onPath(
    'dash 2 2 on a gentle arc of radius 3000 and chord 400',
    '2 2',
    'M300 500A3000 3000 0 0 1 700 500',
  ),
  _onPath(
    'dash 4 4 on a gentle arc of radius 5000 and chord 20',
    '4 4',
    'M2 12A5000 5000 0 0 1 22 12',
  ),
  _onPath(
    'dash 8 8 on a gentle arc of radius 8000 and chord 800',
    '8 8',
    'M100 500A8000 8000 0 0 1 900 500',
  ),
  _onPath('dash 1 on a path of 60 short steps', '1', _steps(60, 'h1v1')),
  _one(
    'dash 4 4 on a path in a mask',
    '4 4',
    (d) =>
        '<defs><mask id="m">${_path(d, 'M10 10h80v50')}</mask></defs> '
        '<rect x="0" y="0" width="100" height="100" mask="url(#m)"/>',
  ),
  _one(
    'dash 4 4 on a path in a pattern',
    '4 4',
    (d) =>
        '<defs><pattern id="p" width="20" height="20" '
        'patternUnits="userSpaceOnUse">${_path(d, 'M0 0h20v20')}</pattern>'
        '</defs><rect x="0" y="0" width="100" height="100" fill="url(#p)"/>',
  ),
];

List<SvgDashVariant> _hostile() => [
  _onPath(
    'dash 1 -1 on a line',
    '1 -1',
    'M0 0h100',
    rule: SvgDashRule.negative,
  ),
  _onPath(
    'dash 1 -1 on a cubic',
    '1 -1',
    'M0 0 C0 0 0 0 100 0',
    rule: SvgDashRule.negative,
  ),
  _onPath('dash 1e-30 on a line', '1e-30', 'M0 0h100', rule: SvgDashRule.tiny),
  _onPath(
    'dash 1e-30 on a cubic',
    '1e-30',
    'M0 0 C0 0 0 0 100 0',
    rule: SvgDashRule.tiny,
  ),
  _one(
    'dash 1 -1 in the style of a group',
    '1 -1',
    (d) =>
        '<g${d == null ? '' : ' style="stroke-dasharray:$d"'}>'
        '${_path(null, 'M0 0h100')}</g>',
    rule: SvgDashRule.negative,
  ),
  _one(
    'a filter that merges its own result twice 22 times, unreferenced',
    '1',
    (d) => '<defs>${_doublingFilter(22)}</defs>${_path(d, 'M0 0h10')}',
    rule: SvgDashRule.filterLayers,
  ),
  _onPath(
    'dash 1 at x 1e17',
    '1',
    'M100000000000000000 0h10',
    rule: SvgDashRule.reach,
  ),
  _onPath(
    'dash 1 under translate 1e17',
    '1',
    'M0 0h10',
    extra: ' transform="translate(100000000000000000)"',
    rule: SvgDashRule.reach,
  ),
  _onPath(
    'dash 0.000001 at x 1e12',
    '0.000001',
    'M1000000000000 0h10',
    rule: SvgDashRule.reach,
  ),
  _onPath(
    'dash 4 4 under scale 1e6',
    '4 4',
    'M0 0h100',
    extra: ' transform="scale(1000000)"',
    rule: SvgDashRule.reach,
  ),
  _one(
    'dash 3000 on a circle of radius 16e6',
    '3000',
    (d) => '<circle$_stroke${_attribute(d)} cx="0" cy="0" r="16000000"/>',
    rule: SvgDashRule.reach,
  ),
  _one(
    'dash 200 on a circle of radius 1e6',
    '200',
    (d) => '<circle$_stroke${_attribute(d)} cx="0" cy="0" r="1000000"/>',
    rule: SvgDashRule.work,
  ),
  _one(
    'dash 1 on a path in a mask under translate 1e17',
    '1',
    (d) =>
        '<defs><mask id="m">${_path(d, 'M0 0h10')}</mask></defs> '
        '<rect width="1" height="1" mask="url(#m)" '
        'transform="translate(100000000000000000)"/>',
    rule: SvgDashRule.reach,
  ),
  _one(
    'dash 1 on a path in a pattern under translate 1e17',
    '1',
    (d) =>
        '<defs><pattern id="p" width="1" height="1">'
        '${_path(d, 'M0 0h10')}</pattern></defs>'
        '<rect width="1" height="1" fill="url(#p)" '
        'transform="translate(100000000000000000)"/>',
    rule: SvgDashRule.reach,
  ),
  _one(
    'dash 1 on the use of an undashed path at x 1e17',
    '1',
    (d) =>
        '<defs>${_path(null, 'M100000000000000000 0h10', ' id="p"')}</defs>'
        '<use href="#p"${_attribute(d)}/>',
    rule: SvgDashRule.reach,
  ),
  _onPath(
    'dash 1 on an arc whose radii the end points correct',
    '1',
    'M0 0 A1 1 0 1 1 16000000 0',
    rule: SvgDashRule.reach,
  ),
  _onPath(
    'dash 1 on 17 steps of h1e6',
    '1',
    _steps(17, 'h1e6'),
    rule: SvgDashRule.reach,
  ),
  _one(
    'dash 1 on the use of a path dashed none at x 1e17',
    '1',
    (d) =>
        '<defs><path$_stroke stroke-dasharray="none" id="p" '
        'd="M100000000000000000 0h10"/></defs><use href="#p"${_attribute(d)}/>',
    rule: SvgDashRule.reach,
  ),
  _one(
    'dash 1 on a group around the use of a path dashed none at x 1e17',
    '1',
    (d) =>
        '<defs><path$_stroke stroke-dasharray="none" id="p" '
        'd="M100000000000000000 0h10"/></defs> '
        '<g${_attribute(d)}><use href="#p"/></g>',
    rule: SvgDashRule.reach,
  ),
  _one(
    'dash 1 on a path nested in a path under a shrinking transform',
    '1',
    (d) => '<path transform="$_tiny" d="M0 0">${_path(d, _far)}</path>',
    rule: SvgDashRule.reach,
  ),
  _one(
    'dash 1 on a path nested in a path dashed none under a dashing group',
    '1',
    (d) =>
        '<g${_attribute(d)}><path stroke-dasharray="none" d="M0 0">'
        '${_path(null, _far)}</path></g>',
    rule: SvgDashRule.reach,
  ),
  _one(
    'dash 1 on a path nested in a use dashed none under a dashing group',
    '1',
    (d) =>
        '<g${_attribute(d)}><use stroke-dasharray="none">'
        '${_path(null, _far)}</use></g>',
    rule: SvgDashRule.reach,
  ),
  _one(
    'dash 1 on a path nested in a rect under a shrinking transform',
    '1',
    (d) =>
        '<rect transform="$_tiny" width="1" height="1">'
        '${_path(d, _far)}</rect>',
    rule: SvgDashRule.reach,
  ),
  _one(
    'dash 1 on a path in a text under a shrunk transform and a filter offset',
    '1',
    (d) =>
        '<defs><filter id="f"><feOffset dx="100000000000000000"/></filter> '
        '</defs><text filter="url(#f)" transform="$_tiny">'
        '${_path(d, 'M0 0h10000000000000')}</text>',
    rule: SvgDashRule.reach,
  ),
  _one(
    'dash 1 on a use of a text under a shrinking transform and a filter offset',
    '1',
    (d) =>
        '<defs><filter id="f"><feOffset dx="100000000000000000"/></filter> '
        '<text id="t" transform="$_tiny">'
        '${_path(d, 'M0 0h10000000000000')}</text></defs>'
        '<use href="#t" filter="url(#f)"/>',
    rule: SvgDashRule.reach,
  ),
  _one(
    'dash 1 on a path in a mask of a shrunk use',
    '1',
    (d) =>
        '<g transform="$_tiny"><mask id="m">${_path(d, _farNear)}</mask></g> '
        '<rect id="r" width="1" height="1"/> '
        '<use href="#r" mask="url(#m)" transform="$_tiny"/>',
    rule: SvgDashRule.reach,
  ),
  _one(
    'dash 1 on a path in a pattern of a shrunk use',
    '1',
    (d) =>
        '<g transform="$_tiny"><pattern id="p" width="1" height="1">'
        '${_path(d, _farNear)}</pattern></g>'
        '<rect id="r" width="1" height="1"/> '
        '<use href="#r" fill="url(#p)" transform="$_tiny"/>',
    rule: SvgDashRule.reach,
  ),
  _one(
    'dash 0 500 on a line followed by a zero-size cubic of 16e6 units',
    '0 500',
    (d) => _path(d, 'M0 0 L16000000 0 C16000000 0 16000000 0 16000000 0'),
    rule: SvgDashRule.work,
  ),
  _one(
    'dash 0 500 on a wide rect with a corner radius of 1',
    '0 500',
    (d) => '<rect$_stroke${_attribute(d)} width="16000000" height="1" rx="1"/>',
    rule: SvgDashRule.work,
  ),
  _onPath(
    'dash 0 500 on lines joined by an arc of zero radius, then a cubic',
    '0 500',
    'M0 0 L8000000 0 a0 0 0 0 1 1 0 L16000000 0 '
        'C16000000 0 16000000 0 16000000 0',
    rule: SvgDashRule.work,
  ),
  _onPath(
    'dash 0 4000000 on lines joined by an arc too short to draw, then a cubic',
    '0 4000000',
    'M-16000000 -16000000 L0.5 0.5 a2e6 2e6 0 0 0 0 1.0001e-9 '
        'L16000000 16000000 c1 0 1 0 1 0',
    rule: SvgDashRule.work,
  ),
  _onPath(
    'dash 0 2000 on an arc of radius 1e46 the renderer drops, then lines '
        'and a cubic under scale 1e-45',
    '0 2000',
    _float32Arc,
    extra: ' transform="scale(1e-45)"',
    rule: SvgDashRule.work,
  ),
  _onPath(
    'dash 0.000001 on one arc of radius 1.3e-6 at x 16e6, then an empty line',
    '0.000001',
    'M16000000 0${_farTinyArc}l0 0',
    rule: SvgDashRule.work,
  ),
  _onPath(
    'dash 0.000001 on 1500 arcs of radius 1.3e-6 at x 16e6, each then an '
        'empty line',
    '0.000001',
    'M16000000 0${'${_farTinyArc}l0 0' * 1500}',
    rule: SvgDashRule.work,
  ),
  _onPath(
    'dash 0.000001 on 64 arcs at x 16e6 alternating radii 1.3e-6 and 1.7e-6',
    '0.000001',
    'M16000000 0${'$_farTinyArc$_farTinyArcWider' * 32}',
    rule: SvgDashRule.work,
  ),
  _one(
    'dash 0.0001 on the use of a path dashed 1000 over 16e6 units',
    '0.0001',
    (d) =>
        '<defs><path$_stroke stroke-dasharray="1000" id="p" '
        'd="M0 0h16000000"/></defs><use href="#p"${_attribute(d)}/>',
    rule: SvgDashRule.work,
  ),
  _one(
    'dash 0.001 on the use of a path dashed NaN over 16e6 units',
    '0.001',
    (d) =>
        '<defs><path$_stroke stroke-dasharray="NaN" id="p" '
        'd="M0 0h16000000"/></defs><use href="#p"${_attribute(d)}/>',
    rule: SvgDashRule.work,
  ),
  SvgDashVariant(
    'dash 1 at x 1e17 under a root transform the renderer drops',
    '1',
    (d) => _root(_path(d, _far), attributes: ' transform="$_tiny"'),
    rule: SvgDashRule.reach,
  ),
  SvgDashVariant(
    'dash 1 over 16e6 units under a root transform the renderer drops',
    '1',
    (d) => _root(_path(d, 'M0 0h16000000'), attributes: ' transform="$_tiny"'),
    rule: SvgDashRule.work,
  ),
  SvgDashVariant(
    'dash 1 over 16e6 units under a root style transform the renderer drops',
    '1',
    (d) => _root(
      _path(d, 'M0 0h16000000'),
      attributes: ' style="transform:$_tiny"',
    ),
    rule: SvgDashRule.work,
  ),
  SvgDashVariant(
    'dash 1 on the use of a 16e6 path under a root transform the renderer '
        'drops',
    '1',
    (d) => _root(
      '<defs>${_path(d, 'M0 0h16000000', ' id="p"')}</defs><use href="#p"/>',
      attributes: ' transform="$_tiny"',
    ),
    rule: SvgDashRule.work,
  ),
  _onPath(
    'dash 1 over 16e6 units under scales whose squares underflow',
    '1',
    'M0 0h16000000',
    extra: ' transform="scale(1e-163) scale(1e153) scale(1e10)"',
    rule: SvgDashRule.work,
  ),
  _one(
    'dash 1 over 16e6 units under the same scales split over groups',
    '1',
    (d) =>
        '<g transform="matrix(1e-163 0 0 1e-163 0 0)"> '
        '<g transform="scale(1e153)">'
        '${_path(d, 'M0 0h16000000', ' transform="scale(1e10)"')}</g></g>',
    rule: SvgDashRule.work,
  ),
  _one(
    'dash 1 on four uses of a step whose square underflows, scaled up',
    '1',
    (d) =>
        '<defs>${_path(d, 'M0 0h0.${'0' * 162}1', ' id="p" '
            'transform="scale(1e150) scale(1e20)"')}</defs>'
        '${'<use href="#p"/>' * 4}',
    rule: SvgDashRule.work,
  ),
  _one(
    'dash 1 under scales whose left-to-right product underflows',
    '1',
    (d) =>
        '<g transform="scale(1e-200) scale(1e-200) scale(1e117)">'
        '${_path(d, 'M0 0h1', ' transform="scale(1e150) scale(1e150)"')}</g>',
    rule: SvgDashRule.reach,
  ),
];
