import 'dart:io';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_example/remote_theme_demo.dart';

Uint8List _zip(String id) =>
    File('assets/remote_themes/$id.zip').readAsBytesSync();

/// A controller that preloaded ocean from its kept zip, as `main` does.
Future<StratumThemeController> _preload(
  WidgetTester tester, {
  bool disposeAtEnd = true,
}) async {
  final controller = (await tester.runAsync(
    () => StratumThemeController.preload(
      initialThemeId: 'ocean',
      remoteThemes: [
        StratumRemoteTheme(
          id: 'ocean',
          bytes: _zip('ocean'),
          checksum: oceanChecksum,
        ),
      ],
    ),
  ))!;
  if (disposeAtEnd) addTearDown(controller.dispose);
  return controller;
}

void main() {
  testWidgets(
    'the recipe starts on ocean from its kept zip, its image read from the '
    'zip',
    (tester) async {
      final controller = await _preload(tester);

      await tester.pumpWidget(
        RemoteThemeDemoApp(controller: controller, sunsetZip: _zip('sunset')),
      );

      expect(find.text('Theme: ocean'), findsOneWidget);
      final loader =
          tester.widget<SvgPicture>(find.byType(SvgPicture)).bytesLoader
              as SvgAssetLoader;
      expect(loader.assetName, startsWith('stratum-remote/ocean/'));
      expect(loader.assetName, endsWith('/images/wave.svg'));
      final bytes = await tester.runAsync(
        () => loader.assetBundle!.load(loader.assetName),
      );
      expect(
        bytes!.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        equals(
          File('assets/remote_themes/ocean/images/wave.svg').readAsBytesSync(),
        ),
      );
    },
  );

  testWidgets('"Install sunset" installs it and switches at once', (
    tester,
  ) async {
    final controller = await _preload(tester);
    await tester.pumpWidget(
      RemoteThemeDemoApp(controller: controller, sunsetZip: _zip('sunset')),
    );

    await tester.tap(find.text('Install sunset'));
    await tester.pumpAndSettle();

    expect(controller.activeId, 'sunset');
    expect(find.text('Theme: sunset'), findsOneWidget);
  });

  testWidgets('an install still running when the app leaves the tree ends '
      'with no error', (tester) async {
    final controller = await _preload(tester, disposeAtEnd: false);
    await tester.pumpWidget(
      RemoteThemeDemoApp(
        controller: controller,
        sunsetZip: _zip('sunset'),
        ownsController: true,
      ),
    );

    await tester.tap(find.text('Install sunset'));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 500)),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('"Install broken zip" shows '
      'checksum_mismatch and its message, and the theme stays', (tester) async {
    final controller = await _preload(tester);
    await tester.pumpWidget(
      RemoteThemeDemoApp(controller: controller, sunsetZip: _zip('sunset')),
    );

    await tester.tap(find.text('Install broken zip'));
    await tester.pumpAndSettle();

    expect(find.text('Theme: ocean'), findsOneWidget);
    expect(
      find.textContaining(RegExp(r'^checksum_mismatch: .+')),
      findsOneWidget,
    );
  });

  testWidgets('each committed zip installs under its Dart '
      'checksum, so its SHA-256 equals the constant', (tester) async {
    final controller = await _preload(tester);

    await tester.runAsync(
      () => controller.install(
        StratumRemoteTheme(
          id: 'sunset',
          bytes: _zip('sunset'),
          checksum: sunsetChecksum,
        ),
      ),
    );

    expect(controller.themeIds, containsAll(['ocean', 'sunset']));
  });

  testWidgets(
    'the page scrolls instead of overflowing at a narrow width and a 200% '
    'text scale',
    (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final controller = await _preload(tester);
      await tester.pumpWidget(
        RemoteThemeDemoApp(controller: controller, sunsetZip: _zip('sunset')),
      );

      await tester.tap(find.text('Install broken zip'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(
        find.textContaining(RegExp(r'^checksum_mismatch: .+')),
        findsOneWidget,
      );
    },
  );
}
