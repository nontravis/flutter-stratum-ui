import 'package:flutter_stratum_ui/src/themes/remote/remote_svg_rules.dart';

/// The rule text of each failure a hostile variant breaks.
abstract final class SvgHangRule {
  static const String filterPrimitives =
      'has a filter of more than 256 primitives';
  static const String filterLayers = 'has a filter of more than 5,800 layers';
  static const String filterWork =
      'traces its filters into more than 16,384 units of work';
  static const String transformUnreadable =
      'has a transform the renderer cannot read';
  static const String transformTooLong =
      'has a transform longer than 1,024 characters';
  static const String colorUnsafe =
      'has a color function the renderer cannot read safely';
  static const String tagsDoNotMatch =
      'is not well-formed: its tags do not match';
}

/// One svg file named by what it is, with the rule the install refuses it by.
///
/// [rule] is null for a file the install passes.
class SvgHangVariant {
  const new(this.name, this.svg, {this.rule});

  final String name;
  final String svg;
  final String? rule;
}

/// The named hostile and ordinary files of the filter, transform, and color
/// rules.
List<SvgHangVariant> svgHangVariants() => [
  ..._ordinaryFilters,
  ..._primitiveRows,
  ..._workRows,
  ..._measuredShapes,
  ..._brokenFiles,
  ..._transformShapes,
  ..._colorShapes,
];

const String _offset = '<feOffset/>';
const String _token = '<1/>';
const String _openRoot =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10"><defs>';
const String _drawn = '<rect width="5" height="5" filter="url(#f0)"/>';
const String _openPlainRoot =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 10 10">';

/// The filter region a design tool exports a shadow filter with.
const String _figmaRegion =
    ' x="0" y="0" width="10" height="10" filterUnits="userSpaceOnUse" '
    'color-interpolation-filters="sRGB"';

/// A file of [filters], the first drawn on a rect unless [body] replaces it.
String _file(String filters, {String body = _drawn}) =>
    '$_openRoot$filters</defs>$body</svg>';

/// A filter of [inner] with the id `f<index>` and [attributes].
String _filter(String inner, {int index = 0, String attributes = ''}) =>
    '<filter id="f$index"$attributes>$inner</filter>';

/// A merge of [nodes] bare nodes, each naming the last result.
String _merge(int nodes) => '<feMerge>${'<feMergeNode/>' * nodes}</feMerge>';

/// A filter of [offsets] bare offsets, then a merge of [nodes] bare nodes,
/// each node tracing the whole chain again.
String _retrace(int offsets, int nodes, {int index = 0}) =>
    _filter('${_offset * offsets}${_merge(nodes)}', index: index);

/// A filter of 5,800 layers: merges of 8, 25, and 29 bare nodes.
String get _filterOf5800Layers => _merge(8) + _merge(25) + _merge(29);

final List<SvgHangVariant> _ordinaryFilters = [
  SvgHangVariant(
    'an MDN drop shadow: a blur, an offset, and a merge of two',
    _file(
      _filter(
        [
          '<feGaussianBlur in="SourceAlpha" stdDeviation="3"/>',
          '<feOffset dx="2" dy="2" result="o"/>',
          '<feMerge><feMergeNode/><feMergeNode in="SourceGraphic"/></feMerge>',
        ].join(),
      ),
    ),
  ),
  SvgHangVariant(
    'two shadows and a glow: three blurs, two offsets, and a merge of four',
    _file(
      _filter(
        [
          '<feGaussianBlur in="SourceAlpha" stdDeviation="2" result="b1"/>',
          '<feOffset in="b1" dy="1" result="s1"/>',
          '<feGaussianBlur in="SourceAlpha" stdDeviation="8" result="b2"/>',
          '<feOffset in="b2" dy="6" result="s2"/>',
          '<feGaussianBlur in="SourceGraphic" stdDeviation="4" result="g"/>',
          '<feMerge><feMergeNode in="s2"/><feMergeNode in="s1"/>',
          '<feMergeNode in="g"/><feMergeNode in="SourceGraphic"/></feMerge>',
        ].join(),
      ),
    ),
  ),
  SvgHangVariant(
    'a Figma drop shadow',
    _file(
      _filter(
        [
          '<feFlood flood-opacity="0" result="BackgroundImageFix"/>',
          '<feColorMatrix in="SourceAlpha" type="matrix" ',
          'values="0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 127 0" ',
          'result="hardAlpha"/>',
          '<feOffset dy="4"/>',
          '<feGaussianBlur stdDeviation="2"/>',
          '<feComposite in2="hardAlpha" operator="out"/>',
          '<feColorMatrix type="matrix" ',
          'values="0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0.25 0"/>',
          '<feBlend mode="normal" in2="BackgroundImageFix" ',
          'result="effect1_dropShadow"/>',
          '<feBlend mode="normal" in="SourceGraphic" ',
          'in2="effect1_dropShadow" result="shape"/>',
        ].join(),
        attributes: _figmaRegion,
      ),
    ),
  ),
  SvgHangVariant(
    'a Google sign-in button filter: a flood, a blend, and a blur',
    _file(
      _filter(
        [
          '<feFlood flood-opacity="0" result="BackgroundImageFix"/>',
          '<feBlend mode="normal" in="SourceGraphic" ',
          'in2="BackgroundImageFix" result="shape"/>',
          '<feGaussianBlur stdDeviation="2" result="effect1_foregroundBlur"/>',
        ].join(),
        attributes: _figmaRegion,
      ),
    ),
  ),
];

final List<SvgHangVariant> _primitiveRows = [
  SvgHangVariant('a filter of 256 offsets', _file(_filter(_offset * 256))),
  SvgHangVariant(
    'a filter of 257 offsets',
    _file(_filter(_offset * 257)),
    rule: SvgHangRule.filterPrimitives,
  ),
  SvgHangVariant(
    'a filter of 256 floods and one offset',
    _file(_filter('${'<feFlood/>' * 256}$_offset')),
    rule: SvgHangRule.filterPrimitives,
  ),
  SvgHangVariant(
    'a filter of 255 offsets and an offset nested in a child',
    _file(
      _filter(
        '${_offset * 255}<feComponentTransfer>$_offset</feComponentTransfer>',
      ),
    ),
    rule: SvgHangRule.filterPrimitives,
  ),
  SvgHangVariant(
    'a filter of one offset and a merge of 300 nodes',
    _file(_filter('$_offset${_merge(300)}')),
  ),
  SvgHangVariant(
    'a hidden filter of 257 offsets',
    _file(_filter(_offset * 257, attributes: ' display="none"')),
    rule: SvgHangRule.filterPrimitives,
  ),
  SvgHangVariant(
    'an unreferenced filter of 257 offsets',
    _file(_filter(_offset * 257), body: '<rect width="5" height="5"/>'),
    rule: SvgHangRule.filterPrimitives,
  ),
  SvgHangVariant(
    'a self-closing filter before 257 offsets outside any filter',
    _file('<filter id="f0"/>${_offset * 257}'),
  ),
];

final List<SvgHangVariant> _workRows = [
  SvgHangVariant(
    'a filter of 1,024 layers and 7 primitives',
    _file(_retrace(6, 1024)),
  ),
  SvgHangVariant(
    'a filter of 1,024 layers and 8 primitives',
    _file(_retrace(7, 1024)),
    rule: SvgHangRule.filterWork,
  ),
  SvgHangVariant(
    'two filters of 512 layers and 7 primitives',
    _file([for (var i = 0; i < 2; i++) _retrace(6, 512, index: i)].join()),
  ),
  SvgHangVariant(
    'three filters of 512 layers and 7 primitives',
    _file([for (var i = 0; i < 3; i++) _retrace(6, 512, index: i)].join()),
    rule: SvgHangRule.filterWork,
  ),
];

final List<SvgHangVariant> _measuredShapes = [
  SvgHangVariant(
    'the re-trace file: 3,000 offsets, then a merge of 5,800 nodes',
    _file(_retrace(3000, 5800)),
    rule: SvgHangRule.filterPrimitives,
  ),
  SvgHangVariant(
    'the re-trace file with 255 offsets',
    _file(_retrace(255, 5800)),
    rule: SvgHangRule.filterWork,
  ),
  SvgHangVariant(
    'a chain of 8,000 offsets',
    _file(_filter(_offset * 8000)),
    rule: SvgHangRule.filterPrimitives,
  ),
  SvgHangVariant(
    'a filter of 5,800 layers and 5,000 offsets',
    _file(_filter('$_filterOf5800Layers${_offset * 5000}')),
    rule: SvgHangRule.filterPrimitives,
  ),
  SvgHangVariant(
    'a filter past 5,800 layers before a filter of 257 offsets',
    _file(
      _filter(_merge(8) + _merge(25) + _merge(30)) +
          _filter(_offset * 257, index: 1),
    ),
    rule: SvgHangRule.filterPrimitives,
  ),
];

final List<SvgHangVariant> _brokenFiles = [
  SvgHangVariant(
    'a closed filter of 257 offsets before a token the parser cannot read',
    '$_openRoot${_filter(_offset * 257)}</defs>$_token',
    rule: SvgHangRule.filterPrimitives,
  ),
  SvgHangVariant(
    'a closed re-trace filter of 256 primitives before a token the parser '
        'cannot read',
    '$_openRoot${_retrace(255, 5800)}</defs>$_token',
    rule: SvgHangRule.filterWork,
  ),
  SvgHangVariant(
    'a filter of 257 offsets still open at a token the parser cannot read',
    '$_openRoot<filter id="f0">${_offset * 257}$_token',
  ),
  SvgHangVariant(
    'a filter of 3,000 offsets and a merge of 5,800 nodes still open at the '
        'end of the file',
    '$_openRoot<filter id="f0">${_offset * 3000}${_merge(5800)}',
    rule: SvgHangRule.tagsDoNotMatch,
  ),
];

/// [count] items the renderer's transform pattern backtracks over, each a
/// space or comma then `a(1)`, then a stray name that fails the match.
String _backtracking(int count, {String lead = ' '}) =>
    '${'${lead}a(1)' * count}x';

/// A file of [body] in a plain root.
String _plain(String body) => '$_openPlainRoot$body</svg>';

/// A group whose one matching `transform` value fills the file to the size cap.
String get _oneHugeTransform {
  const open = '$_openPlainRoot<g transform="';
  const close = '"/></svg>';
  const item = 'translate(1)';
  const items = (maxSvgBytes - open.length - close.length) ~/ item.length;
  return '$open${item * items}$close';
}

final List<SvgHangVariant> _transformShapes = [
  SvgHangVariant(
    'a group transform of 24 spaced items and a stray name',
    _plain('<g transform="${_backtracking(24)}"><rect width="1"/></g>'),
    rule: SvgHangRule.transformUnreadable,
  ),
  SvgHangVariant(
    'a linear gradient transform of 26 spaced items and a stray name',
    _plain('<linearGradient gradientTransform="${_backtracking(26)}"/>'),
    rule: SvgHangRule.transformUnreadable,
  ),
  SvgHangVariant(
    'a style transform of 26 comma items and a stray name on an unknown '
    'element',
    _plain('<foo style="transform:${_backtracking(26, lead: ',')}"/>'),
    rule: SvgHangRule.transformUnreadable,
  ),
  SvgHangVariant(
    'a root svg transform of 26 spaced items and a stray name',
    '<svg xmlns="http://www.w3.org/2000/svg" '
        'transform="${_backtracking(26)}"></svg>',
    rule: SvgHangRule.transformUnreadable,
  ),
  SvgHangVariant(
    'one matching transform value filling the file to the size cap',
    _oneHugeTransform,
    rule: SvgHangRule.transformTooLong,
  ),
  SvgHangVariant(
    'a group transform of 24 spaced items and a stray name before a token '
        'the parser cannot read',
    '$_openPlainRoot<g transform="${_backtracking(24)}">$_token',
    rule: SvgHangRule.transformUnreadable,
  ),
];

/// `rgb(` then four runs of [digits] digits joined by commas, then a stray
/// name that fails the renderer's color pattern after it backtracks.
String _backtrackingColor(int digits, {String name = 'rgb'}) =>
    '$name(${List.filled(4, '1' * digits).join(',')}x';

/// A file of a rect with the [fill], then a path, as a design tool exports it.
String _filledRect(String fill) =>
    _plain('<rect width="1" height="1" fill="$fill"/><path d="M0 0h1v1z"/>');

/// A rect whose one `fill` value fills the file to the size cap: [head], then
/// [run] repeated, then [tail].
String _oneHugeFill(String head, String run, String tail) {
  final open = '$_openPlainRoot<rect width="1" height="1" fill="$head';
  final close = '$tail"/></svg>';
  final count = (maxSvgBytes - open.length - close.length) ~/ run.length;
  return '$open${run * count}$close';
}

final List<SvgHangVariant> _colorShapes = [
  SvgHangVariant(
    'a fill of four 40-digit numbers and a stray name in 291 bytes',
    _filledRect(_backtrackingColor(40)),
    rule: SvgHangRule.colorUnsafe,
  ),
  SvgHangVariant(
    'a matching fill of a 4,096-digit number in the space syntax',
    _filledRect('rgb(${'1' * 4096} 1 1)'),
    rule: SvgHangRule.colorUnsafe,
  ),
  SvgHangVariant(
    'a matching fill of a 4,096-digit number ending in a dot',
    _filledRect('rgb(${'1' * 4096}.,1,1)'),
    rule: SvgHangRule.colorUnsafe,
  ),
  SvgHangVariant(
    'a fill of four 40-digit numbers and a stray name before a good call',
    _filledRect('${_backtrackingColor(40)} rgb(1,1,1)'),
    rule: SvgHangRule.colorUnsafe,
  ),
  SvgHangVariant(
    'a stop color of four 80-digit numbers and a stray name',
    _plain(
      '<defs><linearGradient id="g"><stop offset="0" '
      'stop-color="${_backtrackingColor(80, name: 'hsl')}"/>'
      '</linearGradient></defs>',
    ),
    rule: SvgHangRule.colorUnsafe,
  ),
  SvgHangVariant(
    'a fill of four 40-digit numbers and a stray name before a token the '
        'parser cannot read',
    '$_openPlainRoot<rect width="1" height="1" '
        'fill="${_backtrackingColor(40)}"/>$_token',
    rule: SvgHangRule.colorUnsafe,
  ),
  SvgHangVariant(
    'one fill value whose whitespace run fills the file to the size cap',
    _oneHugeFill('rgb(1,', ' ', '1,1)'),
    rule: SvgHangRule.colorUnsafe,
  ),
  SvgHangVariant(
    'one matching fill value whose first number fills the file to the size '
    'cap',
    _oneHugeFill('rgb(', '1', ' 1 1)'),
    rule: SvgHangRule.colorUnsafe,
  ),
];
