import 'package:flutter/rendering.dart'
    show RenderCustomPaint, RenderRepaintBoundary;
import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/components/common/model/illustration/stratum_illustration_name.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/illustration_tint.dart';
import 'package:flutter_stratum_ui/src/components/display/illustration/stratum_illustration.dart';
import 'package:flutter_stratum_ui/src/themes/config/illustration_file.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_art_cache.dart';
import 'package:flutter_stratum_ui/src/themes/illustration/illustration_roles.dart';
import 'package:flutter_stratum_ui/src/themes/remote/remote_theme.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_controller.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../themes/remote/remote_fakes.dart';
import '../../../themes/theme_runtime_fakes.dart' show captureDebugPrint;
import '../../common/fakes/fake_stratum_theme.dart';

const _lightRoles = StratumIllustrationRoles(
  ink: Color(0xFF112233),
  accent: Color(0xFFD81B60),
  fill: Color(0xFFE3F2FD),
);
const _darkRoles = StratumIllustrationRoles(
  ink: Color(0xFFEEEEEE),
  accent: Color(0xFFF48FB1),
  fill: Color(0xFF1E2A38),
);
const _contrastLightRoles = StratumIllustrationRoles(
  ink: Color(0xFF000000),
  accent: Color(0xFF7B1FA2),
  fill: Color(0xFFFFFFFF),
);
const _contrastDarkRoles = StratumIllustrationRoles(
  ink: Color(0xFFFFFFFF),
  accent: Color(0xFFFFD54F),
  fill: Color(0xFF000000),
);

const _schemaV22 = r'$schema: stratum-theme/v2.2.0';

/// The high-contrast sets' own ink, so their illustration roles differ from
/// the light and dark sets' and parse on first use.
const _contrastInk = '''
color:
  highContrastLight:
    text:
      default:
        primary: "#000000"
  highContrastDark:
    text:
      default:
        primary: "#FFFFFF"''';

/// Art [width] by [height] in three vertical thirds: the ink, accent, and
/// fill keys from left to right.
String _svg(int width, int height) {
  final third = width / 3;
  final size = 'width="$width" height="$height"';
  return [
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 $width $height" $size>',
    '<rect width="$third" height="$height" fill="#000000"/>',
    '<rect x="$third" width="$third" height="$height" fill="#FF00FF"/>',
    '<rect x="${2 * third}" width="$third" height="$height" fill="#00FFFF"/>',
    '</svg>',
  ].join();
}

/// Art 256 wide and 194 tall.
final String _wide = _svg(256, 194);

/// An asset bundle of the app themes `themes` and the files `art` (asset
/// key to svg text); a read of a key in [hold] waits for its completer.
class _ArtBundle extends RemoteFakeBundle {
  new({super.themes, this.art = const {}});

  final Map<String, String> art;

  /// Keys whose reads wait until their completer completes.
  final hold = <String, Completer<void>>{};

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    final text = art[key];
    if (text == null) return super.loadString(key, cache: cache);
    await hold[key]?.future;
    return text;
  }
}

/// The theme set whose four data each name [files] and take their own
/// role colors.
StratumThemeSet _themeSet(Map<String, StratumIllustrationFile> files) {
  StratumThemeData data({required bool dark, required bool highContrast}) =>
      defaultThemeSet
          .pick(dark: dark, highContrast: highContrast)
          .copyWith(
            illustrationFiles: files,
            illustrationRoles: switch ((dark, highContrast)) {
              (false, false) => _lightRoles,
              (true, false) => _darkRoles,
              (false, true) => _contrastLightRoles,
              (true, true) => _contrastDarkRoles,
            },
          );
  return StratumThemeSet(
    light: data(dark: false, highContrast: false),
    dark: data(dark: true, highContrast: false),
    highContrastLight: data(dark: false, highContrast: true),
    highContrastDark: data(dark: true, highContrast: true),
  );
}

StratumThemeSet _singleFileTheme(String path) =>
    _themeSet({'success': StratumIllustrationFile.single(path)});

const ValueKey<String> _shot = ValueKey('shot');

/// [child] centered under a theme application and a bundle that serves
/// art.
Widget _host(
  Widget child, {
  StratumThemeSet? themes,
  StratumThemeController? controller,
  ThemeMode mode = ThemeMode.light,
  StratumHighContrastMode contrast = StratumHighContrastMode.off,
  TextDirection direction = TextDirection.ltr,
  double textScale = 1,
  AssetBundle? bundle,
}) {
  final content = Center(
    child: RepaintBoundary(key: _shot, child: child),
  );
  return DefaultAssetBundle(
    bundle: bundle ?? _ArtBundle(),
    child: MediaQuery(
      data: MediaQueryData(
        size: const Size(400, 800),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Directionality(
        textDirection: direction,
        child: controller != null
            ? StratumThemeApplication.controlled(
                controller: controller,
                themeMode: mode,
                highContrast: contrast,
                child: content,
              )
            : StratumThemeApplication(
                themes: themes!,
                themeMode: mode,
                highContrast: contrast,
                child: content,
              ),
      ),
    ),
  );
}

/// A new illustration of [name] each call, so a pump rebuilds it.
Widget _illustration({
  StratumIllustrationName name = StratumIllustrationName.success,
  double? width,
  double? height,
}) => StratumIllustration.decorative(name, width: width, height: height);

typedef _Entry = ({String key, StratumIllustrationRoles? roles});

/// Parses [art] from [bundle] into the cache, off the test's fake clock.
Future<void> _prepare(
  WidgetTester tester,
  AssetBundle bundle,
  List<_Entry> art,
) async {
  await tester.runAsync(() => IllustrationArtCache.prepare(bundle, art));
}

/// The rounds [_settle] waits before it reports a stalled parse.
const _settleRounds = 100;

/// Lets the parse the widget started finish; fails when it stalls.
///
/// The parse waits on the real clock while the widget's continuation waits on
/// the test clock, so each round gives the first a moment and then the second.
Future<void> _settle(
  WidgetTester tester,
  String key,
  StratumIllustrationRoles? roles,
) async {
  for (var round = 0; !_settled(key, roles); round++) {
    if (round == _settleRounds) {
      fail('The parse of "$key" did not settle in $_settleRounds rounds.');
    }
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(Duration.zero);
  }
  await tester.pump(Duration.zero);
  await tester.pump();
}

bool _settled(String key, StratumIllustrationRoles? roles) =>
    IllustrationArtCache.art(key, roles) != null ||
    IllustrationArtCache.failed(key, roles);

/// The pixels the illustration's repaint boundary drew.
final class _Shot {
  const new(this.width, this.bytes);

  final int width;
  final List<int> bytes;

  /// The red, green, blue, and alpha bytes at ([x], [y]).
  List<int> at(int x, int y) {
    final offset = (y * width + x) * 4;
    return bytes.sublist(offset, offset + 4);
  }
}

Future<_Shot> _draw(WidgetTester tester) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(_shot),
  );
  final shot = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final width = image.width;
    final data = (await image.toByteData())!;
    image.dispose();
    return _Shot(width, data.buffer.asUint8List());
  });
  return shot!;
}

List<int> _rgba(Color color) => [
  (color.r * 255).round(),
  (color.g * 255).round(),
  (color.b * 255).round(),
  (color.a * 255).round(),
];

/// The art's three sample points, one in each key third of a 256 by 194
/// illustration.
const _inkAt = (20, 97);
const _accentAt = (128, 97);
const _fillAt = (236, 97);

Size _sizeOfIllustration(WidgetTester tester) =>
    tester.getSize(find.byType(StratumIllustration));

RenderCustomPaint _artPaint(WidgetTester tester) =>
    tester.renderObject<RenderCustomPaint>(
      find.descendant(
        of: find.byType(StratumIllustration),
        matching: find.byType(CustomPaint),
      ),
    );

CustomPainter _painter(WidgetTester tester) => _artPaint(tester).painter!;

/// The rect the art draws, in the illustration's own coordinates.
Rect _artRect(WidgetTester tester) {
  final paint = find.descendant(
    of: find.byType(StratumIllustration),
    matching: find.byType(CustomPaint),
  );
  final box = tester.getTopLeft(find.byType(StratumIllustration));
  return Rect.fromPoints(
    tester.getTopLeft(paint),
    tester.getBottomRight(paint),
  ).shift(-box);
}

/// One placement of the 256 by 194 art and the box and art rect it draws.
final class _Placement {
  const new({
    this.width,
    this.height,
    this.space,
    required this.box,
    required this.art,
  });

  final double? width;
  final double? height;

  /// The largest space the parent allows, when it is not the whole screen.
  final Size? space;
  final Size box;
  final Rect art;
}

const _placements = <String, _Placement>{
  'width 128 fits 128x97': _Placement(
    width: 128,
    box: Size(128, 96.99),
    art: Rect.fromLTWH(0, 0, 128, 96.99),
  ),
  'height 97 fits 128x97': _Placement(
    height: 97,
    box: Size(128, 97),
    art: Rect.fromLTWH(0, 0, 128, 97),
  ),
  'width 128 and height 128 fit 128x97 centered': _Placement(
    width: 128,
    height: 128,
    box: Size(128, 128),
    art: Rect.fromLTWH(0, 15.5, 128, 96.99),
  ),
  'width 400 and height 100 fit 132x100 centered': _Placement(
    width: 400,
    height: 100,
    box: Size(400, 100),
    art: Rect.fromLTWH(134, 0, 131.96, 100),
  ),
  'width 512 grows to 512x388': _Placement(
    width: 512,
    box: Size(512, 387.98),
    art: Rect.fromLTWH(0, 0, 512, 387.98),
  ),
  'no size in a 128x128 space shrinks to 128x97': _Placement(
    space: Size(128, 128),
    box: Size(128, 96.99),
    art: Rect.fromLTWH(0, 0, 128, 96.99),
  ),
};

void main() {
  setUp(() {
    useSyncParse();
    recordRemoteFontLoads();
    recordRemoteGoogleFonts();
  });
  tearDown(IllustrationArtCache.reset);

  /// A controller preloaded from [bundle].
  Future<StratumThemeController> preloadFrom(
    WidgetTester tester,
    _ArtBundle bundle, {
    String? initial,
    List<StratumRemoteTheme> remote = const [],
  }) async {
    final controller = (await tester.runAsync(
      () => StratumThemeController.preload(
        bundle: bundle,
        initialThemeId: initial,
        remoteThemes: remote,
      ),
    ))!;
    addTearDown(controller.dispose);
    return controller;
  }

  testWidgets("an unsized illustration takes the SVG's intrinsic size", (
    tester,
  ) async {
    final bundle = _ArtBundle(art: {'wide.svg': _wide});
    await _prepare(tester, bundle, [(key: 'wide.svg', roles: _lightRoles)]);

    await tester.pumpWidget(
      _host(_illustration(), themes: _singleFileTheme('wide.svg')),
    );

    expect(_sizeOfIllustration(tester), const Size(256, 194));
  });

  for (final MapEntry(key: name, value: placement) in _placements.entries) {
    testWidgets("a given width, height, or both keep the art's ratio, "
        'centered: $name', (tester) async {
      final bundle = _ArtBundle(art: {'wide.svg': _wide});
      await _prepare(tester, bundle, [(key: 'wide.svg', roles: _lightRoles)]);
      final space = placement.space;
      final illustration = _illustration(
        width: placement.width,
        height: placement.height,
      );

      await tester.pumpWidget(
        _host(
          space == null
              ? illustration
              : ConstrainedBox(
                  constraints: BoxConstraints.loose(space),
                  child: illustration,
                ),
          themes: _singleFileTheme('wide.svg'),
        ),
      );

      final box = _sizeOfIllustration(tester);
      expect(box.width, moreOrLessEquals(placement.box.width, epsilon: 0.05));
      expect(box.height, moreOrLessEquals(placement.box.height, epsilon: 0.05));
      final art = _artRect(tester);
      expect(art.left, moreOrLessEquals(placement.art.left, epsilon: 0.05));
      expect(art.top, moreOrLessEquals(placement.art.top, epsilon: 0.05));
      expect(art.width, moreOrLessEquals(placement.art.width, epsilon: 0.05));
      expect(art.height, moreOrLessEquals(placement.art.height, epsilon: 0.05));
    });
  }

  testWidgets('right-to-left text draws the art unmirrored', (tester) async {
    final bundle = _ArtBundle(art: {'wide.svg': _wide});
    await _prepare(tester, bundle, [(key: 'wide.svg', roles: _lightRoles)]);

    await tester.pumpWidget(
      _host(
        _illustration(),
        themes: _singleFileTheme('wide.svg'),
        direction: TextDirection.rtl,
      ),
    );
    final shot = await _draw(tester);

    expect(shot.at(_inkAt.$1, _inkAt.$2), _rgba(_lightRoles.ink));
    expect(shot.at(_fillAt.$1, _fillAt.$2), _rgba(_lightRoles.fill));
  });

  /// Draws [svg] as the only illustration at [width] and returns its box.
  Future<Size> boxOfBareArt(
    WidgetTester tester,
    String svg,
    double? width,
  ) async {
    captureDebugPrint();
    final bundle = _ArtBundle(art: {'bare.svg': svg});
    await _prepare(tester, bundle, [(key: 'bare.svg', roles: _lightRoles)]);

    await tester.pumpWidget(
      _host(_illustration(width: width), themes: _singleFileTheme('bare.svg')),
    );
    await tester.pump();
    return _sizeOfIllustration(tester);
  }

  for (final width in [null, 100.0]) {
    testWidgets('an SVG with no dimensions takes the empty box and reports '
        'it: width $width', (tester) async {
      final box = await boxOfBareArt(
        tester,
        '<svg xmlns="http://www.w3.org/2000/svg"><rect width="10" '
        'height="10"/></svg>',
        width,
      );

      expect(box, Size(width ?? 0, 0));
      expect(tester.takeException(), isA<FlutterError>());
    });

    testWidgets('an SVG with a zero size draws a zero-height box without '
        'error: width $width', (tester) async {
      final box = await boxOfBareArt(
        tester,
        '<svg xmlns="http://www.w3.org/2000/svg" width="0" height="0"> '
        '<rect width="10" height="10"/></svg>',
        width,
      );

      expect(box, Size(width ?? 0, 0));
      expect(tester.takeException(), isNull);
    });
  }

  group('the file the theme names', () {
    const appDefault =
        '$_schemaV22\nillustrations:\n  files:\n'
        '    success: art/base.svg';
    const brand =
        '$_schemaV22\nillustrations:\n  files:\n'
        '    success: { light: art/brand-light.svg, dark: art/brand-dark.svg }';
    const plain = _schemaV22;

    final art = {
      'assets/themes/default/art/base.svg': _svg(100, 50),
      'assets/themes/brand/art/brand-light.svg': _svg(120, 60),
      'assets/themes/brand/art/brand-dark.svg': _svg(80, 60),
    };

    for (final (id, expected) in [
      ('brand', const Size(120, 60)),
      ('plain', const Size(100, 50)),
    ]) {
      testWidgets("the highest layer's file is drawn: $id", (tester) async {
        final controller = await preloadFrom(
          tester,
          _ArtBundle(
            themes: {'default': appDefault, 'brand': brand, 'plain': plain},
            art: art,
          ),
          initial: id,
        );

        await tester.pumpWidget(_host(_illustration(), controller: controller));

        expect(_sizeOfIllustration(tester), expected);
      });
    }

    testWidgets('a custom key draws the file the theme maps it to', (
      tester,
    ) async {
      final bundle = _ArtBundle(art: {'cart.svg': _svg(64, 48)});
      await _prepare(tester, bundle, [(key: 'cart.svg', roles: _lightRoles)]);
      final themes = _themeSet({
        'empty-cart': const StratumIllustrationFile.single('cart.svg'),
      });

      await tester.pumpWidget(
        _host(
          _illustration(name: const StratumIllustrationName('empty-cart')),
          themes: themes,
        ),
      );

      expect(_sizeOfIllustration(tester), const Size(64, 48));
    });

    testWidgets("a zip-installed theme's file is drawn from the overlay "
        'bundle', (tester) async {
      final bundle = _ArtBundle();
      final controller = await preloadFrom(
        tester,
        bundle,
        initial: 'brand',
        remote: [
          remoteTheme(
            'brand',
            schemaLine: _schemaV22,
            body:
                'illustrations:\n  files:\n    success: art/mark.svg\n'
                '$_contrastInk',
            files: {'art/mark.svg': utf8.encode(_wide)},
          ),
        ],
      );
      final contrast = controller.themes.pick(dark: false, highContrast: true);
      final path =
          (contrast.illustrationFiles['success']!
                  as StratumSingleIllustrationFile)
              .path;
      expect(path, startsWith('stratum-remote/brand/'));
      expect(
        IllustrationArtCache.art(path, contrast.illustrationRoles),
        isNull,
        reason: 'the high-contrast set parses on first use',
      );

      await tester.pumpWidget(
        _host(
          _illustration(),
          controller: controller,
          contrast: StratumHighContrastMode.on,
          bundle: _ArtBundle(),
        ),
      );
      await _settle(tester, path, contrast.illustrationRoles);
      final shot = await _draw(tester);

      expect(_sizeOfIllustration(tester), const Size(256, 194));
      expect(
        shot.at(_inkAt.$1, _inkAt.$2),
        _rgba(contrast.illustrationRoles.ink),
      );
    });
  });

  testWidgets('a bundled theme file parses from the bundle preload read, not '
      'the host one', (tester) async {
    final controller = await preloadFrom(
      tester,
      _ArtBundle(
        themes: {
          'brand':
              '$_schemaV22\nillustrations:\n  files:\n    success: art/mark.svg\n'
              '$_contrastInk',
        },
        art: {'assets/themes/brand/art/mark.svg': _wide},
      ),
      initial: 'brand',
    );
    final contrast = controller.themes.pick(dark: false, highContrast: true);
    final path =
        (contrast.illustrationFiles['success']!
                as StratumSingleIllustrationFile)
            .path;
    expect(
      IllustrationArtCache.art(path, contrast.illustrationRoles),
      isNull,
      reason: 'the high-contrast set parses on first use',
    );

    await tester.pumpWidget(
      _host(
        _illustration(),
        controller: controller,
        contrast: StratumHighContrastMode.on,
        bundle: _ArtBundle(),
      ),
    );
    await _settle(tester, path, contrast.illustrationRoles);
    final shot = await _draw(tester);

    expect(_sizeOfIllustration(tester), const Size(256, 194));
    expect(
      shot.at(_inkAt.$1, _inkAt.$2),
      _rgba(contrast.illustrationRoles.ink),
    );
  });

  testWidgets('a high-contrast parse that fails keeps the light art drawn', (
    tester,
  ) async {
    final logs = captureDebugPrint();
    final bundle = _ArtBundle(art: {'wide.svg': _wide});
    await _prepare(tester, bundle, [
      (key: 'wide.svg', roles: _lightRoles),
      (key: 'wide.svg', roles: _darkRoles),
    ]);
    final themes = _singleFileTheme('wide.svg');

    // The host bundle lacks the file, so the high-contrast parse fails.
    await tester.pumpWidget(
      _host(
        _illustration(),
        themes: themes,
        contrast: StratumHighContrastMode.on,
      ),
    );
    await _settle(tester, 'wide.svg', _contrastLightRoles);
    expect(tester.takeException(), isA<FlutterError>());
    await tester.pumpWidget(_host(_illustration(), themes: themes));
    final shot = await _draw(tester);

    expect(logs.any((line) => line.contains('illustration wide.svg')), isTrue);
    expect(_sizeOfIllustration(tester), const Size(256, 194));
    expect(shot.at(_inkAt.$1, _inkAt.$2), _rgba(_lightRoles.ink));
  });

  group('the color set', () {
    final pair = _themeSet({
      'success': const StratumIllustrationFile.pair(
        light: 'pair-light.svg',
        dark: 'pair-dark.svg',
      ),
    });
    final lightPairSize = _svg(120, 60);
    final darkPairSize = _svg(80, 60);
    const sets = <String, (ThemeMode, StratumHighContrastMode, Size)>{
      'light': (ThemeMode.light, StratumHighContrastMode.off, Size(120, 60)),
      'dark': (ThemeMode.dark, StratumHighContrastMode.off, Size(80, 60)),
      'high-contrast light': (
        ThemeMode.light,
        StratumHighContrastMode.on,
        Size(120, 60),
      ),
      'high-contrast dark': (
        ThemeMode.dark,
        StratumHighContrastMode.on,
        Size(80, 60),
      ),
    };

    for (final MapEntry(key: name, value: (mode, contrast, expected))
        in sets.entries) {
      testWidgets("the dark set draws the pair's dark file and the light set "
          'its light file: $name', (tester) async {
        final bundle = _ArtBundle(
          art: {'pair-light.svg': lightPairSize, 'pair-dark.svg': darkPairSize},
        );
        await _prepare(tester, bundle, [
          (key: 'pair-light.svg', roles: null),
          (key: 'pair-dark.svg', roles: null),
        ]);

        await tester.pumpWidget(
          _host(_illustration(), themes: pair, mode: mode, contrast: contrast),
        );
        final shot = await _draw(tester);

        expect(_sizeOfIllustration(tester), expected);
        expect(shot.at(10, 30), [0, 0, 0, 255]);
      });
    }

    for (final MapEntry(key: name, value: (mode, contrast, _))
        in sets.entries) {
      testWidgets('each key color paints in its role color under the '
          '$name set', (tester) async {
        final roles = switch ((mode, contrast)) {
          (ThemeMode.light, StratumHighContrastMode.off) => _lightRoles,
          (ThemeMode.dark, StratumHighContrastMode.off) => _darkRoles,
          (ThemeMode.light, _) => _contrastLightRoles,
          _ => _contrastDarkRoles,
        };
        final bundle = _ArtBundle(art: {'wide.svg': _wide});
        await _prepare(tester, bundle, [(key: 'wide.svg', roles: roles)]);

        await tester.pumpWidget(
          _host(
            _illustration(),
            themes: _singleFileTheme('wide.svg'),
            mode: mode,
            contrast: contrast,
          ),
        );
        final shot = await _draw(tester);

        expect(shot.at(_inkAt.$1, _inkAt.$2), _rgba(roles.ink));
        expect(shot.at(_accentAt.$1, _accentAt.$2), _rgba(roles.accent));
        expect(shot.at(_fillAt.$1, _fillAt.$2), _rgba(roles.fill));
      });
    }

    testWidgets('switching the color set repaints one-file art in the new '
        "set's ink", (tester) async {
      final bundle = _ArtBundle(art: {'wide.svg': _wide});
      await _prepare(tester, bundle, [
        (key: 'wide.svg', roles: _lightRoles),
        (key: 'wide.svg', roles: _darkRoles),
      ]);
      final themes = _singleFileTheme('wide.svg');

      await tester.pumpWidget(_host(_illustration(), themes: themes));
      final before = await _draw(tester);
      await tester.pumpWidget(
        _host(_illustration(), themes: themes, mode: ThemeMode.dark),
      );
      final after = await _draw(tester);

      expect(before.at(_inkAt.$1, _inkAt.$2), _rgba(_lightRoles.ink));
      expect(after.at(_inkAt.$1, _inkAt.$2), _rgba(_darkRoles.ink));
    });
  });

  group('before the art is parsed', () {
    testWidgets('a high-contrast first use paints a blank placeholder sized '
        'like the art, then the art', (tester) async {
      final bundle = _ArtBundle(art: {'wide.svg': _wide});
      await _prepare(tester, bundle, [
        (key: 'wide.svg', roles: _lightRoles),
        (key: 'wide.svg', roles: _darkRoles),
      ]);

      await tester.pumpWidget(
        _host(
          _illustration(),
          themes: _singleFileTheme('wide.svg'),
          contrast: StratumHighContrastMode.on,
          bundle: bundle,
        ),
      );
      final blank = await _draw(tester);

      expect(_sizeOfIllustration(tester), const Size(256, 194));
      expect(blank.at(_inkAt.$1, _inkAt.$2)[3], 0);
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(tester.binding.transientCallbackCount, 0);

      await _settle(tester, 'wide.svg', _contrastLightRoles);
      final art = await _draw(tester);

      expect(_sizeOfIllustration(tester), const Size(256, 194));
      expect(art.at(_inkAt.$1, _inkAt.$2), _rgba(_contrastLightRoles.ink));
    });

    testWidgets('the art shows on the first frame after preload', (
      tester,
    ) async {
      final controller = await preloadFrom(
        tester,
        _ArtBundle(
          themes: {
            'brand':
                '$_schemaV22\nillustrations:\n  files:\n'
                '    success: art/mark.svg',
          },
          art: {'assets/themes/brand/art/mark.svg': _wide},
        ),
        initial: 'brand',
      );

      await tester.pumpWidget(_host(_illustration(), controller: controller));
      final shot = await _draw(tester);

      expect(_sizeOfIllustration(tester), const Size(256, 194));
      expect(
        shot.at(_inkAt.$1, _inkAt.$2),
        _rgba(controller.themes.light.illustrationRoles.ink),
      );
    });

    testWidgets('tinted art shows on the first frame after preload, in the '
        'tint alone', (tester) async {
      const tint = Color(0xFF336699);
      final controller = await preloadFrom(
        tester,
        _ArtBundle(
          themes: {
            'brand':
                '$_schemaV22\nillustrations:\n  files:\n'
                '    success: art/mark.svg',
          },
          art: {'assets/themes/brand/art/mark.svg': _wide},
        ),
        initial: 'brand',
      );

      await tester.pumpWidget(
        _host(
          IllustrationTint(color: tint, child: _illustration()),
          controller: controller,
        ),
      );
      final shot = await _draw(tester);

      for (final (x, y) in [_inkAt, _accentAt, _fillAt]) {
        expect(shot.at(x, y), _rgba(tint));
      }
    });

    testWidgets('switch while a high-contrast parse is pending shows the new '
        "theme's art", (tester) async {
      String theme(String file) =>
          '$_schemaV22\nillustrations:\n  files:\n    success: $file\n'
          '$_contrastInk';
      final bundle = _ArtBundle(
        themes: {'brand': theme('art/a.svg'), 'night': theme('art/b.svg')},
        art: {
          'assets/themes/brand/art/a.svg': _svg(120, 60),
          'assets/themes/night/art/b.svg': _svg(80, 60),
        },
      );
      final controller = await preloadFrom(tester, bundle, initial: 'brand');
      final pending = Completer<void>();
      bundle.hold['assets/themes/brand/art/a.svg'] = pending;

      await tester.pumpWidget(
        _host(
          _illustration(),
          controller: controller,
          contrast: StratumHighContrastMode.on,
          bundle: bundle,
        ),
      );
      expect(_sizeOfIllustration(tester), const Size(120, 60));
      await tester.runAsync(() => controller.switchTo('night'));
      await tester.pump();
      final night = controller.themes.pick(dark: false, highContrast: true);
      final nightKey =
          (night.illustrationFiles['success']! as StratumSingleIllustrationFile)
              .path;
      expect(
        IllustrationArtCache.art(nightKey, night.illustrationRoles),
        isNull,
        reason: 'the high-contrast set parses on first use',
      );
      await _settle(tester, nightKey, night.illustrationRoles);
      final whilePending = await _draw(tester);

      expect(_sizeOfIllustration(tester), const Size(80, 60));
      expect(whilePending.at(10, 30), _rgba(night.illustrationRoles.ink));

      pending.complete();
      await _settle(tester, nightKey, night.illustrationRoles);
      final afterOldParse = await _draw(tester);

      expect(_sizeOfIllustration(tester), const Size(80, 60));
      expect(afterOldParse.at(10, 30), _rgba(night.illustrationRoles.ink));
    });

    testWidgets('art another owner evicted while mounted parses again and '
        'draws', (tester) async {
      final bundle = _ArtBundle(art: {'wide.svg': _wide});
      await _prepare(tester, bundle, [(key: 'wide.svg', roles: _lightRoles)]);
      await tester.pumpWidget(
        _host(
          _illustration(),
          themes: _singleFileTheme('wide.svg'),
          bundle: bundle,
        ),
      );
      final before = _painter(tester);
      IllustrationArtCache.retainOnly({});

      _artPaint(tester).markNeedsPaint();
      await tester.pump();
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(_sizeOfIllustration(tester), const Size(256, 194));
      expect(_artPaint(tester).size, const Size(256, 194));
      await _settle(tester, 'wide.svg', _lightRoles);
      final shot = await _draw(tester);

      expect(_sizeOfIllustration(tester), const Size(256, 194));
      expect(shot.at(_inkAt.$1, _inkAt.$2), _rgba(_lightRoles.ink));
      expect(_painter(tester).shouldRepaint(before), isTrue);
    });
  });

  testWidgets('a rebuild with the same art does not repaint it, and new art '
      'does', (tester) async {
    final bundle = _ArtBundle(art: {'wide.svg': _wide});
    await _prepare(tester, bundle, [
      (key: 'wide.svg', roles: _lightRoles),
      (key: 'wide.svg', roles: _darkRoles),
    ]);
    final themes = _singleFileTheme('wide.svg');

    await tester.pumpWidget(_host(_illustration(), themes: themes));
    final first = _painter(tester);
    await tester.pumpWidget(_host(_illustration(), themes: themes));
    final rebuilt = _painter(tester);
    await tester.pumpWidget(
      _host(_illustration(), themes: themes, mode: ThemeMode.dark),
    );
    final dark = _painter(tester);

    expect(rebuilt, isNot(same(first)));
    expect(rebuilt.shouldRepaint(first), isFalse);
    expect(dark.shouldRepaint(rebuilt), isTrue);
  });

  testWidgets('unsized illustration in an unbounded row lays out at its own '
      'size', (tester) async {
    final bundle = _ArtBundle(art: {'wide.svg': _wide});
    await _prepare(tester, bundle, [(key: 'wide.svg', roles: _lightRoles)]);

    await tester.pumpWidget(
      _host(
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [_illustration()]),
        ),
        themes: _singleFileTheme('wide.svg'),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(_sizeOfIllustration(tester), const Size(256, 194));
  });
}
