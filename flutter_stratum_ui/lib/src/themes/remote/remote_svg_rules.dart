import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/themes/remote/remote_svg_dash.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_svg_text.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme_error_code.dart';
import 'package:meta/meta.dart';
import 'package:xml/xml.dart' show XmlException, XmlTagException;
import 'package:xml/xml_events.dart';

/// The most bytes an svg file of an installed zip may hold.
const int maxSvgBytes = 128 * 1024;

/// The most elements an svg file of an installed zip may nest.
const int maxSvgDepth = 64;

/// The longest the check reads before it gives the event loop back.
///
/// Under the 16 ms frame, so a frame never waits on one slice with room left
/// for its own work. A time budget bounds the block whatever one event costs
/// on the device, and it keeps the yield count low where the web clamps
/// nested timers to about 4 ms.
const Duration svgSliceBudget = Duration(milliseconds: 4);

/// The events read between two looks at the clock, so the clock itself costs
/// little and a slice overruns its budget by well under a millisecond.
const int svgEventsPerClockCheck = 256;

/// The file text read between two looks at the clock, in UTF-16 code units,
/// whatever the event count: one start tag's cost grows with its attribute
/// text, so a slice of long tags ends on the text read, not on its events.
const int svgCodeUnitsPerClockCheck = 4096;

/// The most elements an svg file of an installed zip may expand to.
///
/// The expanded count weighs what the file draws: each element and text run,
/// what a `<use>` or a gradient, mask, or pattern reference names once per
/// referring element, a clip's shapes once per clipped element, or times what
/// it clips when they mix clip rules, and filtered content per filter layer;
/// see [SvgExpansionCounter].
const int maxSvgExpandedElements = 5800;

/// The most layers one `<filter>` may draw, referenced or not: the product of
/// its `feMerge` elements' input counts.
const int maxSvgFilterLayers = 5800;

/// The most primitives one `<filter>` may hold, referenced or not: every
/// element inside it at any depth but `feMergeNode`.
///
/// It bounds the renderer's trace depth, one call per primitive in a chain.
const int maxSvgFilterPrimitives = 256;

/// The most filter work an svg file may hold: the sum over every `<filter>`,
/// referenced or not, of `(2P + 1) * F`, P its primitives and F its layers.
///
/// The renderer traces a primitive again for each path that reaches it, so
/// its own work is at most that sum.
const int maxSvgFilterWork = 16384;

const Set<String> _refusedElements = {'image', 'script', 'style'};

/// The attributes the renderer reads a transform list from with its pattern.
const List<String> _transformAttributes = ['transform', 'gradientTransform'];

/// The attributes the renderer reads a color from with its `rgb` or `hsl`
/// pattern.
const List<String> _colorAttributes = [
  'fill',
  'stroke',
  'color',
  'text-decoration-color',
  'stop-color',
];

/// The elements the renderer opens a group or reads a subtree for even when
/// they close themselves, so its nesting drifts from the file's after one.
const Set<String> _unclosableElements = {'clipPath', 'symbol', 'mask'};

/// The elements the renderer reads a clip's shapes from.
const Set<String> _shapeElements = {
  'circle',
  'ellipse',
  'line',
  'path',
  'polygon',
  'polyline',
  'rect',
};

/// The clip rules a shape can hold, as bits of one mask.
const int _nonZeroRule = 1;
const int _evenOddRule = 2;
const int _mixedRules = _nonZeroRule | _evenOddRule;

/// The one clip-rule value the renderer reads as even-odd; any other reads as
/// nonzero.
const String _evenOddValue = 'evenodd';

const Set<String> _containerElements = {
  'defs',
  'symbol',
  'clipPath',
  'mask',
  'pattern',
};

const int _hashMark = 0x23;
const int _doubleQuote = 0x22;
const int _singleQuote = 0x27;
const int _closingParen = 0x29;

/// The id the renderer keys an element that holds no id by: it writes the
/// missing id into the key as text, so a reference to `null` names it.
const String _noIdKey = 'null';

/// The value the renderer drops, as if the attribute were absent.
const String _inheritValue = 'inherit';

/// The kinds of reference, each with its own set of ids in expansion, as the
/// renderer keeps one active set for `<use>`, masks, and patterns.
const int _useKind = 0;
const int _maskKind = 1;
const int _clipKind = 2;
const int _patternKind = 3;
const int _otherKind = 4;
const int _kindCount = 5;

/// The most filter layers recorded while reading. Above any cap, and small
/// enough that it times a merge's inputs stays exact in a double.
const int _layerLimit = 1 << 31;

/// How a node takes the value of one of its dependencies.
enum _Edge {
  /// A child drawn where it stands: summed.
  child,

  /// A child that is a `defs`, `symbol`, `clipPath`, `mask`, or `pattern`:
  /// summed only where a clip reads every shape under it.
  container,

  /// The reference a `<use>` holds, or an element holding the id a reference
  /// names: the largest.
  definition,

  /// A `url(#id)` other than a clip: summed once, outside the clip and the
  /// filter, as the renderer draws a mask or pattern once per copy.
  url,

  /// A `clip-path`: adds the clip's shapes when they share one clip rule,
  /// else multiplies what the element draws by them.
  clip,
}

/// What an open element is, for what its end closes.
enum _Open { other, text, filter, merge }

int _kindOf(String attribute) => switch (attribute) {
  'mask' => _maskKind,
  'clip-path' => _clipKind,
  'fill' || 'stroke' => _patternKind,
  _ => _otherKind,
};

/// The ids a `url(#id)` [value] may name: the whole value, as the renderer
/// keys it, and each loose match, so a quoted or padded one still counts.
///
/// A loose match is `url(`, whitespace, an optional quote, whitespace, `#`,
/// then the id up to a `)`, a quote, or whitespace. One pass over [value].
///
/// A test passes a [tally] to count the code units the scan moves over.
Iterable<String> svgUrlIds(String value, {SvgUnitTally? tally}) sync* {
  if (value.startsWith('url(#') && value.endsWith(')')) {
    yield value.substring(5, value.length - 1);
  }
  var from = 0;
  while (true) {
    final open = value.indexOf('url(', from);
    tally?.units += (open < 0 ? value.length : open + 4) - from;
    if (open < 0) return;
    var at = _skipSpaces(value, open + 4, tally);
    if (at < value.length && _isQuote(value.codeUnitAt(at))) {
      at = _skipSpaces(value, at + 1, tally);
    }
    from = at;
    if (at >= value.length || value.codeUnitAt(at) != _hashMark) continue;
    final end = _idEnd(value, at + 1, tally);
    yield value.substring(at + 1, end);
    from = end;
  }
}

/// Counts the code units [svgUrlIds] moves over, for a test of its bound.
@visibleForTesting
final class SvgUnitTally {
  /// The code units moved over so far.
  int units = 0;
}

bool _isQuote(int unit) => unit == _doubleQuote || unit == _singleQuote;

int _skipSpaces(String value, int from, SvgUnitTally? tally) {
  var at = from;
  while (at < value.length && isSvgRegexSpace(value.codeUnitAt(at))) {
    at++;
  }
  tally?.units += at - from;
  return at;
}

int _idEnd(String value, int from, SvgUnitTally? tally) {
  var at = from;
  while (at < value.length) {
    final unit = value.codeUnitAt(at);
    if (unit == _closingParen || _isQuote(unit) || isSvgRegexSpace(unit)) break;
    at++;
  }
  tally?.units += at - from;
  return at;
}

/// Counts what an svg file draws, from the events of one parse, as an upper
/// bound on the renderer's draws.
///
/// An element and each text run in `text` or `tspan` count 1 where they draw,
/// 0 inside `defs`, `symbol`, `clipPath`, `mask`, or `pattern`. A `<use>` or a
/// `url(#id)` adds the element it names, once per referring element. A clip
/// whose shapes share one clip rule adds them, since the renderer merges them
/// into one clip; a clip that mixes rules multiplies what the element draws by
/// the shapes it reads afresh. A filter multiplies it by the layers its merges
/// make. [feed] every event, then call [resolveSteps] until it is true.
///
/// A resolution with weights counts each element as its weight instead of 1,
/// and each text run and container as 0, over the same graph.
final class SvgExpansionCounter {
  new({SvgKeyHash? keyHash}) : _keyHash = keyHash ?? SvgKeyHash();

  static const int _noCut = 1 << 30;

  /// The work a file may cost per node, reference, and unit of the cap before
  /// the resolution counts it past the cap. A file with no cycle never reaches
  /// it; a cycle that re-expands per entry can.
  static const int _workPerEdge = 32;

  static final int _edgeCount = _Edge.values.length;

  // A node is an element, a reference to an id of one kind, or the document
  // root (node 0). Each node is resolved in two contexts, as the virtual node
  // `2 * node` where it draws and `2 * node + 1` where a clip reads its shapes:
  // the renderer reads a clip with its own set of `<use>` ids in expansion.
  // Where it draws, a node's value is `(local + sums + max) * layers *
  // (1 + mixed clips) + one-rule clips + urls`; where a clip reads it,
  // `local + sums + max`, with container children summed and urls and clips
  // skipped, and the clip rules of every shape under it gathered. Only a
  // reference node is cut when met again, never an element. Every map and set
  // keyed by the file's text hashes with the file check's shared key hash, or
  // one the counter draws when none is given.
  final SvgKeyHash _keyHash;
  final List<int> _local = [0];
  final List<int> _elementOf = [-1];
  final List<int> _shapeRule = [0];
  final List<List<int>?> _deps = [null];
  final Map<int, Set<String>> _filterRefs = {};
  final Map<int, int> _nodeLayers = {};
  final List<bool> _isReference = [false];
  final List<int> _value = [-1, -1];
  final List<int> _rules = [0, 0];
  final List<int> _depth = [-1, -1];
  late final List<Map<String, int>> _referenceNodes = List.generate(
    _kindCount,
    (_) => _keyHash.map(),
  );
  late final Map<String, List<int>> _definitions = _keyHash.map();
  late final Map<String, int> _filterLayers = _keyHash.map();
  final List<int> _open = [0];
  final List<_Open> _openKinds = [_Open.other];
  final List<int> _filterProducts = [];
  final List<int> _filterPrimitives = [];
  final List<Set<String>> _filterKeys = [];

  /// The counts of each closed `<filter>` in closing order, kept only when
  /// [svgFilterCounts] asks for them.
  List<SvgFilterCount>? _filterCounts;
  final List<int> _mergeInputs = [];
  int _textDepth = 0;
  int _edges = 0;
  int _elements = 0;
  int _maxFilterLayers = 1;
  int _maxFilterPrimitives = 0;
  int _filterWork = 0;
  var _isLinked = false;

  final List<int> _frameNode = [];
  final List<int> _frameNext = [];
  final List<int> _frameSum = [];
  final List<int> _frameMax = [];
  final List<int> _frameUrl = [];
  final List<int> _frameClip = [];
  final List<int> _frameOneRuleClip = [];
  final List<int> _frameRules = [];
  final List<int> _frameLow = [];
  var _started = false;
  var _done = false;
  var _work = 0;
  var _workLimit = 0;
  var _total = 0;
  var _cap = 0;
  List<int>? _weights;

  /// The expanded count once [resolveSteps] has returned true, else 0.
  ///
  /// It is the cap plus one when the file expands past the cap, and also when
  /// the resolution stops on its work budget, which only a file with cycles
  /// that expand again per entry can reach; the true count may then be lower.
  int get total => _total;

  /// The largest layer count of any closed `<filter>`, referenced or not.
  ///
  /// It saturates at the same limit as a filter's own product.
  int get maxFilterLayers => _maxFilterLayers;

  /// The most primitives of any closed `<filter>`, referenced or not; it
  /// stops at [maxSvgFilterPrimitives] plus one.
  int get maxFilterPrimitives => _maxFilterPrimitives;

  /// The filter work of every closed `<filter>`, as [maxSvgFilterWork] counts
  /// it; it stops at [maxSvgFilterWork] plus one.
  int get filterWork => _filterWork;

  /// Records [event] when it opens or closes an element or holds text.
  void feed(XmlEvent event) {
    switch (event) {
      case XmlStartElementEvent():
        start(event);
      case XmlEndElementEvent():
        end();
      case XmlTextEvent():
        text(event.value);
      case XmlCDATAEvent():
        text(event.value);
      default:
    }
  }

  /// Records the element that [event] opens, and the references it holds.
  void start(XmlStartElementEvent event) {
    final name = event.localName;
    final node = _newNode(1);
    _elementOf[node] = _elements++;
    final parent = _open.last;
    if (_containerElements.contains(name)) {
      _local[parent]++;
      _addEdge(parent, node, _Edge.container);
    } else {
      _addEdge(parent, node, _Edge.child);
    }
    final keys = _recordAttributes(event, node);
    if (name == 'feMergeNode') {
      if (_mergeInputs.isNotEmpty) _mergeInputs.last++;
    } else if (_filterPrimitives.isNotEmpty) {
      _filterPrimitives.last = _capped(
        _filterPrimitives.last + 1,
        maxSvgFilterPrimitives,
      );
    }
    if (event.isSelfClosing) return;
    final kind = switch (name) {
      'text' || 'tspan' => _Open.text,
      'filter' => _Open.filter,
      'feMerge' => _Open.merge,
      _ => _Open.other,
    };
    switch (kind) {
      case _Open.text:
        _textDepth++;
      case _Open.filter:
        _filterProducts.add(1);
        _filterPrimitives.add(0);
        _filterKeys.add(keys);
      case _Open.merge:
        _mergeInputs.add(0);
      case _Open.other:
    }
    _open.add(node);
    _openKinds.add(kind);
  }

  /// Closes the element opened last.
  void end() {
    if (_open.length == 1) return;
    _open.removeLast();
    switch (_openKinds.removeLast()) {
      case _Open.text:
        _textDepth--;
      case _Open.filter:
        _closeFilter();
      case _Open.merge:
        _closeMerge();
      case _Open.other:
    }
  }

  /// Records a run of character data; it counts 1 inside `text` or `tspan`.
  void text(String value) {
    if (value.isNotEmpty && _textDepth > 0) _local[_open.last]++;
  }

  /// Does at most [steps] units of resolution work; returns true once done.
  ///
  /// The total passes [cap] as `cap + 1` and the work stops there. [weights],
  /// when given, holds each element's count in reading order, 0 past its end.
  /// A call with other [weights] or another [cap] than the run before starts
  /// a new run over the same graph.
  bool resolveSteps(
    int steps, {
    int cap = maxSvgExpandedElements,
    List<int>? weights,
  }) {
    if (_started && (!identical(weights, _weights) || cap != _cap)) _restart();
    if (_done) return true;
    if (!_started) _begin(cap, weights);
    for (var left = steps; left > 0; left--) {
      if (++_work > _workLimit) return _saturate(cap);
      final top = _frameNode.length - 1;
      final virtual = _frameNode[top];
      final deps = _deps[virtual >> 1];
      final next = _frameNext[top];
      if (deps == null || next >= deps.length) {
        if (_finish(top, cap)) return true;
        continue;
      }
      _frameNext[top] = next + 1;
      final edge = _edgeOf(deps[next]);
      final dep = _target(virtual, edge, deps[next] ~/ _edgeCount);
      if (dep < 0) continue;
      if (_depth[dep] >= 0) {
        if (_depth[dep] < _frameLow[top]) _frameLow[top] = _depth[dep];
      } else if (_value[dep] >= 0) {
        if (_fold(top, edge, _value[dep], _rules[dep], cap)) return true;
      } else {
        _push(dep);
      }
    }
    return false;
  }

  void _begin(int cap, List<int>? weights) {
    _started = true;
    _cap = cap;
    _weights = weights;
    if (!_isLinked) {
      _isLinked = true;
      while (_open.length > 1) {
        end();
      }
      _linkDefinitions();
      _boundLayers();
    }
    _workLimit = _workPerEdge * (2 * (_local.length + _edges) + cap) + 1024;
    _push(0);
  }

  /// Clears what a run resolved, keeping the graph.
  void _restart() {
    _started = false;
    _done = false;
    _work = 0;
    _total = 0;
    _value.fillRange(0, _value.length, -1);
    _rules.fillRange(0, _rules.length, 0);
    _depth.fillRange(0, _depth.length, -1);
    for (final frames in [
      _frameNode,
      _frameNext,
      _frameSum,
      _frameMax,
      _frameUrl,
      _frameClip,
      _frameOneRuleClip,
      _frameRules,
      _frameLow,
    ]) {
      frames.clear();
    }
  }

  /// The count [node] adds by itself: its weight in a weighted run.
  int _localOf(int node) {
    final weights = _weights;
    if (weights == null) return _local[node];
    final element = _elementOf[node];
    return element >= 0 && element < weights.length ? weights[element] : 0;
  }

  _Edge _edgeOf(int packed) => _Edge.values[packed % _edgeCount];

  /// The virtual node an [edge] of [virtual] leads to, or -1 when the context
  /// of [virtual] skips it.
  int _target(int virtual, _Edge edge, int dep) {
    final readsClip = virtual.isOdd;
    return switch (edge) {
      _Edge.child || _Edge.definition => 2 * dep + (readsClip ? 1 : 0),
      _Edge.container => readsClip ? 2 * dep + 1 : -1,
      _Edge.url => readsClip ? -1 : 2 * dep,
      _Edge.clip => readsClip ? -1 : 2 * dep + 1,
    };
  }

  int _newNode(int local, {bool isReference = false}) {
    _local.add(local);
    _elementOf.add(-1);
    _shapeRule.add(0);
    _deps.add(null);
    _isReference.add(isReference);
    _value
      ..add(-1)
      ..add(-1);
    _rules
      ..add(0)
      ..add(0);
    _depth
      ..add(-1)
      ..add(-1);
    return _local.length - 1;
  }

  void _addEdge(int node, int dep, _Edge edge) {
    (_deps[node] ??= []).add(dep * _edgeCount + edge.index);
    _edges++;
  }

  int _referenceNode(int kind, String id) => _referenceNodes[kind].putIfAbsent(
    id,
    () => _newNode(0, isReference: true),
  );

  /// Gives each reference node the elements that hold the id it names.
  void _linkDefinitions() {
    for (final nodes in _referenceNodes) {
      for (final MapEntry(key: id, value: reference) in nodes.entries) {
        for (final element in _definitions[id] ?? const <int>[]) {
          _addEdge(reference, element, _Edge.definition);
        }
      }
    }
  }

  /// Multiplies the open filter's layers by the inputs of the merge closing:
  /// a filter draws at most as many layers as the product of its merges'
  /// inputs, whatever they name.
  void _closeMerge() {
    final inputs = _mergeInputs.removeLast();
    if (_filterProducts.isEmpty || inputs < 2) return;
    final product = _filterProducts.last * inputs;
    _filterProducts.last = product > _layerLimit ? _layerLimit : product;
  }

  /// Records the closing filter's layers, primitives, and work. Its work is
  /// read from its final layer product, since a later merge multiplies the
  /// layers of every primitive before it; a filter around it holds its
  /// primitives too.
  void _closeFilter() {
    final layers = _filterProducts.removeLast();
    final primitives = _filterPrimitives.removeLast();
    if (_filterPrimitives.isNotEmpty) {
      _filterPrimitives.last = _capped(
        _filterPrimitives.last + primitives,
        maxSvgFilterPrimitives,
      );
    }
    _filterCounts?.add(SvgFilterCount(primitives: primitives, layers: layers));
    if (primitives > _maxFilterPrimitives) _maxFilterPrimitives = primitives;
    final work = (2 * primitives + 1) * _capped(layers, maxSvgFilterWork);
    _filterWork = _capped(_filterWork + work, maxSvgFilterWork);
    if (layers > _maxFilterLayers) _maxFilterLayers = layers;
    for (final key in _filterKeys.removeLast()) {
      final held = _filterLayers[key];
      if (held == null || layers > held) _filterLayers[key] = layers;
    }
  }

  /// Reads the attributes as the renderer does: each value trimmed, a value
  /// of `inherit` dropped, and each `style` declaration as one more attribute
  /// of the same name. A shape's clip rule is the last one it declares, read
  /// from its own attributes only, as the renderer reads a clip's. Returns the
  /// keys the renderer may name [node] by.
  Set<String> _recordAttributes(XmlStartElementEvent event, int node) {
    final isUse = event.localName == 'use';
    final keys = _keyHash.set();
    final urls = <int>{};
    final clips = <int>{};
    var hasId = false;
    String? clipRule;
    void record(String name, String value, {required bool isExact}) {
      if (value == _inheritValue) return;
      if (name == 'clip-rule' && isExact) clipRule = value;
      if (name == 'id') {
        hasId = hasId || isExact;
        keys.add(value);
      } else if (isUse && name == 'href' && value.startsWith('#')) {
        _addUse(node, value.substring(1));
      }
      if (!value.contains('url(')) return;
      final kind = _kindOf(name);
      for (final id in svgUrlIds(value)) {
        if (name == 'filter') (_filterRefs[node] ??= _keyHash.set()).add(id);
        (kind == _clipKind ? clips : urls).add(_referenceNode(kind, id));
      }
    }

    for (final attribute in event.attributes) {
      final value = attribute.value.trim();
      if (attribute.localName == 'style') {
        _readStyle(value, record);
      } else {
        record(attribute.localName, value, isExact: true);
      }
    }
    if (!hasId) keys.add(_noIdKey);
    if (_shapeElements.contains(event.localName)) {
      _shapeRule[node] = clipRule == _evenOddValue
          ? _evenOddRule
          : _nonZeroRule;
    }
    for (final key in keys) {
      (_definitions[key] ??= []).add(node);
    }
    for (final reference in urls) {
      _addEdge(node, reference, _Edge.url);
    }
    for (final reference in clips) {
      _addEdge(node, reference, _Edge.clip);
    }
    return keys;
  }

  /// Reads each declaration of a `style` [value] as the renderer does, by its
  /// second `:` part, and also by the whole rest, which only adds ids.
  void _readStyle(
    String value,
    void Function(String name, String value, {required bool isExact}) record,
  ) {
    for (final declaration in value.split(';')) {
      final parts = declaration.split(':');
      if (parts.length < 2) continue;
      final name = parts[0].trim();
      record(name, parts[1].trim(), isExact: true);
      if (parts.length == 2) continue;
      final rest = declaration.substring(declaration.indexOf(':') + 1);
      record(name, rest.trim(), isExact: false);
    }
  }

  void _addUse(int node, String id) {
    _addEdge(node, _referenceNode(_useKind, id), _Edge.definition);
    final trimmed = id.trim();
    if (trimmed == id) return;
    _addEdge(node, _referenceNode(_useKind, trimmed), _Edge.definition);
  }

  void _push(int virtual) {
    _frameNode.add(virtual);
    _frameNext.add(0);
    _frameSum.add(0);
    _frameMax.add(0);
    _frameUrl.add(0);
    _frameClip.add(0);
    _frameOneRuleClip.add(0);
    _frameRules.add(_shapeRule[virtual >> 1]);
    _frameLow.add(_noCut);
    if (_isReference[virtual >> 1]) _depth[virtual] = _frameNode.length - 1;
  }

  /// Folds the [value] and clip [rules] of a dependency reached by [edge]
  /// into [frame]; true once the frame passes [cap].
  bool _fold(int frame, _Edge edge, int value, int rules, int cap) {
    switch (edge) {
      case _Edge.child || _Edge.container:
        _frameSum[frame] += value;
        _frameRules[frame] |= rules;
      case _Edge.definition:
        if (value > _frameMax[frame]) _frameMax[frame] = value;
        _frameRules[frame] |= rules;
      case _Edge.url:
        _frameUrl[frame] += value;
      case _Edge.clip when rules == _mixedRules:
        _frameClip[frame] += value;
      case _Edge.clip:
        _frameOneRuleClip[frame] += value;
    }
    return _least(frame) > cap && _saturate(cap);
  }

  /// The value of [frame] before its filter layers, which only raise it.
  int _least(int frame) =>
      _base(frame) * (1 + _frameClip[frame]) +
      _frameOneRuleClip[frame] +
      _frameUrl[frame];

  int _base(int frame) =>
      _localOf(_frameNode[frame] >> 1) + _frameSum[frame] + _frameMax[frame];

  /// The value of [frame]; above [cap] once it passes it.
  int _valueOf(int frame, int cap) {
    final virtual = _frameNode[frame];
    final base = _base(frame);
    if (virtual.isOdd) return base;
    final drawn = base * _layers(virtual >> 1, cap);
    if (drawn > cap) return drawn;
    return drawn * (1 + _frameClip[frame]) +
        _frameOneRuleClip[frame] +
        _frameUrl[frame];
  }

  /// The filter layers the renderer draws [node] in, at most `cap + 1`.
  int _layers(int node, int cap) {
    final layers = _nodeLayers[node] ?? 1;
    return layers > cap ? cap + 1 : layers;
  }

  /// Works out once, after every filter has closed, the layers each element
  /// naming a filter draws in: the most a filter it may name holds, at least 1.
  void _boundLayers() {
    for (final MapEntry(key: node, value: ids) in _filterRefs.entries) {
      var layers = 1;
      for (final id in ids) {
        final held = _filterLayers[id] ?? 1;
        if (held > layers) layers = held;
      }
      _nodeLayers[node] = layers;
    }
    _filterRefs.clear();
  }

  bool _finish(int top, int cap) {
    final virtual = _frameNode[top];
    final value = _valueOf(top, cap);
    final rules = _frameRules[top];
    final low = _frameLow[top];
    _frameNode.removeLast();
    _frameNext.removeLast();
    _frameSum.removeLast();
    _frameMax.removeLast();
    _frameUrl.removeLast();
    _frameClip.removeLast();
    _frameOneRuleClip.removeLast();
    _frameRules.removeLast();
    _frameLow.removeLast();
    _depth[virtual] = -1;
    if (value > cap) return _saturate(cap);
    if (low > top) {
      _value[virtual] = value;
      _rules[virtual] = rules;
    }
    if (top == 0) {
      _total = value;
      _done = true;
      return true;
    }
    final parent = top - 1;
    if (low < top && low < _frameLow[parent]) _frameLow[parent] = low;
    final deps = _deps[_frameNode[parent] >> 1]!;
    final edge = _edgeOf(deps[_frameNext[parent] - 1]);
    return _fold(parent, edge, value, rules, cap);
  }

  bool _saturate(int cap) {
    _total = cap + 1;
    _done = true;
    return true;
  }
}

/// Resolves the expansion of [counter], whose events are all fed, and returns
/// the expanded count, or `cap + 1` once it passes [cap].
///
/// With [weights], each element counts its weight, as
/// [SvgExpansionCounter.resolveSteps] says. Gives the event loop back after
/// each [sliceBudget], as [checkSvgFile] does. [slice] is the running clock of
/// the caller's slice, so the resolution ends that slice instead of starting a
/// fresh one; null starts one.
Future<int> resolveSvgExpansion(
  SvgExpansionCounter counter, {
  Duration sliceBudget = svgSliceBudget,
  Stopwatch? slice,
  int cap = maxSvgExpandedElements,
  List<int>? weights,
}) async {
  final clock = slice ?? (Stopwatch()..start());
  while (!counter.resolveSteps(
    svgEventsPerClockCheck,
    cap: cap,
    weights: weights,
  )) {
    if (clock.elapsed >= sliceBudget) {
      await Future<void>.delayed(Duration.zero);
      clock.reset();
    }
  }
  return counter.total;
}

/// Returns the expanded element count of the svg file [text], or `cap + 1`
/// once it passes [cap]; reads and resolves it in one synchronous call.
///
/// It applies no install rule, so it counts a file [checkSvgFile] refuses.
int svgExpandedElementCount(String text, {int cap = maxSvgExpandedElements}) {
  final counter = SvgExpansionCounter();
  parseEvents(text).forEach(counter.feed);
  while (!counter.resolveSteps(svgEventsPerClockCheck, cap: cap)) {}
  return counter.total;
}

/// The primitives and layers of one closed `<filter>`.
final class SvgFilterCount {
  const new({required this.primitives, required this.layers});

  /// Every element inside the filter at any depth but `feMergeNode`; it stops
  /// at [maxSvgFilterPrimitives] plus one.
  final int primitives;

  /// The product of the filter's `feMerge` input counts; it saturates at the
  /// same limit as [SvgExpansionCounter.maxFilterLayers].
  final int layers;
}

/// Returns the counts of each `<filter>` of the svg file [text] in closing
/// order; a file the parser cannot read to its end, tags that do not match
/// included, counts the filters closed before the break.
///
/// It applies no install rule, so it counts a file [checkSvgFile] refuses.
List<SvgFilterCount> svgFilterCounts(String text) {
  final counts = <SvgFilterCount>[];
  final counter = SvgExpansionCounter().._filterCounts = counts;
  try {
    parseEvents(text, validateNesting: true).forEach(counter.feed);
  } on XmlException {
    // The filters closed before the break are counted already.
  }
  return counts;
}

/// The count [value] holds, or [cap] plus one once it passes [cap].
int _capped(int value, int cap) => value > cap ? cap + 1 : value;

/// Checks each distinct path of [paths] once, in ascending path order, with
/// [check] over its bytes in [entries]; returns the first failure, else null.
///
/// [check] defaults to [checkSvgFile]; a test passes a double to count the
/// files read. Every path must be a key of [entries]. One slice clock runs
/// across the files, so a run of small files gives the event loop back too.
Future<RemoteThemeFailure?> checkSvgFiles(
  Iterable<String> paths,
  Map<String, Uint8List> entries, {
  Future<RemoteThemeFailure?> Function(String path, Uint8List bytes)? check,
}) async {
  final slice = Stopwatch()..start();
  final checkFile =
      check ?? (path, bytes) => checkSvgFile(path, bytes, slice: slice);
  for (final path in {...paths}.toList()..sort()) {
    final failure = await checkFile(path, entries[path]!);
    if (failure != null) return failure;
    if (slice.elapsed >= svgSliceBudget) await _yieldSlice(slice);
  }
  return null;
}

/// Checks the svg file [bytes] of the zip entry [path] against the install
/// rules: at most [maxSvgBytes], at most [maxSvgDepth] nested elements, no
/// `<image>`, `<script>`, or `<style>` element, no self-closing `clipPath`,
/// `symbol`, `mask`, or nested `svg`, no element after the root element, no
/// `href` or `xlink:href` that points outside the file, tags that open and
/// close in matching pairs, no `stroke-dasharray` value below zero, above zero
/// and below 1/1,048,576, or in `em`, `ex`, or `rem`, no `transform` or
/// `gradientTransform` value longer than [maxSvgTransformLength] or that the
/// renderer's transform pattern does not wholly match, no `fill`, `stroke`,
/// `color`, `text-decoration-color`, or `stop-color` value that starts with
/// `rgb` or `hsl` and is not one whole call the renderer reads with every
/// number and whitespace run at most [maxSvgColorPart] code units and no
/// number ending in `.`, no `<filter>`,
/// referenced or not, of more than [maxSvgFilterPrimitives] primitives or more
/// than [maxSvgFilterLayers] layers, at most [maxSvgFilterWork] units of
/// filter work over every `<filter>`, no shape the renderer dashes reaching
/// past [maxSvgDashReach] from the origin on either axis after
/// its transforms, through every context that draws it, at most
/// [maxSvgDashWork] units of dash work, each dashed shape counted once per time
/// the expansion counts it, and at most [maxSvgExpandedElements] elements once
/// every reference expands, weighed as that constant says.
///
/// Reads the file with the decode and the event parser the renderer reads it
/// with, and gives the event loop back after each [sliceBudget], which defaults
/// to [svgSliceBudget]; [slice] is the running clock of the caller's slice,
/// null starting one. An invalid UTF-8 byte becomes U+FFFD, as it does in the
/// renderer, so it never lets a file skip the rules. An element the renderer
/// sees is an element this sees; a name in a comment or CDATA section is text
/// to both. Tags that do not match are refused, since the renderer pops a group
/// only on its own end tag and would build nesting the depth count cannot see.
/// A file the parser still cannot read fails to draw, so an illustration takes
/// the missing-art response and a slot shows its placeholder; it is held to the
/// element rules up to the token the parser cannot read, and of the rules over
/// the whole file only to the filter rules, over the filters that close before
/// that token, which the renderer traces as it reads them. The filter rules
/// run after the element rules, the dash reach rule after them, the dash work
/// rule after that, and the expansion rule last, so a file that also breaks
/// another rule reports that rule, and its failure carries no measured size.
/// Returns the first broken rule, else null.
Future<RemoteThemeFailure?> checkSvgFile(
  String path,
  Uint8List bytes, {
  Duration sliceBudget = svgSliceBudget,
  Stopwatch? slice,
  @visibleForTesting SvgKeyHash? keyHash,
}) async {
  if (bytes.length > maxSvgBytes) {
    return _broken(path, 'is longer than 128 KiB', measured: bytes.length);
  }
  final file = _SvgFileCheck(
    path,
    sliceBudget: sliceBudget,
    slice: slice ?? (Stopwatch()..start()),
    keyHash: keyHash ?? SvgKeyHash(),
  );
  try {
    final failure = await file.readEvents(
      utf8.decode(bytes, allowMalformed: true),
    );
    if (failure != null) return failure;
  } on XmlTagException {
    return _broken(path, 'is not well-formed: its tags do not match');
  } on XmlException {
    return file.checkFilters();
  }
  return file.checkWhole();
}

/// The rules [checkSvgFile] holds one file to, over the events it reads.
final class _SvgFileCheck {
  new(
    this.path, {
    required this.sliceBudget,
    required this.slice,
    required SvgKeyHash keyHash,
  }) : _expansion = SvgExpansionCounter(keyHash: keyHash),
       _dash = SvgDashCounter(keyHash: keyHash);

  final String path;
  final Duration sliceBudget;
  final Stopwatch slice;
  final SvgExpansionCounter _expansion;
  final SvgDashCounter _dash;
  var _depth = 0;
  var _hasRoot = false;

  /// Reads the events of [text] in slices, checking the element rules of each;
  /// returns the first rule broken. Throws what the event parser throws.
  ///
  /// Looks at the clock before it reads the event that makes
  /// [svgEventsPerClockCheck] events or [svgCodeUnitsPerClockCheck] code units
  /// of text, whichever comes first, that event's own text counted.
  Future<RemoteThemeFailure?> readEvents(String text) async {
    var eventsSinceClockCheck = 0;
    var unitsSinceClockCheck = 0;
    final events = parseEvents(text, validateNesting: true, withLocation: true);
    for (final event in events) {
      // `withLocation` gives every event its start and stop.
      unitsSinceClockCheck += event.stop! - event.start!;
      if (++eventsSinceClockCheck == svgEventsPerClockCheck ||
          unitsSinceClockCheck >= svgCodeUnitsPerClockCheck) {
        eventsSinceClockCheck = 0;
        unitsSinceClockCheck = 0;
        if (slice.elapsed >= sliceBudget) await _yieldSlice(slice);
      }
      _dash.feed(event);
      final failure = _checkEvent(event);
      if (failure != null) return failure;
      _expansion.feed(event);
    }
    return null;
  }

  RemoteThemeFailure? _checkEvent(XmlEvent event) {
    switch (event) {
      case XmlStartElementEvent():
        if (_depth == 0 && _hasRoot) {
          return _broken(path, 'has an element after the root element');
        }
        _hasRoot = true;
        final failure = _checkStart(
          path,
          event,
          _depth,
          _dash.startDashReadings,
          _dash.startAttributes,
        );
        if (failure == null && !event.isSelfClosing) _depth++;
        return failure;
      case XmlEndElementEvent():
        _depth--;
      default:
    }
    return null;
  }

  /// Applies the filter rules to the filters closed so far, in order: the
  /// primitive cap, the layer cap, and the work cap.
  RemoteThemeFailure? checkFilters() {
    if (_expansion.maxFilterPrimitives > maxSvgFilterPrimitives) {
      return _broken(path, 'has a filter of more than 256 primitives');
    }
    if (_expansion.maxFilterLayers > maxSvgFilterLayers) {
      return _broken(path, 'has a filter of more than 5,800 layers');
    }
    if (_expansion.filterWork > maxSvgFilterWork) {
      return _broken(
        path,
        'traces its filters into more than 16,384 units of work',
      );
    }
    return null;
  }

  /// Applies the rules that need every event, once all are read, in order:
  /// the filter rules, the dash reach, the dash work, and the expansion.
  Future<RemoteThemeFailure?> checkWhole() async {
    final filters = checkFilters();
    if (filters != null) return filters;
    if (await resolveSvgDashReach(
      _dash,
      sliceBudget: sliceBudget,
      slice: slice,
    )) {
      return _broken(path, 'has a dashed shape past 16,777,216 units');
    }
    if (await _isDashWorkPast()) {
      return _broken(path, 'dashes into more than 65,536 units of work');
    }
    final expanded = await resolveSvgExpansion(
      _expansion,
      sliceBudget: sliceBudget,
      slice: slice,
    );
    if (expanded > maxSvgExpandedElements) {
      return _broken(path, 'expands to more than 5,800 elements');
    }
    return null;
  }

  Future<bool> _isDashWorkPast() async {
    final weights = _dash.weights;
    if (weights.isEmpty) return false;
    final work = await resolveSvgExpansion(
      _expansion,
      sliceBudget: sliceBudget,
      slice: slice,
      cap: maxSvgDashWork,
      weights: weights,
    );
    return work > maxSvgDashWork;
  }
}

/// Gives the event loop back and starts a new slice on [slice].
Future<void> _yieldSlice(Stopwatch slice) async {
  await Future<void>.delayed(Duration.zero);
  slice.reset();
}

RemoteThemeFailure? _checkStart(
  String path,
  XmlStartElementEvent event,
  int depth,
  List<({List<double> values, bool isFontRelative})> dashReadings,
  Map<String, String> attributes,
) {
  final name = event.localName.toLowerCase();
  if (_refusedElements.contains(name)) {
    return _broken(path, 'holds a <$name> element');
  }
  final localName = event.localName;
  final isNestedSvg = localName == 'svg' && depth > 0;
  if (event.isSelfClosing &&
      (isNestedSvg || _unclosableElements.contains(localName))) {
    return _broken(path, 'has a self-closing <$localName> element');
  }
  if (depth + 1 > maxSvgDepth) {
    return _broken(path, 'nests more than $maxSvgDepth elements');
  }
  for (final attribute in event.attributes) {
    if (attribute.localName == 'href' && !attribute.value.startsWith('#')) {
      return _broken(path, 'holds an href that points outside the file');
    }
  }
  return _checkDash(path, dashReadings) ??
      _checkTransforms(path, attributes) ??
      _checkColors(path, attributes);
}

/// Refuses a color of the element's [attributes] that [isSvgColorRefused]
/// refuses. Reads every element, drawn or not, as [_checkTransforms] does.
RemoteThemeFailure? _checkColors(String path, Map<String, String> attributes) {
  for (final name in _colorAttributes) {
    final value = attributes[name];
    if (value != null && isSvgColorRefused(value)) {
      return _broken(
        path,
        'has a color function the renderer cannot read safely',
      );
    }
  }
  return null;
}

/// Refuses a `transform`, then a `gradientTransform`, of the element's
/// [attributes] past [maxSvgTransformLength], else one the renderer's pattern
/// does not wholly match. Reads every element, drawn or not, since the
/// renderer fails the whole file on such a value; never `patternTransform`,
/// which the renderer does not read.
RemoteThemeFailure? _checkTransforms(
  String path,
  Map<String, String> attributes,
) {
  for (final name in _transformAttributes) {
    final value = attributes[name];
    if (value == null) continue;
    switch (svgTransformFault(value)) {
      case SvgTransformFault.tooLong:
        return _broken(path, 'has a transform longer than 1,024 characters');
      case SvgTransformFault.unreadable:
        return _broken(path, 'has a transform the renderer cannot read');
      case null:
    }
  }
  return null;
}

/// Refuses a `stroke-dasharray` of the element, in an attribute or a `style`
/// declaration, read once into [readings], that holds a negative value, else
/// a value in `(0, 2^-20)`, else a font-relative unit.
RemoteThemeFailure? _checkDash(
  String path,
  List<({List<double> values, bool isFontRelative})> readings,
) {
  final values = [for (final reading in readings) ...reading.values];
  if (values.any((value) => value < 0)) {
    return _broken(path, 'has a negative stroke-dasharray value');
  }
  if (values.any((value) => value > 0 && value < minSvgDashValue)) {
    return _broken(path, 'has a stroke-dasharray value below 1/1,048,576');
  }
  if (readings.any((reading) => reading.isFontRelative)) {
    return _broken(
      path,
      'has a stroke-dasharray value in a font-relative unit',
    );
  }
  return null;
}

RemoteThemeFailure _broken(String path, String rule, {int? measured}) =>
    RemoteThemeFailure(
      StratumRemoteThemeErrorCode.unsafeSvg,
      'the svg file "${escapeZipText(path)}" $rule',
      path: path,
      measured: measured,
    );
