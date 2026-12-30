import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart'
    show CachedNetworkImageProvider;
import 'package:flutter/widgets.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/stratum_network_image.dart';
import 'package:flutter_stratum_ui/src/components/display/avatar/circle_avatar.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart'
    show GlobalMaterialLocalizations, MaterialApp, ThemeMode;

import '../../../themes/guarded_picture_fixtures.dart';
import '../../display/media/fake_picture.dart';
import '../fakes/fake_stratum_theme.dart';
import '../fakes/picture_store.dart';

const _url = 'https://pictures.example/beach.png';
const _alt = 'Beach at dusk';
const _failedText = 'Image unavailable';

/// The width of the small picture the first download brings.
const _small = 8;

/// The width of the larger picture a refresh brings.
const _large = 16;

BaseCacheManager? _shipped;

/// A client that answers each request with [bytes] and counts them.
class _Server {
  new(this.bytes, {this.headers = const {}});

  final Uint8List bytes;
  final Map<String, String> headers;
  final requests = <http.Request>[];

  /// The status of each answer that was sent.
  final responses = <int>[];

  /// Holds each answer until it completes, when set.
  Completer<void>? hold;

  /// The status each answer carries; a failing server sets 500.
  int status = 200;

  http.Client get client => MockClient((request) async {
    requests.add(request);
    await hold?.future;
    responses.add(status);
    return http.Response.bytes(
      bytes,
      status,
      headers: {'content-type': 'image/png', ...headers},
    );
  });
}

Future<Uint8List> _png(WidgetTester tester, int side) async {
  final image = await pictureOf(tester, width: side, height: side);
  final data = await tester.runAsync(
    () => image.toByteData(format: ui.ImageByteFormat.png),
  );
  return data!.buffer.asUint8List();
}

Widget _show(ImageProvider image) => themedHost(
  SizedBox(
    width: 200,
    child: StratumImage(image: image, semanticLabel: _alt),
  ),
);

/// Lets a failed download reach the box.
Future<void> _settle(WidgetTester tester) async {
  for (var waited = 0; waited < 20; waited++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
}

/// The width of the picture the box draws, or null while it draws none.
int? _drawnWidth(WidgetTester tester) {
  final drawn = find.byType(RawImage);
  if (drawn.evaluate().isEmpty) return null;
  return tester.widget<RawImage>(drawn).image?.width;
}

/// Opens [store] as the app's store, in real time: its index opens with real
/// file work that a widget test's own clock would never run.
Future<void> _launch(WidgetTester tester, PictureStore store) async {
  CachedNetworkImageProvider.defaultCacheManager = (await tester.runAsync(
    () async => store.open(),
  ))!;
}

/// Runs the real downloads, file reads, and decodes until [done], then lets
/// the fade end; [reason] names what never happened when it times out.
Future<void> _until(
  WidgetTester tester,
  bool Function() done, {
  String reason = 'the picture never reached the box',
}) async {
  for (var waited = 0; waited < 500 && !done(); waited++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
  }
  expect(done(), isTrue, reason: reason);
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    // The shipped store starts platform plugins this file never has; only its
    // settings are read, so what its start-up reports is dropped.
    runZonedGuarded(
      () => _shipped = CachedNetworkImageProvider.defaultCacheManager,
      (error, stack) {},
    );
  });

  tearDown(() {
    final shipped = _shipped;
    if (shipped != null) {
      CachedNetworkImageProvider.defaultCacheManager = shipped;
    }
    PaintingBinding.instance.imageCache.clear();
  });

  testWidgets('a picture downloads once, then shows from the device offline', (
    tester,
  ) async {
    final server = _Server(await _png(tester, _small));
    final store = PictureStore(client: server.client);
    await _launch(tester, store);

    await tester.pumpWidget(_show(StratumNetworkImage(_url)));
    await _until(tester, () => _drawnWidth(tester) == _small);
    expect(server.requests, hasLength(1));

    await tester.pumpWidget(const SizedBox());
    PaintingBinding.instance.imageCache.clear();
    var offlineRequests = 0;
    store.client = MockClient((_) {
      offlineRequests++;
      throw const SocketException('offline');
    });
    await _launch(tester, store);
    await tester.pumpWidget(_show(StratumNetworkImage(_url)));
    await _until(tester, () => _drawnWidth(tester) == _small);

    expect(offlineRequests, 0);
  });

  testWidgets('a stored picture past its freshness shows, then the new one '
      'replaces it', (tester) async {
    final first = _Server(
      await _png(tester, _small),
      headers: {'cache-control': 'no-cache'},
    );
    final store = PictureStore(client: first.client);
    await _launch(tester, store);
    await tester.pumpWidget(_show(StratumNetworkImage(_url)));
    await _until(tester, () => _drawnWidth(tester) == _small);

    await tester.pumpWidget(const SizedBox());
    PaintingBinding.instance.imageCache.clear();
    final second = _Server(await _png(tester, _large))
      ..hold = Completer<void>();
    store.client = second.client;
    await _launch(tester, store);
    await tester.pumpWidget(_show(StratumNetworkImage(_url)));
    await _until(tester, () => _drawnWidth(tester) == _small);
    expect(second.requests, hasLength(1));

    second.hold!.complete();
    await _until(tester, () => _drawnWidth(tester) == _large);
  });

  testWidgets('a copy unused for 30 days is dropped and downloads again', (
    tester,
  ) async {
    final bytes = await _png(tester, _small);
    final server = _Server(bytes);
    final store = PictureStore(client: server.client);
    await _launch(tester, store);
    final now = DateTime.now();
    await tester.runAsync(() async {
      await store.seedTouched(
        _url,
        bytes,
        touched: now.subtract(const Duration(days: 31)),
        validTill: now.add(const Duration(days: 1)),
      );
      await store.runCleanup();
    });

    expect(await tester.runAsync(store.savedKeys), isEmpty);
    expect(store.fileCount, 0);

    await _launch(tester, store);
    await tester.pumpWidget(_show(StratumNetworkImage(_url)));
    await _until(tester, () => _drawnWidth(tester) == _small);
    expect(server.requests, hasLength(1));
  });

  testWidgets('a picture fetched with headers is saved like any other', (
    tester,
  ) async {
    final server = _Server(await _png(tester, _small));
    final store = PictureStore(client: server.client);
    await _launch(tester, store);

    await tester.pumpWidget(
      _show(StratumNetworkImage(_url, headers: const {'x-token': 'secret'})),
    );
    await _until(tester, () => _drawnWidth(tester) == _small);

    expect(server.requests.single.headers['x-token'], 'secret');
    expect(store.fileCount, 1);
    expect(await tester.runAsync(store.savedKeys), {_url});
  });

  testWidgets('the headers go with the first download and with a refresh '
      'download', (tester) async {
    const headers = {'x-token': 'secret'};
    final first = _Server(
      await _png(tester, _small),
      headers: {'cache-control': 'no-cache'},
    );
    final store = PictureStore(client: first.client);
    await _launch(tester, store);
    await tester.pumpWidget(_show(StratumNetworkImage(_url, headers: headers)));
    await _until(tester, () => _drawnWidth(tester) == _small);

    await tester.pumpWidget(const SizedBox());
    PaintingBinding.instance.imageCache.clear();
    final second = _Server(await _png(tester, _large));
    store.client = second.client;
    await _launch(tester, store);
    await tester.pumpWidget(_show(StratumNetworkImage(_url, headers: headers)));
    await _until(tester, () => _drawnWidth(tester) == _large);

    expect(first.requests.single.headers['x-token'], 'secret');
    expect(second.requests.single.headers['x-token'], 'secret');
  });

  testWidgets('the least recently used copy goes first when the store is '
      'full', (tester) async {
    final bytes = await _png(tester, _small);
    final server = _Server(bytes);
    final store = PictureStore(client: server.client);
    await _launch(tester, store);
    final now = DateTime.now();
    await tester.runAsync(() async {
      for (var minutesBack = 1; minutesBack <= 200; minutesBack++) {
        await store.seedTouched(
          'seeded-$minutesBack',
          bytes,
          touched: now.subtract(Duration(minutes: minutesBack)),
          validTill: now.add(const Duration(days: 1)),
        );
      }
    });

    await tester.pumpWidget(_show(StratumNetworkImage(_url)));
    await _until(tester, () => _drawnWidth(tester) == _small);
    await tester.runAsync(store.runCleanup);

    expect(await tester.runAsync(store.savedKeys), {
      for (var minutesBack = 1; minutesBack < 200; minutesBack++)
        'seeded-$minutesBack',
      _url,
    });
  });

  testWidgets('addresses with one cache key share one saved copy and one '
      'download', (tester) async {
    final server = _Server(await _png(tester, _small));
    final store = PictureStore(client: server.client);
    await _launch(tester, store);

    await tester.pumpWidget(
      _show(StratumNetworkImage('$_url?token=a', cacheKey: 'beach')),
    );
    await _until(tester, () => _drawnWidth(tester) == _small);
    await tester.pumpWidget(const SizedBox());
    PaintingBinding.instance.imageCache.clear();
    await tester.pumpWidget(
      _show(StratumNetworkImage('$_url?token=b', cacheKey: 'beach')),
    );
    await _until(tester, () => _drawnWidth(tester) == _small);

    expect(server.requests, hasLength(1));
    expect(store.fileCount, 1);
    expect(await tester.runAsync(store.savedKeys), {'beach'});
  });

  testWidgets('addresses with no cache key each save their own copy', (
    tester,
  ) async {
    final server = _Server(await _png(tester, _small));
    final store = PictureStore(client: server.client);
    await _launch(tester, store);

    await tester.pumpWidget(_show(StratumNetworkImage('$_url?token=a')));
    await _until(tester, () => _drawnWidth(tester) == _small);
    await tester.pumpWidget(const SizedBox());
    PaintingBinding.instance.imageCache.clear();
    await tester.pumpWidget(_show(StratumNetworkImage('$_url?token=b')));
    await _until(tester, () => _drawnWidth(tester) == _small);

    expect(server.requests, hasLength(2));
    expect(store.fileCount, 2);
    expect(await tester.runAsync(store.savedKeys), {
      '$_url?token=a',
      '$_url?token=b',
    });
  });

  testWidgets('a stored picture stays shown when its refresh download fails', (
    tester,
  ) async {
    final first = _Server(
      await _png(tester, _small),
      headers: {'cache-control': 'no-cache'},
    );
    final store = PictureStore(client: first.client);
    await _launch(tester, store);
    await tester.pumpWidget(_show(StratumNetworkImage(_url)));
    await _until(tester, () => _drawnWidth(tester) == _small);

    await tester.pumpWidget(const SizedBox());
    PaintingBinding.instance.imageCache.clear();
    final second = _Server(Uint8List(0))..status = 500;
    store.client = second.client;
    await _launch(tester, store);
    await tester.pumpWidget(_show(StratumNetworkImage(_url)));
    await _until(tester, () => second.requests.isNotEmpty);
    await _settle(tester);

    expect(_drawnWidth(tester), _small);
    expect(find.text(_failedText), findsNothing);

    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_show(StratumNetworkImage(_url)));
    await _settle(tester);

    expect(second.requests, hasLength(1));
    expect(_drawnWidth(tester), _small);
  });

  testWidgets('with no stored picture a failed download shows the image '
      'failed look and the avatar its initials', (tester) async {
    final server = _Server(Uint8List(0))..status = 500;
    final store = PictureStore(client: server.client);
    await _launch(tester, store);

    await tester.pumpWidget(_show(StratumNetworkImage(_url)));
    await _until(
      tester,
      () => find.text(_failedText).evaluate().isNotEmpty,
      reason: 'the failed look never showed',
    );
    expect(_drawnWidth(tester), isNull);

    await tester.pumpWidget(
      themedHost(
        StratumCircleAvatar(
          name: 'Jane Cooper',
          image: StratumNetworkImage('$_url?avatar'),
        ),
      ),
    );
    await _until(tester, () => server.requests.length == 2);
    await _settle(tester);
    // The drop of each failed copy schedules a store clean-up timer that
    // the last pump above may leave pending.
    await tester.pump(const Duration(seconds: 1));

    expect(server.responses, [500, 500]);
    expect(PaintingBinding.instance.imageCache.pendingImageCount, 0);
    expect(find.text('JC'), findsOneWidget);
    expect(find.byType(RawImage), findsNothing);
  });

  testWidgets('a stored body that is no picture is dropped, and the next show '
      'downloads a good one', (tester) async {
    final notPicture = _Server(
      Uint8List.fromList(utf8.encode('<html>Sign in to the network</html>')),
    );
    final store = PictureStore(client: notPicture.client);
    await _launch(tester, store);

    await tester.pumpWidget(_show(StratumNetworkImage(_url)));
    await _until(
      tester,
      () => find.text(_failedText).evaluate().isNotEmpty,
      reason: 'the failed look never showed',
    );
    await _settle(tester);

    expect(await tester.runAsync(store.savedKeys), isEmpty);
    expect(store.fileCount, 0);

    await tester.pumpWidget(const SizedBox());
    final good = _Server(await _png(tester, _small));
    store.client = good.client;
    await _launch(tester, store);
    await tester.pumpWidget(_show(StratumNetworkImage(_url)));
    await _until(tester, () => _drawnWidth(tester) == _small);

    expect(good.requests, hasLength(1));
  });

  testWidgets('a stored body that is no picture is dropped under its cache '
      'key', (tester) async {
    final notPicture = _Server(Uint8List.fromList(utf8.encode('<html>')));
    final store = PictureStore(client: notPicture.client);
    await _launch(tester, store);

    await tester.pumpWidget(
      _show(StratumNetworkImage('$_url?token=a', cacheKey: 'beach')),
    );
    await _until(
      tester,
      () => find.text(_failedText).evaluate().isNotEmpty,
      reason: 'the failed look never showed',
    );
    await _settle(tester);

    expect(await tester.runAsync(store.savedKeys), isEmpty);
  });

  testWidgets('a stored picture refused for its size stays stored, so the next '
      'show downloads nothing', (tester) async {
    final huge = _Server(hostilePng(16000, 16000));
    final store = PictureStore(client: huge.client);
    await _launch(tester, store);
    Future<void> show() async {
      await tester.pumpWidget(_show(StratumNetworkImage(_url)));
      await _until(
        tester,
        () => find.text(_failedText).evaluate().isNotEmpty,
        reason: 'the failed look never showed',
      );
      await _settle(tester);
    }

    await show();
    await tester.pumpWidget(const SizedBox());
    PaintingBinding.instance.imageCache.clear();
    await show();

    expect(huge.requests, hasLength(1));
    expect(await tester.runAsync(store.savedKeys), hasLength(1));
  });

  testWidgets('a source resolved alone downloads again after a failed '
      'download', (tester) async {
    final server = _Server(await _png(tester, _small))..status = 500;
    final store = PictureStore(client: server.client);
    await _launch(tester, store);
    await tester.pumpWidget(const SizedBox());
    final context = tester.element(find.byType(SizedBox));
    final source = StratumNetworkImage(_url);
    var failures = 0;
    var loaded = false;

    unawaited(precacheImage(source, context, onError: (_, _) => failures++));
    await _until(
      tester,
      () => failures == 1,
      reason: 'the first download never failed',
    );

    server.status = 200;
    unawaited(
      precacheImage(
        source,
        context,
        onError: (_, _) => failures++,
      ).then((_) => loaded = true),
    );
    await _until(
      tester,
      () => loaded,
      reason: 'the failed download stuck under the source',
    );

    expect(server.requests, hasLength(2));
    expect(failures, 1);
  });

  testWidgets('a box shows the picture after a failed download is retried by '
      'a new box', (tester) async {
    final server = _Server(await _png(tester, _small))..status = 500;
    final store = PictureStore(client: server.client);
    await _launch(tester, store);
    final source = StratumNetworkImage(_url);
    await tester.pumpWidget(_show(source));
    await _until(
      tester,
      () => find.text(_failedText).evaluate().isNotEmpty,
      reason: 'the failed look never showed',
    );

    await tester.pumpWidget(const SizedBox());
    server.status = 200;
    await tester.pumpWidget(_show(StratumNetworkImage(_url)));
    await _until(tester, () => _drawnWidth(tester) == _small);

    expect(server.requests, hasLength(2));
  });

  test('sources with one address, cache key, and headers are equal in any '
      'header order', () {
    final first = StratumNetworkImage(
      _url,
      cacheKey: 'beach',
      headers: const {'x-token': 'secret', 'x-user': 'jane'},
    );
    final second = StratumNetworkImage(
      _url,
      cacheKey: 'beach',
      headers: const {'x-user': 'jane', 'x-token': 'secret'},
    );

    expect(first, second);
    expect(first.hashCode, second.hashCode);
  });

  test('sources differing in address, cache key, or headers are not equal', () {
    final source = StratumNetworkImage(
      _url,
      cacheKey: 'beach',
      headers: const {'x-token': 'secret'},
    );

    expect(
      source,
      isNot(
        StratumNetworkImage(
          '$_url?other',
          cacheKey: 'beach',
          headers: const {'x-token': 'secret'},
        ),
      ),
    );
    expect(
      source,
      isNot(
        StratumNetworkImage(
          _url,
          cacheKey: 'dusk',
          headers: const {'x-token': 'secret'},
        ),
      ),
    );
    expect(
      source,
      isNot(
        StratumNetworkImage(
          _url,
          cacheKey: 'beach',
          headers: const {'x-token': 'other'},
        ),
      ),
    );
    expect(
      source,
      isNot(
        StratumNetworkImage(
          _url,
          cacheKey: 'beach',
          headers: const {'x-other': 'secret'},
        ),
      ),
    );
    expect(source, isNot(StratumNetworkImage(_url, cacheKey: 'beach')));
    expect(
      StratumNetworkImage(_url),
      isNot(StratumNetworkImage(_url, headers: const {})),
    );
  });

  test('a header map the caller changes later leaves equality and hash '
      'unchanged', () {
    final callerHeaders = {'x-token': 'secret'};
    final source = StratumNetworkImage(_url, headers: callerHeaders);
    final twin = StratumNetworkImage(
      _url,
      headers: const {'x-token': 'secret'},
    );
    final hashBefore = source.hashCode;

    callerHeaders['x-token'] = 'other';
    callerHeaders['x-extra'] = 'added';

    expect(source.hashCode, hashBefore);
    expect(source, twin);
    expect(() => source.headers!['x-token'] = 'other', throwsUnsupportedError);
  });

  testWidgets('a loaded picture serves an equal source, in any header order, '
      'from the memory cache, and a new address under one cache key takes its '
      'own entry', (tester) async {
    final server = _Server(await _png(tester, _small));
    final store = PictureStore(client: server.client);
    await _launch(tester, store);
    final source = StratumNetworkImage(
      _url,
      cacheKey: 'beach',
      headers: const {'x-token': 'secret', 'x-user': 'jane'},
    );
    await tester.pumpWidget(_show(source));
    await _until(tester, () => _drawnWidth(tester) == _small);
    final context = tester.element(find.byType(StratumImage));
    final cache = PaintingBinding.instance.imageCache;
    // The box sizes its picture, so it holds its own entry; the first
    // precache puts the bare source's picture in the cache.
    await tester.runAsync(
      () => precacheImage(
        StratumNetworkImage(
          _url,
          cacheKey: 'beach',
          headers: const {'x-token': 'secret', 'x-user': 'jane'},
        ),
        context,
      ),
    );
    final requestsBefore = server.requests.length;
    final entriesBefore = cache.currentSize;

    await tester.runAsync(
      () => precacheImage(
        StratumNetworkImage(
          _url,
          cacheKey: 'beach',
          headers: const {'x-token': 'secret', 'x-user': 'jane'},
        ),
        context,
      ),
    );
    await tester.runAsync(
      () => precacheImage(
        StratumNetworkImage(
          _url,
          cacheKey: 'beach',
          headers: const {'x-user': 'jane', 'x-token': 'secret'},
        ),
        context,
      ),
    );

    expect(server.requests, hasLength(requestsBefore));
    expect(cache.currentSize, entriesBefore);
    expect(cache.pendingImageCount, 0);

    await tester.runAsync(
      () => precacheImage(
        StratumNetworkImage(
          '$_url?other',
          cacheKey: 'beach',
          headers: const {'x-token': 'secret', 'x-user': 'jane'},
        ),
        context,
      ),
    );

    expect(cache.currentSize, entriesBefore + 1);
  });

  testWidgets('the viewer opens on an equal source with no new download and '
      'no new decode in its first frame', (tester) async {
    tester.view
      ..physicalSize = const Size(390, 844)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final server = _Server(await _png(tester, _small));
    final store = PictureStore(client: server.client);
    await _launch(tester, store);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: child!,
        ),
        home: Center(
          child: SizedBox(
            width: 200,
            child: SharedElement(
              tag: 'pic',
              child: StratumImage(
                image: StratumNetworkImage(_url),
                semanticLabel: _alt,
              ),
            ),
          ),
        ),
      ),
    );
    await _until(tester, () => _drawnWidth(tester) == _small);
    final cache = PaintingBinding.instance.imageCache;
    final requestsBefore = server.requests.length;
    final entriesBefore = cache.currentSize;

    unawaited(
      showMediaViewer(
        tester.element(find.byType(StratumImage)),
        items: [MediaViewerItem.image(StratumNetworkImage(_url), tag: 'pic')],
      ),
    );
    await tester.pump();

    expect(find.byType(MediaViewer, skipOffstage: false), findsOneWidget);
    expect(cache.pendingImageCount, 0);
    expect(cache.currentSize, entriesBefore);
    expect(server.requests, hasLength(requestsBefore));
  });

  testWidgets('the store the package ships drops a copy after 30 unused days '
      'and keeps 200', (tester) async {
    expect(
      CachedNetworkImageProvider.defaultCacheManager,
      isA<CacheManager>()
          .having(
            (manager) => manager.config.stalePeriod,
            'stalePeriod',
            const Duration(days: 30),
          )
          .having(
            (manager) => manager.config.maxNrOfCacheObjects,
            'maxNrOfCacheObjects',
            200,
          ),
    );
  });
}
