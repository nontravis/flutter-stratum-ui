import 'dart:async';

import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/rendering.dart' show debugOnProfilePaint;
import 'package:flutter/services.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_band.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/system/system_bars.dart';
import 'package:flutter_stratum_ui/src/themes/theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../themes/system/system_style_fakes.dart';
import '../media/fake_picture.dart';

final GlobalKey _openerKey = GlobalKey();

void main() {
  /// Opens the viewer on a phone view with a status bar and a navigation bar.
  Future<void> open(
    WidgetTester tester,
    ThemeMode themeMode, {
    int count = 1,
  }) async {
    systemBarsView(tester);
    late ReadyPicture picture;
    await tester.runAsync(() async {
      picture = ReadyPicture(await createTestImage(width: 64, height: 48));
    });
    await tester.pumpWidget(
      systemStyleApp(
        themeMode: themeMode,
        home: SizedBox.expand(key: _openerKey),
      ),
    );
    unawaited(
      showMediaViewer(
        tester.element(find.byKey(_openerKey)),
        items: [
          for (var i = 0; i < count; i++)
            MediaViewerItem.image(picture, caption: 'Harbor at dawn'),
        ],
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(MediaViewer), findsOneWidget);
  }

  for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('contrast and labels: both bars take light icons over the '
        'viewer in ${themeMode.name} mode', (tester) async {
      await open(tester, themeMode);

      final style = SystemChrome.latestStyle!;
      expect(style.statusBarIconBrightness, Brightness.light);
      expect(style.systemNavigationBarIconBrightness, Brightness.light);
    });
  }

  testWidgets('contrast and labels: a drag that uncovers a light page turns '
      'the icons dark again', (tester) async {
    await open(tester, ThemeMode.light);

    final gesture = await tester.startGesture(const Offset(400, 40));
    await gesture.moveBy(const Offset(0, 30));
    await gesture.moveBy(const Offset(0, 500));
    await tester.pump();
    await tester.pump();

    final style = SystemChrome.latestStyle!;
    expect(style.statusBarIconBrightness, Brightness.dark);
    expect(style.systemNavigationBarIconBrightness, Brightness.dark);
    await gesture.cancel();
    await tester.pumpAndSettle();
  });

  testWidgets('contrast and labels: icons hold 3:1 against the chrome '
      'bands half-way through a drag over a light page', (tester) async {
    await open(tester, ThemeMode.light);

    // Half of the 600 px view: the ground and the chrome are both at half.
    final gesture = await tester.startGesture(const Offset(400, 200));
    await gesture.moveBy(const Offset(0, 30));
    await gesture.moveBy(const Offset(0, 300));
    await tester.pump();
    await tester.pump();

    final context = tester.element(find.byType(MediaViewer));
    final theme = StratumTheme.of(context);
    final band = mediaViewerBandColor(context);
    final under = Color.alphaBlend(
      band.withValues(alpha: band.a / 2),
      Color.alphaBlend(
        const Color(0x80000000),
        theme.color.background.defaults.normal,
      ),
    );
    final style = SystemChrome.latestStyle!;
    for (final brightness in [
      style.statusBarIconBrightness,
      style.systemNavigationBarIconBrightness,
    ]) {
      final icons = brightness == Brightness.light
          ? const Color(0xFFFFFFFF)
          : const Color(0xFF000000);
      expect(contrastRatio(icons, under), greaterThanOrEqualTo(3));
    }
    await gesture.cancel();
    await tester.pumpAndSettle();
  });

  testWidgets('a drag frame paints neither the chrome bands nor the counter '
      'again', (tester) async {
    await open(tester, ThemeMode.light, count: 3);
    final gesture = await tester.startGesture(const Offset(400, 200));
    await gesture.moveBy(const Offset(0, 30));
    await gesture.moveBy(const Offset(0, 100));
    await tester.pump();
    final bands = find.descendant(
      of: find.byType(MediaViewerBand),
      matching: find.byType(ColoredBox),
    );
    expect(bands, findsNWidgets(2));
    final chrome = {
      for (final element in bands.evaluate()) element.renderObject!,
      tester.renderObject(find.text('1 of 3')),
    };

    final painted = <RenderObject>{};
    debugOnProfilePaint = painted.add;
    addTearDown(() => debugOnProfilePaint = null);
    await gesture.moveBy(const Offset(0, 40));
    await tester.pump();
    debugOnProfilePaint = null;

    expect(painted, isNotEmpty);
    expect(painted.intersection(chrome), isEmpty);
    await gesture.cancel();
    await tester.pumpAndSettle();
  });

  testWidgets('contrast and labels: with the chrome hidden the navigation bar '
      'takes light icons in light mode', (tester) async {
    await open(tester, ThemeMode.light);

    await tester.tapAt(const Offset(400, 300));
    await tester.pump(kDoubleTapTimeout);
    await tester.pumpAndSettle();

    expect(
      SystemChrome.latestStyle!.systemNavigationBarIconBrightness,
      Brightness.light,
    );
  });
}
