// The flight, the badge, and what an item plays and draws are internal, and are what the tests look at.
// ignore_for_file: invalid_use_of_internal_member

import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/services.dart' show LogicalKeyboardKey, rootBundle;
import 'package:flutter_stratum_ui/src/animations/shared_element/shared_element_flight.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_clip_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_ready_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/menu/stratum_menu_item.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/thumb_hash_image.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/button/button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/control/media_player/video_play_badge.dart';
import 'package:flutter_stratum_ui/src/components/control/menu/popup_menu.dart';
import 'package:flutter_stratum_ui/src/components/display/image/image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_cannot_preview.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_caption.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_delete_action.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_chrome_visibility.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_delete_confirm.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_top_bar.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui_media/flutter_stratum_ui_media.dart';
import 'package:flutter_stratum_ui_media_actions/src/media_viewer_pdf_page.dart'
    show MediaViewerPdfPage;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../feedback/gallery_support.dart';

import 'package:stratum_ui_widgetbook/control/media_player_presets.dart';
import 'package:stratum_ui_widgetbook/display/image_knobs.dart'
    show thumbHashPresets;
import 'package:stratum_ui_widgetbook/display/media_viewer.stories.dart'
    as stories;
import 'package:stratum_ui_widgetbook/display/media_viewer_knobs.dart';
import 'package:stratum_ui_widgetbook/kit/example_gallery.dart';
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

/// Finishes the open PDF in real time: the PDF engine outlives a test, and a
/// load left in a test's fake time would hold up each later open.
Future<void> _finishPdf(WidgetTester tester) async {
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

Future<void> _openViewersOfAccessibility(WidgetTester tester) async {
  await openAccessibilityScenario<MediaViewer>(
    tester,
    _page,
    StoryNames.highContrast,
  );
  await _finishPdf(tester);
}

void main() {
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

  testWidgets('the ready Delete of the Playground reports its call', (
    tester,
  ) async {
    await _openPlayground(tester);
    final context = tester.element(find.byType(StratumImage).first);
    final delete = mediaReadyActions(context)
        .whereType<MediaViewerReadyEntry>()
        .map((entry) => entry.action)
        .whereType<MediaViewerDeleteAction>()
        .single;

    expect(
      await delete.onDelete(mediaGallerySamples.first.toItem(context, null)),
      isTrue,
    );
    await tester.pump(_frame);

    expect(find.text('Delete called'), findsOneWidget);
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

  group('the Example gallery', () {
    const hiddenBox = 3;
    const videoBox = 2;
    const wideBox = 5;

    Finder box(int index) => find.byType(MediaViewer).at(index);

    MediaViewerState stateOf(WidgetTester tester, int index) =>
        tester.state<MediaViewerState>(box(index));

    /// Whether the bars of each box show.
    List<bool> bars(WidgetTester tester) => [
      for (var i = 0; i < 6; i++)
        tester
                .widget<FadeTransition>(
                  find
                      .descendant(
                        of: find.descendant(
                          of: box(i),
                          matching: find.byType(MediaViewerChromeFade),
                        ),
                        matching: find.byType(FadeTransition),
                      )
                      .first,
                )
                .opacity
                .value >
            0,
    ];

    bool holdsFocus(Finder finder) {
      final focused = FocusManager.instance.primaryFocus?.context;
      return focused != null &&
          find
              .descendant(
                of: finder,
                matching: find.byElementPredicate((e) => identical(e, focused)),
              )
              .evaluate()
              .isNotEmpty;
    }

    Future<void> openBoxes(WidgetTester tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await openGallery<MediaViewer>(tester, _page);
      await _finishPdf(tester);
    }

    Future<void> settle(WidgetTester tester) async {
      await tester.pump(kDoubleTapTimeout + _frame);
      for (var i = 0; i < 10; i++) {
        await tester.pump(_frame);
      }
    }

    /// A spot of the picture of box [index] that no control covers.
    Future<Offset> pictureOf(WidgetTester tester, int index) async {
      await tester.ensureVisible(box(index));
      await tester.pump();
      // Beside the middle, where a video draws its play button.
      return tester.getCenter(box(index)) + const Offset(-80, 0);
    }

    testWidgets('holds the six Figma examples in order, each in a box of its '
        'size', (tester) async {
      await openBoxes(tester);

      expect(captionsOf(tester), [
        'A photo in an album',
        'A photo with a long caption',
        'One video',
        'A photo with the bars hidden',
        'A document in a chat',
        'A photo on a computer',
      ]);
      expect(
        [for (var i = 0; i < 6; i++) tester.getSize(box(i))],
        [
          for (var i = 0; i < 5; i++) const Size(390, 844),
          const Size(800, 600),
        ],
      );
      expect(bars(tester), [for (var i = 0; i < 6; i++) i != hiddenBox]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a tap on the picture of a box hides and shows its bars and '
        'no other', (tester) async {
      await openBoxes(tester);
      final atRest = bars(tester);

      for (final index in [0, 1, videoBox, hiddenBox, wideBox]) {
        final spot = await pictureOf(tester, index);
        await tester.tapAt(spot);
        await settle(tester);
        expect(bars(tester), [
          for (var i = 0; i < 6; i++) i == index ? !atRest[i] : atRest[i],
        ], reason: 'one tap on box $index');

        await tester.tapAt(spot);
        await settle(tester);
        expect(bars(tester), atRest, reason: 'two taps on box $index');
      }
    });

    testWidgets('no box takes the focus as the page opens', (tester) async {
      await openBoxes(tester);
      await settle(tester);

      for (var i = 0; i < 6; i++) {
        expect(holdsFocus(box(i)), isFalse, reason: 'box $i');
      }
    });

    testWidgets('a screen reader finds every box, not the last one alone', (
      tester,
    ) async {
      await openBoxes(tester);

      for (final (index, name) in [
        'A photo in an album',
        'A photo with a long caption',
        'One video',
        'A photo with the bars hidden',
        'A document in a chat',
        'A photo on a computer',
      ].indexed) {
        // A box off the screen has no semantics to find.
        await tester.ensureVisible(box(index));
        await tester.pump();

        expect(
          find.descendant(
            of: box(index),
            matching: find.bySemanticsLabel(name),
          ),
          findsOneWidget,
          reason: name,
        );
      }
    });

    testWidgets('the sample clip of the video box plays on a press', (
      tester,
    ) async {
      await openBoxes(tester);
      Finder inBox(Finder matching) =>
          find.descendant(of: box(videoBox), matching: matching);
      // A box off the screen has no semantics to find.
      await tester.ensureVisible(box(videoBox));
      await tester.pump();

      await press(tester, inBox(find.bySemanticsLabel(RegExp('^Play, '))));
      await settle(tester);

      expect(inBox(find.bySemanticsLabel('Pause')), findsOneWidget);
      expect(inBox(find.byType(VideoPlayBadge)), findsNothing);
    });

    testWidgets('the long caption of the second box scrolls', (tester) async {
      await openBoxes(tester);

      final caption = tester.state<ScrollableState>(
        find.descendant(
          of: find.descendant(
            of: box(1),
            matching: find.byType(MediaViewerCaption),
          ),
          matching: find.byType(Scrollable),
        ),
      );

      expect(caption.position.maxScrollExtent, greaterThan(0));
    });

    testWidgets('no box is a route for a screen reader', (tester) async {
      await openBoxes(tester);

      expect(
        find.descendant(
          of: find.byType(ExampleGallery),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is Semantics && (widget.properties.scopesRoute ?? false),
          ),
        ),
        findsNothing,
      );
    });

    testWidgets('Tab goes from the first box on to the second', (tester) async {
      await openBoxes(tester);
      Future<void> tabInto(int index) async {
        for (var i = 0; i < 60 && !holdsFocus(box(index)); i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
        }
        expect(holdsFocus(box(index)), isTrue, reason: 'box $index');
      }

      await tabInto(0);
      await tabInto(1);
    });

    testWidgets('Escape and the back button in a box stay on the page', (
      tester,
    ) async {
      await openBoxes(tester);
      final back = find.descendant(
        of: box(0),
        matching: find.byType(StratumBackButton),
      );

      await press(tester, back);
      expect(find.text('Close called'), findsOneWidget);
      expect(find.byType(ExampleGallery), findsOneWidget);

      for (var i = 0; i < 60 && !holdsFocus(box(0)); i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      expect(holdsFocus(box(0)), isTrue, reason: 'Tab never enters a box');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await settle(tester);

      expect(find.byType(ExampleGallery), findsOneWidget);
      expect(find.byType(MediaViewer), findsNWidgets(6));
      expect(tester.takeException(), isNull);
    });

    testWidgets('paging one box moves no other', (tester) async {
      await openBoxes(tester);
      List<int> places() => [
        for (var i = 0; i < 6; i++) stateOf(tester, i).index,
      ];
      expect(places(), [1, 1, 0, 1, 0, 1]);

      await tester.dragFrom(await pictureOf(tester, 0), const Offset(-200, 0));
      await settle(tester);

      expect(places(), [2, 1, 0, 1, 0, 1]);
    });
  });
}
