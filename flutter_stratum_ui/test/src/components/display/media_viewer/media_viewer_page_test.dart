import 'dart:async';
import 'dart:typed_data' show ByteData, Uint8List;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show SynchronousFuture;
import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner.dart';
import 'package:flutter_stratum_ui/src/components/common/loading/spinner_indeterminate.dart';
import 'package:flutter_stratum_ui/src/components/common/model/file/stratum_file_kind.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/model/spinner/stratum_spinner_type.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/control/icon_button/icon_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/file/file_mark.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_placeholder.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_cache.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_zoom.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/guarded_image.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../../themes/guarded_picture_fixtures.dart';
import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

const Size _window = Size(390, 844);

/// A memory picture that counts each load it is asked for.
class _LoadCountingImage extends MemoryImage {
  const new(super.bytes, {required this.onLoad});

  final VoidCallback onLoad;

  @override
  ImageStreamCompleter loadImage(MemoryImage key, ImageDecoderCallback decode) {
    onLoad();
    return super.loadImage(key, decode);
  }
}

const Duration _fade = Duration(milliseconds: 200);

/// How long black stands on a page before it shows and tells that it loads.
const Duration _delay = Duration(milliseconds: 300);

/// Draws [image] for its second load alone, as the strip's thumbnail of a
/// picture whose window size is still on its way.
class _ThumbnailFirst extends ImageProvider<_ThumbnailFirst> {
  new(this.image);

  final ui.Image image;
  int _loads = 0;

  @override
  Future<_ThumbnailFirst> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_ThumbnailFirst>(this);

  @override
  ImageStreamCompleter loadImage(
    _ThumbnailFirst key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(
    ++_loads == 2
        ? SynchronousFuture(ImageInfo(image: image.clone()))
        : Completer<ImageInfo>().future,
  );
}

/// Lets the real async work of every image load finish, until [isDone].
Future<void> _letLoadsFinish(
  WidgetTester tester, {
  required bool Function() isDone,
}) async {
  for (var i = 0; i < 10 || (i < 500 && !isDone()); i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  Future<void> pumpPage(
    WidgetTester tester,
    MediaViewerItem item, {
    int position = 3,
    int count = 10,
    String? videoBadgeLabel,
    String Function(int position, int count, MediaViewerItem item)?
    positionLabelBuilder,
    bool reduceMotion = false,
    bool isDetailed = false,
    double devicePixelRatio = 1,
    VoidCallback? onTap,
    Size? pageSize,
    MediaViewerFileCache? files,
    bool isScrubbing = false,
    bool wasScrubbed = false,
    double textScale = 1,
    MediaViewerZoomController? zoom,
  }) async {
    tester.view.physicalSize = _window * devicePixelRatio;
    tester.view.devicePixelRatio = devicePixelRatio;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('th')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: reduceMotion,
            textScaler: TextScaler.linear(textScale),
          ),
          child: StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.dark,
            child: child!,
          ),
        ),
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox.fromSize(
            size: pageSize ?? _window,
            child: MediaViewerPage(
              item: item,
              position: position,
              count: count,
              isDetailed: isDetailed,
              isScrubbing: isScrubbing,
              wasScrubbed: wasScrubbed,
              zoom: zoom,
              files: files,
              videoBadgeLabel: videoBadgeLabel,
              onTap: onTap,
              positionLabelBuilder: positionLabelBuilder,
            ),
          ),
        ),
      ),
    );
  }

  Future<Uint8List> pngOf(WidgetTester tester, int width) async =>
      (await tester.runAsync(() async {
        final image = await createTestImage(width: width, height: 30);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        return Uint8List.sublistView(data ?? ByteData(0));
      }))!;

  Finder shownAs(ImageProvider provider) => find.byWidgetPredicate(
    (widget) => widget is Image && sourceOf(widget.image) == provider,
  );

  int drawnPictures(WidgetTester tester) => tester
      .widgetList<RawImage>(find.byType(RawImage))
      .where((raw) => raw.image != null)
      .length;

  group('crossfade the preview to the picture', () {
    testWidgets('the preview shows while the picture loads, then crossfades '
        'to the picture inside the window', (tester) async {
      final preview = ReadyPicture(
        await pictureOf(tester, width: 8, height: 4),
      );
      final picture = PendingPicture();
      await pumpPage(tester, MediaViewerItem.image(picture, preview: preview));
      await tester.pump();

      expect(shownAs(preview), findsOneWidget);
      expect(drawnPictures(tester), 1);
      final previewImage = tester.widget<Image>(shownAs(preview));
      expect(previewImage.fit, BoxFit.contain);

      picture.arrive(await pictureOf(tester, width: 8, height: 4));
      await tester.pump();
      await tester.pump(_fade ~/ 2);
      expect(shownAs(picture), findsOneWidget);
      expect(shownAs(preview), findsOneWidget);

      await tester.pumpAndSettle();
      expect(shownAs(picture), findsOneWidget);
      expect(shownAs(preview), findsNothing);
      expect(tester.widget<Image>(shownAs(picture)).fit, BoxFit.contain);
    });

    testWidgets('the preview decodes at most at the window size', (
      tester,
    ) async {
      final preview = ReadyPicture(
        await pictureOf(tester, width: 8, height: 4),
      );
      await pumpPage(
        tester,
        MediaViewerItem.image(PendingPicture(), preview: preview),
      );
      await tester.pump();

      final guard = tester.widget<Image>(shownAs(preview)).image;
      final decoded = (guard as GuardedImage).inner;
      expect(decoded, isA<ResizeImage>());
      decoded as ResizeImage;
      expect(decoded.width, _window.width);
      expect(decoded.height, _window.height);
      expect(decoded.policy, ResizeImagePolicy.fit);
      expect(decoded.allowUpscaling, isFalse);
    });

    testWidgets('the zoom detail stays within a pixel budget and keeps the '
        'window ratio', (tester) async {
      const budget = 16 * 1000 * 1000;
      final picture = ReadyPicture(
        await pictureOf(tester, width: 8, height: 4),
      );
      await pumpPage(
        tester,
        MediaViewerItem.image(picture),
        isDetailed: true,
        devicePixelRatio: 3,
      );
      await tester.pump();

      final decoded = tester
          .widgetList<Image>(shownAs(picture))
          .map((image) => (image.image as GuardedImage).inner)
          .whereType<ResizeImage>()
          .reduce((a, b) => a.width! > b.width! ? a : b);
      expect(decoded.width! * decoded.height!, lessThanOrEqualTo(budget));
      expect(
        decoded.width! / decoded.height!,
        closeTo(_window.width / _window.height, 0.001),
      );
      expect(decoded.allowUpscaling, isFalse);
    });

    testWidgets('reduced motion: the picture replaces the preview at once', (
      tester,
    ) async {
      final preview = ReadyPicture(await pictureOf(tester));
      final picture = PendingPicture();
      await pumpPage(
        tester,
        MediaViewerItem.image(picture, preview: preview),
        reduceMotion: true,
      );
      await tester.pump();
      picture.arrive(await pictureOf(tester));
      await tester.pump();
      await tester.pump();

      expect(shownAs(picture), findsOneWidget);
      expect(shownAs(preview), findsNothing);
    });
  });

  group('show that a picture loads', () {
    /// The spinners of either kind that paint.
    Finder spinners() => find.byElementPredicate((element) {
      if (element.widget is! StratumSpinner &&
          element.widget is! StratumSpinnerIndeterminate) {
        return false;
      }
      var isPainted = true;
      element.visitAncestorElements((ancestor) {
        final widget = ancestor.widget;
        // The spinner a screen reader hears draws the other kind.
        if (widget is StratumSpinner) isPainted = false;
        if (widget is Opacity && widget.opacity == 0) isPainted = false;
        return isPainted;
      });
      return isPainted;
    });

    MediaViewerZoomController zoomOf(WidgetTester tester) {
      final zoom = MediaViewerZoomController(vsync: tester);
      addTearDown(zoom.dispose);
      return zoom;
    }

    MediaViewerItem clip(ImageProvider cover, {ImageProvider? preview}) =>
        MediaViewerItem.file(
          MediaViewerFile.bytes(Uint8List(8), name: 'a.mp4'),
          cover: cover,
          preview: preview,
        );
    MediaViewerItem image(ImageProvider picture, {ImageProvider? preview}) =>
        MediaViewerItem.image(picture, preview: preview);
    MediaViewerItem video(ImageProvider poster, {ImageProvider? preview}) =>
        MediaViewerItem.video(poster, preview: preview);

    for (final (name, itemOf) in [
      ('an image', image),
      ("a clip's cover", clip),
      ("a video's poster", video),
    ]) {
      for (final arrives in [true, false]) {
        testWidgets('$name with no preview shows the spinner until it '
            '${arrives ? 'arrives' : 'fails'}, told once', (tester) async {
          final handle = tester.ensureSemantics();
          final cache = MediaViewerFileCache();
          addTearDown(cache.dispose);
          final picture = PendingPicture();
          await pumpPage(
            tester,
            itemOf(picture),
            zoom: zoomOf(tester),
            files: cache,
          );
          await tester.pump(_delay);

          final spinner = tester.widget<StratumSpinner>(spinners());
          expect(spinner.type, StratumSpinnerType.indeterminate);
          expect(spinner.size, isNull);
          expect(spinner.themeMode, ThemeMode.dark);
          final place = tester.getRect(spinners());
          expect(place.center.dx, _window.width / 2);
          if (find.byType(StratumBadge).evaluate().isEmpty) {
            expect(place.center.dy, _window.height / 2);
          }
          expect(find.semantics.byLabel(RegExp('Loading')), findsOne);

          if (arrives) {
            picture.arrive(await pictureOf(tester));
          } else {
            picture.fail();
          }
          await tester.pump();
          await tester.pump();
          await tester.pump();
          expect(spinners(), findsNothing);
          await tester.pumpAndSettle();
          expect(drawnPictures(tester), arrives ? 1 : 0);
          expect(
            find.byType(MediaPlaceholder),
            arrives ? findsNothing : findsOneWidget,
          );
          expect(find.semantics.byLabel(RegExp('Loading')), findsNothing);
          expect([
            for (final told in tester.takeAnnouncements())
              if (told.message.startsWith('Loading')) told.message,
          ], hasLength(1));
          handle.dispose();
        });
      }

      testWidgets('$name with a preview shows it alone', (tester) async {
        final cache = MediaViewerFileCache();
        addTearDown(cache.dispose);
        final preview = PendingPicture();
        await pumpPage(
          tester,
          itemOf(PendingPicture(), preview: preview),
          zoom: zoomOf(tester),
          files: cache,
        );
        preview.arrive(await pictureOf(tester));
        await tester.pump();
        await tester.pump(_delay * 3);
        expect(spinners(), findsNothing);
      });
    }

    List<String> told(WidgetTester tester) => [
      for (final told in tester.takeAnnouncements())
        if (told.message.startsWith('Loading')) told.message,
    ];

    MediaViewerItem file(
      Future<Uint8List> bytes, {
      String name = 'a.txt',
      ImageProvider? preview,
    }) => MediaViewerItem.file(
      MediaViewerFile.load((_) => bytes, name: name),
      preview: preview,
    );
    Future<Uint8List> never() => Completer<Uint8List>().future;

    for (final (name, itemOf) in [
      ('a picture with no preview', () => image(PendingPicture())),
      (
        'a picture whose preview is on its way',
        () => image(PendingPicture(), preview: PendingPicture()),
      ),
      (
        'a picture whose preview does not decode',
        () => image(PendingPicture(), preview: const BrokenPicture()),
      ),
      ('a file with no preview', () => file(never())),
      (
        'a file whose preview is on its way',
        () => file(never(), preview: PendingPicture()),
      ),
      (
        'a file whose preview does not decode',
        () => file(never(), preview: const BrokenPicture()),
      ),
    ]) {
      testWidgets('$name shows the spinner and tells the load once black has '
          'stood for 300 ms', (tester) async {
        final handle = tester.ensureSemantics();
        final cache = MediaViewerFileCache();
        addTearDown(cache.dispose);
        await pumpPage(tester, itemOf(), zoom: zoomOf(tester), files: cache);
        for (var i = 0; i < 14; i++) {
          await tester.pump(const Duration(milliseconds: 20));
          expect(spinners(), findsNothing);
        }
        expect(told(tester), isEmpty);

        await tester.pump(const Duration(milliseconds: 20));
        await tester.pump();
        expect(spinners(), findsOneWidget);
        expect(told(tester), hasLength(1));
        handle.dispose();
      });
    }

    for (final (name, hasPreview) in [
      ('no preview', false),
      ('a preview that does not decode', true),
    ]) {
      testWidgets(
        'an image file with $name shows the spinner between its bytes '
        'and its picture, 300 ms after its load began',
        (tester) async {
          final bytes = Completer<Uint8List>();
          final cache = MediaViewerFileCache();
          addTearDown(cache.dispose);
          await pumpPage(
            tester,
            file(
              bytes.future,
              name: 'a.png',
              preview: hasPreview ? const BrokenPicture() : null,
            ),
            zoom: zoomOf(tester),
            files: cache,
          );
          await tester.pump(const Duration(milliseconds: 200));
          // Decodes only in real time, which stands still here.
          bytes.complete(await pngOf(tester, 8));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 80));
          expect(spinners(), findsNothing);
          expect(drawnPictures(tester), 0);

          await tester.pump(const Duration(milliseconds: 20));
          await tester.pump();
          expect(drawnPictures(tester), 0);
          expect(spinners(), findsOneWidget);

          await _letLoadsFinish(
            tester,
            isDone: () => drawnPictures(tester) == 1,
          );
          await tester.pumpAndSettle();
          expect(drawnPictures(tester), 1);
          expect(spinners(), findsNothing);
        },
      );
    }

    testWidgets(
      'an image file whose picture is decoded already never shows the '
      'spinner',
      (tester) async {
        final cache = MediaViewerFileCache();
        addTearDown(cache.dispose);
        final zoom = zoomOf(tester);
        final item = MediaViewerItem.file(
          MediaViewerFile.bytes(await pngOf(tester, 8), name: 'a.png'),
        );
        await pumpPage(tester, item, zoom: zoom, files: cache);
        await _letLoadsFinish(tester, isDone: () => drawnPictures(tester) == 1);
        expect(drawnPictures(tester), 1);

        await tester.pumpWidget(const SizedBox());
        await pumpPage(tester, item, zoom: zoom, files: cache);
        expect(drawnPictures(tester), 1);
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          expect(spinners(), findsNothing);
        }
      },
    );

    testWidgets('screen reader: a load behind a preview is told after 300 ms, '
        'unseen', (tester) async {
      final handle = tester.ensureSemantics();
      final preview = ReadyPicture(await pictureOf(tester));
      final cache = MediaViewerFileCache();
      addTearDown(cache.dispose);
      final zoom = zoomOf(tester);
      for (final item in [
        image(PendingPicture(), preview: preview),
        file(never(), preview: preview),
      ]) {
        await pumpPage(tester, item, zoom: zoom, files: cache);
        await tester.pump(const Duration(milliseconds: 280));
        expect(told(tester), isEmpty);
        await tester.pump(const Duration(milliseconds: 20));
        await tester.pump();
        expect(told(tester), hasLength(1));
        expect(spinners(), findsNothing);
        await tester.pumpWidget(const SizedBox());
      }
      handle.dispose();
    });

    testWidgets('a load that ends sooner, and one left sooner, show and tell '
        'nothing', (tester) async {
      final handle = tester.ensureSemantics();
      final cache = MediaViewerFileCache();
      addTearDown(cache.dispose);
      final zoom = zoomOf(tester);
      final picture = PendingPicture();
      final bytes = Completer<Uint8List>();
      final drawn = await pictureOf(tester);
      for (final (item, end) in <(MediaViewerItem, Future<void> Function())>[
        (image(picture), () async => picture.arrive(drawn)),
        (file(bytes.future), () async => bytes.complete(Uint8List(4))),
        (image(PendingPicture()), () => tester.pumpWidget(const SizedBox())),
        (file(never()), () => tester.pumpWidget(const SizedBox())),
      ]) {
        await pumpPage(tester, item, zoom: zoom, files: cache);
        await tester.pump(const Duration(milliseconds: 280));
        await end();
        await tester.pump(const Duration(milliseconds: 10));
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 50));
          expect(spinners(), findsNothing);
        }
        expect(tester.takeAnnouncements(), isEmpty);
      }
      handle.dispose();
    });

    testWidgets("the strip's thumbnail stands in for a picture on its way, "
        'with no spinner', (tester) async {
      final picture = _ThumbnailFirst(await pictureOf(tester));
      await pumpPage(
        tester,
        image(picture),
        zoom: zoomOf(tester),
        wasScrubbed: true,
      );
      await tester.pump();
      await tester.pump(_delay * 3);

      expect(drawnPictures(tester), 1);
      expect(spinners(), findsNothing);
    });

    testWidgets('a decoded picture, and one the strip scrubs past, show no '
        'spinner', (tester) async {
      final ready = ReadyPicture(await pictureOf(tester));
      final zoom = zoomOf(tester);
      for (final (item, isScrubbing) in [
        (image(ready), false),
        (image(PendingPicture()), true),
      ]) {
        await pumpPage(tester, item, zoom: zoom, isScrubbing: isScrubbing);
        for (var i = 0; i < 10; i++) {
          expect(spinners(), findsNothing);
          await tester.pump(const Duration(milliseconds: 50));
        }
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a picture still on its way once the strip rests shows the '
        'spinner', (tester) async {
      final picture = PendingPicture();
      final zoom = zoomOf(tester);
      await pumpPage(tester, image(picture), zoom: zoom, isScrubbing: true);
      await tester.pump(_delay * 2);
      expect(spinners(), findsNothing);

      await pumpPage(tester, image(picture), zoom: zoom, wasScrubbed: true);
      await tester.pump(_delay);
      expect(spinners(), findsOneWidget);
    });

    for (final (name, preview, marks, seen) in [
      ('its mark stands in with no spinner', null, 1, 0),
      ('the spinner shows with a broken preview', const BrokenPicture(), 0, 1),
    ]) {
      testWidgets('an image file in memory waits only once the strip rests on '
          'it: $name', (tester) async {
        final handle = tester.ensureSemantics();
        final cache = MediaViewerFileCache();
        addTearDown(cache.dispose);
        final zoom = zoomOf(tester);
        final item = MediaViewerItem.file(
          MediaViewerFile.bytes(await pngOf(tester, 8), name: 'a.png'),
          preview: preview,
        );
        await pumpPage(
          tester,
          item,
          zoom: zoom,
          files: cache,
          isScrubbing: true,
        );
        await tester.pump(_delay * 2);
        await tester.pump();
        expect(spinners(), findsNothing);
        expect(told(tester), isEmpty);

        await pumpPage(
          tester,
          item,
          zoom: zoom,
          files: cache,
          wasScrubbed: true,
        );
        await tester.pump(const Duration(milliseconds: 280));
        expect(spinners(), findsNothing);
        expect(told(tester), isEmpty);

        await tester.pump(const Duration(milliseconds: 20));
        await tester.pump();
        expect(drawnPictures(tester), 0);
        expect(told(tester), hasLength(1));
        expect(find.byType(FileMark), findsNWidgets(marks));
        expect(spinners(), findsNWidgets(seen));
        handle.dispose();
      });
    }

    testWidgets('a zoom leaves the spinner at its place and size', (
      tester,
    ) async {
      final zoom = zoomOf(tester);
      await pumpPage(tester, image(PendingPicture()), zoom: zoom);
      await tester.pump(_delay);
      final before = tester.getRect(spinners());

      zoom.zoomIn();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(zoom.isZoomed, isTrue);
      expect(tester.getRect(spinners()), before);
    });

    for (final textScale in [1.0, 2.0]) {
      testWidgets('the spinner stands below the video badge at a text scale of '
          '$textScale, and the badge stays centered', (tester) async {
        await pumpPage(
          tester,
          video(PendingPicture()),
          zoom: zoomOf(tester),
          textScale: textScale,
        );
        await tester.pump(_delay);

        final badge = tester.getRect(find.byType(StratumBadge));
        expect(badge.center.dy, closeTo(_window.height / 2, 0.5));
        expect(badge.center.dx, closeTo(_window.width / 2, 0.5));
        expect(tester.getRect(spinners()).top, greaterThan(badge.bottom));
      });
    }
  });

  group('show the failed picture', () {
    testWidgets('an image that fails shows the failed look with its label', (
      tester,
    ) async {
      await pumpPage(tester, const MediaViewerItem.image(BrokenPicture()));
      await tester.pumpAndSettle();

      expect(find.byType(MediaPlaceholder), findsOneWidget);
      expect(find.text('Image unavailable'), findsOneWidget);
    });

    testWidgets('a video whose poster fails shows its failed look, with '
        'the badge', (tester) async {
      await pumpPage(tester, const MediaViewerItem.video(BrokenPicture()));
      await tester.pumpAndSettle();

      expect(find.text('Video unavailable'), findsOneWidget);
      expect(find.byType(StratumBadge), findsOneWidget);
    });

    testWidgets('an image item whose picture is over the budget shows the '
        'failed look', (tester) async {
      var granted = 0;
      await pumpPage(
        tester,
        MediaViewerItem.image(
          DecodeGrantedMemoryImage(
            hostilePng(16000, 16000),
            onGranted: () => granted++,
          ),
        ),
        isDetailed: true,
      );
      await _letLoadsFinish(
        tester,
        isDone: () => find.text('Image unavailable').evaluate().isNotEmpty,
      );

      expect(granted, 0);
      expect(find.byType(MediaPlaceholder), findsOneWidget);
      expect(find.text('Image unavailable'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('an animated image item over the zoom range shows the '
        'failed look', (tester) async {
      var granted = 0;
      await pumpPage(
        tester,
        MediaViewerItem.image(
          DecodeGrantedMemoryImage(
            animatedGif(5000, 5000),
            onGranted: () => granted++,
          ),
        ),
        isDetailed: true,
      );
      await _letLoadsFinish(
        tester,
        isDone: () => find.text('Image unavailable').evaluate().isNotEmpty,
      );

      expect(granted, 0);
      expect(find.byType(MediaPlaceholder), findsOneWidget);
      expect(find.text('Image unavailable'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('an animated image within the zoom range shows as a '
        'picture', (tester) async {
      await pumpPage(
        tester,
        MediaViewerItem.image(MemoryImage(animatedGif(40, 30))),
        isDetailed: true,
      );
      await _letLoadsFinish(
        tester,
        isDone: () => find
            .byWidgetPredicate(
              (widget) => widget is RawImage && widget.image != null,
            )
            .evaluate()
            .isNotEmpty,
      );

      expect(find.byType(MediaPlaceholder), findsNothing);
      expect(
        tester
            .widgetList<RawImage>(find.byType(RawImage))
            .where((raw) => raw.image != null),
        isNotEmpty,
      );
      expect(tester.takeException(), isNull);
    });

    for (final (name, bytesOf) in <(String, Uint8List Function(int))>[
      ('over the budget', (height) => hostilePng(16000, height + 11000)),
      ('an animated one over the zoom range', (h) => animatedGif(5000, h)),
    ]) {
      testWidgets('a strip thumbnail whose picture is $name shows the failed '
          'look and throws nothing', (tester) async {
        tester.view.physicalSize = _window;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        var granted = 0;
        final hostile = [
          for (final height in [5000, 5001])
            MediaViewerItem.image(
              DecodeGrantedMemoryImage(
                bytesOf(height),
                onGranted: () => granted++,
              ),
            ),
        ];
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            supportedLocales: const [Locale('en')],
            builder: (context, child) => StratumThemeApplication(
              themes: defaultThemeSet,
              themeMode: ThemeMode.light,
              child: child!,
            ),
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => showMediaViewer(context, items: hostile),
                child: const Text('Open'),
              ),
            ),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        final failedThumbnails = find.descendant(
          of: find.byType(MediaViewerStrip),
          matching: find.byType(MediaPlaceholder),
        );
        await _letLoadsFinish(
          tester,
          isDone: () =>
              failedThumbnails.evaluate().length == 2 &&
              find.text('Image unavailable').evaluate().isNotEmpty,
        );

        expect(failedThumbnails, findsNWidgets(2));
        expect(find.text('Image unavailable'), findsWidgets);
        expect(granted, 0);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('resize the window', () {
    bool hasNoPendingLoad() =>
        PaintingBinding.instance.imageCache.pendingImageCount == 0;

    /// Starts inside one ladder step of the decode sizes (1600 by 3400
    /// pixels), then drags the window 30 steps of one pixel each.
    Future<void> dragWindow(
      WidgetTester tester, {
      required int Function() loads,
    }) async {
      tester.view.physicalSize = const Size(400, 850);
      await tester.pump();
      await _letLoadsFinish(tester, isDone: hasNoPendingLoad);
      final loadsAtStart = loads();

      for (var step = 1; step <= 30; step++) {
        tester.view.physicalSize = Size(400.0 + step, 850.0 + step);
        await tester.pump();
      }
      await _letLoadsFinish(tester, isDone: hasNoPendingLoad);

      expect(loadsAtStart, greaterThan(0));
      expect(loads(), loadsAtStart);
      expect(tester.takeException(), isNull);
    }

    testWidgets('a drag of one pixel steps loads the page picture once', (
      tester,
    ) async {
      var loads = 0;
      final png = await pngOf(tester, 40);
      await pumpPage(
        tester,
        MediaViewerItem.image(_LoadCountingImage(png, onLoad: () => loads++)),
      );
      await _letLoadsFinish(tester, isDone: hasNoPendingLoad);

      await dragWindow(tester, loads: () => loads);
    });

    testWidgets('a drag of one pixel steps loads each page and strip '
        'picture once', (tester) async {
      var loads = 0;
      final items = [
        for (final width in [40, 41])
          MediaViewerItem.image(
            _LoadCountingImage(
              await pngOf(tester, width),
              onLoad: () => loads++,
            ),
          ),
      ];
      tester.view.physicalSize = _window;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const [Locale('en')],
          builder: (context, child) => StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: child!,
          ),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showMediaViewer(context, items: items),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      // The spinner turns until the real decodes land.
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await _letLoadsFinish(tester, isDone: hasNoPendingLoad);

      await dragWindow(tester, loads: () => loads);
    });
  });

  group('every picture fails', () {
    testWidgets('a viewer whose pictures all fail shows each failed look, '
        'swipes, picks from the strip, and closes with no error', (
      tester,
    ) async {
      tester.view.physicalSize = _window;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final failing = [
        const MediaViewerItem.image(BrokenPicture(), preview: BrokenPicture()),
        const MediaViewerItem.video(BrokenPicture(), preview: BrokenPicture()),
        const MediaViewerItem.image(BrokenPicture()),
      ];
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          supportedLocales: const [Locale('en')],
          builder: (context, child) => StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.light,
            child: child!,
          ),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => showMediaViewer(context, items: failing),
              child: const Text('Open'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      MediaViewerState viewer() =>
          tester.state<MediaViewerState>(find.byType(MediaViewer));
      expect(find.text('Image unavailable'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(MediaViewerStrip),
          matching: find.byType(MediaPlaceholder),
        ),
        findsNWidgets(3),
      );

      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
      expect(viewer().index, 1);
      expect(find.text('Video unavailable'), findsOneWidget);

      await tester.tap(
        find
            .descendant(
              of: find.byType(MediaViewerStrip),
              matching: find.byType(StratumInkWell),
            )
            .at(2),
      );
      await tester.pumpAndSettle();
      expect(viewer().index, 2);
      expect(find.text('Image unavailable'), findsOneWidget);

      await tester.tap(find.byType(StratumBackButton));
      await tester.pumpAndSettle();
      expect(find.byType(MediaViewer), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('show a video by its poster', () {
    testWidgets('a video shows its poster with the built-in "Video" badge '
        'and no play button', (tester) async {
      final poster = ReadyPicture(await pictureOf(tester, width: 8, height: 4));
      await pumpPage(tester, MediaViewerItem.video(poster));
      await tester.pumpAndSettle();

      expect(shownAs(poster), findsOneWidget);
      expect(
        tester.widget<StratumBadge>(find.byType(StratumBadge)).label,
        'Video',
      );
      expect(find.byType(Icon), findsNothing);
      expect(
        find.byWidgetPredicate(
          (widget) => widget is GestureDetector && widget.onTap != null,
        ),
        findsNothing,
      );
    });

    testWidgets('the video badge sits centered on the poster', (tester) async {
      final poster = ReadyPicture(await pictureOf(tester, width: 8, height: 4));
      await pumpPage(
        tester,
        MediaViewerItem.video(poster),
        pageSize: const Size(200, 100),
      );
      await tester.pumpAndSettle();

      expect(
        tester.getCenter(find.byType(StratumBadge)),
        tester.getCenter(shownAs(poster)),
      );
      expect(
        tester.getCenter(find.byType(StratumBadge)),
        const Offset(100, 50),
      );
    });

    testWidgets('a tap on the badge toggles the chrome as a tap on the item '
        'does', (tester) async {
      var taps = 0;
      final poster = ReadyPicture(await pictureOf(tester, width: 8, height: 4));
      await pumpPage(
        tester,
        MediaViewerItem.video(poster),
        onTap: () => taps++,
      );
      await tester.pumpAndSettle();

      await tester.tapAt(tester.getCenter(find.byType(StratumBadge)));
      await tester.pumpAndSettle();

      expect(taps, 1);
    });

    testWidgets('the badge reads the text the Developer passes', (
      tester,
    ) async {
      final poster = ReadyPicture(await pictureOf(tester));
      await pumpPage(
        tester,
        MediaViewerItem.video(poster),
        videoBadgeLabel: 'Clip',
      );
      await tester.pumpAndSettle();

      expect(
        tester.widget<StratumBadge>(find.byType(StratumBadge)).label,
        'Clip',
      );
    });

    testWidgets('an image carries no badge', (tester) async {
      final picture = ReadyPicture(await pictureOf(tester));
      await pumpPage(tester, MediaViewerItem.image(picture));
      await tester.pumpAndSettle();

      expect(find.byType(StratumBadge), findsNothing);
    });
  });

  group('name each item', () {
    testWidgets('screen reader: an image reads "Image n of m" as one image '
        'node', (tester) async {
      final handle = tester.ensureSemantics();
      final picture = ReadyPicture(await pictureOf(tester));
      await pumpPage(tester, MediaViewerItem.image(picture));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel(RegExp('Image')), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Image 3 of 10')),
        matchesSemantics(label: 'Image 3 of 10', isImage: true),
      );
      handle.dispose();
    });

    testWidgets('screen reader: a video reads "Video n of m" once, though '
        'the badge also says video', (tester) async {
      final handle = tester.ensureSemantics();
      final poster = ReadyPicture(await pictureOf(tester));
      await pumpPage(tester, MediaViewerItem.video(poster));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel(RegExp('Video')), findsOneWidget);
      expect(find.bySemanticsLabel('Video 3 of 10'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('screen reader: the label the Developer passes wins', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final picture = ReadyPicture(await pictureOf(tester));
      await pumpPage(
        tester,
        MediaViewerItem.image(picture, semanticLabel: 'Sunset'),
        positionLabelBuilder: (position, count, item) => 'unused',
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Sunset'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('Image 3|unused')), findsNothing);
      handle.dispose();
    });

    testWidgets('screen reader: the position formatter words the fallback '
        'label', (tester) async {
      final handle = tester.ensureSemantics();
      final picture = ReadyPicture(await pictureOf(tester));
      await pumpPage(
        tester,
        MediaViewerItem.image(picture),
        positionLabelBuilder: (position, count, item) =>
            'photo $position / $count',
      );
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('photo 3 / 10'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('screen reader: a failed picture still reads the one name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpPage(tester, const MediaViewerItem.image(BrokenPicture()));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel(RegExp('Image')), findsOneWidget);
      expect(find.bySemanticsLabel('Image 3 of 10'), findsOneWidget);
      handle.dispose();
    });
  });

  group('show a video or audio file', () {
    late List<int> loads;
    late MediaViewerFileCache cache;

    setUp(() {
      loads = [];
      cache = MediaViewerFileCache();
      addTearDown(cache.dispose);
    });

    MediaViewerFile fileNamed(String name) => MediaViewerFile.load((_) async {
      loads.add(1);
      return Uint8List(8);
    }, name: name);

    /// No button, badge, or glyph draws over the page, a mark's own aside.
    void expectNoPlayButton() {
      expect(find.byType(StratumIconButton), findsNothing);
      expect(find.byType(StratumBadge), findsNothing);
      final ofMarks = find
          .descendant(of: find.byType(FileMark), matching: find.byType(Icon))
          .evaluate()
          .toSet();
      expect(find.byType(Icon).evaluate().toSet().difference(ofMarks), isEmpty);
    }

    for (final name in ['clip.mp4', 'song.mp3']) {
      testWidgets('a video or audio file with a cover shows it as the picture '
          'with no play button ($name)', (tester) async {
        final cover = ReadyPicture(await pictureOf(tester));
        await pumpPage(
          tester,
          MediaViewerItem.file(fileNamed(name), cover: cover),
          files: cache,
        );
        await tester.pumpAndSettle();

        expect(shownAs(cover), findsOneWidget);
        expect(find.byType(FileMark), findsNothing);
        expectNoPlayButton();
        expect(loads, isEmpty);
      });

      testWidgets('one with neither shows the file mark and no play button '
          '($name)', (tester) async {
        await pumpPage(
          tester,
          MediaViewerItem.file(fileNamed(name)),
          files: cache,
        );
        await tester.pump();

        expect(find.byType(FileMark), findsOneWidget);
        expect(
          tester.getSize(find.byType(FileMark).first).height,
          fileMarkHeight,
        );
        final drawn = tester.getRect(find.byType(FileMark));
        expect(drawn.height, greaterThan(fileMarkHeight * 2));
        expect(drawn.center, (Offset.zero & _window).center);
        expect(find.byType(StratumSpinner), findsNothing);
        expectNoPlayButton();
        expect(loads, isEmpty);
      });
    }

    for (final name in ['clip.mp4', 'song.mp3']) {
      testWidgets('a video or audio file whose cover fails shows the image '
          'placeholder and no file mark ($name)', (tester) async {
        await pumpPage(
          tester,
          MediaViewerItem.file(fileNamed(name), cover: const BrokenPicture()),
          files: cache,
        );
        await tester.pumpAndSettle();

        expect(find.text('Image unavailable'), findsOneWidget);
        expect(find.byType(FileMark), findsNothing);
        expect(loads, isEmpty);
      });
    }

    testWidgets('screen reader: a file mark page reads as the one file node', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpPage(
        tester,
        MediaViewerItem.file(fileNamed('song.mp3')),
        files: cache,
      );
      await tester.pump();

      expect(find.bySemanticsLabel('File 3 of 10'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('MP3')), findsNothing);
      handle.dispose();
    });

    testWidgets('text scale: the file mark keeps its size at twice the text '
        'size', (tester) async {
      await pumpPage(
        tester,
        MediaViewerItem.file(fileNamed('song.mp3')),
        files: cache,
      );
      await tester.pump();
      final size = tester.getRect(find.byType(FileMark)).size;
      final label = tester.getRect(find.text('MP3'));

      await pumpPage(
        tester,
        MediaViewerItem.file(fileNamed('song.mp3')),
        files: cache,
        textScale: 2,
      );
      await tester.pump();

      expect(tester.getRect(find.byType(FileMark)).size, size);
      expect(tester.getRect(find.text('MP3')), label);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a file item with no cover and no cache draws its file mark', (
      tester,
    ) async {
      await pumpPage(tester, MediaViewerItem.file(fileNamed('report.pdf')));
      await tester.pump();

      expect(find.byType(FileMark), findsOneWidget);
    });

    testWidgets('a scrubbed image file with no cover or preview shows its '
        'file mark, not a blank page', (tester) async {
      final item = MediaViewerItem.file(
        MediaViewerFile.bytes(Uint8List(8), name: 'photo.png'),
      );
      await cache.bytesOf(item);
      await pumpPage(tester, item, files: cache, isScrubbing: true);
      await tester.pump();

      expect(find.byType(FileMark), findsOneWidget);
    });

    testWidgets('an SVG file named only by its MIME type has the vector mark', (
      tester,
    ) async {
      await pumpPage(
        tester,
        MediaViewerItem.file(
          MediaViewerFile.bytes(
            Uint8List(8),
            name: 'logo',
            mimeType: 'image/svg+xml',
          ),
        ),
      );
      await tester.pump();

      expect(
        tester.widget<FileMark>(find.byType(FileMark)).kind,
        StratumFileKind.vector,
      );
    });
  });
}
