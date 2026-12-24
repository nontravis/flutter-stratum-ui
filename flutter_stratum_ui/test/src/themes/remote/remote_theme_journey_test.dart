import 'package:flutter_stratum_ui/src/components/common/model/text_style/stratum_text_style.dart';
import 'package:flutter_stratum_ui/src/themes/constant/window_size.dart';
import 'package:flutter_stratum_ui/src/themes/theme_controller.dart';
import 'package:flutter_stratum_ui/src/themes/typography/resolver.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import 'remote_fakes.dart';

/// The package default's Google families, which a zip theme merges over.
const _baseGoogle = ['Inter', 'Geist', 'Geist Mono', 'Roboto Mono', 'Kanit'];

const _brand = '''
color:
  light:
    app: { mango: "#FFAA00" }
  dark:
    app: { mango: "#AA7700" }
assets:
  loading: images/loading.png
typography:
  fonts:
    brand: { family: Prompt, files: [fonts/Prompt-Regular.ttf] }
  families:
    default:
      body: brand''';

const _google = '''
typography:
  fonts:
    prompt: { family: Google/Prompt }
  families:
    default:
      body: prompt''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<(String, int)> loads;
  late List<String> google;
  setUp(() {
    useSyncParse();
    loads = recordRemoteFontLoads();
    google = recordRemoteGoogleFonts();
  });

  test("install then switch shows the zip's colors, "
      'fonts, and asset', () async {
    final controller = await StratumThemeController.preload(
      bundle: RemoteFakeBundle(),
    );
    addTearDown(controller.dispose);

    await controller.install(
      remoteTheme(
        'brand',
        body: _brand,
        files: {
          'fonts/Prompt-Regular.ttf': [1, 2, 3],
          'images/loading.png': [4, 5],
        },
      ),
    );
    await controller.switchTo('brand');

    final light = controller.themes.light;
    expect(light.appColors['mango'], const Color(0xFFFFAA00));
    expect(light.typography.fonts['brand']!.family, 'brand@1/Prompt');
    expect(loads, [('brand@1/Prompt', 1)]);
    expect(
      light.assets.loading!.path,
      'stratum-remote/brand/1/images/loading.png',
    );
    expect(
      (await controller.remoteBundle.load(light.assets.loading!.path)).buffer
          .asUint8List(),
      [4, 5],
    );
  });

  test('body text resolves to the zip '
      'font family, and the zip font asks Google for nothing', () async {
    final controller = await StratumThemeController.preload(
      bundle: RemoteFakeBundle(),
    );
    addTearDown(controller.dispose);
    await controller.install(
      remoteTheme(
        'brand',
        body: _brand,
        files: {
          'fonts/Prompt-Regular.ttf': [1, 2, 3],
          'images/loading.png': [4, 5],
        },
      ),
    );
    await controller.switchTo('brand');
    google.clear();

    final style = TypographyResolver.resolve(
      StratumTextStyle.body.s16,
      theme: controller.themes.light,
      locale: const Locale('en'),
      windowSize: WindowSize.mobile,
      textScaler: TextScaler.noScaling,
    );

    expect(style.fontFamily, 'brand@1/Prompt');
    expect(google, everyElement(isIn(_baseGoogle)));
  });

  test('a Google font a zip names loads through the app Google font '
      'path, with no download path of its own', () async {
    final controller = await StratumThemeController.preload(
      bundle: RemoteFakeBundle(),
    );
    addTearDown(controller.dispose);
    google.clear();

    await controller.install(remoteTheme('brand', body: _google));
    await controller.switchTo('brand');

    expect(google, contains('Prompt'));
    expect(loads, isEmpty);
  });
}
