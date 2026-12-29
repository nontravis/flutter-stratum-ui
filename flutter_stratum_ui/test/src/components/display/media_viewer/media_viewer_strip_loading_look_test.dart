import 'dart:async' show unawaited;
import 'dart:typed_data' show Uint8List;
import 'dart:ui' as ui;

import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/common/utility/thumb_hash_image.dart';
import 'package:flutter_stratum_ui/src/components/display/media/media_placeholder.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_delete_action.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_file_cache.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_pager.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip_pictures.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/feedback/toast/toast_host.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

final GlobalKey _openerKey = GlobalKey();
const Duration _frame = Duration(milliseconds: 16);
const double _iconSize = 20;
const String _sampleHash = '3OcRJYB4d3h/iIeHeEh3eIhw+j2w';

/// The least contrast of an icon with its ground.
const double _minIconContrast = 3;

double _contrastOf(Color ink, Color ground) {
  final lights = [ink.computeLuminance(), ground.computeLuminance()]..sort();
  return (lights.last + 0.05) / (lights.first + 0.05);
}

void main() {
  /// Starts to open the viewer on [items]; the route has drawn one frame.
  Future<void> startOpen(
    WidgetTester tester,
    List<MediaViewerItem> items, {
    bool reducesMotion = false,
    double textScale = 1,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: reducesMotion,
            textScaler: TextScaler.linear(textScale),
          ),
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
      showMediaViewer(tester.element(find.byKey(_openerKey)), items: items),
    );
    await tester.pump();
    await tester.pump();
  }

  /// Lets the route finish opening; a page's spinner never settles.
  Future<void> finishOpen(WidgetTester tester) async {
    for (var i = 0; i < 60; i++) {
      await tester.pump(_frame);
    }
  }

  final thumbnails = find.descendant(
    of: find.byType(MediaViewerStrip),
    matching: find.byType(StratumInkWell),
  );

  Finder thumbnail(int index) => thumbnails.at(index);

  Finder inThumbnail(int index, Finder matching) =>
      find.descendant(of: thumbnail(index), matching: matching);

  Finder lookIn(int index) => inThumbnail(index, find.byType(Icon));

  Finder pictureIn(int index) => inThumbnail(
    index,
    find.byWidgetPredicate(
      (widget) => widget is RawImage && widget.image != null,
    ),
  );

  MediaViewerFile file(String name) =>
      MediaViewerFile.bytes(Uint8List(8), name: name);

  // A viewer of one item has no strip.
  final other = MediaViewerItem.file(file('b.zip'));

  final looks = <(String, MediaViewerItem Function(ImageProvider), IconData)>[
    ('a picture', MediaViewerItem.image, PhosphorIconsFill.image),
    ("a video's poster", MediaViewerItem.video, PhosphorIconsFill.filmStrip),
    (
      "a sound file's cover",
      (cover) => MediaViewerItem.file(file('song.mp3'), cover: cover),
      PhosphorIconsFill.musicNote,
    ),
    (
      "a video file's cover",
      (cover) => MediaViewerItem.file(file('clip.mp4'), cover: cover),
      PhosphorIconsFill.filmStrip,
    ),
  ];
  for (final (name, itemOf, icon) in looks) {
    testWidgets('$name with no preview shows its icon on a gray ground from '
        'the first frame until it loads', (tester) async {
      await startOpen(tester, [itemOf(PendingPicture()), other], textScale: 2);

      void expectLook() {
        final look = tester.widget<Icon>(lookIn(0));
        final color = defaultThemeSet.dark!.color;
        final ground = tester
            .widget<ContainerLayout>(
              inThumbnail(0, find.byType(ContainerLayout)),
            )
            .style!
            .backgroundColor!;
        expect(look.icon, icon);
        expect(look.color, color.icon.defaults.secondary);
        expect(ground, color.background.muted.gray);
        expect(
          _contrastOf(Color.alphaBlend(look.color!, ground), ground),
          greaterThanOrEqualTo(_minIconContrast),
        );
        expect(tester.getSize(lookIn(0)), const Size.square(_iconSize));
        final crop = inThumbnail(0, find.byType(ClipRRect)).first;
        expect(
          find.descendant(of: crop, matching: find.byType(ContainerLayout)),
          findsOneWidget,
        );
        expect(
          tester.getRect(inThumbnail(0, find.byType(ContainerLayout))),
          tester.getRect(crop),
        );
        expect(tester.getCenter(lookIn(0)), tester.getCenter(crop));
      }

      expectLook();
      await finishOpen(tester);
      expectLook();
    });
  }

  for (final isReduced in [false, true]) {
    testWidgets('${isReduced ? 'reduced motion: ' : ''}the picture '
        '${isReduced ? 'takes the place of' : 'fades in over'} the icon, '
        'which stays at the middle', (tester) async {
      final picture = PendingPicture();
      final image = await pictureOf(tester, width: 96, height: 48);
      await startOpen(tester, [
        MediaViewerItem.image(picture),
        other,
      ], reducesMotion: isReduced);
      await finishOpen(tester);

      picture.arrive(image);
      var framesWithBoth = 0;
      for (var i = 0; i < 60; i++) {
        await tester.pump(_frame);
        if (lookIn(0).evaluate().isEmpty) continue;
        expect(
          tester.getCenter(lookIn(0)).dx,
          closeTo(tester.getCenter(thumbnail(0)).dx, 0.01),
        );
        if (pictureIn(0).evaluate().isNotEmpty) framesWithBoth++;
      }

      expect(framesWithBoth, isReduced ? 0 : greaterThan(2));
      expect(lookIn(0), findsNothing);
      expect(pictureIn(0), findsOneWidget);
    });
  }

  testWidgets('a preview shows alone until the picture loads', (tester) async {
    final preview = ReadyPicture(await pictureOf(tester));
    await startOpen(tester, [
      MediaViewerItem.image(PendingPicture(), preview: preview),
      other,
    ]);

    for (var i = 0; i < 60; i++) {
      expect(lookIn(0), findsNothing);
      expect(pictureIn(0), findsOneWidget);
      await tester.pump(_frame);
    }
  });

  testWidgets('a preview that fails to decode gives way to the icon, which '
      'stands on once the viewer has opened', (tester) async {
    await startOpen(tester, [
      MediaViewerItem.image(PendingPicture(), preview: const BrokenPicture()),
      other,
    ]);
    await tester.pump(_frame);

    for (var i = 0; i < 60; i++) {
      expect(lookIn(0), findsOneWidget, reason: 'frame $i');
      await tester.pump(_frame);
    }
  });

  testWidgets('a picture decoded before the viewer opens again shows with no '
      'icon first', (tester) async {
    final image = await pictureOf(tester, width: 96, height: 48);
    final items = [MediaViewerItem.image(ReadyPicture(image)), other];
    await startOpen(tester, items);
    await finishOpen(tester);
    expect(pictureIn(0), findsOneWidget);
    Navigator.of(tester.element(find.byType(MediaViewer))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(MediaViewer), findsNothing);

    await startOpen(tester, items);

    for (var i = 0; i < 60; i++) {
      expect(lookIn(0), findsNothing, reason: 'frame $i');
      expect(pictureIn(0), findsOneWidget, reason: 'frame $i');
      await tester.pump(_frame);
    }
  });

  testWidgets('the icon stands while a preview is on its way and goes when '
      'the preview has drawn', (tester) async {
    final preview = PendingPicture();
    final image = await pictureOf(tester);
    await startOpen(tester, [
      MediaViewerItem.image(PendingPicture(), preview: preview),
      other,
    ]);
    expect(lookIn(0), findsOneWidget);
    await finishOpen(tester);
    expect(lookIn(0), findsOneWidget);

    preview.arrive(image);
    await tester.pump();
    await tester.pump();

    expect(lookIn(0), findsNothing);
    expect(pictureIn(0), findsOneWidget);
  });

  testWidgets('a ThumbHash preview shows from the first frame with no icon', (
    tester,
  ) async {
    await startOpen(tester, [
      MediaViewerItem.image(
        PendingPicture(),
        preview: ThumbHashImage.tryParse(_sampleHash),
      ),
      other,
    ]);

    for (var i = 0; i < 60; i++) {
      expect(lookIn(0), findsNothing, reason: 'frame $i');
      expect(pictureIn(0), findsOneWidget, reason: 'frame $i');
      await tester.pump(_frame);
    }
  });

  testWidgets('a picture shown while the viewer opens stays when the image '
      'cache drops it and the thumbnail rebuilds', (tester) async {
    final image = await pictureOf(tester, width: 96, height: 48);
    final items = [MediaViewerItem.image(ReadyPicture(image)), other];
    await startOpen(tester, items);
    await finishOpen(tester);
    Navigator.of(tester.element(find.byType(MediaViewer))).pop();
    await tester.pumpAndSettle();
    await startOpen(tester, items);
    expect(pictureIn(0), findsOneWidget);

    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
    tester.state<MediaViewerState>(find.byType(MediaViewer)).showItem(1);
    for (var i = 0; i < 60; i++) {
      await tester.pump(_frame);
      expect(lookIn(0), findsNothing, reason: 'frame $i');
      expect(pictureIn(0), findsOneWidget, reason: 'frame $i');
    }
  });

  testWidgets('a picture whose provider throws for its key ends in the failed '
      'look', (tester) async {
    await startOpen(tester, [
      const MediaViewerItem.image(ThrowingKeyPicture()),
      other,
    ]);
    expect(tester.takeException(), isNull);
    expect(lookIn(0), findsOneWidget);
    await finishOpen(tester);

    expect(tester.takeException(), isNull);
    expect(inThumbnail(0, find.byType(MediaPlaceholder)), findsOneWidget);
  });

  List<ui.Image> imagesIn(WidgetTester tester, int index) => [
    for (final raw in tester.widgetList<RawImage>(pictureIn(index))) raw.image!,
  ];

  for (final hasPreview in [true, false]) {
    final standIn = hasPreview ? 'its preview' : 'its icon';
    testWidgets('after a delete of the current item the next thumbnail shows '
        '$standIn, never the deleted picture, and the others keep theirs '
        'with no load and no fade', (tester) async {
      final deleted = MediaViewerItem.image(
        ReadyPicture(await pictureOf(tester, width: 96, height: 48)),
      );
      final next = PendingPicture();
      final arrived = await pictureOf(tester, width: 60, height: 48);
      final stays = SlowPicture(await pictureOf(tester, width: 50, height: 50));
      await startOpen(tester, [
        deleted,
        MediaViewerItem.image(
          next,
          preview: hasPreview ? ReadyPicture(await pictureOf(tester)) : null,
        ),
        MediaViewerItem.image(stays),
        other,
      ]);
      await finishOpen(tester);
      expect(imagesIn(tester, 0).single.width, 96);
      expect(imagesIn(tester, 2).single.width, 50);
      PaintingBinding.instance.imageCache
        ..clear()
        ..clearLiveImages();

      unawaited(
        tester
            .state<MediaViewerState>(find.byType(MediaViewer))
            .runReady(
              MediaViewerDeleteAction(
                confirm: false,
                onDelete: (_) async => true,
              ),
              deleted,
              Rect.zero,
            ),
      );
      while (thumbnails.evaluate().length == 4) {
        await tester.pump(_frame);
      }
      for (var i = 0; i < 60; i++) {
        expect(
          [for (final image in imagesIn(tester, 0)) image.width],
          hasPreview ? [4] : isEmpty,
          reason: 'frame $i',
        );
        expect(lookIn(0), hasPreview ? findsNothing : findsOneWidget);
        expect(imagesIn(tester, 1).single.width, 50, reason: 'frame $i');
        expect(lookIn(1), findsNothing, reason: 'frame $i');
        expect(
          tester.getSize(inThumbnail(0, find.byType(ClipRRect)).first).width,
          closeTo(64, 0.01),
          reason: 'frame $i',
        );
        await tester.pump(_frame);
      }

      next.arrive(arrived);
      await finishOpen(tester);
      expect(imagesIn(tester, 0).single.width, 60);
    });

    testWidgets('a replaced item shows $standIn, never the picture it '
        'replaced', (tester) async {
      final pager = MediaViewerPagerController();
      final files = MediaViewerFileCache();
      final pictures = MediaViewerStripPictures(
        files: files,
        shrink: (picture) => picture,
        boxOf: () => const Size(84, 56),
      );
      final index = ValueNotifier(0);
      addTearDown(pager.dispose);
      addTearDown(files.dispose);
      addTearDown(pictures.dispose);
      addTearDown(index.dispose);
      Future<void> pumpStrip(MediaViewerItem first) => tester.pumpWidget(
        MaterialApp(
          home: StratumThemeApplication(
            themes: defaultThemeSet,
            themeMode: ThemeMode.dark,
            child: MediaViewerStrip(
              items: [first, other],
              index: index,
              pager: pager,
              pictures: pictures,
              onPicked: (_) {},
              onScrubbed: (_) {},
              onScrubbingChanged: (_) {},
            ),
          ),
        ),
      );
      final preview = ReadyPicture(await pictureOf(tester));
      await pumpStrip(
        MediaViewerItem.image(
          ReadyPicture(await pictureOf(tester, width: 96, height: 48)),
        ),
      );
      await tester.pumpAndSettle();
      expect(imagesIn(tester, 0).single.width, 96);

      await pumpStrip(
        MediaViewerItem.image(
          PendingPicture(),
          preview: hasPreview ? preview : null,
        ),
      );

      expect([
        for (final image in imagesIn(tester, 0)) image.width,
      ], hasPreview ? [4] : isEmpty);
      expect(lookIn(0), hasPreview ? findsNothing : findsOneWidget);
    });
  }

  testWidgets('screen reader: the icon adds nothing to the name and the '
      'selected state of the thumbnail', (tester) async {
    final handle = tester.ensureSemantics();
    await startOpen(tester, [
      MediaViewerItem.image(PendingPicture()),
      MediaViewerItem.video(PendingPicture()),
    ]);
    await finishOpen(tester);

    expect(lookIn(0), findsOneWidget);
    expect(
      tester.getSemantics(thumbnail(0)),
      isSemantics(label: 'Image 1 of 2', isSelected: true),
    );
    expect(
      tester.getSemantics(thumbnail(1)),
      isSemantics(label: 'Video 2 of 2', isSelected: false),
    );
    handle.dispose();
  });
}
