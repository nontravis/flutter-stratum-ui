import 'package:flutter_svg/flutter_svg.dart'
    show ColorMapper, SvgLoader, SvgTheme;
import 'package:meta/meta.dart';
import 'package:xml/xml.dart';

const _paintNames = {'fill', 'stroke', 'fill-opacity', 'stroke-opacity'};
const _opacityNames = {'opacity'};
const _layerNames = {
  'id',
  'transform',
  'clip-path',
  'mask',
  'filter',
  'mix-blend-mode',
};
const _containers = {'svg', 'g', 'a', 'switch'};

/// Containers whose content a `use` draws, inheriting the paints there.
const _useTargets = {'defs', 'symbol'};

/// Containers whose content draws with the paints around the container.
const _paintServers = {'mask', 'pattern', 'marker'};
const _shapes = {
  'path',
  'rect',
  'circle',
  'ellipse',
  'line',
  'polyline',
  'polygon',
};
const _paintInheritingLeaves = {'text', 'use'};
const _numberUnits = ['rem', 'em', 'ex', 'px', 'pt', '%'];

/// SVG's initial fill, black, which is also the ink key color.
const _initialFill = '#000000';
const _none = 'none';
const _currentColor = 'currentcolor';

/// Longer than any color, `none`, `currentColor`, or `url(#id)` a design
/// tool writes; a longer paint is hostile input copied onto every shape.
const _maxPaintLength = 128;

/// How many times its input the rewrite may add: real art rewrites each paint
/// once and adds a layer per translucent shape, well below it, while a paint
/// pushed onto many tiny shapes grows with their product.
const _maxGrowth = 8;

/// Loads a theme illustration whose key colors a [ColorMapper] paints in
/// role colors that may be translucent.
///
/// Before parsing, in flutter_svg's own isolate, the loader moves every
/// opacity onto a group layer, so it stacks on the mapped color's alpha.
@internal
@immutable
final class IllustrationSvgLoader extends SvgLoader<void> {
  const new(this.svg, {required ColorMapper super.colorMapper});

  final String svg;

  @override
  String provideSvg(void message) => _OpacityRewrite(svg).run();

  @override
  bool operator ==(Object other) =>
      other is IllustrationSvgLoader &&
      other.svg == svg &&
      other.colorMapper == colorMapper;

  @override
  int get hashCode => Object.hash(svg, colorMapper);
}

/// Thrown when a rewrite would grow past its budget or meets a paint too long
/// to be real art; the file then fails as a broken one does.
final class IllustrationRewriteTooLarge implements Exception {
  const new(this.message);

  final String message;

  @override
  String toString() => 'IllustrationRewriteTooLarge: $message';
}

// WORKAROUND: vector_graphics_compiler keeps a fill color's alpha in the
// fill's opacity slot, so a translucent mapped color replaces the element's
// opacity and fill-opacity, passes to children that set their own fill, and
// turns a group that carries it into a layer; a stroke-opacity replaces a
// stroke color's alpha. Remove when vector_graphics_compiler stacks element
// opacity with a mapped color's alpha.
/// Rewrites one SVG so no group carries a paint and every shape draws its
/// opacity as a group layer, within a byte budget.
final class _OpacityRewrite {
  new(this.svg) : _budget = svg.length * _maxGrowth;

  final String svg;
  int _budget;

  String run() {
    final document = XmlDocument.parse(svg);
    _visit(document.rootElement, const {}, const {}, isDrawn: true);
    return document.toXmlString();
  }

  // MARK: - Tree walk

  /// Rewrites [element]'s subtree.
  ///
  /// [inherited] holds the paints to write on shapes; [lexical] holds every
  /// paint the ancestors set. [isDrawn] is false in content a `use` draws,
  /// which takes its paints from there.
  void _visit(
    XmlElement element,
    Map<String, String> inherited,
    Map<String, String> lexical, {
    required bool isDrawn,
  }) {
    final name = element.localName;
    if (_shapes.contains(name) || _paintInheritingLeaves.contains(name)) {
      return _visitLeaf(element, inherited, isDrawn: isDrawn);
    }
    final isContainer = _containers.contains(name);
    if (!isContainer &&
        !_useTargets.contains(name) &&
        !_paintServers.contains(name)) {
      return;
    }
    final own = _takePaints(element);
    final around = {...lexical, ...own};
    final (paints, drawn) = isContainer
        ? ({...inherited, ...own}, isDrawn)
        : _paintServers.contains(name)
        ? (around, true)
        : (own, false);
    for (final child in element.childElements.toList()) {
      _visit(child, paints, around, isDrawn: drawn);
    }
  }

  void _visitLeaf(
    XmlElement leaf,
    Map<String, String> inherited, {
    required bool isDrawn,
  }) {
    final paints = _resolvePaints({
      ...inherited,
      ..._takePaints(leaf),
    }, isDrawn: isDrawn);
    // A text or use passes its paints to content that may set its own.
    if (leaf.localName == 'text') return _setAll(leaf, paints);
    final opacity = _opacity(_take(leaf, _opacityNames)['opacity']);
    if (opacity == 0) return leaf.remove();
    if (_shapes.contains(leaf.localName)) {
      return _stackShape(leaf, paints, opacity, isDrawn: isDrawn);
    }
    _setAll(leaf, paints);
    _fade(leaf, opacity);
  }

  /// Sets [paints] on [shape] and draws its opacities as group layers.
  ///
  /// A shape that fills and strokes with a fill or stroke opacity splits into
  /// a fill-only and a stroke-only copy, each in its own layer.
  void _stackShape(
    XmlElement shape,
    Map<String, String> paints,
    double opacity, {
    required bool isDrawn,
  }) {
    final fillOpacity = _opacity(paints.remove('fill-opacity'));
    final strokeOpacity = _opacity(paints.remove('stroke-opacity'));
    _setAll(shape, paints);
    final fills = _isPainted(paints['fill'], isDrawn: isDrawn);
    final strokes = _isPainted(paints['stroke'], isDrawn: isDrawn);
    if (!fills || !strokes || (fillOpacity == 1 && strokeOpacity == 1)) {
      final paintOpacity = fills ? fillOpacity : (strokes ? strokeOpacity : 1);
      return _fade(shape, opacity * paintOpacity);
    }
    final layer = _layer(_take(shape, _layerNames), opacity);
    final strokeOnly = shape.copy()..setAttribute('fill', _none);
    _charge(strokeOnly.toXmlString().length);
    shape
      ..setAttribute('stroke', _none)
      ..replace(layer);
    layer.children.addAll([
      ?_faded(shape, fillOpacity),
      ?_faded(strokeOnly, strokeOpacity),
    ]);
  }

  // MARK: - Layers

  /// Replaces [node] with a layer drawn at [opacity] that holds it.
  void _fade(XmlElement node, double opacity) {
    if (opacity == 1) return;
    if (opacity == 0) return node.remove();
    final layer = _layer(_take(node, _layerNames), opacity);
    node.replace(layer);
    layer.children.add(node);
  }

  /// The detached [node] inside a layer at [opacity], or null when it draws
  /// nothing.
  XmlElement? _faded(XmlElement node, double opacity) => switch (opacity) {
    0 => null,
    1 => node,
    _ => _layer(const {}, opacity)..children.add(node),
  };

  XmlElement _layer(Map<String, String> attributes, double opacity) {
    final layer = XmlElement.tag(
      'g',
      attributes: [
        for (final MapEntry(:key, :value) in attributes.entries)
          XmlAttribute(XmlName.parts(key), value),
        if (opacity < 1)
          XmlAttribute(const XmlName.parts('opacity'), '$opacity'),
      ],
    );
    _charge(layer.toXmlString().length);
    return layer;
  }

  // MARK: - Paints

  Map<String, String> _takePaints(XmlElement element) {
    final paints = _take(element, _paintNames);
    for (final MapEntry(:key, :value) in paints.entries) {
      if (value.length > _maxPaintLength) {
        throw IllustrationRewriteTooLarge(
          'a $key of ${value.length} characters on <${element.localName}>',
        );
      }
    }
    return paints;
  }

  void _setAll(XmlElement element, Map<String, String> paints) {
    for (final MapEntry(:key, :value) in paints.entries) {
      _charge(key.length + value.length + 4);
      element.setAttribute(key, value);
    }
  }

  /// Counts [bytes] the rewrite adds against its budget.
  void _charge(int bytes) {
    _budget -= bytes;
    if (_budget < 0) {
      throw IllustrationRewriteTooLarge(
        'the rewrite grows past $_maxGrowth times its ${svg.length} bytes',
      );
    }
  }
}

/// Gives a drawn shape that sets no fill the initial black fill, so the mapper
/// sees it, and spells out `currentColor`.
///
/// vector_graphics_compiler paints a fill or stroke `currentColor` in the
/// theme's current color, whatever `color` the element sets, so this does too.
Map<String, String> _resolvePaints(
  Map<String, String> paints, {
  required bool isDrawn,
}) {
  if (isDrawn) paints.putIfAbsent('fill', () => _initialFill);
  for (final name in const ['fill', 'stroke']) {
    if (paints[name]?.toLowerCase() == _currentColor) {
      paints[name] = _themeCurrentColor();
    }
  }
  return paints;
}

String _themeCurrentColor() {
  final rgb = const SvgTheme().currentColor.toARGB32() & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0')}';
}

/// Whether [paint] draws; an unset paint draws only where a `use` may set it.
bool _isPainted(String? paint, {required bool isDrawn}) =>
    paint != _none && (paint != null || !isDrawn);

/// Parses an opacity as vector_graphics_compiler does, clamped to 0 to 1; an
/// absent opacity is 1.
double _opacity(String? raw) {
  if (raw == null) return 1;
  final number = _numberUnits.fold(
    raw,
    (text, unit) => text.replaceFirst(unit, ''),
  );
  return double.parse(number.trim()).clamp(0, 1).toDouble();
}

/// Removes [names] from [element]'s attributes and style and returns their
/// values, the last one written winning as vector_graphics_compiler reads
/// them; an `inherit` value counts as unset.
Map<String, String> _take(XmlElement element, Set<String> names) {
  final taken = <String, String>{};
  for (final attribute in element.attributes.toList()) {
    final name = attribute.localName;
    if (name == 'style') {
      _takeFromStyle(element, attribute, names, taken);
    } else if (names.contains(name)) {
      _record(taken, name, attribute.value);
      element.attributes.remove(attribute);
    }
  }
  return taken;
}

void _takeFromStyle(
  XmlElement element,
  XmlAttribute style,
  Set<String> names,
  Map<String, String> taken,
) {
  final kept = <String>[];
  for (final declaration in style.value.split(';')) {
    final colon = declaration.indexOf(':');
    final property = colon < 0 ? '' : declaration.substring(0, colon).trim();
    if (names.contains(property)) {
      _record(taken, property, declaration.substring(colon + 1));
    } else if (declaration.trim().isNotEmpty) {
      kept.add(declaration);
    }
  }
  if (kept.isEmpty) {
    element.attributes.remove(style);
  } else {
    style.value = kept.join(';');
  }
}

void _record(Map<String, String> taken, String name, String raw) {
  final value = raw.trim();
  if (value != 'inherit') taken[name] = value;
}
