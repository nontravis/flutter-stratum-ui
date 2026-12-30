// The flight, the badge, and what an item plays and draws are internal, and are what the tests look at.
// ignore_for_file: invalid_use_of_internal_member

import 'dart:async';
import 'dart:convert' show utf8;
import 'dart:typed_data' show Uint8List;
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show LogicalKeyboardKey, rootBundle;
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_flight.dart';
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_clip_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_ready_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/thumb_hash_image.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_play_badge.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/control/toggle/right_toggle.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_caption.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_cannot_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_delete_action.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_delete_confirm.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_text_file.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_top_bar.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_stratum_ui_media_actions/flutter_stratum_ui_media_actions.dart'
    show MediaViewerPdfPreviewer;
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_page.dart'
    show MediaViewerPdfPage;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;
import 'package:stratum_ui_widgetbook/control/media_player_presets.dart';
import 'package:stratum_ui_widgetbook/display/image_knobs.dart'
    show thumbHashPresets;
import 'package:stratum_ui_widgetbook/display/media_viewer.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/display/media_viewer_knobs.dart';
import 'package:stratum_ui_widgetbook/display/sample_load.dart';
import 'package:stratum_ui_widgetbook/kit/story_set.dart';

import '../support/open_story.dart';

final _page = stories.MediaViewerComponent;

const _frame = Duration(milliseconds: 60);

Rect _rectOf(WidgetTester tester, Element element) =>
    tester.getRect(find.byElementPredicate((e) => e == element));

/// The rects of the launcher's resting thumbnails.
List<Rect> _thumbnails(WidgetTester tester) => [
  for (final e in find.byType(StratumImage).evaluate()) _rectOf(tester, e),
];

/// The rect of the picture the open or close flight draws.
Rect? _flyingRect(WidgetTester tester) {
  final picture = find.descendant(
    of: find.byType(SharedElementFlightView),
    matching: find.byType(RawImage),
  );
  return picture.evaluate().isEmpty ? null : tester.getRect(picture.first);
}

void _expectFlying(Rect? flying, Rect thumbnail, Size window, String when) {
  expect(flying, isNotNull, reason: 'no picture flies $when');
  expect(
    flying!.width,
    allOf(greaterThan(thumbnail.width), lessThan(window.width)),
    reason: '$when: picture $flying, thumbnail $thumbnail, window $window',
  );
  expect(
    flying.height,
    allOf(greaterThan(thumbnail.height), lessThan(window.height)),
    reason: '$when: picture $flying, thumbnail $thumbnail, window $window',
  );
}

Future<List<Rect>> _openPlayground(WidgetTester tester) async {
  await openStory<StratumImage>(
    tester,
    '${_page.fullPath}/${StoryNames.playground}',
    catalog: [_page],
  );
  return _thumbnails(tester);
}

Size _windowOf(WidgetTester tester) =>
    tester.view.physicalSize / tester.view.devicePixelRatio;

/// The largest gap, over red, green, and blue, between the average colours of
/// the ThumbHash [hash] preview and of the asset picture [assetName].
Future<double> _colourGap(String hash, String assetName) async {
  final preview = await _firstImage(ThumbHashImage.tryParse(hash)!);
  final bytes = await rootBundle.load(assetName);
  final codec = await ui.instantiateImageCodec(bytes.buffer.asUint8List());
  final picture = (await codec.getNextFrame()).image;
  final previewAverage = await _averageColour(preview);
  final pictureAverage = await _averageColour(picture);
  return [
    for (var c = 0; c < 3; c++) (previewAverage[c] - pictureAverage[c]).abs(),
  ].reduce((a, b) => a > b ? a : b);
}

Future<ui.Image> _firstImage(ImageProvider provider) {
  final completer = Completer<ui.Image>();
  late final ImageStreamListener listener;
  final stream = provider.resolve(ImageConfiguration.empty);
  listener = ImageStreamListener((info, _) {
    stream.removeListener(listener);
    completer.complete(info.image);
  });
  stream.addListener(listener);
  return completer.future;
}

Future<List<double>> _averageColour(ui.Image image) async {
  final data = (await image.toByteData())!.buffer.asUint8List();
  final pixels = data.length ~/ 4;
  return [
    for (var c = 0; c < 3; c++)
      [for (var i = c; i < data.length; i += 4) data[i]]
              .reduce((a, b) => a + b) /
          pixels,
  ];
}

/// How far, per colour channel out of 255, a preview may stray from its
/// picture's average; a hash of another picture strays by far more.
const _colourTolerance = 24.0;

/// Opens the files scenario and its viewer, and returns the viewer's widget.
///
/// [confirm] false turns the scene's confirm toggle off first, and
/// [waitsForSlow] false returns while the slow image still loads.
Future<MediaViewer> _openFiles(
  WidgetTester tester, {
  bool confirm = true,
  bool waitsForSlow = true,
}) async {
  await openScenario<StratumButton>(
    tester,
    '${_page.fullPath}/${StoryNames.example}',
    'Cloud storage - preview files and act on them',
    catalog: [_page],
  );
  if (!confirm) {
    await tester.tap(find.byType(StratumRightToggle).first);
    await tester.pumpAndSettle();
  }
  await tester.tap(find.byType(StratumButton));
  // A spinner may still turn, so the frames are counted.
  for (var i = 0; i < 10; i++) {
    await tester.pump(_frame);
  }
  if (waitsForSlow) await tester.pump(SampleLoad.slowDelay);
  return tester.widget<MediaViewer>(find.byType(MediaViewer));
}

MediaViewerDeleteAction _deleteOf(MediaViewer viewer) => [
  for (final action in viewer.actions)
    if (action case MediaViewerReadyEntry(
      :final MediaViewerDeleteAction action,
    ))
      action,
].single;

/// Each of [viewers] takes its clips' controllers from the sample factory,
/// which opens no engine.
void _expectSampleFactory(Iterable<MediaViewer> viewers) {
  expect(viewers, isNotEmpty);
  for (final viewer in viewers) {
    final video = viewer.playbackFactory!.createVideo(sampleVideoSource);
    final audio = viewer.playbackFactory!.createAudio(sampleAudioSource);
    expect(video, isA<SampleVideoController>());
    expect(audio, isA<SamplePlaybackController>());
    video.dispose();
    audio.dispose();
  }
}

/// Opens the Accessibility scenario, and finishes its PDF in real time: the
/// PDF engine outlives a test, and a load left in a test's fake time would
/// hold up each later open.
Future<void> _openViewersOfAccessibility(WidgetTester tester) async {
  await openAccessibilityScenario<MediaViewer>(
    tester,
    _page,
    StoryNames.highContrast,
  );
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
    await tester.pump(_frame);
    if (hasDrawn()) after++;
  }
  expect(hasDrawn(), isTrue, reason: 'the PDF never drew');
}

Uint8List _bytesOf(MediaViewerFile file) =>
    (file as MediaViewerBytesFile).bytes;

void main() {
  testWidgets('the files and actions story opens a viewer whose pages cover '
      'every file kind', (tester) async {
    final viewer = await _openFiles(tester);

    final files = {
      for (final item in viewer.items) item.file!.name: item.file!,
    };
    expect({
      for (final file in files.values) previewKindOf(file),
    }, MediaViewerPreviewKind.values.toSet());
    // A PDF, a clip, a document, and a text file to press Copy and Open on.
    expect(
      files.keys,
      containsAll([
        'itinerary.pdf',
        'boat-trip.mp4',
        'lease.docx',
        'trip-notes.txt',
      ]),
    );
    expect(previewKindOf(files['logo.svg']!), MediaViewerPreviewKind.none);
    expect(_bytesOf(files['empty.txt']!), isEmpty);
    expect(
      _bytesOf(files['long-log.log']!).length,
      greaterThan(kMediaViewerTextMaxBytes),
    );
    expect(
      () => utf8.decode(_bytesOf(files['broken.txt']!)),
      throwsFormatException,
    );
    final failing = files['unreachable.txt']! as MediaViewerLoadedFile;
    await expectLater(failing.load((_) {}), throwsStateError);
    expect(
      [
        for (final action in viewer.actions)
          (action as MediaViewerReadyEntry).action.role,
      ],
      [
        MediaViewerReadyRole.download,
        MediaViewerReadyRole.share,
        MediaViewerReadyRole.copy,
        MediaViewerReadyRole.openWith,
        MediaViewerReadyRole.delete,
      ],
    );
    expect(_deleteOf(viewer).confirm, isTrue);
    expect(viewer.previewers, [isA<MediaViewerPdfPreviewer>()]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the clip knobs reach the viewer the Playground opens', (
    tester,
  ) async {
    await openStory<StratumImage>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: [_page],
      knobs: const {'startFirstClip': 'true', 'playerLabels': 'Sample words'},
    );
    await tester.tapAt(_thumbnails(tester).first.center);
    await tester.pumpAndSettle();

    final viewer = tester.widget<MediaViewer>(find.byType(MediaViewer));
    expect(viewer.startFirstClip, isTrue);
    expect(viewer.playbackFactory, isNull);
    expect(viewer.playerLabels?.play, 'Play the clip');
  });

  testWidgets('the Playground passes the ready factory when the knob picks '
      'it', (tester) async {
    await openStory<StratumImage>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: [_page],
      knobs: const {'playbackFactory': 'Ready factory'},
    );
    await tester.tapAt(_thumbnails(tester).first.center);
    await tester.pumpAndSettle();

    expect(
      tester.widget<MediaViewer>(find.byType(MediaViewer)).playbackFactory,
      isA<MediaFilePlaybackFactory>(),
    );
  });

  testWidgets('a clip of the files example plays on a sample controller', (
    tester,
  ) async {
    _expectSampleFactory([await _openFiles(tester)]);
  });

  for (final scenario in [
    'Chat - tap a photo in a message',
    'Photo library - open a gallery grid',
    'Shop - one product photo with app actions',
  ]) {
    testWidgets('a clip of the example "$scenario" plays on a sample '
        'controller', (tester) async {
      await openScenario<StratumImage>(
        tester,
        '${_page.fullPath}/${StoryNames.example}',
        scenario,
        catalog: [_page],
      );
      final button = find.widgetWithText(StratumButton, 'Open the viewer');
      await tester.tap(
        button.evaluate().isEmpty ? find.byType(StratumImage).first : button,
      );
      await tester.pumpAndSettle();
      // The gallery's slow picture waits on a timer.
      await tester.pump(SampleLoad.slowDelay);

      _expectSampleFactory(tester.widgetList(find.byType(MediaViewer)));
    });
  }

  testWidgets('a sample video of the files example brings its bar once it '
      'plays', (tester) async {
    final viewer = await _openFiles(tester);
    tester
        .state<MediaViewerState>(find.byType(MediaViewer))
        .showItem(
          viewer.items.indexWhere((item) => item.file!.name == 'boat-trip.mp4'),
        );
    for (var i = 0; i < 10; i++) {
      await tester.pump(_frame);
    }
    await tester.tap(find.bySemanticsLabel(RegExp('^Play, ')));
    for (var i = 0; i < 10; i++) {
      await tester.pump(_frame);
    }

    expect(find.bySemanticsLabel('Pause'), findsOneWidget);
    expect(find.byType(VideoPlayBadge), findsNothing);
  });

  testWidgets('a clip of the Accessibility story plays on a sample '
      'controller', (tester) async {
    await _openViewersOfAccessibility(tester);

    _expectSampleFactory(tester.widgetList(find.byType(MediaViewer)));
  });

  testWidgets('a clip of the Variants story plays on a sample controller', (
    tester,
  ) async {
    await openStory<StratumImage>(
      tester,
      '${_page.fullPath}/${StoryNames.variants}',
      catalog: [_page],
    );
    await tester.tap(find.byType(StratumImage).first);
    await tester.pumpAndSettle();

    _expectSampleFactory(tester.widgetList(find.byType(MediaViewer)));
  });

  testWidgets('the Clips set holds a video from an asset, one from a loader, '
      'one that fails, a sound with a cover, one without, and a captioned '
      'video, each picture with its preview', (tester) async {
    await openStory<StratumImage>(
      tester,
      '${_page.fullPath}/${StoryNames.playground}',
      catalog: [_page],
      knobs: const {'items': 'Clips'},
    );
    await tester.tapAt(_thumbnails(tester).first.center);
    await tester.pumpAndSettle();
    final items = tester.widget<MediaViewer>(find.byType(MediaViewer)).items;

    // What the viewer draws and plays each item as.
    expect(
      [for (final item in items) item.clipKind],
      [
        MediaClipKind.video,
        MediaClipKind.video,
        MediaClipKind.video,
        MediaClipKind.audio,
        MediaClipKind.audio,
        MediaClipKind.video,
      ],
    );
    expect(
      [for (final item in items) item.picture != null],
      [true, true, true, true, false, true],
    );
    expect(
      [for (final item in items) item.preview != null],
      [true, true, true, true, false, true],
    );

    final [asset, loaded, failing, ...] = items;
    final captioned = items.last;
    expect(asset.source, sampleVideoSource);
    expect(loaded.source, isNull);
    final bytes = await tester.runAsync(
      () => (loaded.file! as MediaViewerLoadedFile).load((_) {}),
    );
    expect(bytes!.length, greaterThan(1000));
    await expectLater(
      (failing.file! as MediaViewerLoadedFile).load((_) {}),
      throwsStateError,
    );
    expect(captioned.captionTracks, sampleCaptionTracks);
    expect(captioned.initialCaptionTrack, sampleCaptionTracks.first);
  });

  testWidgets('Download and Share are the two buttons on the bar for each item '
      'with a file, and the other actions sit in More', (tester) async {
    await _openPlayground(tester);
    final context = tester.element(find.byType(StratumImage).first);
    final samples = {
      for (final preset in mediaSetPresets) ...?preset.build(context),
    };
    expect(
      [
        for (final sample in samples)
          if (sample.file == null) sample,
      ],
      [mediaFailedSample],
    );
    final actions = mediaReadyActions(context);
    final items = [
      for (final sample in samples)
        if (sample.file != null) sample.toItem(context, null),
      ...mediaFileItems(context),
    ];
    unawaited(
      showMediaViewer(
        context,
        items: items,
        actions: actions,
        useRootNavigator: false,
      ),
    );
    await tester.pump();
    await tester.pump(_frame);
    Iterable<String> bar() => tester
        .widgetList<StratumIconButton>(
          find.descendant(
            of: find.byType(MediaViewerTopBar),
            matching: find.byType(StratumIconButton),
          ),
        )
        .map((button) => button.semanticLabel)
        .where((label) => !label.startsWith('Zoom'));

    /// The labels of the More rows, without the zoom rows of a small window.
    Iterable<String> more() => tester
        .widget<StratumPopupMenu>(
          find.descendant(
            of: find.byType(MediaViewerTopBar),
            matching: find.byType(StratumPopupMenu),
          ),
        )
        .items
        .whereType<StratumMenuItemAction>()
        .map((row) => row.label)
        .where((label) => !label.startsWith('Zoom'));

    bool canRun(MediaViewerReadyRole role, MediaViewerItem item) => actions
        .whereType<MediaViewerReadyEntry>()
        .map((entry) => entry.action)
        .singleWhere((action) => action.role == role)
        .canRun(item);

    final bars = <String, List<String>>{};
    final menus = <List<String>>[];
    final reports = <FlutterErrorDetails>[];
    final onError = FlutterError.onError;
    FlutterError.onError = reports.add;
    try {
      for (final (index, item) in items.indexed) {
        tester
            .state<MediaViewerState>(find.byType(MediaViewer))
            .showItem(index);
        for (var i = 0; i < 10; i++) {
          await tester.pump(_frame);
        }
        bars['$index ${item.file?.name}'] = bar().toList();
        menus.add(more().toList());
      }
    } finally {
      FlutterError.onError = onError;
    }

    expect(bars, {
      for (final name in bars.keys) name: ['Download', 'Share', 'More'],
    });
    expect(bars, hasLength(items.length));
    expect(menus, [
      for (final item in items)
        [
          if (canRun(MediaViewerReadyRole.copy, item)) 'Copy',
          if (canRun(MediaViewerReadyRole.openWith, item)) 'Open with',
          'Delete',
        ],
    ]);
    expect(menus.first, ['Copy', 'Open with', 'Delete']);
    // The one file whose load fails on purpose.
    expect(
      reports.map((report) => report.exception),
      everyElement(isStateError),
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('the slow image of the files and actions story shows its blur in '
      'the strip, then its picture', (tester) async {
    await _openFiles(tester, waitsForSlow: false);
    final thumbnail = find.descendant(
      of: find
          .descendant(
            of: find.byType(MediaViewerStrip),
            matching: find.byType(StratumInkWell),
          )
          .first,
      matching: find.byType(RawImage),
    );
    // The picture fades in over the blur, last of the two.
    int width() => tester.widget<RawImage>(thumbnail.last).image!.width;
    // A ThumbHash decodes to 32 px at most.
    expect(width(), lessThanOrEqualTo(32));

    await tester.pump(SampleLoad.slowDelay);
    // The picture is read and decoded off the fake clock.
    for (var i = 0; i < 500 && width() <= 32; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(_frame);
    }

    expect(width(), greaterThan(32));
    expect(tester.takeException(), isNull);
  });

  testWidgets('each page of the files and actions story lands on the look of '
      'its kind', (tester) async {
    final viewer = await _openFiles(tester);
    final state = tester.state<MediaViewerState>(find.byType(MediaViewer));

    Finder on(Finder page, Finder matching) =>
        find.descendant(of: page, matching: matching);

    /// The page of the file named [name], once it shows [look] alone.
    Future<Finder> show(String name, Finder look) async {
      final index = viewer.items.indexWhere((item) => item.file!.name == name);
      final page = find.byWidgetPredicate(
        (widget) =>
            widget is MediaViewerPage &&
            identical(widget.item, viewer.items[index]),
      );
      state.showItem(index);
      // An asset loads and a file is checked off the fake clock, and a
      // spinner never settles.
      bool hasLanded() => on(page, look).evaluate().length == 1;
      for (var i = 0; i < 10 || (i < 500 && !hasLanded()); i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(_frame);
      }
      return page;
    }

    final card = find.byType(MediaViewerCannotPreview);
    final retry = find.widgetWithText(StratumButton, 'Retry');

    var page = await show('sunset.png', find.byType(RawImage));
    expect(on(page, find.byType(RawImage)), findsOneWidget);
    expect(on(page, card), findsNothing);

    page = await show(
      'trip-notes.txt',
      find.textContaining('Meet at the pier.'),
    );
    expect(on(page, find.textContaining('Meet at the pier.')), findsOneWidget);
    expect(on(page, card), findsNothing);

    page = await show('empty.txt', find.text('Empty file'));
    expect(on(page, find.text('Empty file')), findsOneWidget);

    page = await show('long-log.log', find.byType(Scrollable));
    final tooLong = on(page, find.textContaining('This file is too long'));
    final position = tester
        .state<ScrollableState>(on(page, find.byType(Scrollable)).first)
        .position;
    // The list is lazy, so its end moves as more of it is laid out.
    for (var i = 0; i < 20 && tooLong.evaluate().isEmpty; i++) {
      position.jumpTo(position.maxScrollExtent);
      await tester.pump(_frame);
    }
    expect(tooLong, findsOneWidget);

    for (final name in ['logo.svg', 'broken.txt', 'backup.zip']) {
      page = await show(name, card);
      expect(on(page, card), findsOneWidget, reason: name);
      expect(on(page, retry), findsNothing, reason: name);
    }

    // A clip plays in place: a sound under its file mark, a video under its
    // play button.
    for (final (name, look) in [
      ('voice-memo.mp3', find.byType(FileMark)),
      ('boat-trip.mp4', find.byType(VideoPlayBadge)),
    ]) {
      page = await show(name, look);
      expect(on(page, look), findsOneWidget, reason: name);
      expect(on(page, card), findsNothing, reason: name);
    }
    expect(tester.takeException(), isNull);

    final reports = <FlutterErrorDetails>[];

    /// The page of the file named [name] once it shows [look]; what it reports
    /// goes to [reports] alone.
    Future<Finder> showFailing(String name, Finder look) async {
      reports.clear();
      final onError = FlutterError.onError;
      FlutterError.onError = reports.add;
      try {
        return await show(name, look);
      } finally {
        // An expectation that fails reports here too.
        FlutterError.onError = onError;
      }
    }

    final broken = find.text("The file couldn't be opened.");
    page = await showFailing('ticket.pdf', broken);
    expect(on(page, broken), findsOneWidget);
    expect(on(page, retry), findsNothing);
    expect('${reports.single.exception}', contains('PDF does not open'));
    expect(reports.single.silent, isTrue);

    final failed = find.text("Couldn't load the file. Try again.");
    page = await showFailing('unreachable.txt', failed);
    expect(on(page, failed), findsOneWidget);
    expect(on(page, retry), findsOneWidget);
    expect(reports.single.exception, isStateError);
    expect(reports.single.silent, isTrue);
  });

  testWidgets('the files and actions story deletes at once with its confirm '
      'toggle off', (tester) async {
    final viewer = await _openFiles(tester, confirm: false);
    expect(_deleteOf(viewer).confirm, isFalse);

    // Delete sits in More, whose menu opens on the root navigator, so the
    // action is called as the viewer calls it.
    expect(await _deleteOf(viewer).onDelete(viewer.items.first), isTrue);
    await tester.pump(_frame);

    expect(find.text('Delete called'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the Accessibility story shows a file page, a card, a text page, '
      'a PDF page, and the delete prompt', (tester) async {
    await _openViewersOfAccessibility(tester);

    final shown = [
      for (final viewer in tester.widgetList<MediaViewer>(
        find.byType(MediaViewer),
      ))
        ?viewer.items.single.file?.name,
    ];
    expect(shown, [
      // The video item, the clip that failed, then the file page.
      'boat-trip.mp4',
      'boat-trip.mp4',
      'boat-trip.mp4',
      'backup.zip',
      'trip-notes.txt',
      'itinerary.pdf',
    ]);
    expect(find.byType(MediaViewerCannotPreview), findsOneWidget);
    expect(find.textContaining('Meet at the pier.'), findsOneWidget);
    expect(find.byType(MediaViewerDeletePrompt), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the high contrast states show a clip that failed', (
    tester,
  ) async {
    await _openViewersOfAccessibility(tester);

    final viewer = find.byWidgetPredicate(
      (widget) => widget is MediaViewer && widget.startFirstClip,
    );
    expect(viewer, findsOneWidget);
    expect(
      find.descendant(of: viewer, matching: find.text('Video unavailable')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: viewer,
        matching: find.widgetWithText(StratumButton, 'Retry'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the viewer opened from a stage page flies from the '
      'thumbnail', (tester) async {
    final resting = await _openPlayground(tester);

    await tester.tap(find.byType(StratumImage).first);
    // The route's first frame, then the one that draws the flight.
    await tester.pump();
    await tester.pump();
    await tester.pump(_frame);

    _expectFlying(
      _flyingRect(tester),
      resting.first,
      _windowOf(tester),
      'mid-open',
    );
    await tester.pumpAndSettle();
  });

  testWidgets('the viewer closed on a stage page flies back to the '
      'thumbnail', (tester) async {
    final resting = await _openPlayground(tester);
    await tester.tap(find.byType(StratumImage).first);
    await tester.pumpAndSettle();

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    await tester.pump();
    await tester.pump(_frame);

    _expectFlying(
      _flyingRect(tester),
      resting.first,
      _windowOf(tester),
      'mid-close',
    );
    await tester.pumpAndSettle();
  });

  testWidgets('each preview hash of the viewer samples fits its own picture', (
    tester,
  ) async {
    await tester.pumpWidget(const SizedBox());
    final samples = {
      for (final sample in [
        ...mediaGallerySamples,
        mediaSlowSample,
        mediaFailedSample,
        ...mediaSetPresets
            .singleWhere((preset) => preset.name == 'Clips')
            .build(tester.element(find.byType(SizedBox)))!,
      ])
        if (sample.previewHash != null) sample.id: sample,
    };

    final gaps = (await tester.runAsync(
      () => Future.wait([
        for (final sample in samples.values)
          _colourGap(
            sample.previewHash!,
            (sample.picture as AssetImage).assetName,
          ),
      ]),
    ))!;

    expect(gaps, isNotEmpty);
    for (final gap in gaps) {
      expect(gap, lessThan(_colourTolerance));
    }
  });

  testWidgets(
    'the sample ThumbHash of the image page fits the sunset picture',
    (tester) async {
      await tester.pumpWidget(const SizedBox());
      final context = tester.element(find.byType(SizedBox));
      final hash = thumbHashPresets.last.build(context)!;

      final gap = (await tester.runAsync(
        () => _colourGap(hash, 'assets/sample_sunset.png'),
      ))!;

      expect(gap, lessThan(_colourTolerance));
    },
  );

  testWidgets('the chat example flies a tapped photo into the viewer', (
    tester,
  ) async {
    await openStory<StratumImage>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      catalog: [_page],
    );
    final resting = _thumbnails(tester);

    await tester.tap(find.byType(StratumImage).first);
    await tester.pump();
    await tester.pump();
    await tester.pump(_frame);

    _expectFlying(
      _flyingRect(tester),
      resting.first,
      _windowOf(tester),
      'mid-open',
    );
    await tester.pumpAndSettle();
  });

  testWidgets('the news example opens a photo whose long caption scrolls', (
    tester,
  ) async {
    await openScenario<StratumImage>(
      tester,
      '${_page.fullPath}/${StoryNames.example}',
      'News - read a long caption under a photo',
      catalog: [_page],
    );

    await tester.tap(find.byType(StratumImage));
    await tester.pumpAndSettle();

    final viewer = tester.widget<MediaViewer>(find.byType(MediaViewer));
    expect(viewer.items.single.caption!.length, greaterThan(400));
    final scroll = tester.state<ScrollableState>(
      find.descendant(
        of: find.byType(MediaViewerCaption),
        matching: find.byType(Scrollable),
      ),
    );
    expect(scroll.position.maxScrollExtent, greaterThan(0));
  });
}
