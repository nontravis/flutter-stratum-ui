@TestOn('browser')
library;

import 'package:cached_network_image/cached_network_image.dart'
    show CachedNetworkImageProvider;
import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/stratum_network_image.dart';
import 'package:flutter_test/flutter_test.dart';

const _url = 'https://pictures.example/beach.png';

/// One call the source made to the store.
class _Call {
  const new(this.url, this.key, this.headers);

  final String url;
  final String? key;
  final Map<String, String>? headers;
}

/// A store that records each download asked of it and fails it, so a test
/// sees whether the source went through the store at all.
class _RecordingStore implements BaseCacheManager {
  final calls = <_Call>[];

  @override
  Stream<FileResponse> getFileStream(
    String url, {
    String? key,
    Map<String, String>? headers,
    bool withProgress = false,
  }) {
    calls.add(_Call(url, key, headers));
    return Stream<FileResponse>.error(Exception('offline'));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName} is not faked');
}

/// Loads [image] until it ends, whether it shows or fails.
Future<void> _load(WidgetTester tester, ImageProvider image) async {
  await tester.pumpWidget(const SizedBox());
  final context = tester.element(find.byType(SizedBox));
  await tester.runAsync(
    () => precacheImage(image, context, onError: (error, stack) {}),
  );
}

void main() {
  late _RecordingStore store;
  late BaseCacheManager shipped;

  setUp(() {
    shipped = CachedNetworkImageProvider.defaultCacheManager;
    store = _RecordingStore();
    CachedNetworkImageProvider.defaultCacheManager = store;
  });

  tearDown(() {
    CachedNetworkImageProvider.defaultCacheManager = shipped;
    PaintingBinding.instance.imageCache.clear();
  });

  testWidgets('a picture with no headers loads as a browser image, never '
      'through the store', (tester) async {
    await _load(tester, StratumNetworkImage(_url));

    expect(store.calls, isEmpty);
  });

  testWidgets('a picture with a cache key and no headers loads as a browser '
      'image, never through the store', (tester) async {
    await _load(tester, StratumNetworkImage(_url, cacheKey: 'beach'));

    expect(store.calls, isEmpty);
  });

  testWidgets('a picture with an empty header map loads as a browser image, '
      'never through the store', (tester) async {
    await _load(tester, StratumNetworkImage(_url, headers: const {}));

    expect(store.calls, isEmpty);
  });

  testWidgets('a picture with headers loads through one HTTP request that '
      'sends them', (tester) async {
    await _load(
      tester,
      StratumNetworkImage(_url, headers: const {'x-token': 'secret'}),
    );

    expect(store.calls, hasLength(1));
    expect(store.calls.single.url, _url);
    expect(store.calls.single.headers, {'x-token': 'secret'});
  });
}
