import 'dart:typed_data' show Uint8List;

import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';
import 'media_viewer_clip_host.dart';

Finder get _viewer => find.byType(MediaViewer);

MediaViewerFile _file(String name) =>
    MediaViewerFile.bytes(Uint8List.fromList('x'.codeUnits), name: name);

Future<MediaViewerItem> _video(
  WidgetTester tester, {
  bool plays = true,
}) async => MediaViewerItem.video(
  await readyPicture(tester),
  source: plays ? clipSource : null,
);

MediaViewerItem _audio() => MediaViewerItem.file(_file('a.mp3'));

/// An audio file whose name cleans to nothing.
MediaViewerItem _unnamedAudio() => MediaViewerItem.file(
  MediaViewerFile.bytes(
    Uint8List.fromList('x'.codeUnits),
    name: '\u200E',
    mimeType: 'audio/mpeg',
  ),
);

Future<void> _pump(WidgetTester tester, Widget preview) async {
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => StratumThemeApplication(
        themes: defaultThemeSet,
        themeMode: ThemeMode.light,
        child: child!,
      ),
      home: Scaffold(
        body: Center(child: SizedBox(width: 100, child: preview)),
      ),
    ),
  );
  await tester.pump();
}

/// One press, then the viewer's motion to its end.
Future<void> _press(WidgetTester tester) async {
  await tester.tap(find.byType(StratumMediaPreview));
  await settleClips(tester);
}

void main() {
  late FakePlaybackFactory factory;

  setUp(() => factory = FakePlaybackFactory());

  for (final (kind, item) in [
    ('a video', _video),
    ('an audio file', (WidgetTester _) async => _audio()),
  ]) {
    testWidgets('one press on $kind opens the viewer with its clip started', (
      tester,
    ) async {
      await _pump(
        tester,
        StratumMediaPreview(item: await item(tester), playbackFactory: factory),
      );

      await _press(tester);

      expect(_viewer, findsOneWidget);
      expect(factory.all.single.value.isPlaying, isTrue);
    });
  }

  testWidgets('with no playback factory, a press opens the viewer with no '
      'clip to start', (tester) async {
    await _pump(tester, StratumMediaPreview(item: await _video(tester)));

    await _press(tester);

    final viewer = tester.widget<MediaViewer>(_viewer);
    expect(viewer.playbackFactory, isNull);
    expect(viewer.startFirstClip, isFalse);
  });

  testWidgets('screen reader role: a preview that plays says play and its '
      'kind, with its name when it has one', (tester) async {
    final semantics = tester.ensureSemantics();
    final video = await _video(tester);
    for (final (item, name, label) in [
      (video, null, 'Play video'),
      (video, 'Tour', 'Play video, Tour'),
      // A file has its own name, so only one of hidden characters is unnamed.
      (_audio(), null, 'Play audio, a.mp3'),
      (_unnamedAudio(), null, 'Play audio'),
      (_audio(), 'Memo', 'Play audio, Memo'),
    ]) {
      await _pump(
        tester,
        StratumMediaPreview(
          item: item,
          semanticLabel: name,
          playbackFactory: factory,
        ),
      );

      expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
    }
    semantics.dispose();
  });

  testWidgets('screen reader role: the open phrase of the app replaces the '
      'whole play phrase', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      StratumMediaPreview(
        item: await _video(tester),
        semanticLabel: 'Tour',
        openLabel: 'Watch it',
        playbackFactory: factory,
      ),
    );

    expect(find.bySemanticsLabel('Watch it'), findsOneWidget);
    semantics.dispose();
  });

  for (final (kind, item, label) in [
    (
      'an image',
      (WidgetTester tester) async =>
          MediaViewerItem.image(await readyPicture(tester)),
      'Open picture',
    ),
    (
      'a file that is no clip',
      (WidgetTester _) async => MediaViewerItem.file(_file('report.pdf')),
      'Open file, report.pdf',
    ),
    (
      'a video with no source and no file',
      (WidgetTester tester) => _video(tester, plays: false),
      'Open video',
    ),
  ]) {
    testWidgets('screen reader role: $kind still says open, and a press opens '
        'it without the factory', (tester) async {
      final semantics = tester.ensureSemantics();
      await _pump(
        tester,
        StratumMediaPreview(item: await item(tester), playbackFactory: factory),
      );
      expect(find.bySemanticsLabel(label), findsOneWidget);

      await _press(tester);

      expect(_viewer, findsOneWidget);
      expect(factory.calls, 0);
      semantics.dispose();
    });
  }

  testWidgets('screen reader role: with a press handler the preview says open, '
      'and the handler runs with no viewer', (tester) async {
    final semantics = tester.ensureSemantics();
    var presses = 0;
    await _pump(
      tester,
      StratumMediaPreview(
        item: await _video(tester),
        playbackFactory: factory,
        onPressed: () => presses++,
      ),
    );
    expect(find.bySemanticsLabel('Open video'), findsOneWidget);

    await _press(tester);

    expect(presses, 1);
    expect(_viewer, findsNothing);
    expect(factory.calls, 0);
    semantics.dispose();
  });

  for (final (state, isLoading, label) in [
    ('loading', true, 'Play video, Loading'),
    ('a failed picture', false, 'Play video, Cannot preview'),
  ]) {
    testWidgets(
      'screen reader role: under $state a press plays nothing and the '
      'name says why',
      (tester) async {
        final semantics = tester.ensureSemantics();
        await _pump(
          tester,
          StratumMediaPreview(
            item: isLoading
                ? await _video(tester)
                : const MediaViewerItem.video(
                    BrokenPicture(),
                    source: clipSource,
                  ),
            loading: isLoading,
            playbackFactory: factory,
          ),
        );
        await tester.pump();
        expect(find.bySemanticsLabel(label), findsOneWidget);

        await _press(tester);

        expect(_viewer, findsNothing);
        expect(factory.calls, 0);
        semantics.dispose();
      },
    );
  }
}
