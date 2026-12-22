import 'dart:async';
import 'dart:typed_data';

import 'package:file/file.dart' as pf;
import 'package:file/memory.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:http/http.dart' as http;

/// A device's saved web pictures held in memory: one shared file system, so
/// a later [open] models a later launch over the files the last one left.
///
/// Every download goes through [client], so a test counts, holds, or fails
/// the requests; no platform plugin runs.
class PictureStore {
  new({required this.client});

  /// The client the next [open] downloads through.
  http.Client client;

  /// The saved files and the store's own index file.
  final MemoryFileSystem files = MemoryFileSystem();

  static const _name = 'stratum_picture_test';
  static const _probeKey = 'stratum_picture_test_probe';

  _ObservedRepository? _repository;
  CacheManager? _manager;
  var _maxNrOfCacheObjects = 200;
  var _seeded = 0;

  pf.Directory get _folder => files.directory('/$_name');

  /// How many files the store holds right now.
  int get fileCount => _folder.existsSync() ? _folder.listSync().length : 0;

  /// Opens the store as a launch does, over the files already saved.
  ///
  /// The store cleans up at once when it is asked, never after 10 seconds.
  CacheManager open({int maxNrOfCacheObjects = 200}) {
    _folder.createSync(recursive: true);
    _maxNrOfCacheObjects = maxNrOfCacheObjects;
    final repository = _ObservedRepository(files.file('/$_name.json'));
    final manager = CacheManager(
      Config(
        _name,
        maxNrOfCacheObjects: maxNrOfCacheObjects,
        repo: repository,
        fileSystem: _MemoryFolder(_folder),
        fileService: HttpFileService(httpClient: client),
      ),
    );
    manager.store.cleanupRunMinInterval = Duration.zero;
    _repository = repository;
    return _manager = manager;
  }

  /// Saves a copy of [key] last used at [touched] and fresh until
  /// [validTill], as an earlier launch left it.
  Future<void> seedTouched(
    String key,
    Uint8List bytes, {
    required DateTime touched,
    required DateTime validTill,
  }) async {
    final manager = _opened;
    await manager.config.repo.open();
    final path = 'seeded_${_seeded++}.file';
    final file = await manager.config.fileSystem.createFile(path);
    await file.writeAsBytes(bytes);
    await manager.config.repo.insert(
      CacheObject(
        key,
        relativePath: path,
        validTill: validTill,
        touched: touched,
      ),
      setTouchedToNow: false,
    );
  }

  /// The cache keys the store has a copy of.
  Future<Set<String>> savedKeys() async {
    final all = await _opened.config.repo.getAllObjects();
    return {for (final saved in all) saved.key};
  }

  /// Runs one clean-up of the store and waits until it ends: it drops the
  /// copies over the count the store keeps and the ones unused too long.
  ///
  /// Runs on a fresh launch over the saved files, never on the store a widget
  /// test pumped. That store's index queues its writes in the test's fake
  /// zone, where they advance only on a pump, so a clean-up awaited through
  /// it from `tester.runAsync` never returns. The fresh store runs every step
  /// in the real zone, so the clean-up always ends. Awaits real work, so a
  /// widget test calls it inside `tester.runAsync`.
  Future<void> runCleanup() async {
    final manager = open(maxNrOfCacheObjects: _maxNrOfCacheObjects);
    final repository = _repository!;
    final ended = repository.nextCleanup();
    // A read of a key the store does not hold goes to its index, which
    // schedules the clean-up.
    await manager.getFileFromCache(_probeKey);
    await ended.timeout(const Duration(seconds: 10));
  }

  CacheManager get _opened =>
      _manager ?? (throw StateError('open the store first'));
}

/// The store's index, which tells a test when a clean-up has ended: each
/// clean-up ends by deleting the index entries of the copies it removed.
class _ObservedRepository extends JsonCacheInfoRepository {
  new(super.file) : super.withFile();

  Completer<void>? _cleanup;

  Future<void> nextCleanup() => (_cleanup ??= Completer<void>()).future;

  @override
  Future<int> deleteAll(Iterable<int> ids) async {
    final deleted = await super.deleteAll(ids);
    final ended = _cleanup;
    _cleanup = null;
    ended?.complete();
    return deleted;
  }
}

/// The folder of the saved copies, in memory.
class _MemoryFolder implements FileSystem {
  const new(this.folder);

  final pf.Directory folder;

  @override
  Future<pf.File> createFile(String name) async {
    if (!folder.existsSync()) folder.createSync(recursive: true);
    return folder.childFile(name);
  }
}
