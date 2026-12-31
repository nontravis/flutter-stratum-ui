import 'package:flutter_falconx/flutter_falconx.dart' hide ImageDecoderCallback;
import 'package:flutter_stratum_ui/src/themes/cover_picture.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_asset_view.dart';
import 'package:flutter_stratum_ui/src/themes/theme_controller.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart' show AssetLottie, LottieBuilder;

import '../guarded_picture_fixtures.dart';
import '../lottie_fixtures.dart';
import 'remote_fakes.dart';
import 'remote_test_zip.dart';

const _placeholder = SizedBox(key: ValueKey('placeholder'));

/// A minimal valid svg, because flutter_svg 2.3.0 leaks the parse error of
/// invalid bytes into the test zone.
const _svg =
    '<svg xmlns="http://www.w3.org/2000/svg" width="4" height="4"> '
    '<rect width="4" height="4"/></svg>';

/// The asset provider the slot hands to the cover picture, under the resize
/// wrapper the picture decodes through.
AssetImage _slotImage(WidgetTester tester) =>
    tester.widget<CoverPicture>(find.byType(CoverPicture)).image as AssetImage;

Widget _host(
  Widget child, {
  StratumThemeController? controller,
  StratumThemeSet? themes,
}) => MediaQuery(
  data: const MediaQueryData(size: Size(400, 800)),
  child: Directionality(
    textDirection: TextDirection.ltr,
    child: controller != null
        ? StratumThemeApplication.controlled(
            controller: controller,
            themeMode: ThemeMode.light,
            child: child,
          )
        : StratumThemeApplication(
            themes: themes!,
            themeMode: ThemeMode.light,
            child: child,
          ),
  ),
);

void main() {
  setUp(() {
    useSyncParse();
    recordRemoteFontLoads();
    recordRemoteGoogleFonts();
  });

  Future<StratumThemeController> controllerOn(
    WidgetTester tester,
    String id, {
    String slot = 'loading',
    String loading = 'images/loading.png',
    List<int> loadingBytes = const [1, 2],
  }) async {
    final controller = (await tester.runAsync(() async {
      final c = await StratumThemeController.preload(
        bundle: RemoteFakeBundle(
          themes: {
            'bundled': '$remoteSchemaLine\nassets:\n  loading: images/b.png',
          },
        ),
      );
      await c.install(
        remoteTheme(
          'brand',
          body: 'assets:\n  $slot: $loading',
          files: {loading: loadingBytes},
        ),
      );
      await c.switchTo(id);
      return c;
    }))!;
    addTearDown(controller.dispose);
    return controller;
  }

  testWidgets('a remote image slot reads through the overlay bundle', (
    tester,
  ) async {
    final controller = await controllerOn(tester, 'brand');
    await tester.pumpWidget(
      _host(
        const StratumThemeAssetView.loading(placeholder: _placeholder),
        controller: controller,
      ),
    );

    final image = _slotImage(tester);
    expect(image.assetName, 'stratum-remote/brand/1/images/loading.png');
    expect(image.bundle, same(controller.remoteBundle));
  });

  testWidgets('a remote svg slot reads through the overlay bundle', (
    tester,
  ) async {
    final controller = await controllerOn(
      tester,
      'brand',
      loading: 'images/loading.svg',
      loadingBytes: utf8.encode(_svg),
    );
    await tester.pumpWidget(
      _host(
        const StratumThemeAssetView.loading(placeholder: _placeholder),
        controller: controller,
      ),
    );

    final loader =
        tester.widget<SvgPicture>(find.byType(SvgPicture)).bytesLoader
            as SvgAssetLoader;
    expect(loader.assetBundle, same(controller.remoteBundle));
  });

  testWidgets('a remote loading slot whose svg does not parse shows the '
      'placeholder', (tester) async {
    final controller = await controllerOn(
      tester,
      'brand',
      loading: 'images/bad.svg',
      loadingBytes: utf8.encode('<svg <'),
    );
    await tester.pumpWidget(
      _host(
        const StratumThemeAssetView.loading(placeholder: _placeholder),
        controller: controller,
      ),
    );
    await tester.pumpAndSettle();

    // flutter_svg leaks the parse error into the test zone; take it.
    tester.takeException();

    expect(find.byType(SvgPicture), findsOneWidget);
    expect(find.byKey(const ValueKey('placeholder')), findsOneWidget);
  });

  testWidgets('a bundled slot reads through the overlay bundle, which hands '
      'it to the bundle preload read', (tester) async {
    final controller = await controllerOn(tester, 'bundled');
    await tester.pumpWidget(
      _host(
        const StratumThemeAssetView.loading(placeholder: _placeholder),
        controller: controller,
      ),
    );

    final image = _slotImage(tester);
    expect(image.assetName, 'assets/themes/bundled/images/b.png');
    expect(image.bundle, same(controller.remoteBundle));
  });

  testWidgets('a bundled slot with no controller above reads the default '
      'asset bundle', (tester) async {
    final controller = await controllerOn(tester, 'bundled');
    await tester.pumpWidget(
      _host(
        const StratumThemeAssetView.loading(placeholder: _placeholder),
        themes: controller.themes,
      ),
    );

    final image = _slotImage(tester);
    expect(image.bundle, isNull);
  });

  testWidgets('a remote slot with no controller above shows '
      'the placeholder', (tester) async {
    final controller = await controllerOn(tester, 'brand');
    // The web test harness never answers a root-bundle miss, so the test
    // pins an empty default bundle and the miss stays pure Dart.
    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: RemoteFakeBundle(),
        child: _host(
          const StratumThemeAssetView.loading(placeholder: _placeholder),
          themes: controller.themes,
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey('placeholder')), findsOneWidget);
  });

  testWidgets('a remote splash-screen slot reads through the '
      'overlay bundle', (tester) async {
    final controller = await controllerOn(
      tester,
      'brand',
      slot: 'splash-screen',
      loading: 'images/splash.png',
    );
    await tester.pumpWidget(
      _host(
        const StratumThemeAssetView.splashScreen(placeholder: _placeholder),
        controller: controller,
      ),
    );

    final image = _slotImage(tester);
    expect(image.assetName, 'stratum-remote/brand/1/images/splash.png');
    expect(image.bundle, same(controller.remoteBundle));
  });

  testWidgets('a remote Lottie slot reads through the overlay '
      'bundle', (tester) async {
    final controller = await controllerOn(
      tester,
      'brand',
      loading: 'anim/loading.json',
      loadingBytes: utf8.encode(
        '{"v":"5.7.4","fr":30,"ip":0,"op":1,"w":4,"h":4,"layers":[]}',
      ),
    );
    await tester.pumpWidget(
      _host(
        const StratumThemeAssetView.loading(placeholder: _placeholder),
        controller: controller,
      ),
    );

    final lottie =
        tester.widget<LottieBuilder>(find.byType(LottieBuilder)).lottie
            as AssetLottie;
    expect(lottie.assetName, 'stratum-remote/brand/1/anim/loading.json');
    expect(lottie.bundle, same(controller.remoteBundle));
  });

  testWidgets('a bundled Lottie slot whose picture is over the decode budget '
      'shows the placeholder', (tester) async {
    final placeholder = find.byKey(const ValueKey('placeholder'));
    await tester.runAsync(() async {
      final controller = await StratumThemeController.preload(
        initialThemeId: 'bundled',
        bundle: RemoteFakeBundle(
          themes: {
            'bundled': '$remoteSchemaLine\nassets:\n  loading: anim/a.json',
          },
          files: {
            'assets/themes/bundled/anim/a.json': utf8.decode(
              lottieFile([lottieImage(dataUri(hostilePng(10000, 10000)))]),
            ),
          },
        ),
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        _host(
          const StratumThemeAssetView.loading(placeholder: _placeholder),
          controller: controller,
        ),
      );
      // The animation loads outside the test's clock.
      for (var i = 0; i < 100 && placeholder.evaluate().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await tester.pump();
      }
    });

    expect(find.byType(LottieBuilder), findsOneWidget);
    expect(placeholder, findsOneWidget);
  });
}
