import 'dart:async';
import 'dart:io';

import 'package:flutter_stratum_ui/flutter_stratum_ui.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_pixels.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_previewer.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_source.dart';
import 'package:flutter_test/flutter_test.dart';

/// A file of two pages that never draw, so each shows its page phrase.
class _UndrawnPdf implements MediaViewerPdfSource, MediaViewerPdfDocument {
  @override
  int get pageCount => 2;

  @override
  MediaViewerPdfOpening open(Uint8List bytes) =>
      MediaViewerPdfOpening(document: Future.syncValue(this), cancel: () {});

  @override
  double aspectRatioOf(int index) => 1;

  @override
  bool isMeasured(int index) => true;

  @override
  Future<void> measure(List<int> indices) async {}

  @override
  MediaViewerPdfDraw draw(
    int index, {
    required Size full,
    required Rect part,
  }) => MediaViewerPdfDraw(image: Completer<Never>().future, cancel: () {});

  @override
  Future<void> close() async {}
}

void main() {
  final themes = StratumThemeSet.fromConfig(
    StratumThemeConfig.parse(
      base: StratumThemeSource(
        id: 'stratum-default',
        folder: 'packages/flutter_stratum_ui/assets/themes/default',
        yaml: File('../flutter_stratum_ui/assets/themes/default/theme.yaml')
            .readAsStringSync(),
      ),
    ),
  );

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    for (final contrast in [
      StratumHighContrastMode.off,
      StratumHighContrastMode.on,
    ]) {
      testWidgets('contrast in every theme: the phrase of a PDF page passes in '
          '${mode.name} with high contrast ${contrast.name}', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => StratumThemeApplication(
              themes: themes,
              themeMode: mode,
              highContrast: contrast,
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
                MediaViewerFile.bytes(Uint8List(8), name: 'ticket.pdf'),
              ),
            ],
            previewers: [
              MediaViewerPdfPreviewer.withSource(
                _UndrawnPdf(),
                pixels: MediaViewerPdfPixels(16000000),
              ),
            ],
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Page 1 of 2'), findsOneWidget);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      });
    }
  }
}
