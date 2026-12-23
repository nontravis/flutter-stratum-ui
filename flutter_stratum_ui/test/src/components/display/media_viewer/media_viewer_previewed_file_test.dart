import 'dart:async';
import 'dart:typed_data' show Uint8List;

import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_previewer.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/scrollbar.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_cannot_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_top_bar.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';

const Size _phone = Size(390, 844);

/// Shows [count] pages of [ratioOf] in the viewer's own scroll.
class _PagesPreviewer extends MediaViewerPreviewer {
  const new(this.count, this.ratioOf, {this.log});

  final int count;
  final double Function(int index) ratioOf;
  final List<MediaViewerPreviewKind>? log;

  @override
  bool canPreview(MediaViewerPreviewKind kind) {
    log?.add(kind);
    return true;
  }

  @override
  Widget build(BuildContext context, MediaViewerPreviewRequest request) =>
      count == 0
      ? request.cannotPreview(StateError('secret'))
      : request.pages(
          count: count,
          aspectRatioOf: ratioOf,
          pageBuilder: (_, index) => ColoredBox(
            key: ValueKey('page $index'),
            color: const Color(0xFFFFFFFF),
          ),
        );
}

void main() {
  Future<void> open(
    WidgetTester tester,
    MediaViewerPreviewer previewer, {
    MediaViewerFile? file,
  }) async {
    tester.view.physicalSize = _phone;
    tester.view.devicePixelRatio = 1;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => StratumThemeApplication(
          themes: defaultThemeSet,
          themeMode: ThemeMode.light,
          child: child!,
        ),
        home: const SizedBox(),
      ),
    );
    unawaited(
      showMediaViewer(
        tester.element(find.byType(SizedBox)),
        items: [
          MediaViewerItem.file(
            file ?? MediaViewerFile.bytes(Uint8List(8), name: 'a.pdf'),
          ),
        ],
        previewers: [previewer],
      ),
    );
    await tester.pumpAndSettle();
    debugDefaultTargetPlatformOverride = null;
  }

  Finder page(int index) => find.byKey(ValueKey('page $index'));
  final anyPage = find.byWidgetPredicate(
    (widget) => widget.key.toString().contains("'page "),
  );

  /// Where a page's top rests, just below the top bar.
  double restingTop(WidgetTester tester) =>
      tester.getRect(find.byType(MediaViewerTopBar)).bottom;

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }

  testWidgets('PageDown and PageUp step pages of unlike heights, each to its '
      'own top', (tester) async {
    await open(tester, _PagesPreviewer(9, (index) => index.isEven ? 0.25 : 3));
    final top = tester.getTopLeft(page(0)).dy;
    expect(top, greaterThan(restingTop(tester)));

    for (final index in [1, 2, 3]) {
      await press(tester, LogicalKeyboardKey.pageDown);
      expect(tester.getTopLeft(page(index)).dy, closeTo(top, 1));
    }
    for (final index in [2, 1, 0]) {
      await press(tester, LogicalKeyboardKey.pageUp);
      expect(tester.getTopLeft(page(index)).dy, closeTo(top, 1));
    }
    await press(tester, LogicalKeyboardKey.pageUp);
    expect(tester.getTopLeft(page(0)).dy, closeTo(top, 1));
  });

  testWidgets('PageDown on a zoomed page shows the next page from its top', (
    tester,
  ) async {
    await open(tester, _PagesPreviewer(9, (_) => 0.7));
    final zoom = tester.state<MediaViewerState>(find.byType(MediaViewer)).zoom;
    final top = tester.getTopLeft(page(0)).dy;
    zoom.zoomIn();
    await tester.pumpAndSettle();

    await press(tester, LogicalKeyboardKey.pageDown);

    expect(zoom.scale, closeTo(1.5, 0.01));
    expect(tester.getTopLeft(page(1)).dy, closeTo(top * 1.5, 2));
  });

  for (final (name, ratio) in [
    ('flat as a line', 1e9),
    ('endlessly tall', 1e-12),
    ('of no real size', double.nan),
  ]) {
    testWidgets('100,000 pages $name build only the ones near the screen', (
      tester,
    ) async {
      await open(tester, _PagesPreviewer(100000, (_) => ratio));

      expect(anyPage.evaluate().length, inInclusiveRange(1, 60));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a mouse drag scrolls the pages', (tester) async {
    await open(tester, _PagesPreviewer(9, (_) => 0.7));
    final before = tester.getTopLeft(page(0)).dy;

    await tester.dragFrom(
      const Offset(150, 600),
      const Offset(0, -200),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(page(0)).dy, closeTo(before - 200, 25));
  });

  testWidgets('pages longer than the screen show the scrollbar', (
    tester,
  ) async {
    await open(tester, _PagesPreviewer(9, (_) => 0.7));

    expect(find.byType(StratumScrollbar), findsWidgets);
  });

  testWidgets('a previewer that cannot show the file leads to the card with '
      'the failure line and no thrown text', (tester) async {
    await open(tester, _PagesPreviewer(0, (_) => 1));

    expect(find.byType(MediaViewerCannotPreview), findsOneWidget);
    expect(find.text("The file couldn't be opened."), findsOneWidget);
    expect(find.textContaining('secret'), findsNothing);
  });

  testWidgets('a kind the viewer shows itself never goes to a previewer', (
    tester,
  ) async {
    final asked = <MediaViewerPreviewKind>[];
    await open(
      tester,
      _PagesPreviewer(1, (_) => 1, log: asked),
      file: MediaViewerFile.bytes(
        Uint8List.fromList('hello'.codeUnits),
        name: 'a.txt',
      ),
    );

    expect(asked, isEmpty);
    expect(find.text('hello'), findsOneWidget);
  });
}
