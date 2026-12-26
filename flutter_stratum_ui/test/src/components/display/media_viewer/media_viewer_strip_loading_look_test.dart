import 'dart:async' show unawaited;
import 'dart:typed_data' show Uint8List;

import 'package:flutter_stratum_ui/src/components/common/ink_well.dart';
import 'package:flutter_stratum_ui/src/components/common/layout/container_layout.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_file.dart';
import 'package:flutter_stratum_ui/src/components/common/model/media_viewer/media_viewer_item.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/media_viewer_strip.dart';
import 'package:flutter_stratum_ui/src/components/display/media_viewer/show_media_viewer.dart';
import 'package:flutter_stratum_ui/src/themes/icons/phosphor_icons.g.dart';
import 'package:flutter_stratum_ui/src/themes/theme_application.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Badge;

import '../../common/fakes/fake_stratum_theme.dart';
import '../media/fake_picture.dart';

final GlobalKey _openerKey = GlobalKey();
const Duration _frame = Duration(milliseconds: 16);
const double _iconSize = 20;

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
            child: child!,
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

  Finder thumbnail(int index) => find
      .descendant(
        of: find.byType(MediaViewerStrip),
        matching: find.byType(StratumInkWell),
      )
      .at(index);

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
