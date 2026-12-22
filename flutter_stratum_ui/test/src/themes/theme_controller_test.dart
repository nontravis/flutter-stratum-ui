import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/style/text_style_builder.dart';
import 'package:flutter_stratum_ui/src/themes/config/format_error.dart';
import 'package:flutter_stratum_ui/src/themes/config/illustration_file.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_art_cache.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme_installer.dart';
import 'package:flutter_stratum_ui/src/themes/theme_controller.dart';
import 'package:flutter_stratum_ui/src/themes/theme_font_loader.dart';
import 'package:flutter_stratum_ui/src/themes/theme_parse.dart';
import 'package:flutter_stratum_ui/src/themes/typography/font_metrics_patch.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_font_loader.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_font_weights.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_fonts_lookup.dart';
import 'package:flutter_stratum_ui/src/themes/typography/patched_font_metrics.dart';
import 'package:flutter_stratum_ui/src/themes/typography/resolver.dart';
import 'package:flutter_test/flutter_test.dart';

import 'remote/remote_test_zip.dart';
import 'theme_runtime_fakes.dart';

class _NoAssets implements AssetManifest {
  const new();

  @override
  List<String> listAssets() => const [];

  @override
  List<AssetMetadata> getAssetVariants(String key) => const [];
}

const _fallbackLog =
    'Stratum theme: initialThemeId "gone" names no registered theme; '
    'starting on default';

const _missingFontLog =
    'Stratum theme: font file '
    '"assets/themes/brand/fonts/DBHeavent-Regular.ttf" is not in the asset '
    'bundle; add "- assets/themes/brand/fonts/" under flutter: assets: in '
    'pubspec.yaml';

const _schemaV22 = r'$schema: stratum-theme/v2.2.0';

const _artBody = '''
illustrations:
  files:
    mark: art/mark.svg
    scene: { light: art/scene-light.svg, dark: art/scene-dark.svg }''';

const _markSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 30 10" width="30" '
    'height="10"><rect width="10" height="10" fill="#000000"/></svg>';

const Map<String, String> _artTexts = {
  'art/mark.svg': _markSvg,
  'art/scene-light.svg': _markSvg,
  'art/scene-dark.svg': _markSvg,
};

/// The asset key of the file [name] of the app theme [id].
String _artKey(String id, String name) => 'assets/themes/$id/$name';

/// The remote theme [id], whose zip names [_artBody] and holds its files.
StratumRemoteTheme _artZip(String id) {
  final bytes = buildZip([
    ZipEntryFixture('theme.yaml', utf8.encode('$_schemaV22\n$_artBody')),
    for (final MapEntry(:key, :value) in _artTexts.entries)
      ZipEntryFixture(key, utf8.encode(value)),
  ]);
  return StratumRemoteTheme(id: id, bytes: bytes, checksum: checksumOf(bytes));
}

/// A bundle that also serves the illustration files of the themes in
/// [art] (theme id to file name to text), and holds them as [hold] does.
class _ArtBundle extends FakeThemeBundle {
  new({super.themes, this.art = const {}});

  final Map<String, Map<String, String>> art;

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    for (final MapEntry(key: id, value: files) in art.entries) {
      for (final MapEntry(key: name, value: text) in files.entries) {
        if (key != 'assets/themes/$id/$name') continue;
        reads[key] = (reads[key] ?? 0) + 1;
        await hold[key]?.future;
        return text;
      }
    }
    return super.loadString(key, cache: cache);
  }
}

/// An app theme that names one single illustration and one pair.
String _artTheme() => '$_schemaV22\n$_artBody';

_ArtBundle _artBundle(Set<String> ids) => _ArtBundle(
  themes: {for (final id in ids) id: _artTheme()},
  art: {for (final id in ids) id: _artTexts},
);

/// A bundle that serves [fontBytes] for every font file.
class _FontBytesBundle extends FakeThemeBundle {
  new({super.themes, super.fonts, required this.fontBytes});

  final Uint8List fontBytes;

  @override
  Future<ByteData> load(String key) async {
    final data = await super.load(key);
    return key.endsWith('.ttf') ? ByteData.sublistView(fontBytes) : data;
  }
}

/// An app theme whose font `brand` lists one file and sets `opticalCenter`
/// to [opticalCenter].
String _switchedFontTheme({required bool opticalCenter}) => appTheme(
  '''
typography:
  fonts:
    brand: { family: DB Heavent, files: [fonts/DBHeavent-Regular.ttf], opticalCenter: $opticalCenter }''',
);

/// An app theme that sets only the switch of the inherited font `brand`.
String _flippedTheme({required bool opticalCenter}) => appTheme(
  'typography:\n  fonts:\n    brand: { opticalCenter: $opticalCenter }',
);

/// The bytes of every font registration this test makes, by family.
Map<String, Uint8List> _recordFontBytes() {
  final loads = <String, Uint8List>{};
  ThemeFontLoader.load = (family, files) async {
    loads[family] = Uint8List.fromList([
      for (final file in files)
        ...file.buffer.asUint8List(file.offsetInBytes, file.lengthInBytes),
    ]);
  };
  addTearDown(ThemeFontLoader.reset);
  return loads;
}

Uint8List _interBytes() =>
    File('test/fixtures/fonts/Inter-Regular.ttf').readAsBytesSync();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(ThemeFontLoader.reset);
  tearDown(ThemeFontLoader.reset);

  group('discovery', () {
    test('default first, then the bundled ids in '
        'alphabetical order', () async {
      final (controller, _) = await startController(
        FakeThemeBundle(themes: {'night': appTheme(), 'brand': appTheme()}),
      );

      expect(controller.themeIds, ['default', 'brand', 'night']);
    });

    test('registration reads no theme file', () async {
      final bundle = FakeThemeBundle(
        themes: {'night': appTheme(), 'brand': appTheme()},
      );
      await startController(bundle);

      expect(bundle.reads.keys, [packageDefaultKey]);
    });

    test("only the app's own "
        'assets/themes/<id>/theme.yaml files register', () async {
      final (controller, _) = await startController(
        FakeThemeBundle(
          themes: {'brand': appTheme()},
          manifestOnly: {
            'packages/other_kit/assets/themes/kit/theme.yaml',
            'assets/themes/brand/fonts/Brand-Regular.ttf',
            'assets/themes/a/b/theme.yaml',
          },
        ),
      );

      expect(controller.themeIds, ['default', 'brand']);
    });

    test('the app default layers over the package '
        'default', () async {
      final (controller, _) = await startController(
        FakeThemeBundle(themes: {'default': markTheme('app-mark')}),
      );

      expect(controller.themeIds, ['default']);
      expect(controller.activeId, 'default');
      expect(
        controller.themes.light.typography.fonts.keys,
        containsAll(<String>['inter', 'app-mark']),
      );
    });
  });

  group('preload', () {
    test('an app with no theme starts on the '
        'package default', () async {
      final (controller, changes) = await startController(FakeThemeBundle());

      expect(controller.themeIds, ['default']);
      expect(controller.activeId, 'default');
      expect(controller.themes.light.typography.fonts.keys, [
        'inter',
        'geist',
        'geist-mono',
        'roboto-mono',
        'kanit',
      ]);
      expect(changes, isEmpty);
    });

    test('starts on the saved id over both '
        'defaults, with no callback', () async {
      final (controller, changes) = await startController(
        FakeThemeBundle(
          themes: {
            'default': markTheme('app-mark'),
            'brand': markTheme('brand-mark'),
          },
        ),
        initialThemeId: 'brand',
      );

      expect(controller.activeId, 'brand');
      expect(
        controller.themes.light.typography.fonts.keys,
        containsAll(<String>['inter', 'app-mark', 'brand-mark']),
      );
      expect(changes, isEmpty);
    });

    test('no initialThemeId starts on default', () async {
      final (controller, changes) = await startController(
        FakeThemeBundle(themes: {'brand': appTheme()}),
      );

      expect(controller.activeId, 'default');
      expect(changes, isEmpty);
    });

    test('a saved id '
        'that names no theme falls back to default, reports it, and logs '
        'the id', () async {
      final logs = captureDebugPrint();
      final (controller, changes) = await startController(
        FakeThemeBundle(themes: {'brand': appTheme()}),
        initialThemeId: 'gone',
      );

      expect(controller.activeId, 'default');
      expect(changes, ['default']);
      expect(logs, contains(_fallbackLog));
    });

    test('a start theme that fails '
        'to parse throws theme_format, with no fallback and no '
        'callback', () async {
      final changes = <String>[];

      await expectLater(
        StratumThemeController.preload(
          initialThemeId: 'brand',
          onThemeChanged: changes.add,
          bundle: FakeThemeBundle(themes: {'brand': brokenTheme()}),
        ),
        throwsA(isA<StratumThemeFormatException>()),
      );
      expect(changes, isEmpty);
    });

    test('a package default that fails to parse throws '
        'theme_format', () async {
      await expectLater(
        StratumThemeController.preload(
          bundle: FakeThemeBundle(packageDefault: 'name: ['),
        ),
        throwsA(isA<StratumThemeFormatException>()),
      );
    });
  });

  group('theme font files', () {
    test('a theme registers its files under <id>/<family> before '
        'it is active', () async {
      final loads = recordFontLoads();
      final (controller, _) = await startController(
        FakeThemeBundle(
          themes: {'brand': fontTheme()},
          fonts: {fontKey('brand')},
        ),
        initialThemeId: 'brand',
      );

      expect(loads, [('brand/DB Heavent', 1)]);
      expect(
        controller.themes.light.typography.fonts['brand']!.family,
        'brand/DB Heavent',
      );
    });

    test('registers original bytes under the usual family when '
        'opticalCenter is omitted or false', () async {
      final source = _interBytes();
      final loads = _recordFontBytes();
      final (controller, _) = await startController(
        _FontBytesBundle(
          themes: {'brand': fontTheme()},
          fonts: {fontKey('brand')},
          fontBytes: source,
        ),
        initialThemeId: 'brand',
      );

      expect(loads.keys, ['brand/DB Heavent']);
      expect(listEquals(loads.values.single, source), isTrue);
      expect(
        controller.themes.light.typography.fonts['brand']!.family,
        'brand/DB Heavent',
      );
    });

    test('registers an opted-in theme font file patched under its theme '
        'family', () async {
      final source = _interBytes();
      final loads = _recordFontBytes();
      final (controller, _) = await startController(
        _FontBytesBundle(
          themes: {'brand': _switchedFontTheme(opticalCenter: true)},
          fonts: {fontKey('brand')},
          fontBytes: source,
        ),
        initialThemeId: 'brand',
      );

      expect(loads.keys, ['brand/DB Heavent_oc']);
      expect(loads.values.single.length, source.length);
      expect(listEquals(loads.values.single, source), isFalse);
      expect(
        controller.themes.light.typography.fonts['brand']!.family,
        'brand/DB Heavent_oc',
      );
    });

    test('registers the original bytes of an opted-in theme font file the '
        'patch cannot read, under the patched family', () async {
      final junk = Uint8List.fromList([1, 2, 3, 4, 5, 6, 7, 8]);
      final loads = _recordFontBytes();
      final (controller, _) = await startController(
        _FontBytesBundle(
          themes: {'brand': _switchedFontTheme(opticalCenter: true)},
          fonts: {fontKey('brand')},
          fontBytes: junk,
        ),
        initialThemeId: 'brand',
      );

      expect(loads.keys, ['brand/DB Heavent_oc']);
      expect(listEquals(loads.values.single, junk), isTrue);
      expect(
        controller.themes.light.typography.fonts['brand']!.family,
        'brand/DB Heavent_oc',
      );
    });

    test('registers its own copy when a theme flips the switch of an '
        'inherited font', () async {
      final source = _interBytes();
      final cases = {
        'on over a layer with no switch': (
          layer: fontTheme(),
          flipped: _flippedTheme(opticalCenter: true),
          layerFamily: 'default/DB Heavent',
          flippedFamily: 'default/DB Heavent_oc',
        ),
        'off over a layer with the switch on': (
          layer: _switchedFontTheme(opticalCenter: true),
          flipped: _flippedTheme(opticalCenter: false),
          layerFamily: 'default/DB Heavent_oc',
          flippedFamily: 'default/DB Heavent',
        ),
      };

      for (final MapEntry(key: name, value: c) in cases.entries) {
        ThemeFontLoader.reset();
        final loads = _recordFontBytes();
        final bundle = _FontBytesBundle(
          themes: {'default': c.layer, 'brand': c.flipped},
          fonts: {fontKey('default')},
          fontBytes: source,
        );
        await startController(bundle);
        final layerBytes = Map.of(loads);
        final (controller, _) = await startController(
          bundle,
          initialThemeId: 'brand',
        );

        expect(
          controller.themes.light.typography.fonts['brand']!.family,
          c.flippedFamily,
          reason: name,
        );
        expect(
          loads.keys,
          unorderedEquals([c.layerFamily, c.flippedFamily]),
          reason: name,
        );
        expect(loads[c.layerFamily], layerBytes[c.layerFamily], reason: name);
        final patched = c.layerFamily.endsWith('_oc')
            ? loads[c.layerFamily]!
            : loads[c.flippedFamily]!;
        final plain = c.layerFamily.endsWith('_oc')
            ? loads[c.flippedFamily]!
            : loads[c.layerFamily]!;
        expect(listEquals(plain, source), isTrue, reason: name);
        expect(listEquals(patched, source), isFalse, reason: name);
      }
    });

    test('a theme with no files registers nothing', () async {
      final loads = recordFontLoads();
      await startController(FakeThemeBundle());

      expect(loads, isEmpty);
    });

    test('a file the bundle lacks logs the pubspec line, and '
        'the theme still starts', () async {
      final loads = recordFontLoads();
      final logs = captureDebugPrint();
      final (controller, _) = await startController(
        FakeThemeBundle(themes: {'brand': fontTheme()}),
        initialThemeId: 'brand',
      );

      expect(controller.activeId, 'brand');
      expect(loads, isEmpty);
      expect(logs, contains(_missingFontLog));
    });

    test('a theme that inherits a font uses its source '
        'registration, and no file registers twice', () async {
      final loads = recordFontLoads();
      final bundle = FakeThemeBundle(
        themes: {'default': fontTheme(), 'brand': appTheme()},
        fonts: {fontKey('default')},
      );
      await startController(bundle, initialThemeId: 'brand');
      await startController(bundle);

      expect(loads, [('default/DB Heavent', 1)]);
      expect(bundle.reads[fontKey('default')], 1);
    });

    test('two themes that ship the same family name register '
        'apart', () async {
      final loads = recordFontLoads();
      final bundle = FakeThemeBundle(
        themes: {'brand': fontTheme(), 'night': fontTheme()},
        fonts: {fontKey('brand'), fontKey('night')},
      );
      await startController(bundle, initialThemeId: 'brand');
      await startController(bundle, initialThemeId: 'night');

      expect(loads, [('brand/DB Heavent', 1), ('night/DB Heavent', 1)]);
    });

    test('a font registration that fails logs, and the theme '
        'still starts', () async {
      ThemeFontLoader.load = (family, files) async =>
          throw StateError('bad font bytes');
      final logs = captureDebugPrint();
      final (controller, _) = await startController(
        FakeThemeBundle(
          themes: {'brand': fontTheme()},
          fonts: {fontKey('brand')},
        ),
        initialThemeId: 'brand',
      );

      expect(controller.activeId, 'brand');
      expect(
        logs.where((line) => line.contains('"brand/DB Heavent" failed')),
        hasLength(1),
      );
    });

    test('a file a theme lists twice registers once', () async {
      final loads = recordFontLoads();
      final (controller, _) = await startController(
        FakeThemeBundle(
          themes: {'brand': duplicateFontTheme()},
          fonts: {fontKey('brand')},
        ),
        initialThemeId: 'brand',
      );

      expect(controller.activeId, 'brand');
      expect(loads, [('brand/DB Heavent', 1)]);
    });

    test('a registration that fails, then succeeds once '
        'the theme is needed again, loads and registers it', () async {
      var attempt = 0;
      ThemeFontLoader.load = (family, files) async {
        attempt++;
        if (attempt == 1) throw StateError('bad font bytes');
      };
      final logs = captureDebugPrint();
      final bundle = FakeThemeBundle(
        themes: {'brand': fontTheme()},
        fonts: {fontKey('brand')},
      );
      final (controller, _) = await startController(
        bundle,
        initialThemeId: 'brand',
      );

      expect(controller.activeId, 'brand');
      expect(attempt, 1);
      expect(logs.where((line) => line.contains('failed')), hasLength(1));

      await controller.switchTo('default');
      await controller.switchTo('brand');

      expect(attempt, 2);
      expect(
        controller.themes.light.typography.fonts['brand']!.family,
        'brand/DB Heavent',
      );
    });

    test('a registration that keeps failing logs a '
        'warning each time the theme is needed again', () async {
      ThemeFontLoader.load = (family, files) async =>
          throw StateError('bad font bytes');
      final logs = captureDebugPrint();
      final bundle = FakeThemeBundle(
        themes: {'brand': fontTheme()},
        fonts: {fontKey('brand')},
      );
      final (controller, _) = await startController(
        bundle,
        initialThemeId: 'brand',
      );
      await controller.switchTo('default');
      await controller.switchTo('brand');

      expect(controller.activeId, 'brand');
      expect(logs.where((line) => line.contains('failed')), hasLength(2));
    });
  });

  group('Google fonts', () {
    test('each Google font loads in each weight the '
        'yaml declares for the types that use it, in normal style', () async {
      final calls = recordGoogleFonts();
      await startController(FakeThemeBundle());

      expect(calls.where((call) => call.$3 == FontStyle.normal).toSet(), {
        ('Inter', FontWeight.w400, FontStyle.normal),
        ('Inter', FontWeight.w600, FontStyle.normal),
        ('Geist', FontWeight.w600, FontStyle.normal),
        ('Geist Mono', FontWeight.w600, FontStyle.normal),
        ('Roboto Mono', FontWeight.w400, FontStyle.normal),
        ('Roboto Mono', FontWeight.w600, FontStyle.normal),
        ('Kanit', FontWeight.w400, FontStyle.normal),
        ('Kanit', FontWeight.w600, FontStyle.normal),
      });
    });

    test('a tag that names only its body font still waits for '
        "it at another type's weight, since the resolver draws every "
        "tag's body font as a fallback there", () async {
      final calls = recordGoogleFonts();
      await startController(
        FakeThemeBundle(
          themes: {
            'brand': appTheme('''
typography:
  fonts:
    xx-body: { family: "Google/Lato" }
  families:
    xx: { body: xx-body }'''),
          },
        ),
        initialThemeId: 'brand',
      );

      // Nothing else in this theme names "Lato" directly for any type, so
      // only the resolver's body-font fallback (resolver.dart `_fallback`)
      // can ask for it at header's weight.
      expect(calls, contains(('Lato', FontWeight.w600, FontStyle.normal)));
    });

    test('the wait loads each Google font in exactly the '
        'weights GoogleFontWeights.of gives, the one rule the resolver '
        'reads', () async {
      final calls = recordGoogleFonts();
      final (controller, _) = await startController(FakeThemeBundle());
      final weights = GoogleFontWeights.of(controller.themes.light.typography);

      expect(calls.toSet(), {
        for (final MapEntry(:key, value: fontWeights) in weights.entries)
          for (final weight in fontWeights)
            (key.name, weight, FontStyle.normal),
      });
    });

    test('the wait asks the normal style only, and both the patched and the '
        'plain family for a font that opts in', () async {
      final calls = <(String, FontStyle?, bool)>[];
      final saved = GoogleFontsLookup.family;
      addTearDown(() => GoogleFontsLookup.family = saved);
      GoogleFontsLookup.family =
          (name, {required weight, required style, required opticalCenter}) {
            calls.add((name, style, opticalCenter));
            return name;
          };

      await startController(
        FakeThemeBundle(
          themes: {
            'brand': appTheme('''
typography:
  fonts:
    xx-body: { family: "Google/Lato", opticalCenter: true }
    yy-body: { family: "Google/Lora" }
  families:
    xx: { body: xx-body }
    yy: { body: yy-body }'''),
          },
        ),
        initialThemeId: 'brand',
      );

      expect(calls.map((call) => call.$2).toSet(), {FontStyle.normal});
      expect(
        calls.where((call) => call.$1 == 'Lato').map((call) => call.$3).toSet(),
        {true, false},
      );
      expect(
        calls.where((call) => call.$1 == 'Lora').map((call) => call.$3),
        everyElement(isFalse),
      );
      expect(calls.map((call) => call.$1), containsAll(['Lato', 'Lora']));
    });

    test('draws each theme in its own metrics after switching between an '
        'opted-in and a plain theme of one font', () async {
      final registered = <String>[];
      GoogleFontLoader.assetManifest = () async => const _NoAssets();
      GoogleFontLoader.fetch = (url) async => Uint8List.fromList([1, 2, 3]);
      GoogleFontLoader.verify = (
        bytes, {
        required length,
        required hash,
        required patch,
      }) async => const FontCheck(passed: true);
      GoogleFontLoader.register = (family, bytes) async =>
          registered.add(family);
      final savedFamily = GoogleFontsLookup.family;
      GoogleFontsLookup.family = GoogleFontLoader.family;
      addTearDown(() {
        GoogleFontsLookup.family = savedFamily;
        GoogleFontLoader.reset();
      });
      final (controller, _) = await startController(
        FakeThemeBundle(
          themes: {
            'plain': appTheme('''
typography:
  fonts:
    inter: { family: "Google/Inter", opticalCenter: false }'''),
            'patched': appTheme('''
typography:
  fonts:
    inter: { family: "Google/Inter", opticalCenter: true }'''),
          },
        ),
        initialThemeId: 'plain',
      );
      String bodyFamily() => TypographyResolver.resolve(
        StratumTextStyle.body,
        theme: controller.themes.light,
        locale: const Locale('en'),
        windowSize: null,
        textScaler: TextScaler.noScaling,
      ).fontFamily!;
      List<String> interCopies() =>
          registered.where((family) => family.startsWith('Inter_')).toList();

      final plain = bodyFamily();
      await controller.switchTo('patched');
      final patched = bodyFamily();
      final copiesAfterB = interCopies();
      await controller.switchTo('plain');
      final plainAgain = bodyFamily();

      expect(plain, 'Inter_regular');
      expect(patched, 'Inter_regular_oc');
      expect(plainAgain, plain);
      expect(interCopies(), copiesAfterB);
      expect(
        interCopies().toSet().length,
        interCopies().length,
        reason: 'a family registered twice',
      );
    });

    test('the wait asks for no italic face', () async {
      final calls = recordGoogleFonts();
      await startController(FakeThemeBundle());

      expect(calls, isNotEmpty);
      expect(calls.map((call) => call.$3).toSet(), {FontStyle.normal});
    });

    test('preload goes on when the 3 s limit '
        'passes', () {
      fakeAsync((async) {
        recordGoogleFonts(pending: () => Completer<void>().future);
        StratumThemeController? controller;
        unawaited(
          StratumThemeController.preload(bundle: FakeThemeBundle())
              .then((value) => controller = value),
        );

        async.elapse(const Duration(milliseconds: 2999));
        expect(controller, isNull);
        async.elapse(const Duration(milliseconds: 1));
        expect(controller?.activeId, 'default');
      });
    });

    test('googleFontsTimeout sets another limit', () {
      fakeAsync((async) {
        recordGoogleFonts(pending: () => Completer<void>().future);
        StratumThemeController? controller;
        unawaited(
          StratumThemeController.preload(
            googleFontsTimeout: const Duration(seconds: 1),
            bundle: FakeThemeBundle(),
          ).then((value) => controller = value),
        );

        async.elapse(const Duration(milliseconds: 999));
        expect(controller, isNull);
        async.elapse(const Duration(milliseconds: 1));
        expect(controller, isNotNull);
      });
    });

    test('preload waits for Google fonts that finish in '
        'time', () {
      fakeAsync((async) {
        final fonts = Completer<void>();
        recordGoogleFonts(pending: () => fonts.future);
        StratumThemeController? controller;
        unawaited(
          StratumThemeController.preload(bundle: FakeThemeBundle())
              .then((value) => controller = value),
        );

        async.elapse(const Duration(milliseconds: 500));
        expect(controller, isNull);
        fonts.complete();
        async.flushMicrotasks();
        expect(controller, isNotNull);
      });
    });

    test('a Google font that fails lets preload go '
        'on', () async {
      recordGoogleFonts(
        pending: () => Future<void>.error(StateError('offline')),
      );
      final (controller, _) = await startController(FakeThemeBundle());

      expect(controller.activeId, 'default');
    });
  });

  group('the background-isolate parse', () {
    test('preload parses off the main isolate, and a broken file still '
        'throws theme_format', () async {
      final saved = ThemeParse.run;
      ThemeParse.reset();
      addTearDown(() => ThemeParse.run = saved);

      final (controller, _) = await startController(
        FakeThemeBundle(themes: {'brand': markTheme('brand-mark')}),
        initialThemeId: 'brand',
      );
      expect(
        controller.themes.light.typography.fonts.keys,
        contains('brand-mark'),
      );
      await expectLater(
        StratumThemeController.preload(
          initialThemeId: 'brand',
          bundle: FakeThemeBundle(themes: {'brand': brokenTheme()}),
        ),
        throwsA(isA<StratumThemeFormatException>()),
      );
    });
  });

  group('switchTo', () {
    test('a switch makes the theme active in '
        'one step and reports it once, after it is active', () async {
      final seen = <String>[];
      var notified = 0;
      late final StratumThemeController controller;
      controller = await StratumThemeController.preload(
        onThemeChanged: (id) => seen.add('$id ${controller.activeId}'),
        bundle: FakeThemeBundle(themes: {'brand': markTheme('brand-mark')}),
      );
      controller.addListener(() => notified++);

      await controller.switchTo('brand');

      expect(controller.activeId, 'brand');
      expect(
        controller.themes.light.typography.fonts.keys,
        contains('brand-mark'),
      );
      expect(notified, 1);
      expect(seen, ['brand brand']);
    });

    test('an unknown id throws theme_not_found with the '
        'registered ids, and nothing changes', () async {
      final (controller, changes) = await startController(
        FakeThemeBundle(themes: {'brand': appTheme()}),
      );
      var notified = 0;
      controller.addListener(() => notified++);

      await expectLater(
        controller.switchTo('nope'),
        throwsA(
          isA<StratumThemeNotFoundException>()
              .having((error) => error.id, 'id', 'nope')
              .having((error) => error.registeredIds, 'registeredIds', [
                'default',
                'brand',
              ]),
        ),
      );
      expect(controller.activeId, 'default');
      expect(changes, isEmpty);
      expect(notified, 0);
    });

    test('a theme that fails to '
        'parse throws theme_format, and the active theme stays', () async {
      final (controller, changes) = await startController(
        FakeThemeBundle(themes: {'brand': brokenTheme()}),
      );
      final before = controller.themes;
      var notified = 0;
      controller.addListener(() => notified++);

      await expectLater(
        controller.switchTo('brand'),
        throwsA(isA<StratumThemeFormatException>()),
      );
      expect(controller.activeId, 'default');
      expect(controller.themes, same(before));
      expect(changes, isEmpty);
      expect(notified, 0);
    });

    test('a switch to the active id reads '
        'nothing and reports nothing', () async {
      final bundle = FakeThemeBundle(themes: {'brand': appTheme()});
      final (controller, changes) = await startController(
        bundle,
        initialThemeId: 'brand',
      );
      final reads = Map.of(bundle.reads);
      var notified = 0;
      controller.addListener(() => notified++);

      await controller.switchTo('brand');

      expect(bundle.reads, reads);
      expect(changes, isEmpty);
      expect(notified, 0);
    });

    test('the latest of two overlapping '
        'switches wins; the first completes with no error and no '
        'callback', () async {
      final bundle = FakeThemeBundle(
        themes: {'brand': appTheme(), 'night': appTheme()},
      );
      final (controller, changes) = await startController(bundle);
      var notified = 0;
      controller.addListener(() => notified++);
      final release = bundle.hold[themeKey('brand')] = Completer<void>();

      final first = controller.switchTo('brand');
      await controller.switchTo('night');
      release.complete();
      await first;

      expect(controller.activeId, 'night');
      expect(changes, ['night']);
      expect(notified, 1);
    });

    test('a switch to the active id overtakes a switch in flight', () async {
      final bundle = FakeThemeBundle(themes: {'brand': appTheme()});
      final (controller, changes) = await startController(bundle);
      var notified = 0;
      controller.addListener(() => notified++);
      final release = bundle.hold[themeKey('brand')] = Completer<void>();

      final first = controller.switchTo('brand');
      await controller.switchTo('default');
      release.complete();
      await first;

      expect(controller.activeId, 'default');
      expect(changes, isEmpty);
      expect(notified, 0);
    });

    test('two switches to the same new id report it once', () async {
      final bundle = FakeThemeBundle(themes: {'brand': appTheme()});
      final (controller, changes) = await startController(bundle);
      var notified = 0;
      controller.addListener(() => notified++);
      final release = bundle.hold[themeKey('brand')] = Completer<void>();

      final first = controller.switchTo('brand');
      final second = controller.switchTo('brand');
      release.complete();
      await Future.wait([first, second]);

      expect(controller.activeId, 'brand');
      expect(changes, ['brand']);
      expect(notified, 1);
    });

    test('a switch that ends after dispose notifies no one', () async {
      final bundle = FakeThemeBundle(themes: {'brand': appTheme()});
      final (controller, changes) = await startController(bundle);
      final release = bundle.hold[themeKey('brand')] = Completer<void>();

      final pending = controller.switchTo('brand');
      controller.dispose();
      release.complete();
      await pending;

      expect(changes, isEmpty);
    });

    test('a switch overtaken while its own theme fails to '
        'parse completes with no error', () async {
      final bundle = FakeThemeBundle(
        themes: {'brand': brokenTheme(), 'night': appTheme()},
      );
      final (controller, changes) = await startController(bundle);
      final gate = Completer<void>();
      final saved = ThemeParse.run;
      ThemeParse.run = (base, layers) async {
        if (layers.any((layer) => layer.id == 'brand')) await gate.future;
        return saved(base, layers);
      };
      addTearDown(() => ThemeParse.run = saved);

      final first = controller.switchTo('brand');
      await pumpEventQueue();
      await controller.switchTo('night');
      gate.complete();

      await expectLater(first, completes);
      expect(controller.activeId, 'night');
      expect(changes, ['night']);
    });

    test('a switch that ends after dispose, whose theme '
        'fails to parse, completes with no error', () async {
      final bundle = FakeThemeBundle(themes: {'brand': brokenTheme()});
      final (controller, changes) = await startController(bundle);
      final gate = Completer<void>();
      final saved = ThemeParse.run;
      ThemeParse.run = (base, layers) async {
        await gate.future;
        return saved(base, layers);
      };
      addTearDown(() => ThemeParse.run = saved);

      final pending = controller.switchTo('brand');
      await pumpEventQueue();
      controller.dispose();
      gate.complete();

      await expectLater(pending, completes);
      expect(changes, isEmpty);
    });

    test('three rapid switches, only the latest wins', () async {
      final bundle = FakeThemeBundle(
        themes: {'brand': appTheme(), 'night': appTheme(), 'ocean': appTheme()},
      );
      final (controller, changes) = await startController(bundle);
      final releaseBrand = bundle.hold[themeKey('brand')] = Completer<void>();
      final releaseNight = bundle.hold[themeKey('night')] = Completer<void>();

      final first = controller.switchTo('brand');
      final second = controller.switchTo('night');
      final third = controller.switchTo('ocean');
      releaseBrand.complete();
      releaseNight.complete();
      await Future.wait([first, second, third]);

      expect(controller.activeId, 'ocean');
      expect(changes, ['ocean']);
    });

    test('switchTo called again after dispose, with no switch '
        'already in flight, does no work and throws nothing', () async {
      final bundle = FakeThemeBundle(themes: {'brand': appTheme()});
      final (controller, changes) = await startController(bundle);
      controller.dispose();

      await controller.switchTo('brand');

      expect(changes, isEmpty);
    });

    test('an unknown-id switch thrown while a '
        'different switch is in flight does not affect that in-flight '
        'switch', () async {
      final bundle = FakeThemeBundle(
        themes: {'brand': appTheme(), 'night': appTheme()},
      );
      final (controller, changes) = await startController(bundle);
      final release = bundle.hold[themeKey('brand')] = Completer<void>();

      final inFlight = controller.switchTo('brand');
      await expectLater(
        controller.switchTo('nope'),
        throwsA(isA<StratumThemeNotFoundException>()),
      );
      release.complete();
      await inFlight;

      expect(controller.activeId, 'brand');
      expect(changes, ['brand']);
    });

    test('switchTo with no onThemeChanged still '
        'completes', () async {
      final controller = await StratumThemeController.preload(
        bundle: FakeThemeBundle(themes: {'brand': appTheme()}),
      );

      await controller.switchTo('brand');

      expect(controller.activeId, 'brand');
    });

    test('a switch back reads the file again '
        'and registers no font twice', () async {
      final loads = recordFontLoads();
      final bundle = FakeThemeBundle(
        themes: {'brand': fontTheme()},
        fonts: {fontKey('brand')},
      );
      final (controller, changes) = await startController(bundle);

      await controller.switchTo('brand');
      await controller.switchTo('default');
      await controller.switchTo('brand');

      expect(bundle.reads[themeKey('brand')], 2);
      expect(bundle.reads[fontKey('brand')], 1);
      expect(loads, [('brand/DB Heavent', 1)]);
      expect(changes, ['brand', 'default', 'brand']);
    });

    test('each theme that ships the same family name draws its own '
        'file after a switch', () async {
      final loads = recordFontLoads();
      final (controller, _) = await startController(
        FakeThemeBundle(
          themes: {'brand': fontTheme(), 'night': fontTheme()},
          fonts: {fontKey('brand'), fontKey('night')},
        ),
        initialThemeId: 'brand',
      );

      await controller.switchTo('night');

      expect(loads, [('brand/DB Heavent', 1), ('night/DB Heavent', 1)]);
      expect(
        controller.themes.light.typography.fonts['brand']!.family,
        'night/DB Heavent',
      );
    });

    test('a switch waits for its Google fonts up to '
        'the limit while the current theme stays', () {
      fakeAsync((async) {
        StratumThemeController? controller;
        unawaited(
          StratumThemeController.preload(
            bundle: FakeThemeBundle(themes: {'brand': appTheme()}),
          ).then((value) => controller = value),
        );
        async.flushMicrotasks();
        recordGoogleFonts(pending: () => Completer<void>().future);
        var done = false;
        unawaited(controller!.switchTo('brand').then((_) => done = true));

        async.elapse(const Duration(milliseconds: 2999));
        expect(controller!.activeId, 'default');
        expect(done, isFalse);
        async.elapse(const Duration(milliseconds: 1));
        expect(controller!.activeId, 'brand');
        expect(done, isTrue);
      });
    });
  });

  group('a Google font face choice that changes after the theme shows', () {
    const patchedInter = FontVerticalMetrics(
      ascender: 1891,
      descender: -587,
      unitsPerEm: 2048,
    );
    setUp(PatchedFontMetrics.clear);
    tearDown(PatchedFontMetrics.clear);

    test('notifies once for patched metrics and once for a plain face that '
        'arrive late, so text resolved earlier picks its face again', () async {
      final (controller, _) = await startController(FakeThemeBundle());
      addTearDown(controller.dispose);
      var notified = 0;
      controller.addListener(() => notified++);

      PatchedFontMetrics.record('Late_regular_oc', patchedInter);
      PatchedFontMetrics.recordPlain('Late_regular');

      expect(notified, 2);
    });

    test('a disposed controller hears no later face change', () async {
      final (controller, _) = await startController(FakeThemeBundle());
      var notified = 0;
      controller
        ..addListener(() => notified++)
        ..dispose();

      PatchedFontMetrics.record('Late_regular_oc', patchedInter);

      expect(notified, 0);
    });
  });

  group('illustration art', () {
    setUp(IllustrationArtCache.reset);
    tearDown(IllustrationArtCache.reset);

    test('preload parses each named illustration for both base color sets '
        'before the start theme is active', () async {
      final (controller, _) = await startController(
        _artBundle({'brand'}),
        initialThemeId: 'brand',
      );
      final light = controller.themes.light.illustrationRoles;
      final dark = controller.themes
          .pick(dark: true, highContrast: false)
          .illustrationRoles;

      expect(light, isNot(dark));
      expect(
        IllustrationArtCache.art(_artKey('brand', 'art/mark.svg'), light),
        isNotNull,
      );
      expect(
        IllustrationArtCache.art(_artKey('brand', 'art/mark.svg'), dark),
        isNotNull,
      );
      for (final half in ['art/scene-light.svg', 'art/scene-dark.svg']) {
        expect(
          IllustrationArtCache.art(_artKey('brand', half), null),
          isNotNull,
        );
      }
    });

    test('a pair whose halves name one file reads it once', () async {
      final bundle = _ArtBundle(
        themes: {
          'brand':
              '$_schemaV22\nillustrations:\n  files:\n'
              '    scene: { light: art/same.svg, dark: art/same.svg }',
        },
        art: {
          'brand': {'art/same.svg': _markSvg},
        },
      );

      await startController(bundle, initialThemeId: 'brand');

      final key = _artKey('brand', 'art/same.svg');
      expect(bundle.reads[key], 1);
      expect(IllustrationArtCache.art(key, null), isNotNull);
    });

    test("a zip-installed start theme's art parses from the overlay "
        'bundle', () async {
      addTearDown(RemoteThemeInstaller.reset);
      final controller = await StratumThemeController.preload(
        bundle: _artBundle({}),
        initialThemeId: 'brand',
        remoteThemes: [_artZip('brand')],
      );
      addTearDown(controller.dispose);
      final single = controller.themes.light.illustrationFiles['mark']!;
      final key = (single as StratumSingleIllustrationFile).path;

      expect(key, startsWith('stratum-remote/brand/'));
      expect(
        IllustrationArtCache.art(
          key,
          controller.themes.light.illustrationRoles,
        ),
        isNotNull,
      );
    });

    test('an illustration that fails to parse never fails preload', () async {
      final logs = captureDebugPrint();
      final bundle = _ArtBundle(
        themes: {'brand': _artTheme()},
        art: {
          'brand': {..._artTexts, 'art/mark.svg': 'not an svg'},
        },
      );

      final (controller, _) = await startController(
        bundle,
        initialThemeId: 'brand',
      );

      final key = _artKey('brand', 'art/mark.svg');
      expect(controller.activeId, 'brand');
      expect(
        IllustrationArtCache.failed(
          key,
          controller.themes.light.illustrationRoles,
        ),
        isTrue,
      );
      expect(
        IllustrationArtCache.art(
          key,
          controller.themes.light.illustrationRoles,
        ),
        isNull,
      );
      expect(logs.any((line) => line.contains('illustration $key')), isTrue);
    });

    test('an illustration the bundle lacks never fails preload', () async {
      captureDebugPrint();
      final (controller, _) = await startController(
        FakeThemeBundle(themes: {'brand': _artTheme()}),
        initialThemeId: 'brand',
      );

      expect(controller.activeId, 'brand');
      expect(
        IllustrationArtCache.failed(
          _artKey('brand', 'art/mark.svg'),
          controller.themes.light.illustrationRoles,
        ),
        isTrue,
      );
    });

    test("switchTo keeps the current theme until the new theme's art is "
        'parsed', () async {
      final bundle = _artBundle({'brand'});
      final (controller, changes) = await startController(bundle);
      var notified = 0;
      controller.addListener(() => notified++);
      final release = bundle.hold[_artKey('brand', 'art/mark.svg')] =
          Completer<void>();

      final switching = controller.switchTo('brand');
      await pumpEventQueue();

      expect(controller.activeId, 'default');
      expect(notified, 0);
      release.complete();
      await switching;
      expect(controller.activeId, 'brand');
      expect(changes, ['brand']);
      expect(
        IllustrationArtCache.art(
          _artKey('brand', 'art/mark.svg'),
          controller.themes.light.illustrationRoles,
        ),
        isNotNull,
      );
    });

    test('an overtaken switch drops its art result', () async {
      final bundle = _artBundle({'brand'});
      final (controller, _) = await startController(bundle);
      final release = bundle.hold[_artKey('brand', 'art/mark.svg')] =
          Completer<void>();

      final first = controller.switchTo('brand');
      await pumpEventQueue();
      await controller.switchTo('default');
      release.complete();
      await first;

      expect(controller.activeId, 'default');
      for (final name in _artTexts.keys) {
        expect(IllustrationArtCache.sizeOf(_artKey('brand', name)), isNull);
      }
    });

    test("an overtaken switch's end keeps the art a later switch is still "
        'parsing', () async {
      final bundle = _artBundle({'brand', 'night'});
      final (controller, _) = await startController(bundle);
      final releaseBrand = bundle.hold[_artKey('brand', 'art/mark.svg')] =
          Completer<void>();
      final releaseNight = bundle.hold[_artKey('night', 'art/mark.svg')] =
          Completer<void>();

      final first = controller.switchTo('brand');
      await pumpEventQueue();
      final second = controller.switchTo('night');
      await pumpEventQueue();
      releaseBrand.complete();
      await first;
      releaseNight.complete();
      await second;

      expect(controller.activeId, 'night');
      expect(
        IllustrationArtCache.art(
          _artKey('night', 'art/mark.svg'),
          controller.themes.light.illustrationRoles,
        ),
        isNotNull,
      );
      expect(
        IllustrationArtCache.sizeOf(_artKey('brand', 'art/mark.svg')),
        isNull,
      );
    });

    test("the outgoing theme's art stays parsed until the new theme "
        'applies', () async {
      final bundle = _artBundle({'brand', 'night'});
      final (controller, _) = await startController(
        bundle,
        initialThemeId: 'brand',
      );
      final brand = _artKey('brand', 'art/mark.svg');
      final night = _artKey('night', 'art/mark.svg');
      final release = bundle.hold[night] = Completer<void>();

      final switching = controller.switchTo('night');
      await pumpEventQueue();

      final roles = controller.themes.light.illustrationRoles;
      expect(IllustrationArtCache.art(brand, roles), isNotNull);
      release.complete();
      await switching;
      expect(IllustrationArtCache.sizeOf(brand), isNull);
      expect(IllustrationArtCache.sizeOf(night), isNotNull);
    });

    test("a failed switch keeps the active theme's art", () async {
      final bundle = _ArtBundle(
        themes: {'brand': _artTheme(), 'bad': brokenTheme()},
        art: {'brand': _artTexts},
      );
      final (controller, _) = await startController(
        bundle,
        initialThemeId: 'brand',
      );

      await expectLater(
        controller.switchTo('bad'),
        throwsA(isA<StratumThemeFormatException>()),
      );

      final key = _artKey('brand', 'art/mark.svg');
      expect(
        IllustrationArtCache.art(
          key,
          controller.themes.light.illustrationRoles,
        ),
        isNotNull,
      );
    });

    test("a switch releases the replaced theme's role sets of a file both "
        'themes use', () async {
      String inked(String ink) =>
          '$_schemaV22\nillustrations:\n  roles:\n    ink: "$ink"';
      final bundle = _ArtBundle(
        themes: {
          'default':
              '$_schemaV22\nillustrations:\n  files:\n    mark: art/mark.svg',
          'brand': inked('#AA0000'),
          'night': inked('#00AA00'),
        },
        art: {
          'default': {'art/mark.svg': _markSvg},
        },
      );
      final (controller, _) = await startController(
        bundle,
        initialThemeId: 'brand',
      );
      final key = _artKey('default', 'art/mark.svg');
      final brand = controller.themes.light.illustrationRoles;
      expect(IllustrationArtCache.art(key, brand), isNotNull);

      await controller.switchTo('night');

      final night = controller.themes.light.illustrationRoles;
      expect(night, isNot(brand));
      expect(IllustrationArtCache.art(key, night), isNotNull);
      expect(IllustrationArtCache.art(key, brand), isNull);
    });

    test('dispose releases the art of the active theme and of a switch '
        'still parsing', () async {
      final bundle = _artBundle({'brand', 'night'});
      final (controller, _) = await startController(
        bundle,
        initialThemeId: 'brand',
      );
      final release = bundle.hold[_artKey('night', 'art/mark.svg')] =
          Completer<void>();

      final switching = controller.switchTo('night');
      await pumpEventQueue();
      controller.dispose();
      release.complete();
      await switching;

      for (final id in ['brand', 'night']) {
        expect(
          IllustrationArtCache.sizeOf(_artKey(id, 'art/mark.svg')),
          isNull,
        );
      }
    });

    test('a preload that fails leaves no art behind', () async {
      final saved = GoogleFontsLookup.family;
      GoogleFontsLookup.family = (
        name, {
        required weight,
        required style,
        required opticalCenter,
      }) => throw StateError('no google fonts');
      addTearDown(() => GoogleFontsLookup.family = saved);

      await expectLater(
        StratumThemeController.preload(
          initialThemeId: 'brand',
          bundle: _artBundle({'brand'}),
        ),
        throwsStateError,
      );
      await pumpEventQueue();

      expect(
        IllustrationArtCache.sizeOf(_artKey('brand', 'art/mark.svg')),
        isNull,
      );
    });

    test('switch back to an earlier theme parses its art again before it '
        'applies', () async {
      final bundle = _artBundle({'brand'});
      final (controller, _) = await startController(
        bundle,
        initialThemeId: 'brand',
      );
      final key = _artKey('brand', 'art/mark.svg');
      await controller.switchTo('default');
      expect(IllustrationArtCache.sizeOf(key), isNull);
      final release = bundle.hold[key] = Completer<void>();

      final back = controller.switchTo('brand');
      await pumpEventQueue();

      expect(controller.activeId, 'default');
      expect(IllustrationArtCache.sizeOf(key), isNull);
      release.complete();
      await back;
      expect(controller.activeId, 'brand');
      expect(bundle.reads[key], 2);
      expect(
        IllustrationArtCache.art(
          key,
          controller.themes.light.illustrationRoles,
        ),
        isNotNull,
      );
    });
  });

  group('the package default theme read alone', () {
    test('reads the package default file and no app theme file', () async {
      final bundle = FakeThemeBundle(
        themes: {
          'default': markTheme('app-mark'),
          'brand': markTheme('brand-mark'),
        },
      );

      final themes = await StratumThemeController.packageDefaultThemes(
        bundle: bundle,
      );

      expect(themes.light.typography.fonts.keys, contains('inter'));
      expect(
        themes.light.typography.fonts.keys,
        isNot(anyOf(contains('app-mark'), contains('brand-mark'))),
      );
      expect(bundle.reads.keys, [packageDefaultKey]);
    });

    test('registers no font file', () async {
      final loads = recordFontLoads();

      await StratumThemeController.packageDefaultThemes(
        bundle: FakeThemeBundle(themes: {'default': fontTheme()}),
      );

      expect(loads, isEmpty);
    });
  });
}
