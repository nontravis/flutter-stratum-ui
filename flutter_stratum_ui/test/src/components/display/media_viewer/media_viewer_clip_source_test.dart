import 'dart:async';
import 'dart:typed_data' show Uint8List;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/media_playback/video_playback_controller.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_failure.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_phase.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_playback_value.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_player/media_source.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_clip_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_play_badge.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_cannot_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_clip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_clip_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_cache.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/feedback/message/message_announcer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/media_playback/fake_playback_controller.dart';
import 'media_viewer_clip_host.dart';

const int _overLimit = kMediaViewerMaxPreviewBytes + 1;

/// The words the page tells a screen reader now.
List<String> _told(WidgetTester tester) => [
  for (final widget in tester.widgetList<MessageAnnouncer>(
    find.byType(MessageAnnouncer),
  ))
    widget.message,
];

/// Hands out a video that failed before the viewer got it, and stays so.
class _FailedFactory extends FakePlaybackFactory {
  @override
  VideoPlaybackController createVideo(MediaSource source) => _FailedVideo();
}

class _FailedVideo extends FakeVideoPlaybackController {
  new() {
    value = const MediaPlaybackValue(
      phase: MediaPlaybackPhase.failed,
      failure: MediaPlaybackFailure(canRetry: true),
    );
  }

  @override
  Future<void> play() async {}
}

void main() {
  late FakePlaybackFactory factory;
  late ClipLoader loader;
  setUp(() {
    factory = FakePlaybackFactory();
    loader = ClipLoader();
  });

  testWidgets("an item's source plays and its loader never runs", (
    tester,
  ) async {
    final poster = await readyPicture(tester);
    await openClips(tester, [
      MediaViewerItem.video(
        poster,
        source: clipSource,
        // The limit of a file does not bind what the engine streams.
        file: loader.file(byteSize: _overLimit),
      ),
    ], factory: factory);
    await pressBadge(tester);

    expect(factory.videos.single.source, clipSource);
    expect(loader.runs, isEmpty);
  });

  testWidgets('a path plays with no read of its content', (tester) async {
    const path = '/no/such/clip.mp4';
    final poster = await readyPicture(tester);
    await openClips(tester, [
      MediaViewerItem.video(
        poster,
        file: const MediaViewerFile.path(path, name: 'clip.mp4'),
      ),
    ], factory: factory);
    await tester.tapAt(const Offset(400, 422));
    await tester.pump();

    expect(factory.videos.single.source, const MediaSource.file(path));
    expect(factory.videos.single.value.isPlaying, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a path over the limit plays', (tester) async {
    final poster = await readyPicture(tester);
    await openClips(tester, [
      MediaViewerItem.video(
        poster,
        file: const MediaViewerFile.path(
          '/no/such/clip.mp4',
          name: 'clip.mp4',
          byteSize: _overLimit,
        ),
      ),
    ], factory: factory);
    await pressBadge(tester);

    expect(find.byType(MediaViewerCannotPreview), findsNothing);
    expect(factory.videos.single.value.isPlaying, isTrue);
  });

  testWidgets('bytes in memory play at the press', (tester) async {
    final poster = await readyPicture(tester);
    final bytes = Uint8List.fromList([1, 2, 3]);
    await openClips(tester, [
      MediaViewerItem.video(
        poster,
        file: MediaViewerFile.bytes(bytes, name: 'a.mov'),
      ),
    ], factory: factory);
    await tester.tapAt(const Offset(400, 422));
    await tester.pump();

    expect(
      factory.videos.single.source,
      MediaSource.bytes(bytes, mimeType: 'video/quicktime'),
    );
  });

  testWidgets('a loader runs at the press and once', (tester) async {
    final poster = await readyPicture(tester);
    final item = MediaViewerItem.video(poster, file: loader.file());
    await openClips(tester, [
      item,
      MediaViewerItem.image(poster),
    ], factory: factory);
    expect(loader.runs, isEmpty);

    // Play, pause, and play again, all while it runs.
    for (var i = 0; i < 3; i++) {
      await pressBadge(tester);
    }
    expect(loader.runs, hasLength(1));
    expect(factory.all, isEmpty);

    loader.runs.single.complete(Uint8List(8));
    await settleClips(tester);
    expect(factory.videos.single.value.isPlaying, isTrue);
    expect(factory.videos.single.source, isA<MediaBytesSource>());

    // The viewer keeps the file, so the next visit loads nothing.
    await pageBy(tester, 'Next');
    await pageBy(tester, 'Previous');
    await pressBadge(tester);
    expect(factory.videos, hasLength(2));
    expect(loader.runs, hasLength(1));
  });

  testWidgets('a pause while the loader runs keeps the clip from starting', (
    tester,
  ) async {
    final poster = await readyPicture(tester);
    await openClips(tester, [
      MediaViewerItem.video(poster, file: loader.file()),
    ], factory: factory);
    await pressBadge(tester);
    await pressBadge(tester);
    loader.runs.single.complete(Uint8List(8));
    await settleClips(tester);

    expect(factory.all, isEmpty);
    expect(find.byType(VideoPlayBadge), findsOneWidget);
    expect(find.byType(StratumSpinnerIndeterminate), findsNothing);

    await pressBadge(tester);
    expect(factory.videos.single.value.isPlaying, isTrue);
    expect(loader.runs, hasLength(1));
  });

  testWidgets("its wait and its throw show the players' look, and Retry runs "
      'it again', (tester) async {
    final semantics = tester.ensureSemantics();
    final poster = await readyPicture(tester);
    await openClips(tester, [
      MediaViewerItem.video(poster, file: loader.file()),
    ], factory: factory);
    await pressBadge(tester);
    expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);
    expect(_told(tester), ['Loading']);

    final reports = <FlutterErrorDetails>[];
    final report = FlutterError.onError;
    FlutterError.onError = reports.add;
    loader.runs.single.completeError(StateError('offline'));
    await settleClips(tester);
    FlutterError.onError = report;
    expect(reports, hasLength(1));
    expect(find.text('Video unavailable'), findsOneWidget);
    expect(find.byType(MediaViewerCannotPreview), findsNothing);

    await tester.tap(find.text('Retry'));
    await settleClips(tester);
    expect(loader.runs, hasLength(2));
    expect(find.byType(StratumSpinnerIndeterminate), findsOneWidget);

    loader.runs.last.complete(Uint8List(8));
    await settleClips(tester);
    expect(factory.videos.single.commands, ['load']);
    expect(find.byType(VideoPlayBadge), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('screen reader: a load that goes on in the engine is told once', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final gate = Completer<void>();
    factory.onVideo = (video) => video.loadGate = gate;
    final poster = await readyPicture(tester);
    await openClips(tester, [
      MediaViewerItem.video(poster, file: loader.file()),
    ], factory: factory);
    await pressBadge(tester);
    final first = tester.state(find.byType(MessageAnnouncer));

    loader.runs.single.complete(Uint8List(8));
    await settleClips(tester);

    expect(factory.videos.single.openCount, 1);
    expect(_told(tester), ['Loading']);
    expect(tester.state(find.byType(MessageAnnouncer)), same(first));
    semantics.dispose();
  });

  testWidgets('screen reader: a sound whose loader throws is told as a sound', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await openClips(tester, [
      MediaViewerItem.file(loader.file(name: 'a.mp3')),
    ], factory: factory);
    await tester.tap(iconButton('Play'));
    await tester.pump();
    final report = FlutterError.onError;
    FlutterError.onError = (_) {};
    loader.runs.single.completeError(StateError('offline'));
    await settleClips(tester);
    FlutterError.onError = report;

    expect(_told(tester), ['Audio unavailable']);
    semantics.dispose();
  });

  testWidgets('a page left during the load starts nothing', (tester) async {
    final poster = await readyPicture(tester);
    await openClips(tester, [
      MediaViewerItem.video(poster, file: loader.file()),
      MediaViewerItem.image(poster),
    ], factory: factory);
    await pressBadge(tester);
    await pageBy(tester, 'Next');
    loader.runs.single.complete(Uint8List(8));
    await settleClips(tester);

    expect(factory.all, isEmpty);
    expect(tester.takeException(), isNull);
  });

  for (final how in ['as the page slides away', 'as the viewer closes']) {
    testWidgets('a loader that ends $how makes no engine', (tester) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [
        MediaViewerItem.video(poster, file: loader.file()),
        MediaViewerItem.image(poster),
      ], factory: factory);
      await pressBadge(tester);
      if (how == 'as the viewer closes') {
        Navigator.of(tester.element(find.byType(MediaViewer))).pop();
      } else {
        await tapSide(tester, iconButton('Next'));
      }
      await tester.pump(const Duration(milliseconds: 30));
      await tester.pump(const Duration(milliseconds: 30));
      loader.runs.single.complete(Uint8List(8));
      await settleClips(tester);

      expect(factory.calls, 0);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets("a factory's controller that failed already shows the players' "
      'failure look', (tester) async {
    final poster = await readyPicture(tester);
    await openClips(tester, [
      MediaViewerItem.video(poster, source: clipSource),
    ], factory: _FailedFactory());
    await pressBadge(tester);

    expect(find.text('Video unavailable'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    expect(find.byType(VideoPlayBadge), findsNothing);
  });

  group('a factory that throws', () {
    for (final (what, isLoaded) in [
      ('at once', false),
      ('after a loader ended', true),
    ]) {
      testWidgets("$what shows the players' failure look, and Retry asks it "
          'again', (tester) async {
        factory.isBroken = true;
        final poster = await readyPicture(tester);
        await openClips(tester, [
          MediaViewerItem.video(
            poster,
            source: isLoaded ? null : clipSource,
            file: isLoaded ? loader.file() : null,
          ),
        ], factory: factory);
        final reports = await reportsOf(() async {
          await pressBadge(tester);
          if (isLoaded) loader.runs.single.complete(Uint8List(8));
          await settleClips(tester);
        });

        expect(reports.single.exception, isA<StateError>());
        expect(reports.single.silent, isTrue);
        expect(tester.takeException(), isNull);
        expect(find.text('Video unavailable'), findsOneWidget);
        expect(find.byType(VideoPlayBadge), findsNothing);

        factory.isBroken = false;
        await tester.tap(find.text('Retry'));
        await settleClips(tester);
        expect(factory.calls, 2);
        expect(factory.videos.single.commands, ['load']);
        expect(find.byType(VideoPlayBadge), findsOneWidget);
        expect(loader.runs, hasLength(isLoaded ? 1 : 0));
      });
    }

    testWidgets('for a sound shows it in the player, also when the viewer '
        'starts it', (tester) async {
      factory.isBroken = true;
      final reports = await reportsOf(
        () => openClips(
          tester,
          const [
            MediaViewerItem.file(
              MediaViewerFile.path('/files/a.mp3', name: 'a.mp3'),
            ),
          ],
          factory: factory,
          startFirstClip: true,
        ),
      );

      expect(reports, hasLength(1));
      expect(find.text('Audio unavailable'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });
  });

  group('bytes and a loader over the limit show the card', () {
    testWidgets('at once when an action finds it out, whose loader never runs '
        'again', (tester) async {
      final poster = await readyPicture(tester);
      final item = MediaViewerItem.video(poster, file: loader.file());
      await openClips(tester, [
        item,
        MediaViewerItem.image(poster),
      ], factory: factory);
      final files = tester.widget<MediaViewerPage>(pageAt(1)).files!;
      final bytes = files.bytesOf(item);
      expect(find.byType(VideoPlayBadge), findsOneWidget);

      loader.runs.single.complete(Uint8List(_overLimit));
      await bytes;
      await settleClips(tester);
      expect(find.byType(MediaViewerCannotPreview), findsOneWidget);
      expect(find.byType(VideoPlayBadge), findsNothing);

      await pageBy(tester, 'Next');
      await pageBy(tester, 'Previous');
      expect(find.byType(MediaViewerCannotPreview), findsOneWidget);
      expect(loader.runs, hasLength(1));
    });

    testWidgets('and take the focus from the badge to the item', (
      tester,
    ) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [
        MediaViewerItem.video(poster, file: loader.file()),
      ], factory: factory);
      final badge = find.descendant(
        of: find.byType(MediaViewerClipPage),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Focus &&
              widget.focusNode?.debugLabel == 'MediaViewerClipSession',
        ),
      );
      tester.widget<Focus>(badge.first).focusNode!.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      loader.runs.single.complete(Uint8List(_overLimit));
      await settleClips(tester);

      expect(find.byType(MediaViewerCannotPreview), findsOneWidget);
      expectItemFocused();
    });

    testWidgets('for a stated size, with no press and no load', (tester) async {
      final poster = await readyPicture(tester);
      await openClips(
        tester,
        [
          MediaViewerItem.video(
            poster,
            file: loader.file(byteSize: _overLimit),
          ),
        ],
        factory: factory,
        startFirstClip: true,
      );

      expect(find.byType(MediaViewerCannotPreview), findsOneWidget);
      expect(find.text('Cannot preview'), findsOneWidget);
      expect(find.text('Retry'), findsNothing);
      expect(find.byType(VideoPlayBadge), findsNothing);
      expect(loader.runs, isEmpty);
      expect(factory.all, isEmpty);
    });

    testWidgets('for bytes in memory', (tester) async {
      await openClips(tester, [
        MediaViewerItem.file(
          MediaViewerFile.bytes(Uint8List(_overLimit), name: 'a.mp3'),
        ),
      ], factory: factory);

      expect(find.byType(MediaViewerCannotPreview), findsOneWidget);
    });

    testWidgets('for what a loader returned, which a screen reader hears', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final poster = await readyPicture(tester);
      await openClips(tester, [
        MediaViewerItem.video(poster, file: loader.file()),
      ], factory: factory);
      await pressBadge(tester);
      loader.runs.single.complete(Uint8List(_overLimit));
      await settleClips(tester);

      expect(find.byType(MediaViewerCannotPreview), findsOneWidget);
      expect(_told(tester), ['Cannot preview']);
      expect(factory.all, isEmpty);
      semantics.dispose();
    });
  });

  group('with nothing to play it, a clip looks as it did', () {
    testWidgets('a video keeps its poster and its "Video" badge', (
      tester,
    ) async {
      final poster = await readyPicture(tester);
      await openClips(tester, [
        MediaViewerItem.video(poster, source: clipSource),
      ]);

      expect(find.byType(StratumBadge), findsOneWidget);
      expect(find.byType(VideoPlayBadge), findsNothing);
    });

    testWidgets('a covered clip keeps its cover alone', (tester) async {
      final cover = await readyPicture(tester);
      await openClips(tester, [
        MediaViewerItem.file(loader.file(), cover: cover),
      ]);

      expect(
        find.descendant(of: pageAt(1), matching: find.byType(RawImage)),
        findsOneWidget,
      );
      expect(find.byType(StratumBadge), findsNothing);
      expect(find.byType(VideoPlayBadge), findsNothing);
    });

    testWidgets('a bare clip keeps its file mark', (tester) async {
      await openClips(tester, [
        MediaViewerItem.file(loader.file(name: 'a.mp3')),
      ]);

      final mark = find.descendant(
        of: pageAt(1),
        matching: find.byType(MediaViewerFileMark),
      );
      expect(tester.getSize(mark).height, mediaViewerPageMarkSize);
      expect(iconButton('Play'), findsNothing);
    });

    testWidgets('a video with neither source nor file does so with a factory '
        'too', (tester) async {
      final poster = await readyPicture(tester);
      await openClips(
        tester,
        [MediaViewerItem.video(poster)],
        factory: factory,
        startFirstClip: true,
      );

      expect(find.byType(StratumBadge), findsOneWidget);
      expect(find.byType(VideoPlayBadge), findsNothing);
      expect(factory.all, isEmpty);
    });
  });

  test('the engine is told the type a file declares, else that of its '
      'extension, else the common one of its kind', () {
    for (final (name, declared, kind, type) in const [
      ('a.mp4', 'video/webm; codecs=vp9', MediaClipKind.video, 'video/webm'),
      ('a.WAV', 'application/octet-stream', MediaClipKind.audio, 'audio/wav'),
      ('clip', null, MediaClipKind.video, 'video/mp4'),
      ('sound.bin', null, MediaClipKind.audio, 'audio/mpeg'),
    ]) {
      expect(
        clipMimeTypeOf(
          MediaViewerFile.path('/a', name: name, mimeType: declared),
          kind,
        ),
        type,
        reason: name,
      );
    }
  });

  testWidgets('a clip that has been left gives its file back to the cache', (
    tester,
  ) async {
    final poster = await readyPicture(tester);
    // Two of them are over what the viewer keeps.
    const size = kMediaViewerFileCacheBytes * 5 ~/ 8;
    await openClips(tester, [
      MediaViewerItem.video(poster, file: loader.file()),
      MediaViewerItem.video(poster, file: loader.file(name: 'b.mp4')),
      MediaViewerItem.image(poster),
      MediaViewerItem.image(poster),
    ], factory: factory);

    Future<void> play() async {
      await pressBadge(tester);
      loader.runs.last.complete(Uint8List(size));
      await settleClips(tester);
    }

    await play();
    await pageBy(tester, 'Next');
    await play();
    await pageBy(tester, 'Next');
    await pageBy(tester, 'Next');
    for (var i = 0; i < 3; i++) {
      await pageBy(tester, 'Previous');
    }
    await pressBadge(tester);

    expect(loader.runs, hasLength(3));
  });
}
