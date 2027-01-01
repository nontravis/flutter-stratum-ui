import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/display/file/middle_ellipsis_text.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/marketing_modal/marketing_modal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stratum_ui_widgetbook/display/media_preview.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/finish_pdf.dart';
import '../support/open_story.dart';

final _page = stories.StratumMediaPreviewComponent;

const _english = {
  'locale': {'name': 'en'},
};

Future<void> _openExample(WidgetTester tester, String scenario) =>
    openScenario<StratumMediaPreview>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      scenario,
      toolbar: _english,
      catalog: [_page],
    );

/// The file name a preview draws, found by the whole name, since the test
/// font's wide glyphs cut it on screen.
Finder _shownName(String name) => find.byWidgetPredicate(
  (widget) => widget is MiddleEllipsisText && widget.name == name,
);

/// Pumps the open or close of the viewer with fixed frames, since a PDF page
/// waits on an engine the test clock never runs.
Future<void> _pumpFrames(WidgetTester tester) async {
  for (var frame = 0; frame < 10; frame++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('the upload scene drops a file from its remove button and opens '
      'no viewer', (tester) async {
    await _openExample(tester, 'Chat - files waiting in an upload row');
    final before = find.byType(StratumMediaPreview).evaluate().length;

    await tester.tap(find.bySemanticsLabel('Remove report.pdf'));
    await _pumpFrames(tester);

    expect(find.byType(StratumMediaPreview), findsNWidgets(before - 1));
    expect(find.byType(MediaViewer), findsNothing);
  });

  testWidgets('the upload scene keeps the name of each failed file', (
    tester,
  ) async {
    await _openExample(tester, 'Chat - files waiting in an upload row');

    expect(find.text('Cannot preview'), findsNWidgets(2));
    expect(_shownName('beach.jpg'), findsOneWidget);
    expect(_shownName('pier.jpg'), findsOneWidget);
  });

  testWidgets('the marketing scene opens its clip and comes back to the card', (
    tester,
  ) async {
    await _openExample(tester, 'Launch - a clip in a marketing card');

    await tester.tap(find.byType(StratumMediaPreview));
    await _pumpFrames(tester);
    expect(find.byType(MediaViewer), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _pumpFrames(tester);

    expect(find.byType(MediaViewer), findsNothing);
    expect(find.byType(StratumMarketingModal), findsOneWidget);
  });

  for (final kind in ['video', 'audio']) {
    testWidgets('a press on the $kind of the file list plays it', (
      tester,
    ) async {
      await _openExample(tester, 'Files - one of each kind');

      await tester.tap(find.bySemanticsLabel(RegExp('^Play $kind, ')));
      await _pumpFrames(tester);

      final viewer = tester.widget<MediaViewer>(find.byType(MediaViewer));
      expect(viewer.startFirstClip, isTrue);
      expect(viewer.playbackFactory, isNotNull);
    });
  }

  testWidgets('the contract scene shows the pages of its PDF, not the card', (
    tester,
  ) async {
    await _openExample(tester, 'Contracts - a PDF the app opens');

    await tester.tap(find.byType(StratumMediaPreview));
    await _pumpFrames(tester);

    expect(find.byType(MediaViewer), findsOneWidget);
    await finishPdf(tester);
    expect(find.text('Cannot preview'), findsNothing);
  });

  testWidgets('a preview of a scene that draws it twice opens one viewer', (
    tester,
  ) async {
    await openAccessibilityScenario<StratumMediaPreview>(
      tester,
      _page,
      StoryNames.textScale,
      toolbar: _english,
    );

    await tester.tap(find.byType(StratumMediaPreview).first);
    await _pumpFrames(tester);

    expect(tester.takeException(), isNull);
    expect(find.byType(MediaViewer), findsOneWidget);
  });
}
