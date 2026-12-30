import 'package:flutter_stratum_ui/src/themes/config/theme_asset.dart';
import 'package:flutter_stratum_ui/src/themes/cover_resize_image.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_stratum_ui/src/themes/theme_asset_view.dart';
import 'package:flutter_stratum_ui/src/themes/theme_data.dart';
import 'package:flutter_stratum_ui/src/themes/tokens/theme_tokens.g.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart' show LottieBuilder;
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:octo_image/octo_image.dart' show OctoImage;

import '../components/common/fakes/fake_stratum_theme.dart';
import 'guarded_picture_fixtures.dart';

const _placeholder = SizedBox(key: ValueKey('placeholder'));

/// [fakeTheme] whose `loading` slot is [kind] at [path].
StratumThemeData _withLoading(StratumAssetKind kind, String path) =>
    fakeTheme.copyWith(
      assets: StratumAssetTokens.fromMap({
        'loading': StratumThemeAsset(kind: kind, path: path),
      }),
    );

Widget _view(
  StratumThemeData theme, {
  bool disableAnimations = false,
  bool reduceMotion = false,
}) => MediaQuery(
  data: MediaQueryData(
    disableAnimations: disableAnimations,
    reduceMotion: reduceMotion,
  ),
  child: themedHost(
    const StratumThemeAssetView.loading(placeholder: _placeholder),
    theme: theme,
  ),
);

const _devicePixelRatio = 2.0;

/// [view] in a 100 by 100 box, or in a box up to 100 by 100 when [loose], or
/// with no bound on either side when [unbounded], at [_devicePixelRatio].
Widget _boxed(
  StratumThemeData theme,
  Widget view, {
  bool loose = false,
  bool unbounded = false,
}) => MediaQuery(
  data: const MediaQueryData(devicePixelRatio: _devicePixelRatio),
  child: themedHost(
    unbounded
        ? UnconstrainedBox(alignment: Alignment.topLeft, child: view)
        : Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: loose
                  ? BoxConstraints.loose(const Size(100, 100))
                  : const BoxConstraints.tightFor(width: 100, height: 100),
              child: view,
            ),
          ),
    theme: theme,
  ),
);

/// A guard over an asset picture.
final Matcher _guardedAsset = isA<GuardedImage>().having(
  (guarded) => guarded.inner,
  'inner',
  isA<AssetImage>(),
);

ImageProvider _drawn(WidgetTester tester) =>
    tester.widget<Image>(find.byType(Image)).image;

void main() {
  final rasterTheme = _withLoading(
    StratumAssetKind.image,
    'themes/app/loading.png',
  );

  group('a raster slot decodes at the size it draws', () {
    testWidgets('a fit-inside slot resizes to its box in device pixels', (
      tester,
    ) async {
      await tester.pumpWidget(
        _boxed(
          rasterTheme,
          const StratumThemeAssetView.loading(fit: BoxFit.contain),
        ),
      );

      final provider = _drawn(tester) as ResizeImage;
      expect(provider.policy, ResizeImagePolicy.fit);
      expect(provider.width, inInclusiveRange(200, 200 * 1.125));
      expect(provider.height, inInclusiveRange(200, 200 * 1.125));
      expect(provider.imageProvider, _guardedAsset);
    });

    testWidgets('a slot with no fit resizes to its box too', (tester) async {
      await tester.pumpWidget(
        _boxed(rasterTheme, const StratumThemeAssetView.loading()),
      );

      expect(_drawn(tester), isA<ResizeImage>());
    });

    testWidgets('a cover slot decodes to cover its box on both sides', (
      tester,
    ) async {
      await tester.pumpWidget(
        _boxed(
          rasterTheme,
          const StratumThemeAssetView.loading(fit: BoxFit.cover),
        ),
      );

      final provider = _drawn(tester) as CoverResizeImage;
      expect(provider.box, const Size(100, 100));
      expect(provider.devicePixelRatio, _devicePixelRatio);
      expect(provider.inner, _guardedAsset);
    });

    testWidgets('width and height size the decode when set', (tester) async {
      await tester.pumpWidget(
        _boxed(
          rasterTheme,
          const StratumThemeAssetView.loading(
            width: 40,
            height: 30,
            fit: BoxFit.contain,
          ),
          loose: true,
        ),
      );

      final provider = _drawn(tester) as ResizeImage;
      expect(provider.width, inInclusiveRange(80, 80 * 1.125));
      expect(provider.height, inInclusiveRange(60, 60 * 1.125));
    });

    testWidgets('width and height size a cover decode when set', (
      tester,
    ) async {
      await tester.pumpWidget(
        _boxed(
          rasterTheme,
          const StratumThemeAssetView.loading(
            width: 40,
            height: 30,
            fit: BoxFit.cover,
          ),
          loose: true,
        ),
      );

      expect((_drawn(tester) as CoverResizeImage).box, const Size(40, 30));
    });

    testWidgets('an unbounded side with no size set keeps the provider as it '
        'is', (tester) async {
      await tester.pumpWidget(
        _boxed(
          rasterTheme,
          const StratumThemeAssetView.loading(fit: BoxFit.contain),
          unbounded: true,
        ),
      );
      expect(_drawn(tester), _guardedAsset);

      await tester.pumpWidget(
        _boxed(
          rasterTheme,
          const StratumThemeAssetView.loading(fit: BoxFit.cover),
          unbounded: true,
        ),
      );
      expect(_drawn(tester), _guardedAsset);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a parent that fixes the box overrides width and height', (
      tester,
    ) async {
      await tester.pumpWidget(
        _boxed(
          rasterTheme,
          const StratumThemeAssetView.loading(
            width: 40,
            height: 30,
            fit: BoxFit.cover,
          ),
        ),
      );

      expect((_drawn(tester) as CoverResizeImage).box, const Size(100, 100));
    });

    testWidgets('a box that grows inside one step keeps its provider', (
      tester,
    ) async {
      const view = StratumThemeAssetView.loading(fit: BoxFit.contain);
      Widget grown(double side) => MediaQuery(
        data: const MediaQueryData(devicePixelRatio: _devicePixelRatio),
        child: themedHost(
          Align(
            alignment: Alignment.topLeft,
            child: SizedBox.square(dimension: side, child: view),
          ),
          theme: rasterTheme,
        ),
      );

      await tester.pumpWidget(grown(100));
      final first = _drawn(tester);
      await tester.pumpWidget(grown(105));

      expect(_drawn(tester), first);
    });

    testWidgets('a theme switch keeps the picture shown until the next one '
        'is ready', (tester) async {
      await tester.pumpWidget(
        _boxed(
          rasterTheme,
          const StratumThemeAssetView.loading(fit: BoxFit.contain),
        ),
      );
      await tester.pumpWidget(
        _boxed(
          _withLoading(StratumAssetKind.image, 'themes/app/other.png'),
          const StratumThemeAssetView.loading(fit: BoxFit.contain),
        ),
      );

      expect(
        tester.widget<OctoImage>(find.byType(OctoImage)).gaplessPlayback,
        isTrue,
      );
    });

    testWidgets('a missing file under cover shows the placeholder', (
      tester,
    ) async {
      await tester.pumpWidget(
        _boxed(
          _withLoading(StratumAssetKind.image, 'themes/app/missing.png'),
          const StratumThemeAssetView.loading(
            placeholder: _placeholder,
            fit: BoxFit.cover,
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();

      expect(find.byKey(const ValueKey('placeholder')), findsOneWidget);
    });

    testWidgets('an svg slot gets neither resize provider', (tester) async {
      await tester.pumpWidget(
        _boxed(
          _withLoading(StratumAssetKind.svg, 'themes/app/loading.svg'),
          const StratumThemeAssetView.loading(),
        ),
      );

      expect(find.byType(Image), findsNothing);
      expect(find.byType(SvgPicture), findsOneWidget);
    });
  });

  final kinds = <(StratumAssetKind, String, Type)>[
    (StratumAssetKind.image, 'themes/app/loading.png', Image),
    (StratumAssetKind.svg, 'themes/app/loading.svg', SvgPicture),
    (StratumAssetKind.lottie, 'themes/app/loading.json', LottieBuilder),
    (StratumAssetKind.lottie, 'themes/app/loading.lottie', LottieBuilder),
  ];
  for (final (kind, path, type) in kinds) {
    testWidgets('$path builds $type', (tester) async {
      await tester.pumpWidget(_view(_withLoading(kind, path)));

      expect(find.byType(type), findsOneWidget);
    });
  }

  testWidgets('an empty slot shows the placeholder', (tester) async {
    await tester.pumpWidget(_view(fakeTheme));

    expect(find.byKey(const ValueKey('placeholder')), findsOneWidget);
  });

  testWidgets('the splash screen slot reads splash-screen', (tester) async {
    await tester.pumpWidget(
      themedHost(
        const StratumThemeAssetView.splashScreen(placeholder: _placeholder),
        theme: fakeTheme.copyWith(
          assets: StratumAssetTokens.fromMap({
            'splash-screen': const StratumThemeAsset(
              kind: StratumAssetKind.svg,
              path: 'themes/app/splash.svg',
            ),
          }),
        ),
      ),
    );

    expect(find.byType(SvgPicture), findsOneWidget);
  });

  testWidgets("shows the theme's logo slot and its placeholder when the slot "
      'is empty', (tester) async {
    const view = StratumThemeAssetView.logo(placeholder: _placeholder);
    await tester.pumpWidget(themedHost(view, theme: fakeTheme));
    expect(find.byKey(const ValueKey('placeholder')), findsOneWidget);

    await tester.pumpWidget(
      themedHost(
        view,
        theme: fakeTheme.copyWith(
          assets: StratumAssetTokens.fromMap({
            'logo': const StratumThemeAsset(
              kind: StratumAssetKind.svg,
              path: 'themes/app/logo.svg',
            ),
          }),
        ),
      ),
    );
    expect(find.byType(SvgPicture), findsOneWidget);
  });

  for (final kind in StratumAssetKind.values) {
    testWidgets(
      'a logo file that fails to load shows the placeholder, not an error: '
      '${kind.name}',
      (tester) async {
        await tester.pumpWidget(
          themedHost(
            const StratumThemeAssetView.logo(placeholder: _placeholder),
            theme: fakeTheme.copyWith(
              assets: StratumAssetTokens.fromMap({
                'logo': StratumThemeAsset(
                  kind: kind,
                  path: 'themes/app/missing_logo.${kind.name}',
                ),
              }),
            ),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)),
        );
        await tester.pump();
        await tester.pump();

        expect(find.byKey(const ValueKey('placeholder')), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('a theme switch shows the new theme asset', (tester) async {
    String assetName() => (sourceOf(_drawn(tester)) as AssetImage).assetName;

    await tester.pumpWidget(
      _view(_withLoading(StratumAssetKind.image, 'themes/a/loading.png')),
    );
    expect(assetName(), 'themes/a/loading.png');

    await tester.pumpWidget(
      _view(_withLoading(StratumAssetKind.image, 'themes/b/loading.png')),
    );
    expect(assetName(), 'themes/b/loading.png');
  });

  final missingKinds = <(StratumAssetKind, String)>[
    (StratumAssetKind.image, 'themes/app/missing.png'),
    (StratumAssetKind.svg, 'themes/app/missing.svg'),
    (StratumAssetKind.lottie, 'themes/app/missing.json'),
  ];
  for (final (kind, path) in missingKinds) {
    testWidgets('a $kind file missing from the bundle shows the '
        'placeholder', (tester) async {
      await tester.pumpWidget(_view(_withLoading(kind, path)));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump();

      expect(find.byKey(const ValueKey('placeholder')), findsOneWidget);
    });
  }

  testWidgets(
    'reduced motion: a Lottie asset holds a still frame under reduced '
    'motion',
    (tester) async {
      await tester.pumpWidget(
        _view(
          _withLoading(StratumAssetKind.lottie, 'themes/app/loading.json'),
          disableAnimations: true,
        ),
      );

      expect(
        tester.widget<LottieBuilder>(find.byType(LottieBuilder)).animate,
        isFalse,
      );
    },
  );

  testWidgets('reduced motion: an animated image pauses on its '
      'first frame too, under the platform reduce-motion flag alone', (
    tester,
  ) async {
    await tester.pumpWidget(
      _view(
        _withLoading(StratumAssetKind.image, 'themes/app/loading.png'),
        reduceMotion: true,
      ),
    );

    expect(
      TickerMode.valuesOf(tester.element(find.byType(Image))).enabled,
      isFalse,
    );
  });
}
