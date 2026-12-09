import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_stratum_ui/src/themes/remote/remote_theme_error_code.dart';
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

/// The most elements an svg file of an installed zip may expand to.
///
/// The expanded count weighs what the file draws: each element and text run,
/// what a `<use>` or a gradient, mask, or pattern reference names once per
/// referring element, a clip's shapes once per clipped element, or times what
/// it clips when they mix clip rules, and filtered content per filter layer;
/// see [SvgExpansionCounter].
const int maxSvgExpandedElements = 5800;

const Set<String> _refusedElements = {'image', 'script', 'style'};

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
const int _space = 0x20;
const int _tab = 0x09;
const int _carriageReturn = 0x0D;
const int _noBreakSpace = 0xA0;
const int _enQuad = 0x2000;
const int _hairSpace = 0x200A;

/// The whitespace above [_noBreakSpace] that a regular expression's `\s`
/// matches, besides the run from [_enQuad] to [_hairSpace].
const Set<int> _wideSpaces = {
  0x1680,
  0x2028,
  0x2029,
  0x202F,
  0x205F,
  0x3000,
  0xFEFF,
};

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
Iterable<String> _urlIds(String value) sync* {
  if (value.startsWith('url(#') && value.endsWith(')')) {
    yield value.substring(5, value.length - 1);
  }
  var from = 0;
  while (true) {
    final open = value.indexOf('url(', from);
    if (open < 0) return;
    var at = _skipSpaces(value, open + 4);
    if (at < value.length && _isQuote(value.codeUnitAt(at))) {
      at = _skipSpaces(value, at + 1);
    }
    from = at;
    if (at >= value.length || value.codeUnitAt(at) != _hashMark) continue;
    final end = _idEnd(value, at + 1);
    yield value.substring(at + 1, end);
    from = end;
  }
}

/// Whether [unit] is whitespace as a regular expression's `\s` reads it.
bool _isSpace(int unit) {
  if (unit <= _space) {
    return unit == _space || (unit >= _tab && unit <= _carriageReturn);
  }
  return unit == _noBreakSpace ||
      (unit >= _enQuad && unit <= _hairSpace) ||
      _wideSpaces.contains(unit);
}

bool _isQuote(int unit) => unit == _doubleQuote || unit == _singleQuote;

int _skipSpaces(String value, int from) {
  var at = from;
  while (at < value.length && _isSpace(value.codeUnitAt(at))) {
    at++;
  }
  return at;
}

int _idEnd(String value, int from) {
  var at = from;
  while (at < value.length) {
    final unit = value.codeUnitAt(at);
    if (unit == _closingParen || _isQuote(unit) || _isSpace(unit)) break;
    at++;
  }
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
final class SvgExpansionCounter {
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
  // reference node is cut when met again, never an element.
  final List<int> _local = [0];
  final List<int> _shapeRule = [0];
  final List<List<int>?> _deps = [null];
  final Map<int, Set<String>> _filterRefs = {};
  final Map<int, int> _nodeLayers = {};
  final List<bool> _isReference = [false];
  final List<int> _value = [-1, -1];
  final List<int> _rules = [0, 0];
  final List<int> _depth = [-1, -1];
  final List<Map<String, int>> _referenceNodes = List.generate(
    _kindCount,
    (_) => {},
  );
  final Map<String, List<int>> _definitions = {};
  final Map<String, int> _filterLayers = {};
  final List<int> _open = [0];
  final List<_Open> _openKinds = [_Open.other];
  final List<int> _filterProducts = [];
  final List<Set<String>> _filterKeys = [];
  final List<int> _mergeInputs = [];
  int _textDepth = 0;
  int _edges = 0;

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

  /// The expanded count once [resolveSteps] has returned true, else 0.
  ///
  /// It is the cap plus one when the file expands past the cap, and also when
  /// the resolution stops on its work budget, which only a file with cycles
  /// that expand again per entry can reach; the true count may then be lower.
  int get total => _total;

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
    final parent = _open.last;
    if (_containerElements.contains(name)) {
      _local[parent]++;
      _addEdge(parent, node, _Edge.container);
    } else {
      _addEdge(parent, node, _Edge.child);
    }
    final keys = _recordAttributes(event, node);
    if (name == 'feMergeNode' && _mergeInputs.isNotEmpty) _mergeInputs.last++;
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
  /// The total passes [cap] as `cap + 1` and the work stops there.
  bool resolveSteps(int steps, {int cap = maxSvgExpandedElements}) {
    if (_done) return true;
    if (!_started) _begin(cap);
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

  void _begin(int cap) {
    _started = true;
    while (_open.length > 1) {
      end();
    }
    _linkDefinitions();
    _boundLayers();
    _workLimit = _workPerEdge * (2 * (_local.length + _edges) + cap) + 1024;
    _push(0);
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

  void _closeFilter() {
    final layers = _filterProducts.removeLast();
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
    final keys = <String>{};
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
      for (final id in _urlIds(value)) {
        if (name == 'filter') (_filterRefs[node] ??= {}).add(id);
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
      _local[_frameNode[frame] >> 1] + _frameSum[frame] + _frameMax[frame];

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
/// Gives the event loop back after each [sliceBudget], as [checkSvgFile] does.
/// [slice] is the running clock of the caller's slice, so the resolution ends
/// that slice instead of starting a fresh one; null starts one.
Future<int> resolveSvgExpansion(
  SvgExpansionCounter counter, {
  Duration sliceBudget = svgSliceBudget,
  Stopwatch? slice,
  int cap = maxSvgExpandedElements,
}) async {
  final clock = slice ?? (Stopwatch()..start());
  while (!counter.resolveSteps(svgEventsPerClockCheck, cap: cap)) {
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

/// Checks each distinct path of [paths] once, in ascending path order, with
/// [check] over its bytes in [entries]; returns the first failure, else null.
///
/// [check] defaults to [checkSvgFile]; a test passes a double to count the
/// files read. Every path must be a key of [entries].
Future<RemoteThemeFailure?> checkSvgFiles(
  Iterable<String> paths,
  Map<String, Uint8List> entries, {
  Future<RemoteThemeFailure?> Function(String path, Uint8List bytes) check =
      checkSvgFile,
}) async {
  for (final path in {...paths}.toList()..sort()) {
    final failure = await check(path, entries[path]!);
    if (failure != null) return failure;
  }
  return null;
}

/// Checks the svg file [bytes] of the zip entry [path] against the install
/// rules: at most [maxSvgBytes], at most [maxSvgDepth] nested elements, no
/// `<image>`, `<script>`, or `<style>` element, no self-closing `clipPath`,
/// `symbol`, `mask`, or nested `svg`, no element after the root element, no
/// `href` or `xlink:href` that points outside the file, tags that open and
/// close in matching pairs, and at most [maxSvgExpandedElements] elements once
/// every reference expands, weighed as that constant says.
///
/// Reads the file with the decode and the event parser the renderer reads it
/// with, and gives the event loop back after each [sliceBudget], which defaults
/// to [svgSliceBudget]. An invalid UTF-8 byte becomes U+FFFD, as it does in the
/// renderer, so it never lets a file skip the rules. An element the renderer
/// sees is an element this sees; a name in a comment or CDATA section is text
/// to both. Tags that do not match are refused, since the renderer pops a group
/// only on its own end tag and would build nesting the depth count cannot see.
/// A file the parser still cannot read breaks no rule here: it fails to draw,
/// so an illustration takes the missing-art response and a slot shows its
/// placeholder. The expansion rule runs last, so a file that also breaks
/// another rule reports that rule, and its failure carries no measured size.
/// Returns the first broken rule, else null.
Future<RemoteThemeFailure?> checkSvgFile(
  String path,
  Uint8List bytes, {
  Duration sliceBudget = svgSliceBudget,
}) async {
  if (bytes.length > maxSvgBytes) {
    return _broken(path, 'is longer than 128 KiB', measured: bytes.length);
  }
  final text = utf8.decode(bytes, allowMalformed: true);
  final counter = SvgExpansionCounter();
  var depth = 0;
  var hasRoot = false;
  var sinceClockCheck = 0;
  final slice = Stopwatch()..start();
  try {
    for (final event in parseEvents(text, validateNesting: true)) {
      if (++sinceClockCheck == svgEventsPerClockCheck) {
        sinceClockCheck = 0;
        if (slice.elapsed >= sliceBudget) {
          await Future<void>.delayed(Duration.zero);
          slice.reset();
        }
      }
      switch (event) {
        case XmlStartElementEvent():
          if (depth == 0 && hasRoot) {
            return _broken(path, 'has an element after the root element');
          }
          hasRoot = true;
          final failure = _checkStart(path, event, depth);
          if (failure != null) return failure;
          if (!event.isSelfClosing) depth++;
        case XmlEndElementEvent():
          depth--;
        default:
      }
      counter.feed(event);
    }
  } on XmlTagException {
    return _broken(path, 'is not well-formed: its tags do not match');
  } on XmlException {
    return null;
  }
  final expanded = await resolveSvgExpansion(
    counter,
    sliceBudget: sliceBudget,
    slice: slice,
  );
  if (expanded > maxSvgExpandedElements) {
    return _broken(path, 'expands to more than 5,800 elements');
  }
  return null;
}

RemoteThemeFailure? _checkStart(
  String path,
  XmlStartElementEvent event,
  int depth,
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
  return null;
}

RemoteThemeFailure _broken(String path, String rule, {int? measured}) =>
    RemoteThemeFailure(
      StratumRemoteThemeErrorCode.unsafeSvg,
      'the svg file "${escapeZipText(path)}" $rule',
      path: path,
      measured: measured,
    );
