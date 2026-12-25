import 'dart:async';

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/show_modal_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/marketing_modal/stratum_marketing_modal_position.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview_surface.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/marketing_modal/marketing_modal.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../../display/media/fake_picture.dart';

const _viewerCorner = Offset(8, 592);

Finder get _modal => find.byType(StratumMarketingModal);
Finder get _preview => find.byType(StratumMediaPreview);
Finder get _viewer => find.byType(MediaViewer);

/// Opens a marketing modal whose media is a preview, in an 800 x 600 view.
Future<void> _openModal(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final picture = ReadyPicture(await pictureOf(tester));
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        child: child!,
      ),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => unawaited(
            showCenterModal<void>(
              context,
              builder: (_) => ModalLayout(
                body: StratumMarketingModal(
                  title: 'Try the new editor',
                  description: 'Write faster with shortcuts.',
                  position: StratumMarketingModalPosition.top,
                  media: StratumMediaPreview(
                    item: MediaViewerItem.image(picture),
                  ),
                ),
              ),
            ),
          ),
          child: const Text('Open'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('Open'));
  await tester.pumpAndSettle();
}

Future<void> _openViewer(WidgetTester tester) async {
  await tester.tap(_preview);
  await tester.pumpAndSettle();
  expect(_viewer, findsOneWidget);
}

Future<void> _escape(WidgetTester tester) async {
  await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  await tester.pumpAndSettle();
}

/// Whether the primary focus sits on a preview.
bool _previewHasFocus() =>
    FocusManager.instance.primaryFocus?.context
        ?.findAncestorWidgetOfExactType<StratumMediaPreview>() !=
    null;

void main() {
  testWidgets('Escape closes the viewer and leaves the modal', (tester) async {
    await _openModal(tester);
    await _openViewer(tester);

    await _escape(tester);

    expect(_viewer, findsNothing);
    expect(_modal, findsOneWidget);

    await _escape(tester);

    expect(_modal, findsNothing);
  });

  testWidgets('the viewer opened by key from the modal returns focus to the '
      'preview', (tester) async {
    await _openModal(tester);
    for (var tab = 0; tab < 5 && !_previewHasFocus(); tab++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
    expect(_previewHasFocus(), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(_viewer, findsOneWidget);
    await _escape(tester);

    expect(_viewer, findsNothing);
    expect(_previewHasFocus(), isTrue);
  });

  testWidgets('a press in the viewer leaves the modal open', (tester) async {
    await _openModal(tester);
    await _openViewer(tester);

    await tester.tapAt(_viewerCorner);
    await tester.pumpAndSettle();

    expect(_viewer, findsOneWidget);
    expect(_modal, findsOneWidget);
  });

  testWidgets('the preview fills the media slot', (tester) async {
    await _openModal(tester);

    final slot = tester.getRect(
      find.ancestor(of: _preview, matching: find.byType(ContainerLayout)).first,
    );

    expect(tester.getRect(_preview), slot);
    expect(tester.getRect(find.byType(MediaPreviewSurface)), slot);
  });
}
