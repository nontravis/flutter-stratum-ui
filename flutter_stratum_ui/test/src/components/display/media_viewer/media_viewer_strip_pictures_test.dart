@TestOn('vm')
library;

import 'dart:async';
import 'dart:io';
import 'dart:typed_data' show Uint8List;
import 'dart:ui' as ui;

import 'package:cross_file_io/cross_file_io.dart';
import 'package:flutter/foundation.dart'
    show FlutterError, FlutterErrorDetails, debugDefaultTargetPlatformOverride;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_action.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_preview_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_previewer.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_delete_action.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_cache.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip_file.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip_pictures.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../themes/guarded_picture_fixtures.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

const Size _tablet = Size(800, 1000);
const int _mib = 1024 * 1024;
final GlobalKey _openerKey = GlobalKey();

/// The widest a thumbnail decodes on a screen of one pixel per point: the
/// first size step at or above its 84 px.
const int _widestDecode = 92;

/// The height of a thumbnail.
const double _height = 56;

/// Offers a picture of each file it shows, drawn by [draw].
class _OfferingPreviewer extends MediaViewerPreviewer {
  new(this.draw);

  final MediaViewerThumbnailDraw draw;

  /// The boxes of the draws the viewer started.
  final boxes = <Size>[];

  @override
  bool canPreview(MediaViewerPreviewKind kind) =>
      kind == MediaViewerPreviewKind.pdf;

  @override
  Widget build(BuildContext context, MediaViewerPreviewRequest request) {
    request.offerThumbnail((box) {
      boxes.add(box);
      return draw(box);
    });
    return const SizedBox();
  }
}

void main() {
  /// A PNG of [width] by [height] pixels.
  Future<Uint8List> png(WidgetTester tester, int width, int height) async =>
      (await tester.runAsync(() => realPng(width, height)))!;

  /// Starts to open the viewer on [items]; the route has drawn one frame.
  Future<void> startOpen(
    WidgetTester tester,
    List<MediaViewerItem> items, {
    bool reducesMotion = false,
    MediaViewerPreviewer? previewer,
  }) async {
    tester.view.physicalSize = _tablet;
    tester.view.devicePixelRatio = 1;
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: reducesMotion),
          child: StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: StratumToastHost(child: child!),
          ),
        ),
        home: SizedBox(key: _openerKey),
      ),
    );
    unawaited(
      showMediaViewer(
        tester.element(find.byKey(_openerKey)),
        items: items,
        previewers: [?previewer],
        actions: [
          MediaViewerAction.ready(
            MediaViewerDeleteAction(
              confirm: false,
              onDelete: (_) async => true,
            ),
          ),
        ],
      ),
    );
    await tester.pump();
    await tester.pump();
    debugDefaultTargetPlatformOverride = null;
  }

  /// Lets real reads and decodes run, with [frame] between their results, for
  /// [times] rounds and on until [isDone].
  Future<void> work(
    WidgetTester tester, {
    Duration frame = const Duration(milliseconds: 50),
    int times = 20,
    bool Function()? isDone,
  }) async {
    bool isWaiting() => isDone != null && !isDone();
    for (var i = 0; i < times || (i < 500 && isWaiting()); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(frame);
    }
  }

  Future<void> open(
    WidgetTester tester,
    List<MediaViewerItem> items, {
    MediaViewerPreviewer? previewer,
    bool Function()? isDone,
  }) async {
    await startOpen(tester, items, previewer: previewer);
    await work(tester, isDone: isDone);
  }

  MediaViewerState viewer(WidgetTester tester) =>
      tester.state<MediaViewerState>(find.byType(MediaViewer));

  /// Deletes [item] with no confirm.
  void delete(WidgetTester tester, MediaViewerItem item) => unawaited(
    viewer(tester).runReady(
      MediaViewerDeleteAction(confirm: false, onDelete: (_) async => true),
      item,
      Rect.zero,
    ),
  );

  Finder thumbnail(int index) => find
      .descendant(
        of: find.byType(MediaViewerStrip),
        matching: find.byType(StratumInkWell),
      )
      .at(index);

  Finder inThumbnail(int index, Type type) =>
      find.descendant(of: thumbnail(index), matching: find.byType(type));

  ui.Image pictureIn(WidgetTester tester, int index) =>
      tester.widget<RawImage>(inThumbnail(index, RawImage)).image!;

  /// Whether each thumbnail of [indexes] draws its picture alone, with no
  /// mark or preview under it.
  bool Function() drawn(List<int> indexes) =>
      () => indexes.every(
        (index) =>
            inThumbnail(index, RawImage).evaluate().length == 1 &&
            inThumbnail(index, FileMark).evaluate().isEmpty,
      );

  double tileWidth(WidgetTester tester, int index) => tester
      .getSize(
        find
            .descendant(of: thumbnail(index), matching: find.byType(ClipRRect))
            .first,
      )
      .width;

  MediaViewerItem file(
    Uint8List bytes, {
    String name = 'a.png',
    ImageProvider? preview,
  }) => MediaViewerItem.file(
    MediaViewerFile.bytes(bytes, name: name),
    preview: preview,
  );

  final other = file(Uint8List(4), name: 'b.zip');

  /// Opens the viewer on [items], works for [rounds] more, and returns what it
  /// reports.
  Future<List<FlutterErrorDetails>> reportsOf(
    WidgetTester tester,
    List<MediaViewerItem> items, {
    MediaViewerPreviewer? previewer,
    int rounds = 0,
    bool Function()? isDone,
  }) async {
    final reported = <FlutterErrorDetails>[];
    final onError = FlutterError.onError;
    FlutterError.onError = reported.add;
    try {
      await open(tester, items, previewer: previewer, isDone: isDone);
      await work(tester, times: rounds);
    } finally {
      // A failed expectation reports here too.
      FlutterError.onError = onError;
    }
    return reported;
  }

  testWidgets('screen reader: an image in memory shows in its thumbnail once '
      'the viewer has opened, under the same name', (tester) async {
    final handle = tester.ensureSemantics();
    final bytes = await png(tester, 60, 40);
    await startOpen(tester, [other, file(bytes)]);
    await work(tester, frame: const Duration(milliseconds: 1), times: 5);
    expect(inThumbnail(1, RawImage), findsNothing);
    expect(inThumbnail(1, FileMark), findsOneWidget);

    await work(tester, isDone: drawn([1]));

    expect(inThumbnail(1, RawImage), findsOneWidget);
    expect(inThumbnail(1, FileMark), findsNothing);
    for (final (index, isSelected) in [(0, true), (1, false)]) {
      expect(
        tester.getSemantics(thumbnail(index)),
        isSemantics(label: 'File ${index + 1} of 2', isSelected: isSelected),
      );
    }
    handle.dispose();
  });

  for (final isReduced in [false, true]) {
    testWidgets('${isReduced ? 'reduced motion: ' : ''}a thumbnail shows its '
        'preview first, and its picture then '
        '${isReduced ? 'takes its place at once' : 'fades in over it'}', (
      tester,
    ) async {
      final bytes = await png(tester, 60, 40);
      final blur = ReadyPicture(
        (await tester.runAsync(() => createTestImage(width: 6, height: 4)))!,
      );
      await startOpen(tester, [
        other,
        file(bytes, preview: blur),
      ], reducesMotion: isReduced);
      expect(inThumbnail(1, FileMark), findsNothing);
      expect(pictureIn(tester, 1).width, 6);

      var hasFaded = false;
      bool hasPicture() => drawn([1])() && pictureIn(tester, 1).width == 60;
      for (var i = 0; i < 60 || (i < 500 && !hasPicture()); i++) {
        await work(tester, frame: const Duration(milliseconds: 20), times: 1);
        hasFaded |= inThumbnail(1, RawImage).evaluate().length == 2;
      }

      expect(hasFaded, !isReduced);
      expect(pictureIn(tester, 1).width, 60);
    });
  }

  testWidgets('a file with a preview and no picture of its own keeps the '
      'preview, and one whose preview fails shows its mark', (tester) async {
    final blur = ReadyPicture(
      (await tester.runAsync(() => createTestImage(width: 6, height: 4)))!,
    );
    await open(tester, [
      file(Uint8List(4), name: 'clip.mp4', preview: blur),
      file(Uint8List(4), name: 'song.mp3', preview: const BrokenPicture()),
    ]);

    expect(pictureIn(tester, 0).width, 6);
    expect(inThumbnail(0, FileMark), findsNothing);
    expect(inThumbnail(1, FileMark), findsOneWidget);
  });

  testWidgets('an image behind a loader shows in its thumbnail once its page '
      'has loaded it, stays after the viewer drops the file, and is never '
      'loaded for the thumbnail', (tester) async {
    final bytes = await png(tester, 60, 40);
    final large = Uint8List(40 * _mib)..setAll(0, bytes);
    final calls = <int>[];
    MediaViewerItem loaded(int id) => MediaViewerItem.file(
      MediaViewerFile.load((_) async {
        calls.add(id);
        return large;
      }, name: '$id.png'),
    );
    await open(tester, [other, loaded(1), other, other, loaded(4)]);
    expect(calls, isEmpty);
    expect(inThumbnail(1, FileMark), findsOneWidget);

    viewer(tester).showItem(1);
    await work(tester, isDone: drawn([1]));
    expect(calls, [1]);
    expect(inThumbnail(1, RawImage), findsOneWidget);

    viewer(tester).showItem(4);
    await work(tester, isDone: drawn([1, 4]));
    expect(calls, [1, 4]);
    expect(inThumbnail(1, RawImage), findsOneWidget);
    expect(inThumbnail(4, RawImage), findsOneWidget);

    viewer(tester).showItem(1);
    await work(tester, isDone: () => calls.length == 3);
    expect(calls, [1, 4, 1], reason: 'the viewer had dropped the file');
  });

  group('a file on the device', () {
    late Directory folder;

    setUp(() {
      CrossFileIO.registerWith();
      folder = Directory.systemTemp.createTempSync('strip');
    });
    tearDown(() => folder.deleteSync(recursive: true));

    testWidgets('shows in its thumbnail before its page opens, and one that '
        'cannot be read keeps its mark with no report', (tester) async {
      final bytes = await png(tester, 60, 40);
      final path = '${folder.path}/photo.png';
      File(path).writeAsBytesSync(bytes);
      final reports = await reportsOf(
        tester,
        [
          other,
          other,
          MediaViewerItem.file(MediaViewerFile.path(path, name: 'photo.png')),
          MediaViewerItem.file(
            MediaViewerFile.path('${folder.path}/gone.png', name: 'gone.png'),
          ),
          // Each step of a read lands in a round of its own.
        ],
        rounds: 60,
        isDone: drawn([2]),
      );

      expect(inThumbnail(2, RawImage), findsOneWidget);
      expect(inThumbnail(3, FileMark), findsOneWidget);
      expect(reports, isEmpty);
    });
  });

  for (final (name, bytes) in [
    ('declares more pixels than a page decodes', hostilePng(100000, 100000)),
    ('does not decode', corruptPng()),
  ]) {
    testWidgets('an image that $name keeps its mark with no report, and the '
        'next one still shows', (tester) async {
      final good = await png(tester, 60, 40);
      final reports = await reportsOf(tester, [
        other,
        other,
        file(bytes),
        file(good),
      ], isDone: drawn([3]));

      expect(inThumbnail(2, FileMark), findsOneWidget);
      expect(inThumbnail(3, RawImage), findsOneWidget);
      expect(reports, isEmpty);
    });
  }

  for (final (width, height) in [(600, 400), (3000, 60), (60, 3000)]) {
    testWidgets('a $width by $height image takes no more pixels than the '
        'widest thumbnail draws', (tester) async {
      final bytes = await png(tester, width, height);
      await open(tester, [other, file(bytes)], isDone: drawn([1]));

      final picture = pictureIn(tester, 1);
      expect(picture.width, lessThanOrEqualTo(_widestDecode + 4));
      expect(picture.height, lessThanOrEqualTo(_widestDecode * 4 / 3 + 1));
    });
  }

  group('a file a previewer shows', () {
    MediaViewerItem pdf({ImageProvider? preview}) =>
        file(Uint8List(8), name: 'a.pdf', preview: preview);

    testWidgets('shows the picture the previewer offers, asked for once, at '
        'the size of the widest thumbnail, after the viewer opened', (
      tester,
    ) async {
      final page = await tester.runAsync(
        () => createTestImage(width: 30, height: 40, cache: false),
      );
      final previewer = _OfferingPreviewer((_) async => page!.clone());
      await startOpen(tester, [pdf(), other], previewer: previewer);
      await work(tester, frame: const Duration(milliseconds: 1), times: 5);
      expect(previewer.boxes, isEmpty);
      expect(inThumbnail(0, FileMark), findsOneWidget);

      await work(tester, isDone: drawn([0]));
      expect(pictureIn(tester, 0).width, 30);
      viewer(tester).showItem(1);
      await work(tester);
      viewer(tester).showItem(0);
      await work(tester);

      expect(previewer.boxes, [const Size(_height * 1.5, _height)]);
    });

    for (final (name, draw) in <(String, MediaViewerThumbnailDraw)>[
      ('gives none', (_) async => null),
      ('throws', (_) => throw StateError('secret')),
    ]) {
      testWidgets('keeps its preview with no report when the draw $name', (
        tester,
      ) async {
        final blur = ReadyPicture(
          (await tester.runAsync(() => createTestImage(width: 6, height: 4)))!,
        );
        final reports = await reportsOf(tester, [
          pdf(preview: blur),
          other,
        ], previewer: _OfferingPreviewer(draw));

        expect(pictureIn(tester, 0).width, 6);
        expect(reports, isEmpty);
      });
    }

    testWidgets('keeps no more of a huge picture than its thumbnail draws', (
      tester,
    ) async {
      final page = await tester.runAsync(
        () => createTestImage(width: 400, height: 300, cache: false),
      );
      await open(
        tester,
        [pdf(), other],
        previewer: _OfferingPreviewer((_) async => page!.clone()),
        isDone: drawn([0]),
      );

      expect(pictureIn(tester, 0).width, 84);
      expect(pictureIn(tester, 0).height, 63);
    });

    for (final isDisposed in [true, false]) {
      testWidgets('${isDisposed ? 'keeps its mark' : 'shows'} when the app '
          'hands over a picture it ${isDisposed ? 'disposed' : 'uses twice'}, '
          'and the viewer closes with no error', (tester) async {
        final shared = await tester.runAsync(
          () => createTestImage(width: 30, height: 40, cache: false),
        );
        if (isDisposed) shared!.dispose();
        final reported = <FlutterErrorDetails>[];
        final onError = FlutterError.onError;
        FlutterError.onError = reported.add;
        int pictures;
        int marks;
        try {
          await open(tester, [
            pdf(),
            pdf(),
            other,
          ], previewer: _OfferingPreviewer((_) async => shared));
          viewer(tester).showItem(1);
          await work(tester, isDone: isDisposed ? null : drawn([0]));
          pictures = inThumbnail(0, RawImage).evaluate().length;
          marks = inThumbnail(0, FileMark).evaluate().length;
          await tester.pumpWidget(const SizedBox());
        } finally {
          FlutterError.onError = onError;
        }

        expect(reported, isEmpty);
        expect((pictures, marks), isDisposed ? (0, 1) : (1, 0));
      });
    }

    testWidgets('gives way to the next once its page goes, though its draw '
        'never ends', (tester) async {
      final previewer = _OfferingPreviewer(
        (_) => Completer<ui.Image?>().future,
      );
      await open(tester, [
        pdf(),
        other,
        other,
        other,
        pdf(),
      ], previewer: previewer);
      expect(previewer.boxes, hasLength(1));

      viewer(tester).showItem(4);
      await work(tester, isDone: () => previewer.boxes.length == 2);
      expect(previewer.boxes, hasLength(2));
    });

    testWidgets('holds up no image when its draw hangs', (tester) async {
      final image = file(await png(tester, 60, 40));
      await open(tester, [
        pdf(),
        image,
      ], previewer: _OfferingPreviewer((_) => Completer<ui.Image?>().future));

      expect(inThumbnail(0, FileMark), findsOneWidget);
      expect(inThumbnail(1, RawImage), findsOneWidget);
    });

    test('is drawn after the one before it, and on its own once the page of '
        'that one goes', () async {
      final files = MediaViewerFileCache();
      final pictures = MediaViewerStripPictures(
        files: files,
        shrink: (picture) => picture,
        boxOf: () => const Size(84, 56),
      )..follow(isOpened: ValueNotifier(true), isStripShown: true);
      addTearDown(() {
        pictures.dispose();
        files.dispose();
      });
      final items = [pdf(), pdf(), pdf()];
      final draws = [for (final _ in items) Completer<ui.Image?>()];
      final started = <int>[];
      for (final (index, item) in items.indexed) {
        pictures.offer(item, (_) {
          started.add(index);
          return draws[index].future;
        }, by: item);
      }
      Future<void> turn() => Future<void>.delayed(Duration.zero);

      await turn();
      expect(started, [0]);
      draws[0].complete(null);
      await turn();
      expect(started, [0, 1]);
      pictures.withdraw(items[1], by: items[1]);
      await turn();
      expect(started, [0, 1, 2]);
    });
  });

  testWidgets('an animated image keeps no more pixels than its thumbnail '
      'draws, though its decoder ignores the size asked for', (tester) async {
    await open(tester, [
      other,
      file(animatedGif(3000, 3000), name: 'a.gif'),
    ], isDone: drawn([1]));

    final picture = pictureIn(tester, 1);
    expect(picture.width, inInclusiveRange(1, _height * 1.5));
    expect(picture.height, inInclusiveRange(1, _height * 2));
  });

  testWidgets('a decode that waits while an earlier item is deleted still '
      'gives its picture', (tester) async {
    final first = file(await png(tester, 60, 40));
    final rest = [
      file(await png(tester, 50, 50)),
      file(await png(tester, 40, 60)),
    ];
    // Nothing decodes before the route has opened.
    await startOpen(tester, [first, ...rest]);
    delete(tester, first);
    await work(tester, isDone: drawn([0, 1]));

    expect(tester.widgetList(find.byType(MediaViewerStripFile)), hasLength(2));
    expect(pictureIn(tester, 0).width, 50);
    expect(pictureIn(tester, 1).width, 40);
  });

  testWidgets('an item listed twice keeps its picture when one of the two is '
      'deleted', (tester) async {
    final twice = file(await png(tester, 60, 40));
    await open(tester, [twice, twice, other], isDone: drawn([0, 1]));

    delete(tester, twice);
    await work(tester, isDone: drawn([0]));

    expect(pictureIn(tester, 0).width, 60);
  });

  testWidgets('a move to a sharper screen makes each picture again', (
    tester,
  ) async {
    final page = await tester.runAsync(
      () => createTestImage(width: 400, height: 300, cache: false),
    );
    final previewer = _OfferingPreviewer((_) async => page!.clone());
    await open(
      tester,
      [file(Uint8List(8), name: 'a.pdf'), file(await png(tester, 600, 400))],
      previewer: previewer,
      isDone: drawn([0, 1]),
    );
    expect(pictureIn(tester, 0).width, 84);
    expect(pictureIn(tester, 1).width, 84);

    tester.view
      ..devicePixelRatio = 2
      ..physicalSize = _tablet * 2;
    await work(
      tester,
      isDone: () => [0, 1].every((i) => pictureIn(tester, i).width == 168),
    );

    expect(pictureIn(tester, 0).width, 168);
    expect(pictureIn(tester, 1).width, 168);
  });

  testWidgets('the current thumbnail widens to its picture in small steps '
      'about its own middle', (tester) async {
    final bytes = await png(tester, 60, 40);
    await startOpen(tester, [file(bytes), other]);
    Rect tile() => tester.getRect(
      find.descendant(of: thumbnail(0), matching: find.byType(ClipRRect)).first,
    );
    final middle = tile().center.dx;
    var last = tile().width;
    expect(last, closeTo(_height * 8 / 7, 0.01));
    bool isWide() => (last - _height * 1.5).abs() < 0.01;
    for (var i = 0; i < 60 || (i < 500 && !isWide()); i++) {
      await work(tester, frame: const Duration(milliseconds: 16), times: 1);
      expect(tile().center.dx, closeTo(middle, 0.5));
      expect((tile().width - last).abs(), lessThan(12));
      last = tile().width;
    }
    expect(last, closeTo(_height * 1.5, 0.01));
  });

  testWidgets('after a delete each thumbnail keeps its own picture and '
      'width', (tester) async {
    final wide = file(await png(tester, 60, 40));
    final square = file(await png(tester, 50, 50));
    await open(tester, [wide, square, other], isDone: drawn([0, 1]));

    delete(tester, wide);
    await work(
      tester,
      isDone: () =>
          drawn([0])() && (tileWidth(tester, 0) - _height).abs() < 0.01,
    );

    expect(pictureIn(tester, 0).width, 50);
    expect(tileWidth(tester, 0), closeTo(_height, 0.01));
  });
}
