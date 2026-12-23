import 'dart:async';
import 'dart:typed_data' show Uint8List;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_cannot_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_counter.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_stratum_ui/src/themes/theme_set.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import 'fake_open_with_action.dart';
import 'load_reports.dart';

const Size _phone = Size(390, 844);

void main() {
  /// Opens the viewer on [files], listing an Open with action.
  Future<void> open(
    WidgetTester tester,
    List<MediaViewerFile> files, {
    Size window = _phone,
    double textScale = 1,
    ThemeMode mode = ThemeMode.light,
    StratumHighContrastMode highContrast = StratumHighContrastMode.off,
    TargetPlatform platform = TargetPlatform.macOS,
    bool disableAnimations = false,
    String? openWithLabel,
  }) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    debugDefaultTargetPlatformOverride = platform;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      tester.view.reset();
    });
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: disableAnimations,
          ),
          child: StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: mode,
            highContrast: highContrast,
            child: StratumToastHost(child: child!),
          ),
        ),
        home: const SizedBox(),
      ),
    );
    unawaited(
      showMediaViewer(
        tester.element(find.byType(SizedBox).first),
        items: [for (final file in files) MediaViewerItem.file(file)],
        openWithLabel: openWithLabel,
        actions: [MediaViewerAction.ready(FakeOpenWithAction())],
      ),
    );
    // A spinner never settles.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  MediaViewerFile failing() => MediaViewerFile.load(
    (_) async => throw StateError('offline'),
    name: 'a file name long enough to wrap.txt',
    byteSize: 2048,
  );

  MediaViewerFile song() =>
      MediaViewerFile.bytes(Uint8List(8), name: 'song.mp3');

  final retry = find.byWidgetPredicate(
    (widget) => widget is StratumButton && widget.label == 'Retry',
  );
  final openWith = find.descendant(
    of: find.byType(MediaViewerOpenWithButton),
    matching: find.byType(StratumButton),
  );

  Future<void> showItem(WidgetTester tester, int index) async {
    tester.state<MediaViewerState>(find.byType(MediaViewer)).showItem(index);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  group('stay clear of the bars', () {
    for (final (window, scale) in const [
      (Size(568, 320), 1.0),
      (Size(568, 320), 2.0),
      (_phone, 2.0),
    ]) {
      testFailedLoads('text scale: at ${scale}x in a ${window.width} by '
          '${window.height} window no part of the card or the mark page sits '
          'under a bar, and each button scrolls into reach', (tester) async {
        await open(
          tester,
          [failing(), song()],
          window: window,
          textScale: scale,
        );

        for (final (index, buttons) in [
          (0, [openWith, retry]),
          (1, [openWith]),
        ]) {
          await showItem(tester, index);
          final top = tester.getRect(find.byType(MediaViewerCounter)).bottom;
          final bottom = tester.getRect(find.byType(MediaViewerStrip)).top;
          final room = tester.getRect(
            find
                .descendant(
                  of: find.byType(MediaViewerFilePage),
                  matching: find.byType(SingleChildScrollView),
                )
                .first,
          );
          expect(room.top, greaterThanOrEqualTo(top));
          expect(room.bottom, lessThanOrEqualTo(bottom));
          for (final button in buttons) {
            await tester.ensureVisible(button);
            await tester.pump();
            expect(room.contains(tester.getCenter(button)), isTrue);
          }
          expect(tester.takeException(), isNull);
        }
      });
    }

    testFailedLoads("a neighbor's caption moves no card", (tester) async {
      await open(tester, [failing(), failing()]);
      final state = tester.state<MediaViewerState>(find.byType(MediaViewer));
      final before = tester.getCenter(retry);

      // Away from its item the page keeps the room it had in view.
      final drag = await tester.startGesture(const Offset(300, 420));
      await drag.moveBy(const Offset(-30, 0));
      await drag.moveBy(const Offset(-30, 0));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(retry, findsNWidgets(2));
      state.chromeExtents.value = const EdgeInsets.only(bottom: 400);
      await tester.pump();
      await tester.pump();
      expect(tester.getCenter(retry.first).dy, lessThan(before.dy));
      expect(tester.getCenter(retry.last).dy, before.dy);
      await drag.up();
      await tester.pump(const Duration(seconds: 1));
    });
  });
}
