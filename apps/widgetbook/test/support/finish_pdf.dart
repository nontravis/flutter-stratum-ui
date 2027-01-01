import 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_page.dart'
    show MediaViewerPdfPage;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

/// Finishes the open PDF in real time: the PDF engine outlives a test, and a
/// load left in a test's fake time would hold up each later open.
Future<void> finishPdf(WidgetTester tester) async {
  final pages = find.byType(MediaViewerPdfPage, skipOffstage: false);
  final pictures = find.descendant(
    of: pages,
    matching: find.byType(RawImage, skipOffstage: false),
    skipOffstage: false,
  );
  bool hasDrawn() =>
      pages.evaluate().isNotEmpty &&
      pictures.evaluate().length >= pages.evaluate().length;
  // Some rounds past the first pictures, for a page that draws again at rest.
  var after = 0;
  for (var i = 0; i < 500 && after < 25; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 60));
    if (hasDrawn()) after++;
  }
  expect(hasDrawn(), isTrue, reason: 'the PDF never drew');
}
