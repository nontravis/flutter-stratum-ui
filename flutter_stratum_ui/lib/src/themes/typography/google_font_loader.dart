import 'dart:async';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/themes/typography/font_metrics_patch.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_font_cache.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_font_fetch.dart';
import 'package:flutter_stratum_ui/src/themes/typography/patched_font_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/typography/typography_parser.dart'
    show patchedFamilySuffix;
import 'package:google_fonts/google_fonts.dart';

/// Names a Google font the way `google_fonts` registers it, such as
/// `Inter_600` or `GeistMono_regular`.
String googleFamilyName(String family, FontWeight weight, FontStyle style) {
  final isRegular = weight == FontWeight.w400;
  final weightPart = isRegular ? '' : '${weight.value}';
  final stylePart = switch (style) {
    FontStyle.italic => 'italic',
    FontStyle.normal => isRegular ? 'regular' : '',
  };
  return '${family.replaceAll(' ', '')}_$weightPart$stylePart';
}

const _filenameWeights = {
  100: 'Thin',
  200: 'ExtraLight',
  300: 'Light',
  400: 'Regular',
  500: 'Medium',
  600: 'SemiBold',
  700: 'Bold',
  800: 'ExtraBold',
  900: 'Black',
};

/// Names the bundled file of a Google font the way `google_fonts` looks for
/// it, such as `Inter-SemiBold` or `Inter-Italic`, without the extension.
String googleFilePrefix(String family, FontWeight weight, FontStyle style) {
  final weightPart = _filenameWeights[weight.value]!;
  final italic = style == FontStyle.italic;
  final facePart = switch ((weightPart, italic)) {
    ('Regular', true) => 'Italic',
    (_, true) => '${weightPart}Italic',
    _ => weightPart,
  };
  return '${family.replaceAll(' ', '')}-$facePart';
}

/// What [GoogleFontLoader.verifyAndPatch] found in the bytes of one face.
final class FontCheck {
  const new({required this.passed, this.patch});

  /// Whether the bytes have the catalog's length and SHA-256 hash.
  final bool passed;

  /// The metric patch of the bytes; null when none was asked for or the
  /// bytes failed their check.
  final FontMetricsPatch? patch;
}

/// Loads theme Google fonts into the engine from the `google_fonts` catalog.
///
/// Only the catalog, its names, and its file addresses come from the library;
/// this loader downloads and registers the files itself.
abstract final class GoogleFontLoader {
  static Future<Uint8List> Function(Uri url) _fetch = fetchGoogleFont;
  static Future<void> Function(String family, Uint8List bytes) _register =
      _registerWithEngine;
  static Future<FontCheck> Function(
    Uint8List bytes, {
    required int length,
    required String hash,
    required bool patch,
  })
  _verify = verifyAndPatch;
  static Future<AssetManifest> Function() _assetManifest = _loadAssetManifest;
  static Future<Uint8List> Function(String path) _loadAsset = _loadBundled;
  static GoogleFontCache _cache = createGoogleFontCache();
  static final Set<String> _started = {};
  static final Set<Future<void>> _loads = {};
  static final Map<String, Future<_Original>> _originals = {};

  /// Starts the load of the catalog face closest to [weight] and [style]
  /// once, and returns the family it registers under.
  ///
  /// A face loaded with [opticalCenter] registers under that family plus
  /// [patchedFamilySuffix], so it lives beside the unpatched copy.
  ///
  /// The closest face is the one `google_fonts` picks: the smallest weight
  /// gap, plus 2 for a style mismatch, the first of a tie. [style] reads as
  /// italic only when it is [FontStyle.italic].
  static String family(
    String name, {
    required FontWeight weight,
    required FontStyle? style,
    bool opticalCenter = false,
  }) {
    final wanted = style ?? FontStyle.normal;
    final face = _closestFace(name, weight, wanted);
    if (face == null) return googleFamilyName(name, weight, wanted);
    final registered = opticalCenter
        ? '${face.family}$patchedFamilySuffix'
        : face.family;
    if (_started.add(registered)) _start(face, registered, name, opticalCenter);
    return registered;
  }

  /// Completes once every started load has finished or failed.
  static Future<void> pending() async {
    while (_loads.isNotEmpty) {
      await Future.wait(_loads.toList());
    }
  }

  @visibleForTesting
  static set fetch(Future<Uint8List> Function(Uri url) value) => _fetch = value;

  @visibleForTesting
  static set register(
    Future<void> Function(String family, Uint8List bytes) value,
  ) => _register = value;

  @visibleForTesting
  static set verify(
    Future<FontCheck> Function(
      Uint8List bytes, {
      required int length,
      required String hash,
      required bool patch,
    })
    value,
  ) => _verify = value;

  @visibleForTesting
  static set assetManifest(Future<AssetManifest> Function() value) =>
      _assetManifest = value;

  @visibleForTesting
  static set loadAsset(Future<Uint8List> Function(String path) value) =>
      _loadAsset = value;

  /// Checks [bytes] against the catalog's [length] and SHA-256 [hash] and,
  /// when [patch] is set and they pass, patches their metrics, in one
  /// isolate.
  ///
  /// On web the hash and the patch each run after an event-loop turn, so a
  /// run of files never blocks a frame for both at once. A patch that
  /// throws comes back as [Unpatched], so a verified font still registers.
  @visibleForTesting
  static Future<FontCheck> verifyAndPatch(
    Uint8List bytes, {
    required int length,
    required String hash,
    required bool patch,
  }) async {
    if (bytes.length != length) return const FontCheck(passed: false);
    if (!kIsWeb) return compute(_verifyOnIsolate, _Job(bytes, hash, patch));
    final digest = await Future<String>.delayed(
      Duration.zero,
      () => _sha256(bytes),
    );
    if (digest != hash) return const FontCheck(passed: false);
    if (!patch) return const FontCheck(passed: true);
    return FontCheck(
      passed: true,
      patch: await Future<FontMetricsPatch>.delayed(
        Duration.zero,
        () => _tryPatch(bytes),
      ),
    );
  }

  @visibleForTesting
  static void reset() {
    _fetch = fetchGoogleFont;
    _register = _registerWithEngine;
    _verify = verifyAndPatch;
    _assetManifest = _loadAssetManifest;
    _loadAsset = _loadBundled;
    _cache = createGoogleFontCache();
    _started.clear();
    _loads.clear();
    _originals.clear();
  }

  static _Face? _closestFace(String name, FontWeight weight, FontStyle style) {
    final variants = GoogleFontsLite.fontsMap[name];
    if (variants == null) return null;
    _Face? best;
    var bestScore = 0;
    for (final MapEntry(:key, :value) in variants.entries) {
      var score = (weight.value - key.fontWeight.value).abs() ~/ 100;
      if (key.fontStyle != style) score += 2;
      if (best == null || score < bestScore) {
        bestScore = score;
        best = _Face(
          family: googleFamilyName(name, key.fontWeight, key.fontStyle),
          filePrefix: googleFilePrefix(name, key.fontWeight, key.fontStyle),
          url: Uri.parse(value.url),
          length: value.expectedLength,
          hash: value.expectedFileHash,
        );
      }
    }
    return best;
  }

  static void _start(
    _Face face,
    String registered,
    String name,
    bool opticalCenter,
  ) {
    late final Future<void> load;
    load = _load(
      face,
      registered,
      name,
      opticalCenter,
    ).whenComplete(() => _loads.remove(load));
    _loads.add(load);
  }

  /// Registers [face] under [registered] from the one load of its original
  /// bytes, which the unpatched and the patched copy of a face share, and
  /// records in `PatchedFontMetrics` a patched copy's metrics, or that a copy
  /// with its original metrics is registered.
  static Future<void> _load(
    _Face face,
    String registered,
    String name,
    bool opticalCenter,
  ) async {
    try {
      final original = await _original(face, opticalCenter);
      if (!opticalCenter) {
        await _register(registered, original.bytes);
        PatchedFontMetrics.recordPlain(registered);
        return;
      }
      final patch = original.patch ?? await _patch(original.bytes);
      await _register(registered, _applied(patch, original.bytes, name));
      switch (patch) {
        case Patched(:final metrics):
          PatchedFontMetrics.record(registered, metrics);
        case Unpatched():
          PatchedFontMetrics.recordPlain(registered);
      }
    } on Object catch (error) {
      _started.remove(registered);
      debugPrint('Google font "$registered" did not load: $error');
    }
  }

  /// The verified original bytes of [face], patched when [patch] is set and
  /// they were checked; a copy started while another copy of the face loads
  /// waits on that load, so one fetch and one cache write serve both.
  static Future<_Original> _original(_Face face, bool patch) {
    final shared = _originals[face.family];
    if (shared != null) return shared;
    // A block body: `remove` returns the load itself, and a callback that
    // returns a future makes `whenComplete` wait for it, forever.
    final load = _readOriginal(face, patch).whenComplete(() {
      unawaited(_originals.remove(face.family));
    });
    return _originals[face.family] = load;
  }

  /// Reads [face] from the bundle, the cache, or the network, and keeps a
  /// fetched file in the cache under the face's own family.
  static Future<_Original> _readOriginal(_Face face, bool patch) async {
    final bundled = await _bundledPath(face);
    if (bundled != null) return _Original(await _loadAsset(bundled));
    final kept = await _cache.read(face.family, face.hash);
    if (kept != null) {
      final check = await _check(kept, face, patch);
      if (check.passed) return _Original(kept, check.patch);
    }
    if (!GoogleFonts.config.allowRuntimeFetching) {
      throw StateError(
        kept == null
            ? 'runtime fetching is off and no copy is kept'
            : 'runtime fetching is off and the kept copy failed its check',
      );
    }
    final bytes = await _fetch(face.url);
    final check = await _check(bytes, face, patch);
    if (!check.passed) {
      throw const FormatException('the file differs from the catalog');
    }
    await _keep(face, bytes);
    return _Original(bytes, check.patch);
  }

  /// The bytes to register: the metric-patched copy of [bytes] when
  /// [opticalCenter] is set and the patch can read them, else [bytes] as is.
  ///
  /// The patch runs in an isolate except on web, where an event-loop turn
  /// before it keeps a run of files from blocking a frame. A patch that
  /// throws, as an isolate that fails to start, leaves [bytes] as they are,
  /// so a verified font still registers. [name] only labels the debug log.
  ///
  /// The theme controller patches the font files of a theme through this
  /// too, so both paths patch and fall back alike.
  static Future<Uint8List> prepare(
    Uint8List bytes,
    String name,
    bool opticalCenter,
  ) async {
    if (!opticalCenter) return bytes;
    return _applied(await _patch(bytes), bytes, name);
  }

  /// The metric patch of [bytes], or [Unpatched] when the patch throws.
  static Future<FontMetricsPatch> _patch(Uint8List bytes) async {
    try {
      return kIsWeb
          ? await Future<FontMetricsPatch>.delayed(
              Duration.zero,
              () => patchFontMetrics(bytes),
            )
          : await compute(patchFontMetrics, bytes);
    } on Object catch (error) {
      return Unpatched('the patch failed: $error');
    }
  }

  static Uint8List _applied(
    FontMetricsPatch result,
    Uint8List bytes,
    String name,
  ) {
    switch (result) {
      case Patched(bytes: final patched):
        return patched;
      case Unpatched(:final reason):
        _logUnpatched(name, reason);
        return bytes;
    }
  }

  static void _logUnpatched(String name, String reason) {
    if (kDebugMode) {
      debugPrint('Stratum theme: font "$name" registers unpatched: $reason');
    }
  }

  static Future<FontCheck> _check(Uint8List bytes, _Face face, bool patch) =>
      _verify(bytes, length: face.length, hash: face.hash, patch: patch);

  /// Keeps the verified original [bytes]; a failed write only costs the next
  /// start a download, so it never fails the load.
  static Future<void> _keep(_Face face, Uint8List bytes) async {
    try {
      await _cache.write(face.family, face.hash, bytes);
    } on Object catch (error) {
      debugPrint('Google font "${face.family}" was not kept: $error');
    }
  }

  /// The bundled file `google_fonts` would read for [face], or null.
  ///
  /// A bundled file is trusted with no hash check, as `google_fonts` does.
  static Future<String?> _bundledPath(_Face face) async {
    final assets = (await _assetManifest()).listAssets();
    const extensions = kIsWeb
        ? ['.woff2', '.woff', '.ttf', '.otf']
        : ['.ttf', '.otf'];
    for (final extension in extensions) {
      for (final asset in assets) {
        if (!asset.endsWith(extension)) continue;
        final stem = asset.substring(0, asset.length - extension.length);
        if (stem.endsWith(face.filePrefix)) return asset;
      }
    }
    return null;
  }

  static Future<AssetManifest> _loadAssetManifest() =>
      AssetManifest.loadFromAssetBundle(rootBundle);

  static Future<Uint8List> _loadBundled(String path) async =>
      Uint8List.sublistView(await rootBundle.load(path));

  static String _sha256(Uint8List bytes) => sha256.convert(bytes).toString();

  static FontCheck _verifyOnIsolate(_Job job) {
    if (_sha256(job.bytes) != job.hash) return const FontCheck(passed: false);
    if (!job.patch) return const FontCheck(passed: true);
    return FontCheck(passed: true, patch: _tryPatch(job.bytes));
  }

  static FontMetricsPatch _tryPatch(Uint8List bytes) {
    try {
      return patchFontMetrics(bytes);
    } on Object catch (error) {
      return Unpatched('the patch failed: $error');
    }
  }

  static Future<void> _registerWithEngine(
    String family,
    Uint8List bytes,
  ) async {
    final loader = FontLoader(family)
      ..addFont(Future.syncValue(ByteData.sublistView(bytes)));
    await loader.load();
  }
}

class _Face {
  const new({
    required this.family,
    required this.filePrefix,
    required this.url,
    required this.length,
    required this.hash,
  });

  final String family;
  final String filePrefix;
  final Uri url;
  final int length;
  final String hash;
}

class _Original {
  const new(this.bytes, [this.patch]);

  final Uint8List bytes;
  final FontMetricsPatch? patch;
}

class _Job {
  const new(this.bytes, this.hash, this.patch);

  final Uint8List bytes;
  final String hash;
  final bool patch;
}
