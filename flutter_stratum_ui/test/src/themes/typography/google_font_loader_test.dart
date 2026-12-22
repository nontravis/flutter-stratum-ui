import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/themes/typography/font_metrics_patch.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_font_loader.dart';
import 'package:flutter_stratum_ui/src/themes/typography/patched_font_metrics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  // google_fonts starts a download when a test turns runtime fetching on while
  // a lookup is in flight; this client answers it with a failure, so no real
  // request or file save starts, whatever HTTP overrides an earlier test left.
  final savedClient = GoogleFonts.config.httpClient;
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.httpClient = MockClient(
      (request) async => http.Response('', 400),
    );
    GoogleFontLoader.assetManifest = () async => const _FakeManifest([]);
    PatchedFontMetrics.clear();
  });
  tearDown(() async {
    await _settleFonts();
    GoogleFonts.config.httpClient = savedClient;
    GoogleFontLoader.reset();
    PatchedFontMetrics.clear();
  });

  test('registers a Google font through the package loader and never '
      'through google_fonts', () async {
    final fetched = <Uri>[];
    final registered = <String>[];
    GoogleFontLoader.fetch = (url) async {
      fetched.add(url);
      return Uint8List.fromList([1, 2, 3]);
    };
    GoogleFontLoader.register = (family, bytes) async {
      registered.add(family);
    };
    GoogleFontLoader.verify = _acceptAll;

    final family = GoogleFontLoader.family(
      'Inter',
      weight: FontWeight.w600,
      style: FontStyle.normal,
    );
    await GoogleFontLoader.pending();

    final entry = GoogleFontsLite.fontsMap['Inter']!.entries.singleWhere(
      (e) =>
          e.key.fontWeight == FontWeight.w600 &&
          e.key.fontStyle == FontStyle.normal,
    );
    expect(fetched, [Uri.parse(entry.value.url)]);
    expect(registered, ['Inter_600']);
    expect(family, 'Inter_600');
    expect(await GoogleFonts.pendingFonts(), isEmpty);
  });

  test('registers a patched and an unpatched copy under different '
      'families', () async {
    final registered = <String>[];
    GoogleFontLoader.fetch = (url) async => Uint8List.fromList([1, 2, 3]);
    GoogleFontLoader.register = (family, bytes) async => registered.add(family);
    GoogleFontLoader.verify = _acceptAll;
    String ask({required bool opticalCenter}) => GoogleFontLoader.family(
      'Inter',
      weight: FontWeight.w600,
      style: FontStyle.normal,
      opticalCenter: opticalCenter,
    );

    final plain = ask(opticalCenter: false);
    final patched = ask(opticalCenter: true);
    await GoogleFontLoader.pending();
    final plainAgain = ask(opticalCenter: false);
    final patchedAgain = ask(opticalCenter: true);
    await GoogleFontLoader.pending();

    expect(plain, 'Inter_600');
    expect(patched, 'Inter_600_oc');
    expect([plainAgain, patchedAgain], [plain, patched]);
    expect(registered, unorderedEquals(['Inter_600', 'Inter_600_oc']));
  });

  test('registers original bytes under the usual family when opticalCenter is '
      'omitted or false', () async {
    final source = Uint8List.fromList([1, 2, 3]);
    final cases = {
      'omitted': () => GoogleFontLoader.family(
        'Inter',
        weight: FontWeight.w600,
        style: FontStyle.normal,
      ),
      'false': () => GoogleFontLoader.family(
        'Inter',
        weight: FontWeight.w600,
        style: FontStyle.normal,
        opticalCenter: false,
      ),
    };

    for (final MapEntry(key: name, value: ask) in cases.entries) {
      GoogleFontLoader.reset();
      GoogleFontLoader.assetManifest = () async => const _FakeManifest([]);
      final registered = <String, Uint8List>{};
      GoogleFontLoader.fetch = (url) async => source;
      GoogleFontLoader.register = (family, bytes) async =>
          registered[family] = bytes;
      GoogleFontLoader.verify = _acceptAll;

      final family = ask();
      await GoogleFontLoader.pending();

      expect(family, 'Inter_600', reason: name);
      expect(registered.keys, ['Inter_600'], reason: name);
      expect(registered['Inter_600'], source, reason: name);
    }
  });

  test('fetches once when a patched and an unpatched copy of one uncached '
      'face start together', () async {
    var fetches = 0;
    final registered = <String>[];
    GoogleFontLoader.fetch = (url) async {
      fetches++;
      await Future<void>.delayed(Duration.zero);
      return Uint8List.fromList([1, 2, 3]);
    };
    GoogleFontLoader.register = (family, bytes) async => registered.add(family);
    GoogleFontLoader.verify = _acceptAll;

    for (final opticalCenter in [false, true]) {
      GoogleFontLoader.family(
        'Inter',
        weight: FontWeight.w600,
        style: FontStyle.normal,
        opticalCenter: opticalCenter,
      );
    }
    await GoogleFontLoader.pending();

    expect(fetches, 1);
    expect(registered, unorderedEquals(['Inter_600', 'Inter_600_oc']));
  });

  test('loads an italic Google face on first use and never in the theme '
      'wait', () async {
    final fetched = <Uri>[];
    final registered = <String>[];
    GoogleFontLoader.fetch = (url) async {
      fetched.add(url);
      return Uint8List.fromList([1, 2, 3]);
    };
    GoogleFontLoader.register = (family, bytes) async => registered.add(family);
    GoogleFontLoader.verify = _acceptAll;
    Uri urlOf(FontStyle style) => Uri.parse(
      GoogleFontsLite.fontsMap['Inter']!.entries
          .singleWhere(
            (e) =>
                e.key.fontWeight == FontWeight.w400 && e.key.fontStyle == style,
          )
          .value
          .url,
    );

    GoogleFontLoader.family(
      'Inter',
      weight: FontWeight.w400,
      style: FontStyle.normal,
    );
    await GoogleFontLoader.pending();
    expect(registered, ['Inter_regular']);
    expect(fetched, [urlOf(FontStyle.normal)]);

    final family = GoogleFontLoader.family(
      'Inter',
      weight: FontWeight.w400,
      style: FontStyle.italic,
    );
    await GoogleFontLoader.pending();

    expect(family, 'Inter_italic');
    expect(registered, ['Inter_regular', 'Inter_italic']);
    expect(fetched, [urlOf(FontStyle.normal), urlOf(FontStyle.italic)]);
  });

  test('loads the closest face the way google_fonts picks it', () async {
    final previousFetching = GoogleFonts.config.allowRuntimeFetching;
    addTearDown(
      () => GoogleFonts.config.allowRuntimeFetching = previousFetching,
    );
    GoogleFontLoader.fetch = (url) async => Uint8List(0);
    GoogleFontLoader.verify = _acceptAll;
    final registered = <String>[];
    GoogleFontLoader.register = (family, bytes) async => registered.add(family);
    const cases = [
      // An italic request on a family with no italic face.
      ('ADLaM Display', FontWeight.w400, FontStyle.italic),
      // A weight the family lacks.
      ('ADLaM Display', FontWeight.w700, FontStyle.normal),
      ('Lato', FontWeight.w500, FontStyle.normal),
      // A tie between two faces.
      ('Lato', FontWeight.w800, FontStyle.normal),
    ];

    for (final (name, weight, style) in cases) {
      String? expected;
      GoogleFonts.config.allowRuntimeFetching = false;
      try {
        expected = GoogleFonts.getFont(
          name,
          fontWeight: weight,
          fontStyle: style,
        ).fontFamily;
      } on Object {
        // The library throws its load error after naming the family.
      }
      await _settleFonts();
      GoogleFonts.config.allowRuntimeFetching = true;
      final family = GoogleFontLoader.family(
        name,
        weight: weight,
        style: style,
      );
      await GoogleFontLoader.pending();
      expect(family, expected, reason: '$name $weight $style');
      expect(registered.last, family);
    }
  });

  test('loads a bundled Google font file and fetches nothing', () async {
    final fetched = <Uri>[];
    final registered = <(String, Uint8List)>[];
    final loaded = <String>[];
    final bundled = Uint8List.fromList([7, 8, 9]);
    GoogleFontLoader.assetManifest = () async =>
        const _FakeManifest(['google_fonts/Inter-SemiBold.ttf']);
    GoogleFontLoader.loadAsset = (path) async {
      loaded.add(path);
      return bundled;
    };
    GoogleFontLoader.fetch = (url) async {
      fetched.add(url);
      return Uint8List(0);
    };
    GoogleFontLoader.verify = (
      bytes, {
      required length,
      required hash,
      required patch,
    }) async => const FontCheck(passed: false);
    GoogleFontLoader.register = (family, bytes) async =>
        registered.add((family, bytes));

    final family = GoogleFontLoader.family(
      'Inter',
      weight: FontWeight.w600,
      style: FontStyle.normal,
    );
    await GoogleFontLoader.pending();

    expect(family, 'Inter_600');
    expect(fetched, isEmpty);
    expect(loaded, ['google_fonts/Inter-SemiBold.ttf']);
    expect(registered, [('Inter_600', bundled)]);
  });

  group('when a font asks for the optical center', () {
    const interRegular = 'google_fonts/Inter-Regular.ttf';
    late List<String> logs;

    setUp(() {
      logs = [];
      final saved = debugPrint;
      debugPrint = (message, {wrapWidth}) => logs.add(message ?? '');
      addTearDown(() => debugPrint = saved);
      GoogleFontLoader.assetManifest = () async =>
          const _FakeManifest([interRegular]);
    });

    Future<Uint8List?> registeredBytes(Uint8List source) async {
      Uint8List? registered;
      GoogleFontLoader.loadAsset = (path) async => source;
      GoogleFontLoader.register = (family, bytes) async => registered = bytes;
      GoogleFontLoader.family(
        'Inter',
        weight: FontWeight.w400,
        style: FontStyle.normal,
        opticalCenter: true,
      );
      await GoogleFontLoader.pending();
      return registered;
    }

    test('registers an opted-in font unpatched and logs its key and reason '
        'when the patch cannot read it', () async {
      final woff2 = Uint8List.fromList([...'wOF2'.codeUnits, 0, 0, 0, 0]);
      final oldOs2 = File('test/fixtures/fonts/Inter-Regular.ttf')
          .readAsBytesSync();
      _setOs2Version(oldOs2, 1);
      final cases = {
        'a bundled woff2': (woff2, 'not an sfnt font'),
        'an OS/2 table of version 1': (
          oldOs2,
          'OS/2 table older than version 2',
        ),
      };

      for (final MapEntry(key: name, value: (source, reason))
          in cases.entries) {
        logs.clear();
        GoogleFontLoader.reset();
        GoogleFontLoader.assetManifest = () async =>
            const _FakeManifest([interRegular]);

        final registered = await registeredBytes(source);

        expect(registered, source, reason: name);
        expect(logs, [
          'Stratum theme: font "Inter" registers unpatched: $reason',
        ], reason: name);
      }
    });

    test('tells the theme once when an opted-in font registers '
        'unpatched', () async {
      final before = PatchedFontMetrics.generation;

      await registeredBytes(
        Uint8List.fromList([...'wOF2'.codeUnits, 0, 0, 0, 0]),
      );

      expect(PatchedFontMetrics.generation, before + 1);
      expect(PatchedFontMetrics.of('Inter_regular_oc'), isNull);
    });

    test('registers the patched bytes of an opted-in font the patch can '
        'read', () async {
      final source = File('test/fixtures/fonts/Inter-Regular.ttf')
          .readAsBytesSync();

      final registered = await registeredBytes(source);

      expect(registered, isNotNull);
      expect(listEquals(registered, source), isFalse);
      expect(registered!.length, source.length);
      expect(logs.where((line) => line.contains('unpatched')), isEmpty);
    });

    test('records the patched metrics under the patched family only', () async {
      final source = File('test/fixtures/fonts/Inter-Regular.ttf')
          .readAsBytesSync();
      GoogleFontLoader.loadAsset = (path) async => source;
      GoogleFontLoader.register = (family, bytes) async {};

      for (final opticalCenter in [true, false]) {
        GoogleFontLoader.family(
          'Inter',
          weight: FontWeight.w400,
          style: FontStyle.normal,
          opticalCenter: opticalCenter,
        );
      }
      await GoogleFontLoader.pending();

      final expected = (patchFontMetrics(source) as Patched).metrics;
      final recorded = PatchedFontMetrics.of('Inter_regular_oc');
      expect(recorded?.ascender, expected.ascender);
      expect(recorded?.descender, expected.descender);
      expect(recorded?.unitsPerEm, expected.unitsPerEm);
      expect(PatchedFontMetrics.of('Inter_regular'), isNull);
    });

    test('records the plain copy as registered only once it registers, and '
        'never when its registration fails', () async {
      final source = File('test/fixtures/fonts/Inter-Regular.ttf')
          .readAsBytesSync();
      GoogleFontLoader.assetManifest = () async => const _FakeManifest([
        interRegular,
        'google_fonts/Inter-SemiBold.ttf',
      ]);
      GoogleFontLoader.loadAsset = (path) async => source;
      GoogleFontLoader.register = (family, bytes) async {
        if (family == 'Inter_600') throw StateError('engine refused');
      };

      for (final weight in [FontWeight.w400, FontWeight.w600]) {
        GoogleFontLoader.family(
          'Inter',
          weight: weight,
          style: FontStyle.normal,
        );
      }
      final beforeLoad = PatchedFontMetrics.isPlainRegistered('Inter_regular');
      await GoogleFontLoader.pending();

      expect(beforeLoad, isFalse);
      expect(PatchedFontMetrics.isPlainRegistered('Inter_regular'), isTrue);
      expect(PatchedFontMetrics.isPlainRegistered('Inter_600'), isFalse);
    });

    test('registers patched bytes for an opted-in font, its italic face '
        'included', () async {
      final source = File('test/fixtures/fonts/Inter-Regular.ttf')
          .readAsBytesSync();
      final registered = <String, Uint8List>{};
      GoogleFontLoader.assetManifest = () async =>
          const _FakeManifest([interRegular, 'google_fonts/Inter-Italic.ttf']);
      GoogleFontLoader.loadAsset = (path) async => source;
      GoogleFontLoader.register = (family, bytes) async =>
          registered[family] = bytes;

      for (final style in FontStyle.values) {
        GoogleFontLoader.family(
          'Inter',
          weight: FontWeight.w400,
          style: style,
          opticalCenter: true,
        );
      }
      await GoogleFontLoader.pending();

      expect(
        registered.keys,
        unorderedEquals(['Inter_regular_oc', 'Inter_italic_oc']),
      );
      for (final MapEntry(:key, :value) in registered.entries) {
        expect(listEquals(value, source), isFalse, reason: key);
      }
    });
  });

  group('when the app turns runtime fetching off', () {
    const pathProvider = MethodChannel('plugins.flutter.io/path_provider');
    final good = Uint8List.fromList([4, 5, 6]);
    late Directory supportFolder;
    late bool previousFetching;

    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      previousFetching = GoogleFonts.config.allowRuntimeFetching;
      supportFolder = Directory.systemTemp.createTempSync('google_font_fetch');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            pathProvider,
            (_) async => supportFolder.path,
          );
      GoogleFontLoader.verify = _acceptGood(good);
    });
    tearDown(() {
      GoogleFonts.config.allowRuntimeFetching = previousFetching;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(pathProvider, null);
      supportFolder.deleteSync(recursive: true);
    });

    test('makes no download when the app turns runtime fetching off', () async {
      final logs = <String>[];
      final saved = debugPrint;
      debugPrint = (message, {wrapWidth}) => logs.add(message ?? '');
      addTearDown(() => debugPrint = saved);
      final fetched = <Uri>[];
      final registered = <String>[];
      GoogleFontLoader.fetch = (url) async {
        fetched.add(url);
        return good;
      };
      GoogleFontLoader.register = (family, bytes) async =>
          registered.add(family);
      GoogleFonts.config.allowRuntimeFetching = false;

      GoogleFontLoader.family(
        'Inter',
        weight: FontWeight.w600,
        style: FontStyle.normal,
      );
      await GoogleFontLoader.pending();

      expect(fetched, isEmpty);
      expect(registered, isEmpty);
      expect(logs.where((line) => line.contains('did not load')), hasLength(1));

      GoogleFontLoader.reset();
      GoogleFontLoader.assetManifest = () async => const _FakeManifest([]);
      GoogleFontLoader.verify = _acceptGood(good);
      GoogleFontLoader.fetch = (url) async {
        fetched.add(url);
        return good;
      };
      GoogleFontLoader.register = (family, bytes) async =>
          registered.add(family);
      GoogleFonts.config.allowRuntimeFetching = true;
      GoogleFontLoader.family(
        'Inter',
        weight: FontWeight.w600,
        style: FontStyle.normal,
      );
      await GoogleFontLoader.pending();
      expect(fetched, hasLength(1), reason: 'the switch on still fetches');
    });

    test('names a damaged device copy when the app turns runtime fetching '
        'off', () async {
      GoogleFontLoader.fetch = (url) async => good;
      GoogleFontLoader.register = (family, bytes) async {};
      GoogleFontLoader.family(
        'Inter',
        weight: FontWeight.w600,
        style: FontStyle.normal,
      );
      await GoogleFontLoader.pending();
      (supportFolder.listSync().single as File).writeAsBytesSync([1, 1, 1]);

      GoogleFontLoader.reset();
      GoogleFontLoader.assetManifest = () async => const _FakeManifest([]);
      GoogleFontLoader.verify = _acceptGood(good);
      final logs = <String>[];
      final saved = debugPrint;
      debugPrint = (message, {wrapWidth}) => logs.add(message ?? '');
      addTearDown(() => debugPrint = saved);
      GoogleFontLoader.fetch = (url) async => throw StateError('no download');
      GoogleFontLoader.register = (family, bytes) async {};
      GoogleFonts.config.allowRuntimeFetching = false;
      GoogleFontLoader.family(
        'Inter',
        weight: FontWeight.w600,
        style: FontStyle.normal,
      );
      await GoogleFontLoader.pending();

      expect(
        logs.where((line) => line.contains('the kept copy failed its check')),
        hasLength(1),
      );
    });

    test(
      'loads the device copy when the app turns runtime fetching off',
      () async {
        GoogleFontLoader.fetch = (url) async => good;
        GoogleFontLoader.register = (family, bytes) async {};
        GoogleFontLoader.family(
          'Inter',
          weight: FontWeight.w600,
          style: FontStyle.normal,
        );
        await GoogleFontLoader.pending();

        GoogleFontLoader.reset();
        GoogleFontLoader.assetManifest = () async => const _FakeManifest([]);
        GoogleFontLoader.verify = _acceptGood(good);
        final fetched = <Uri>[];
        final registered = <String>[];
        GoogleFontLoader.fetch = (url) async {
          fetched.add(url);
          return good;
        };
        GoogleFontLoader.register = (family, bytes) async =>
            registered.add(family);
        GoogleFonts.config.allowRuntimeFetching = false;
        GoogleFontLoader.family(
          'Inter',
          weight: FontWeight.w600,
          style: FontStyle.normal,
        );
        await GoogleFontLoader.pending();

        expect(fetched, isEmpty);
        expect(registered, ['Inter_600']);
      },
    );
  });

  test('names bundled files as google_fonts does', () {
    expect(
      googleFilePrefix('Inter', FontWeight.w600, FontStyle.normal),
      'Inter-SemiBold',
    );
    expect(
      googleFilePrefix('Inter', FontWeight.w400, FontStyle.italic),
      'Inter-Italic',
    );
    expect(
      googleFilePrefix('Inter', FontWeight.w400, FontStyle.normal),
      'Inter-Regular',
    );
    expect(
      googleFilePrefix('Geist Mono', FontWeight.w400, FontStyle.normal),
      'GeistMono-Regular',
    );
  });

  test('refuses a Google font file whose length or hash differs', () async {
    final file = GoogleFontsLite.fontsMap['Inter']!.entries
        .singleWhere(
          (e) =>
              e.key.fontWeight == FontWeight.w400 &&
              e.key.fontStyle == FontStyle.normal,
        )
        .value;
    final damaged = <String, Uint8List>{
      'one byte short': Uint8List(file.expectedLength - 1),
      'one byte flipped': Uint8List(file.expectedLength)..[0] ^= 0xFF,
    };
    final logs = <String>[];
    final saved = debugPrint;
    debugPrint = (message, {wrapWidth}) => logs.add(message ?? '');
    addTearDown(() => debugPrint = saved);

    for (final MapEntry(:key, :value) in damaged.entries) {
      GoogleFontLoader.reset();
      final registered = <String>[];
      GoogleFontLoader.fetch = (url) async => value;
      GoogleFontLoader.register = (family, bytes) async =>
          registered.add(family);

      GoogleFontLoader.family(
        'Inter',
        weight: FontWeight.w400,
        style: FontStyle.normal,
      );
      await GoogleFontLoader.pending();

      expect(registered, isEmpty, reason: key);
    }
    expect(logs.where((line) => line.contains('did not load')), hasLength(2));
  });

  group('verifyAndPatch', () {
    final source = File('test/fixtures/fonts/Inter-Regular.ttf')
        .readAsBytesSync();
    final hash = sha256.convert(source).toString();

    test('passes a Google font file whose length and hash match', () async {
      final bytes = Uint8List.fromList([1, 2, 3]);
      final sum = sha256.convert(bytes).toString();

      for (final (length, expected, passed) in [
        (3, sum, true),
        (4, sum, false),
        (3, 'x', false),
      ]) {
        final check = await GoogleFontLoader.verifyAndPatch(
          bytes,
          length: length,
          hash: expected,
          patch: false,
        );

        expect(check.passed, passed, reason: '$length $expected');
        expect(check.patch, isNull);
      }
    });

    test(
      'patches the bytes it verified when asked, in the same call',
      () async {
        final check = await GoogleFontLoader.verifyAndPatch(
          source,
          length: source.length,
          hash: hash,
          patch: true,
        );

        expect(check.passed, isTrue);
        final patch = check.patch;
        expect(patch, isA<Patched>());
        expect(listEquals((patch! as Patched).bytes, source), isFalse);
      },
    );

    test('patches nothing for bytes that fail the check', () async {
      final check = await GoogleFontLoader.verifyAndPatch(
        source,
        length: source.length,
        hash: 'x',
        patch: true,
      );

      expect(check.passed, isFalse);
      expect(check.patch, isNull);
    });
  });

  test(
    'registers the patch its check returned instead of patching again',
    () async {
      final patched = Uint8List.fromList([7, 7, 7]);
      final registered = <String, Uint8List>{};
      GoogleFontLoader.fetch = (url) async => Uint8List.fromList([1, 2, 3]);
      GoogleFontLoader.verify =
          (bytes, {required length, required hash, required patch}) async =>
              FontCheck(
                passed: true,
                patch: Patched(
                  patched,
                  1,
                  const FontVerticalMetrics(
                    ascender: 1,
                    descender: -1,
                    unitsPerEm: 2,
                  ),
                ),
              );
      GoogleFontLoader.register = (family, bytes) async =>
          registered[family] = bytes;

      GoogleFontLoader.family(
        'Inter',
        weight: FontWeight.w600,
        style: FontStyle.normal,
        opticalCenter: true,
      );
      await GoogleFontLoader.pending();

      expect(registered, {'Inter_600_oc': patched});
    },
  );

  group('googleFamilyName', () {
    final previousFetching = GoogleFonts.config.allowRuntimeFetching;
    tearDown(() => GoogleFonts.config.allowRuntimeFetching = previousFetching);

    test('names each family as google_fonts does', () async {
      GoogleFonts.config.allowRuntimeFetching = false;
      const cases = [
        ('Inter', FontWeight.w600, FontStyle.normal),
        ('Inter', FontWeight.w400, FontStyle.normal),
        ('Inter', FontWeight.w400, FontStyle.italic),
        ('Geist Mono', FontWeight.w400, FontStyle.normal),
      ];
      for (final (name, weight, style) in cases) {
        String? expected;
        try {
          expected = GoogleFonts.getFont(
            name,
            fontWeight: weight,
            fontStyle: style,
          ).fontFamily;
        } on Object {
          // The library throws its load error after naming the family.
        }
        expect(googleFamilyName(name, weight, style), expected);
      }
      await _settleFonts();
    });
  });
}

/// Waits for every google_fonts lookup the test started, so none outlives it.
/// A lookup the test asked to fail rejects here; that is its expected result.
Future<void> _settleFonts() async {
  try {
    await GoogleFonts.pendingFonts();
  } on Object {
    // The lookups under test ran with a load error on purpose.
  }
}

class _FakeManifest implements AssetManifest {
  const new(this._assets);

  final List<String> _assets;

  @override
  List<String> listAssets() => _assets;

  @override
  List<AssetMetadata> getAssetVariants(String key) => const [];
}

/// Writes [version] into the `OS/2` table of the sfnt [font].
void _setOs2Version(Uint8List font, int version) {
  final data = ByteData.sublistView(font);
  final count = data.getUint16(4);
  for (var i = 0; i < count; i++) {
    final record = 12 + i * 16;
    if (String.fromCharCodes(font.sublist(record, record + 4)) == 'OS/2') {
      data.setUint16(data.getUint32(record + 8), version);
      return;
    }
  }
  fail('the font has no OS/2 table');
}

Future<FontCheck> _acceptAll(
  Uint8List bytes, {
  required int length,
  required String hash,
  required bool patch,
}) async => const FontCheck(passed: true);

Future<FontCheck> Function(
  Uint8List, {
  required int length,
  required String hash,
  required bool patch,
})
_acceptGood(Uint8List good) =>
    (bytes, {required length, required hash, required patch}) async =>
        FontCheck(passed: listEquals(bytes, good));
