/// The source rules of the artwork sets: the checks every exported flag, bank,
/// social, wallet, and store file passes before any set is built.
library;

import 'dart:convert';
import 'dart:io';

import 'artwork_names.dart';
import 'source_rules.dart';

/// The artwork sets, each a folder of `<kebab-name>.svg` files.
enum ArtworkSet {
  /// The circle flags.
  circle,

  /// The rectangle flags.
  rectangle,

  /// The Thai bank logos.
  bank,

  /// The social sign-in marks.
  social,

  /// The wallet marks.
  wallet,

  /// The app store badges, each drawn in its own width.
  store,

  /// The Stratum logo.
  logo,
}

/// The height every store badge is drawn at.
const badgeHeight = 40.0;

/// The side of the square the Stratum logo is drawn in.
const logoSide = 40.0;

/// The drawn frame a file of one artwork set holds.
final class ArtworkFrame {
  /// Creates a frame of [height], and of [width] unless it is null.
  const ArtworkFrame({this.width, required this.height});

  /// The frame width, or null when the set allows any width wider than tall.
  final double? width;

  /// The frame height.
  final double height;

  /// Whether [frame] is this frame.
  bool accepts(SvgFrame frame) =>
      frame.height == height &&
      (width == null ? frame.width > height : frame.width == width);
}

/// The frame every file of [set] draws in.
ArtworkFrame frameOf(ArtworkSet set) => switch (set) {
  ArtworkSet.store => const ArtworkFrame(height: badgeHeight),
  ArtworkSet.logo => const ArtworkFrame(width: logoSide, height: logoSide),
  ArtworkSet.circle ||
  ArtworkSet.rectangle ||
  ArtworkSet.bank ||
  ArtworkSet.social ||
  ArtworkSet.wallet => const ArtworkFrame(width: frameSide, height: frameSide),
};

/// The code of each flag and bank, read from `codes.json`.
final class ArtworkCodes {
  const ArtworkCodes._(this._flags, this._banks, this._codeless);

  /// Reads [file], which must exist.
  static ArtworkCodes read(File file) => ArtworkCodes.fromJson(
    jsonDecode(file.readAsStringSync()) as Map<String, Object?>,
  );

  /// Reads the decoded `codes.json` [json]:
  /// `{"flags": {name: code}, "banks": {name: code}, "codeless": [name]}`.
  factory ArtworkCodes.fromJson(Map<String, Object?> json) => ArtworkCodes._(
    (json['flags'] as Map<String, Object?>? ?? {}).keys.toSet(),
    (json['banks'] as Map<String, Object?>? ?? {}).keys.toSet(),
    (json['codeless'] as List<Object?>? ?? []).cast<String>().toSet(),
  );

  final Set<String> _flags;
  final Set<String> _banks;
  final Set<String> _codeless;

  /// Whether [name] has a code in [set], or is on the code-less list.
  bool knows(ArtworkSet set, String name) =>
      _codeless.contains(name) ||
      switch (set) {
        ArtworkSet.circle || ArtworkSet.rectangle => _flags.contains(name),
        ArtworkSet.bank => _banks.contains(name),
        ArtworkSet.social ||
        ArtworkSet.wallet ||
        ArtworkSet.store ||
        ArtworkSet.logo => false,
      };
}

final _imageElement = RegExp(r'<image\b', caseSensitive: false);
final _embeddedImage = RegExp('data:image/', caseSensitive: false);
final _unsupportedElement = RegExp(
  r'<(?:foreignObject|filter)\b',
  caseSensitive: false,
);
final _tintedLayer = RegExp(r'-(?:primary|plate)$');
final _opacity = RegExp(
  r'(?<![\w-])((?:fill-|stroke-)?opacity)\s*[=:]\s*["\x27]?\s*([0-9]*\.?[0-9]+)(%?)',
  caseSensitive: false,
);
final _hexAlpha = RegExp(
  r'#(?:[0-9a-f]{6}([0-9a-f]{2})|[0-9a-f]{3}([0-9a-f]))(?![0-9a-z])',
  caseSensitive: false,
);
final _rgbaAlpha = RegExp(
  r'rgba\(\s*[^,)]+,\s*[^,)]+,\s*[^,)]+,\s*([0-9]*\.?[0-9]+)(%?)\s*\)',
  caseSensitive: false,
);
final _storeStem = RegExp(
  r'^[a-z0-9]+(?:-[a-z0-9]+)*-(?:brand|outline)-(?:fixed|primary|plate)$',
);
const _logoStem = 'stratum-logo';
const _socialBrands = [
  'apple',
  'facebook',
  'github',
  'google',
  'line',
  'microsoft',
  'twitter',
];
const _walletBrands = [
  'coinbase-wallet',
  'ledger',
  'metamask',
  'walletconnect',
];

/// `<brand>`, `<brand>-<layer>`, `<brand>-filled`, `<brand>-filled-<layer>`.
RegExp _markStem(List<String> brands) => RegExp(
  '^(?:${brands.join('|')})(?:-filled)?(?:-(?:fixed|primary|plate))?\$',
);

final _socialStem = _markStem(_socialBrands);
final _walletStem = _markStem(_walletBrands);

/// Checks every artwork file of [files] against every source rule in one pass.
///
/// [files] holds the file names of each set; [readSvg] returns the text of one
/// file. A problem names its file as `<set>/<file>`. Returns every problem of
/// the run, sorted by file then rule; an empty list means the export is clean.
List<SourceProblem> checkArtworkSources({
  required Map<ArtworkSet, List<String>> files,
  required String Function(ArtworkSet set, String file) readSvg,
  required ArtworkCodes codes,
  required ArtworkNames names,
}) {
  final problems = <SourceProblem>[];
  for (final MapEntry(key: set, value: setFiles) in files.entries) {
    for (final file in setFiles) {
      final label = '${set.name}/$file';
      final name = _stem(file);
      final svg = readSvg(set, file);
      if (!_hasFrame(set, svg)) {
        problems.add(SourceProblem(label, SourceRule.frameSize));
      }
      if (_isRaster(svg)) {
        problems.add(SourceProblem(label, SourceRule.rasterImage));
      }
      if (_unsupportedElement.hasMatch(svg)) {
        problems.add(SourceProblem(label, SourceRule.unsupportedElement));
      }
      if (set == ArtworkSet.logo || _tintedLayer.hasMatch(name)) {
        final faded = _fadedAttribute(svg);
        if (faded != null) {
          problems.add(
            SourceProblem('$label ($faded)', SourceRule.layerOpacity),
          );
        }
      }
      if (!_hasKnownLayer(set, name)) {
        problems.add(SourceProblem(label, SourceRule.layerSuffix));
      }
      if (!codes.knows(set, name)) {
        problems.add(SourceProblem(label, SourceRule.unknownCode));
      }
      if (!_isNamed(names.of(name))) {
        problems.add(SourceProblem(label, SourceRule.missingName));
      }
    }
  }
  problems
    ..addAll(_oneShapeProblems(files))
    ..addAll(
      _badgeSiblingProblems(files[ArtworkSet.store] ?? const [], (file) {
        return readSvg(ArtworkSet.store, file);
      }),
    );
  return _distinctSorted(problems);
}

String _stem(String file) =>
    file.endsWith('.svg') ? file.substring(0, file.length - 4) : file;

/// The first alpha of [svg] below 1, named `opacity`, `fill-opacity`,
/// `stroke-opacity`, `hex alpha`, or `rgba`; null when every alpha is 1.
String? _fadedAttribute(String svg) {
  for (final match in _opacity.allMatches(svg)) {
    if (_isBelowOne(match.group(2)!, match.group(3)!)) {
      return match.group(1)!.toLowerCase();
    }
  }
  for (final match in _rgbaAlpha.allMatches(svg)) {
    if (_isBelowOne(match.group(1)!, match.group(2)!)) return 'rgba';
  }
  for (final match in _hexAlpha.allMatches(svg)) {
    final digits = (match.group(1) ?? match.group(2))!.toLowerCase();
    if (digits != 'ff' && digits != 'f') return 'hex alpha';
  }
  return null;
}

bool _isBelowOne(String number, String percent) {
  final value = double.tryParse(number);
  return value != null && value / (percent.isEmpty ? 1 : 100) < 1;
}

bool _hasFrame(ArtworkSet set, String svg) {
  final frame = svgFrame(svg);
  return frame != null && frameOf(set).accepts(frame);
}

bool _hasKnownLayer(ArtworkSet set, String stem) => switch (set) {
  ArtworkSet.store => _storeStem.hasMatch(stem),
  ArtworkSet.social => _socialStem.hasMatch(stem),
  ArtworkSet.wallet => _walletStem.hasMatch(stem),
  ArtworkSet.logo => stem == _logoStem,
  ArtworkSet.circle || ArtworkSet.rectangle || ArtworkSet.bank => true,
};

bool _isRaster(String svg) =>
    _imageElement.hasMatch(svg) || _embeddedImage.hasMatch(svg);

bool _isNamed(({String th, String en})? name) =>
    name != null && name.th.isNotEmpty && name.en.isNotEmpty;

/// Lists each store layer file whose frame differs from the most common frame
/// of its badge (`<brand>-<style>-*`); a tie
/// between frames refuses the whole badge in one problem naming each file and
/// its frame.
List<SourceProblem> _badgeSiblingProblems(
  List<String> files,
  String Function(String file) readSvg,
) {
  final badges = <String, List<String>>{};
  for (final file in files) {
    final stem = _stem(file);
    final cut = stem.lastIndexOf('-');
    if (cut > 0) badges.putIfAbsent(stem.substring(0, cut), () => []).add(file);
  }
  final problems = <SourceProblem>[];
  for (final layers in badges.values) {
    final frames = {for (final file in layers) file: _frameKey(readSvg(file))};
    final counts = <String?, int>{};
    for (final key in frames.values) {
      counts[key] = (counts[key] ?? 0) + 1;
    }
    final most = counts.values.reduce((a, b) => a > b ? a : b);
    final leaders = [
      for (final MapEntry(:key, :value) in counts.entries)
        if (value == most) key,
    ];
    if (leaders.length > 1) {
      final named = [
        for (final MapEntry(key: file, value: key) in frames.entries)
          '${ArtworkSet.store.name}/$file $key',
      ];
      problems.add(SourceProblem(named.join(' vs '), SourceRule.frameSize));
      continue;
    }
    final common = leaders.single;
    for (final MapEntry(key: file, value: key) in frames.entries) {
      if (key != common) {
        problems.add(
          SourceProblem('${ArtworkSet.store.name}/$file', SourceRule.frameSize),
        );
      }
    }
  }
  return problems;
}

String? _frameKey(String svg) {
  final frame = svgFrame(svg);
  return frame == null ? null : '${frame.width}x${frame.height}';
}

List<SourceProblem> _oneShapeProblems(Map<ArtworkSet, List<String>> files) {
  final circle = files[ArtworkSet.circle] ?? const [];
  final rectangle = files[ArtworkSet.rectangle] ?? const [];
  return [
    for (final file in circle)
      if (!rectangle.contains(file))
        SourceProblem('${ArtworkSet.circle.name}/$file', SourceRule.oneShape),
    for (final file in rectangle)
      if (!circle.contains(file))
        SourceProblem(
          '${ArtworkSet.rectangle.name}/$file',
          SourceRule.oneShape,
        ),
  ];
}

List<SourceProblem> _distinctSorted(List<SourceProblem> problems) {
  final byKey = {for (final p in problems) '${p.file}\n${p.rule}': p};
  final keys = byKey.keys.toList()..sort();
  return [for (final key in keys) byKey[key]!];
}
