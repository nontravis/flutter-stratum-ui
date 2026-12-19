import 'package:xml/xml.dart' show XmlException;
import 'package:xml/xml_events.dart';

/// The work the renderer does to trace one `<filter>` into layers.
///
/// [primitives] counts the `feOffset`, `feGaussianBlur`, and `feMerge`
/// elements it reads; [work] counts its trace calls plus the layers each call
/// copies.
class RendererFilterWork {
  const new({required this.primitives, required this.work});

  final int primitives;
  final int work;
}

/// Replays vector_graphics_compiler 1.3.8's filter reading and trace on
/// [text], returning one entry per non-self-closing `<filter>` in the order
/// they close, null for a filter the renderer does not trace.
///
/// A test-only port of `_Elements.filter`, with the trace logic unchanged and
/// counters added. A file whose XML breaks off returns the filters closed
/// before the break. A filter the renderer skips as hidden, or one under a
/// hidden element, is traced as if shown, which only raises its work. A blur's
/// deviation is read with `double.tryParse`, not the renderer's unit reader.
List<RendererFilterWork?> rendererFilterWork(String text) {
  final reader = _FilterReader();
  try {
    parseEvents(text, validateNesting: true).forEach(reader.feed);
  } on XmlException {
    // The renderer has traced each filter closed before the break.
  }
  return reader.results;
}

const String _sourceGraphic = 'SourceGraphic';
const String _sourceAlpha = 'SourceAlpha';

class _Primitive {
  const new(this.type, {this.input = '', this.inputs = const []});

  final String type;
  final String input;
  final List<String> inputs;
}

/// Reads events as the renderer's filter handler does.
class _FilterReader {
  final List<RendererFilterWork?> results = [];

  /// Per open element, whether it is a `<filter>`.
  final List<bool> _openFilters = [];

  /// The depth of the filter being read, or -1 outside one.
  int _filterDepth = -1;

  /// The depth below which an unsupported child's subtree is discarded, or -1.
  int _discardDepth = -1;

  Map<String, _Primitive> _primitives = {};
  String? _lastResult;
  int _primitiveCount = 0;
  int _readPrimitives = 0;
  List<String>? _mergeInputs;
  String? _mergeResult;
  bool _hasUnsupported = false;

  void feed(XmlEvent event) {
    switch (event) {
      case XmlStartElementEvent():
        _start(event);
      case XmlEndElementEvent():
        _end(event.localName);
      default:
    }
  }

  void _start(XmlStartElementEvent event) {
    final isFilter = event.localName == 'filter';
    final isReading = _filterDepth >= 0 && _discardDepth < 0;
    if (isReading) _readChild(event);
    if (event.isSelfClosing) return;
    _openFilters.add(isFilter);
    if (isFilter && _filterDepth < 0) _openFilter();
  }

  void _openFilter() {
    _filterDepth = _openFilters.length;
    _primitives = {};
    _lastResult = null;
    _primitiveCount = 0;
    _readPrimitives = 0;
    _mergeInputs = null;
    _mergeResult = null;
    _hasUnsupported = false;
  }

  void _end(String name) {
    final depth = _openFilters.length;
    if (depth == 0) return;
    final isFilter = _openFilters.removeLast();
    if (depth == _discardDepth) {
      _discardDepth = -1;
    } else if (_discardDepth < 0 && _filterDepth >= 0) {
      if (name == 'feMerge') _closeMerge();
    }
    if (depth == _filterDepth) {
      _filterDepth = -1;
      results.add(_trace());
    } else if (isFilter) {
      results.add(null);
    }
  }

  void _readChild(XmlStartElementEvent event) {
    final attributes = _attributeMap(event);
    final name = event.localName;
    if (name == 'feGaussianBlur' || name == 'feOffset' || name == 'feMerge') {
      _readPrimitives++;
      final result =
          attributes['result'] ?? 'implicit_result_${_primitiveCount++}';
      final input = attributes['in'] ?? _lastResult ?? _sourceGraphic;
      if (name == 'feGaussianBlur') {
        if (_isValidDeviation(attributes['stdDeviation'])) {
          _primitives[result] = _Primitive('blur', input: input);
          _lastResult = result;
        }
      } else if (name == 'feOffset') {
        _primitives[result] = _Primitive('offset', input: input);
        _lastResult = result;
      } else if (event.isSelfClosing) {
        _primitives[result] = const _Primitive('merge');
        _lastResult = result;
      } else {
        _mergeResult = result;
        _mergeInputs = [];
      }
    } else if (name == 'feMergeNode') {
      _mergeInputs?.add(attributes['in'] ?? _lastResult ?? _sourceGraphic);
    } else {
      if (!event.isSelfClosing) _discardDepth = _openFilters.length + 1;
      _hasUnsupported = true;
    }
  }

  void _closeMerge() {
    final result = _mergeResult;
    final inputs = _mergeInputs;
    if (result == null || inputs == null) return;
    _primitives[result] = _Primitive('merge', inputs: inputs);
    _lastResult = result;
    _mergeResult = null;
    _mergeInputs = null;
  }

  RendererFilterWork? _trace() {
    final last = _lastResult;
    if (_hasUnsupported || last == null) return null;
    var work = 0;
    final visiting = <String>{};
    int? trace(String input) {
      work++;
      if (input == _sourceGraphic || input == _sourceAlpha) return 1;
      if (visiting.contains(input)) return null;
      final primitive = _primitives[input];
      if (primitive == null) return null;
      visiting.add(input);
      if (primitive.type == 'merge') {
        var merged = 0;
        for (final mergeInput in primitive.inputs) {
          final parentLayers = trace(mergeInput);
          if (parentLayers == null) {
            visiting.remove(input);
            return null;
          }
          merged += parentLayers;
          work += parentLayers;
        }
        visiting.remove(input);
        return merged;
      }
      final parentLayers = trace(primitive.input);
      visiting.remove(input);
      if (parentLayers == null) return null;
      work += parentLayers;
      return parentLayers;
    }

    trace(last);
    return RendererFilterWork(primitives: _readPrimitives, work: work);
  }
}

/// The attributes as the renderer maps them: each `style` declaration as one
/// more attribute, and a value of `inherit` dropped.
Map<String, String> _attributeMap(XmlStartElementEvent event) {
  final map = <String, String>{};
  for (final attribute in event.attributes) {
    final value = attribute.value.trim();
    if (attribute.localName == 'style') {
      for (final declaration in value.split(';')) {
        if (declaration.isEmpty) continue;
        final parts = declaration.split(':');
        final declared = parts[1].trim();
        if (declared != 'inherit') map[parts[0].trim()] = declared;
      }
    } else if (value != 'inherit') {
      map[attribute.localName] = value;
    }
  }
  return map;
}

/// Whether a blur keeps [raw] as its deviation: both parts read as numbers at
/// or above zero, or no value at all.
bool _isValidDeviation(String? raw) {
  if (raw == null) return true;
  final parts = raw
      .trim()
      .split(RegExp(r'[\s,]+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return true;
  final x = double.tryParse(parts.first);
  final y = parts.length > 1 ? double.tryParse(parts[1]) : x;
  return x != null && x >= 0 && y != null && y >= 0;
}
