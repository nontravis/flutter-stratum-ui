import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_font_loader.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory supportFolder;
  final good = Uint8List.fromList([4, 5, 6]);

  setUp(() {
    supportFolder = Directory.systemTemp.createTempSync('google_font_cache');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => supportFolder.path,
        );
    GoogleFontLoader.assetManifest = () async => const _FakeManifest();
    GoogleFontLoader.verify = _acceptGood(good);
  });
  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
    GoogleFontLoader.reset();
    supportFolder.deleteSync(recursive: true);
  });

  /// Loads Inter 600 once and waits for it.
  Future<void> startApp({required List<Uri> fetched, Uint8List? served}) async {
    GoogleFontLoader.fetch = (url) async {
      fetched.add(url);
      return served ?? good;
    };
    GoogleFontLoader.register = (family, bytes) async {};
    GoogleFontLoader.family(
      'Inter',
      weight: FontWeight.w600,
      style: FontStyle.normal,
    );
    await GoogleFontLoader.pending();
  }

  /// Simulates the next start: nothing in memory, the same device folder.
  void restart() {
    GoogleFontLoader.reset();
    GoogleFontLoader.assetManifest = () async => const _FakeManifest();
    GoogleFontLoader.verify = _acceptGood(good);
  }

  test('keeps a verified Google font file and loads it next start with no '
      'fetch', () async {
    final firstFetches = <Uri>[];
    await startApp(fetched: firstFetches);
    expect(firstFetches, hasLength(1));

    restart();
    final registered = <(String, Uint8List)>[];
    final fetched = <Uri>[];
    GoogleFontLoader.fetch = (url) async {
      fetched.add(url);
      return good;
    };
    GoogleFontLoader.register = (family, bytes) async =>
        registered.add((family, bytes));
    GoogleFontLoader.family(
      'Inter',
      weight: FontWeight.w600,
      style: FontStyle.normal,
    );
    await GoogleFontLoader.pending();

    expect(fetched, isEmpty);
    expect(registered.map((e) => e.$1), ['Inter_600']);
    expect(registered.single.$2, orderedEquals(good));
    final hash = GoogleFontsLite.fontsMap['Inter']!.entries
        .singleWhere(
          (e) =>
              e.key.fontWeight == FontWeight.w600 &&
              e.key.fontStyle == FontStyle.normal,
        )
        .value
        .expectedFileHash;
    expect(supportFolder.listSync().map((e) => e.uri.pathSegments.last), [
      'Inter_600_$hash.ttf',
    ]);
  });

  test('loads a kept Google font file with no network', () async {
    await startApp(fetched: []);

    restart();
    final registered = <String>[];
    GoogleFontLoader.fetch = (url) async => throw const SocketException('off');
    GoogleFontLoader.register = (family, bytes) async => registered.add(family);
    GoogleFontLoader.family(
      'Inter',
      weight: FontWeight.w600,
      style: FontStyle.normal,
    );
    await GoogleFontLoader.pending();

    expect(registered, ['Inter_600']);
  });

  test('never keeps a file that failed its check', () async {
    final logs = <String>[];
    final saved = debugPrint;
    debugPrint = (message, {wrapWidth}) => logs.add(message ?? '');
    addTearDown(() => debugPrint = saved);

    await startApp(fetched: [], served: Uint8List.fromList([9, 9, 9]));

    expect(supportFolder.listSync(), isEmpty);
    expect(logs.where((line) => line.contains('did not load')), hasLength(1));
  });

  test('leaves no partial file behind when the write fails', () async {
    final logs = <String>[];
    final saved = debugPrint;
    debugPrint = (message, {wrapWidth}) => logs.add(message ?? '');
    addTearDown(() => debugPrint = saved);
    final hash = GoogleFontsLite.fontsMap['Inter']!.entries
        .singleWhere(
          (e) =>
              e.key.fontWeight == FontWeight.w600 &&
              e.key.fontStyle == FontStyle.normal,
        )
        .value
        .expectedFileHash;
    File('${supportFolder.path}/Inter_600_$hash.ttf/blocker')
        .createSync(recursive: true);

    final registered = <String>[];
    GoogleFontLoader.fetch = (url) async => good;
    GoogleFontLoader.register = (family, bytes) async => registered.add(family);
    GoogleFontLoader.family(
      'Inter',
      weight: FontWeight.w600,
      style: FontStyle.normal,
    );
    await GoogleFontLoader.pending();

    expect(registered, ['Inter_600']);
    expect(logs.where((line) => line.contains('was not kept')), hasLength(1));
    expect(
      supportFolder.listSync().map(
        (e) => e.uri.pathSegments.where((s) => s.isNotEmpty).last,
      ),
      ['Inter_600_$hash.ttf'],
    );
  });

  test('fetches again when the kept file fails its check', () async {
    await startApp(fetched: []);
    final kept = supportFolder.listSync().single as File
      ..writeAsBytesSync([1, 1, 1]);

    restart();
    final fetched = <Uri>[];
    await startApp(fetched: fetched);

    expect(fetched, hasLength(1));
    expect(kept.readAsBytesSync(), good);
  });
}

Future<FontCheck> Function(
  Uint8List, {
  required int length,
  required String hash,
  required bool patch,
})
_acceptGood(Uint8List good) =>
    (bytes, {required length, required hash, required patch}) async =>
        FontCheck(passed: listEquals(bytes, good));

class _FakeManifest implements AssetManifest {
  const new();

  @override
  List<String> listAssets() => const [];

  @override
  List<AssetMetadata> getAssetVariants(String key) => const [];
}
