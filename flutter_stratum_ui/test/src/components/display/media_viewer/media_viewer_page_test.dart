import 'dart:typed_data' show Uint8List;

import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/control/back_button/back_button.dart';
import 'package:flutter_stratum_ui/src/components/display/badge_tag/badge.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_placeholder.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_guarded_image.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_page.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

const Size _window = Size(390, 844);
const Duration _fade = Duration(milliseconds: 200);

final List<int> _crcTable = List<int>.generate(256, (n) {
  var c = n;
  for (var k = 0; k < 8; k++) {
    c = c & 1 == 1 ? 0xEDB88320 ^ (c >> 1) : c >> 1;
  }
  return c;
});

int _crc32(List<int> bytes) {
  var c = 0xFFFFFFFF;
  for (final byte in bytes) {
    c = _crcTable[(c ^ byte) & 0xFF] ^ (c >> 8);
  }
  return c ^ 0xFFFFFFFF;
}

List<int> _be32(int value) => [
  (value >> 24) & 0xFF,
  (value >> 16) & 0xFF,
  (value >> 8) & 0xFF,
  value & 0xFF,
];

List<int> _chunk(String type, List<int> data) {
  final body = [...type.codeUnits, ...data];
  return [..._be32(data.length), ...body, ..._be32(_crc32(body))];
}

/// A zlib stream of 32 zero bytes, the data of a picture's one scanline.
const List<int> _scanlineData = [120, 156, 99, 96, 192, 15, 0, 0, 32, 0, 1];

/// A PNG whose header declares [width] by [height] pixels and whose data is a
/// few bytes of one scanline, never the full picture.
Uint8List _hostilePng(int width, int height) => Uint8List.fromList([
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // signature
  ..._chunk('IHDR', [..._be32(width), ..._be32(height), 8, 6, 0, 0, 0]),
  ..._chunk('IDAT', _scanlineData),
  ..._chunk('IEND', const []),
]);

/// Lets the real async work of every image load finish.
Future<void> _letLoadsFinish(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 200)),
  );
  await tester.pump();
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
          data: MediaQuery.of(context)
              .copyWith(disableAnimations: reduceMotion),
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
              videoBadgeLabel: videoBadgeLabel,
              onTap: onTap,
              positionLabelBuilder: positionLabelBuilder,
            ),
          ),
        ),
      ),
    );
  }

  /// [provider] without the guards and resizes the viewer wraps it in.
  ImageProvider sourceOf(ImageProvider provider) => switch (provider) {
    ResizeImage(:final imageProvider) => sourceOf(imageProvider),
    MediaViewerGuardedImage(:final inner) => sourceOf(inner),
    _ => provider,
  };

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

      final decoded = tester.widget<Image>(shownAs(preview)).image;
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
          .map((image) => image.image)
          .whereType<ResizeImage>()
          .reduce((a, b) => a.width! > b.width! ? a : b);
      expect(decoded.width! * decoded.height!, lessThanOrEqualTo(budget));
      expect(
        decoded.width! / decoded.height!,
        closeTo(_window.width / _window.height, 0.001),
      );
      expect(decoded.allowUpscaling, isFalse);
    });

    testWidgets('with no preview, nothing shows on the black until the '
        'picture arrives', (tester) async {
      final picture = PendingPicture();
      await pumpPage(tester, MediaViewerItem.image(picture));
      await tester.pump();

      expect(drawnPictures(tester), 0);
      expect(find.byType(MediaPlaceholder), findsNothing);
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
      await pumpPage(
        tester,
        MediaViewerItem.image(MemoryImage(_hostilePng(16000, 16000))),
      );
      await _letLoadsFinish(tester);

      expect(find.byType(MediaPlaceholder), findsOneWidget);
      expect(find.text('Image unavailable'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a strip thumbnail whose picture is over the budget shows '
        'the failed look and throws nothing', (tester) async {
      tester.view.physicalSize = _window;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final hostile = [
        for (final height in [16000, 16001])
          MediaViewerItem.image(MemoryImage(_hostilePng(16000, height))),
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
      await _letLoadsFinish(tester);

      expect(
        find.descendant(
          of: find.byType(MediaViewerStrip),
          matching: find.byType(MediaPlaceholder),
        ),
        findsNWidgets(2),
      );
      expect(find.text('Image unavailable'), findsWidgets);
      expect(tester.takeException(), isNull);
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
}
