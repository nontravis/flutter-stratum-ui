import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/themes/config/format_error.dart';
import 'package:flutter_stratum_ui/src/themes/config/illustration_file.dart';
import 'package:flutter_stratum_ui/src/themes/config/pipeline/parse_values.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_art_cache.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_roles.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme_error_code.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme_installer.dart';
import 'package:flutter_stratum_ui/src/themes/theme_controller.dart';
import 'package:flutter_stratum_ui/src/themes/theme_font_loader.dart';
import 'package:flutter_stratum_ui/src/themes/theme_parse.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_font_loader.dart';
import 'package:flutter_stratum_ui/src/themes/typography/google_fonts_lookup.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'remote_fakes.dart';
import 'remote_test_zip.dart';
import 'support/svg_dash_variants.dart';
import 'support/svg_hang_variants.dart';
import 'support/svg_reference_variants.dart';

const _font = '''
typography:
  fonts:
    brand: { family: Prompt, files: [fonts/Prompt-Regular.ttf] }''';

const _old = 'old-mark: { family: old-mark }';
const _new = 'new-mark: { family: new-mark }';

/// Holds the parse of every switch to a bundled id (no remote `<id>@<gen>`
/// layer) until the returned completer completes; install parses run.
Completer<void> _holdSwitchParse() {
  final hold = Completer<void>();
  ThemeParse.run = (base, layers) async {
    if (layers.every((layer) => !layer.id.contains('@'))) await hold.future;
    return parseThemeValues(
      base: base,
      layers: layers,
      googleFontExists: (name) => GoogleFontsLookup.exists(name),
    );
  };
  return hold;
}

String _mark(String mark) =>
    'typography:\n  fonts:\n    $mark: { family: $mark }';

StratumRemoteTheme _zip(String id, {String body = _font}) => remoteTheme(
  id,
  body: body,
  files: {
    'fonts/Prompt-Regular.ttf': [1, 2, 3],
  },
);

const _artBody = 'illustrations:\n  files:\n    mark: art/mark.svg';

const _markSvg =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 30 10" width="30" '
    'height="10"><rect width="10" height="10" fill="#000000"/></svg>';

StratumRemoteTheme _artZip(String id, {String svg = _markSvg}) => remoteTheme(
  id,
  schemaLine: r'$schema: stratum-theme/v2.2.0',
  body: _artBody,
  files: {'art/mark.svg': utf8.encode(svg)},
);

/// A zip of [id] that names the art `mark` and one font, so an install of it
/// waits on a font load while the art parses.
StratumRemoteTheme _artFontZip(String id) => remoteTheme(
  id,
  schemaLine: r'$schema: stratum-theme/v2.2.0',
  body: '$_font\n$_artBody',
  files: {
    'fonts/Prompt-Regular.ttf': [1, 2, 3],
    'art/mark.svg': utf8.encode(_markSvg),
  },
);

/// The asset key of the single illustration `mark` on screen.
String _markKey(StratumThemeController controller) =>
    (controller.themes.light.illustrationFiles['mark']!
            as StratumSingleIllustrationFile)
        .path;

StratumIllustrationRoles _roles(StratumThemeController controller) =>
    controller.themes.light.illustrationRoles;

Future<(StratumThemeController, List<String>)> _start(
  RemoteFakeBundle bundle, {
  String? initialThemeId,
}) async {
  final changes = <String>[];
  final controller = await StratumThemeController.preload(
    initialThemeId: initialThemeId,
    onThemeChanged: changes.add,
    bundle: bundle,
  );
  addTearDown(controller.dispose);
  return (controller, changes);
}

Iterable<String> _fontKeys(StratumThemeController controller) =>
    controller.themes.light.typography.fonts.keys;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<(String, int)> loads;
  setUp(() {
    useSyncParse();
    loads = recordRemoteFontLoads();
    recordRemoteGoogleFonts();
    IllustrationArtCache.reset();
  });
  tearDown(IllustrationArtCache.reset);

  test("loads a zip theme's Google font through the package loader", () async {
    GoogleFontsLookup.family = GoogleFontLoader.family;
    GoogleFontsLookup.pending = GoogleFontLoader.pending;
    GoogleFontsLookup.exists = (name) => GoogleFonts.asMap().containsKey(name);
    addTearDown(GoogleFontLoader.reset);
    final fetched = <Uri>[];
    GoogleFontLoader.fetch = (url) async {
      fetched.add(url);
      return Uint8List(0);
    };
    GoogleFontLoader.register = (family, bytes) async {};
    final (controller, _) = await _start(RemoteFakeBundle());

    await controller.install(
      _zip(
        'brand',
        body:
            'typography:\n  fonts:\n    brand: { family: Google/Prompt }'
            '\n  families:\n    default: { body: brand }',
      ),
    );
    await controller.switchTo('brand');

    final promptUrls = GoogleFontsLite.fontsMap['Prompt']!.values
        .map((file) => Uri.parse(file.url))
        .toSet();
    expect(fetched.any(promptUrls.contains), isTrue, reason: '$fetched');
  });

  test('an install of a new id registers '
      'with no repaint and no callback; a switch shows its fonts', () async {
    final (controller, changes) = await _start(RemoteFakeBundle());
    var notified = 0;
    controller.addListener(() => notified++);

    await controller.install(_zip('brand'));

    expect(controller.themeIds, ['default', 'brand']);
    expect(controller.activeId, 'default');
    expect(notified, 0);
    expect(changes, isEmpty);
    expect(loads, isEmpty);

    await controller.switchTo('brand');

    expect(changes, ['brand']);
    expect(loads, [('brand@1/Prompt', 1)]);
  });

  test('a re-install of the active id repaints once '
      'in one step, with no theme-change callback', () async {
    final (controller, changes) = await _start(RemoteFakeBundle());
    await controller.install(
      _zip('brand', body: '$_font\n    old-mark: { family: old-mark }'),
    );
    await controller.switchTo('brand');
    var notified = 0;
    controller.addListener(() => notified++);

    await controller.install(
      _zip('brand', body: '$_font\n    new-mark: { family: new-mark }'),
    );

    expect(notified, 1);
    expect(changes, ['brand']);
    expect(_fontKeys(controller), contains('new-mark'));
    expect(_fontKeys(controller), isNot(contains('old-mark')));
    expect(loads, [('brand@1/Prompt', 1), ('brand@2/Prompt', 1)]);
  });

  test('a failing install of the active id '
      'changes nothing', () async {
    final (controller, _) = await _start(RemoteFakeBundle());
    await controller.install(_zip('brand'));
    await controller.switchTo('brand');
    final before = controller.themes;
    var notified = 0;
    controller.addListener(() => notified++);
    final junk = Uint8List.fromList([1, 2, 3, 4]);

    await expectLater(
      controller.install(
        StratumRemoteTheme(
          id: 'brand',
          bytes: junk,
          checksum: checksumOf(junk),
        ),
      ),
      throwsA(
        isA<StratumRemoteThemeException>().having(
          (e) => e.code,
          'code',
          StratumRemoteThemeErrorCode.invalidArchive,
        ),
      ),
    );

    expect(controller.themes, same(before));
    expect(notified, 0);
    expect(controller.remoteBundle.holds('stratum-remote/brand/1'), isTrue);
  });

  test('an install whose svg holds a negative dash value changes nothing and '
      'caches no art', () async {
    final (controller, _) = await _start(RemoteFakeBundle());
    await controller.install(_artZip('brand'));
    await controller.switchTo('brand');
    final before = controller.themes;
    final ids = controller.themeIds.toList();
    final roles = _roles(controller);
    expect(_markKey(controller), endsWith('brand/1/art/mark.svg'));
    var notified = 0;
    controller.addListener(() => notified++);
    final hostile = svgDashVariants()
        .firstWhere((variant) => variant.name == 'dash 1 -1 on a line')
        .svg;

    await expectLater(
      controller.install(_artZip('brand', svg: hostile)),
      throwsA(
        isA<StratumRemoteThemeException>().having(
          (e) => e.code,
          'code',
          StratumRemoteThemeErrorCode.unsafeSvg,
        ),
      ),
    );

    expect(controller.themes, same(before));
    expect(notified, 0);
    expect(controller.themeIds, ids);
    for (final generation in [2, 3]) {
      final key = 'stratum-remote/brand/$generation/art/mark.svg';
      expect(IllustrationArtCache.art(key, roles), isNull);
      expect(IllustrationArtCache.sizeOf(key), isNull);
      expect(IllustrationArtCache.failed(key, roles), isFalse);
    }
  });

  test('an install whose svg references expand past the cap changes nothing '
      'and caches no art', () async {
    final (controller, _) = await _start(RemoteFakeBundle());
    await controller.install(_artZip('brand'));
    await controller.switchTo('brand');
    final before = controller.themes;
    final ids = controller.themeIds.toList();
    final roles = _roles(controller);
    expect(_markKey(controller), endsWith('brand/1/art/mark.svg'));
    var notified = 0;
    controller.addListener(() => notified++);
    final hostile = svgReferenceVariants()
        .firstWhere((variant) => variant.name == 'nested fan-out 1000 x 9^3')
        .svg;

    await expectLater(
      controller.install(_artZip('brand', svg: hostile)),
      throwsA(
        isA<StratumRemoteThemeException>().having(
          (e) => e.code,
          'code',
          StratumRemoteThemeErrorCode.unsafeSvg,
        ),
      ),
    );

    expect(controller.themes, same(before));
    expect(notified, 0);
    expect(controller.themeIds, ids);
    for (final generation in [2, 3]) {
      final key = 'stratum-remote/brand/$generation/art/mark.svg';
      expect(IllustrationArtCache.art(key, roles), isNull);
      expect(IllustrationArtCache.sizeOf(key), isNull);
      expect(IllustrationArtCache.failed(key, roles), isFalse);
    }
  });

  test('an install whose svg holds a transform the renderer cannot read '
      'changes nothing and caches no art', () async {
    final (controller, _) = await _start(RemoteFakeBundle());
    await controller.install(_artZip('brand'));
    await controller.switchTo('brand');
    final before = controller.themes;
    final ids = controller.themeIds.toList();
    final roles = _roles(controller);
    expect(_markKey(controller), endsWith('brand/1/art/mark.svg'));
    var notified = 0;
    controller.addListener(() => notified++);
    final hostile = svgHangVariants()
        .firstWhere(
          (variant) =>
              variant.name ==
              'a group transform of 24 spaced items and a stray name',
        )
        .svg;

    await expectLater(
      controller.install(_artZip('brand', svg: hostile)),
      throwsA(
        isA<StratumRemoteThemeException>().having(
          (e) => e.code,
          'code',
          StratumRemoteThemeErrorCode.unsafeSvg,
        ),
      ),
    );

    expect(controller.themes, same(before));
    expect(notified, 0);
    expect(controller.themeIds, ids);
    for (final generation in [2, 3]) {
      final key = 'stratum-remote/brand/$generation/art/mark.svg';
      expect(IllustrationArtCache.art(key, roles), isNull);
      expect(IllustrationArtCache.sizeOf(key), isNull);
      expect(IllustrationArtCache.failed(key, roles), isFalse);
    }
  });

  test('a checksum mismatch adds no theme', () async {
    final (controller, _) = await _start(RemoteFakeBundle());
    final good = _zip('brand');

    await expectLater(
      controller.install(
        StratumRemoteTheme(
          id: 'brand',
          bytes: good.bytes,
          checksum: checksumOf([0]),
        ),
      ),
      throwsA(
        isA<StratumRemoteThemeException>().having(
          (e) => e.code,
          'code',
          StratumRemoteThemeErrorCode.checksumMismatch,
        ),
      ),
    );

    expect(controller.themeIds, ['default']);
  });

  test('a zip named default is refused and default stays', () async {
    final (controller, _) = await _start(RemoteFakeBundle());
    final before = controller.themes;

    await expectLater(
      controller.install(_zip('default')),
      throwsA(
        isA<StratumRemoteThemeException>().having(
          (e) => e.code,
          'code',
          StratumRemoteThemeErrorCode.invalidId,
        ),
      ),
    );

    expect(controller.themes, same(before));
    expect(controller.themeIds, ['default']);
  });

  test('a zip replaces a bundled id for the run, and '
      'the bundled theme comes back at a start with no zip', () async {
    final bundle = RemoteFakeBundle(
      themes: {'brand': '$remoteSchemaLine\n${_mark('bundled-mark')}'},
    );
    final (controller, _) = await _start(bundle);

    await controller.install(_zip('brand', body: _mark('zip-mark')));
    await controller.switchTo('brand');

    expect(controller.themeIds, ['default', 'brand']);
    expect(_fontKeys(controller), contains('zip-mark'));
    expect(_fontKeys(controller), isNot(contains('bundled-mark')));

    final (fresh, _) = await _start(bundle, initialThemeId: 'brand');
    expect(_fontKeys(fresh), contains('bundled-mark'));
  });

  test('a switch that starts before an install of the active '
      'id swaps drops the swap and keeps the registration', () async {
    final (controller, changes) = await _start(RemoteFakeBundle());
    await controller.install(_zip('brand'));
    await controller.switchTo('brand');
    final hold = Completer<void>();
    ThemeFontLoader.load = (family, files) =>
        family == 'brand@2/Prompt' ? hold.future : Future<void>.value();

    final installing = controller.install(
      _zip('brand', body: '$_font\n    new-mark: { family: new-mark }'),
    );
    await pumpEventQueue();
    await controller.switchTo('default');
    hold.complete();
    await installing;

    expect(controller.activeId, 'default');
    expect(changes, ['brand', 'default']);
    await controller.switchTo('brand');
    expect(_fontKeys(controller), contains('new-mark'));
  });

  test('an earlier generation leaves memory once no theme on screen '
      "uses it, and stays through the new install's font load", () async {
    final (controller, _) = await _start(RemoteFakeBundle());
    final overlay = controller.remoteBundle;

    await controller.install(_zip('brand'));
    await controller.install(_zip('brand'));
    expect(overlay.holds('stratum-remote/brand/1'), isFalse);
    expect(overlay.holds('stratum-remote/brand/2'), isTrue);

    await controller.switchTo('brand');
    final hold = Completer<void>();
    ThemeFontLoader.load = (family, files) =>
        family == 'brand@3/Prompt' ? hold.future : Future<void>.value();
    final installing = controller.install(_zip('brand'));
    await pumpEventQueue();
    expect(overlay.holds('stratum-remote/brand/2'), isTrue);

    hold.complete();
    await installing;
    expect(overlay.holds('stratum-remote/brand/2'), isFalse);
    expect(overlay.holds('stratum-remote/brand/3'), isTrue);
  });

  test('a switch to the active id before its install '
      'registers changes nothing, and the install swaps', () async {
    final (controller, changes) = await _start(RemoteFakeBundle());
    await controller.install(_zip('brand', body: '$_font\n    $_old'));
    await controller.switchTo('brand');
    final parseHold = Completer<void>();
    ThemeParse.run = (base, layers) async {
      await parseHold.future;
      return parseThemeValues(
        base: base,
        layers: layers,
        googleFontExists: (name) => GoogleFontsLookup.exists(name),
      );
    };
    var notified = 0;
    controller.addListener(() => notified++);

    final installing = controller.install(
      _zip('brand', body: '$_font\n    $_new'),
    );
    await pumpEventQueue();
    await controller.switchTo('brand');
    expect(notified, 0);
    parseHold.complete();
    await installing;

    expect(_fontKeys(controller), contains('new-mark'));
    expect(notified, 1);
    expect(changes, ['brand']);
  });

  test('a switch to the active id after its install '
      'registers lands it and completes once it is on screen, and the '
      "install's swap drops, when the install's fonts finish first", () async {
    final (controller, changes) = await _start(RemoteFakeBundle());
    await controller.install(_zip('brand', body: '$_font\n    $_old'));
    await controller.switchTo('brand');
    final hold = Completer<void>();
    ThemeFontLoader.load = (family, files) =>
        family == 'brand@2/Prompt' ? hold.future : Future<void>.value();
    var notified = 0;
    controller.addListener(() => notified++);

    final installing = controller.install(
      _zip('brand', body: '$_font\n    $_new'),
    );
    await pumpEventQueue();
    var switched = false;
    final switching = controller.switchTo('brand').then((_) => switched = true);
    await pumpEventQueue();
    expect(switched, isFalse);
    hold.complete();
    await installing;
    await switching;

    expect(_fontKeys(controller), contains('new-mark'));
    expect(_fontKeys(controller), isNot(contains('old-mark')));
    expect(notified, 1);
    expect(changes, ['brand']);
  });

  test('a switch to the active id after its install '
      "registers lands it, and the install's swap of the folder on screen "
      'drops, when the switch finishes first', () async {
    final (controller, changes) = await _start(RemoteFakeBundle());
    await controller.install(_zip('brand', body: '$_font\n    $_old'));
    await controller.switchTo('brand');
    final pending = <Completer<void>>[];
    GoogleFontsLookup.pending = () {
      final wait = Completer<void>();
      pending.add(wait);
      return wait.future;
    };
    var notified = 0;
    controller.addListener(() => notified++);

    final installing = controller.install(
      _zip(
        'brand',
        body:
            'typography:\n  fonts:\n    brand: { family: Google/Prompt }'
            '\n    $_new',
      ),
    );
    await pumpEventQueue();
    final switching = controller.switchTo('brand');
    await pumpEventQueue();
    expect(pending, hasLength(2));
    pending[1].complete();
    await switching;
    expect(_fontKeys(controller), contains('new-mark'));
    expect(notified, 1);
    pending[0].complete();
    await installing;

    expect(_fontKeys(controller), contains('new-mark'));
    expect(notified, 1);
    expect(changes, ['brand']);
  });

  test('a switch to the active id that '
      'overtakes a switch away lands the install whose swap dropped, with '
      'one repaint and no callback', () async {
    final (controller, changes) = await _start(RemoteFakeBundle());
    await controller.install(_zip('brand', body: '$_font\n    $_old'));
    await controller.switchTo('brand');
    final fontHold = Completer<void>();
    ThemeFontLoader.load = (family, files) =>
        family == 'brand@2/Prompt' ? fontHold.future : Future<void>.value();
    final parseHold = _holdSwitchParse();
    var notified = 0;
    controller.addListener(() => notified++);

    final installing = controller.install(
      _zip('brand', body: '$_font\n    $_new'),
    );
    await pumpEventQueue();
    final switching = controller.switchTo('default');
    await pumpEventQueue();
    fontHold.complete();
    await installing;
    expect(_fontKeys(controller), contains('old-mark'));
    expect(notified, 0);

    await controller.switchTo('brand');

    expect(controller.activeId, 'brand');
    expect(_fontKeys(controller), contains('new-mark'));
    expect(_fontKeys(controller), isNot(contains('old-mark')));
    expect(notified, 1);
    expect(changes, ['brand']);
    parseHold.complete();
    await switching;
    await controller.switchTo('brand');
    expect(controller.activeId, 'brand');
    expect(notified, 1);
    expect(changes, ['brand']);
  });

  test('a switch away that fails after an '
      "active-id install's swap dropped lands the install, with one repaint "
      'and no callback', () async {
    final (controller, changes) = await _start(
      RemoteFakeBundle(
        themes: {'night': '$remoteSchemaLine\nspcae:\n  md: 12'},
      ),
    );
    await controller.install(_zip('brand', body: '$_font\n    $_old'));
    await controller.switchTo('brand');
    final fontHold = Completer<void>();
    ThemeFontLoader.load = (family, files) =>
        family == 'brand@2/Prompt' ? fontHold.future : Future<void>.value();
    final parseHold = _holdSwitchParse();
    var notified = 0;
    controller.addListener(() => notified++);

    final installing = controller.install(
      _zip('brand', body: '$_font\n    $_new'),
    );
    await pumpEventQueue();
    final switching = controller.switchTo('night');
    await pumpEventQueue();
    fontHold.complete();
    await installing;
    expect(notified, 0);
    parseHold.complete();
    await expectLater(switching, throwsA(isA<StratumThemeFormatException>()));
    await pumpEventQueue();

    expect(controller.activeId, 'brand');
    expect(_fontKeys(controller), contains('new-mark'));
    expect(_fontKeys(controller), isNot(contains('old-mark')));
    expect(notified, 1);
    expect(changes, ['brand']);
  });

  test('a theme file holding a byte that is not UTF-8 '
      'is refused as theme_format at that byte, and nothing changes', () async {
    final (controller, changes) = await _start(RemoteFakeBundle());
    final before = controller.themes;
    var notified = 0;
    controller.addListener(() => notified++);

    await expectLater(
      controller.install(latin1Theme('brand')),
      throwsA(
        isA<StratumRemoteThemeException>()
            .having(
              (e) => e.code,
              'code',
              StratumRemoteThemeErrorCode.themeFormat,
            )
            .having(
              (e) => e.message,
              'message',
              'the theme file has 1 problem(s)',
            )
            .having((e) => e.formatException?.errors, 'errors', [
              const StratumThemeFormatError(
                code: StratumThemeErrorCode.yamlSyntax,
                source: 'brand@1',
                path: '',
                message: 'not valid UTF-8 text',
                line: 2,
                column: 7,
              ),
            ]),
      ),
    );

    expect(controller.themeIds, ['default']);
    expect(controller.themes, same(before));
    expect(notified, 0);
    expect(changes, isEmpty);
  });

  test('a later call registered first, so the '
      'earlier call registers nothing and completes with no error', () async {
    final (controller, _) = await _start(RemoteFakeBundle());
    final holds = <Completer<void>>[];
    ThemeParse.run = (base, layers) async {
      final hold = Completer<void>();
      holds.add(hold);
      await hold.future;
      return parseThemeValues(
        base: base,
        layers: layers,
        googleFontExists: (name) => GoogleFontsLookup.exists(name),
      );
    };

    final first = controller.install(_zip('brand', body: _mark('first')));
    final second = controller.install(_zip('brand', body: _mark('second')));
    await pumpEventQueue();
    holds[1].complete();
    await second;
    holds[0].complete();
    await expectLater(first, completes);
    useSyncParse();
    await controller.switchTo('brand');

    expect(_fontKeys(controller), contains('second'));
    expect(_fontKeys(controller), isNot(contains('first')));
    expect(controller.remoteBundle.holds('stratum-remote/brand/1'), isFalse);
    expect(controller.remoteBundle.holds('stratum-remote/brand/2'), isTrue);
  });

  test('a later install call that fails leaves '
      'an earlier call free to register', () async {
    final (controller, _) = await _start(RemoteFakeBundle());
    final hold = Completer<void>();
    ThemeParse.run = (base, layers) async {
      await hold.future;
      return parseThemeValues(
        base: base,
        layers: layers,
        googleFontExists: (name) => GoogleFontsLookup.exists(name),
      );
    };

    final first = controller.install(_zip('brand', body: _mark('first')));
    final good = _zip('brand');
    await expectLater(
      controller.install(
        StratumRemoteTheme(
          id: 'brand',
          bytes: good.bytes,
          checksum: checksumOf([0]),
        ),
      ),
      throwsA(isA<StratumRemoteThemeException>()),
    );
    hold.complete();
    await first;
    useSyncParse();
    await controller.switchTo('brand');

    expect(_fontKeys(controller), contains('first'));
  });

  test('of two overlapping installs of the active '
      'id, the earlier one whose fonts finish last never swaps over the '
      'later one', () async {
    final (controller, changes) = await _start(RemoteFakeBundle());
    await controller.install(_zip('brand', body: _mark('old')));
    await controller.switchTo('brand');
    final hold = Completer<void>();
    ThemeFontLoader.load = (family, files) =>
        family == 'brand@2/Prompt' ? hold.future : Future<void>.value();
    var notified = 0;
    controller.addListener(() => notified++);

    final earlier = controller.install(
      _zip('brand', body: '$_font\n    first: { family: first }'),
    );
    await pumpEventQueue();
    await controller.install(_zip('brand', body: _mark('second')));
    hold.complete();
    await earlier;

    expect(_fontKeys(controller), contains('second'));
    expect(_fontKeys(controller), isNot(contains('first')));
    expect(notified, 1);
    expect(changes, ['brand']);
  });

  test('themeIds list default, then bundled and installed ids '
      'together in alphabetical order', () async {
    final (controller, _) = await _start(
      RemoteFakeBundle(
        themes: {
          'night': '$remoteSchemaLine\nname: night',
          'apple': '$remoteSchemaLine\nname: apple',
        },
      ),
    );

    await controller.install(_zip('zeta'));
    await controller.install(_zip('brand'));

    expect(controller.themeIds, ['default', 'apple', 'brand', 'night', 'zeta']);
  });

  test('an install of X that finishes while a '
      'switch to X is in flight lands the newest generation in one step, '
      'with one theme-change callback', () async {
    final (controller, changes) = await _start(RemoteFakeBundle());
    final overlay = controller.remoteBundle;
    await controller.install(
      _zip('brand', body: '$_font\n    old-mark: { family: old-mark }'),
    );
    final hold = Completer<void>();
    ThemeFontLoader.load = (family, files) =>
        family == 'brand@1/Prompt' ? hold.future : Future<void>.value();
    var notified = 0;
    controller.addListener(() => notified++);

    final switching = controller.switchTo('brand');
    await pumpEventQueue();
    await controller.install(
      _zip('brand', body: '$_font\n    new-mark: { family: new-mark }'),
    );

    expect(controller.activeId, 'brand');
    expect(_fontKeys(controller), contains('new-mark'));
    expect(_fontKeys(controller), isNot(contains('old-mark')));
    expect(changes, ['brand']);
    expect(notified, 1);

    hold.complete();
    await switching;
    expect(changes, ['brand']);
    expect(notified, 1);
    expect(overlay.holds('stratum-remote/brand/1'), isFalse);
    expect(overlay.holds('stratum-remote/brand/2'), isTrue);
  });

  test('the generation on screen stays in memory '
      'while a switch away loads, after the registry moved on', () async {
    final (controller, _) = await _start(RemoteFakeBundle());
    final overlay = controller.remoteBundle;
    await controller.install(_zip('brand'));
    await controller.switchTo('brand');
    final fontHold = Completer<void>();
    ThemeFontLoader.load = (family, files) =>
        family == 'brand@2/Prompt' ? fontHold.future : Future<void>.value();

    final installing = controller.install(_zip('brand'));
    await pumpEventQueue();
    final parseHold = Completer<void>();
    ThemeParse.run = (base, layers) async {
      await parseHold.future;
      return parseThemeValues(
        base: base,
        layers: layers,
        googleFontExists: (name) => GoogleFontsLookup.exists(name),
      );
    };
    final switching = controller.switchTo('default');
    await pumpEventQueue();
    fontHold.complete();
    await installing;

    expect(controller.activeId, 'brand');
    expect(overlay.holds('stratum-remote/brand/1'), isTrue);
    expect(overlay.holds('stratum-remote/brand/2'), isTrue);

    parseHold.complete();
    await switching;
    expect(controller.activeId, 'default');
    expect(overlay.holds('stratum-remote/brand/1'), isFalse);
    expect(overlay.holds('stratum-remote/brand/2'), isTrue);
  });

  test('a switch to another id that starts '
      'before an active-id install swaps drops the swap, with one repaint '
      'when the switch lands', () async {
    final changes = <String>[];
    final controller = await StratumThemeController.preload(
      onThemeChanged: changes.add,
      bundle: RemoteFakeBundle(),
    );
    addTearDown(controller.dispose);
    await controller.install(_zip('brand'));
    await controller.switchTo('brand');
    changes.clear();
    final parseHold = Completer<void>();
    ThemeParse.run = (base, layers) async {
      // Holds the switch's parse (no remote `<id>@<gen>` layer), not the
      // install's own prepare parse.
      if (layers.every((layer) => !layer.id.contains('@'))) {
        await parseHold.future;
      }
      return parseThemeValues(
        base: base,
        layers: layers,
        googleFontExists: (name) => GoogleFontsLookup.exists(name),
      );
    };
    final switching = controller.switchTo('default');
    await pumpEventQueue();
    var notified = 0;
    controller.addListener(() => notified++);
    final before = controller.themes;

    final installing = controller.install(_zip('brand'));
    await pumpEventQueue();
    await installing;

    expect(controller.activeId, 'brand');
    expect(controller.themes, same(before));
    expect(notified, 0);
    expect(changes, isEmpty);

    parseHold.complete();
    await switching;
    expect(controller.activeId, 'default');
    expect(notified, 1);
    expect(changes, ['default']);
  });

  test('a switch away that fails to parse '
      'while an active-id install loads does not strand the install off '
      'screen', () async {
    final changes = <String>[];
    final controller = await StratumThemeController.preload(
      onThemeChanged: changes.add,
      bundle: RemoteFakeBundle(
        themes: {'night': '$remoteSchemaLine\nspcae:\n  md: 12'},
      ),
    );
    addTearDown(controller.dispose);
    await controller.install(
      _zip('brand', body: '$_font\n    old-mark: { family: old-mark }'),
    );
    await controller.switchTo('brand');
    changes.clear();
    final fontHold = Completer<void>();
    ThemeFontLoader.load = (family, files) =>
        family == 'brand@2/Prompt' ? fontHold.future : Future<void>.value();
    var notified = 0;
    controller.addListener(() => notified++);

    final installing = controller.install(
      _zip('brand', body: '$_font\n    new-mark: { family: new-mark }'),
    );
    await pumpEventQueue();
    await expectLater(
      controller.switchTo('night'),
      throwsA(isA<StratumThemeFormatException>()),
    );
    fontHold.complete();
    await installing;
    await pumpEventQueue();

    expect(controller.activeId, 'brand');
    expect(_fontKeys(controller), contains('new-mark'));
    expect(_fontKeys(controller), isNot(contains('old-mark')));
    expect(notified, 1);
    expect(changes, isEmpty);
  });

  group('illustration art of an install of the on-screen id', () {
    test(
      'installing the on-screen id parses its art before the swap',
      () async {
        final (controller, _) = await _start(RemoteFakeBundle());
        await controller.install(_artZip('brand'));
        await controller.switchTo('brand');
        final firstKey = _markKey(controller);
        final atSwap = <Object?>[];
        controller.addListener(() {
          atSwap.add(
            IllustrationArtCache.art(_markKey(controller), _roles(controller)),
          );
        });

        await controller.install(_artZip('brand'));

        final key = _markKey(controller);
        expect(key, isNot(firstKey));
        expect(atSwap, hasLength(1));
        expect(atSwap.single, isNotNull);
        expect(IllustrationArtCache.art(key, _roles(controller)), isNotNull);
      },
    );

    test("installing the on-screen id releases the replaced theme's art "
        'after the swap', () async {
      final (controller, _) = await _start(RemoteFakeBundle());
      await controller.install(_artZip('brand'));
      await controller.switchTo('brand');
      final oldKey = _markKey(controller);
      final oldRoles = _roles(controller);
      expect(IllustrationArtCache.art(oldKey, oldRoles), isNotNull);

      await controller.install(_artZip('brand'));

      expect(IllustrationArtCache.art(oldKey, oldRoles), isNull);
      expect(IllustrationArtCache.sizeOf(oldKey), isNull);
    });

    test('a path with spaces parses from the overlay bundle', () async {
      const name = 'art/my mark.svg';
      final (controller, _) = await _start(RemoteFakeBundle());

      await controller.install(
        remoteTheme(
          'brand',
          schemaLine: r'$schema: stratum-theme/v2.2.0',
          body: 'illustrations:\n  files:\n    mark: "$name"',
          files: {name: utf8.encode(_markSvg)},
        ),
      );
      await controller.switchTo('brand');

      final key = _markKey(controller);
      expect(key, endsWith(name));
      expect(IllustrationArtCache.art(key, _roles(controller)), isNotNull);
    });

    test('a non-ASCII illustration path is refused as an unsafe entry path '
        'and registers nothing', () async {
      const name = 'art/café.svg';
      final (controller, _) = await _start(RemoteFakeBundle());

      await expectLater(
        controller.install(
          remoteTheme(
            'brand',
            schemaLine: r'$schema: stratum-theme/v2.2.0',
            body: 'illustrations:\n  files:\n    mark: "$name"',
            files: {name: utf8.encode(_markSvg)},
          ),
        ),
        throwsA(
          isA<StratumRemoteThemeException>().having(
            (e) => e.code,
            'code',
            StratumRemoteThemeErrorCode.unsafeEntryPath,
          ),
        ),
      );

      expect(controller.themeIds, ['default']);
    });

    test('a dropped swap releases the art the install parsed and keeps the '
        'art on screen', () async {
      final (controller, _) = await _start(RemoteFakeBundle());
      await controller.install(_artZip('brand'));
      await controller.switchTo('brand');
      final onScreen = _markKey(controller);
      final switchHold = _holdSwitchParse();
      final switching = controller.switchTo('default');
      await pumpEventQueue();
      final fontHold = Completer<void>();
      ThemeFontLoader.load = (family, files) =>
          family == 'brand@2/Prompt' ? fontHold.future : Future<void>.value();

      final installing = controller.install(_artFontZip('brand'));
      await pumpEventQueue();
      const dropped = 'stratum-remote/brand/2/art/mark.svg';
      expect(IllustrationArtCache.sizeOf(dropped), isNotNull);
      fontHold.complete();
      await installing;

      expect(controller.activeId, 'brand');
      expect(IllustrationArtCache.sizeOf(dropped), isNull);
      expect(IllustrationArtCache.sizeOf(onScreen), isNotNull);
      switchHold.complete();
      await switching;
    });

    test(
      'a dispose while an install waits releases the art it parsed',
      () async {
        final controller = await StratumThemeController.preload(
          bundle: RemoteFakeBundle(),
        );
        await controller.install(_artZip('brand'));
        await controller.switchTo('brand');
        final onScreen = _markKey(controller);
        final fontHold = Completer<void>();
        ThemeFontLoader.load = (family, files) =>
            family == 'brand@2/Prompt' ? fontHold.future : Future<void>.value();

        final installing = controller.install(_artFontZip('brand'));
        await pumpEventQueue();
        const parsed = 'stratum-remote/brand/2/art/mark.svg';
        expect(IllustrationArtCache.sizeOf(parsed), isNotNull);
        controller.dispose();
        fontHold.complete();
        await installing;

        expect(IllustrationArtCache.sizeOf(parsed), isNull);
        expect(IllustrationArtCache.sizeOf(onScreen), isNull);
      },
    );

    test('a rule-passing file that fails to parse does not block '
        'registration', () async {
      captureRemoteLogs();
      final (controller, _) = await _start(RemoteFakeBundle());
      await controller.install(_artZip('brand'));
      await controller.switchTo('brand');

      await controller.install(_artZip('brand', svg: 'not an svg'));

      final key = _markKey(controller);
      expect(controller.remoteBundle.holds('stratum-remote/brand/2'), isTrue);
      expect(controller.activeId, 'brand');
      expect(key, startsWith('stratum-remote/brand/2/'));
      expect(IllustrationArtCache.failed(key, _roles(controller)), isTrue);
      expect(IllustrationArtCache.art(key, _roles(controller)), isNull);
    });
  });

  group('a remote theme whose theme data cannot be built', () {
    void failBuilds() {
      RemoteThemeInstaller.setBuilder = (config) => throw ArgumentError.value(
        'illustrations.roles.ink',
        'path',
        'no color at this path',
      );
    }

    test('a switch to a non-active install is a typed failure and keeps the '
        'active theme', () async {
      final (controller, changes) = await _start(RemoteFakeBundle());
      failBuilds();
      await controller.install(_zip('brand'));
      final before = controller.themes;

      await expectLater(
        controller.switchTo('brand'),
        throwsA(
          isA<StratumRemoteThemeException>().having(
            (e) => e.code,
            'code',
            StratumRemoteThemeErrorCode.themeFormat,
          ),
        ),
      );

      expect(controller.activeId, 'default');
      expect(controller.themes, same(before));
      expect(changes, isEmpty);
    });

    test('a kept zip that is the start theme is skipped and preload starts '
        'on default', () async {
      failBuilds();
      final errors = <(String, StratumRemoteThemeErrorCode)>[];
      captureRemoteLogs();

      final controller = await StratumThemeController.preload(
        initialThemeId: 'brand',
        bundle: RemoteFakeBundle(),
        remoteThemes: [_zip('brand')],
        onRemoteThemeError: (id, error) => errors.add((id, error.code)),
      );
      addTearDown(controller.dispose);

      expect(controller.activeId, 'default');
      expect(controller.themeIds, ['default']);
      expect(errors, [('brand', StratumRemoteThemeErrorCode.themeFormat)]);
    });
  });
}
