import 'package:flutter_stratum_ui/src/themes/config/animation_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/focus_names.dart';
import 'package:flutter_stratum_ui/src/themes/config/format_error.dart';
import 'package:flutter_stratum_ui/src/themes/config/illustration_file.dart';
import 'package:flutter_stratum_ui/src/themes/config/illustration_roles_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/check_keys.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/resolve_aliases.dart';
import 'package:flutter_stratum_ui/src/themes/config/plain_by_window_size.dart';
import 'package:flutter_stratum_ui/src/themes/config/plain_color.dart';
import 'package:flutter_stratum_ui/src/themes/config/plain_theme_config.dart';
import 'package:flutter_stratum_ui/src/themes/config/reader.dart';
import 'package:flutter_stratum_ui/src/themes/config/shadow_layer.dart';
import 'package:flutter_stratum_ui/src/themes/config/system_names.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_asset.dart';
import 'package:flutter_stratum_ui/src/themes/config/theme_source.dart';
import 'package:flutter_stratum_ui/src/themes/config/transition_names.dart';
import 'package:flutter_stratum_ui/src/themes/config/widget_size_names.dart';
import 'package:flutter_stratum_ui/src/themes/constant/widget_size.dart';
import 'package:flutter_stratum_ui/src/themes/content_transitions.dart';
import 'package:flutter_stratum_ui/src/themes/typography/dimension.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography_parser.dart';

/// The longest duration, in milliseconds, a theme may name: a minute. A
/// longer or unbounded value would overflow the conversion to microseconds
/// or leave a ticker repainting with no visible motion.
const double _maxDurationMilliseconds = 60000;

/// The range of a spring's stiffness, a theme file's `animation.spring`
/// value: 50 is Android's very-low and 10,000 its high stiffness. Outside it
/// a spring settles too slowly or overflows `SpringDescription`'s damping.
const num _minStiffness = 50;
const num _maxStiffness = 10000;

/// The range of a spring's mass.
const num _minMass = 0.1;
const num _maxMass = 10;

/// The range of a spring's damping ratio: under 0.2 it rings for tens of
/// seconds, over 2 its slow root crawls.
const num _minDampingRatio = 0.2;
const num _maxDampingRatio = 2;

/// The shortest non-zero duration of a component's looping motion, in
/// milliseconds: a faster sweep or cycle flickers instead of moving.
const double _minLoopMilliseconds = 300;

/// The smallest share of its sweep a component's scalar percent may cover: a
/// thinner band is not visible, yet the sweep still repaints every frame.
const double _minBandFraction = 0.1;

/// The largest share of its sweep a component's scalar percent may cover: the
/// whole sweep.
const double _maxBandFraction = 1;

/// Stage 5: reads the resolved tree into a
/// [PlainThemeConfig]. Every problem goes to [errors]; the result holds
/// the values that read, so the caller throws when [errors] is not empty.
PlainThemeConfig readThemeValues(
  ResolvedTheme theme,
  ThemeSchema schema,
  List<StratumThemeSource> sources,
  ThemeErrors errors, {
  required bool Function(String name) googleFontExists,
}) => _Read(theme, schema, sources, errors, googleFontExists).run();

final class _Read {
  new(
    this._theme,
    this._schema,
    this._sources,
    ThemeErrors errors,
    this._googleFontExists,
  ) : _reader = ThemeReader(errors, _theme.origins),
      _quiet = ThemeReader(
        ThemeErrors([for (final source in _sources) source.id]),
        _theme.origins,
      );

  final ResolvedTheme _theme;
  final ThemeSchema _schema;
  final List<StratumThemeSource> _sources;
  final bool Function(String name) _googleFontExists;

  /// Reports to the parse's errors.
  final ThemeReader _reader;

  /// Reports nowhere: for a value whose error belongs to another path
  /// (an inherited high-contrast leaf).
  final ThemeReader _quiet;

  /// The paths a fully transparent focus color was reported at, so an
  /// overlay that inherits it reports once.
  final _reportedClear = <String>{};

  PlainThemeConfig run() {
    final tree = _theme.tree;
    final component = _component(tree['component']);
    return PlainThemeConfig(
      name: _reader.string(tree['name'], 'name') ?? '',
      assets: _assets(tree['assets']),
      space: _tokens(tree['space'], 'space'),
      radius: _tokens(tree['radius'], 'radius'),
      layouts: _tokens(tree['layouts'], 'layouts'),
      palette: _palette(tree['palette']),
      color: PlainColorSets(
        light: _colorSet('light'),
        dark: _colorSet('dark'),
        highContrastLight: _colorSet('highContrastLight'),
        highContrastDark: _colorSet('highContrastDark'),
      ),
      typography: _typography(tree['typography']),
      animation: _animation(tree['animation']),
      opacity: _opacity(tree['opacity']),
      border: frozenMap(_effectNumbers(tree['border'], 'border')),
      shadow: frozenMap(_shadow(tree['shadow'])),
      blur: frozenMap(_effectNumbers(tree['blur'], 'blur')),
      system: _system(tree['system']),
      focus: _focus(tree['focus']),
      illustrationFiles: _illustrationFiles(tree['illustrations']),
      illustrationRoles: _illustrationRoles(tree['illustrations']),
      defaultWidgetSize: component.defaultSize,
      disabledGrayscale: component.disabledGrayscale,
      componentDurations: component.durations,
      componentFractions: component.fractions,
      extensions: _extensions(tree['extensions']),
    );
  }

  /// The reader for the value [value] at [path]: [_quiet] when the value's
  /// error belongs elsewhere. That holds for an inherited high-contrast
  /// leaf, and for an alias holder when any path its alias passed through
  /// rejects the value: the error then appears once, at that path.
  ThemeReader _readerFor(String path, Object? value) {
    if (_theme.inherited.contains(path)) return _quiet;
    final chain = _theme.chains[path];
    if (chain == null) return _reader;
    return chain.any((target) => !_fits(target, value)) ? _quiet : _reader;
  }

  /// Whether [value] passes the kind check of the token at [target].
  static bool _fits(String target, Object? value) {
    final path = target.split('.');
    return switch (path.first) {
      'transparent' => true,
      'palette' || 'color' => ThemeReader.parseColor(value) != null,
      'layouts' => _isTokenDimension(value, percent: true),
      'border' || 'blur' => _isEffectNumber(value),
      _ => _isTokenDimension(value, percent: false),
    };
  }

  /// Whether [value] reads as a `space`, `radius`, or `layouts` token: one
  /// dimension within the length bound, or a
  /// non-empty map of window sizes to such dimensions; a percent only when
  /// [percent] is set.
  static bool _isTokenDimension(Object? value, {required bool percent}) {
    bool fits(Object? entry) => switch (ThemeReader.parseLength(entry)) {
      null => false,
      PercentDimension() => percent,
      FixedDimension() => true,
    };
    if (value is! Map<String, Object?>) return fits(value);
    return value.isNotEmpty &&
        value.entries.every(
          (entry) => windowSizeNames.contains(entry.key) && fits(entry.value),
        );
  }

  String _folderOf(String path) {
    final folder = _sources[_theme.origins[path]?.source ?? 0].folder;
    return folder.endsWith('/')
        ? folder.substring(0, folder.length - 1)
        : folder;
  }

  Map<String, StratumThemeAssetSlot> _assets(Object? value) {
    final slots = _reader.map(value, 'assets', required: false);
    return frozenMap({
      for (final MapEntry(key: slot, value: named)
          in (slots ?? const <String, Object?>{}).entries)
        slot: ?_assetSlot('assets.$slot', named),
    });
  }

  /// The slot at [path]: null for a null or empty value, a single file for a
  /// path, a pair for a `light` and `dark` map; reports `invalid_asset` at
  /// [path] for any other value.
  StratumThemeAssetSlot? _assetSlot(String path, Object? value) {
    switch (value) {
      case null || '':
        return null;
      case final String relative:
        final asset = _assetFile(path, relative);
        return asset == null ? null : StratumThemeAssetSlot.single(asset);
      case final Map<String, Object?> pair:
        final light = _assetHalf(path, pair, 'light');
        final dark = _assetHalf(path, pair, 'dark');
        return light == null || dark == null
            ? null
            : StratumThemeAssetSlot.pair(light: light, dark: dark);
      default:
        return _wrongAssetValue(path, value, 'a path or a light and dark pair');
    }
  }

  /// The [half] (`light` or `dark`) of the pair at [path] as an asset;
  /// reports `required` at the half when [pair] lacks it.
  StratumThemeAsset? _assetHalf(
    String path,
    Map<String, Object?> pair,
    String half,
  ) {
    final halfPath = '$path.$half';
    switch (pair[half]) {
      case null:
        _reader.report(StratumThemeErrorCode.required, halfPath, 'required');
        return null;
      case final String relative:
        return _assetFile(halfPath, relative);
      case final other:
        return _wrongAssetValue(halfPath, other, 'a path');
    }
  }

  /// The asset [relative] at [path], of the kind its extension names, with
  /// the folder of the file that set it in front of its path; null, after
  /// reporting `invalid_asset`, when it breaks the path rule or its extension
  /// names no kind.
  StratumThemeAsset? _assetFile(String path, String relative) {
    if (!_isInsideFolder(path, relative)) return null;
    final file = relative.split('/').last;
    final dot = file.lastIndexOf('.');
    final kind = dot < 0
        ? null
        : StratumAssetKind.fromExtension(file.substring(dot + 1));
    if (kind == null) {
      _reader.report(
        StratumThemeErrorCode.invalidAsset,
        path,
        'expected one of png, jpg, jpeg, webp, svg, gif, json, lottie, '
        'got ${ThemeReader.show(relative)}',
      );
      return null;
    }
    return StratumThemeAsset(kind: kind, path: '${_folderOf(path)}/$relative');
  }

  /// Whether [relative] is a path inside the theme folder, with no leading
  /// `/` and no `..` segment; reports `invalid_asset` at [path] when it is
  /// not.
  bool _isInsideFolder(String path, String relative) {
    if (!relative.startsWith('/') && !relative.split('/').contains('..')) {
      return true;
    }
    _reader.report(
      StratumThemeErrorCode.invalidAsset,
      path,
      'expected a path inside the theme folder, got '
      '${ThemeReader.show(relative)}',
    );
    return false;
  }

  /// The `illustrations.files` group: each name to a path or a light and
  /// dark pair. The `illustrations.roles` group is read by
  /// [_illustrationRoles].
  Map<String, StratumIllustrationFile> _illustrationFiles(Object? value) {
    final group = _reader.map(value, 'illustrations', required: false);
    final files = _reader.map(
      group?['files'],
      'illustrations.files',
      required: false,
    );
    return frozenMap({
      for (final MapEntry(key: name, value: file)
          in (files ?? const <String, Object?>{}).entries)
        name: ?_illustrationFile('illustrations.files.$name', file),
    });
  }

  StratumIllustrationFile? _illustrationFile(String path, Object? value) {
    switch (value) {
      case String():
        final file = _illustrationPath(path, value);
        return file == null ? null : StratumIllustrationFile.single(file);
      case Map<String, Object?>():
        final light = _illustrationPair(path, value, 'light');
        final dark = _illustrationPair(path, value, 'dark');
        return light == null || dark == null
            ? null
            : StratumIllustrationFile.pair(light: light, dark: dark);
      default:
        return _wrongAssetValue(path, value, 'a path or a light and dark pair');
    }
  }

  /// Reports `invalid_asset` at [path] for a [value] that is not [expected];
  /// always null.
  T? _wrongAssetValue<T extends Object>(
    String path,
    Object? value,
    String expected,
  ) {
    _reader.report(
      StratumThemeErrorCode.invalidAsset,
      path,
      'expected $expected, got ${ThemeReader.show(value)}',
    );
    return null;
  }

  /// The [half] (`light` or `dark`) of the pair at [path] as an asset key;
  /// reports `required` at the half when [pair] lacks it.
  String? _illustrationPair(
    String path,
    Map<String, Object?> pair,
    String half,
  ) {
    final halfPath = '$path.$half';
    switch (pair[half]) {
      case null:
        _reader.report(StratumThemeErrorCode.required, halfPath, 'required');
        return null;
      case final String relative:
        return _illustrationPath(halfPath, relative);
      case final other:
        return _wrongAssetValue(halfPath, other, 'a path');
    }
  }

  /// [relative] at [path] as an asset key, the folder of the file that set
  /// it, a single `/`, then [relative]; null, after reporting
  /// `invalid_asset`, when it breaks the path rule or does not end in
  /// `.svg`, in any case.
  String? _illustrationPath(String path, String relative) {
    if (!_isInsideFolder(path, relative)) return null;
    if (!relative.toLowerCase().endsWith('.svg')) {
      _reader.report(
        StratumThemeErrorCode.invalidAsset,
        path,
        'expected a path ending in .svg, got ${ThemeReader.show(relative)}',
      );
      return null;
    }
    return '${_folderOf(path)}/$relative';
  }

  /// The role colors a theme without the `illustrations` group reads: only a
  /// base that omits the group lacks a role, since the package default holds
  /// all three, and no widget paints from a theme that omits the group.
  static const _noRole = StratumFixedLayerColor(0);

  /// The `illustrations.roles` group: each of `ink`, `accent`, and `fill`
  /// read as a shadow layer color is.
  StratumIllustrationRolesConfig _illustrationRoles(Object? value) {
    final group = _reader.map(value, 'illustrations', required: false);
    final roles = _reader.map(
      group?['roles'],
      'illustrations.roles',
      required: false,
    );
    StratumLayerColor role(String name) =>
        roles == null || !roles.containsKey(name)
        ? _noRole
        : _layerColor('illustrations.roles.$name', roles[name]) ?? _noRole;
    return StratumIllustrationRolesConfig(
      ink: role('ink'),
      accent: role('accent'),
      fill: role('fill'),
    );
  }

  /// The `component` group: the default widget size, the disabled grayscale
  /// flag, and the scalar timing values. A theme without the group reads
  /// `medium` on every window size, no gray, and no timing; the package
  /// default always holds it. A `default-size` that failed reads `medium`
  /// too, since its error already stops the parse.
  _ComponentValues _component(Object? value) {
    final group = value is Map<String, Object?>
        ? value
        : const <String, Object?>{};
    final scalars = <String, Object?>{
      for (final MapEntry(key: component, value: props) in group.entries)
        if (component != 'default-size' && props is Map<String, Object?>)
          for (final MapEntry(key: property, value: scalar) in props.entries)
            if (_schema.isLeaf(['component', component, property]))
              '$component.$property': scalar,
    };
    // The package default's value says what a scalar is: a number is
    // milliseconds, a percent string is a fraction.
    bool isPercentScalar(String path) =>
        _schema.baseLeafAt(['component', ...path.split('.')]) is String;
    return _ComponentValues(
      defaultSize:
          (group.containsKey('default-size')
              ? _defaultSize(group['default-size'])
              : null) ??
          const PlainByWindowSize<WidgetSize>.all(WidgetSize.medium),
      disabledGrayscale: _disabledGrayscale(group),
      durations: frozenMap({
        for (final MapEntry(key: path, :value) in scalars.entries)
          if (!isPercentScalar(path))
            path: ?_componentDuration('component.$path', value),
      }),
      fractions: frozenMap({
        for (final MapEntry(key: path, :value) in scalars.entries)
          if (isPercentScalar(path))
            path: ?_componentFraction('component.$path', value),
      }),
    );
  }

  /// The scalar at [path] as milliseconds: 0, or a value from
  /// [_minLoopMilliseconds] to [_maxDurationMilliseconds]; reported as
  /// `expected_duration` otherwise.
  Duration? _componentDuration(String path, Object? value) =>
      _milliseconds(value, path, floor: _minLoopMilliseconds);

  /// The percent string at [path] as a fraction from 0.1 to 1.0;
  /// reported as `expected_percent` otherwise.
  double? _componentFraction(String path, Object? value) {
    final match = value is String ? _percent.firstMatch(value) : null;
    final fraction = match == null ? null : double.parse(match[1]!) / 100;
    if (fraction != null &&
        fraction >= _minBandFraction &&
        fraction <= _maxBandFraction) {
      return fraction;
    }
    _reader.report(
      StratumThemeErrorCode.expectedPercent,
      path,
      'expected "N%" from 10% to 100%, got ${ThemeReader.show(value)}',
    );
    return null;
  }

  /// [value] as a [Duration] when it is a finite number of milliseconds of 0
  /// or more that is 0 or lies from [floor] to [_maxDurationMilliseconds];
  /// else reports `expected_duration` at [path] and returns null. The bounds
  /// are checked before the conversion, so no value overflows it.
  Duration? _milliseconds(Object? value, String path, {double floor = 0}) {
    if (value is num && value.isFinite && value >= 0) {
      if (value == 0 || (value >= floor && value <= _maxDurationMilliseconds)) {
        return Duration(microseconds: (value * 1000).round());
      }
      _reader.report(
        StratumThemeErrorCode.expectedDuration,
        path,
        'expected 0 or a number of milliseconds from '
        '${floor > 0 ? floor : 0} to $_maxDurationMilliseconds, got '
        '${ThemeReader.show(value)}',
      );
      return null;
    }
    _reader.report(
      StratumThemeErrorCode.expectedDuration,
      path,
      'expected a number of milliseconds of 0 or more, got '
      '${ThemeReader.show(value)}',
    );
    return null;
  }

  /// The `component.disabled-grayscale` flag; false when [group] lacks the
  /// key, or when its value is no boolean, a null included, which reports
  /// `expected_boolean`.
  bool _disabledGrayscale(Map<String, Object?> group) {
    const key = 'disabled-grayscale';
    if (!group.containsKey(key)) return false;
    final value = group[key];
    if (value is bool) return value;
    _reader.report(
      StratumThemeErrorCode.expectedBoolean,
      'component.$key',
      'expected true or false, got ${ThemeReader.show(value)}',
    );
    return false;
  }

  PlainByWindowSize<WidgetSize>? _defaultSize(Object? value) {
    const path = 'component.default-size';
    if (value is! Map<String, Object?>) {
      final size = _widgetSize(value, path);
      return size == null ? null : PlainByWindowSize<WidgetSize>.all(size);
    }
    if (value.isEmpty) {
      _reader.report(StratumThemeErrorCode.required, path, 'required');
      return null;
    }
    final entries = <String, WidgetSize>{};
    for (final MapEntry(key: name, value: entry) in value.entries) {
      final entryPath = '$path.$name';
      if (!windowSizeNames.contains(name)) {
        _reader.report(
          StratumThemeErrorCode.unknownKey,
          entryPath,
          'unknown window size ${ThemeReader.show(name)}',
          atKey: true,
        );
        continue;
      }
      if (_widgetSize(entry, entryPath) case final size?) entries[name] = size;
    }
    return entries.isEmpty
        ? null
        : PlainByWindowSize<WidgetSize>(Map.unmodifiable(entries));
  }

  /// [value] as a [WidgetSize] by its yaml name; reports `required` for null
  /// and `expected_widget_size` for anything else.
  WidgetSize? _widgetSize(Object? value, String path) {
    if (value == null) {
      _reader.report(StratumThemeErrorCode.required, path, 'required');
      return null;
    }
    final size = value is String ? widgetSizeOfName(value) : null;
    if (size == null) {
      _reader.report(
        StratumThemeErrorCode.expectedWidgetSize,
        path,
        'expected one of ${widgetSizeNames.join(', ')}, got '
        '${ThemeReader.show(value)}',
      );
    }
    return size;
  }

  /// `PlainThemeConfig` holds this once, un-wrapped by `frozenMap`:
  /// `convertThemeConfig` rebuilds it into a `StratumByWindowSize` map for
  /// the freezed model, so this copy carries no identity contract of its
  /// own.
  Map<String, PlainByWindowSize<StratumDimension>> _tokens(
    Object? value,
    String group,
  ) {
    final tokens = value is Map<String, Object?>
        ? value
        : const <String, Object?>{};
    return Map.unmodifiable({
      for (final MapEntry(key: name, value: token) in tokens.entries)
        if (!_theme.failed.contains('$group.$name'))
          name: ?_byWindowSize(
            '$group.$name',
            token,
            percent: group == 'layouts',
          ),
    });
  }

  PlainByWindowSize<StratumDimension>? _byWindowSize(
    String path,
    Object? value, {
    required bool percent,
  }) {
    final reader = _readerFor(path, value);
    if (value is! Map<String, Object?>) {
      final dimension = _dimension(reader, value, path, percent: percent);
      return dimension == null
          ? null
          : PlainByWindowSize<StratumDimension>.all(dimension);
    }
    if (value.isEmpty) {
      reader.report(StratumThemeErrorCode.required, path, 'required');
      return null;
    }
    final entries = <String, StratumDimension>{};
    for (final MapEntry(key: name, value: entry) in value.entries) {
      final entryPath = '$path.$name';
      if (!windowSizeNames.contains(name)) {
        reader.report(
          StratumThemeErrorCode.unknownKey,
          entryPath,
          'unknown window size ${ThemeReader.show(name)}',
          atKey: true,
        );
        continue;
      }
      if (_theme.failed.contains(entryPath)) continue;
      // A map at an entry is always wrong, whatever
      // state the chain's target copy is in: `_fits` cannot judge it.
      final entryReader = identical(reader, _quiet)
          ? _quiet
          : entry is Map<String, Object?>
          ? _reader
          : _readerFor(entryPath, entry);
      final dimension = _dimension(
        entryReader,
        entry,
        entryPath,
        percent: percent,
      );
      if (dimension != null) entries[name] = dimension;
    }
    return entries.isEmpty
        ? null
        : PlainByWindowSize<StratumDimension>(Map.unmodifiable(entries));
  }

  /// [reader]'s required dimension of [value] at [path]. Without [percent]
  /// (`space` and `radius`), a percent is reported as `expected_dimension`
  /// and dropped; `ThemeReader.dimension` holds every
  /// value to the length bound.
  StratumDimension? _dimension(
    ThemeReader reader,
    Object? value,
    String path, {
    required bool percent,
  }) => reader.dimension(value, path, percent: percent, required: true);

  /// Like [_tokens], held un-wrapped by `frozenMap` here: `convertThemeConfig`
  /// rebuilds this into `Color` values for the freezed model.
  Map<String, PlainColor> _palette(Object? value) {
    final ramps = value is Map<String, Object?>
        ? value
        : const <String, Object?>{};
    final palette = <String, PlainColor>{};
    for (final MapEntry(key: ramp, value: shades) in ramps.entries) {
      if (ramp != 'app') {
        _shades(['palette', ramp], shades, palette);
        continue;
      }
      final appRamps = shades is Map<String, Object?>
          ? shades
          : const <String, Object?>{};
      for (final MapEntry(key: name, value: appShades) in appRamps.entries) {
        _shades(['palette', 'app', name], appShades, palette);
      }
    }
    return Map.unmodifiable(palette);
  }

  void _shades(List<String> ramp, Object? value, Map<String, PlainColor> out) {
    final shades = _reader.map(value, ramp.join('.'));
    if (shades == null) return;
    for (final MapEntry(key: shade, value: color) in shades.entries) {
      _color([...ramp, shade], color, out, skip: 1);
    }
  }

  /// The colors of the set [name], walked along the package default's
  /// shape of that set, then its `app` names. `convertThemeConfig` rebuilds
  /// this into `Color` values for the freezed model, so, like [_tokens] and
  /// [_palette], this copy holds no identity contract of its own.
  Map<String, PlainColor> _colorSet(String name) {
    final colors = <String, PlainColor>{};
    final color = _theme.tree['color'];
    final values = color is Map<String, Object?> ? color[name] : null;
    _walkSet(_schema.keysAt(['color', name]) ?? const {}, values, [
      'color',
      name,
    ], colors);
    return Map.unmodifiable(colors);
  }

  void _walkSet(
    Map<String, Object?> shape,
    Object? values,
    List<String> path,
    Map<String, PlainColor> out,
  ) {
    final node = values is Map<String, Object?>
        ? values
        : const <String, Object?>{};
    for (final MapEntry(:key, value: shapeValue) in shape.entries) {
      final childPath = [...path, key];
      if (_schema.isOpen(childPath)) {
        final app = node[key];
        if (app is! Map<String, Object?>) continue;
        for (final MapEntry(key: name, :value) in app.entries) {
          _color([...childPath, name], value, out, skip: 2);
        }
      } else if (_schema.isLeaf(childPath)) {
        _color(childPath, node[key], out, skip: 2);
      } else if (shapeValue is Map<String, Object?>) {
        _walkSet(shapeValue, node[key], childPath, out);
      }
    }
  }

  /// Reads the color at [path] into [out], keyed by [path] without its
  /// first [skip] segments.
  void _color(
    List<String> path,
    Object? value,
    Map<String, PlainColor> out, {
    required int skip,
  }) {
    final dotted = path.join('.');
    if (_theme.failed.contains(dotted)) return;
    final color = _readerFor(
      dotted,
      value,
    ).color(value, dotted, alias: _theme.aliases[dotted]);
    if (color != null) out[path.skip(skip).join('.')] = color;
  }

  static final _percent = RegExp(r'^(\d+(?:\.\d+)?)%$');

  /// The level a merged tree without `animation.duration.transition` reads.
  static const _defaultTransitionLevel = 'verySlow';

  /// The `animation` group. Its levels are the
  /// package default's, read from the schema; its values are never
  /// alias-resolved.
  StratumAnimationConfig _animation(Object? value) {
    final node = _reader.map(value, 'animation');
    final duration = node == null
        ? null
        : _reader.map(node['duration'], 'animation.duration');
    final curve = node == null
        ? null
        : _reader.map(node['curve'], 'animation.curve');
    final spring = node == null
        ? null
        : _reader.map(node['spring'], 'animation.spring');
    final transition = node == null
        ? null
        : _reader.map(node['transition'], 'animation.transition');
    final levels = [
      for (final key
          in _schema.keysAt(const ['animation', 'duration'])?.keys ??
              const <String>[])
        if (key != 'default' && key != 'transition') key,
    ];
    final durations = _durations(duration, levels);
    return StratumAnimationConfig(
      durations: frozenMap(durations),
      defaultLevel: _defaultLevel(duration, levels),
      transitionLevel: _transitionLevel(duration, levels),
      reverseRatio: node == null
          ? 0
          : _reverseRatio(node['reverseDuration'], durations),
      curves: frozenMap(_curves(curve)),
      springs: frozenMap(_springs(spring)),
      transitions: frozenMap(_transitions(transition)),
      presence: _contentTransition(
        node,
        'presence',
        ShowTransition.values,
        ShowTransition.sizeAndFade,
        'show transitions, such as fade or sizeAndFade',
      ),
      swap: _contentTransition(
        node,
        'swap',
        SwapTransition.values,
        SwapTransition.crossFade,
        'swap transitions, such as crossFade or fadeThrough',
      ),
    );
  }

  /// `animation.<key>` as a name of [values], reported as
  /// `expected_transition` otherwise. A key the
  /// merged tree lacks reads [fallback], the config's `@Default` name.
  String _contentTransition(
    Map<String, Object?>? node,
    String key,
    List<Enum> values,
    Enum fallback,
    String expected,
  ) {
    final value = node?[key];
    if (value == null) return fallback.name;
    if (value is String && values.any((entry) => entry.name == value)) {
      return value;
    }
    _reader.report(
      StratumThemeErrorCode.expectedTransition,
      'animation.$key',
      'expected one of the $expected, got ${ThemeReader.show(value)}',
    );
    return fallback.name;
  }

  Map<String, Duration> _durations(
    Map<String, Object?>? node,
    List<String> levels,
  ) {
    final durations = <String, Duration>{};
    if (node == null) return durations;
    for (final level in levels) {
      final duration = _milliseconds(node[level], 'animation.duration.$level');
      if (duration != null) durations[level] = duration;
    }
    return durations;
  }

  /// `duration.default` when it names a level; a level whose own value
  /// failed reports nothing more here (schema v1's no-repeat rule).
  String _defaultLevel(Map<String, Object?>? node, List<String> levels) {
    final value = node?['default'];
    if (value is String && levels.contains(value)) return value;
    if (node != null) {
      _reader.report(
        StratumThemeErrorCode.expectedDuration,
        'animation.duration.default',
        'expected one of ${levels.join(', ')}, got ${ThemeReader.show(value)}',
      );
    }
    return levels.isEmpty ? '' : levels.first;
  }

  /// `duration.transition` when it names a level; a key that is written but
  /// names none is reported, and a merged tree without the key reads
  /// `verySlow`.
  String _transitionLevel(Map<String, Object?>? node, List<String> levels) {
    final value = node?['transition'];
    if (value is String && levels.contains(value)) return value;
    if (node != null && node.containsKey('transition')) {
      _reader.report(
        StratumThemeErrorCode.expectedDuration,
        'animation.duration.transition',
        'expected one of ${levels.join(', ')}, got ${ThemeReader.show(value)}',
      );
    }
    return _defaultTransitionLevel;
  }

  /// `animation.reverseDuration` as a ratio: a finite percent of 0% or more
  /// that keeps the longest of [durations] within [_maxDurationMilliseconds]
  /// when reversed; reported as `expected_duration` otherwise.
  double _reverseRatio(Object? value, Map<String, Duration> durations) {
    final match = value is String ? _percent.firstMatch(value) : null;
    final ratio = match == null ? null : double.parse(match[1]!) / 100;
    if (ratio == null || !ratio.isFinite) {
      _reader.report(
        StratumThemeErrorCode.expectedDuration,
        'animation.reverseDuration',
        'expected "N%" of 0% or more, got ${ThemeReader.show(value)}',
      );
      return 0;
    }
    final longest = durations.values.fold<Duration>(
      Duration.zero,
      (longest, duration) => duration > longest ? duration : longest,
    );
    if (longest.inMicroseconds / 1000 * ratio > _maxDurationMilliseconds) {
      _reader.report(
        StratumThemeErrorCode.expectedDuration,
        'animation.reverseDuration',
        'expected "N%" that keeps every level within '
            '$_maxDurationMilliseconds ms reversed, got '
            '${ThemeReader.show(value)}',
      );
      return 0;
    }
    return ratio;
  }

  Map<String, StratumCurve> _curves(Map<String, Object?>? node) {
    final curves = <String, StratumCurve>{};
    for (final MapEntry(:key, :value)
        in (node ?? const <String, Object?>{}).entries) {
      final curve = value is String ? StratumCurve.tryParse(value) : null;
      if (curve != null) {
        curves[key] = curve;
        continue;
      }
      final shown = ThemeReader.show(value);
      _reader.report(
        StratumThemeErrorCode.expectedCurve,
        'animation.curve.$key',
        value is String && StratumCubicCurve.pattern.hasMatch(value)
            ? _cubicMessage(value, shown)
            : 'expected a Curves name or "cubic(a, b, c, d)", got $shown',
      );
    }
    return curves;
  }

  /// Why [value], a `cubic(a, b, c, d)` form, is refused.
  static String _cubicMessage(String value, String shown) {
    final match = StratumCubicCurve.pattern.firstMatch(value)!;
    final [a, b, c, d] = [
      for (var group = 1; group <= 4; group++) double.parse(match[group]!),
    ];
    final reason = StratumCubicCurve.refusalOf(a, b, c, d);
    return '$reason, got $shown';
  }

  /// `animation.spring`: each spring the merged tree holds, the package
  /// default's three, with a stiffness, damping ratio, and mass in range. A
  /// spring with an invalid value is reported and left out.
  Map<String, StratumSpringConfig> _springs(Map<String, Object?>? node) {
    final springs = <String, StratumSpringConfig>{};
    for (final MapEntry(:key, :value)
        in (node ?? const <String, Object?>{}).entries) {
      final path = 'animation.spring.$key';
      final fields = _reader.map(value, path);
      if (fields == null) continue;
      final stiffness = _springValue(
        fields['stiffness'],
        '$path.stiffness',
        _minStiffness,
        _maxStiffness,
      );
      final dampingRatio = _springValue(
        fields['dampingRatio'],
        '$path.dampingRatio',
        _minDampingRatio,
        _maxDampingRatio,
      );
      final mass = _springValue(
        fields['mass'],
        '$path.mass',
        _minMass,
        _maxMass,
      );
      if (stiffness == null || dampingRatio == null || mass == null) continue;
      springs[key] = StratumSpringConfig(
        stiffness: stiffness,
        dampingRatio: dampingRatio,
        mass: mass,
      );
    }
    return springs;
  }

  /// [value] as a finite number from [min] to [max], checked before the
  /// spring is built; reported as `expected_spring` otherwise.
  double? _springValue(Object? value, String path, num min, num max) {
    if (value is num && value.isFinite && value >= min && value <= max) {
      return value.toDouble();
    }
    if (value == null) {
      _reader.report(StratumThemeErrorCode.required, path, 'required');
      return null;
    }
    _reader.report(
      StratumThemeErrorCode.expectedSpring,
      path,
      'expected a number from $min to $max, got ${ThemeReader.show(value)}',
    );
    return null;
  }

  /// `animation.transition`: each window size the
  /// merged tree holds, the package default's five, naming one of
  /// [transitionTypeNames].
  Map<String, String> _transitions(Map<String, Object?>? node) {
    final transitions = <String, String>{};
    for (final MapEntry(:key, :value)
        in (node ?? const <String, Object?>{}).entries) {
      if (value is String && transitionTypeNames.contains(value)) {
        transitions[key] = value;
        continue;
      }
      _reader.report(
        StratumThemeErrorCode.expectedTransition,
        'animation.transition.$key',
        'expected one of the 19 page transition types, such as platform or '
            'fade, got ${ThemeReader.show(value)}',
      );
    }
    return transitions;
  }

  /// The `opacity` group: each of the four sets, which stage 3 made full.
  Map<String, Map<String, double>> _opacity(Object? value) {
    final node = _reader.map(value, 'opacity');
    if (node == null) return const {};
    return frozenMap({
      for (final name in ThemeSchema.colorSets.keys)
        name: _opacitySet(node[name], name),
    });
  }

  /// The sources whose `opacity` keys are flat, so the author wrote no set
  /// path.
  late final Set<int> _flatOpacitySources = {
    for (final (index, source) in _sources.indexed)
      if (writesFlatOpacity(source.yaml)) index,
  };

  /// Reports an `opacity` error of the leaf at [path] through [reader]. A
  /// leaf from a file older than the sets reports at the flat key the author
  /// wrote, `opacity.<key>`, and at the position of that key's value.
  void _reportOpacity(
    ThemeReader reader,
    StratumThemeErrorCode code,
    String path,
    String key,
    String message,
  ) {
    final origin = _theme.origins[path];
    if (origin == null || !_flatOpacitySources.contains(origin.source)) {
      reader.report(code, path, message);
      return;
    }
    if (identical(reader, _reader)) {
      _reader.errors.add(
        code,
        'opacity.$key',
        message,
        source: origin.source,
        at: origin.value,
      );
    }
  }

  /// The least `media-plate`: a fainter fill leaves what lies on a picture
  /// too hard to read.
  static const double _minMediaPlate = 0.54;

  /// The `opacity` set [name]: each key the merged set holds as a number up
  /// to 1, the most Flutter's `Opacity` asserts, from 0 for `disabled` and
  /// `scrim` and from [_minMediaPlate] for `media-plate`.
  Map<String, double> _opacitySet(Object? value, String name) {
    final opacity = <String, double>{};
    final node = value is Map<String, Object?>
        ? value
        : const <String, Object?>{};
    for (final MapEntry(:key, value: entry) in node.entries) {
      final path = 'opacity.$name.$key';
      final reader = _readerFor(path, entry);
      final min = key == 'media-plate' ? _minMediaPlate : 0;
      if (entry is num && entry >= min && entry <= 1) {
        opacity[key] = entry.toDouble();
        continue;
      }
      if (entry == null) {
        _reportOpacity(
          reader,
          StratumThemeErrorCode.required,
          path,
          key,
          'required',
        );
        continue;
      }
      _reportOpacity(
        reader,
        StratumThemeErrorCode.expectedOpacity,
        path,
        key,
        'expected a number from $min to 1, got ${ThemeReader.show(entry)}',
      );
    }
    return frozenMap(opacity);
  }

  static const _layerKeys = {'x', 'y', 'blur', 'spread', 'color'};

  /// The key a layer may add to [_layerKeys].
  static const _optionalLayerKeys = {'inset'};

  /// The `shadow` level of text shadows, whose layers paint outside the
  /// text and so take no `inset: true`.
  static const _textLevel = 'text';

  /// The most layers one `shadow` level holds. Each layer is one more blurred
  /// draw for every box that paints the level, so the cap bounds the paint
  /// cost a theme file the app did not write can ask for.
  static const _maxShadowLayers = 8;

  /// The `border` or `blur` group [group]: each key the merged tree holds,
  /// a number from 0 to the length bound; an alias resolved in stage 4
  /// reads its target's value, and one that failed there reports nothing
  /// here.
  Map<String, double> _effectNumbers(Object? value, String group) {
    final numbers = <String, double>{};
    final node = _reader.map(value, group);
    for (final MapEntry(:key, value: entry)
        in (node ?? const <String, Object?>{}).entries) {
      final path = '$group.$key';
      if (_theme.failed.contains(path)) continue;
      final number = _atLeastZero(_readerFor(path, entry), path, entry);
      if (number != null) numbers[key] = number;
    }
    return numbers;
  }

  /// The `shadow` group: each level the merged tree holds, its layers in file
  /// order; `[]` is no shadow. A level of more than [_maxShadowLayers]
  /// reports `expected_shadow` once and stage 5 reads none of its layers;
  /// stage 4 still checks each layer's own color alias, so a bad alias in
  /// an over-cap level reports there regardless.
  Map<String, List<StratumShadowLayer>> _shadow(Object? value) {
    final shadow = <String, List<StratumShadowLayer>>{};
    final node = _reader.map(value, 'shadow');
    for (final MapEntry(key: level, value: entry)
        in (node ?? const <String, Object?>{}).entries) {
      final path = 'shadow.$level';
      if (entry == null) {
        _reader.report(StratumThemeErrorCode.required, path, 'required');
        continue;
      }
      if (entry is! List<Object?>) {
        _reader.report(
          StratumThemeErrorCode.expectedShadow,
          path,
          'expected a list of shadow layers, got ${ThemeReader.show(entry)}',
        );
        continue;
      }
      if (entry.length > _maxShadowLayers) {
        _reader.report(
          StratumThemeErrorCode.expectedShadow,
          path,
          'expected at most $_maxShadowLayers shadow layers, got '
          '${entry.length}',
        );
        continue;
      }
      shadow[level] = List<StratumShadowLayer>.unmodifiable([
        for (final (index, item) in entry.indexed)
          ?_shadowLayer('$path.$index', item, takesInset: level != _textLevel),
      ]);
    }
    return shadow;
  }

  /// The layer at [path]: a map of exactly [_layerKeys] plus an optional
  /// boolean `inset`, else `expected_shadow` and no check of its values; an
  /// `inset: true` where [takesInset] is false is `expected_shadow` too. Null
  /// when any part fails.
  StratumShadowLayer? _shadowLayer(
    String path,
    Object? value, {
    required bool takesInset,
  }) {
    if (value is! Map<String, Object?>) {
      _reader.report(
        StratumThemeErrorCode.expectedShadow,
        path,
        'expected a map of x, y, blur, spread, and color, got '
        '${ThemeReader.show(value)}',
      );
      return null;
    }
    if (!_layerKeys.every(value.containsKey) ||
        !value.keys.every(
          (key) => _layerKeys.contains(key) || _optionalLayerKeys.contains(key),
        )) {
      final keys = value.keys.map(ThemeReader.show).join(', ');
      _reader.report(
        StratumThemeErrorCode.expectedShadow,
        path,
        'expected the keys x, y, blur, spread, and color, got '
        '${keys.isEmpty ? 'none' : keys}',
      );
      return null;
    }
    final inset = value.containsKey('inset') ? value['inset'] : false;
    if (inset is! bool) {
      _reader.report(
        StratumThemeErrorCode.expectedShadow,
        path,
        'expected inset to be true or false, got ${ThemeReader.show(inset)}',
      );
      return null;
    }
    if (inset && !takesInset) {
      _reader.report(
        StratumThemeErrorCode.expectedShadow,
        path,
        'a text shadow takes no inset',
      );
      return null;
    }
    final x = _signedLength('$path.x', value['x']);
    final y = _signedLength('$path.y', value['y']);
    final blur = _atLeastZero(_reader, '$path.blur', value['blur']);
    final spread = _signedLength('$path.spread', value['spread']);
    final color = _layerColor('$path.color', value['color']);
    if (x == null ||
        y == null ||
        blur == null ||
        spread == null ||
        color == null) {
      return null;
    }
    return StratumShadowLayer(
      x: x,
      y: y,
      blur: blur,
      spread: spread,
      color: color,
      inset: inset,
    );
  }

  /// A layer's `x`, `y`, or `spread` at [path]: a theme length, which may be
  /// negative; `required` for an empty value, else `expected_dimension`.
  double? _signedLength(String path, Object? value) {
    if (value is num && ThemeReader.isLength(value)) return value.toDouble();
    if (value == null) {
      _reader.report(StratumThemeErrorCode.required, path, 'required');
      return null;
    }
    const max = ThemeReader.maxLength;
    _reader.report(
      StratumThemeErrorCode.expectedDimension,
      path,
      'expected a number from -$max to $max, got ${ThemeReader.show(value)}',
    );
    return null;
  }

  /// [value] at [path] as a number from 0 to the length bound, reported
  /// through [reader]: `required` for an empty value, else
  /// `expected_dimension`.
  static double? _atLeastZero(ThemeReader reader, String path, Object? value) {
    if (value is num && _isEffectNumber(value)) return value.toDouble();
    if (value == null) {
      reader.report(StratumThemeErrorCode.required, path, 'required');
      return null;
    }
    reader.report(
      StratumThemeErrorCode.expectedDimension,
      path,
      'expected a number from 0 to ${ThemeReader.maxLength}, got '
      '${ThemeReader.show(value)}',
    );
    return null;
  }

  /// Whether [value] is a `border` width or a blur radius: a theme length
  /// of 0 or more.
  static bool _isEffectNumber(Object? value) =>
      value is num && ThemeReader.isLength(value) && value >= 0;

  /// The color of the layer at [path]:
  /// `"{color.<group>.<name>}"`, which stage 4 checked in every color set,
  /// stays a reference to that path inside the set; any other value reads as
  /// a color, a palette or transparent alias holding its stage-4 target's
  /// value. A path whose alias failed in stage 4 reports
  /// nothing more.
  StratumLayerColor? _layerColor(String path, Object? value) {
    if (_theme.failed.contains(path)) return null;
    const prefix = '{color.';
    if (value is String && isAlias(value) && value.startsWith(prefix)) {
      return StratumSetLayerColor(
        value.substring(prefix.length, value.length - 1),
      );
    }
    final color = _readerFor(
      path,
      value,
    ).color(value, path, alias: _theme.aliases[path]);
    return color == null ? null : StratumFixedLayerColor(color.argb);
  }

  /// The `system` group: each of the four sets, which stage 3 made full.
  Map<String, Map<String, Object>> _system(Object? value) {
    final node = _reader.map(value, 'system');
    if (node == null) return const {};
    return frozenMap({
      for (final name in ThemeSchema.colorSets.keys)
        name: _systemSet(node[name], name),
    });
  }

  /// The `system` set [name]: each key of its base set in the package
  /// default, read by its kind. `statusBarIcons` and `navigationBarIcons`
  /// name one of [systemBarIconNames], `statusBarContrast` and
  /// `navigationBarContrast` are booleans, and every other key is a color
  /// or an alias that stage 4 resolved to one.
  Map<String, Object> _systemSet(Object? value, String name) {
    final values = <String, Object>{};
    final node = value is Map<String, Object?>
        ? value
        : const <String, Object?>{};
    for (final key in (_schema.keysAt(['system', name]) ?? const {}).keys) {
      final path = 'system.$name.$key';
      if (_theme.failed.contains(path)) continue;
      final entry = node[key];
      final reader = _readerFor(path, entry);
      final read = switch (key) {
        'statusBarIcons' ||
        'navigationBarIcons' => _barIcons(reader, path, entry),
        'statusBarContrast' ||
        'navigationBarContrast' => _flag(reader, path, entry),
        _ => reader.color(entry, path, alias: _theme.aliases[path]),
      };
      if (read != null) values[key] = read;
    }
    return frozenMap(values);
  }

  /// [value] as one of [systemBarIconNames].
  static String? _barIcons(ThemeReader reader, String path, Object? value) {
    if (value is String && systemBarIconNames.contains(value)) return value;
    if (value == null) {
      reader.report(StratumThemeErrorCode.required, path, 'required');
      return null;
    }
    reader.report(
      StratumThemeErrorCode.expectedBarIcons,
      path,
      'expected one of ${systemBarIconNames.join(', ')}, got '
      '${ThemeReader.show(value)}',
    );
    return null;
  }

  /// [value] as a yaml boolean.
  static bool? _flag(ThemeReader reader, String path, Object? value) {
    if (value is bool) return value;
    if (value == null) {
      reader.report(StratumThemeErrorCode.required, path, 'required');
      return null;
    }
    reader.report(
      StratumThemeErrorCode.expectedBoolean,
      path,
      'expected true or false, got ${ThemeReader.show(value)}',
    );
    return null;
  }

  /// The `focus` group:
  /// each of the four sets, which stage 3 made full.
  Map<String, Map<String, Object>> _focus(Object? value) {
    final node = _reader.map(value, 'focus');
    if (node == null) return const {};
    return frozenMap({
      for (final name in ThemeSchema.colorSets.keys)
        name: _focusSet(node[name], name),
    });
  }

  /// The `focus` set [name], each key of [focusKeys] read by its kind: a
  /// color with an alpha above 0, a width above 0 up to the length bound,
  /// and a gap from 0 to it, since a fully
  /// transparent color or a width of 0 hides the ring.
  Map<String, Object> _focusSet(Object? value, String name) {
    final values = <String, Object>{};
    for (final key in focusKeys) {
      final path = 'focus.$name.$key';
      if (_theme.failed.contains(path)) continue;
      final entry = _at(value, key.split('.'));
      final reader = _readerFor(path, entry);
      final read = switch (key) {
        'outside.color' || 'inside.color' => _focusColor(reader, path, entry),
        'outside.gap' => _atLeastZero(reader, path, entry),
        _ => _aboveZero(reader, path, entry),
      };
      if (read != null) values[key] = read;
    }
    return frozenMap(values);
  }

  /// The value at [segments] below [node]; null when a step is no map.
  static Object? _at(Object? node, List<String> segments) {
    var current = node;
    for (final segment in segments) {
      if (current is! Map<String, Object?>) return null;
      current = current[segment];
    }
    return current;
  }

  /// [value] at [path] as a focus color: a color, or an alias that stage 4
  /// resolved to one, whose alpha is above 0. An
  /// inherited high-contrast leaf reports nothing at its own path, so a fully
  /// transparent color it inherits reports at the color token its retargeted
  /// alias names.
  PlainColor? _focusColor(ThemeReader reader, String path, Object? value) {
    final alias = _theme.aliases[path];
    final color = reader.color(value, path, alias: alias);
    if (color == null || color.alpha != 0) return color;
    if (_theme.inherited.contains(path)) {
      // A copied literal alias (one `_retarget` left unchanged) names the
      // same token the base set's own leaf does, which already reported at
      // the base set; only a retargeted alias, which names a
      // token inside the overlay set's own color set, can fail here. A
      // retargeted token the overlay set itself never set is inherited too,
      // so it holds the base set's own value, whose leaf already reported:
      // skip it rather than report it a second time.
      final overlay = path.split('.')[1];
      final token = _theme.chains[path]?.first;
      if (token != null &&
          token.startsWith('color.$overlay.') &&
          !_theme.inherited.contains(token) &&
          _reportedClear.add(token)) {
        _reader.report(
          StratumThemeErrorCode.expectedColor,
          token,
          'expected a color with an alpha above 0, since $path names it and '
          'a fully transparent color hides the focus ring, got '
          '${ThemeReader.show(value)}',
        );
      }
      return null;
    }
    final from = alias == null ? '' : ' (from ${ThemeReader.show(alias)})';
    if (_reportedClear.add(path)) {
      reader.report(
        StratumThemeErrorCode.expectedColor,
        path,
        'expected a color with an alpha above 0, since a fully transparent '
        'color hides the focus ring, got ${ThemeReader.show(value)}$from',
      );
    }
    return null;
  }

  /// [value] at [path] as a focus width: a number above 0 up to the length
  /// bound, since a width of 0 hides the ring;
  /// `required` for an empty value, else `expected_dimension`.
  static double? _aboveZero(ThemeReader reader, String path, Object? value) {
    if (value is num && ThemeReader.isLength(value) && value > 0) {
      return value.toDouble();
    }
    if (value == null) {
      reader.report(StratumThemeErrorCode.required, path, 'required');
      return null;
    }
    reader.report(
      StratumThemeErrorCode.expectedDimension,
      path,
      'expected a number above 0 up to ${ThemeReader.maxLength}, since a '
      'width of 0 hides the focus ring, got ${ThemeReader.show(value)}',
    );
    return null;
  }

  PlainTypography _typography(Object? value) {
    final node = _reader.map(value, 'typography');
    return node == null
        ? const PlainTypography(fonts: {}, families: {}, types: {})
        : readTypography(
            node,
            _reader,
            sources: [
              for (final source in _sources)
                (id: source.id, folder: source.folder),
            ],
            googleFontExists: _googleFontExists,
          );
  }

  Map<String, Object?> _extensions(Object? value) =>
      value is Map<String, Object?>
      ? _frozen(value)! as Map<String, Object?>
      : const {};

  static Object? _frozen(Object? value) => switch (value) {
    final Map<String, Object?> map => frozenMap<String, Object?>({
      for (final MapEntry(:key, value: child) in map.entries)
        key: _frozen(child),
    }),
    final List<Object?> list => List<Object?>.unmodifiable(list.map(_frozen)),
    _ => value,
  };
}

/// The values of the `component` group, as read.
final class _ComponentValues {
  const new({
    required this.defaultSize,
    required this.disabledGrayscale,
    required this.durations,
    required this.fractions,
  });

  final PlainByWindowSize<WidgetSize> defaultSize;
  final bool disabledGrayscale;
  final Map<String, Duration> durations;
  final Map<String, double> fractions;
}
