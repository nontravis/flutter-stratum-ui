import 'package:flutter_stratum_ui/src/themes/config/format_error.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/load_yaml_text.dart';
import 'package:flutter_stratum_ui/src/themes/config/reader.dart';
import 'package:flutter_stratum_ui/src/themes/config/schema_version.dart';
import 'package:yaml/yaml.dart';

/// One file's plain tree after stage 2, and the origin of each of its
/// paths. `$schema` is not part of it: stage 1 read it, and it never merges.
final class ThemeTree {
  new(this.tree, this.origins, {this.copied = const {}});

  /// The file's values, keys in string form, refused nodes removed.
  final Map<String, Object?> tree;

  /// The origin of every path [tree] holds; the root is `''`.
  final Map<String, ThemeOrigin> origins;

  /// The paths of the leaves the check copied from another path of the same
  /// file, which report no error of their own: the copy of a flat `opacity`
  /// key in the `dark` set.
  final Set<String> copied;
}

/// The result of stage 2: the schema the package default defines, and each
/// file's tree, the package default first.
typedef CheckedThemes = ({ThemeSchema schema, List<ThemeTree> files});

/// The shape of the package default: which keys a layer
/// may write, which paths hold one token, and which maps are open.
final class ThemeSchema {
  new(this.base);

  /// The token groups an alias may name; a `border` or
  /// `blur` alias names a token of its own group.
  static const tokenGroups = {
    'space',
    'radius',
    'layouts',
    'palette',
    'color',
    'border',
    'blur',
  };

  /// The groups that hold one map per color set: `color`, and `system`,
  /// `focus`, and `opacity`, whose sets mirror it.
  static const setGroups = {'color', 'system', 'focus', 'opacity'};

  /// Each color set, and the set whose keys it takes.
  static const colorSets = {
    'light': 'light',
    'dark': 'dark',
    'highContrastLight': 'light',
    'highContrastDark': 'dark',
  };

  static const _absent = Object();

  /// The plain tree of the package default.
  final Map<String, Object?> base;

  /// Whether a layer may write any key below [path]: `extensions`,
  /// `typography`, `illustrations.files`, `palette.app`, and the `app` map of
  /// each color set.
  bool isOpen(List<String> path) => switch (path) {
    ['extensions'] ||
    ['typography'] ||
    ['illustrations', 'files'] ||
    ['palette', 'app'] => true,
    ['color', final colorSet, 'app'] => colorSets.containsKey(colorSet),
    _ => false,
  };

  /// Whether each key of the map at [path] is a name an author picks inside
  /// an open map: an `illustrations.files` name, a `palette.app` ramp name
  /// or shade key, a `color.<set>.app` name, a `typography.fonts` or
  /// `typography.families` key, or any key at any depth of `extensions`.
  static bool namesAuthorKeys(List<String> path) => switch (path) {
    ['illustrations', 'files'] ||
    ['palette', 'app'] ||
    ['palette', 'app', _] ||
    ['typography', 'fonts'] ||
    ['typography', 'families'] ||
    ['extensions', ...] => true,
    ['color', final colorSet, 'app'] => colorSets.containsKey(colorSet),
    _ => false,
  };

  /// Whether [path] holds one value, which a layer replaces whole: a token
  /// of `space`, `radius`, or `layouts` (a window-size map included), the
  /// `component.default-size` value, an `assets` slot or an
  /// `illustrations.files` entry (a path or a light and dark pair), a palette
  /// shade, an app color, or any other path where the package default holds
  /// no map.
  bool isLeaf(List<String> path) => switch (path) {
    ['space' || 'radius' || 'layouts', _] => true,
    ['assets', _] => true,
    ['illustrations', 'files', _] => true,
    ['component', 'default-size'] => true,
    ['palette', 'app', _, _] => true,
    ['palette', final ramp, _] => ramp != 'app',
    ['color', final colorSet, 'app', _] => colorSets.containsKey(colorSet),
    _ => _baseHoldsLeaf(path),
  };

  /// The map of the package default that lists the keys a layer may write
  /// at [path]; a high-contrast set of a [setGroups] group reads its base
  /// set. Null when the package default holds no map there.
  Map<String, Object?>? keysAt(List<String> path) {
    final node = _baseAt(path);
    return node is Map<String, Object?> ? node : null;
  }

  /// The value the package default holds at [path] when it is one value, not
  /// a map; null when it holds a map there or nothing.
  Object? baseLeafAt(List<String> path) {
    final node = _baseAt(path);
    return identical(node, _absent) || node is Map<String, Object?>
        ? null
        : node;
  }

  bool _baseHoldsLeaf(List<String> path) {
    final node = _baseAt(path);
    return !identical(node, _absent) && node is! Map<String, Object?>;
  }

  Object? _baseAt(List<String> path) {
    Object? node = base;
    for (final (index, key) in path.indexed) {
      final name = index == 1 && setGroups.contains(path.first)
          ? colorSets[key] ?? key
          : key;
      if (node is! Map<String, Object?> || !node.containsKey(name)) {
        return _absent;
      }
      node = node[name];
    }
    return node;
  }
}

/// The characters no name inside an open map holds: a `.` would read as a
/// path to a nested value, and a brace as part of an alias.
final _reservedChars = RegExp('[.{}]');

/// A [ThemeKeyRefusal] that reports a name of an open map holding a
/// reserved character as `reserved_char` at its path, in the file at index
/// [source], and refuses it so no other stage reads it.
ThemeKeyRefusal refuseReservedChars(ThemeErrors errors, int source) =>
    (path, key) {
      final parent = path.isEmpty ? const <String>[] : path.split('.');
      if (!ThemeSchema.namesAuthorKeys(parent)) return false;
      final name = '${key.value}';
      final char = _reservedChars.firstMatch(name)?[0];
      if (char == null) return false;
      errors.add(
        StratumThemeErrorCode.reservedChar,
        childPath(path, name),
        'key ${ThemeReader.show(name)} holds the reserved character '
        '${ThemeReader.show(char)}',
        source: source,
        at: positionOf(key),
      );
      return true;
    };

/// Stage 2: turns each root into a plain tree and checks
/// the keys of each layer against the package default, `roots.first`.
///
/// A refused node is reported to [errors] and left out of its tree, so the
/// lower layers' value stays in its place. A name of an open map that holds
/// a reserved character is refused in every file, the package default
/// included, before the merge.
CheckedThemes checkThemeKeys(List<YamlMap> roots, ThemeErrors errors) {
  final baseOrigins = <String, ThemeOrigin>{};
  final plain =
      plainOf(
            roots.first,
            path: '',
            source: 0,
            origins: baseOrigins,
            refuse: refuseReservedChars(errors, 0),
          )!
          as Map<String, Object?>;
  final baseTree = {
    for (final MapEntry(:key, :value) in plain.entries)
      if (key != r'$schema') key: value,
  };
  baseOrigins.remove(r'$schema');
  final schema = ThemeSchema(baseTree);
  return (
    schema: schema,
    files: [
      ThemeTree(baseTree, baseOrigins),
      for (var index = 1; index < roots.length; index++)
        _LayerCheck(
          schema,
          errors,
          index,
          minor: _minorOf(roots[index]),
        ).run(roots[index]),
    ],
  );
}

/// The minor of the layer's `$schema`; 0 for an unreadable version, so it
/// takes no key a later minor added.
int _minorOf(YamlMap root) {
  final schema = root[r'$schema'];
  final version = schema is String
      ? StratumSchemaVersion.tryParse(schema)
      : null;
  return version?.minor ?? 0;
}

/// Whether the layer written as [yaml] writes `opacity` as flat keys: its
/// `$schema` is older than the first minor that takes the sets.
bool writesFlatOpacity(String yaml) =>
    _minorOf(loadYamlText(yaml) as YamlMap) <
    _LayerCheck._opacitySetsSinceMinor;

final class _LayerCheck {
  new(this._schema, this._errors, this._source, {required this.minor});

  static const _refused = Object();

  /// The first `$schema` minor that takes each key, by dotted path; an older
  /// layer's key is `unknown_key`, and a key not listed takes every minor.
  /// The `inset` key of a `shadow.<level>` layer, which the key walk does not
  /// reach, has its own gate, [_insetSinceMinor].
  static const _sinceMinor = {
    'animation.presence': 1,
    'animation.swap': 1,
    'illustrations': 2,
    'shadow.text': 3,
    'animation.duration.macro': 4,
    'animation.duration.transition': 4,
    'shadow.hover': 6,
    'shadow.hover-light': 6,
    'shadow.hover-destructive': 6,
    'component.disabled-grayscale': 6,
    'assets.logo': 6,
    'animation.curve.chat': 7,
    'animation.curve.emphasizedOut': 7,
    'animation.curve.overshoot': 7,
    'animation.curve.change': 7,
    'animation.spring': 7,
    'animation.spring.pageSnap': 10,
    'opacity.light.media-plate': 11,
    'opacity.dark.media-plate': 11,
    'opacity.highContrastLight.media-plate': 11,
    'opacity.highContrastDark.media-plate': 11,
    // A file below v2.9 writes it flat, checked against the light set's keys.
    'opacity.media-plate': 11,
  };

  /// The first `$schema` minor that takes `inset` on a shadow layer.
  static const _insetSinceMinor = 6;

  /// The first `$schema` minor that takes a `{ light, dark }` pair at an
  /// `assets.<slot>`, which the key walk does not reach.
  static const _slotPairSinceMinor = 8;

  /// The first `$schema` minor that takes the `opacity` group as sets; an
  /// older layer writes its flat `disabled` and `scrim`, which read as the
  /// value of both the `light` and the `dark` set.
  static const _opacitySetsSinceMinor = 9;

  /// The first `$schema` minor that no longer takes the per-hue `on-color`
  /// group of `color.<set>.text` and `color.<set>.icon`.
  static const _retiredInMinor = 3;

  /// The first `$schema` minor that no longer takes a size group in the
  /// `component` group.
  static const _componentRetiredInMinor = 5;

  /// The size groups of the `component` group that a layer older than
  /// [_componentRetiredInMinor] may still carry.
  static const _componentRetired = {
    'caret',
    'spinner',
    'icon-button',
    'media',
    'text-skeleton',
    'progress-bar',
    'badge',
    'counter',
    'tag',
    'status-dot',
    'status-indicator',
    'badge-close-button',
    'shortcut',
    'shortcut-group',
    'large-shortcut',
    'avatar',
  };

  /// Whether [path] is a key that a layer may still carry though nothing
  /// reads it: a per-hue `on-color` group before [_retiredInMinor], a
  /// `component` size group before [_componentRetiredInMinor], or the
  /// disabled slider color in every minor; the check drops it without an
  /// error.
  bool _isRetiredKey(List<String> path) =>
      _isRetiredOnColor(path) ||
      _isRetiredComponentGroup(path) ||
      _isRetiredSliderColor(path);

  bool _isShadowLevel(List<String> path) =>
      path.length == 2 && path[0] == 'shadow';

  bool _isAssetSlot(List<String> path) =>
      path.length == 2 && path[0] == 'assets';

  /// [plain], the layers of the shadow level at [path], without the `inset`
  /// key of each layer; the key is `unknown_key` there, so stage 5 reads a
  /// plain layer and reports nothing twice. A value that is no list of maps
  /// passes on for stage 5 to report.
  Object? _withoutInset(YamlNode node, String path, Object? plain) {
    if (node is! YamlList || plain is! List<Object?>) return plain;
    for (final (index, item) in node.nodes.indexed) {
      final layer = plain[index];
      if (item is! YamlMap || layer is! Map<String, Object?>) continue;
      for (final keyNode in item.nodes.keys.cast<YamlNode>()) {
        if (keyNode.value != 'inset') continue;
        final layerPath = '$path.$index.inset';
        _errors.add(
          StratumThemeErrorCode.unknownKey,
          layerPath,
          'unknown key ${ThemeReader.show('inset')}',
          source: _source,
          at: positionOf(keyNode),
        );
        layer.remove('inset');
        _origins.remove(layerPath);
      }
    }
    return plain;
  }

  bool _isRetiredOnColor(List<String> path) =>
      minor < _retiredInMinor &&
      path.length == 4 &&
      path[0] == 'color' &&
      ThemeSchema.colorSets.containsKey(path[1]) &&
      (path[2] == 'text' || path[2] == 'icon') &&
      path[3] == 'on-color';

  bool _isRetiredSliderColor(List<String> path) =>
      path.length == 4 &&
      path[0] == 'color' &&
      ThemeSchema.colorSets.containsKey(path[1]) &&
      path[2] == 'misc' &&
      path[3] == 'slider-disabled';

  bool _isRetiredComponentGroup(List<String> path) =>
      minor < _componentRetiredInMinor &&
      path.length == 2 &&
      path[0] == 'component' &&
      _componentRetired.contains(path[1]);

  /// The keys of an `illustrations.files.<name>` pair or an `assets.<slot>`
  /// pair.
  static const _pairKeys = {'light', 'dark'};

  final ThemeSchema _schema;
  final ThemeErrors _errors;
  final int _source;
  final _origins = <String, ThemeOrigin>{};
  final int minor;

  ThemeTree run(YamlMap root) {
    _origins[''] = (source: _source, key: null, value: positionOf(root));
    final tree = _closedMap(root, const []);
    final copied = minor < _opacitySetsSinceMinor
        ? _spreadFlatOpacity(tree)
        : const <String>{};
    return ThemeTree(tree, _origins, copied: copied);
  }

  /// Moves the flat `opacity` keys of [tree] into its `light` and `dark`
  /// sets, each key with the origin of the key the author wrote. Returns the
  /// paths of the `dark` copies.
  Set<String> _spreadFlatOpacity(Map<String, Object?> tree) {
    final flat = tree['opacity'];
    if (flat is! Map<String, Object?> || flat.isEmpty) return const {};
    for (final MapEntry(:key, :value) in {..._origins}.entries) {
      if (!key.startsWith('opacity.')) continue;
      final rest = key.substring('opacity.'.length);
      _origins
        ..remove(key)
        ..['opacity.light.$rest'] = value
        ..['opacity.dark.$rest'] = value;
    }
    tree['opacity'] = {'light': copyTree(flat), 'dark': copyTree(flat)};
    return {for (final key in flat.keys) 'opacity.dark.$key'};
  }

  /// [path] as the package default holds it: the flat `opacity` keys of a
  /// layer below [_opacitySetsSinceMinor] sit in the `light` set, so a set
  /// name there is no key the package default holds.
  List<String> _schemaPath(List<String> path) =>
      minor < _opacitySetsSinceMinor &&
          path.isNotEmpty &&
          path.first == 'opacity'
      ? ['opacity', 'light', ...path.skip(1)]
      : path;

  /// The keys of [node] that the package default holds at [path]; reports
  /// every other key.
  Map<String, Object?> _closedMap(YamlMap node, List<String> path) {
    final allowed =
        _schema.keysAt(_schemaPath(path)) ?? const <String, Object?>{};
    final result = <String, Object?>{};
    for (final MapEntry(key: Object? keyNode, value: child)
        in node.nodes.entries) {
      final key = keyNode! as YamlNode;
      final name = '${key.value}';
      if (path.isEmpty && name == r'$schema') continue;
      final childPath = [...path, name];
      if (_isRetiredKey(childPath)) continue;
      if (!allowed.containsKey(name) ||
          minor < (_sinceMinor[childPath.join('.')] ?? 0)) {
        _errors.add(
          StratumThemeErrorCode.unknownKey,
          childPath.join('.'),
          'unknown key ${ThemeReader.show(name)}',
          source: _source,
          at: positionOf(key),
        );
        continue;
      }
      final value = _check(child, childPath, key);
      if (!identical(value, _refused)) result[name] = value;
    }
    return result;
  }

  /// The plain value of [node] at [path], or [_refused] when [path] needs a
  /// map and [node] is none.
  Object? _check(YamlNode node, List<String> path, YamlNode key) {
    final dotted = path.join('.');
    final open = _schema.isOpen(path);
    if (!open && _schema.isLeaf(_schemaPath(path))) {
      final value = plainOf(
        node,
        path: dotted,
        source: _source,
        origins: _origins,
        key: positionOf(key),
      );
      if (_isAssetSlot(path) && node is YamlMap) {
        return _checkSlotPair(node, value! as Map<String, Object?>, dotted);
      }
      return _isShadowLevel(path) && minor < _insetSinceMinor
          ? _withoutInset(node, dotted, value)
          : value;
    }
    if (node is! YamlMap) {
      final Object? value = node.value;
      _errors.add(
        value == null
            ? StratumThemeErrorCode.required
            : StratumThemeErrorCode.expectedMap,
        dotted,
        value == null
            ? 'required'
            : 'expected a map, got ${ThemeReader.show(value)}',
        source: _source,
        at: positionOf(node),
      );
      return _refused;
    }
    if (open) {
      final plain =
          plainOf(
                node,
                path: dotted,
                source: _source,
                origins: _origins,
                key: positionOf(key),
                refuse: refuseReservedChars(_errors, _source),
              )!
              as Map<String, Object?>;
      if (dotted == 'illustrations.files') _checkPairKeys(node, plain);
      return plain;
    }
    _origins[dotted] = (
      source: _source,
      key: positionOf(key),
      value: positionOf(node),
    );
    return _closedMap(node, path);
  }

  /// Reports each key of an illustration pair in [node] other than `light`
  /// and `dark`, and removes it from [plain], the node's plain files map.
  void _checkPairKeys(YamlMap node, Map<String, Object?> plain) {
    for (final MapEntry(key: Object? nameNode, value: file)
        in node.nodes.entries) {
      if (file is! YamlMap) continue;
      final name = '${(nameNode! as YamlNode).value}';
      final pair = plain[name];
      if (pair is! Map<String, Object?>) continue;
      for (final keyNode in file.nodes.keys.cast<YamlNode>()) {
        final key = '${keyNode.value}';
        if (_pairKeys.contains(key)) continue;
        final path = 'illustrations.files.$name.$key';
        _errors.add(
          StratumThemeErrorCode.unknownKey,
          path,
          'unknown key ${ThemeReader.show(key)}',
          source: _source,
          at: positionOf(keyNode),
        );
        pair.remove(key);
        _origins.remove(path);
      }
    }
  }

  /// [plain], the pair at the `assets.<slot>` [path], without each key other
  /// than `light` and `dark`, which is `unknown_key`; before
  /// [_slotPairSinceMinor] every key is, and the slot reads as empty. An
  /// empty map is `invalid_asset` at [path], so it never empties a lower
  /// layer's slot unreported.
  Object? _checkSlotPair(
    YamlMap node,
    Map<String, Object?> plain,
    String path,
  ) {
    final takesPair = minor >= _slotPairSinceMinor;
    if (node.isEmpty) {
      final expected = takesPair ? 'a path or a light and dark pair' : 'a path';
      _errors.add(
        StratumThemeErrorCode.invalidAsset,
        path,
        'expected $expected, got ${ThemeReader.show(plain)}',
        source: _source,
        at: positionOf(node),
      );
      return null;
    }
    for (final keyNode in node.nodes.keys.cast<YamlNode>()) {
      final key = '${keyNode.value}';
      if (takesPair && _pairKeys.contains(key)) continue;
      final keyPath = '$path.$key';
      _errors.add(
        StratumThemeErrorCode.unknownKey,
        keyPath,
        'unknown key ${ThemeReader.show(key)}',
        source: _source,
        at: positionOf(keyNode),
      );
      plain.remove(key);
      _origins.removeWhere(
        (origin, _) => origin == keyPath || origin.startsWith('$keyPath.'),
      );
    }
    return takesPair ? plain : null;
  }
}
