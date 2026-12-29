import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_style.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../../../themes/system/system_style_fakes.dart';
import 'video_full_screen_host.dart';
import 'video_player_host.dart';

const _appStyle = SystemStyle(
  barMode: SystemBarMode.edgeToEdge,
  orientations: [DeviceOrientation.portraitUp],
);

const _mobile = TargetPlatformVariant({
  TargetPlatform.android,
  TargetPlatform.iOS,
});

const _desktop = TargetPlatformVariant({
  TargetPlatform.macOS,
  TargetPlatform.windows,
  TargetPlatform.linux,
});

const _wide = Size(1920, 1080);
const _tall = Size(1080, 1920);

const _mode = 'SystemChrome.setEnabledSystemUIMode';
const _orientations = 'SystemChrome.setPreferredOrientations';

Future<List<MethodCall>> _enter(WidgetTester tester, Size? pictureSize) async {
  final calls = systemBarsView(tester);
  final controller = readyVideo()..pictureSize = pictureSize;
  await tester.pumpWidget(
    fullScreenApp(video(controller), systemStyle: _appStyle),
  );
  await tester.pumpAndSettle();
  calls.clear();
  await enterFullScreen(tester);
  return calls;
}

({Brightness? status, Brightness? navigation}) _iconBrightnesses() => (
  status: SystemChrome.latestStyle?.statusBarIconBrightness,
  navigation: SystemChrome.latestStyle?.systemNavigationBarIconBrightness,
);

void main() {
  testWidgets('a wide video hides the bars and asks for landscape, and leaving '
      'gives back the app’s own style', (tester) async {
    final calls = await _enter(tester, _wide);

    expect(lastMode(calls), 'SystemUiMode.immersiveSticky');
    expect(lastOrientations(calls), [
      'DeviceOrientation.landscapeLeft',
      'DeviceOrientation.landscapeRight',
    ]);

    await tester.tap(exitButton);
    await tester.pumpAndSettle();

    expect(lastMode(calls), 'SystemUiMode.edgeToEdge');
    expect(lastOrientations(calls), ['DeviceOrientation.portraitUp']);
  }, variant: _mobile);

  for (final (name, size) in [
    ('a tall video', _tall),
    ('a square video', const Size(100, 100)),
    ('a video with no size yet', null),
  ]) {
    testWidgets('$name hides the bars and asks for no turn', (tester) async {
      final calls = await _enter(tester, size);

      expect(lastMode(calls), 'SystemUiMode.immersiveSticky');
      expect(argumentsOf(calls, _orientations), isEmpty);
    }, variant: _mobile);
  }

  testWidgets('a size that arrives in full screen turns the screen then', (
    tester,
  ) async {
    final calls = systemBarsView(tester);
    final controller = readyVideo();
    await tester.pumpWidget(
      fullScreenApp(video(controller), systemStyle: _appStyle),
    );
    await enterFullScreen(tester);
    expect(argumentsOf(calls, _orientations), hasLength(1));

    controller.pictureSize = _wide;
    await controller.load();
    await tester.pumpAndSettle();

    expect(lastOrientations(calls), [
      'DeviceOrientation.landscapeLeft',
      'DeviceOrientation.landscapeRight',
    ]);
  }, variant: _mobile);

  for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('the bar icons are light over the full screen black in the '
        '${themeMode.name} theme, and leaving gives back those of the page', (
      tester,
    ) async {
      systemBarsView(tester);
      await tester.pumpWidget(
        fullScreenApp(video(readyVideo()), themeMode: themeMode),
      );
      await tester.pumpAndSettle();
      final page = _iconBrightnesses();

      await enterFullScreen(tester);

      // Android alone has navigation bar icons to color.
      expect(_iconBrightnesses(), (
        status: Brightness.light,
        navigation: defaultTargetPlatform == TargetPlatform.android
            ? Brightness.light
            : null,
      ));

      await tester.tap(exitButton);
      await tester.pumpAndSettle();

      expect(_iconBrightnesses(), page);
    }, variant: _mobile);
  }

  testWidgets('a desktop sends neither', (tester) async {
    final calls = await _enter(tester, _wide);
    await tester.tap(exitButton);
    await tester.pumpAndSettle();

    expect(argumentsOf(calls, _mode), isEmpty);
    expect(argumentsOf(calls, _orientations), isEmpty);
  }, variant: _desktop);
}
