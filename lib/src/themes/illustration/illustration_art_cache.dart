import 'dart:async';
import 'dart:collection' show Queue;
import 'dart:ui' show Size;

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:flutter/services.dart' show AssetBundle;
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_color_mapper.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_roles.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_svg_loader.dart';
import 'package:flutter_svg/flutter_svg.dart'
    show PictureInfo, SvgStringLoader, svg, vg;
import 'package:meta/meta.dart';

/// One illustration file under one role set; null roles is the unmapped file.
@internal
typedef IllustrationArtEntry = ({String key, StratumIllustrationRoles? roles});

/// Parses each theme illustration file once per role set and holds the art.
///
/// The cache is process-wide, so a widget reads art under a plain theme
/// application with no controller. [retainOnly] bounds it to the role sets of
/// the live themes. One queue serves every [prepare] call, so [filesInFlight]
/// files parse at once however many calls overlap.
@internal
abstract final class IllustrationArtCache {
  /// Files parsed at once across every [prepare] call: more parse isolates at a
  /// time block the UI isolate past a frame.
  @visibleForTesting
  static const filesInFlight = 4;

  static final _pictures =
      <String, Map<StratumIllustrationRoles?, PictureInfo>>{};
  static final _sizes = <String, Size>{};
  static final _failed = <IllustrationArtEntry>{};
  static var _evictions = 0;
  static Set<IllustrationArtEntry> _retained = const {};
  static final _queue = Queue<_ParseJob>();
  static var _running = 0;

  /// The entries queued or parsing, so a second call that names one waits for
  /// the first parse instead of starting another.
  static final _settling = <IllustrationArtEntry, Future<void>>{};

  /// Parses each entry not cached yet; a failed entry is marked and skipped
  /// by later calls, and this never throws.
  ///
  /// A null `roles` parses the file unmapped, as a light and dark pair does.
  /// An entry another call already queued is awaited, not parsed again. A
  /// [retainOnly] while this runs drops the art of the entries it evicts.
  /// Completes when every entry named here is settled.
  static Future<void> prepare(
    AssetBundle bundle,
    Iterable<IllustrationArtEntry> art,
  ) {
    final settled = <Future<void>>[];
    final fresh = <String, Map<StratumIllustrationRoles?, Completer<void>>>{};
    for (final entry in art) {
      final (:key, :roles) = entry;
      if (_failed.contains(entry) ||
          _pictures[key]?.containsKey(roles) == true) {
        continue;
      }
      final queued = _settling[entry];
      if (queued != null) {
        settled.add(queued);
        continue;
      }
      final done = Completer<void>();
      _settling[entry] = done.future;
      settled.add(done.future);
      fresh.putIfAbsent(key, () => {})[roles] = done;
    }
    final evictions = _evictions;
    for (final MapEntry(:key, :value) in fresh.entries) {
      _queue.add(_ParseJob(bundle, key, value, evictions));
    }
    _drain();
    return Future.wait(settled);
  }

  /// The art of [key] painted in [roles], or null until it is parsed or after
  /// it failed.
  static PictureInfo? art(String key, StratumIllustrationRoles? roles) =>
      _pictures[key]?[roles];

  /// The art's size by file, whatever its role set.
  static Size? sizeOf(String key) => _sizes[key];

  /// Whether [key] failed to load or parse for [roles] alone: another role
  /// set of the same file keeps its own art.
  static bool failed(String key, StratumIllustrationRoles? roles) =>
      _failed.contains((key: key, roles: roles));

  /// Disposes the art of every entry outside [live] and clears its failure
  /// mark, so a later [prepare] retries it. A file's size stays while any
  /// entry of it is live.
  static void retainOnly(Set<IllustrationArtEntry> live) {
    _evictions++;
    _retained = Set.of(live);
    final liveKeys = {for (final entry in live) entry.key};
    _pictures.removeWhere((key, byRoles) {
      byRoles.removeWhere((roles, info) {
        if (live.contains((key: key, roles: roles))) return false;
        info.picture.dispose();
        return true;
      });
      return byRoles.isEmpty;
    });
    _sizes.removeWhere((key, _) => !liveKeys.contains(key));
    _failed.removeWhere((entry) => !live.contains(entry));
  }

  @visibleForTesting
  static void reset() => retainOnly({});

  /// Starts queued files until [filesInFlight] run.
  static void _drain() {
    while (_running < filesInFlight && _queue.isNotEmpty) {
      _running++;
      unawaited(_run(_queue.removeFirst()));
    }
  }

  static Future<void> _run(_ParseJob job) async {
    try {
      await _parseFile(job);
    } finally {
      _running--;
      _drain();
    }
  }

  static Future<void> _parseFile(_ParseJob job) async {
    final _ParseJob(:bundle, :key, :entries, :evictions) = job;
    try {
      final String text;
      try {
        if (entries.keys.every((roles) => _isEvicted(key, roles, evictions))) {
          return;
        }
        text = await bundle.loadString(key, cache: false);
      } on Object catch (error) {
        for (final roles in entries.keys) {
          _fail(key, roles, error, evictions);
        }
        return;
      }
      for (final roles in entries.keys) {
        // On web the parse runs on this isolate, and workers that resume from
        // a load together would parse back to back; let a frame in first.
        await Future<void>.delayed(Duration.zero);
        if (_isEvicted(key, roles, evictions)) continue;
        try {
          _store(key, roles, await _parse(text, roles), evictions);
        } on Object catch (error) {
          _fail(key, roles, error, evictions);
        }
      }
    } finally {
      for (final MapEntry(key: roles, value: done) in entries.entries) {
        unawaited(_settling.remove((key: key, roles: roles)));
        done.complete();
      }
    }
  }

  static Future<PictureInfo> _parse(
    String text,
    StratumIllustrationRoles? roles,
  ) async {
    final loader = roles == null
        ? SvgStringLoader(text)
        : IllustrationSvgLoader(
            text,
            colorMapper: IllustrationColorMapper(roles),
          );
    try {
      return await vg.loadPicture(loader, null);
    } finally {
      // This cache holds the picture; flutter_svg's would keep the bytes.
      svg.cache.evict(loader.cacheKey(null));
    }
  }

  /// Marks one role set of [key] failed, unless an eviction dropped it. A bad
  /// or missing file never throws out of [prepare]; the mark settles it.
  static void _fail(
    String key,
    StratumIllustrationRoles? roles,
    Object error,
    int evictions,
  ) {
    if (_isEvicted(key, roles, evictions)) return;
    _failed.add((key: key, roles: roles));
    if (kDebugMode) debugPrint('Stratum theme: illustration $key: $error');
  }

  static bool _isEvicted(
    String key,
    StratumIllustrationRoles? roles,
    int evictions,
  ) => evictions != _evictions && !_retained.contains((key: key, roles: roles));

  static void _store(
    String key,
    StratumIllustrationRoles? roles,
    PictureInfo info,
    int evictions,
  ) {
    if (_isEvicted(key, roles, evictions) ||
        _pictures[key]?.containsKey(roles) == true) {
      info.picture.dispose();
      return;
    }
    final byRoles = _pictures.putIfAbsent(key, () => {});
    byRoles[roles] = info;
    _sizes[key] = info.size;
  }
}

/// One file queued for parsing, with a completer for each role set it holds.
class _ParseJob {
  const new(this.bundle, this.key, this.entries, this.evictions);

  final AssetBundle bundle;
  final String key;
  final Map<StratumIllustrationRoles?, Completer<void>> entries;

  /// The cache's eviction count when the job was queued.
  final int evictions;
}
